class_name Brettbild
extends Schirm
## Der Faecherschrank mit den Faehrten: oben je Gruppe ein beleuchtetes Fach mit ihren Andenken, darunter die Zettel der offenen Gruppe.
## Jeder Zettel zeigt, was er bringt. Erledigtes haengt vorn, bis man es abholt. Gebucht ist die Belohnung da schon laengst, das Abholen bringt die Andenken fuer die Kaue.
const JE := 3
const FARBE := {"tiefe": Color("ff7a58"), "kampf": Color("ffa04a"), "handwerk": Color("a9cc55"), "neugier": Color("cf86f0"), "jost": Color("f0ae62"), "hedwig": Color("8fb4ff"), "pirmin": Color("ffe07a")}
const FELD := Rect2(88, 328, 1106, 374)     # die dunkle Flaeche fuer die Zettel
var gruppe := "tiefe"
var _ids: Array = []
var _roll := 0.0
var _fx := Effekt.neu()
var _meldung := ["", "", 9.0]        # Titel, Text, Alter
var _flug: Array = []                # Belohnungen auf dem Weg ins Fach: {f, von, t}
var _siegel := {}                    # Faehrte -> Zeit, seit ihr Siegel gedrueckt wurde
var _seit := 0.0                     # seit die Gruppe offen ist, die Zettel kommen nacheinander
static func neu(st_: Stand) -> Brettbild: var b := Brettbild.new(); b.st = st_; return b
func _ready() -> void:
	var wo: Array = Andenken.GRUPPEN.keys().filter(func(g: String) -> bool: return _offene(g) > 0); if wo.is_empty(): wo = Andenken.GRUPPEN.keys().filter(func(g: String) -> bool: return Andenken.GRUPPEN[g].get("held", "") == st.fort.held)
	if not wo.is_empty(): gruppe = wo[0]
	_ordne(); fest = true; grund("ort/brett"); super(); _fx.z_index = 70; add_child(_fx); waehle(_ids[0])
func _ordne() -> void: _ids = (Andenken.GRUPPEN[gruppe].faehrten as Array).duplicate(); _ids.sort_custom(func(a: String, b: String) -> bool: return _rang(a) < _rang(b)); _roll = 0.0; _seit = 0.0
func _offen(f: String) -> bool: return f in st.fort.faehrten and not f in st.fort.abgeholt
func _offene(g: String) -> int: return (Andenken.GRUPPEN[g].faehrten as Array).filter(_offen).size()
func _rang(f: String) -> float: return -1.0 if _offen(f) else 2.0 + Faehrten.D.keys().find(f) * 0.001 if f in st.fort.faehrten else 1.0 - _teil(f)
func _teil(f: String) -> float: return clampf(float(st.fort.wert(Faehrten.D[f].was)) / Faehrten.D[f].n, 0.0, 1.0)
func _baue() -> void:
	for i in _ids.size(): feld(_ids[i], _r(i), _hole.bind([_ids[i]]))
	for g: String in Andenken.GRUPPEN: feld("g_" + g, _fach(g), _oeffne.bind(g))
	if st.fort.zu_holen().size() > 1: feld("alle", Rect2(934, 704, 250, 58), func() -> void: _hole(st.fort.zu_holen()))
static func _fach(g: String) -> Rect2: return Rect2(170 + Andenken.GRUPPEN.keys().find(g) * 157.2 - 66, 112, 132, 208)
func _oeffne(g: String) -> void: if g != gruppe: gruppe = g; _ordne(); baue(); waehle("g_" + g); Klang.spiele("seite")
func _hole(l: Array) -> void:
	var neu_ := []; var n := 0
	for f: String in l:
		if not _offen(f): continue
		neu_.append_array(st.fort.hole_ab(f)); var i := _ids.find(f); var r := _r(i) if i >= 0 else _fach(Andenken.gruppe_von(f)); _siegel[f] = zeit
		if i >= 0 and FELD.has_point(r.get_center()): _flug.append({"f": f, "von": r.position + Vector2(48, 58), "t": -0.12 * n}); _fx.funken(r.end - Vector2(34, 30), 14, 380, Color("ffd98a")); _fx.ring(r.end - Vector2(34, 30), Stil.GOLD, 90, 0.4)
		else: _fx.funken(r.get_center(), 12, 300, Color("ffd98a"))
		n += 1
	if n == 0: return
	st.sichere(); Klang.spiele("stempel"); Klang.spiele("lohn"); if not neu_.is_empty(): _meldung = ["Neu in der Kaue: " + ", ".join(neu_.map(func(a: String) -> String: return Andenken.D[a].name)), Andenken.D[neu_[-1]].text, 0.0]; Klang.spiele("sieg", 1.0, -6.0)
	for a: String in neu_: var c := _fach(Andenken.D[a].gruppe).get_center(); _fx.ring(c, FARBE[Andenken.D[a].gruppe], 150, 0.7); _fx.strahl(c + Vector2(0, 60), FARBE[Andenken.D[a].gruppe], 1.1)
	var wo := gewaehlt(); if st.fort.zu_holen().size() < 2 and wo == "alle": wo = _ids[0]
	baue(); waehle(wo)
func _r(i: int) -> Rect2: return Rect2(104 + (i % JE) * 364.0, 338 + (i / JE) * 122.0 - _roll, 346, 114)
func _bis() -> float: return maxf(ceilf(_ids.size() / float(JE)) * 122.0 - 358.0, 0.0)
func _zurueck() -> void: ende()
func _hinweise() -> Array: return [["nein", "Kaue"], ["zieh", ""], ["ablage", "Blättern"]] + ([["ja", "Abholen"]] if gewaehlt() == "alle" or _offen(gewaehlt()) else [["ja", "Öffnen"]] if gewaehlt().begins_with("g_") else [])
## Zettel gelten nur, wo man sie sieht: Oben liegt der Schrank darueber, unten der Rahmen
func unter(p: Vector2) -> int: var i := super(p); return i if i < 0 or i >= _ids.size() or FELD.has_point(p) else -1
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _roll = clampf(_roll + (61.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -61.0), 0.0, _bis()); return
	super(e)
func _takt(d: float) -> void:
	_meldung[2] += d; _seit += d; if not Eingabe.maus and wahl < _ids.size(): _roll = lerpf(_roll, clampf(wahl / JE * 122.0 - 122.0, 0.0, _bis()), 1.0 - exp(-12.0 * d))
	for i in _ids.size(): felder[i].r = _r(i)
	for q in _flug: var vor: float = q.t; q.t += d; if vor < 0.55 and q.t >= 0.55: _fx.glanz(_ziel(q.f), FARBE[Andenken.gruppe_von(q.f)], 110, 0.35); Klang.spiele("tick", 1.4)
	_flug = _flug.filter(func(q: Dictionary) -> bool: return q.t < 0.55); if gesperrt or zeit < 0.2: return
	var v := int(Eingabe.gedrueckt("ablage")) - int(Eingabe.gedrueckt("zieh")); if v != 0: var k := Andenken.GRUPPEN.keys(); _oeffne(k[posmod(k.find(gruppe) + v, k.size())]); if not Eingabe.maus: waehle(_ids[0])
func _ziel(f: String) -> Vector2: return _fach(Andenken.gruppe_von(f)).position + Vector2(66, 120)
func _male_hinten(ci: CanvasItem) -> void: umrande(ci, Color("0b1218"))
## Was eine Faehrte oeffnet, in Worten
static func lohn(f: String) -> String:
	var g: Dictionary = Faehrten.D[f].gibt; var t := ["%d Erfahrung" % Faehrten.D[f].ep]
	if g.has("funde"): t.append("%d neue Funde" % g.funde.size() if g.funde.size() > 1 else "ein neuer Fund")
	if g.has("schluss"): t.append(("Schlusssteine " if g.schluss.size() > 1 else "Schlussstein ") + ", ".join(g.schluss.map(func(k: String) -> String: return Relikte.SCHLUSSSTEINE[k].name)))
	if g.has("aspekte"): t.append("Aspekt " + ", ".join(g.aspekte.map(func(k: String) -> String: return Helden.ASPEKTE[k].name)))
	if g.has("plaetze"): t.append("ein Platz mehr für Prägungen")
	if g.has("erz"): t.append("%d Erz" % g.erz)
	return ", ".join(t)
## Das Bild dazu. Wo es nur Erfahrung gibt, wartet am Ende des Balkens die Kiste
static func lohnbild(f: String) -> String:
	var g: Dictionary = Faehrten.D[f].gibt; if g.has("aspekte"): return "aspekt/" + g.aspekte[0]
	if g.has("schluss"): return "relikt/ss_" + g.schluss[0]
	return "weg/fund" if g.has("funde") else "weg/geaeder" if g.has("plaetze") else "weg/erz" if g.has("erz") else "ding/kiste"
static func _lohn(ci: CanvasItem, f: String, r: Rect2, farbe := Color.WHITE) -> void:
	var n := lohnbild(f); if not n.begins_with("aspekt/"): Stil.symbol(ci, n, r.get_center(), r.size.x * 0.92, farbe); return
	var t := Stil.bild(n); var g := t.get_size(); var b := g.x * 0.52; ci.draw_texture_rect_region(t, r, Rect2(g.x * float(Abstiegsbild.FOKUS.get(n.get_file(), 0.5)) - b * 0.5, g.y * 0.10, b, b * r.size.y / r.size.x), farbe)
func _male(ci: CanvasItem) -> void:
	for i in _ids.size(): _zettel(ci, i)
	# Schrank und Rahmen liegen ueber den Zetteln, die darunter wegrollen
	var t := Stil.bild("ort/brett"); var m := t.get_height() / 800.0; var x0 := _grund.position.x; for q: Array in [[0.0, 327.0], [702.0, 98.0]]: ci.draw_texture_rect_region(t, Rect2(x0, q[0], 1280.0 - x0 * 2.0, q[1]), Rect2(0, q[0] * m, t.get_width(), q[1] * m))
	umrande(ci, Color("0b1218")); if _roll < _bis() - 4.0: verlauf(ci, Rect2(FELD.position.x, 680, FELD.size.x, 22), Color(0.05, 0.12, 0.15, 0), Color(0.05, 0.12, 0.15, 0.9))
	for g: String in Andenken.GRUPPEN: _male_fach(ci, g)
	Stil.zeile(ci, Vector2(640, 82), "Fährten", 44, Stil.GOLD, "titel", 0, 10); var ueber := gewaehlt().substr(2) if gewaehlt().begins_with("g_") else gruppe; var a := Andenken.naechstes(ueber, st.fort.abgeholt)
	var satz := "Alle Andenken aus diesem Fach stehen in der Kaue." if a == "" else "Noch %d, dann kommt es in die Kaue: %s" % [Andenken.ziel(a) - Andenken.geholt(ueber, st.fort.abgeholt), Andenken.D[a].name]; Stil.zeile(ci, Vector2(130, 730), satz, 21, FARBE[ueber].lerp(Color.WHITE, 0.35), "titel", -1, 6); Stil.zeile(ci, Vector2(130, 753), "%d von %d Fährten geschafft" % [st.fort.faehrten.size(), Faehrten.D.size()], 16, Stil.BEIN, "kursiv", -1, 5)
	if felder[-1].id == "alle": knopf(ci, felder[-1], "Alle abholen", 24)
	for q in _flug:
		if q.t < 0.0: continue
		var k: float = q.t / 0.55; var p: Vector2 = (q.von as Vector2).lerp(_ziel(q.f), k * k * (3.0 - 2.0 * k)) + Vector2(0, -120.0 * sin(k * PI)); var g := 84.0 - 40.0 * k; ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(g, g), Vector2(g, g) * 2.0), false, Color(1, 0.85, 0.45, 0.6)); _lohn(ci, q.f, Rect2(p - Vector2(g, g) * 0.5, Vector2(g, g)))
	if _meldung[2] < 5.0: var h := clampf(minf(_meldung[2] * 5.0, 5.0 - _meldung[2]), 0.0, 1.0); var r := Rect2(280, 560, 720, 100); Stil.tafel(ci, r, Color(Stil.GOLD, h), Color(0.10, 0.06, 0.04, 0.97 * h), 12.0); Stil.zeile(ci, Vector2(640, 600), _meldung[0], 26 if Stil.breite(_meldung[0], 26, "titel") < 680 else 17, Color(Stil.GOLD, h), "titel", 0); Stil.zeile(ci, Vector2(640, 634), _meldung[1], 18, Color(Stil.BEIN, h), "kursiv", 0)
	if Eingabe.maus: Stil.zeile(ci, Vector2(li + 20, 790), "Rechtsklick: zurück", 16, Stil.BEIN, "text", -1, 5)
## Ein Fach: die beiden Andenken der Gruppe, noch fehlende als Schattenriss, darunter Name und Stand
func _male_fach(ci: CanvasItem, g: String) -> void:
	var r := _fach(g); var c := r.get_center().x; var auf := g == gruppe; var an := gewaehlt() == "g_" + g; var da := Andenken.da(st.fort.abgeholt); var fa: Color = FARBE[g]
	if auf or an: ci.draw_texture_rect(Effekt.weich(), Rect2(c - 120, 90, 240, 260), false, Color(1, 0.88, 0.55, (0.42 if auf else 0.25) + 0.04 * sin(zeit * 2.6)))
	else: ci.draw_texture_rect(Effekt.weich(), Rect2(c - 95, 90, 190, 230), false, Color(0.05, 0.03, 0.08, 0.42))
	var l := Andenken.D.keys().filter(func(a: String) -> bool: return Andenken.D[a].gruppe == g); for i in l.size(): var gr: float = [56.0, 74.0][i]; var hat: bool = l[i] in da; Stil.symbol(ci, "andenken/" + l[i], Vector2(c + [-34.0, 27.0][i], 284.0 - gr * 0.5 - (3.0 * absf(sin(zeit * 2.2)) if hat and auf else 0.0)), gr, Color.WHITE if hat else Color(0.06, 0.04, 0.10, 0.80))
	var s := "%s  %d/%d" % [Andenken.GRUPPEN[g].name, Andenken.geholt(g, st.fort.abgeholt), Andenken.GRUPPEN[g].faehrten.size()]; Stil.zeile(ci, Vector2(c, 317), s, 18, Color.WHITE if an else fa.lerp(Color.WHITE, 0.45) if auf else Stil.BEIN, "titel", 0, 7); if auf: ci.draw_line(Vector2(c - 52, 325), Vector2(c + 52, 325), fa, 3.0, true)
	if an: ci.draw_polyline(_zu(Stil.achteck(r.grow(1), 12)), Color.WHITE, 2.5, true)
	var n := _offene(g); if n > 0: var e := Vector2(c + 50, 128); ci.draw_circle(e, 14.0 + sin(zeit * 5.0), Color("d8432f"), true, -1.0, true); Stil.zeile(ci, e + Vector2(0, 7), str(n), 19, Color.WHITE, "zahl", 0)
func _zettel(ci: CanvasItem, i: int) -> void:
	var kam := clampf((_seit - i * 0.025) * 6.0, 0.0, 1.0); var r := _r(i); if kam <= 0.0 or r.end.y < 300.0 or r.position.y > 720.0: return
	var id: String = _ids[i]; var d: Dictionary = Faehrten.D[id]; var fertig_ := id in st.fort.faehrten; var offen := _offen(id); var an := wahl == i; var dreh := (fposmod(hash(id) * 0.137, 1.0) - 0.5) * 0.022
	ci.draw_set_transform(r.get_center() + Vector2(0, -26.0 * (1.0 - kam)) + _versatz(felder[i]), dreh, Vector2.ONE * (1.03 if an else 1.0)); var q := Rect2(-r.size * 0.5, r.size)
	if an or offen: ci.draw_texture_rect(Effekt.weich(), q.grow_individual(50, 34, 50, 34), false, Color(1, 0.8, 0.4, (0.5 if an else 0.32 + 0.12 * sin(zeit * 3.0)) * kam))
	ci.draw_rect(Rect2(q.position + Vector2(4, 6), q.size), Color(0, 0, 0, 0.4 * kam)); var papier := Color("ffe9a8").lerp(Color("fff6d8"), 0.5 + 0.5 * sin(zeit * 3.0)) if offen else Color("b8ab88") if fertig_ else Color("e9dbb6"); ci.draw_rect(q, Color(papier, kam)); ci.draw_circle(Vector2(0, q.position.y + 7), 6, Color("b8432f"), true, -1.0, true); if an: ci.draw_rect(q, Color("fffdf0"), false, 2.0)
	var bx := Rect2(q.position + Vector2(10, 16), Vector2(78, 88)); ci.draw_colored_polygon(Stil.achteck(bx, 8), Color("22343c") if not fertig_ or offen else Color("4a5252")); _lohn(ci, id, bx.grow(-4), Color.WHITE if not fertig_ or offen else Color(0.62, 0.62, 0.62))
	var tinte := Color("33241a") if not fertig_ or offen else Color("5a4c38"); var x := q.position.x + 100.0; var ng := 23; while ng > 16 and Stil.breite(d.name, ng, "titel") > 234: ng -= 1
	Stil.zeile(ci, Vector2(x, q.position.y + 32), d.name, ng, tinte, "titel"); Stil.prosa(ci, Rect2(x, q.position.y + 38, 238, 0), d.text, 15, tinte); _bringt(ci, Vector2(x, q.position.y + 88), lohn(id), 236.0 if not fertig_ or offen else 184.0, Color("8a3a18") if not fertig_ or offen else Color("66583f"))
	if fertig_:
		Stil.zeile(ci, Vector2(x, q.end.y - 8), "Abholen!" if offen else "abgeholt", 17, Color("b0411f") if offen else Color("4d6a35"), "titel"); var s: float = 1.0 + 1.6 * maxf(0.0, 1.0 - (zeit - _siegel.get(id, -9.0)) * 6.0); if not offen: Stil.symbol(ci, "ding/siegel", q.end - Vector2(30, 28), 50.0 * s, Color(1, 1, 1, 1.0 / s))
	else: var n := mini(st.fort.wert(d.was), d.n); ci.draw_rect(Rect2(x, q.end.y - 16, 170, 7), Color("b9a878")); ci.draw_rect(Rect2(x, q.end.y - 16, 170.0 * _teil(id), 7), Color("d0662c")); Stil.zeile(ci, Vector2(q.end.x - 10, q.end.y - 8), "%d/%d" % [n, d.n], 15, tinte, "zahl", 1)
	ci.draw_set_transform(Vector2.ZERO)
## Was es bringt: eine Zeile, wenn es passt, sonst zwei kleinere
func _bringt(ci: CanvasItem, p: Vector2, s: String, b: float, f: Color) -> void:
	if Stil.breite(s, 16, "fett") <= b: Stil.zeile(ci, p, s, 16, f, "fett"); return
	var gr := 14; var t := Stil.schrift("fett"); while gr > 10 and t.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, b, gr).y > gr * 2.9: gr -= 1
	ci.draw_multiline_string(t, p + Vector2(0, -gr - 6), s, HORIZONTAL_ALIGNMENT_LEFT, b, gr, 2, f)
