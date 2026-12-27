class_name Beutebild
extends Schirm
## Nach dem Kampf: Lohn, vielleicht ein Relikt und eine Karte zur Wahl. Mit dem Geaeder darf man einmal je Sohle neue Karten aufdecken.
var _karten: Array[Kartenbild] = []
var _gewinn := []
var _relikt := ""
static func neu(st_: Stand) -> Beutebild: var b := Beutebild.new(); b.st = st_; b.kopf = true; return b
func _ready() -> void:
	grund("ort/alter_mann", 0.6); var a := st.lauf.angebot; _relikt = a.get("relikt", ""); super(); _lege_aus()
func _lege_aus() -> void:
	for c in _karten: c.queue_free()
	_karten.clear(); for i in st.lauf.angebot.karten.size():
		var q: Dictionary = st.lauf.angebot.karten[i]; var c := Kartenbild.neu({"id": q.id, "plus": q.plus, "nr": -5 - i, "praeg": st.lauf.ausbau.get("praegung", {}).get(q.id, 0)}); c.setze(Vector2(_kx(i), 950 + i * 60), 0.0, 1.42); c.tempo = 13.0 if tempo < 30.0 else 900.0; _karten.append(c); add_child(c)
func _n() -> int: return st.lauf.angebot.karten.size()
## [Abstand, Groesse, Groesse gewaehlt], damit neben den Karten Platz fuer die Erklaerung bleibt
func _mass() -> Array: return [262.0, 1.42, 1.62] if _n() < 4 else [215.0, 1.25, 1.42] if _n() == 4 else [178.0, 1.12, 1.32]
func _kx(i: int) -> float: return 640.0 + (i - (_n() - 1) * 0.5) * _mass()[0]
func _ky() -> float: return 424.0 if _relikt == "" else 440.0
func _baue() -> void:
	for i in _n(): feld("k%d" % i, Rect2(_kx(i) - 78 * _mass()[1], _ky() - 109 * _mass()[1], 156 * _mass()[1], 218 * _mass()[1]), _nimm.bind(i))
	var zwei: bool = st.lauf.wuehlen > 0 and st.lauf.angebot.lohn > 0; if zwei: feld("wuehlen", Rect2(400, 640, 230, 62), _wuehle)
	feld("nein", Rect2(650 if zwei else 525, 640, 230, 62), ende.bind(-1))
func _nimm(i: int) -> void: gesperrt = true; Klang.spiele("karte"); var c := _karten[i]; c.frei = true; c.z_index = 30; var t := create_tween().set_parallel(); t.tween_property(c, "position", Vector2(re - 220, ob + 20), 0.3 / tempo).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); t.tween_property(c, "scale", Vector2(0.15, 0.15), 0.3 / tempo); t.chain().tween_callback(func() -> void: fertig.emit(i))
func _wuehle() -> void: st.lauf.wuehle(); st.sichere(); Klang.spiele("karte"); _lege_aus(); baue(); waehle("k0")
func _zurueck() -> void: waehle("nein")
func _takt(_d: float) -> void:
	for i in _karten.size():
		var c := _karten[i]; if c.frei: continue
		var an := gewaehlt() == "k%d" % i; c.ziel_ort = Vector2(_kx(i), _ky()); c.ziel_mass = _mass()[2] if an else _mass()[1]; c.schein = 1.0 if an else 0.0; c.z_index = 10 if an else 0
func _male(ci: CanvasItem) -> void:
	var a := st.lauf.angebot; var y := 112.0; Stil.zeile(ci, Vector2(640, y), "Nimm eine Karte mit" if a.lohn > 0 else "Eine davon kennst du schon", 50, Stil.GOLD, "titel", 0, 11)
	var teile := []; if a.lohn > 0: teile.append("+%d Lohn" % a.lohn)
	if a.get("erz", 0) > 0: teile.append("+%d Erz" % a.erz)
	var s := "     ".join(teile); var b := Stil.breite(s, 23, "zahl"); Stil.zeile(ci, Vector2(640, y + 34), s, 23, Color("ffd98a"), "zahl", 0, 6)
	if _relikt != "":
		var t := relikttext(_relikt, st.lauf); var satz: String = t[0] + ": " + t[1].replace("\n", " "); var br := minf(Stil.breite(satz, 18) + 90.0, 900.0); var r := Rect2(640 - br * 0.5, y + 46, br, 56); Stil.tafel(ci, r, Stil.GOLD); Stil.symbol(ci, "relikt/" + _relikt, Vector2(r.position.x + 34, r.get_center().y), 54); Stil.satz(ci, Rect2(r.position.x + 68, r.position.y, br - 82, 56), satz, 18, Stil.BEIN, false, true)
	for f in felder:
		if f.id == "nein": knopf(ci, f, "Keine davon")
		elif f.id == "wuehlen": knopf(ci, f, "Neue Karten")
	var i := wahl; if i < _karten.size() and zeit > 0.5: _erklaere(ci, _karten[i])
	if b < 0.0: return
func _erklaere(ci: CanvasItem, c: Kartenbild) -> void:
	var l := []; for s: String in Stil.stichworte(c.karte): l.append([Stil.STICHWORT[s][0], Stil.STICHWORT[s][1], Stil.wortfarbe(Stil.STICHWORT[s][0], Stil.BEIN), ""])
	if l.is_empty(): return
	var frei: float = _kx(0) - 78.0 * _mass()[2] - 14.0 - li; var b := clampf(frei - 12.0, 170.0, 240.0); var links := c.ziel_ort.x < 640.0; Kampfbild.tafeln(ci, Vector2(li + maxf(frei - b - 6.0, 8.0) if links else re - maxf(frei - b - 6.0, 8.0) - b, 268), b, l)
