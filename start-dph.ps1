# DPH 一键启动器（便携版）：放到任意目录即可用，工作区 = 本脚本所在目录
$ErrorActionPreference = 'Continue'
$root = $PSScriptRoot
Set-Location $root

# 控制台窗口标题：一眼认出 DPH
try { $Host.UI.RawUI.WindowTitle = 'DPH - DeepSeek Harness' } catch {}

$port = 3080
$base = "http://127.0.0.1:$port"

# ① 端口已占用：说明已有实例在跑，直接打开界面（防止双击图标把第二个实例撞死在端口上）
if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
    Write-Host "[DPH] 检测到已有实例正在运行（$base），直接打开界面..."
    Start-Process $base
    exit 0
}

# ② 定位 dsh（npx 缓存目录哈希会随升级变化，动态找最新的）
$npxRoot = Join-Path $env:LOCALAPPDATA 'npm-cache\_npx'
$dshCmd = Get-ChildItem $npxRoot -Directory -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    ForEach-Object { Join-Path $_.FullName 'node_modules\.bin\dsh.cmd' } |
    Where-Object { Test-Path $_ } |
    Select-Object -First 1
if (-not $dshCmd) {
    Write-Host "[DPH] 未找到 dsh 命令，请先执行一次: npx @deepseek-ai/dsh web"
    Read-Host "按回车退出"
    exit 1
}

Write-Host "[DPH] 正在启动 DeepSeek Harness，就绪后自动打开浏览器（Ctrl+C 停止）..."

# ③ 后台看门狗：轮询首页直到 200 后打开浏览器
Start-Process powershell -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', (Join-Path $root 'open-browser-when-ready.ps1') | Out-Null

# ④ 前台启动服务（日志留在本窗口，Ctrl+C 即停）
& $dshCmd web
