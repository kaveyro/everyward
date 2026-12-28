// Startseite mit lebender Welt und Ansichtskarten: node tests/browser.mjs "http://localhost:8426/index.html?args=melden" --ablauf=tests/karte.mjs
export default async ({ js, foto, warte, tipp, halt }) => {
  let gut = true; const pruefe = (n, w, x = '') => { console.log((w ? 'ok    ' : 'FEHLER ') + n, x); gut &&= !!w; }, lage = () => js('window.LAGE'); let l;
  const lebt = () => js(`document.querySelector('#start').classList.contains('lebt')`), bereit = async () => { for (let i = 0; i < 160 && !await js(`!!window.LAGE && !!document.querySelector('#los') && !document.querySelector('#los').hidden`); i++) await warte(250); };
  for (let i = 0; i < 60 && !await lebt(); i++) await warte(300); l = await lage(); pruefe('Startseite lebt', await lebt() && l.film);
  await js(`document.querySelector('#los').click()`); await warte(900); l = await lage(); pruefe('Losgehen: leeres Papier', !l.film && l.jetzt === 8 && Math.abs(l.x + 20) < .1 && l.funde.length === 0);
  await halt('w', 1); await warte(1500); await halt('w', 0); await warte(300); l = await lage(); pruefe('erste Welt ist gemalt', l.jetzt === 1 && l.farbe > .5, `Welt ${l.jetzt}, Farbe ${l.farbe}`);
  await tipp('k'); await warte(300); const h = await js('location.hash'), a = await lage(); pruefe('K schreibt die Ansicht in die Adresse', /^#v=1,0,0,/.test(h), h);
  await js('location.reload()'); await warte(1500); await bereit(); await warte(500); l = await lage(); pruefe('Karte: gleicher Ort, gleicher Blick', l.jetzt === 1 && Math.hypot(l.x - a.x, l.z - a.z) < .3 && Math.abs(l.gier - a.gier) < .01, `${l.x} ${l.z}`);
  pruefe('Karte: eigener Text', /sent you/.test(await js(`document.querySelector('#motto').textContent`))); await js(`document.querySelector('#rund').click()`); await warte(700); pruefe('Karte: Rundflug geht trotzdem', (await lage()).film);
  await js(`location.hash = '#v=99,1e9,0,NaN,<b>,1,1,1,1,1,1,1,1'`); await warte(1500); await bereit(); await warte(400); l = await lage(); pruefe('kaputte Karte: normaler Anfang', l.jetzt === 8 && await js(`!/sent you/.test(document.querySelector('#motto').textContent)`));
  return gut; };
