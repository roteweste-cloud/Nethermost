class_name Wahlschirm
extends Schirm
## Ein Ort mit zwei bis vier grossen Wahltafeln: Schlussstein, Truhe, Fuellort, Schacht, Verwerfung.
## Auch Herzstuecke. w = {titel, unter, ort, dunkel, b, h, y, wahl: [{id, titel, text, farbe, bild, fuss, an}], knopf: Text eines schmalen Knopfs darunter (id "nein")}
var w := {}
static func neu(st_: Stand, w_: Dictionary) -> Wahlschirm: var s := Wahlschirm.new(); s.st = st_; s.w = w_; s.kopf = st_.lauf != null; return s
func _ready() -> void: grund(w.ort, w.get("dunkel", 0.35)); super()
func _baue() -> void:
	var l: Array = w.wahl; var b: float = w.get("b", 290.0); var h: float = w.get("h", 340.0)
	for i in l.size(): feld(l[i].id, reihe(l.size(), i, b, h, w.get("y", 216.0)), ende.bind(l[i].id), l[i].get("an", true))
	if w.has("knopf"): feld("nein", Rect2(530, w.get("y", 216.0) + h + 34, 220, 62), ende.bind("nein"))
func _male(ci: CanvasItem) -> void:
	ueberschrift(ci, w.titel, w.get("unter", "")); var l: Array = w.wahl
	for i in l.size(): wahltafel(ci, felder[i], l[i])
	if w.has("knopf"): knopf(ci, felder[-1], w.knopf, 23)
