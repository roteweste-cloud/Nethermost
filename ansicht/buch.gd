class_name Buchbild
extends Schirm
## Das Schichtbuch. Links die Liste der gefundenen Seiten, rechts die aufgeschlagene.
static func neu(st_: Stand) -> Buchbild: var b := Buchbild.new(); b.st = st_; return b
const ZEILEN := 20
var _ab := 0                          # erste sichtbare Zeile
func _ready() -> void:
	strecke = true; grund("ort/buch", 0.0); super()
	if not st.fort.ungelesen.is_empty(): waehle(st.fort.ungelesen[0])
	_zeige_wahl()
## Nur was im Fenster steht, laesst sich mit der Maus treffen. Fuer den Stick bleiben alle Seiten erreichbar
func _r(i: int) -> Rect2: var y := 128 + (i - _ab) * 28.5; return Rect2(218, y, 404, 28) if i >= _ab and i < _ab + ZEILEN else Rect2(420, y + 14, 0, 0)
func _zeige_wahl() -> void: var i := Schichtbuch.D.keys().find(gewaehlt()); if i >= 0: _rolle(clampi(_ab, i - ZEILEN + 2, i - 1))
func _rolle(n: int) -> void:
	n = clampi(n, 0, maxi(Schichtbuch.D.size() - ZEILEN, 0)); if n == _ab: return
	_ab = n; var alle := Schichtbuch.D.keys(); for f in felder: if f.id != "": f.r = _r(alle.find(f.id))
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _rolle(_ab + (3 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -3)); return
	super(e)
func _baue() -> void:
	var alle := Schichtbuch.D.keys(); for i in alle.size(): if alle[i] in st.fort.seiten: feld(alle[i], _r(i), _lies)
	if felder.is_empty(): feld("", Rect2(218, 128, 404, 28), func() -> void: pass)
func _lies() -> void: st.fort.ungelesen.erase(gewaehlt()); Klang.spiele("seite")
func _zurueck() -> void: st.sichere(); ende()
func _hinweise() -> Array: return [["nein", "Kaue"]]
var _an := ""
func _takt(_d: float) -> void:
	if gewaehlt() != _an and _an != "": Klang.spiele("seite")
	if gewaehlt() != _an and not Eingabe.maus: _zeige_wahl()
	_an = gewaehlt(); st.fort.ungelesen.erase(_an)
func _male(ci: CanvasItem) -> void:
	var t := Color("3a2a1c"); Stil.zeile(ci, Vector2(420, 112), "Schichtbuch der Zeche Hollern", 28, Color("7a2f1c"), "titel", 0); var alle := Schichtbuch.D.keys()
	if _ab > 0: Stil.zeile(ci, Vector2(612, 122), "↑", 18, Color(t, 0.7), "fett", 1)
	if _ab + ZEILEN < alle.size(): Stil.zeile(ci, Vector2(612, 128 + ZEILEN * 28.5 + 14), "↓ mehr", 16, Color(t, 0.7), "kursiv", 1)
	for i in range(_ab, mini(_ab + ZEILEN, alle.size())):
		var id: String = alle[i]; var y := 128 + (i - _ab) * 28.5; var da := id in st.fort.seiten; var an := gewaehlt() == id; if an: ci.draw_rect(Rect2(212, y, 412, 27), Color(0.75, 0.45, 0.2, 0.28))
		Stil.zeile(ci, Vector2(224, y + 20), "%d" % (i + 1), 17, Color(t, 0.6), "zahl"); Stil.zeile(ci, Vector2(256, y + 21), Schichtbuch.D[id].titel if da else "· · ·", 20, t if da else Color(t, 0.35), "fett" if an else "text"); if id in st.fort.ungelesen: Stil.zeile(ci, Vector2(612, y + 20), "neu", 17, Color("b8432f"), "kursiv", 1)
	var id := gewaehlt(); if id == "": Stil.satz(ci, Rect2(718, 200, 360, 0), "Hier steht noch nichts. Seiten tauchen auf, wenn du unten warst.", 22, t); return
	var d: Dictionary = Schichtbuch.D[id]; Stil.zeile(ci, Vector2(718, 122), d.titel, 32, Color("7a2f1c"), "titel"); Stil.zeile(ci, Vector2(718, 148), d.von, 19, Color(t, 0.75), "kursiv"); _absaetze(ci, Rect2(718, 168, 346, 520), d.text, t)
## Tinte statt farbiger Stichworte, Absaetze mit Abstand
func _absaetze(ci: CanvasItem, r: Rect2, s: String, f: Color) -> void:
	var gr := 21; var p := s.split("\n\n"); var y := r.position.y; var sch := Stil.schrift("text")
	while gr > 17 and sch.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, gr).y > r.size.y: gr -= 1
	for a in p: ci.draw_multiline_string(sch, Vector2(r.position.x, y + gr), a, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, gr, -1, f); y += sch.get_multiline_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, gr).y + 12.0
