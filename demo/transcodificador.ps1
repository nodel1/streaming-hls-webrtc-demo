param([switch]$Gpu)

$modo = if ($Gpu) { 'GPU (NVENC)' } else { 'CPU (libx264)' }
$Host.UI.RawUI.WindowTitle = "Transcodificador $modo (no cerrar)"
Set-Location $PSScriptRoot
$ffmpeg = if (Test-Path '.\herramientas\ffmpeg.exe') { (Resolve-Path '.\herramientas\ffmpeg.exe').Path } else { 'ffmpeg' }
$salida = ($PSScriptRoot -replace '\\', '/') + '/web/hls'

if ($Gpu) {
    $codec = @('-c:v', 'h264_nvenc', '-preset', 'p4', '-rc', 'cbr', '-forced-idr', '1')
} else {
    $codec = @('-c:v', 'libx264', '-preset', 'veryfast', '-sc_threshold', '0')
}
$tasas = @('-b:v:0', '5000k', '-maxrate:v:0', '5000k', '-bufsize:v:0', '10000k',
           '-b:v:1', '2500k', '-maxrate:v:1', '2500k', '-bufsize:v:1', '5000k',
           '-b:v:2', '600k', '-maxrate:v:2', '600k', '-bufsize:v:2', '1200k',
           '-g', '60', '-keyint_min', '60', '-pix_fmt', 'yuv420p')
$hls = @('-f', 'hls', '-hls_time', '4', '-hls_list_size', '6',
         '-hls_flags', 'delete_segments+independent_segments+program_date_time+temp_file',
         '-master_pl_name', 'master.m3u8', '-var_stream_map', 'v:0,name:1080p v:1,name:720p v:2,name:360p',
         '-hls_segment_filename', "$salida/%v/seg%05d.ts", "$salida/%v/index.m3u8")

while ($true) {
    Remove-Item "$salida\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Transcodificando con $modo. Si dice que no encuentra la emision, es que el emisor aun no ha empezado."
    & $ffmpeg -hide_banner -loglevel warning -stats -i 'rtmp://localhost:1935/directo' `
        -/filter_complex filtro_escalera.txt -map '[v0]' -map '[v1]' -map '[v2]' @codec @tasas @hls
    Start-Sleep 3
}
