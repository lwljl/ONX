[CmdletBinding()]
param(
    [string]$InstallTo,
    [switch]$WithCompanionPlugin
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$utf8 = [Text.UTF8Encoding]::new($false)

function Read-Utf8File {
    param([Parameter(Mandatory)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "Required file not found: $Path"
    }

    return [IO.File]::ReadAllText($Path, $utf8)
}

function Write-Utf8File {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Content
    )

    $parent = Split-Path -Parent $Path
    if ($parent) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    [IO.File]::WriteAllText($Path, $Content, $utf8)
}

function Get-CssBraceCount {
    param([Parameter(Mandatory)][string]$Content)

    $withoutComments = [regex]::Replace($Content, '/\*[\s\S]*?\*/', '')
    return @{
        Open = ([regex]::Matches($withoutComments, '\{')).Count
        Close = ([regex]::Matches($withoutComments, '\}')).Count
    }
}

function New-TextZipPackage {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][object[]]$Entries
    )

    if (Test-Path -LiteralPath $Path) {
        Remove-Item -LiteralPath $Path -Force
    }

    $zipStream = [IO.File]::Open($Path, [IO.FileMode]::CreateNew)
    try {
        $archive = [IO.Compression.ZipArchive]::new(
            $zipStream,
            [IO.Compression.ZipArchiveMode]::Create,
            $false
        )
        try {
            foreach ($item in $Entries) {
                $entry = $archive.CreateEntry(
                    $item.Name,
                    [IO.Compression.CompressionLevel]::Optimal
                )
                $writer = [IO.StreamWriter]::new($entry.Open(), $utf8)
                try {
                    $writer.Write($item.Content)
                }
                finally {
                    $writer.Dispose()
                }
            }
        }
        finally {
            $archive.Dispose()
        }
    }
    finally {
        $zipStream.Dispose()
    }
}

$manifestPath = Join-Path $root "manifest.json"
$themeSourcePath = Join-Path $root "src/theme.css"
$refinementSourcePath = Join-Path $root "src/onx-refinements.css"
$outputPath = Join-Path $root "theme.css"
$pluginSourceDirectory = Join-Path $root "plugin/onx-motion"
$pluginManifestPath = Join-Path $pluginSourceDirectory "manifest.json"
$pluginMainPath = Join-Path $pluginSourceDirectory "main.js"
$pluginStylesPath = Join-Path $pluginSourceDirectory "styles.css"

$manifestText = Read-Utf8File -Path $manifestPath
try {
    $manifest = $manifestText | ConvertFrom-Json
}
catch {
    throw "manifest.json is not valid JSON: $($_.Exception.Message)"
}

if ($manifest.name -ne "ONX Frost Glass") {
    throw "Unexpected theme name: $($manifest.name)"
}

if ($manifest.version -notmatch '^\d+\.\d+\.\d+$') {
    throw "Theme version must use x.y.z semantic versioning: $($manifest.version)"
}

if ($manifest.minAppVersion -notmatch '^\d+\.\d+\.\d+$') {
    throw "minAppVersion must use x.y.z semantic versioning: $($manifest.minAppVersion)"
}

$pluginManifestText = Read-Utf8File -Path $pluginManifestPath
try {
    $pluginManifest = $pluginManifestText | ConvertFrom-Json
}
catch {
    throw "ONX Motion manifest.json is not valid JSON: $($_.Exception.Message)"
}

if ($pluginManifest.id -ne "onx-motion" -or $pluginManifest.name -ne "ONX Motion") {
    throw "Unexpected ONX Motion plugin identity."
}
if ($pluginManifest.version -notmatch '^\d+\.\d+\.\d+$') {
    throw "ONX Motion version must use x.y.z semantic versioning."
}
if ($pluginManifest.minAppVersion -notmatch '^\d+\.\d+\.\d+$') {
    throw "ONX Motion minAppVersion must use x.y.z semantic versioning."
}
if ($pluginManifest.isDesktopOnly -ne $true) {
    throw "ONX Motion must remain desktop-only because it targets the desktop workspace."
}

$themeSource = Read-Utf8File -Path $themeSourcePath
$refinements = Read-Utf8File -Path $refinementSourcePath
$pluginMain = Read-Utf8File -Path $pluginMainPath
$pluginStyles = Read-Utf8File -Path $pluginStylesPath
if (-not $pluginMain.Trim() -or -not $pluginStyles.Trim()) {
    throw "ONX Motion source files must not be empty."
}

$pluginCssBraces = Get-CssBraceCount -Content $pluginStyles
if ($pluginCssBraces.Open -ne $pluginCssBraces.Close) {
    throw "ONX Motion CSS brace validation failed: $($pluginCssBraces.Open) opening, $($pluginCssBraces.Close) closing."
}

$pluginRemoteAssetPattern = '@import\s|url\(\s*["'']?https?://'
if ($pluginStyles -match $pluginRemoteAssetPattern) {
    throw "ONX Motion contains a remote import or remote URL."
}
if ($pluginStyles -match '(?i)#e6aa72|rgba\(\s*255\s*,\s*245\s*,\s*232') {
    throw "ONX Motion still contains the retired warm highlight palette."
}

$banner = @"
/*!
 * ONX Frost Glass $($manifest.version)
 * Generated file: edit src/theme.css and src/onx-refinements.css instead.
 * Derived from Border by Akifyss and obsidian-theme-maple by subframe7536.
 * ONX modifications are licensed under the MIT License.
 */

"@

$themeSource = $themeSource.TrimEnd()
$refinements = $refinements.TrimEnd()
$builtCss = $banner +
    $themeSource +
    "`n`n/* ============================================================" +
    "`n   ONX FROST GLASS REFINEMENTS" +
    "`n   ============================================================ */`n`n" +
    $refinements +
    "`n"

$themeCssBraces = Get-CssBraceCount -Content $builtCss
if ($themeCssBraces.Open -ne $themeCssBraces.Close) {
    throw "Theme CSS brace validation failed: $($themeCssBraces.Open) opening, $($themeCssBraces.Close) closing."
}

$remoteAssetPattern = '@import\s|url\(\s*["'']?https?://'
if ($builtCss -match $remoteAssetPattern) {
    throw "Theme contains a remote import or remote URL and is not ready for release."
}

Write-Utf8File -Path $outputPath -Content $builtCss

$distPath = Join-Path $root "dist"
New-Item -ItemType Directory -Path $distPath -Force | Out-Null
$zipPath = Join-Path $distPath "ONX-Frost-Glass-$($manifest.version).zip"
$pluginZipPath = Join-Path $distPath "ONX-Motion-$($pluginManifest.version).zip"
$completeZipPath = Join-Path $distPath "ONX-Frost-Glass-$($manifest.version)-complete.zip"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

New-TextZipPackage -Path $zipPath -Entries @(
    @{ Name = "theme.css"; Content = $builtCss },
    @{ Name = "manifest.json"; Content = ($manifestText.TrimEnd() + "`n") }
)

New-TextZipPackage -Path $pluginZipPath -Entries @(
    @{ Name = "onx-motion/manifest.json"; Content = ($pluginManifestText.TrimEnd() + "`n") },
    @{ Name = "onx-motion/main.js"; Content = ($pluginMain.TrimEnd() + "`n") },
    @{ Name = "onx-motion/styles.css"; Content = ($pluginStyles.TrimEnd() + "`n") }
)

$installNote = @"
ONX Frost Glass $($manifest.version)
ONX Motion $($pluginManifest.version)

1. Copy theme/ONX Frost Glass into <vault>/.obsidian/themes/.
2. Copy plugin/onx-motion into <vault>/.obsidian/plugins/.
3. Choose ONX Frost Glass under Settings > Appearance.
4. Enable ONX Motion under Settings > Community plugins.

The theme works without ONX Motion. ONX Motion only adds file and tab switching motion.
It respects the operating system's reduced-motion preference.
"@

New-TextZipPackage -Path $completeZipPath -Entries @(
    @{ Name = "theme/ONX Frost Glass/theme.css"; Content = $builtCss },
    @{ Name = "theme/ONX Frost Glass/manifest.json"; Content = ($manifestText.TrimEnd() + "`n") },
    @{ Name = "plugin/onx-motion/manifest.json"; Content = ($pluginManifestText.TrimEnd() + "`n") },
    @{ Name = "plugin/onx-motion/main.js"; Content = ($pluginMain.TrimEnd() + "`n") },
    @{ Name = "plugin/onx-motion/styles.css"; Content = ($pluginStyles.TrimEnd() + "`n") },
    @{ Name = "INSTALL.txt"; Content = ($installNote + "`n") }
)

if ($InstallTo) {
    $vaultRoot = [IO.Path]::GetFullPath($InstallTo)
    $themeDirectory = Join-Path $vaultRoot ".obsidian/themes/ONX Frost Glass"
    New-Item -ItemType Directory -Path $themeDirectory -Force | Out-Null
    Copy-Item -LiteralPath $outputPath -Destination (Join-Path $themeDirectory "theme.css") -Force
    Copy-Item -LiteralPath $manifestPath -Destination (Join-Path $themeDirectory "manifest.json") -Force
    Write-Host "Installed to: $themeDirectory"

    if ($WithCompanionPlugin) {
        $pluginDirectory = Join-Path $vaultRoot ".obsidian/plugins/onx-motion"
        New-Item -ItemType Directory -Path $pluginDirectory -Force | Out-Null
        Copy-Item -LiteralPath $pluginMainPath -Destination (Join-Path $pluginDirectory "main.js") -Force
        Copy-Item -LiteralPath $pluginManifestPath -Destination (Join-Path $pluginDirectory "manifest.json") -Force
        Copy-Item -LiteralPath $pluginStylesPath -Destination (Join-Path $pluginDirectory "styles.css") -Force
        Write-Host "Installed companion plugin: $pluginDirectory"
    }
}

$themeBytes = (Get-Item -LiteralPath $outputPath).Length
$zipBytes = (Get-Item -LiteralPath $zipPath).Length
$pluginZipBytes = (Get-Item -LiteralPath $pluginZipPath).Length
$completeZipBytes = (Get-Item -LiteralPath $completeZipPath).Length
Write-Host "Built ONX Frost Glass $($manifest.version)"
Write-Host "  theme.css: $themeBytes bytes"
Write-Host "  theme:     $zipPath ($zipBytes bytes)"
Write-Host "  plugin:    $pluginZipPath ($pluginZipBytes bytes)"
Write-Host "  complete:  $completeZipPath ($completeZipBytes bytes)"
Write-Host "  CSS braces: $($themeCssBraces.Open) balanced"
