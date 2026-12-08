# Streaming en directo: HLS frente a WebRTC

Taller de las Unidades G y H de **Arquitectura y Servicios de Internet** (Máster, Universidad de Burgos, 2026).

Autor: Noel Del Río González

## Qué es

Análisis del streaming en directo (caso Twitch) desde la calidad de servicio: ancho de banda, latencia, jitter,
pérdidas, buffering y adaptación de calidad. La demostración emite un directo con un reloj en milisegundos y lo sirve a
la vez por HLS clásico, LL-HLS y WebRTC, y mide el retraso real de cada uno.

## Contenido

| Carpeta | Descripción |
| --- | --- |
| `demo/` | Emisor y transcodificador con FFmpeg, servidor MediaMTX, servidor web con token bucket y las páginas de comparación y de métricas |
| `diagramas/` | Los tres diagramas de draw.io (`.drawio` y `.png`) |
| `presentacion/` | Las diapositivas en PDF, con la bibliografía |

## Qué enseña la demo

| Parte | Qué hace |
| --- | --- |
| Emisor | Genera un vídeo 1080p con la hora en milisegundos y un código de barras, y lo envía por RTMP como haría OBS |
| MediaMTX | Recibe el directo y lo sirve por LL-HLS (partes de 200 ms) y por WebRTC, con control de admisión (2 espectadores WebRTC como mucho) y métricas en formato Prometheus |
| Transcodificador | Crea la escalera de calidades (1080p, 720p y 360p) en HLS clásico, con trozos de 4 s |
| Servidor web | Entrega el HLS clásico como una CDN y simula una red lenta con un token bucket |
| `comparar.html` | Los tres vídeos a la vez, con el retraso medido, la calidad, el buffer, las paradas, el jitter y las pérdidas |
| `metricas.html` | Espectadores conectados y tráfico, leídos de las métricas de MediaMTX |

## Cómo arrancar la demo

Hace falta Windows, Python 3, [MediaMTX 1.21.2](https://github.com/bluenviron/mediamtx/releases) y
[FFmpeg 9.0.2](https://www.gyan.dev/ffmpeg/builds/). Se copian `mediamtx.exe` y `ffmpeg.exe` en `demo/herramientas/` (o
se dejan en el PATH) y se hace doble clic en `demo/ARRANCAR-DEMO.bat`. A los 20 segundos se abren las dos páginas en el
navegador:

- http://localhost:8100/comparar.html
- http://localhost:8100/metricas.html

Para pararlo todo, `demo/PARAR-DEMO.bat`.

## Resultados medidos

| Camino | Retraso |
| --- | --- |
| HLS clásico | 15,9 s |
| LL-HLS | 0,78 s |
| WebRTC | 76 ms (jitter 4 ms, 0 paquetes perdidos) |

## Licencia

MIT. `demo/web/hls.min.js` es [hls.js](https://github.com/video-dev/hls.js), con licencia Apache 2.0.
