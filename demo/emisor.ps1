
$Host.UI.RawUI.WindowTitle = 'Emisor (no cerrar)'
Set-Location $PSScriptRoot
$ffmpeg = if (Test-Path '.\herramientas\ffmpeg.exe') { (Resolve-Path '.\herramientas\ffmpeg.exe').Path } else { 'ffmpeg' }

while (-not (Get-NetTCPConnection -LocalPort 1935 -State Listen -ErrorAction SilentlyContinue)) {
    Write-Host 'Esperando a MediaMTX...'; Start-Sleep 2
}

while ($true) {
    & $ffmpeg -hide_banner -loglevel warning -stats -re -f lavfi -i 'testsrc2=size=1920x1080:rate=30' `
        -/vf filtro_emisor.txt -c:v libx264 -preset veryfast -tune zerolatency -profile:v baseline `
        -b:v 6000k -maxrate 6000k -bufsize 6000k -g 30 -pix_fmt yuv420p `
        -f flv 'rtmp://localhost:1935/directo'
    Write-Host 'El emisor se ha parado; lo vuelvo a arrancar en 2 s (Ctrl+C dos veces para salir)'
    Start-Sleep 2
}
