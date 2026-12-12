# Clean Flutter build cache and re-fetch dependencies
# Usage: powershell -ExecutionPolicy Bypass -File script/clean_get.ps1

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

Write-Host "[1/2] flutter clean ..." -ForegroundColor Cyan
flutter clean
if ($LASTEXITCODE -ne 0) {
    Write-Host "flutter clean failed, exit code: $LASTEXITCODE" -ForegroundColor Red
    exit $LASTEXITCODE
}
Write-Host "  flutter clean done" -ForegroundColor Green

Write-Host "[2/2] flutter pub get ..." -ForegroundColor Cyan
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "flutter pub get failed, exit code: $LASTEXITCODE" -ForegroundColor Red
    exit $LASTEXITCODE
}
Write-Host "  flutter pub get done" -ForegroundColor Green

Write-Host "Clean and pub get finished. Run 'flutter run' now." -ForegroundColor Green
