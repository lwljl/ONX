[CmdletBinding()]
param(
    [string]$InstallTo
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

$manifestPath = Join-Path $root "manifest.json"
$themeSourcePath = Join-Path $root "src/theme.css"
$refinementSourcePath = Join-Path $root "src/onx-refinements.css"
$outputPath = Join-Path $root "theme.css"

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

$themeSource = Read-Utf8File -Path $themeSourcePath
$refinements = Read-Utf8File -Path $refinementSourcePath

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

$withoutComments = [regex]::Replace($builtCss, '/\*[\s\S]*?\*/', '')
$openBraces = ([regex]::Matches($withoutComments, '\{')).Count
$closeBraces = ([regex]::Matches($withoutComments, '\}')).Count
if ($openBraces -ne $closeBraces) {
    throw "CSS brace validation failed: $openBraces opening, $closeBraces closing."
}

$remoteAssetPattern = '@import\s|url\(\s*["'']?https?://'
if ($builtCss -match $remoteAssetPattern) {
    throw "Theme contains a remote import or remote URL and is not ready for release."
}

Write-Utf8File -Path $outputPath -Content $builtCss

$distPath = Join-Path $root "dist"
New-Item -ItemType Directory -Path $distPath -Force | Out-Null
$zipPath = Join-Path $distPath "ONX-Frost-Glass-$($manifest.version).zip"

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zipStream = [IO.File]::Open($zipPath, [IO.FileMode]::CreateNew)
try {
    $archive = [IO.Compression.ZipArchive]::new(
        $zipStream,
        [IO.Compression.ZipArchiveMode]::Create,
        $false
    )
    try {
        $themeEntry = $archive.CreateEntry("theme.css", [IO.Compression.CompressionLevel]::Optimal)
        $themeWriter = [IO.StreamWriter]::new($themeEntry.Open(), $utf8)
        try {
            $themeWriter.Write($builtCss)
        }
        finally {
            $themeWriter.Dispose()
        }

        $manifestEntry = $archive.CreateEntry("manifest.json", [IO.Compression.CompressionLevel]::Optimal)
        $manifestWriter = [IO.StreamWriter]::new($manifestEntry.Open(), $utf8)
        try {
            $manifestWriter.Write($manifestText.TrimEnd() + "`n")
        }
        finally {
            $manifestWriter.Dispose()
        }
    }
    finally {
        $archive.Dispose()
    }
}
finally {
    $zipStream.Dispose()
}

if ($InstallTo) {
    $vaultRoot = [IO.Path]::GetFullPath($InstallTo)
    $themeDirectory = Join-Path $vaultRoot ".obsidian/themes/ONX Frost Glass"
    New-Item -ItemType Directory -Path $themeDirectory -Force | Out-Null
    Copy-Item -LiteralPath $outputPath -Destination (Join-Path $themeDirectory "theme.css") -Force
    Copy-Item -LiteralPath $manifestPath -Destination (Join-Path $themeDirectory "manifest.json") -Force
    Write-Host "Installed to: $themeDirectory"
}

$themeBytes = (Get-Item -LiteralPath $outputPath).Length
$zipBytes = (Get-Item -LiteralPath $zipPath).Length
Write-Host "Built ONX Frost Glass $($manifest.version)"
Write-Host "  theme.css: $themeBytes bytes"
Write-Host "  package:   $zipPath ($zipBytes bytes)"
Write-Host "  CSS braces: $openBraces balanced"
