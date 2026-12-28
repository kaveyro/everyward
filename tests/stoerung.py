# Lokaler Server, der stoert: daten1.bin bleibt beim ersten Abruf nach 3 MB stehen, daten2.bin reisst ab, index.pck antwortet erst mit 503. python tests/stoerung.py   dann node tests/browser.mjs "http://localhost:8427/index.html"
import http.server, os, time
class H(http.server.SimpleHTTPRequestHandler):
    gesehen = set()
    def __init__(s, *a): super().__init__(*a, directory='web/seite')
    def log_message(s, *a): pass
    def do_GET(s):
        n = s.path.split('?')[0].split('/')[-1]; erst = n not in H.gesehen; H.gesehen.add(n)
        if n == 'index.pck.gz.bin' and erst: s.send_error(503); print('503', n, flush=True); return
        if n in ('daten1.bin', 'daten2.bin') and erst:
            b = open('web/seite/' + n, 'rb').read(); s.send_response(200); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b[:3000000]); s.wfile.flush(); print('stoert', n, flush=True)
            if n == 'daten1.bin': time.sleep(40)
            s.close_connection = True; return
        if n in ('daten1.bin', 'daten2.bin', 'index.pck.gz.bin'): print('zweiter Abruf', n, flush=True)
        super().do_GET()
http.server.ThreadingHTTPServer(('127.0.0.1', 8427), H).serve_forever()
