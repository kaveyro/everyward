// Laedt gepacktes Programm und Daten, legt sie in Godots Dateisystem und startet die Welt.
(() => {
  const $ = id => document.getElementById(id), merk = (k, v) => { try { return v === undefined ? localStorage.getItem(k) : localStorage.setItem(k, v); } catch (e) { return null; } }, lang = new URLSearchParams(location.search).get('lang') || merk('everyward-lang'), de = lang === 'de', stufe = new URLSearchParams(location.search).get('quality'), finger = matchMedia('(pointer: coarse)').matches && !matchMedia('(any-pointer: fine)').matches;
  const T = de ? {
    motto: 'Die Welt wird, wohin du gehst. Acht Richtungen, acht Welten.', laden: m => `Lädt: ${m}`, falten: 'Die Welt wird entfaltet …', malen: (a, b) => `Farben werden gemischt: ${a} / ${b}`, los: 'Losgehen', rund: 'Rundflug ansehen', fertig: 'Bereit',
    voll: 'Im Vollbild', tasten: [['WASD + Maus', 'gehen und umsehen'], ['Leertaste zweimal', 'abheben'], ['C', 'sinken'], ['T', 'Rundflug an und aus'], ['Esc', 'Menü']],
    fuss: '<a href="?lang=en">English</a> &nbsp;·&nbsp; <a href="https://github.com/kaveyro/everyward">Quelltext</a> &nbsp;·&nbsp; mit Ton &nbsp;·&nbsp; <a href="licenses.txt">Lizenzen</a>', handy: m => `Lädt ${m} MB, am besten im WLAN. Am Computer sieht die Welt am schönsten aus.`, trotzdem: 'Welt laden', drehen: 'Dreh dein Gerät quer', weg: 'Die Grafikkarte hat die Welt verloren. Neu laden hilft.', neu: 'Neu laden', griffe: [['Linker Daumen', 'gehen'], ['Rechts wischen', 'umsehen'], ['Pfeil hoch zweimal', 'abheben'], ['Striche oben rechts', 'Menü, Rundflug']],
    fehlt: 'Dieser Browser kann die Welt nicht darstellen: ', fehler: 'Das Laden ist fehlgeschlagen: ' } : {
    motto: 'The world becomes where you go. Eight directions, eight worlds.', laden: m => `Loading: ${m}`, falten: 'Unfolding the world …', malen: (a, b) => `Mixing colours: ${a} / ${b}`, los: 'Start walking', rund: 'Watch the tour', fertig: 'Ready',
    voll: 'In fullscreen', tasten: [['WASD + mouse', 'walk and look around'], ['Space twice', 'take off'], ['C', 'descend'], ['T', 'guided tour on and off'], ['Esc', 'menu']],
    fuss: '<a href="?lang=de">Deutsch</a> &nbsp;·&nbsp; <a href="https://github.com/kaveyro/everyward">Source code</a> &nbsp;·&nbsp; with sound &nbsp;·&nbsp; <a href="licenses.txt">Licences</a>', handy: m => `Loads ${m} MB, best on Wi-Fi. The world looks its best on a computer.`, trotzdem: 'Load the world', drehen: 'Turn your device sideways', weg: 'The graphics card has lost the world. Reloading helps.', neu: 'Reload', griffe: [['Left thumb', 'walk'], ['Swipe on the right', 'look around'], ['Arrow up twice', 'take off'], ['Lines at the top right', 'menu, guided tour']],
    fehlt: 'This browser cannot show the world: ', fehler: 'Loading failed: ' };
  window.spracheMerken = l => merk('everyward-lang', l); if (lang) spracheMerken(de ? 'de' : 'en');
  // Vollbild fuer die ganze Seite. Wo der Browser es erlaubt, kommt Esc dabei als Taste im Spiel an, statt das Vollbild zu beenden.
  window.vollbild = () => { const d = document; if (d.fullscreenElement) return d.exitFullscreen(); return d.documentElement.requestFullscreen?.({ navigationUI: 'hide' })?.then(() => finger ? screen.orientation?.lock?.('landscape') : navigator.keyboard?.lock?.(['Escape']))?.catch(() => {}); };
  addEventListener('keydown', e => { if (e.key === 'F11') { e.preventDefault(); e.stopImmediatePropagation(); if (!e.repeat) vollbild(); } }, true);
  document.documentElement.lang = de ? 'de' : 'en'; $('motto').textContent = T.motto; $('fuss').innerHTML = T.fuss; $('drehen').textContent = T.drehen;
  // Im Hintergrund schweigen: Der Browser haelt dort nur das Bild an, der Ton liefe weiter.
  const toene = []; if (window.AudioContext) { const Echt = window.AudioContext; window.AudioContext = class extends Echt { constructor(...a) { super(...a); toene.push(this); } }; }
  document.addEventListener('visibilitychange', () => { for (const t of toene) if (document.hidden) { if (t.state === 'running') { t.still = true; t.suspend(); } } else if (t.still) { t.still = false; t.resume(); } });
  // Die Musik zum Rundflug spielt die Seite selbst: laeuft neben dem Bild her und stockt nicht mit ihm. scripts/film.gd steuert sie.
  let musik; window.MUSIK = { ab: s => { if (!musik) return; musik.currentTime = s; musik.play().catch(() => {}); }, ort: () => musik && !musik.paused && !musik.seeking && musik.readyState > 1 ? musik.currentTime : -1, laut: v => { if (musik) musik.volume = Math.min(Math.max(v, 0), 1); }, aus: () => { if (musik) { musik.pause(); musik.still = false; } } };
  document.addEventListener('visibilitychange', () => { if (!musik) return; if (document.hidden) { if (!musik.paused) { musik.still = true; musik.pause(); } } else if (musik.still) { musik.still = false; musik.play().catch(() => {}); } });
  // Geht die Grafikkarte verloren (Treiber, Ruhezustand, wenig Speicher), sagt die Startseite, was hilft.
  addEventListener('webglcontextlost', e => { if (e.target !== $('canvas')) return; e.preventDefault(); e.stopImmediatePropagation(); document.exitPointerLock?.(); $('start').classList.remove('weg'); $('start').inert = false; stand(T.weg); $('voll').hidden = $('rund').hidden = true; const b = $('los'); b.textContent = T.neu; b.hidden = false; b.onclick = () => location.reload(); b.focus(); }, true);
  for (const [a, b] of finger ? T.griffe : T.tasten) { const t = document.createElement('dt'), d = document.createElement('dd'); t.textContent = a; d.textContent = b; $('tasten').append(t, d); }
  const stand = s => { $('stand').textContent = s; }, balken = w => { $('balken').firstElementChild.style.width = w * 100 + '%'; $('balken').setAttribute('aria-valuenow', Math.round(w * 100)); };
  const gl = document.createElement('canvas').getContext('webgl2');
  if (!gl || typeof DecompressionStream === 'undefined') { $('balken').hidden = true; stand(T.fehlt + (gl ? 'DecompressionStream' : 'WebGL 2')); return; }
  const halb = !gl.getExtension('OES_texture_float_linear'); gl.getExtension('WEBGL_lose_context')?.loseContext();

  const GROESSE = window.PAKETE, summe = Object.values(GROESSE).reduce((a, b) => a + b, 0); let da = 0;
  // gzip selbst entpacken: GitHub Pages liefert .bin und .pck sonst ungepackt aus
  const hole = async name => {
    const r = await fetch(name); if (!r.ok) throw new Error(name + ' ' + r.status);
    const zaehler = new TransformStream({ transform(c, k) { da += c.byteLength; balken(Math.min(da / summe, 1) * .8); stand(T.laden(`${(da / 1e6).toFixed(0)} / ${(summe / 1e6).toFixed(0)} MB`)); k.enqueue(c); } });
    return new Response(r.body.pipeThrough(zaehler).pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();
  };
  const T0 = performance.now(), zeit = n => { (window.ZEITEN ||= {})[n] = Math.round(performance.now() - T0); };
  // Windows uebersetzt Shader langsam und Godot wartet auf jeden einzeln. Hier alle auf einmal, Godot findet sie dann im Zwischenspeicher des Browsers.
  const shader = async () => {
    if (new URLSearchParams(location.search).has('ohneshader')) return;
    try {
      const { e: erw, z, p } = JSON.parse(new TextDecoder().decode(await hole('shader.bin'))), g = document.createElement('canvas').getContext('webgl2', { alpha: false, antialias: false }); for (const e of g.getSupportedExtensions()) if (erw.includes(e)) g.getExtension(e);      // genau Godots Auswahl, sie gehoert zum Schluessel des Zwischenspeichers
      const K = g.getExtension('KHR_parallel_shader_compile'); if (!K) return;
      const baue = ({ q, a, t }) => { const o = g.createProgram(); q.forEach((s, i) => { const h = g.createShader(i ? g.FRAGMENT_SHADER : g.VERTEX_SHADER); g.shaderSource(h, s.map(n => z[n]).join('\n')); g.compileShader(h); g.attachShader(o, h); }); for (const [i, n] of a) g.bindAttribLocation(o, i, n); if (t) g.transformFeedbackVaryings(o, t[0], t[1]); g.linkProgram(o); return o; }, l = p.filter(x => !x.s).map(baue); nachher = async () => {      // die Malprogramme: danach malt sich die Welt selbst an (malt_schon in scripts/welt.gd)
        const t1 = performance.now(); g.SPAET = p.filter(x => x.s).map(baue); while (performance.now() - t1 < 60000 && g.SPAET.some(o => !g.getProgramParameter(o, K.COMPLETION_STATUS_KHR))) await new Promise(r => setTimeout(r, 200)); window.FARBEN = true; zeit('farben'); };
      const t0 = performance.now(); let n = 0; while (n < l.length && performance.now() - t0 < 60000) { await new Promise(r => setTimeout(r, 60)); n = l.filter(o => g.getProgramParameter(o, K.COMPLETION_STATUS_KHR)).length; if (alles) { stand(T.malen(n, l.length)); balken(.8 + .15 * n / l.length); } }
      const kaputt = l.filter(o => !g.getProgramParameter(o, g.LINK_STATUS)).length; if (kaputt) console.warn(`Shader-Vorlauf: ${kaputt} von ${l.length} fehlerhaft`); zeit('shader'); return g;
    } catch (e) { console.warn('Shader-Vorlauf uebersprungen', e); }
  }; let alles = false, nachher = () => { window.FARBEN = true; }; window.FARBEN = false;
  const lade = async () => {
    $('balken').hidden = false; $('los').hidden = true;
    const vorlauf = shader(); const [wasm, pck, daten] = await Promise.all([hole('index.wasm.gz.bin'), hole('index.pck.gz.bin'), hole('daten.bin')]); zeit('geladen'); alles = true; window.VORLAUF = await vorlauf;      // festhalten, sonst raeumt der Browser die Programme weg
    // Godot fragt nach index.wasm: aus dem Speicher antworten
    const echt = window.fetch; window.fetch = (u, o) => String(u && u.url || u).split('?')[0].endsWith('index.wasm') ? Promise.resolve(new Response(wasm, { headers: { 'Content-Type': 'application/wasm' } })) : echt(u, o);
    stand(T.falten); await new Promise(r => setTimeout(r, 50));
    const args = ['--main-pack', 'index.pck', '--', de ? 'lang=de' : 'lang=en']; if (stufe in { low: 0, medium: 1, high: 2 }) args.push('stufe=' + { low: 0, medium: 1, high: 2 }[stufe]); if (halb) args.push('halb'); if (finger) args.push('finger'); const mehr = new URLSearchParams(location.search).get('args'); if (mehr) args.push(...mehr.split(','));
    const m = new Engine(Object.assign({}, GODOT_CONFIG, { args, mainPack: 'index.pck', canvas: $('canvas'), focusCanvas: false }));
    await m.init('index'); zeit('wasm'); m.copyToFS('index.pck', pck); entpacken(daten, (n, d) => { if (n === 'rundflug.ogg') musik = new Audio(URL.createObjectURL(new Blob([d], { type: 'audio/ogg' }))); else m.copyToFS('/daten/' + n, d); }); zeit('entpackt'); balken(.97); await new Promise(r => setTimeout(r, 50));
    await m.start({ args }); zeit('gestartet'); balken(1); setTimeout(() => nachher(), 1500); stand(T.fertig); $('balken').hidden = true;
    const los = $('los'), voll = $('voll'), rund = $('rund'); rund.textContent = T.rund; rund.hidden = false; los.textContent = T.los; los.hidden = false; los.focus(); voll.textContent = T.voll; voll.hidden = !document.fullscreenEnabled;
    los.onclick = voll.onclick = rund.onclick = e => { window.DRIN = e.currentTarget === rund ? 2 : 1; $('start').classList.add('weg'); $('start').inert = true; $('canvas').focus(); if (e.currentTarget === voll) vollbild(); if (!finger) try { const p = $('canvas').requestPointerLock(); p && p.catch && p.catch(() => {}); } catch (e) {} };
  };
  const start = () => lade().catch(e => { console.error(e); $('balken').hidden = true; stand(T.fehler + (e && e.message || e)); });
  if (finger) { $('balken').hidden = true; stand(T.handy(Math.round(summe / 1e6))); const b = $('los'); b.textContent = T.trotzdem; b.hidden = false; b.onclick = start; }
  else start();
})();
