# DPH 安装脚本：在桌面创建 DPH 快捷方式（图标来自 assets\dph-app.ico）
$root = $PSScriptRoot
$desktop = [Environment]::GetFolderPath('Desktop')
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut((Join-Path $desktop 'DPH.lnk'))
$sc.TargetPath = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
$sc.Arguments = '-NoExit -NoProfile -ExecutionPolicy Bypass -File "' + (Join-Path $root 'start-dph.ps1') + '"'
$sc.WorkingDirectory = $root
$sc.IconLocation = (Join-Path $root 'assets\dph-app.ico') + ',0'
$sc.Description = '启动 DPH（DeepSeek Harness）：未运行时启动服务并打开界面；已运行时直接打开界面'
$sc.Save()
Write-Host "[DPH] 桌面快捷方式已创建: $desktop\DPH.lnk"
Write-Host "[DPH] 双击即可启动；想换图标就替换 assets\dph-app.ico 后重新运行本脚本"
