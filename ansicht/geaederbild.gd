class_name Geaederbild
extends Schirm
## Der Fortschrittsbaum: Mitte und vier Aeste in den Ecken. Kaufen mit Erz, gluehen lassen mit derselben Taste.
## Die drei Adern der Figur links oben, rechts oben, links unten, die Lampe rechts unten
const ECKE := [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
func _ecke(ast: String) -> Vector2: return ECKE[Geaeder.aeste(st.fort.held).find(ast)]
func _knotenliste() -> Array: return Geaeder.D.keys().filter(func(id: String) -> bool: return Geaeder.passt(st.fort.held, id))
const BILD := {"risse": "zeichen/risse", "stuetzen": "ding/stuetze_1", "staub": "ding/staub", "glut": "zeichen/glut", "meiler": "zeichen/meiler", "rauch": "zeichen/rauch", "mass": "zeichen/mass", "peilung": "zeichen/peilung", "festpunkt": "zeichen/fest", "schwarm": "zeichen/schwarm", "lockruf": "zeichen/lockruf", "kaefig": "zeichen/kaefig", "lampe": "ding/lampe_an"}
static func farbe(ast: String) -> Color: return Stil.ADER.get(ast, Color("ffbf55")) if ast != "" else Stil.GOLD
static func neu(st_: Stand) -> Geaederbild: var g := Geaederbild.new(); g.st = st_; return g
func _ready() -> void: strecke = true; grund("ort/geaeder", 0.0); super(); waehle("mitte")
func _platz(id: String) -> Vector2:
	var d: Dictionary = Geaeder.D[id]; if d.stufe == 0: return Vector2(640, 392)
	var r := _ecke(d.ast); var s := 0.0 if not d.stufe in [2, 4] else -1.0 if id.ends_with("a") else 1.0
	var x: float = [0.0, 118.0, 232.0, 356.0, 478.0][d.stufe]; var y: float = [0.0, 82.0, 142.0, 172.0, 196.0][d.stufe]; return Vector2(640, 392) + Vector2(x * r.x, y * r.y) + Vector2(-s * 12.0 * r.x * r.y, s * 44.0)
func _baue() -> void:
	Stil.wer = st.fort.held; var l := st.fort.figuren(); if l.size() > 1: for i in l.size(): feld("h_" + l[i], Rect2(li + 14, 392.0 - l.size() * 29.0 + i * 58.0, 206, 50), _nimm_figur.bind(l[i]))      # links zwischen den Aesten, oben stehen deren Namen
	for id: String in _knotenliste(): var g := 62.0 if Geaeder.D[id].stufe == 0 else 50.0; feld(id, Rect2(_platz(id) - Vector2(g, g) * 0.5, Vector2(g, g)), _druecke.bind(id))
	var n := 0; for id: String in Fortschritt.KAUE: feld("kaue_" + id, Rect2([24, 212, 892, 1080][n], 680, 180, 82), _baue_aus.bind(id)); n += 1
## Von den vier innersten Knoten fuehrt der Weg waagerecht zur Mitte, sonst kaeme man ohne Maus nicht mehr hin
func nachbar(i: int, v: Vector2) -> int:
	var id: String = felder[i].id if i < felder.size() else ""; if v.y == 0.0 and Geaeder.D.has(id) and Geaeder.D[id].stufe == 1 and v.x * (640.0 - _platz(id).x) > 0.0: for j in felder.size(): if felder[j].id == "mitte": return j
	return super(i, v)
func _nimm_figur(h: String) -> void: st.fort.held = h; Klang.spiele("seite"); st.sichere(); baue(); waehle("h_" + h)
func _baue_aus(id: String) -> void:
	if st.fort.baue_aus(id): Klang.spiele("amboss"); _puls = 1.0; _puls_ort = felder[wahl].r.get_center(); st.sichere(); return
	_ruettel = 1.0; Klang.spiele("nein"); _klage = "Das steht schon." if id in st.fort.kaue else Sprache.f("Dafür fehlen %d Erz.", (int(Fortschritt.KAUE[id].preis) - st.fort.erz)); _klage_zeit = 2.6
func _ausbau(ci: CanvasItem, q: Dictionary) -> void:
	var id: String = q.id.substr(5); var d: Dictionary = Fortschritt.KAUE[id]; var da := id in st.fort.kaue; var r: Rect2 = q.r; r.position += _versatz(q); var an := ist(q); var kann := st.fort.erz >= int(d.preis); if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(44, 30, 44, 30), false, Color(1.0, 0.6, 0.25, 0.4))
	Stil.tafel(ci, r, Stil.GOLD if an or da else Color(0.5, 0.45, 0.35, 0.6), Color(0.13, 0.20, 0.17, 0.97) if da else Color(0.05, 0.08, 0.10, 0.95)); Stil.symbol(ci, d.bild, r.position + Vector2(32, 42), 52, Color.WHITE if da or kann else Color(0.6, 0.62, 0.66)); Stil.satz(ci, Rect2(r.position.x + 62, r.position.y + 5, 112, 44), d.name, 16, Color("ffe3ae") if da or an else Stil.BEIN, false, true)
	if da: Stil.zeile(ci, r.position + Vector2(62, 72), "steht", 16, Stil.GRUEN, "fett")
	else: Stil.zeile(ci, r.position + Vector2(62, 72), Sprache.f("%d Erz", d.preis), 18, Color("ffd98a") if kann else Color("b98a78"), "zahl")
func _druecke(id: String) -> void:
	var f := st.fort
	if f.hat(id):
		if Geaeder.D[id].stufe == 0: return
		if f.schuere(id): Klang.spiele("ader" if id in f.glut else "tick")
		else: _ruettel = 1.0; Klang.spiele("nein"); _klage = Sprache.f("Mehr als %d Adern glühen noch nicht zugleich. Lass zuerst eine andere erlöschen.", f.glut_max()) if f.glut_max() > 0 else "Noch kein Platz für Glut."; _klage_zeit = 2.6
	elif f.kaufe(id): Klang.spiele("ader"); f.pruefe(); _puls = 1.0; _puls_ort = _platz(id)
	else: _ruettel = 1.0; Klang.spiele("nein"); _klage = Sprache.f("Dafür fehlen %d Erz.", (f.preis(id) - f.erz)) if f.offen(id) else "Der Staub schweigt noch. Beende erst einen Abstieg." if Geaeder.D[id].ast == "staub" and not "erste_fahrt" in f.faehrten else "Diese Ader ist noch verschüttet. Lege erst die davor frei."; _klage_zeit = 2.6
	st.sichere()
var _klage := ""
var _klage_zeit := 0.0
var _puls := 0.0
var _puls_ort := Vector2.ZERO
func _takt(d: float) -> void:
	_klage_zeit = maxf(_klage_zeit - d, 0.0); _puls = maxf(_puls - d * 1.4, 0.0); if st.fort.figuren().size() < 2: return
	if Eingabe.gedrueckt("zieh"): _nimm_figur(naechste_figur(st.fort.held, -1, false))
	elif Eingabe.gedrueckt("ablage"): _nimm_figur(naechste_figur(st.fort.held, 1, false))
func _zurueck() -> void: st.sichere(); ende()
func _hinweise() -> Array:
	var l := _tasten(); if st.fort.figuren().size() > 1: l.insert(1, ["zieh", ""]); l.insert(2, ["ablage", "Figur"])
	return l
func _tasten() -> Array: var id := gewaehlt(); var f := st.fort; return [["nein", "Kaue"]] if id.begins_with("h_") else [["nein", "Kaue"], ["ja", "Ausbauen"]] if id.begins_with("kaue_") else [["nein", "Kaue"]] if id == "mitte" and f.hat(id) else [["nein", "Kaue"], ["ja", "Freilegen" if not f.hat(id) else "Glut löschen" if id in f.glut else "Glühen lassen"]]
func _male(ci: CanvasItem) -> void:
	var f := st.fort; Stil.zeile(ci, Vector2(640, ob + 52), "Geäder", 50, Stil.GOLD, "titel", 0, 10); Stil.symbol(ci, "weg/erz", Vector2(re - 170, ob + 36), 42); Stil.zeile(ci, Vector2(re - 142, ob + 46), str(f.erz), 30, Color("ffd98a"), "zahl", -1, 7)
	Stil.zeile(ci, Vector2(640, ob + 80), "Erz legt Adern frei, für immer. Aber nur wenige glühen zugleich, und nur die wirken.", 19, Stil.BEIN, "kursiv", 0, 6)
	for i in Geaeder.GLUT.size():
		var c := Vector2(li + 40 + i * 40, ob + 40); var an := i < f.glut.size()
		if an: ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(34, 34), Vector2(68, 68)), false, Color(1.0, 0.55, 0.2, 0.9))
		ci.draw_circle(c, 13, Color("ffb24a") if an else Color(0.12, 0.15, 0.18, 0.9), true, -1.0, true)
		ci.draw_arc(Vector2(li + 40 + i * 40, ob + 40), 15, 0, TAU, 24, Stil.GOLD if i < f.glut_max() else Color(0.4, 0.42, 0.45, 0.6), 2.0, true)
	Stil.zeile(ci, Vector2(li + 24, ob + 82), Sprache.f("Glut %d von %d", [f.glut.size(), f.glut_max()]) + ("" if f.glut_max() >= Geaeder.GLUT.size() else Sprache.f(", mehr ab %d Adern", Geaeder.GLUT[f.glut_max()])), 17, Stil.BEIN, "text", -1, 5)
	for id: String in _knotenliste():
		var d: Dictionary = Geaeder.D[id]; if d.stufe == 0: continue
		var ziele := [Geaeder.davor(id)] if not d.stufe - 1 in [2, 4] else [Geaeder.davor(id) + "a", Geaeder.davor(id) + "b"]; for v: String in ziele: _ader(ci, _platz(v), _platz(id), farbe(d.ast), f.hat(id), f.aktiver(id), f.offen(id))
	for ast: String in Geaeder.aeste(f.held): var p: Vector2 = Vector2(640, 392) + _ecke(ast) * Vector2(300 if _ecke(ast).y < 0 else 330, 258); Stil.zeile(ci, p + Vector2(0, 10), Geaeder.ASTNAME[ast], 34, farbe(ast), "titel", 0, 9)
	for q in felder:
		if q.id.begins_with("h_"): figurenschild(ci, q, q.id.substr(2) == f.held)
		elif q.id.begins_with("kaue_"): _ausbau(ci, q)
		else: _knoten(ci, q)
	if _puls > 0.0: ci.draw_arc(_puls_ort, 30.0 + (1.0 - _puls) * 120.0, 0, TAU, 48, Color(1.0, 0.8, 0.4, _puls), 5.0 * _puls + 1.0, true)
	_tafel(ci, gewaehlt()); if _klage_zeit > 0.0: Stil.zeile(ci, Vector2(640, 768), _klage, 22, Color(Stil.ROT, minf(_klage_zeit * 2.0, 1.0)), "fett", 0, 8)
func _ader(ci: CanvasItem, a: Vector2, b: Vector2, fa: Color, da: bool, gluet: bool, offen: bool) -> void:
	var p := PackedVector2Array(); var q := (b - a).orthogonal().normalized(); for i in 9: var t := i / 8.0; p.append(a.lerp(b, t) + q * sin(t * PI) * 7.0 * (1.0 if hash(roundi(a.x + b.y)) % 2 else -1.0) + q * (float(hash([i, roundi(b.x), roundi(b.y)]) % 7) - 3.0) * sin(t * PI))
	ci.draw_polyline(p, Color(0.02, 0.02, 0.05, 0.75), 12.0, true); if gluet: ci.draw_polyline(p, Color(fa, 0.35 + 0.1 * sin(zeit * 3.0)), 11.0, true)
	ci.draw_polyline(p, Color(fa.lerp(Color.WHITE, 0.45), 1.0) if gluet else Color(fa, 0.75) if da else Color(fa, 0.35) if offen else Color(0.35, 0.37, 0.42, 0.55), 4.5 if gluet else 3.0, true)
func _knoten(ci: CanvasItem, q: Dictionary) -> void:
	var id: String = q.id; var f := st.fort; var d: Dictionary = Geaeder.D[id]; var fa := farbe(d.ast); var c := _platz(id) + _versatz(q); var an := ist(q); var g := (31.0 if d.stufe == 0 else 25.0) * (1.14 if an else 1.0); var gluet := f.aktiver(id); var da := f.hat(id); var kauf := f.kaufbar(id)
	if gluet: ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(g, g) * 2.3, Vector2(g, g) * 4.6), false, Color(fa, 0.75 + 0.12 * sin(zeit * 3.0)))
	if an: ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(g, g) * 2.0, Vector2(g, g) * 4.0), false, Color(1, 0.9, 0.7, 0.5))
	var sechs := PackedVector2Array(); for i in 6: sechs.append(c + Vector2.from_angle(TAU * i / 6.0 + PI / 6.0) * g)
	ci.draw_colored_polygon(sechs, fa.darkened(0.25) if gluet else fa.darkened(0.68) if da else Color(0.07, 0.09, 0.13, 0.96)); var rand := sechs.duplicate(); rand.append(sechs[0]); ci.draw_polyline(rand, Color.WHITE if an else fa if da else Color(fa, 0.9 if kauf else 0.4), 3.0 if gluet or an else 2.0, true)
	Stil.symbol(ci, "weg/geaeder" if d.stufe == 0 else BILD[d.ast], c, g * 1.35, Color.WHITE if da else Color(0.75, 0.78, 0.85, 0.8) if kauf else Color(0.36, 0.40, 0.48, 0.75))
	if not da and f.offen(id) and not id.ends_with("b"): var pc := c + Vector2(0, g + 13.0) if d.stufe not in [2, 4] else (c + _platz(id.left(-1) + "b")) * 0.5; ci.draw_colored_polygon(Stil.achteck(Rect2(pc.x - 26, pc.y - 11, 52, 22), 5), Color(0.04, 0.06, 0.09, 0.95)); Stil.zeile(ci, pc + Vector2(0, 7), str(f.preis(id)), 18, Color("ffd98a") if kauf else Color("b98a78"), "zahl", 0)
func _tafel(ci: CanvasItem, id: String) -> void:
	if id == "" or id.begins_with("h_"): return
	if id.begins_with("kaue_"): var k: Dictionary = Fortschritt.KAUE[id.substr(5)]; Stil.tafel(ci, Rect2(400, 640, 480, 104), Stil.GOLD, Color(0.045, 0.07, 0.10, 0.97)); Stil.zeile(ci, Vector2(640, 670), k.name, 27, Stil.GOLD, "titel", 0); Stil.satz(ci, Rect2(420, 680, 440, 0), k.text, 19, Stil.BEIN, true); Stil.zeile(ci, Vector2(640, 738), "Ausbau der Kaue, wirkt immer", 16, Stil.MATT, "kursiv", 0); return
	var d: Dictionary = Geaeder.D[id]; var f := st.fort; var r := Rect2(400, 640, 480, 104); Stil.tafel(ci, r, farbe(d.ast), Color(0.045, 0.07, 0.10, 0.97)); Stil.zeile(ci, Vector2(640, 670), d.name, 27, farbe(d.ast).lerp(Color.WHITE, 0.3), "titel", 0)
	Stil.satz(ci, Rect2(420, 680, 440, 0), d.text, 19, Stil.BEIN, true); var s := "wirkt immer" if d.stufe == 0 and f.hat(id) else "glüht" if f.aktiver(id) else "freigelegt, aber kalt" if f.hat(id) else Sprache.f("%d Erz", f.preis(id)) if f.offen(id) else "verschüttet"
	Stil.zeile(ci, Vector2(640, 738), Sprache.t(s) + (Sprache.t(", beide Seiten der Gabel zusammen, eine glüht") if d.stufe in [2, 4] and not f.hat(id) else ""), 16, Stil.MATT, "kursiv", 0)
