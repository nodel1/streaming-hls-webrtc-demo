import json, os, threading, time
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

PUERTO = 8100
WEB = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'web')


class TokenBucket:
    def __init__(self):
        self.kbps, self.tokens, self.ultimo = 0, 0.0, time.monotonic()
        self.cerrojo = threading.Lock()

    def cambia(self, kbps):
        with self.cerrojo:
            self.kbps, self.tokens, self.ultimo = kbps, 0.0, time.monotonic()

    def espera(self, n):
        while True:
            with self.cerrojo:
                if self.kbps <= 0:
                    return
                ritmo = self.kbps * 1000 / 8
                capacidad = max(16384, ritmo / 4)
                ahora = time.monotonic()
                self.tokens = min(capacidad, self.tokens + (ahora - self.ultimo) * ritmo)
                self.ultimo = ahora
                if self.tokens >= n:
                    self.tokens -= n
                    return
                falta = (n - self.tokens) / ritmo
            time.sleep(min(falta, 0.05))


CUBO = TokenBucket()


class Manejador(SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=WEB, **k)

    def end_headers(self):
        self.send_header('Cache-Control', 'no-cache')
        self.send_header('Access-Control-Allow-Origin', '*')
        super().end_headers()

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == '/limite':
            CUBO.cambia(int(parse_qs(url.query).get('kbps', ['0'])[0]))
            print(f'Red limitada a {CUBO.kbps} kbit/s' if CUBO.kbps else 'Red sin límite')
        if url.path in ('/limite', '/estado'):
            cuerpo = json.dumps({'kbps': CUBO.kbps}).encode()
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Content-Length', str(len(cuerpo)))
            self.end_headers()
            self.wfile.write(cuerpo)
            return
        super().do_GET()

    def copyfile(self, origen, destino):
        lento = self.path.endswith('.ts')
        while True:
            bloque = origen.read(16384)
            if not bloque:
                break
            if lento:
                CUBO.espera(len(bloque))
            destino.write(bloque)

    def log_message(self, *a):
        pass


if __name__ == '__main__':
    os.system('title Servidor web de la demo (no cerrar)')
    print(f'Servidor web de la demo en http://localhost:{PUERTO}/comparar.html')
    ThreadingHTTPServer(('', PUERTO), Manejador).serve_forever()
