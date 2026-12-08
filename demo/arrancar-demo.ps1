$demo = $PSScriptRoot
function Puerto($p) { [bool](Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue) }
function Responde($url) { try { Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 3 | Out-Null; $true } catch { $false } }

$mediamtx = if (Test-Path "$demo\herramientas\mediamtx.exe") { '.\herramientas\mediamtx.exe' } else { 'mediamtx' }
if (-not (Puerto 1935)) {
    Start-Process conhost.exe -WorkingDirectory $demo -ArgumentList "cmd /k title MediaMTX (no cerrar) && $mediamtx mediamtx.yml"
}
if (-not (Puerto 8100)) {
    Start-Process conhost.exe -WorkingDirectory $demo -ArgumentList 'cmd /k python servidor_web.py'
}
for ($s = 0; $s -lt 30 -and -not (Puerto 1935); $s += 1) { Start-Sleep 1 }
Start-Process conhost.exe -WorkingDirectory $demo -ArgumentList 'powershell -NoProfile -ExecutionPolicy Bypass -File .\emisor.ps1'
Start-Process conhost.exe -WorkingDirectory $demo -ArgumentList 'powershell -NoProfile -ExecutionPolicy Bypass -File .\transcodificador.ps1'

Write-Host 'Esperando a los primeros trozos HLS...'
for ($s = 0; $s -lt 60 -and -not (Responde 'http://localhost:8100/hls/master.m3u8'); $s += 2) { Start-Sleep 2 }
Start-Sleep 8
Start-Process 'http://localhost:8100/comparar.html'
Start-Process 'http://localhost:8100/metricas.html'
