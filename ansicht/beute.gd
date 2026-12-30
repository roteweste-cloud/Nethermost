class_name Beutebild
extends Schirm
## Nach dem Kampf: Lohn, vielleicht ein Trank und eine Karte zur Wahl. Nach einem Brocken steigt vorher das Relikt auf, gross und allein (_moment).
## Der Trank kommt von selbst an den Guertel; ist der voll, darf man tauschen.
## Mit dem Geaeder darf man einmal je Sohle neue Karten aufdecken.
var _karten: Array[Kartenbild] = []
var _gewinn := []
var _relikt := ""
var _moment := false                  # das Relikt (oder sein Ersatz) hat gerade den ganzen Schirm
var _fx: Effekt
var _trank := ""
var _voll := false                    # der Trank wartet, weil am Guertel kein Platz ist
var _tauscht := false
const MITTE := Vector2(640, 330)
const GLUT := Color("ffd98a")
static func neu(st_: Stand) -> Beutebild: var b := Beutebild.new(); b.st = st_; b.kopf = true; return b
func _ready() -> void:
	grund("ort/" + st.lauf.zone, 0.6); var a := st.lauf.angebot; _relikt = a.get("relikt", ""); _trank = a.get("trank", "")
	if a.has("geschaerft"): Klang.spiele("brennend")
	if _trank != "": _voll = not st.lauf.nimm_beutetrank(); if not _voll: st.sichere()
	_moment = _relikt != "" or a.has("ersatz"); super(); if _moment: _feiere()
	else: _lege_aus()
## Das Relikt kommt: Licht, Funken, Ring
func _feiere() -> void:
	_fx = Effekt.neu(); _fx.z_index = 70; add_child(_fx); Klang.spiele("truhe"); await warte(0.28); if not _moment: return
	Klang.spiele("relikt_ping"); _fx.strahl(MITTE, GLUT, 1.7); _fx.strahl(MITTE, GLUT, 1.1); _fx.funken(MITTE, 44, 640, GLUT); _fx.ring(MITTE, GLUT, 330, 0.6); _fx.glanz(MITTE, GLUT, 420, 0.8)
func _nimm_relikt() -> void: _moment = false; _relikt = ""; Klang.spiele("ader"); _fx.funken(MITTE, 30, 720, GLUT); _fx.ring(MITTE, GLUT, 420, 0.4); wahl = 0; baue(); _lege_aus()
func _lege_aus() -> void:
	for i in _karten.size():      # die alten fliegen wie ein Faecher weg
		var c := _karten[i]; c.frei = true; var t := c.create_tween().set_parallel(); t.tween_property(c, "position", Vector2(_kx(i) + (i - 1) * 260.0, 1080), 0.34 / tempo).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); t.tween_property(c, "rotation", (i - 1) * 0.9 + 0.2, 0.34 / tempo); t.chain().tween_callback(c.queue_free)
	_karten.clear(); for i in st.lauf.angebot.karten.size():
		var q: Dictionary = st.lauf.angebot.karten[i]; var c := Kartenbild.neu({"id": q.id, "plus": q.plus, "nr": -5 - i, "praeg": st.lauf.ausbau.get("praegung", {}).get(q.id, 0)}); c.setze(Vector2(_kx(i), 950 + i * 60), 0.0, 1.42); c.tempo = 13.0 if tempo < 30.0 else 900.0; _karten.append(c); add_child(c)
func _n() -> int: return st.lauf.angebot.karten.size()
## [Abstand, Groesse, Groesse gewaehlt], damit neben den Karten Platz fuer die Erklaerung bleibt
func _mass() -> Array: return [262.0, 1.42, 1.62] if _n() < 4 else [215.0, 1.25, 1.42] if _n() == 4 else [178.0, 1.12, 1.32]
func _kx(i: int) -> float: return 640.0 + (i - (_n() - 1) * 0.5) * _mass()[0]
func _ky() -> float: return 424.0 if _trank == "" else 440.0
## Zeile unter dem Lohn fuer den Trank
func _plakette() -> Rect2: var t := tranktext(_trank, st.lauf); var br := minf(Stil.breite(t[0] + ": " + t[1], 18) + 90.0 + (190.0 if _voll else 0.0), 900.0); return Rect2(640.0 - br * 0.5, 158, br, 56)
func _baue() -> void:
	if _moment: feld("mitnehmen", Rect2(515, 652, 250, 66), _nimm_relikt); return
	if _tauscht:
		var n := st.lauf.traenke.size(); for i in n: feld("g%d" % i, reihe(n, i, minf(190.0, 1080.0 / n), 210, 300, 18.0), _tausche.bind(i))
		feld("lass", Rect2(525, 640, 230, 62), func() -> void: _tauscht = false; baue(); waehle("trank")); return
	for i in _n(): feld("k%d" % i, Rect2(_kx(i) - 78 * _mass()[1], _ky() - 109 * _mass()[1], 156 * _mass()[1], 218 * _mass()[1]), _nimm.bind(i))
	var zwei: bool = st.lauf.wuehlen > 0 and st.lauf.angebot.lohn > 0; if zwei: feld("wuehlen", Rect2(400, 640, 230, 62), _wuehle)
	feld("nein", Rect2(650 if zwei else 525, 640, 230, 62), ende.bind(-1))
	if _voll: feld("trank", _plakette(), func() -> void: _tauscht = true; baue(); wahl = 0)
func _tausche(i: int) -> void: st.lauf.nimm_beutetrank(i); _voll = false; _tauscht = false; st.sichere(); Klang.spiele("trinken", 1.2); baue(); waehle("k0")
func _nimm(i: int) -> void: gesperrt = true; Klang.spiele("karte"); var c := _karten[i]; c.frei = true; c.z_index = 30; var t := create_tween().set_parallel(); t.tween_property(c, "position", Vector2(re - 220, ob + 20), 0.3 / tempo).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); t.tween_property(c, "scale", Vector2(0.15, 0.15), 0.3 / tempo); t.chain().tween_callback(func() -> void: fertig.emit(i))
func _wuehle() -> void: st.lauf.wuehle(); st.sichere(); Klang.spiele("karte"); _lege_aus(); baue(); waehle("k0")
func _zurueck() -> void:
	if _moment: return
	if _tauscht: _tauscht = false; baue(); waehle("trank")
	else: waehle("nein")
func _takt(_d: float) -> void:
	for i in _karten.size():
		var c := _karten[i]; if c.frei: continue
		c.visible = not _tauscht
		var an := gewaehlt() == "k%d" % i; c.ziel_ort = Vector2(_kx(i), _ky()); c.ziel_mass = _mass()[2] if an else _mass()[1]; c.schein = 1.0 if an else 0.0; c.z_index = 10 if an else 0
func _male_tausch(ci: CanvasItem) -> void:
	var l := st.lauf; ueberschrift(ci, Sprache.t("Der Gürtel ist voll"), Sprache.t("Welchen Trank gießt du weg?"), 122.0); var t := tranktext(_trank, l); var satz: String = t[0] + ": " + t[1]; var br := minf(Stil.breite(satz, 19) + 90.0, 900.0); var r := Rect2(640 - br * 0.5, 186, br, 60)
	Stil.tafel(ci, r, Stil.GOLD); Stil.symbol(ci, "trank/" + _trank, Vector2(r.position.x + 34, 216), 56); Stil.satz(ci, Rect2(r.position.x + 68, 186, br - 82, 60), satz, 19, Stil.BEIN, false, true)
	for i in l.traenke.size():
		var f := felder[i]; var q: Rect2 = f.r; var an := ist(f); if an: ci.draw_texture_rect(Effekt.weich(), q.grow(50), false, Color(1.0, 0.45, 0.25, 0.45))
		Stil.tafel(ci, q, Color("ff8a6a") if an else Color(0.6, 0.48, 0.28, 0.6)); Stil.symbol(ci, "trank/" + l.traenke[i], q.position + Vector2(q.size.x * 0.5, 78), minf(128.0 if an else 116.0, q.size.x - 8.0)); Stil.satz(ci, Rect2(q.position.x + 6, q.position.y + 146, q.size.x - 12, 54), Traenke.D[l.traenke[i]].name, 21 if q.size.x > 150 else 16, Stil.BEIN, true, true)
	if wahl < l.traenke.size(): var u := tranktext(l.traenke[wahl], l); Stil.satz(ci, Rect2(280, 536, 720, 60), u[0] + ": " + u[1], 21, Stil.BEIN, true, true)
	knopf(ci, felder[-1], "Doch nicht")
## Strahlenkranz, das Ding in der Mitte, darunter Name und Wirkung
func _male_moment(ci: CanvasItem) -> void:
	var a := st.lauf.angebot; var t := clampf((zeit - 0.28) / 0.5, 0.0, 1.0); var da := clampf((zeit - 0.65) / 0.4, 0.0, 1.0); var federt := 1.0 + 2.7 * pow(t - 1.0, 3.0) + 1.7 * pow(t - 1.0, 2.0)
	ueberschrift(ci, "Der Brocken gibt etwas frei" if a.als == "brocken" else "Das war es wert", "", 128.0)
	if t > 0.0:
		for i in 14: var w := zeit * 0.16 + TAU * i / 14.0; var v := Vector2.from_angle(w); var q := v.orthogonal() * 30.0; var l := (300.0 + 46.0 * sin(zeit * 1.7 + i * 2.1)) * t; ci.draw_polygon(PackedVector2Array([MITTE, MITTE + v * l + q, MITTE + v * l - q]), PackedColorArray([Color(GLUT, 0.42), Color(GLUT, 0.0), Color(GLUT, 0.0)]))
		var h := 250.0 * t; ci.draw_texture_rect(Effekt.weich(), Rect2(MITTE - Vector2(h, h), Vector2(h, h) * 2.0), false, Color(1.0, 0.62, 0.25, 0.5 + 0.06 * sin(zeit * 2.6)))
		Stil.symbol(ci, "relikt/" + _relikt if _relikt != "" else "weg/erz", MITTE + Vector2(0, -8.0 + 7.0 * sin(zeit * 1.8)), 236.0 * federt)
	var satz: Array = relikttext(_relikt, st.lauf) if _relikt != "" else ["Alles schon in der Tasche", Sprache.f("Hier gibt es kein Relikt mehr, das du nicht schon trägst. Dafür doppeltes Erz: %d.", int(a.erz)) + ("" if a.ersatz == "" else Sprache.f("\nUnd geschärft wird: %s.", Blatt.daten(a.ersatz).name))]
	Stil.zeile(ci, Vector2(640, 546), satz[0], 46, Color(Color("ffe3ae"), da), "titel", 0, 10 if da >= 1.0 else 0); Stil.satz(ci, Rect2(330, 562, 620, 80), satz[1], 24, Color(Stil.BEIN, da), true, true)
	knopf(ci, felder[0], "Mitnehmen" if _relikt != "" else "Weiter", 27)
func _male(ci: CanvasItem) -> void:
	if _moment: _male_moment(ci); return
	if _tauscht: _male_tausch(ci); return
	var a := st.lauf.angebot; var y := 112.0; Stil.zeile(ci, Vector2(640, y), "Nimm eine Karte mit" if a.lohn > 0 else "Eine davon kennst du schon", 50, Stil.GOLD, "titel", 0, 11)
	var teile := []; if a.lohn > 0: teile.append(Sprache.f("+%d Lohn", a.lohn))
	if a.get("erz", 0) > 0: teile.append(Sprache.f("+%d Erz", a.erz))
	if a.has("geschaerft"): teile.append(Sprache.f("Geschärft: %s", Blatt.daten(a.geschaerft).name))
	var s := "     ".join(teile); Stil.zeile(ci, Vector2(640, y + 34), s, 23, Color("ffd98a"), "zahl", 0, 6)
	if _trank != "":
		var t := tranktext(_trank, st.lauf); var r := _plakette(); var an := gewaehlt() == "trank"; if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(60, 34, 60, 34), false, Color(1.0, 0.6, 0.25, 0.4))
		Stil.tafel(ci, r, Color("ff9a7a") if _voll else Color("8fd0dc"), Color(0.10, 0.16, 0.19, 0.97) if an else Color(0.05, 0.08, 0.10, 0.94)); Stil.symbol(ci, "trank/" + _trank, Vector2(r.position.x + 34, r.get_center().y), 54); Stil.satz(ci, Rect2(r.position.x + 68, r.position.y, r.size.x - (242.0 if _voll else 82.0), 56), t[0] + ": " + t[1], 18, Stil.BEIN, false, true)
		if _voll: Stil.satz(ci, Rect2(r.end.x - 160, r.position.y, 150, 56), "Gürtel voll. Tauschen?", 18, Color("ffbe9a"), true, true)
	for f in felder:
		if f.id == "nein": knopf(ci, f, "Keine davon")
		elif f.id == "wuehlen": knopf(ci, f, "Neue Karten")
	var i := wahl; if i < _karten.size() and zeit > 0.5: _erklaere(ci, _karten[i])
func _ansehen() -> Dictionary: return {} if _moment or _tauscht or wahl >= _karten.size() else {"karten": _karten.map(func(c: Kartenbild) -> Dictionary: return c.karte), "i": wahl, "ort": Vector2(_kx(wahl), _ky()), "mass": _mass()[2]}
func _erklaere(ci: CanvasItem, c: Kartenbild) -> void:
	var l := Erklaerung.begriffe(c.karte)
	if l.is_empty(): return
	var frei: float = _kx(0) - 78.0 * _mass()[2] - 14.0 - li; var b := clampf(frei - 12.0, 170.0, 240.0); var links := c.ziel_ort.x < 640.0; Kampfbild.tafeln(ci, Vector2(li + maxf(frei - b - 6.0, 8.0) if links else re - maxf(frei - b - 6.0, 8.0) - b, 268), b, l)
