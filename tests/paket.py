# Entpackt web/seite/daten.bin mit demselben Skript wie der Browser und vergleicht mit data/. Ergebnis bleibt in web/zwischen/daten.
import subprocess, numpy as np, glob, struct, os, sys
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
js = "const fs=require('fs'),z=require('zlib'),e=require('./web/quelle/entpacken.js');const t=Date.now(),b=z.gunzipSync(fs.readFileSync('web/seite/daten.bin'));const a=b.buffer.slice(b.byteOffset,b.byteOffset+b.length);fs.mkdirSync('web/zwischen/daten/netze',{recursive:true});const t1=Date.now();let s=0;e(a,(n,d)=>{s+=d.length;fs.writeFileSync('web/zwischen/daten/'+n,d)});console.log('gunzip ms',t1-t,'entpacken+schreiben ms',Date.now()-t1,'MB',(s/1e6).toFixed(1))"
print(subprocess.run(['node', '-e', js], capture_output=True, text=True, check=True).stdout.strip()); D = 'web/zwischen/daten/'; ok = True
for f in ('hoehe', 'hoehe2'): a, b = np.fromfile(f'data/{f}.bin', np.float32), np.fromfile(D + f + '.bin', np.float32); m = float(abs(a - b).max()); print(f, 'groesster Fehler m', round(m, 4)); ok &= m < .005
for f in ('maske', 'maske2'): a, b = np.fromfile(f'data/{f}.bin', np.uint8).astype(int), np.fromfile(D + f + '.bin', np.uint8).astype(int); m = int(abs(a - b).max()); print(f, 'groesster Fehler', m); ok &= m <= 3
F = {}
for p in glob.glob('data/netze/*.netz'):
    x, y = open(p, 'rb').read(), open(D + 'netze/' + os.path.basename(p), 'rb').read(); assert len(x) == len(y) and x[:8] == y[:8], p; nv, ni = struct.unpack('<ii', x[:8]); o = 8
    for n, c in (('Ort', 3), ('Normale', 3), ('Farbe', 4), ('uv', 2), ('uv2', 2), ('Zusatz', 4)): F[n] = max(F.get(n, 0), float(abs(np.frombuffer(x, np.float32, nv * c, o) - np.frombuffer(y, np.float32, nv * c, o)).max())); o += nv * c * 4
    ok &= x[o:] == y[o:]
print({k: round(v, 5) for k, v in F.items()}, '\nPAKET GUT' if ok and F['Ort'] < .01 else '\nPAKET FEHLERHAFT')
