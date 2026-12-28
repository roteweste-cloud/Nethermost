class_name Brettbild
extends Schirm
## Das Brett mit den Faehrten: kleine Ziele, was sie oeffnen und wie weit man ist
const JE := 2
var _ids: Array = []
var _roll := 0.0
static func neu(st_: Stand) -> Brettbild: var b := Brettbild.new(); b.st = st_; return b
func _ready() -> void: _ids = Faehrten.D.keys(); _ids.sort_custom(func(a: String, b: String) -> bool: return _rang(a) < _rang(b)); super()
func _rang(f: String) -> float: return 2.0 + Faehrten.D.keys().find(f) * 0.001 if f in st.fort.faehrten else 1.0 - _teil(f)
func _teil(f: String) -> float: return clampf(float(st.fort.wert(Faehrten.D[f].was)) / Faehrten.D[f].n, 0.0, 1.0)
func _baue() -> void: for i in _ids.size(): feld(_ids[i], _r(i), func() -> void: pass)
func _r(i: int) -> Rect2: return Rect2(60 + (i % JE) * 590.0, 150 + (i / JE) * 108.0 - _roll, 570, 98)
func _bis() -> float: return maxf(((_ids.size() + 1) / JE) * 108.0 - 620.0, 0.0)
func _zurueck() -> void: ende()
func _hinweise() -> Array: return [["nein", "Kaue"]]
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _roll = clampf(_roll + (90.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -90.0), 0.0, _bis()); return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: return
	super(e)
func _takt(d: float) -> void:
	if not Eingabe.maus: _roll = lerpf(_roll, clampf(wahl / JE * 108.0 - 220.0, 0.0, _bis()), 1.0 - exp(-12.0 * d))
	for i in felder.size(): felder[i].r = _r(i)
func _male_hinten(ci: CanvasItem) -> void: ci.draw_rect(Rect2(-1000, -800, 3300, 2400), Color("3a2418")); for i in 9: ci.draw_rect(Rect2(li, ob + i * 100, re - li, 97), Color("452c1d") if i % 2 else Color("412919"))
## Was eine Faehrte oeffnet, in Worten
static func lohn(f: String) -> String:
	var g: Dictionary = Faehrten.D[f].gibt; var t := []
	if g.has("karten"): t.append(("%d Karten, darunter " % g.karten.size() if g.karten.size() > 3 else "Karten " if g.karten.size() > 1 else "Karte ") + ", ".join(g.karten.slice(0, 3).map(func(k: String) -> String: return Blatt.D[k].name)))
	if g.has("relikte"): t.append(("Relikte " if g.relikte.size() > 1 else "Relikt ") + ", ".join(g.relikte.map(func(k: String) -> String: return Relikte.D[k].name)))
	if g.has("funde"): t.append("%d neue Funde" % g.funde.size() if g.funde.size() > 1 else "ein neuer Fund")
	if g.has("traenke"): t.append(("Tränke " if g.traenke.size() > 1 else "Trank ") + ", ".join(g.traenke.map(func(k: String) -> String: return Traenke.D[k].name)))
	if g.has("schluss"): t.append(("Schlusssteine " if g.schluss.size() > 1 else "Schlussstein ") + ", ".join(g.schluss.map(func(k: String) -> String: return Relikte.SCHLUSSSTEINE[k].name)))
	if g.has("aspekte"): t.append("Aspekt " + ", ".join(g.aspekte.map(func(k: String) -> String: return Helden.ASPEKTE[k].name)))
	if g.has("plaetze"): t.append("ein Platz mehr für Prägungen")
	if g.has("erz"): t.append("%d Erz" % g.erz)
	return ", ".join(t)
func _male(ci: CanvasItem) -> void:
	for i in _ids.size():
		var r := _r(i); if r.end.y < ob or r.position.y > 800: continue
		var id: String = _ids[i]; var d: Dictionary = Faehrten.D[id]; var fertig_ := id in st.fort.faehrten; var an := wahl == i; if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(60, 40, 60, 40), false, Color(1, 0.8, 0.4, 0.45))
		ci.draw_colored_polygon(PackedVector2Array([r.position + Vector2(4, 5), Vector2(r.end.x + 4, r.position.y + 7), r.end + Vector2(3, 5), Vector2(r.position.x + 5, r.end.y + 5)]), Color(0, 0, 0, 0.35)); var papier := Color("d8c69a") if fertig_ else Color("efe3c4"); ci.draw_rect(r, papier); ci.draw_circle(Vector2(r.position.x + 14, r.position.y + 13), 6, Color("b8432f"), true, -1.0, true)
		var tinte := Color("33241a") if not fertig_ else Color("6b5a42"); Stil.zeile(ci, r.position + Vector2(30, 30), d.name, 25, tinte, "titel"); Stil.zeile(ci, r.position + Vector2(30, 54), d.text, 18, tinte)
		_zeile_klein(ci, r.position + Vector2(30, 82), lohn(id), 526.0, Color("7a3b1c") if not fertig_ else Color("77684e"))
		if fertig_: Stil.zeile(ci, Vector2(r.end.x - 16, r.position.y + 31), "geschafft", 20, Color("4d7a35"), "kursiv", 1)
		else: var n := mini(st.fort.wert(d.was), d.n); Stil.zeile(ci, Vector2(r.end.x - 16, r.position.y + 30), "%d/%d" % [n, d.n], 20, tinte, "zahl", 1); ci.draw_rect(Rect2(r.position.x, r.end.y - 5, r.size.x, 5), Color("c9b88c")); ci.draw_rect(Rect2(r.position.x, r.end.y - 5, r.size.x * _teil(id), 5), Color("c96a2f"))
	ci.draw_rect(Rect2(li, ob, re - li, 134 - ob), Color("2b1a12")); Stil.zeile(ci, Vector2(640, 72), "Fährten", 54, Stil.GOLD, "titel", 0, 8); Stil.zeile(ci, Vector2(640, 106), "%d von %d. Was du schaffst, öffnet neue Karten, Relikte, Tränke und Funde." % [st.fort.faehrten.size(), _ids.size()], 19, Stil.BEIN, "kursiv", 0)
	verlauf(ci, Rect2(li, 730, re - li, 70), Color(0.12, 0.07, 0.05, 0), Color(0.12, 0.07, 0.05, 0.95)); if Eingabe.maus: Stil.zeile(ci, Vector2(li + 20, 788), "Rechtsklick: zurück", 16, Stil.BEIN, "text", -1, 5)
func _zeile_klein(ci: CanvasItem, p: Vector2, s: String, b: float, f: Color) -> void:
	var gr := 17
	while gr > 13 and Stil.breite(s, gr, "fett") > b: gr -= 1
	Stil.zeile(ci, p, s, gr, f, "fett")
