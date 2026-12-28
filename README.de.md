# EVERYWARD

[English](README.md) · Deutsch

*Die Welt wird, wohin du gehst.*

### [▶ Im Browser spielen](https://kaveyro.github.io/everyward/?lang=de)

[![Everyward](docs/title.jpg)](https://kaveyro.github.io/everyward/?lang=de)

Eine begehbare Fantasiewelt. Sie beginnt als leeres Papier. Deine Bewegung bringt sie zur Welt, und jede der acht Himmelsrichtungen ist eine andere Wahrheit desselben Ortes.

| | | |
|---|---|---|
| ![Nord](docs/north.jpg) | ![Ost](docs/east.jpg) | ![Süd](docs/south.jpg) |
| ![Nordost](docs/northeast.jpg) | ![Südost](docs/southeast.jpg) | ![Südwest](docs/southwest.jpg) |
| ![Nordwest](docs/northwest.jpg) | ![West](docs/west.jpg) | ![Planet](docs/planet.jpg) |
| ![Innen](docs/inside.jpg) | | |

## Starten
- **Browser:** [kaveyro.github.io/everyward](https://kaveyro.github.io/everyward/?lang=de), 69 MB, am besten mit Tastatur, Maus und einer ordentlichen Grafikkarte. Handy und Tablet bekommen Touch-Steuerung und niedrige Grafik, geprüft ist das bisher nur auf einem nachgestellten Handy. Stockt es, hilft `G` oder `?quality=low` in der Adresse. Dort gibt es weniger Gras und keine Spiegelungen, Kontaktschatten und Nebelstrahlen aus dem Bildraum.
- **Windows, volle Grafik:** [Everyward-windows.zip](https://github.com/kaveyro/everyward/releases/latest) (224 MB) laden, entpacken, `Everyward.exe` starten und mit `L` auf Deutsch umschalten. Installiert wird nichts. Nötig ist eine Grafikkarte mit Vulkan. Das Programm ist nicht signiert, deshalb kann Windows vor dem ersten Start warnen.
- **Aus dem Quelltext:** Godot 4.8 nach `C:\Godot` legen und `Start Everyward.bat` doppelklicken.

`T` startet den Rundflug, im Browser hat er auch einen eigenen Knopf auf der Startseite.

| | Name | Gelände | Bauwerk | Tier |
|---|---|---|---|---|
| **Nord** | Das Schweigen | Gipfel, gefrorene Fjorde, Nordlicht | Eiskathedrale | Mantas |
| **Ost** | Das Erwachen | Terrassen, Seen, fliegende Inseln | Pagode mit Torii-Wegen | Wal mit Kirschgarten |
| **Süd** | Die Glut | Lavaschollen, Vulkane, Sonnenfinsternis | Ring mit gefangener Sonne | Glutdrache |
| **West** | Die Tiefe | Meeresboden ohne Wasser, Leuchtpilze | Schneckenpalast | Mutterquallen |
| **Nordost** | Das Tauen | Sinterterrassen voller Schmelzwasser, Halo mit Nebensonnen | Glasgarten | Papierkraniche |
| **Südost** | Das Verglühen | Weizen, roter Ahorn, gebänderte Tafelberge, Himmelslaternen | Weltenbaum, die Wendeltreppe trägt | Phönix |
| **Südwest** | Der Abgrund | Kissenlava, Glutgräben, Schwarze Raucher | Leviathan-Gerippe mit schlagendem Herz, begehbar | Laternenfisch |
| **Nordwest** | Der Traum | Sternenspiegel, gefrorene Wellen, hängende Dörfer | Dreimaster im Wellenkamm, das Deck trägt | Narwale |
| **Oben** | | Das Land rollt sich zu einem kleinen Planeten zusammen | | |
| **Innen** | | Der Horizont schließt sich über dir, in der Mitte hängt eine Sonne | | |

Eine Richtung zählt, wenn du etwa eine Sekunde lang bis auf 17 Grad genau in sie gehst. Dazwischen bleibt die Welt, wie sie ist, nur auf dem leeren Papier zählt die nächstgelegene Richtung.

Fliegst du innen in die Sonne, stülpt sich die Welt nach außen und du stehst über dem Planeten.

Der Atlas im Menü füllt sich beim Gehen: acht Welten, ihre Bauwerke und Tiere, der kleine Planet und die Hohlwelt, zusammen 26 Entdeckungen. Die Raute über dem Kompass zeigt zum nächsten Bauwerk, das du noch nicht kennst. In bekannte Welten kannst du aus dem Atlas zurückreisen. Der Fotomodus hält die Welt an und lässt die Kamera frei fliegen, Bilder landen in `Bilder/Everyward`, im Browser bei den Downloads, beim Start aus dem Quelltext in `bilder/`.

## Rundflug
![Rundflug](docs/tour.jpg)

`T` startet einen Flug von viereinhalb Minuten ohne einen einzigen Schnitt: vom leeren Papier durch alle acht Welten, durch Bilderrahmen in die Galerie und wieder hinaus, hinauf zum kleinen Planeten, in die Hohlwelt und zurück. Er hat eine eigene Musik, in der jede neue Welt und jeder Rahmen auf einen Schlag fällt.

Beweg dich, und du übernimmst genau dort, wo die Kamera ist. Die Pfeiltasten (Controller: LB / RB) springen zwischen den Kapiteln, mit der Maus siehst du dich um, `Esc` bringt dich dorthin zurück, wo du gestartet bist. Entdeckungen zählt der Rundflug nicht.

## Gemalte Welt
Die Welt ist gemalt. Jede Richtung hat ihre eigene Schule: Romantik im Norden, Impressionismus im Osten, Expressionismus im Süden, Jugendstil im Westen, Farbholzschnitt im Nordosten, Pointillismus im Südosten, Barock im Südwesten und eine Sternennacht im Nordwesten. Von oben ist der Planet ein Mosaik, die Hohlwelt ein Glasfenster. `B` schaltet die Farbe aus und wieder an, auch im Fotomodus; so sieht die Welt auf den zehn kleinen Bildern oben aus. In den Einstellungen lässt sich ein Stil überall festhalten, `B` merkt ihn sich.

| | | |
|---|---|---|
| ![Romantik](data/galerie/w0.webp) | ![Impressionismus](data/galerie/b1.webp) | ![Expressionismus](data/galerie/w2.webp) |
| ![Jugendstil](data/galerie/w3.webp) | ![Farbholzschnitt](data/galerie/w4.webp) | ![Pointillismus](data/galerie/w5.webp) |
| ![Barock](data/galerie/w6.webp) | ![Sternennacht](data/galerie/b7.webp) | ![Mosaik](data/galerie/oben.webp) |

## Galerie
![Galerie](docs/gallery.jpg)

`V` öffnet einen achteckigen Saal mit einer Wand je Richtung. Dort hängt jede der 26 Entdeckungen als Gemälde. Was du noch nicht gefunden hast, ist nur eine Bleistiftskizze. Nach dem Fund malt sich das Bild fertig, sobald du es ansiehst. Deine letzten vier Bilder aus dem Fotomodus stehen auf den Staffeleien.

Fertige Gemälde leben. Geh näher heran und das Bild beginnt sich zu bewegen: Wale ziehen vorbei, Lava fließt, und die Welt dahinter ist zu hören. Geh zur Seite und du schaust hinein wie durch ein Fenster. Geh einfach weiter: Du trittst ohne Schnitt durch den Rahmen und stehst in dieser Landschaft, noch ein paar Sekunden lang gemalt.

![Ein Rahmen in der Landschaft](docs/frame.jpg)

Der Rahmen bleibt hinter dir im Freien stehen. Durch ihn siehst du den Saal und kannst wieder hineingehen. `Esc` in der Galerie bringt dich dorthin zurück, wo du sie betreten hast.

## Steuerung
| Aktion | Tastatur | Controller |
|---|---|---|
| Gehen, in Blickrichtung fliegen | WASD | linker Stick |
| Springen, zweimal: abheben, halten: steigen | Leertaste | A / RT |
| Sinken; am Boden halten: ins Innere | Strg oder C | B / LT |
| Schneller | Umschalt | RB / linken Stick drücken |
| Flug an/aus | F | Y |
| Rundflug an/aus, jede Bewegung übernimmt | T | Select |
| Rundflug: voriges, nächstes Kapitel | ← → | LB / RB |
| Menü: Einstellungen, Atlas, Vollbild | Esc | Start |
| Atlas | M | Steuerkreuz unten |
| Gemalte Welt an/aus | B | Steuerkreuz rechts |
| Galerie an/aus | V | Steuerkreuz links |
| Fotomodus | P | X |
| Grafikstufe, Sprache | G, L | |
| Vollbild, Steuerung | F11, H | Steuerkreuz hoch |
| Bild speichern (Windows) | F12 | |

Touch: Der linke Daumen geht, weiter hinausgeschoben läuft er. Rechts wischen zum Umsehen. Die zwei Pfeile heben ab und sinken, die Striche oben rechts öffnen das Menü.

## Aufbau
- `blender/gelaende.py`: acht Gelände von 2048 × 2048 m auf gemeinsamer Grundform, nahtlos gekachelt, mit Regen-Erosion. `bash blender/gelaende.sh sued` rechnet nur eine Wahrheit neu.
- `blender/wesen.py` + `kit.py`: alle Modelle in drei Detailstufen. Jeder Ast und Stein trägt Drehpunkt und Geburtszeit, Umgebungslicht ist in Cycles gebacken. `bash blender/wesen.sh baum bau` baut einzelne Gruppen. Die Skripte legen auch `blender/szenen/*.blend` zum Ansehen an, diese Dateien liegen nicht im Repository.
- `blender/wesen2.py`: dasselbe für die vier Mischwelten, Gruppen mit einer 2 am Ende (`bash blender/wesen.sh bau2`).
- `blender/texturen.py`, `blender/klang.py`: Bodenschichten, Blattkarten, Klangflächen. Es werden keine fremden Dateien benutzt.
- `shaders/welt.gdshaderinc`: die Regeln der Welt. `wahrheit()` sagt, was an einem Ort gerade gilt, `biege()` krümmt die Ebene zum Planeten oder zur Hohlwelt. `scripts/welt.gd` rechnet dieselbe Höhe für den Spieler nach. Änderungen immer an beiden Stellen machen. Nummern: 0–3 Nord, Ost, Süd, West; 4–7 Nordost, Südost, Südwest, Nordwest; 8 noch ungeboren. Die Gewichte stecken in zwei Vektoren (`W`, `V`).
- `scripts/texte.gd`: alle sichtbaren Texte auf Englisch und Deutsch.
- `shaders/malen.gdshaderinc`: die gemalte Welt, ein Durchgang über das fertige Bild. Die Striche sitzen in einem Raster, das an der Welt hängt, deshalb bleiben sie beim Gehen liegen. `malen.gdshader` benutzt es unter Windows, `malen_web.gdshader` im Browser.
- `scripts/durchgang.gd`: die lebenden Gemälde. Eine zweite Kamera rechnet die Welt hinter dem nächsten Bild mit; am Rahmen stehen beide Kameras am selben Ort und tauschen die Rollen. `shaders/tor.gdshader` zeigt den Saal in dem Rahmen, der in der Landschaft stehen bleibt.
- `blender/galerie.py`: der Saal mit in Cycles gebackenem Licht, nach `data/galerie/saal.bin`. `scripts/galerie.gd`, `shaders/saal*` und `gemaelde.gdshader` zeigen ihn. `bash tests/gemaelde.sh male` malt die Bilder aus dem Spiel heraus, ihre Standpunkte stehen in `data/galerie/ansichten.json`.
- `scripts/finger.gd`: Touch-Steuerung.
- `scripts/menue.gd`: Menü, Atlas, Fotomodus und Vollbild, `scripts/zeile.gd` zeichnet eine Menüzeile, `scripts/einstellungen.gd` sichert Einstellungen und Entdeckungen in `user://everyward.cfg`.
- `scripts/spieler.gd`: Bewegung, und wann eine Richtung als eindeutig gilt (`_richtung`).
- `data/rundflug.json`: das Drehbuch des Rundflugs in Takten zu drei Sekunden: Kamerabahn, neue Welten, Tiere, Rahmen. `scripts/film.gd` spielt es ab, `blender/musik.py` komponiert die Musik aus derselben Datei.

## Browserfassung
Der Browser rechnet mit Godots Compatibility-Renderer. Himmel, Dunst und Farben kommen dort aus einem eigenen Durchgang (`shaders/ausgabe.gdshader`), damit beide Fassungen gleich aussehen.
- `bash web/bauen.sh` baut nach `web/seite`, `bash web/bauen.sh daten` packt auch Gelände und Netze neu. Braucht `web_nothreads_*.zip` aus Godots Export-Vorlagen in `web/vorlagen`.
- `node web/shader.mjs` schneidet alle Shaderprogramme mit. Die Seite übersetzt sie beim Laden gleichzeitig, sonst dauert der Start unter Windows 40 statt 11 Sekunden. **Nach jeder Änderung an Shadern oder Licht neu laufen lassen**, dabei muss `web/seite` auf Port 8426 ausgeliefert werden (`python -m http.server 8426 -d web/seite`).
- `bash web/windows.sh` baut die Fassung zum Herunterladen für Windows. Braucht `windows_release_x86_64.exe` aus denselben Export-Vorlagen.
- `bash web/veroeffentlichen.sh` legt `web/seite` auf den Zweig `gh-pages`.

## Prüfen
- `node tests/browser.mjs "http://localhost:8426/index.html?args=melden" --ablauf=tests/bedienung.mjs --vorab=tests/lauscher.js` bedient die Browserfassung in einem eigenen Chrome, ohne `--ablauf` misst es Ladezeit und Bildrate.
- `tests/finger.mjs` (mit `--handy --gross=844x390`) bedient die Touch-Steuerung auf einem nachgestellten Handy, `tests/sonder.mjs` prüft Hintergrund-Tab und verlorene Grafikkarte, beide über `--ablauf`.
- `tests/streif.gd` nimmt zufällige Orte in allen Welten auf, `bash tests/punkte.sh` sucht darin schwarze Punkte.
- `bash tests/browseralle.sh [Adresse]` führt alle Browsertests unsichtbar aus.
- Kein Test berührt die echte Maus oder den Fokus: Godot-Tests laufen auf einem eigenen, unsichtbaren Desktop (`tests/abseits.ps1`), Browsertests spielen die Mauserfassung nur vor (`tests/mausattrappe.js`). `pwsh -File tests/mauswache.ps1 Programm Argumente` prüft das und bricht einen Test ab, der es doch tut.
- `bash tests/menue.sh` bedient Menü, Atlas, Fotomodus, Rundflug, gemalte Welt, Galerie und lebende Gemälde mit echten Tasten und Mausklicks und reist zu jedem Ort.
- `bash tests/durchgang.sh w1 e0 innen` geht durch Gemälde und zurück, macht Bilder und misst, wie stark sich das Bild am Rahmen ändert.
- `bash tests/saal.sh alles bild:0,5.2,0,4` macht ein Bild in der Galerie, `tests/ruhe.gd` misst, wie stark die Pinselstriche beim Gehen flimmern.
- `bash tests/web.sh` stellt beide Renderer in allen acht Welten nebeneinander.
- `bash tests/bild.sh name:wahrheit,x,hoehe,z,blick,neigung` legt ein Bild in `shots/` ab und nennt Bildzeit und Dreiecke.
- `bash tests/film.sh 0,1 4,5` nimmt Abschnitte des Rundflugs gleichzeitig als Entwurf auf, `bash tests/film.sh fertig` den ganzen Film. `python tests/flug.py` prüft Tempo, Drehung und Abstände der Kamerabahn, ohne das Spiel zu starten, `tests/takt.gd` misst Bildzeiten, `tests/punkte.sh` findet ungültige schwarze Pixel.
- `bash tests/spiel.sh` spielt Gehen, Richtungswechsel, Flug, Innenwelt, Ausbruch und die begehbaren Bauwerke durch, in drei Teilen gleichzeitig.

## Fremde Bestandteile
[Godot Engine](https://godotengine.org) (MIT) und die Schrift [Fraunces](https://github.com/undercasetype/Fraunces) (OFL 1.1). Alle Lizenztexte: [web/quelle/licenses.txt](web/quelle/licenses.txt).
