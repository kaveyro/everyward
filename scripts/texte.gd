extends RefCounted
# Alle sichtbaren Texte. Englisch ist Standard, L wechselt zu Deutsch (oder lang=de beim Start, ?lang=de im Browser).
static var sprache := "en"
const T := {
	"en": {
		"name": "EVERYWARD", "motto": "The world becomes where you go", "los": "Start walking.   Eight directions, eight truths.",
		"namen": ["NORTH", "EAST", "SOUTH", "WEST", "NORTHEAST", "SOUTHEAST", "SOUTHWEST", "NORTHWEST"],
		"titel": ["The Silence", "The Awakening", "The Embers", "The Deep", "The Thaw", "The Afterglow", "The Abyss", "The Dream"],
		"rose": ["N", "E", "S", "W", "NE", "SE", "SW", "NW"],
		"tipp1": "Press Space twice to take off", "tipp2": "Fly all the way up", "tipp3": "On the ground, hold %s to sink inside", "tief": "Ctrl", "tief_web": "C",
		"innen": ["INSIDE", "The heart of the world", "Fly into the sun"], "oben": ["ABOVE", "Everything is round"],
		"hilfe": "WASD   walk, fly where you look\nSpace   jump, twice: take off, hold: climb\n%s   descend, hold on the ground: go inside\nShift   faster\nF   flight on/off\nT   guided tour\nG   graphics quality\nL   Deutsch\nH   help%s\n\nController: sticks, A climb, B descend, RB faster, Y flight, Select tour",
		"tasten": "      F12   screenshot      F11   window", "weiter": "Click to continue", "stufe": ["Graphics: low", "Graphics: medium", "Graphics: high"]},
	"de": {
		"name": "EVERYWARD", "motto": "Die Welt wird, wohin du gehst", "los": "Geh los.   Acht Richtungen, acht Wahrheiten.",
		"namen": ["NORD", "OST", "SÜD", "WEST", "NORDOST", "SÜDOST", "SÜDWEST", "NORDWEST"],
		"titel": ["Das Schweigen", "Das Erwachen", "Die Glut", "Die Tiefe", "Das Tauen", "Das Verglühen", "Der Abgrund", "Der Traum"],
		"rose": ["N", "O", "S", "W", "NO", "SO", "SW", "NW"],
		"tipp1": "Leertaste zweimal: abheben", "tipp2": "Flieg ganz nach oben", "tipp3": "Am Boden %s halten: ins Innere", "tief": "Strg", "tief_web": "C",
		"innen": ["INNEN", "Das Herz der Welt", "Flieg in die Sonne"], "oben": ["OBEN", "Alles ist rund"],
		"hilfe": "WASD   gehen, fliegen in Blickrichtung\nLeertaste   springen, zweimal: abheben, halten: steigen\n%s   sinken, am Boden halten: ins Innere\nUmschalt   schneller\nF   Flug an/aus\nT   Rundflug\nG   Grafikstufe\nL   English\nH   Hilfe%s\n\nController: Sticks, A steigen, B sinken, RB schnell, Y Flug, Select Rundflug",
		"tasten": "      F12   Bild      F11   Fenster", "weiter": "Klicken zum Weiterspielen", "stufe": ["Grafik: niedrig", "Grafik: mittel", "Grafik: hoch"]}}
static func t(k: String): return T[sprache][k]
static func tief() -> String: return t("tief_web" if OS.has_feature("web") else "tief")
static func hilfe() -> String: return t("hilfe") % [tief(), "" if OS.has_feature("web") else t("tasten")]
