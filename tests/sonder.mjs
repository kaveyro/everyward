// Sonderfaelle im Browser: Hintergrund-Tab schweigt, verlorene Grafikkarte erklaert sich: node tests/browser.mjs "http://localhost:8426/index.html?args=melden" --ablauf=tests/sonder.mjs --vorab=tests/lauscher.js
export default async ({ js, klick, foto, warte }) => {
  let gut = true; const pruefe = (n, w, x = '') => { console.log((w ? 'ok    ' : 'FEHLER ') + n, x); gut &&= !!w; };
  await klick(...await js(`(()=>{const r=document.querySelector('#los').getBoundingClientRect();return [r.x+r.width/2,r.y+r.height/2]})()`)); await warte(2500);
  const versteckt = v => js(`Object.defineProperty(document,'hidden',{configurable:true,get:()=>${v}});document.dispatchEvent(new Event('visibilitychange'))`), zustand = () => js('OHR.context.state');
  pruefe('Ton laeuft', await zustand() === 'running'); await versteckt(true); await warte(400); pruefe('Hintergrund: Ton schweigt', await zustand() === 'suspended', await zustand()); await versteckt(false); await warte(400); pruefe('zurueck: Ton laeuft', await zustand() === 'running');
  await js(`window.alert=t=>{window.GEMELDET=t};document.querySelector('#canvas').getContext('webgl2').getExtension('WEBGL_lose_context').loseContext()`); await warte(1200);
  pruefe('Grafik verloren: Hinweis mit Knopf', await js(`!document.querySelector('#start').classList.contains('weg') && /graphics card/.test(document.querySelector('#stand').textContent) && document.querySelector('#los').textContent==='Reload'`)); pruefe('kein Meldefenster', !await js('window.GEMELDET')); await foto('s1'); return gut; };
