# DPH 看门狗：等待服务就绪（首页返回 200）后打开浏览器
for ($i = 0; $i -lt 90; $i++) {
    try {
        $r = Invoke-WebRequest 'http://127.0.0.1:3080/' -UseBasicParsing -TimeoutSec 2
        if ($r.StatusCode -eq 200) {
            Start-Process 'http://127.0.0.1:3080'
            exit 0
        }
    } catch {
        # 还没就绪，继续等
    }
    Start-Sleep 1
}
