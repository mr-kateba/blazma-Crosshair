# Builds both halves of Nakhla Crosshair and lays them out in dist/.
#
#   dist/
#     Nakhla Crosshair.exe  settings UI (self-contained) - the app you launch
#     NakhlaOverlay.exe     native overlay renderer (no dependencies)
#
# Settings live in %APPDATA%\Nakhla Crosshair\config.ini. Dropping a config.ini
# into dist/ switches the pair to portable mode and keeps settings alongside the
# binaries.
#
# Usage:  .\build.ps1            build everything
#         .\build.ps1 -CoreOnly  skip the .NET UI
#         .\build.ps1 -Portable  also seed dist/config.ini
#         .\build.ps1 -Package   also write release/Nakhla-Crosshair-<v>-win64.zip
#                                and release/SHA256SUMS.txt

param(
    [switch]$CoreOnly,
    [switch]$Portable,
    [switch]$Package
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$uiExe = 'Nakhla Crosshair.exe'
$overlayExe = 'NakhlaOverlay.exe'
$csproj = Join-Path $PSScriptRoot 'ui\NakhlaCrosshair.csproj'
$version = ([xml](Get-Content $csproj)).Project.PropertyGroup.Version | Where-Object { $_ } | Select-Object -First 1

$dist = Join-Path $PSScriptRoot 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null

# A copy running from dist/ would lock the exe we are about to overwrite. Only
# processes started from dist/ are stopped; installed copies are left alone.
Get-Process NakhlaCrosshair, 'Nakhla Crosshair', NakhlaOverlay -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -and $_.Path.StartsWith($dist, [StringComparison]::OrdinalIgnoreCase) } |
    Stop-Process -Force
Start-Sleep -Milliseconds 300

Write-Host '== Overlay core (C++) ==' -ForegroundColor Cyan
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'build-mingw.ps1')
if ($LASTEXITCODE -ne 0) { exit 1 }
Copy-Item $overlayExe $dist -Force

if (-not $CoreOnly) {
    Write-Host ''
    Write-Host '== Settings UI (Avalonia) ==' -ForegroundColor Cyan

    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        Write-Host 'dotnet SDK not found. Install with: winget install --id Microsoft.DotNet.SDK.10'
        exit 1
    }

    # No lingering MSBuild / compiler server processes after the build.
    dotnet publish $csproj -c Release -o $dist --nologo -v quiet `
        --disable-build-servers -nodeReuse:false -p:UseSharedCompilation=false
    if ($LASTEXITCODE -ne 0) { Write-Host 'UI build failed.'; exit 1 }

    # The assembly name has no space (avares:// URIs need that); the exe people
    # launch does. A single-file bundle can be renamed freely.
    Move-Item (Join-Path $dist 'NakhlaCrosshair.exe') (Join-Path $dist $uiExe) -Force

    # Skia and HarfBuzz ship native symbol files as runtime assets; they are ~100 MB
    # and serve no purpose in a release drop.
    Get-ChildItem $dist -Filter '*.pdb' | Remove-Item -Force
}

if ($Portable) {
    $distConfig = Join-Path $dist 'config.ini'
    if (-not (Test-Path $distConfig)) { Copy-Item 'config.ini' $distConfig }
}

if ($Package) {
    if ($CoreOnly) { Write-Host '-Package needs the UI; drop -CoreOnly.'; exit 1 }

    # Same layout as the 1.0 zip: the exes at the root. No config.ini on purpose:
    # unpacking over an existing install must not reset the user's settings.
    $release = Join-Path $PSScriptRoot 'release'
    $stage = Join-Path $release 'stage'
    Remove-Item $release -Recurse -Force -ErrorAction SilentlyContinue
    # Flat on purpose: Windows PowerShell's Compress-Archive writes sub-folders with
    # backslashes, which some unzip tools mishandle.
    New-Item -ItemType Directory -Force -Path $stage | Out-Null
    Copy-Item (Join-Path $dist $uiExe), (Join-Path $dist $overlayExe), 'LICENSE', 'README.md' $stage
    Copy-Item 'ui\Assets\Fonts\OFL-*.txt' $stage

    $zipName = "Nakhla-Crosshair-$version-win64.zip"
    $zip = Join-Path $release $zipName
    Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zip -CompressionLevel Optimal
    Remove-Item $stage -Recurse -Force

    $hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    Set-Content -Path (Join-Path $release 'SHA256SUMS.txt') -Value "$hash  $zipName" -Encoding ascii
    Write-Host "Packaged release\$zipName" -ForegroundColor Green
}

Write-Host ''
Write-Host "Done (v$version). Output in $dist" -ForegroundColor Green
Get-ChildItem $dist -Filter '*.exe' | ForEach-Object {
    '{0,-24} {1,8:N0} KB' -f $_.Name, ($_.Length / 1KB)
}
