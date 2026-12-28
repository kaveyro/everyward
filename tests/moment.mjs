// Grosse Momente im Browser: node tests/browser.mjs "http://localhost:8426/index.html?args=melden,moment=2-4" --ablauf=tests/moment.mjs --vorab=tests/lauscher.js
export default async ({ js, klick, foto, warte }) => {
  let gut = true; const pruefe = (n, w, x = '') => { console.log((w ? 'ok    ' : 'FEHLER ') + n, x); gut &&= !!w; }, lage = () => js('window.LAGE');
  const plan = (await js('decodeURIComponent(location.search)')).match(/moment=([\d-]+)/)[1].split('-').map(Number);
  await klick(...await js(`(()=>{const r=document.querySelector('#los').getBoundingClientRect();return [r.x+r.width/2,r.y+r.height/2]})()`));
  for (const i of plan) {
    let l; for (let k = 0; k < 120 && (l = await lage()).moment !== i; k++) await warte(250); pruefe(`Moment ${i} beginnt`, l.moment === i);
    for (let k = 0; k < 60 && (l = await lage()).moment_t < 8; k++) await warte(250);
    const bps = await js(`new Promise(r=>{let n=0,max=0,v=performance.now();const t0=v,f=t=>{n++;max=Math.max(max,t-v);v=t;t-t0>3000?r([n/((t-t0)/1000),max]):requestAnimationFrame(f)};requestAnimationFrame(f)})`);
    pruefe('  laeuft fluessig', bps[0] > 25, `${bps[0].toFixed(0)} fps, laengstes Bild ${bps[1].toFixed(0)} ms`); pruefe('  Ton kommt an', await js('pegel()') > .001, (await js('pegel()')).toFixed(4)); await foto('mo' + i);
    for (let k = 0; k < 200 && (l = await lage()).moment === i; k++) await warte(250); pruefe('  endet', l.moment !== i); }
  return gut; };
