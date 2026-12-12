# Chat App 启动脚本
# 自动建立 ADB 端口转发并启动 Flutter

param([string]$BaseUrl = 'http://localhost:3000')

$adb = 'C:\Users\sjh\AppData\Local\Android\Sdk\platform-tools\adb.exe'

Write-Host "[1/2] 建立 ADB 端口转发..." -ForegroundColor Cyan
$adbOut = & $adb devices 2>$null | Out-String
if ($adbOut -match '(?m)^\S+\s+device\s*$') {
    & $adb reverse tcp:3000 tcp:3000 | Out-Null
    Write-Host "  adb reverse 3000 -> 3000  成功" -ForegroundColor Green
} else {
    Write-Host "  未检测到设备，跳过 adb reverse" -ForegroundColor Yellow
}

Write-Host "[2/2] 启动 Flutter（APP_BASE_URL=$BaseUrl）..." -ForegroundColor Cyan
flutter run --dart-define=APP_BASE_URL=$BaseUrl --dart-define=USE_ADB_REVERSE=true
