class_name Saatfeld
extends Schirm
## Ziffernfeld fuer die Saat, mit Controller, Maus oder Tastatur. Endet mit der Zahl als Text, "" = zufaellig, null = abgebrochen
const STELLEN := 10
var wert := ""
func _ready() -> void: schleier(_hinten, 0.42); super(); waehle("z5")
func _baue() -> void:
	for i in 9: feld("z%d" % (i + 1), Rect2(500 + i % 3 * 96, 290 + i / 3 * 78, 88, 70), _tippe.bind(str(i + 1)))
	feld("weg", Rect2(500, 524, 88, 70), func() -> void: wert = wert.left(-1)); feld("z0", Rect2(596, 524, 88, 70), _tippe.bind("0")); feld("leer", Rect2(692, 524, 88, 70), func() -> void: wert = "")
	feld("holen", Rect2(812, 290, 200, 70), _hole); feld("fertig", Rect2(812, 368, 200, 70), func() -> void: ende(wert))
func _tippe(z: String) -> void: if wert.length() < STELLEN: wert = (wert + z).lstrip("0")
## Nur die Ziffern aus der Zwischenablage
func _hole() -> void:
	var s := ""; for c in DisplayServer.clipboard_get().left(60): if c >= "0" and c <= "9": s += c
	if s == "": _ruettel = 1.0; Klang.spiele("nein")
	else: wert = s.lstrip("0").left(STELLEN)
func _takt(_d: float) -> void: for i in 10: if Eingabe.gedrueckt("k%d" % i): Klang.spiele("tick"); _tippe(str(i))
func _zurueck() -> void: ende(null)
func _hinweise() -> Array: return [["nein", "Zurück"], ["ja", "Drücken"]]
func _male_hinten(ci: CanvasItem) -> void: male_schleier(ci)
func _male(ci: CanvasItem) -> void:
	staub(ci, zeit, Rect2(li, 0, re - li, 800), 22); ueberschrift(ci, "Saat", "Dieselbe Zahl ergibt denselben Berg.", 130); Stil.tafel(ci, Rect2(460, 206, 360, 62), Stil.GOLD); Stil.zeile(ci, Vector2(640, 250), wert if wert != "" else "zufällig", 38, Color("ffe3ae") if wert != "" else Stil.MATT, "zahl", 0)
	for f in felder: knopf(ci, f, {"weg": "←", "leer": "C", "holen": "Einfügen", "fertig": "Fertig"}.get(f.id, f.id.substr(1)), 26 if f.r.size.x < 100 else 24)
