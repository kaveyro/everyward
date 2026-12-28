// Startet ein eigenes, unsichtbares und stummes Firefox mit leerem Profil (WebDriver BiDi): node tests/firefox.mjs [adresse]   Bilder shots/ff*.jpg
import { spawn } from 'node:child_process'; import { mkdtempSync, writeFileSync, rmSync } from 'node:fs'; import { tmpdir } from 'node:os'; import { join } from 'node:path';
const adresse = process.argv[2] || 'http://localhost:8426/index.html?args=melden', port = 9900 + Math.floor(Math.random() * 90), profil = mkdtempSync(join(tmpdir(), 'everyward-ff-')), warte = ms => new Promise(r => setTimeout(r, ms));
writeFileSync(join(profil, 'user.js'), ['media.volume_scale", "0.0"', 'browser.shell.checkDefaultBrowser", false', 'datareporting.policy.dataSubmissionEnabled", false', 'app.update.enabled", false', 'privacy.reduceTimerPrecision", false'].map(z => `user_pref("${z});`).join('\n'));
const p = spawn('C:/Program Files/Mozilla Firefox/firefox.exe', ['--headless', '--no-remote', '--profile', profil, `--remote-debugging-port=${port}`, '--width', '1600', '--height', '900', 'about:blank'], { stdio: 'ignore' });
setTimeout(() => { console.log('ZEITGRENZE'); p.kill(); process.exit(2); }, 110000).unref(); let gut = true;
const pruefe = (n, w, x = '') => { console.log((w ? 'ok    ' : 'FEHLER ') + n, x); gut &&= !!w; };
try {
  let ws; for (let i = 0; i < 80 && !ws; i++) { await warte(250); ws = await new Promise(r => { const w = new WebSocket(`ws://127.0.0.1:${port}/session`); w.onopen = () => r(w); w.onerror = () => r(null); }); }
  let id = 0; const offen = new Map(), log = []; ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { offen.get(d.id)?.(d); offen.delete(d.id); } else if (d.method === 'log.entryAdded' && ['error', 'warn'].includes(d.params.level)) log.push(d.params.text); };
  const ruf = (method, params = {}) => new Promise(r => { offen.set(++id, r); ws.send(JSON.stringify({ id, method, params })); }); await ruf('session.new', { capabilities: {} }); await ruf('session.subscribe', { events: ['log.entryAdded'] });
  const context = (await ruf('browsingContext.getTree')).result.contexts[0].context; await ruf('browsingContext.setViewport', { context, viewport: { width: 1600, height: 900 } });
  const js = async a => { const r = (await ruf('script.evaluate', { expression: `(async()=>JSON.stringify(await (${a})))()`, target: { context }, awaitPromise: true, userActivation: true })).result; return r?.type === 'success' && r.result.value !== undefined ? JSON.parse(r.result.value) : undefined; };
  const foto = async n => { const r = await ruf('browsingContext.captureScreenshot', { context, format: { type: 'image/jpeg', quality: .85 } }); if (r.result) writeFileSync(`shots/${n}.jpg`, Buffer.from(r.result.data, 'base64')); };
  const taste = async (k, dauer) => ruf('input.performActions', { context, actions: [{ type: 'key', id: 'k', actions: [{ type: 'keyDown', value: k }, { type: 'pause', duration: dauer }, { type: 'keyUp', value: k }] }] });
  const t0 = Date.now(); await ruf('browsingContext.navigate', { context, url: adresse, wait: 'complete' }); let da = false; while (!da && Date.now() - t0 < 60000) { await warte(300); da = await js(`!!document.querySelector('#los') && !document.querySelector('#los').hidden`); }
  pruefe('laedt', da, `${((Date.now() - t0) / 1000).toFixed(1)} s ${JSON.stringify(await js('window.ZEITEN'))} ${da ? '' : await js(`document.querySelector('#stand').textContent`)}`);
  console.log('Grafik:', await js(`(()=>{const g=document.createElement('canvas').getContext('webgl2');return g?g.getParameter(g.RENDERER):'kein WebGL2'})()`));
  for (let i = 0; i < 60 && !await js('window.FARBEN'); i++) await warte(300); await warte(7000); await foto('ff0'); pruefe('Startseite lebt', await js(`document.querySelector('#start').classList.contains('lebt')`));
  await js(`document.querySelector('#los').click()`); await warte(1500); await foto('ff1'); await taste('w', 3500); await warte(300); await foto('ff2'); const l = await js('window.LAGE'); pruefe('gehen, Welt entsteht', l && l.jetzt === 1 && l.x > -10, `Welt ${l?.jetzt}, x ${l?.x}`); pruefe('gemalt', l && l.farbe > .9);
  await taste(' ', 60); await warte(120); await taste(' ', 1500); await foto('ff3'); pruefe('abheben', (await js('window.LAGE'))?.fliegt);
  console.log('Bilder je Sekunde:', await js(`new Promise(r=>{let n=0;const t=performance.now();const f=()=>{n++;performance.now()-t<4000?requestAnimationFrame(f):r(Math.round(n/4))};requestAnimationFrame(f)})`));
  const l2 = [...new Set(log)]; if (l2.length) console.log('Konsole:\n' + l2.slice(0, 8).join('\n').slice(0, 1500)); await ruf('browser.close');
} catch (e) { console.log('FEHLER', e.message); gut = false; }
await warte(1200); p.kill(); await warte(300); try { rmSync(profil, { recursive: true, force: true }); } catch {} process.exit(gut ? 0 : 1);
