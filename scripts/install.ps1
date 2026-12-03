[CmdletBinding()]
param(
    [string]$VaultPath,

    [string]$ObsidianPath,

    [string]$ShortcutName = "ONX Frost Glass",

    [switch]$ThemeOnly,

    [switch]$NoDesktopShortcut,

    [switch]$NoStartMenuShortcut,

    [switch]$Open
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$root = Split-Path -Parent $PSScriptRoot
$utf8 = [Text.UTF8Encoding]::new($false)
$themeName = "ONX Frost Glass"

if (-not $VaultPath) {
    $VaultPath = Read-Host "Obsidian vault path"
}
if (-not $VaultPath) {
    throw "A vault path is required."
}

function Get-RegistryDefaultValue {
    param([string]$Path)

    $item = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
    if ($item) {
        return $item.GetValue("")
    }
    return $null
}

function Resolve-ObsidianExecutable {
    param([string]$ExplicitPath)

    $candidates = [Collections.Generic.List[string]]::new()
    if ($ExplicitPath) {
        $candidates.Add($ExplicitPath)
    }

    $appPathKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\Obsidian.exe"
    $appPath = Get-RegistryDefaultValue -Path $appPathKey
    if ($appPath) {
        $candidates.Add(($appPath.Trim('"')))
    }

    $protocolKey = "Registry::HKEY_CLASSES_ROOT\obsidian\shell\open\command"
    $protocolCommand = Get-RegistryDefaultValue -Path $protocolKey
    if ($protocolCommand -match '^\s*"([^"]+\.exe)"') {
        $candidates.Add($Matches[1])
    }
    elseif ($protocolCommand -match '^\s*([^\s]+\.exe)\b') {
        $candidates.Add($Matches[1])
    }

    $knownLocations = @(
        (Join-Path $env:LOCALAPPDATA "Obsidian\Obsidian.exe"),
        (Join-Path $env:ProgramFiles "Obsidian\Obsidian.exe"),
        (Join-Path ${env:ProgramFiles(x86)} "Obsidian\Obsidian.exe")
    )
    foreach ($location in $knownLocations) {
        if ($location -and $location -ne "Obsidian\Obsidian.exe") {
            $candidates.Add($location)
        }
    }

    foreach ($candidate in $candidates) {
        if (-not $candidate) {
            continue
        }

        $resolved = [IO.Path]::GetFullPath($candidate)
        if (Test-Path -LiteralPath $resolved -PathType Leaf) {
            return $resolved
        }
    }

    throw "Obsidian.exe was not found. Pass -ObsidianPath with the full executable path."
}

function Set-InstalledTheme {
    param([string]$VaultRoot)

    if (Get-Process -Name "Obsidian" -ErrorAction SilentlyContinue) {
        Write-Warning "Obsidian is running. Theme files were installed, but appearance.json was left unchanged."
        return $false
    }

    $configDirectory = Join-Path $VaultRoot ".obsidian"
    New-Item -ItemType Directory -Path $configDirectory -Force | Out-Null
    $appearancePath = Join-Path $configDirectory "appearance.json"

    if (Test-Path -LiteralPath $appearancePath -PathType Leaf) {
        $appearanceText = [IO.File]::ReadAllText($appearancePath, $utf8)
        try {
            $appearance = $appearanceText | ConvertFrom-Json
        }
        catch {
            throw "Cannot update appearance.json because it is not valid JSON: $($_.Exception.Message)"
        }

        if ($appearance -isnot [pscustomobject]) {
            throw "Cannot update appearance.json because its root value is not an object."
        }
    }
    else {
        $appearance = [pscustomobject]@{}
    }

    $appearance | Add-Member -NotePropertyName "cssTheme" -NotePropertyValue $themeName -Force
    $appearanceJson = $appearance | ConvertTo-Json -Depth 20
    [IO.File]::WriteAllText($appearancePath, $appearanceJson + "`n", $utf8)
    return $true
}

function Enable-InstalledPlugin {
    param([string]$VaultRoot)

    if (Get-Process -Name "Obsidian" -ErrorAction SilentlyContinue) {
        Write-Warning "Obsidian is running. ONX Motion was installed, but community-plugins.json was left unchanged."
        return $false
    }

    $configDirectory = Join-Path $VaultRoot ".obsidian"
    $pluginsPath = Join-Path $configDirectory "community-plugins.json"
    $pluginIds = [Collections.Generic.List[string]]::new()

    if (Test-Path -LiteralPath $pluginsPath -PathType Leaf) {
        $pluginsText = [IO.File]::ReadAllText($pluginsPath, $utf8)
        try {
            $existingPlugins = @($pluginsText | ConvertFrom-Json)
        }
        catch {
            throw "Cannot update community-plugins.json because it is not valid JSON: $($_.Exception.Message)"
        }

        foreach ($pluginId in $existingPlugins) {
            if ($pluginId -is [string] -and $pluginId -and -not $pluginIds.Contains($pluginId)) {
                $pluginIds.Add($pluginId)
            }
        }
    }

    if (-not $pluginIds.Contains("onx-motion")) {
        $pluginIds.Add("onx-motion")
    }

    $pluginsJson = ConvertTo-Json -InputObject @($pluginIds) -Depth 5
    [IO.File]::WriteAllText($pluginsPath, $pluginsJson + "`n", $utf8)
    return $true
}

function New-OnxShortcut {
    param(
        [string]$Directory,
        [string]$TargetPath,
        [string]$Uri,
        [string]$IconPath,
        [string]$Name,
        [string]$VaultRoot,
        [string]$Version
    )

    if (-not $Directory) {
        throw "Cannot locate the shortcut destination folder."
    }

    New-Item -ItemType Directory -Path $Directory -Force | Out-Null
    $shortcutPath = Join-Path $Directory "$Name.lnk"
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $TargetPath
    $shortcut.Arguments = $Uri
    $shortcut.WorkingDirectory = Split-Path -Parent $TargetPath
    $shortcut.IconLocation = "$IconPath,0"
    $shortcut.Description = "Open $VaultRoot with ONX Frost Glass $Version"
    $shortcut.Save()
    return $shortcutPath
}

$vaultRoot = [IO.Path]::GetFullPath($VaultPath).TrimEnd(
    [IO.Path]::DirectorySeparatorChar,
    [IO.Path]::AltDirectorySeparatorChar
)
if (-not (Test-Path -LiteralPath $vaultRoot -PathType Container)) {
    throw "Vault folder not found: $vaultRoot"
}

$vaultName = Split-Path -Leaf $vaultRoot
if (-not $vaultName) {
    throw "The vault folder must have a name that can be used by obsidian://open."
}
if ($ShortcutName.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0) {
    throw "ShortcutName contains characters that are invalid in a Windows file name."
}

$obsidianExecutable = Resolve-ObsidianExecutable -ExplicitPath $ObsidianPath
$manifest = [IO.File]::ReadAllText((Join-Path $root "manifest.json"), $utf8) | ConvertFrom-Json
$buildScript = Join-Path $root "scripts/build.ps1"
$iconSource = Join-Path $root "assets/onx.ico"

& $buildScript -InstallTo $vaultRoot -WithCompanionPlugin:(-not $ThemeOnly)
$themeActivated = Set-InstalledTheme -VaultRoot $vaultRoot
$pluginActivated = $false
if (-not $ThemeOnly) {
    $pluginActivated = Enable-InstalledPlugin -VaultRoot $vaultRoot
}

$launcherDirectory = Join-Path $env:LOCALAPPDATA $themeName
New-Item -ItemType Directory -Path $launcherDirectory -Force | Out-Null
$iconPath = Join-Path $launcherDirectory "onx.ico"
Copy-Item -LiteralPath $iconSource -Destination $iconPath -Force

$encodedVaultName = [Uri]::EscapeDataString($vaultName)
$vaultUri = "obsidian://open?vault=$encodedVaultName"
$shortcutParameters = @{
    TargetPath = $obsidianExecutable
    Uri = $vaultUri
    IconPath = $iconPath
    Name = $ShortcutName
    VaultRoot = $vaultRoot
    Version = $manifest.version
}

$createdShortcuts = [Collections.Generic.List[string]]::new()
if (-not $NoDesktopShortcut) {
    $desktop = [Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory)
    $createdShortcuts.Add((New-OnxShortcut -Directory $desktop @shortcutParameters))
}
if (-not $NoStartMenuShortcut) {
    $startMenu = [Environment]::GetFolderPath([Environment+SpecialFolder]::Programs)
    $createdShortcuts.Add((New-OnxShortcut -Directory $startMenu @shortcutParameters))
}

Write-Host ""
Write-Host "ONX Frost Glass $($manifest.version) installed"
Write-Host "  Vault:       $vaultRoot"
Write-Host "  Obsidian:    $obsidianExecutable"
Write-Host "  Theme set:   $themeActivated"
Write-Host "  Motion set:  $(if ($ThemeOnly) { 'not installed (-ThemeOnly)' } else { $pluginActivated })"
Write-Host "  Launch URI:  $vaultUri"
foreach ($shortcutPath in $createdShortcuts) {
    Write-Host "  Shortcut:    $shortcutPath"
}

if ($Open) {
    Start-Process $vaultUri
}
