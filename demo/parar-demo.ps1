$demo = $PSScriptRoot
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*emisor.ps1*' -or $_.CommandLine -like '*transcodificador.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Get-CimInstance Win32_Process -Filter "Name='ffmpeg.exe'" | Where-Object { $_.CommandLine -like '*filtro_emisor*' -or $_.CommandLine -like '*filtro_escalera*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Get-Process mediamtx -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Get-CimInstance Win32_Process -Filter "Name='python.exe'" | Where-Object { $_.CommandLine -like '*servidor_web.py*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
foreach ($t in 'MediaMTX (no cerrar)', 'Servidor web de la demo (no cerrar)', 'Emisor (no cerrar)', 'Transcodificador') {
    Get-Process | Where-Object { $_.MainWindowTitle -like "*$t*" } | Stop-Process -Force -ErrorAction SilentlyContinue
}
Remove-Item (Join-Path $demo 'web\hls\*') -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'Demo parada.'
