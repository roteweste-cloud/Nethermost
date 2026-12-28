class_name Zonen
## Die vier Gebiete des Bergs. Sohle 1 bis 4 fuehren der Reihe nach hindurch, danach wechseln sie zufaellig, nie zweimal dasselbe.
## Alle Werte in den Gebieten sind auf Sohle 1 gemuenzt, tiefe.gd rechnet sie fuer weiter unten hoch.
const LISTE := ["alter_mann", "unterhollern", "meer", "himmel"]
const D := {
	"alter_mann": {"name": "Der Alte Mann", "satz": "Verlassene Strecken. Hier war schon jemand.", "ton": "1a0f26"},
	"unterhollern": {"name": "Unterhollern", "satz": "Dieselben Straßen wie oben. In den Fenstern brennt Licht.", "ton": "0d1f3a"},
	"meer": {"name": "Das Meer ohne Ufer", "satz": "Es riecht nach Salz. Nach oben hin auch.", "ton": "062a33"},
	"himmel": {"name": "Der untere Himmel", "satz": "Tiefer geht es nicht. Es geht trotzdem tiefer.", "ton": "231a4d"},
}
static func alle_gegner() -> Dictionary: return AlterMann.GEGNER.merged(Unterhollern.GEGNER).merged(Meer.GEGNER).merged(Himmel.GEGNER)
static func _daten(zone: String) -> Script: return {"alter_mann": AlterMann, "unterhollern": Unterhollern, "meer": Meer, "himmel": Himmel}[zone]
## Alle Gruppen einer Art: leicht, schwer, brocken, waechter
static func gruppen(zone: String, art: String) -> Array: return _daten(zone).get_script_constant_map()[art.to_upper()]
static func von(gegner: String) -> String:
	for q: String in LISTE: if _daten(q).get_script_constant_map()["GEGNER"].has(gegner): return q
	return LISTE[0]
static func gross(gegner: String) -> bool: return ist(gegner, "brocken") or ist(gegner, "waechter")
static func ist(gegner: String, art: String) -> bool:
	for q: String in LISTE: for g: Array in gruppen(q, art): if g[0] == gegner: return true
	return false
static func naechste(sohle: int, jetzt: String, z: RandomNumberGenerator) -> String:
	if sohle <= LISTE.size(): return LISTE[sohle - 1]
	var l := LISTE.filter(func(q: String) -> bool: return q != jetzt); return l[z.randi_range(0, l.size() - 1)]
