extends RefCounted
# Alle sichtbaren Texte. Englisch ist Standard, umschalten im Menue oder mit L (oder lang=de beim Start, ?lang=de im Browser).
static var sprache := "en"
const T := {
	"en": {
		"name": "EVERYWARD", "motto": "The world becomes where you go", "los": "Start walking.   Eight directions, eight truths.",
		"namen": ["NORTH", "EAST", "SOUTH", "WEST", "NORTHEAST", "SOUTHEAST", "SOUTHWEST", "NORTHWEST"],
		"titel": ["The Silence", "The Awakening", "The Embers", "The Deep", "The Thaw", "The Afterglow", "The Abyss", "The Dream"],
		"bau": ["Ice cathedral", "Pagoda", "Captured sun", "Seashell palace", "Glass garden", "World tree", "Leviathan", "Three-master"],
		"tier": ["Mantas", "Garden whale", "Ember dragon", "Mother jellyfish", "Paper cranes", "Phoenix", "Lantern fish", "Narwhals"],
		"rose": ["N", "E", "S", "W", "NE", "SE", "SW", "NW"],
		"tipp1": "Press Space twice to take off", "tipp1_f": "Tap the up arrow twice to take off", "tipp3_f": "On the ground, hold the down arrow to sink inside", "tipp2": "Fly all the way up", "tipp3": "On the ground, hold %s to sink inside", "tief": "Ctrl", "tief_web": "C",
		"innen": ["INSIDE", "The heart of the world", "Fly into the sun"], "oben": ["ABOVE", "Everything is round"], "obenkurz": "Above", "innenkurz": "Inside", "planet": "The little planet", "herz": "The hollow world",
		"stufe": ["Graphics: low", "Graphics: medium", "Graphics: high"], "stufen": ["Low", "Medium", "High"], "gesenkt": "Graphics lowered for a smoother picture",
		"rundtipp": "Move to take over     Arrow keys: chapters     Mouse: look around     Esc: back", "rundtipp_f": "Tap to take over", "ende": "%d paintings are still waiting for you", "ungemalt": "Painted world switched off for a smoother picture", "frei": "It is yours again", "klick": "Click to look around with the mouse", "gefunden": "Discovered: %s", "fertig": "You have seen everything. Thank you for walking.",
		"m_gal": "Gallery", "e_malen": "Painted world", "gemalt": "Painted world: %s", "tipp4": "B switches the painted world off and on", "tipp4_f": "Settings switch the painted world off and on", "tipp5": "V opens the gallery of your discoveries", "tipp5_f": "The menu leads to the gallery of your discoveries",
		"stile": ["By direction", "Romanticism", "Impressionism", "Expressionism", "Art Nouveau", "Woodblock print", "Pointillism", "Baroque", "Starry night", "Mosaic", "Stained glass"],
		"g_zahl": "%d of %d paintings finished", "g_hinein": "Click, Enter or keep walking to step inside", "g_hinein_f": "Tap the round button or keep walking to step inside", "g_zurueck": "Esc back", "g_zurueck_f": "Cross, top right: back", "g_geh": "Go %s to finish this painting", "g_eigen": "Your own picture", "g_leer": "Empty canvas", "g_leer2": "Pictures from photo mode (P) appear here", "g_leer2_f": "Pictures from photo mode appear here",
		"m_weiter": "Continue", "m_rund": "Guided tour", "m_atlas": "Atlas", "m_foto": "Photo mode", "m_einst": "Settings", "m_steu": "Controls", "m_neu": "Begin again", "m_ende": "Quit", "zurueck": "Back",
		"atlas_kopf": "%d of %d discovered.  Choose a place to travel there.", "reisen": "Travel", "unbekannt": "Not yet found",
		"e_stufe": "Graphics", "e_voll": "Fullscreen", "e_sicht": "Field of view", "e_bew": "Camera motion", "e_komp": "Compass", "e_bilder": "Frame rate", "e_maus": "Look speed", "e_umkehr": "Invert look", "e_laut": "Volume", "e_sprache": "Language", "e_reset": "Restore defaults", "an": "On", "aus": "Off",
		"foto": "WASD move     Space / C up, down     Wheel zoom     Q / E tilt     Click or Enter take picture     Esc back", "bild": "Saved: %s",
		"foto_f": "Left thumb moves     Right thumb looks     Round button takes the picture", "steu_f": [["Walk, fly where you look", "Left thumb", ""], ["Faster", "Push the stick further out", ""], ["Look", "Swipe on the right", ""], ["Jump, twice: take off", "Arrow up", ""], ["Descend", "Arrow down", ""], ["Go inside the world", "On the ground, hold arrow down", ""], ["End the guided tour", "Tap anywhere", ""]],
		"steu": [["Walk, fly where you look", "WASD", "Left stick"], ["Look", "Mouse", "Right stick"], ["Jump, twice: take off", "Space", "A"], ["Descend, on the ground: go inside", "%s", "B"], ["Faster", "Shift", "RB"], ["Flight on/off", "F", "Y"], ["Guided tour on/off", "T", "Select"], ["Photo mode", "P", "X"], ["Menu", "Esc", "Start"], ["Atlas", "M", "D-pad down"], ["Gallery", "V", "D-pad left"], ["Painted world on/off", "B", "D-pad right"], ["Fullscreen", "F11", ""], ["Graphics, language", "G, L", ""]]},
	"de": {
		"name": "EVERYWARD", "motto": "Die Welt wird, wohin du gehst", "los": "Geh los.   Acht Richtungen, acht Wahrheiten.",
		"namen": ["NORD", "OST", "SÜD", "WEST", "NORDOST", "SÜDOST", "SÜDWEST", "NORDWEST"],
		"titel": ["Das Schweigen", "Das Erwachen", "Die Glut", "Die Tiefe", "Das Tauen", "Das Verglühen", "Der Abgrund", "Der Traum"],
		"bau": ["Eiskathedrale", "Pagode", "Gefangene Sonne", "Schneckenpalast", "Glasgarten", "Weltenbaum", "Leviathan", "Dreimaster"],
		"tier": ["Mantas", "Gartenwal", "Glutdrache", "Mutterquallen", "Papierkraniche", "Phönix", "Laternenfisch", "Narwale"],
		"rose": ["N", "O", "S", "W", "NO", "SO", "SW", "NW"],
		"tipp1": "Leertaste zweimal: abheben", "tipp1_f": "Pfeil nach oben zweimal antippen: abheben", "tipp3_f": "Am Boden den Pfeil nach unten halten: ins Innere", "tipp2": "Flieg ganz nach oben", "tipp3": "Am Boden %s halten: ins Innere", "tief": "Strg", "tief_web": "C",
		"innen": ["INNEN", "Das Herz der Welt", "Flieg in die Sonne"], "oben": ["OBEN", "Alles ist rund"], "obenkurz": "Oben", "innenkurz": "Innen", "planet": "Der kleine Planet", "herz": "Die Hohlwelt",
		"stufe": ["Grafik: niedrig", "Grafik: mittel", "Grafik: hoch"], "stufen": ["Niedrig", "Mittel", "Hoch"], "gesenkt": "Grafik gesenkt, damit es flüssig läuft",
		"rundtipp": "Bewegen: selbst übernehmen     Pfeiltasten: Kapitel     Maus: umsehen     Esc: zurück", "rundtipp_f": "Tippen, um selbst zu übernehmen", "ende": "%d Gemälde warten noch auf dich", "ungemalt": "Gemalte Welt ausgeschaltet, damit es flüssig läuft", "frei": "Jetzt bist du wieder dran", "klick": "Klicken, um dich mit der Maus umzusehen", "gefunden": "Entdeckt: %s", "fertig": "Du hast alles gesehen. Danke fürs Gehen.",
		"m_gal": "Galerie", "e_malen": "Gemalte Welt", "gemalt": "Gemalte Welt: %s", "tipp4": "B schaltet die gemalte Welt aus und an", "tipp4_f": "In den Einstellungen lässt sich die gemalte Welt ausschalten", "tipp5": "V öffnet die Galerie deiner Entdeckungen", "tipp5_f": "Im Menü geht es zur Galerie deiner Entdeckungen",
		"stile": ["Je Richtung", "Romantik", "Impressionismus", "Expressionismus", "Jugendstil", "Farbholzschnitt", "Pointillismus", "Barock", "Sternennacht", "Mosaik", "Glasfenster"],
		"g_zahl": "%d von %d Gemälden sind fertig", "g_hinein": "Klick, Enter oder einfach weitergehen: hinein ins Bild", "g_hinein_f": "Runder Knopf oder einfach weitergehen: hinein ins Bild", "g_zurueck": "Esc zurück", "g_zurueck_f": "Kreuz oben rechts: zurück", "g_geh": "Geh nach %s, um dieses Bild zu vollenden", "g_eigen": "Dein eigenes Bild", "g_leer": "Leere Leinwand", "g_leer2": "Hier erscheinen Bilder aus dem Fotomodus (P)", "g_leer2_f": "Hier erscheinen Bilder aus dem Fotomodus",
		"m_weiter": "Weiter", "m_rund": "Rundflug", "m_atlas": "Atlas", "m_foto": "Fotomodus", "m_einst": "Einstellungen", "m_steu": "Steuerung", "m_neu": "Neu beginnen", "m_ende": "Beenden", "zurueck": "Zurück",
		"atlas_kopf": "%d von %d entdeckt.  Wähle einen Ort, um dorthin zu reisen.", "reisen": "Reisen", "unbekannt": "Noch nicht gefunden",
		"e_stufe": "Grafik", "e_voll": "Vollbild", "e_sicht": "Sichtfeld", "e_bew": "Kamerabewegung", "e_komp": "Kompass", "e_bilder": "Bildrate", "e_maus": "Blicktempo", "e_umkehr": "Blick umkehren", "e_laut": "Lautstärke", "e_sprache": "Sprache", "e_reset": "Zurücksetzen", "an": "An", "aus": "Aus",
		"foto": "WASD bewegen     Leertaste / C hoch, runter     Mausrad Zoom     Q / E neigen     Klick oder Enter auslösen     Esc zurück", "bild": "Gespeichert: %s",
		"foto_f": "Linker Daumen bewegt     Rechter Daumen sieht sich um     Runder Knopf löst aus", "steu_f": [["Gehen, in Blickrichtung fliegen", "Linker Daumen", ""], ["Schneller", "Stick weiter hinausschieben", ""], ["Umsehen", "Rechts wischen", ""], ["Springen, zweimal: abheben", "Pfeil nach oben", ""], ["Sinken", "Pfeil nach unten", ""], ["Ins Innere der Welt", "Am Boden Pfeil nach unten halten", ""], ["Rundflug beenden", "Irgendwo antippen", ""]],
		"steu": [["Gehen, in Blickrichtung fliegen", "WASD", "Linker Stick"], ["Umsehen", "Maus", "Rechter Stick"], ["Springen, zweimal: abheben", "Leertaste", "A"], ["Sinken, am Boden: ins Innere", "%s", "B"], ["Schneller", "Umschalt", "RB"], ["Flug an/aus", "F", "Y"], ["Rundflug an/aus", "T", "Select"], ["Fotomodus", "P", "X"], ["Menü", "Esc", "Start"], ["Atlas", "M", "Steuerkreuz unten"], ["Galerie", "V", "Steuerkreuz links"], ["Gemalte Welt an/aus", "B", "Steuerkreuz rechts"], ["Vollbild", "F11", ""], ["Grafik, Sprache", "G, L", ""]]}}
static func t(k: String): return T[sprache][k]
static func tief() -> String: return t("tief_web" if OS.has_feature("web") else "tief")
