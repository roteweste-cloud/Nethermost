class_name Wahlschirm
extends Schirm
## Ein Ort mit zwei bis vier grossen Wahltafeln: Schlussstein, Truhe, Fuellort, Schacht, Verwerfung.
## Auch Herzstuecke. w = {titel, unter, ort, dunkel, b, h, y, wahl: [{id, titel, text, farbe, bild, fuss, an}], knopf: Text eines schmalen Knopfs darunter (id "nein")}
## strahl = beim Oeffnen Licht und Funken aus den Tafeln (Truhe), laut = Geraeusch dazu
var w := {}
var _fx: Effekt
static func neu(st_: Stand, w_: Dictionary) -> Wahlschirm: var s := Wahlschirm.new(); s.st = st_; s.w = w_; s.kopf = st_.lauf != null; return s
func _ready() -> void:
	grund(w.ort, w.get("dunkel", 0.35)); super(); if w.get("laut", "") != "": Klang.spiele(w.laut)
	if w.get("strahl", false): _fx = Effekt.neu(); _fx.z_index = 70; add_child(_fx); for f in felder: if f.id != "nein": var c: Vector2 = f.r.position + Vector2(f.r.size.x * 0.5, 90); _fx.strahl(c, Color("ffd070"), 1.5); _fx.funken(c, 26, 520, Color("ffd98a")); _fx.ring(c, Color("ffd98a"), 260, 0.5); _fx.glanz(c, Color("ffd98a"), 300, 0.7)
func _baue() -> void:
	var l: Array = w.wahl; var b: float = w.get("b", 290.0); var h: float = w.get("h", 340.0)
	for i in l.size(): feld(l[i].id, reihe(l.size(), i, b, h, w.get("y", 216.0)), ende.bind(l[i].id), l[i].get("an", true))
	if w.has("knopf"): feld("nein", Rect2(530, w.get("y", 216.0) + h + 34, 220, 62), ende.bind("nein"))
func _male(ci: CanvasItem) -> void:
	ueberschrift(ci, w.titel, w.get("unter", "")); var l: Array = w.wahl
	for i in l.size():
		var q: Dictionary = l[i]; if _fx != null and zeit < 0.45: var t := maxf(zeit, 0.0) / 0.45; q = q.duplicate(); q["bildgroesse"] = float(q.get("bildgroesse", 118.0)) * t * (2.6 - 1.6 * t)
		wahltafel(ci, felder[i], q)
	if w.has("knopf"): knopf(ci, felder[-1], w.knopf, 23)
