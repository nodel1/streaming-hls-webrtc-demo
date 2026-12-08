# Streaming en directo: HLS frente a WebRTC

Taller de las Unidades G y H de **Arquitectura y Servicios de Internet** (Máster, Universidad de Burgos, 2026).

Autor: Noel Del Río González

## Qué es

Análisis del streaming en directo, con Twitch como caso real, desde la calidad de servicio. La demostración emite un
directo con un reloj y lo envía a la vez por HLS clásico, LL-HLS y WebRTC, para ver cuánto retraso tiene cada uno.

## Contenido

| Carpeta | Descripción |
| --- | --- |
| `demo/` | El emisor, el servidor de streaming y la página que compara los tres caminos |
| `diagramas/` | Los diagramas de draw.io |
| `presentacion/` | Las diapositivas en PDF |

## Cómo arrancar la demo

Hace falta Windows, Python 3, [MediaMTX](https://github.com/bluenviron/mediamtx/releases) y
[FFmpeg](https://www.gyan.dev/ffmpeg/builds/). Se copian `mediamtx.exe` y `ffmpeg.exe` en `demo/herramientas/` y se
hace doble clic en `demo/ARRANCAR-DEMO.bat`. La página se abre sola en http://localhost:8100/comparar.html. Para
pararlo todo: `demo/PARAR-DEMO.bat`.

## Licencia

MIT
