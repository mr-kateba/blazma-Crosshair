# Builds the Nakhla Crosshair overlay core (NakhlaOverlay.exe).
# Use build.ps1 to build the overlay and the Avalonia settings UI together.

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$c = $null
if ($env:LLVM_MINGW_BIN) { $c = Join-Path $env:LLVM_MINGW_BIN 'g++.exe'; if (-not (Test-Path $c)) { $c = $null } }

if (-not $c) { $c = Get-ChildItem -Path "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter 'g++.exe' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName }

if (-not $c) {
    $c = Get-ChildItem -Path 'C:\mingw64\bin', 'C:\msys64\mingw64\bin', 'C:\Program Files\LLVM-MinGW\bin', 'C:\Program Files (x86)\LLVM-MinGW\bin' -Filter 'g++.exe' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
}

if (-not $c) {
    Write-Host 'No MinGW/Clang compiler found.'
    Write-Host 'Install LLVM-MinGW with: winget install --id MartinStorsjo.LLVM-MinGW.UCRT'
    exit 1
}

Write-Host "Using $c"

$bin = Split-Path $c -Parent
$windres = Join-Path $bin 'windres.exe'

# Icon, manifest and version metadata.
$res = Join-Path $env:TEMP 'nakhla-res.o'
if (Test-Path $windres) {
    & $windres -i 'src/Nakhla.rc' -o $res -O coff
    if ($LASTEXITCODE -ne 0) { Write-Host 'Resource compilation failed.'; exit 1 }
} else {
    Write-Host 'windres not found; building without icon and version info.'
    $res = $null
}

$sources = @('src/main.cpp', 'src/Config.cpp', 'src/CrosshairRenderer.cpp')
if ($res) { $sources += $res }

# -static bundles the C++ runtime into the exe. Without it the binary depends on
# libc++.dll from the toolchain, which is not present on a normal Windows install.
$flags = @(
    '-std=c++17', '-O2', '-DUNICODE', '-D_UNICODE',
    '-mwindows', '-municode', '-static',
    '-o', 'NakhlaOverlay.exe'
)

# The settings dialog now lives in the Avalonia UI, so the common-controls,
# common-dialog and DWM libraries the old in-process dialog needed are gone.
$libs = @('-lgdi32', '-lgdiplus', '-lshell32', '-luser32')

& $c ($flags + $sources + $libs)

if ($LASTEXITCODE -ne 0) {
    Write-Host 'Build failed.'
    exit 1
}

Write-Host 'Build succeeded: NakhlaOverlay.exe'
