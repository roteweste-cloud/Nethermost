class_name Kauenbild
extends Schirm
## Die Kaue: Drehscheibe zwischen den Abstiegen. Orte im Bild fuehren zu Abstieg, Geaeder, Sammlung, Faehrten, Schichtbuch und Odilie.
const ORTE := [["reden", "Odilie Brand", Rect2(292, 300, 170, 420)], ["abstieg", "Hinab", Rect2(740, 350, 210, 260)], ["geaeder", "Geäder", Rect2(20, 330, 130, 150)], ["faehrten", "Fährten", Rect2(1080, 360, 170, 150)], ["sammlung", "Sammlung", Rect2(520, 330, 170, 130)], ["buch", "Schichtbuch", Rect2(1010, 545, 200, 130)]]      # Rechtecke bei 1280 x 800, _platz rechnet sie auf andere Fenster um
var _odilie: Figur
var _leben := KaueLeben.new()
var _neu_da := ["", 9.0]             # zuletzt aufgestelltes Andenken und wie lange das her ist
var _rede: Array = []                # noch offene Zeilen des Gespraechs
var _rede_id := ""
var _meldet := false                 # Odilie hat etwas Wichtiges zu sagen
var _start := ""                     # Rueckkehr aus Geaeder/Sammlung/Faehrten/Buch: Fokus dort behalten
var _vor_rede := "abstieg"           # Fokus vor dem Gespraech mit Odilie
var _maus_sperre := Vector2.INF      # nach Gespraechsende nicht sofort per Maus-Ueberlappung auf Odilie zurueckspringen
static func neu(st_: Stand, start_ := "") -> Kauenbild: var k := Kauenbild.new(); k.st = st_; k._start = start_; return k
func _ready() -> void:
	grund("ort/kaue"); _grund.add_child(_leben); super(); var f := st.fort; _leben.ruhig = not st.opt.ruettel; _leben.figuren = f.figuren(); var kommt := f.neue_andenken(); _leben.da = Andenken.da(f.abgeholt).filter(func(a: String) -> bool: return not a in kommt)
	_leben.steht.connect(_steht_da); _leben.bringe(kommt)
	_odilie = Figur.neu("odilie", 1.0); _odilie.ort = Vector2(376, 716); add_child(_odilie); move_child(_odilie, 2)
	_rede_id = Gespraeche.naechstes(st.fort); _meldet = Gespraeche.meldet(st.fort) != ""
	_vor_rede = _start if _start != "" and _start != "reden" else "abstieg"
	waehle(_start if _start != "" else "reden" if _meldet else "abstieg")
## Ein neues Andenken ist an seinem Platz angekommen
func _steht_da(id: String) -> void: st.fort.aufgestellt.append(id); st.sichere(); _neu_da = [id, 0.0]; Klang.spiele("stempel"); Klang.spiele("lohn", 1.1, -6.0)
func _platz(r: Rect2) -> Rect2: var m := _grund.scale.x / 0.694444; var g := r.size * m; var p := _grund.position + (r.position + Vector2(71.11, 0)) * m; return Rect2(clampf(p.x, li + 20.0, re - g.x - 20.0), p.y, g.x, g.y)      # im hohen Fenster bleibt alles erreichbar
func _takt(d: float) -> void: _neu_da[1] += d; _leben.zeigt = _leben.unter(_leben.to_local(get_global_mouse_position())) if Eingabe.maus and _rede.is_empty() else ""
func _setze_wahl(i: int) -> void:
	super(i); var id := gewaehlt(); if id != "" and id != "reden" and id != "weiter": _vor_rede = id
func _maus_wahl_erlaubt(i: int, p: Vector2) -> bool:
	if _maus_sperre == Vector2.INF: return true
	if p.distance_to(_maus_sperre) > 14.0 or (i < felder.size() and felder[i].id != "reden"): _maus_sperre = Vector2.INF; return true
	return false
func _baue() -> void:
	if not _rede.is_empty(): feld("weiter", Rect2(120, 590, 1040, 170), _naechste_zeile); return
	for o: Array in ORTE: feld(o[0], o[2] if o[0] == "reden" else _platz(o[2]), _betritt.bind(o[0]), true, {"name": o[1]})
func _betritt(o: String) -> void:
	if o != "reden": ende(o); return
	_rede = Gespraeche.D[_rede_id].zeilen.duplicate(); wahl = 0; zeit = 0.0; baue(); Klang.spiele("seite")
func _naechste_zeile() -> void:
	_rede.pop_front(); zeit = 0.05; if not _rede.is_empty(): Klang.spiele("tick"); return
	Gespraeche.gefuehrt(_rede_id, st.fort); st.sichere(); _rede_id = Gespraeche.naechstes(st.fort); _meldet = Gespraeche.meldet(st.fort) != ""
	_maus_sperre = Eingabe.maus_in(self); baue(); waehle(_vor_rede)
func _zurueck() -> void:
	if not _rede.is_empty(): _naechste_zeile()
	else: ende("titel")
func _hinweise() -> Array: return [["ja", "Weiter"]] if not _rede.is_empty() else [["nein", "Titel"], ["menue", "Menü"], ["ja", "Hingehen"]]
func _marke(o: String) -> int:
	var f := st.fort
	match o:
		"reden": return 1 if _meldet else 0
		"buch": return f.ungelesen.size()
		"faehrten": return f.zu_holen().size()
		"geaeder": return Geaeder.D.keys().filter(func(k: String) -> bool: return f.kaufbar(k) and Geaeder.passt(f.held, k) and not k.ends_with("b")).size() + (1 if f.glut.size() < mini(f.glut_max(), f.eigene_adern() - 1) else 0)
		"sammlung": return f.reife.keys().filter(func(r: String) -> bool: return Patina.stufe(f.reife[r]) >= 2 and not f.eigen.has(r)).size()
	return 0
func _male_hinten(ci: CanvasItem) -> void:
	verlauf(ci, Rect2(li, ob, re - li, 130), Color(0.02, 0.03, 0.06, 0.8), Color(0.02, 0.03, 0.06, 0)); verlauf(ci, Rect2(li, 660, re - li, 140), Color(0.02, 0.03, 0.06, 0), Color(0.02, 0.03, 0.06, 0.75))
func _male(ci: CanvasItem) -> void:
	var f := st.fort; Stil.zeile(ci, Vector2(li + 22, ob + 46), "Die Kaue", 44, Stil.GOLD, "titel", -1, 9); Stil.symbol(ci, "weg/erz", Vector2(re - 190, ob + 32), 44); Stil.zeile(ci, Vector2(re - 162, ob + 43), Sprache.f("%d Erz", f.erz), Stil.passend(Sprache.f("%d Erz", f.erz), 30, 150.0, "zahl"), Color("ffd98a"), "zahl", -1, 7)
	if f.wert("runs") > 0: Stil.zeile(ci, Vector2(li + 40 + Stil.breite("Die Kaue", 44, "titel"), ob + 44), Sprache.f("%d Abstiege, tiefste Sohle %d", [f.wert("runs"), f.wert("sohle_hoch")]), 19, Stil.BEIN, "kursiv", -1, 6)
	if not _rede.is_empty(): _sprich(ci); return
	for q in felder: _schild(ci, q)
	_erzaehle(ci)
## Name und Satz zum Andenken: wenn es gerade ankommt, sonst wenn die Maus darauf zeigt
func _erzaehle(ci: CanvasItem) -> void:
	var neu_: bool = _neu_da[1] < 3.4; var id: String = _neu_da[0] if neu_ else _leben.zeigt; if id == "": return
	var a := clampf(minf(_neu_da[1] * 5.0, (3.4 - _neu_da[1]) * 3.0), 0.0, 1.0) if neu_ else 1.0; var d: Dictionary = Andenken.D[id]; var b := maxf(Stil.breite(d.name, 24, "titel"), Stil.breite(d.text, 17, "kursiv")) + 40.0
	var p := to_local(_leben.to_global(KaueLeben.mitte(id))); var y := p.y - KaueLeben.hoehe(id) * _grund.scale.y * 0.5 - 76.0; if y < ob + 90.0: y = p.y + KaueLeben.hoehe(id) * _grund.scale.y * 0.5 + 10.0
	var r := Rect2(clampf(p.x - b * 0.5, li + 12, re - 12 - b), y, b, 64); Stil.tafel(ci, r, Color(Stil.GOLD, a), Color(0.05, 0.07, 0.10, 0.96 * a), 9.0); Stil.zeile(ci, Vector2(r.get_center().x, y + 28), d.name, 24, Color(Stil.GOLD, a), "titel", 0); Stil.zeile(ci, Vector2(r.get_center().x, y + 51), d.text, 17, Color(Stil.BEIN, a), "kursiv", 0)
func _schild(ci: CanvasItem, q: Dictionary) -> void:
	var r: Rect2 = q.r; var an := ist(q); var c := Vector2(r.get_center().x, r.position.y + 60.0) if q.id != "abstieg" else r.get_center() - Vector2(0, 40)
	if q.id == "reden": c = Vector2(r.get_center().x + 10, 286)
	var g := 92.0 if an else 74.0; ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(g, g), Vector2(g, g) * 2.0), false, Color(1.0, 0.66, 0.28, 0.62 + 0.1 * sin(zeit * 4.0)) if an else Color(0.02, 0.03, 0.06, 0.62)); if q.id != "reden": Stil.symbol(ci, "weg/" + q.id, c, g)
	var n: String = q.name; var b := Stil.breite(n, 27, "titel") + 34.0; var p := c + Vector2(0, g * 0.5 + 20.0) if q.id != "reden" else c; Stil.tafel(ci, Rect2(p.x - b * 0.5, p.y - 18, b, 37), Stil.GOLD if an else Color(0.6, 0.48, 0.28, 0.7), Color(0.05, 0.09, 0.11, 0.95), 7.0); Stil.zeile(ci, p + Vector2(0, 10), n, 27, Color("ffe3ae") if an else Stil.BEIN, "titel", 0)
	var m := _marke(q.id); if m > 0: var e := p + Vector2(b * 0.5 - 2, -18); ci.draw_circle(e, 13.0 + sin(zeit * 5.0), Color("d8432f"), true, -1.0, true); Stil.zeile(ci, e + Vector2(0, 7), "!" if q.id == "reden" else str(m), 19, Color.WHITE, "zahl", 0)
func _sprich(ci: CanvasItem) -> void:
	var z: String = _rede[0]; var o := z.begins_with("O:"); var r := Rect2(120, 590, 1040, 170); Stil.tafel(ci, r, Stil.GOLD, Color(0.045, 0.075, 0.10, 0.96), 14.0)
	var wer: String = "odilie" if o else {"M": "marthe", "J": "jost", "H": "hedwig", "P": "pirmin"}.get(z.left(1), "marthe"); var g := 168.0
	var bild := Rect2(r.position.x + 12 if o else r.end.x - g - 12, r.position.y - 42, g, g); ci.draw_colored_polygon(Stil.achteck(bild, 12), Color("16323a")); kopfbild(ci, wer, bild.grow(-4)); ci.draw_polyline(_zu(Stil.achteck(bild, 12)), Stil.GOLD, 2.5, true)
	var x := r.position.x + (204.0 if o else 30.0); Stil.zeile(ci, Vector2(x, r.position.y + 38), "Odilie Brand" if o else Helden.D[wer].voll, 27, Color("e8c25a") if o else Color(Helden.D[wer].schrift), "titel"); Stil.satz(ci, Rect2(x, r.position.y + 52, 800, 0), z.substr(3), 25)
	if Eingabe.maus: Stil.zeile(ci, r.end - Vector2(18, 12), "Klicken", 16, Stil.MATT, "text", 1)
