# Verkleinert data/ fuer den Browser: quantisieren, Differenzen, Bytes nach Stellen sortieren, gzip -> web/zwischen/daten.bin (web/bauen.sh teilt es)
# web/quelle/entpacken.js macht daraus wieder genau die Dateien, die das Spiel liest.
import numpy as np, struct, json, gzip, glob, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
teile, liste = [], []
def dazu(b): teile.append(b); return len(b)
def ebenen(q, n): return b''.join(((q >> (8 * i)) & 255).astype(np.uint8).tobytes() for i in range(n))
def spalte(a, stufen):                              # eine Zahlenspalte -> [min, schritt, bytes je wert]
    lo, hi = float(a.min()), float(a.max()); s = (hi - lo) / stufen or 1.; q = np.round((a.astype(np.float64) - lo) / s).astype(np.int64); n = 1 if stufen < 256 else 2
    dazu(ebenen(np.diff(q, prepend=0) & (256 ** n - 1), n)); return [lo, s, n]
def flaeche(q, n):                                  # zweidimensionale Vorhersage: links + oben - linksoben
    p = np.zeros((q.shape[0] + 1, q.shape[1] + 1), np.int64); p[1:, 1:] = q; dazu(ebenen((p[1:, 1:] - p[1:, :-1] - p[:-1, 1:] + p[:-1, :-1]) & (256 ** n - 1), n))
G = 128                                             # Hoehenstufen je Meter
for f in ('hoehe', 'hoehe2'):
    a = np.fromfile(f'data/{f}.bin', np.float32).reshape(2048, 2048, 4)
    for c in range(4): flaeche(np.round(a[..., c].astype(np.float64) * G).astype(np.int64), 2)
    liste.append({'n': f + '.bin', 't': 'hoehe', 'g': G})
for f in ('maske', 'maske2'):
    a = np.fromfile(f'data/{f}.bin', np.uint8).reshape(2048, 2048, 4).astype(np.int64)
    a = np.minimum((a + 2) // 4 * 4, 255)           # 64 Stufen genuegen, der Shader mischt weich
    for c in range(4): flaeche(a[..., c], 1)
    liste.append({'n': f + '.bin', 't': 'maske'})
for p in sorted(glob.glob('data/netze/*.netz')):
    b = open(p, 'rb').read(); nv, ni = struct.unpack('<ii', b[:8]); o = 8; sp = []
    for c, stufen in ((3, 65535), (3, 1023), (4, 255), (2, 4095), (2, 4095), (4, 16383)):
        a = np.frombuffer(b, np.float32, nv * c, o).reshape(nv, c); o += nv * c * 4; sp.append([spalte(a[:, i], stufen) for i in range(c)])
    d = np.diff(np.frombuffer(b, np.int32, ni, o).astype(np.int64), prepend=0); dazu(ebenen(np.where(d < 0, -2 * d - 1, 2 * d), 3))
    liste.append({'n': 'netze/' + os.path.basename(p), 't': 'netz', 'nv': nv, 'ni': ni, 's': sp})
os.makedirs('web/zwischen', exist_ok=True)
def bild(i): z = f'web/zwischen/boden{i}.webp'; subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', f'data/boden{i}.png', '-c:v', 'libwebp', '-quality', '90', '-compression_level', '6', z], check=True); return z
def ton(p): z = 'web/zwischen/' + os.path.basename(p)[:-4] + '.ogg'; subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', p, '-c:a', 'libvorbis', '-q:a', '4', z], check=True); return z
with ThreadPoolExecutor(8) as ex: roh = list(ex.map(bild, range(6))) + list(ex.map(ton, sorted(glob.glob('data/klang/*.wav')))) + ['data/klang/rundflug.ogg']
for z in roh: liste.append({'n': os.path.basename(z), 't': 'roh', 'l': dazu(open(z, 'rb').read())})
k = json.dumps(liste, separators=(',', ':')).encode(); k += b' ' * (-len(k) % 4)
alles = struct.pack('<I', len(k)) + k + b''.join(teile); z = gzip.compress(alles, 9, mtime=0)
os.makedirs('web/zwischen', exist_ok=True); open('web/zwischen/daten.bin', 'wb').write(z)
pos = 0; summe = {}
print('entpackt MB %.1f  gepackt MB %.1f' % (len(alles) / 1e6, len(z) / 1e6)); print('Toene MB %.1f  Bodenbilder MB %.1f' % (sum(os.path.getsize(x) for x in roh if x.endswith('ogg')) / 1e6, sum(os.path.getsize(x) for x in roh if x.endswith('webp')) / 1e6))
