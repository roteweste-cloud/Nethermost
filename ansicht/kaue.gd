class_name Kauenbild
extends Schirm
## Die Kaue: Drehscheibe zwischen den Abstiegen. Orte im Bild fuehren zu Abstieg, Geaeder, Sammlung, Faehrten, Schichtbuch und Odilie.
const ORTE := [["reden", "Odilie Brand", Rect2(292, 300, 170, 420)], ["abstieg", "Hinab", Rect2(520, 250, 230, 350)], ["geaeder", "Geäder", Rect2(40, 250, 190, 170)], ["faehrten", "Fährten", Rect2(880, 330, 190, 160)], ["sammlung", "Sammlung", Rect2(1090, 280, 170, 170)], ["buch", "Schichtbuch", Rect2(1010, 520, 200, 150)]]
var _odilie: Figur
var _rede: Array = []                # noch offene Zeilen des Gespraechs
var _rede_id := ""
var _neu_gesagt := false
static func neu(st_: Stand) -> Kauenbild: var k := Kauenbild.new(); k.st = st_; return k
func _ready() -> void:
	grund("ort/kaue", 0.06); super(); _odilie = Figur.neu("odilie", 1.0); _odilie.ort = Vector2(376, 716); add_child(_odilie); move_child(_odilie, 2)
	_rede_id = Gespraeche.naechstes(st.fort); _neu_gesagt = not Gespraeche.D[_rede_id].get("oft", false); waehle("reden" if _neu_gesagt else "abstieg")
func _baue() -> void:
	if not _rede.is_empty(): feld("weiter", Rect2(120, 590, 1040, 170), _naechste_zeile); return
	for o: Array in ORTE: feld(o[0], o[2], _betritt.bind(o[0]), true, {"name": o[1]})
func _betritt(o: String) -> void:
	if o != "reden": ende(o); return
	_rede = Gespraeche.D[_rede_id].zeilen.duplicate(); wahl = 0; zeit = 0.0; baue(); Klang.spiele("seite")
func _naechste_zeile() -> void:
	_rede.pop_front(); zeit = 0.05; if not _rede.is_empty(): Klang.spiele("tick"); return
	if not _rede_id in st.fort.gesagt: st.fort.gesagt.append(_rede_id)
	if _neu_gesagt: st.sichere(); _rede_id = Gespraeche.naechstes(st.fort); _neu_gesagt = not Gespraeche.D[_rede_id].get("oft", false)
	baue(); waehle("abstieg")
func _zurueck() -> void:
	if not _rede.is_empty(): _naechste_zeile()
	else: ende("titel")
func _hinweise() -> Array: return [["ja", "Weiter"]] if not _rede.is_empty() else [["nein", "Titel"], ["menue", "Menü"], ["ja", "Hingehen"]]
func _marke(o: String) -> int:
	var f := st.fort
	match o:
		"reden": return 1 if _neu_gesagt else 0
		"buch": return f.ungelesen.size()
		"geaeder": return Geaeder.D.keys().filter(func(k: String) -> bool: return f.kaufbar(k) and Geaeder.passt(f.held, k) and not k.ends_with("b")).size() + (1 if f.glut.size() < mini(f.glut_max(), f.eigene_adern() - 1) else 0)
		"sammlung": return f.reife.keys().filter(func(r: String) -> bool: return Patina.stufe(f.reife[r]) >= 2 and not f.eigen.has(r)).size()
	return 0
func _male_hinten(ci: CanvasItem) -> void:
	verlauf(ci, Rect2(li, ob, re - li, 130), Color(0.02, 0.03, 0.06, 0.8), Color(0.02, 0.03, 0.06, 0)); verlauf(ci, Rect2(li, 660, re - li, 140), Color(0.02, 0.03, 0.06, 0), Color(0.02, 0.03, 0.06, 0.75))
	ci.draw_texture_rect(Effekt.weich(), Rect2(120, 480, 240, 240), false, Color(1.0, 0.5, 0.15, 0.16 + 0.05 * sin(zeit * 5.0) * sin(zeit * 2.1))); ci.draw_texture_rect(Effekt.weich(), Rect2(376, 350, 260, 260), false, Color(1.0, 0.7, 0.3, 0.30 + 0.04 * sin(zeit * 6.0)))
func _male(ci: CanvasItem) -> void:
	var f := st.fort; Stil.zeile(ci, Vector2(li + 22, ob + 46), "Die Kaue", 44, Stil.GOLD, "titel", -1, 9); Stil.symbol(ci, "weg/erz", Vector2(re - 190, ob + 32), 44); Stil.zeile(ci, Vector2(re - 162, ob + 43), "%d Erz" % f.erz, 30, Color("ffd98a"), "zahl", -1, 7)
	if f.wert("runs") > 0: Stil.zeile(ci, Vector2(li + 190, ob + 44), "%d Abstiege, tiefste Sohle %d" % [f.wert("runs"), f.wert("sohle_hoch")], 19, Stil.BEIN, "kursiv", -1, 6)
	if not _rede.is_empty(): _sprich(ci); return
	for q in felder: _schild(ci, q)
func _schild(ci: CanvasItem, q: Dictionary) -> void:
	var r: Rect2 = q.r; var an := ist(q); var c := Vector2(r.get_center().x, r.position.y + 60.0) if q.id != "abstieg" else r.get_center() - Vector2(0, 40)
	if q.id == "reden": c = Vector2(r.get_center().x + 10, 286)
	var g := 92.0 if an else 74.0; ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(g, g), Vector2(g, g) * 2.0), false, Color(1.0, 0.66, 0.28, 0.62 + 0.1 * sin(zeit * 4.0)) if an else Color(0.02, 0.03, 0.06, 0.62)); if q.id != "reden": Stil.symbol(ci, "weg/" + q.id, c, g)
	var n: String = q.name; var b := Stil.breite(n, 27, "titel") + 34.0; var p := c + Vector2(0, g * 0.5 + 20.0) if q.id != "reden" else c; Stil.tafel(ci, Rect2(p.x - b * 0.5, p.y - 18, b, 37), Stil.GOLD if an else Color(0.6, 0.48, 0.28, 0.7), Color(0.05, 0.09, 0.11, 0.95), 7.0); Stil.zeile(ci, p + Vector2(0, 10), n, 27, Color("ffe3ae") if an else Stil.BEIN, "titel", 0)
	var m := _marke(q.id); if m > 0: var e := p + Vector2(b * 0.5 - 2, -18); ci.draw_circle(e, 13.0 + sin(zeit * 5.0), Color("d8432f"), true, -1.0, true); Stil.zeile(ci, e + Vector2(0, 7), "!" if q.id == "reden" else str(m), 19, Color.WHITE, "zahl", 0)
func _sprich(ci: CanvasItem) -> void:
	var z: String = _rede[0]; var o := z.begins_with("O:"); var r := Rect2(120, 590, 1040, 170); Stil.tafel(ci, r, Stil.GOLD, Color(0.045, 0.075, 0.10, 0.96), 14.0)
	var t := Stil.bild("figur/odilie" if o else "figur/marthe"); var g := 168.0; var q := Rect2(t.get_width() * (0.13 if o else 0.30), 0, t.get_width() * 0.62, t.get_width() * 0.62) if o else Rect2(t.get_width() * 0.28, 0, t.get_width() * 0.40, t.get_width() * 0.40)
	var bild := Rect2(r.position.x + 12 if o else r.end.x - g - 12, r.position.y - 42, g, g); ci.draw_colored_polygon(Stil.achteck(bild, 12), Color("16323a")); ci.draw_texture_rect_region(t, bild.grow(-4), q); ci.draw_polyline(_zu(Stil.achteck(bild, 12)), Stil.GOLD, 2.5, true)
	var x := r.position.x + (204.0 if o else 30.0); Stil.zeile(ci, Vector2(x, r.position.y + 38), "Odilie Brand" if o else "Marthe Kolk", 27, Color("e8c25a") if o else Color("ff9a78"), "titel"); Stil.satz(ci, Rect2(x, r.position.y + 52, 800, 0), z.substr(3), 25)
	if Eingabe.maus: Stil.zeile(ci, r.end - Vector2(18, 12), "Klicken", 16, Stil.MATT, "text", 1)
