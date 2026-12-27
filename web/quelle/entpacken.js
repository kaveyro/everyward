// Gegenstueck zu web/packen.py: macht aus daten.bin (schon entgzippt) wieder die Dateien des Spiels.
function entpacken(puffer, schreib) {
  const u8 = new Uint8Array(puffer), kl = new DataView(puffer).getUint32(0, true), liste = JSON.parse(new TextDecoder().decode(u8.subarray(4, 4 + kl)));
  let o = 4 + kl; const N = 2048;
  const flaeche = (n, ziel, versatz, faktor) => {           // links + oben - linksoben
    const q = new Uint16Array(N * N), m = n === 1 ? 255 : 65535, vz = n === 2;
    for (let j = 0, i = 0; j < N; j++) for (let k = 0; k < N; k++, i++) {
      const d = n === 1 ? u8[o + i] : u8[o + i] | u8[o + N * N + i] << 8;
      const v = (d + (k ? q[i - 1] : 0) + (j ? q[i - N] : 0) - (k && j ? q[i - N - 1] : 0)) & m; q[i] = v; ziel[i * 4 + versatz] = vz ? (v << 16 >> 16) * faktor : v;
    }
    o += N * N * n;
  };
  for (const e of liste) {
    if (e.t === 'roh') { schreib(e.n, u8.slice(o, o + e.l)); o += e.l; }
    else if (e.t === 'hoehe') { const z = new Float32Array(N * N * 4); for (let c = 0; c < 4; c++) flaeche(2, z, c, 1 / e.g); schreib(e.n, new Uint8Array(z.buffer)); }
    else if (e.t === 'maske') { const z = new Uint8Array(N * N * 4); for (let c = 0; c < 4; c++) flaeche(1, z, c, 1); schreib(e.n, z); }
    else {
      const nv = e.nv, ni = e.ni, z = new ArrayBuffer(8 + nv * 72 + ni * 4), kopf = new Int32Array(z, 0, 2), f = new Float32Array(z, 8, nv * 18), ix = new Int32Array(z, 8 + nv * 72, ni); kopf[0] = nv; kopf[1] = ni; let b = 0;
      for (const g of e.s) { const c = g.length; for (let s = 0; s < c; s++) { const [lo, st, n] = g[s], m = n === 1 ? 255 : 65535; let q = 0; for (let i = 0; i < nv; i++) { q = (q + (n === 1 ? u8[o + i] : u8[o + i] | u8[o + nv + i] << 8)) & m; f[b + i * c + s] = lo + q * st; } o += nv * n; } b += nv * c; }
      let q = 0; for (let i = 0; i < ni; i++) { const d = u8[o + i] | u8[o + ni + i] << 8 | u8[o + 2 * ni + i] << 16; q += d & 1 ? -(d + 1 >> 1) : d >> 1; ix[i] = q; } o += ni * 3;
      schreib(e.n, new Uint8Array(z));
    }
  }
}
if (typeof module !== 'undefined') module.exports = entpacken;
