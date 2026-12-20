param(
  [switch]$SkipFrontend,
  [switch]$RebuildBackend,
  [string]$Device,
  [string]$BaseUrl = 'http://localhost:3000',
  [string]$VolcAppId = '',
  [string]$VolcChannel = 'android',
  [string]$VolcHost = '',
  [switch]$VolcDebug
)

# Chat App 一键启动：PostgreSQL + 6 个 Spring Boot 微服务 + Flutter 前端
# 运行方式：powershell -ExecutionPolicy Bypass -File D:\WorkSpace\Flutter\chat\chat-front\script\start-all.ps1

$ErrorActionPreference = 'Stop'

$scriptDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$root         = Split-Path -Parent (Split-Path -Parent $scriptDir)   # chat 项目根目录
$backendRoot  = Join-Path $root 'chat-backend-java'
$frontendRoot = Join-Path $root 'chat-front'

$javaExe    = 'E:\env\java\bin\java.exe'
$mavenCmd   = 'E:\env\maven\bin\mvn.cmd'
$pgBin      = 'E:\SDK\PostgreSQL\bin'
$pgData     = 'E:\SDK\PostgreSQL\data'
$flutterCmd = 'E:\IDE\Flutter\flutter\bin\flutter.bat'
$adbExe     = 'C:\Users\sjh\AppData\Local\Android\Sdk\platform-tools\adb.exe'

$dbName = 'chat_app'
$dbUser = 'postgres'
$dbPass = 'postgres'

# 服务名 -> 端口（auth 先启动，Flyway 建表；gateway 最后启动）
$services = @(
  @{ name = 'chat-auth-service';    port = 3001 },
  @{ name = 'chat-user-service';    port = 3002 },
  @{ name = 'chat-message-service'; port = 3003 },
  @{ name = 'chat-game-service';    port = 3004 },
  @{ name = 'chat-video-service';   port = 3005 },
  @{ name = 'chat-gateway';         port = 3000 }
)

function Write-Step([string]$text) { Write-Host "`n=== $text ===" -ForegroundColor Cyan }
function Write-Ok([string]$text)   { Write-Host "  OK  $text" -ForegroundColor Green }
function Write-Skip([string]$text) { Write-Host "  SKIP $text" -ForegroundColor Yellow }
function Assert-Path([string]$path, [string]$label) {
  if (-not (Test-Path -LiteralPath $path)) { throw "找不到 $label：$path" }
}

function Test-Port([int]$port) {
  return [bool](Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
}
function Wait-Port([int]$port, [int]$timeoutSec = 90) {
  $deadline = (Get-Date).AddSeconds($timeoutSec)
  while ((Get-Date) -lt $deadline) {
    if (Test-Port $port) { return $true }
    Start-Sleep -Seconds 2
  }
  return $false
}

Write-Step '0/4 前置检查'
Assert-Path $javaExe    'Java 21'
Assert-Path $mavenCmd   'Maven'
Assert-Path "$pgbin\pg_ctl.exe"     'pg_ctl'
Assert-Path "$pgbin\psql.exe"       'psql'
Assert-Path "$pgbin\createdb.exe"   'createdb'
Assert-Path "$pgData\PG_VERSION"    'PostgreSQL 数据目录'
Assert-Path $backendRoot '后端目录'
Write-Ok '路径检查通过'

# ffmpeg：上传视频时重封装分片 MP4，避免 Android 播放器拖动进度条跳回开头
$ffmpegExe = $env:VIDEO_FFMPEG_PATH
if (-not $ffmpegExe) {
  $ffmpegCmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
  if ($ffmpegCmd) { $ffmpegExe = $ffmpegCmd.Source }
}
if (-not $ffmpegExe) {
  $pythonCmd = Get-Command python -ErrorAction SilentlyContinue
  if ($pythonCmd) {
    try {
      $candidate = & $pythonCmd.Source -c "import imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe())" 2>$null
      if ($candidate -and (Test-Path -LiteralPath $candidate)) { $ffmpegExe = $candidate.Trim() }
    } catch { }
  }
}
if ($ffmpegExe -and (Test-Path -LiteralPath $ffmpegExe)) {
  $env:VIDEO_FFMPEG_PATH = $ffmpegExe
  Write-Ok "视频规范化 ffmpeg: $ffmpegExe"
} else {
  Write-Skip '未找到 ffmpeg，上传视频将跳过规范化（分片 MP4 可能无法拖动进度条）'
}

Write-Step '1/4 启动 PostgreSQL'
& "$pgbin\pg_isready.exe" -h 127.0.0.1 -p 5432 -q 2>$null
$pgReady = ($LASTEXITCODE -eq 0)
if ($pgReady) {
  Write-Skip 'PostgreSQL 已在运行（5432）'
} else {
  Write-Host '  正在启动 PostgreSQL...' -ForegroundColor Gray
  & "$pgbin\pg_ctl.exe" -D $pgData -l (Join-Path $pgData 'pg_start.log') -w start
  if ($LASTEXITCODE -ne 0) { throw 'PostgreSQL 启动失败，请查看 E:\SDK\PostgreSQL\data\pg_start.log' }
  Write-Ok 'PostgreSQL 已启动'
}

Write-Step '2/4 确认数据库 chat_app'
$env:PGPASSWORD = $dbPass
try {
  $exists = & "$pgbin\psql.exe" -h 127.0.0.1 -U $dbUser -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$dbName'" 2>$null
  if ($exists -eq '1') {
    Write-Skip "数据库 $dbName 已存在"
  } else {
    & "$pgbin\createdb.exe" -h 127.0.0.1 -U $dbUser $dbName | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "创建数据库 $dbName 失败" }
    Write-Ok "数据库 $dbName 已创建"
  }
} finally {
  Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
}

Write-Step '3/4 启动后端服务（6 个）'
$jars = foreach ($s in $services) { Join-Path $backendRoot "$($s.name)\target\$($s.name)-1.0.0.jar" }
$missing = @($jars | Where-Object { -not (Test-Path -LiteralPath $_) })
if ($RebuildBackend -or $missing.Count -gt 0) {
  Write-Host '  正在编译后端（mvn clean package -DskipTests）...' -ForegroundColor Gray
  Push-Location $backendRoot
  try { & $mavenCmd clean package -DskipTests } finally { Pop-Location }
  if ($LASTEXITCODE -ne 0) { throw '后端编译失败' }
  Write-Ok '后端编译完成'
} else {
  Write-Skip 'jar 已存在，跳过编译（需要重新编译请加 -RebuildBackend）'
}

$started = @()
foreach ($s in $services) {
  if (Test-Port $s.port) {
    Write-Skip "$($s.name) 端口 $($s.port) 已被监听，跳过"
    continue
  }
  $jar = Join-Path $backendRoot "$($s.name)\target\$($s.name)-1.0.0.jar"
  $p = Start-Process -FilePath $javaExe -ArgumentList @('-jar', "`"$jar`"") -WorkingDirectory $backendRoot -WindowStyle Normal -PassThru
  $started += "$($s.name) PID=$($p.Id)"
  Write-Ok "$($s.name) 启动中 (端口 $($s.port), PID $($p.Id))"
  # auth 服务负责 Flyway 建表，等它就绪后再启动其他服务
  if ($s.name -eq 'chat-auth-service') {
    if (-not (Wait-Port 3001 120)) { throw 'chat-auth-service 120 秒内未就绪，请检查启动窗口日志' }
    Write-Ok 'auth 服务就绪（Flyway 建表完成）'
  } else {
    Start-Sleep -Seconds 2
  }
}

Write-Host "`n  等待网关端口 3000..." -ForegroundColor Gray
if (-not (Wait-Port 3000 90)) { throw '网关 90 秒内未在 3000 监听，请检查后端服务窗口' }
$listening = @(3000..3005 | Where-Object { Test-Port $_ })
Write-Ok "监听中的端口：$($listening -join ', ')"
Write-Ok "已启动服务：$($started -join '; ')"

if (-not $SkipFrontend) {
  Write-Step '4/4 启动 Flutter 前端'
  Assert-Path $flutterCmd 'Flutter SDK'
  if ($BaseUrl -match 'localhost|127\.0\.0\.1' -and (Test-Path -LiteralPath $adbExe)) {
    $adbOut = & $adbExe devices 2>$null | Out-String
    if ($adbOut -match '(?m)^\S+\s+device\s*$') {
      & $adbExe reverse tcp:3000 tcp:3000 | Out-Null
      Write-Ok 'adb reverse tcp:3000 -> 3000'
    } else {
      Write-Skip '未检测到已连接的 Android 设备，跳过 adb reverse'
    }
  } elseif ($BaseUrl -match 'localhost|127\.0\.0\.1') {
    Write-Skip '未找到 adb.exe，跳过 adb reverse'
  }
  $args = @('run', "--dart-define=APP_BASE_URL=$BaseUrl", '--dart-define=USE_ADB_REVERSE=true')
  if ($VolcAppId) {
    $args += @("--dart-define=VOLC_APP_ID=$VolcAppId", "--dart-define=VOLC_CHANNEL=$VolcChannel")
    if ($VolcHost) { $args += "--dart-define=VOLC_HOST=$VolcHost" }
    if ($VolcDebug) { $args += "--dart-define=VOLC_DEBUG=true" }
    Write-Ok "火山引擎埋点已启用（APP_ID=$VolcAppId）"
  }
  if ($Device) { $args += @('-d', $Device) }
  Start-Process -FilePath $flutterCmd -ArgumentList $args -WorkingDirectory $frontendRoot -WindowStyle Normal
  Write-Ok "Flutter 已在新窗口启动（APP_BASE_URL=$BaseUrl）"
} else {
  Write-Step '4/4 前端已跳过 (-SkipFrontend)'
}

Write-Step '完成'
Write-Host "  后端入口: http://localhost:3000" -ForegroundColor White
Write-Host "  接口文档: http://localhost:3000/swagger-ui.html" -ForegroundColor White
Write-Host "  停止服务: 关闭各服务窗口，或结束对应 java.exe 进程" -ForegroundColor White
