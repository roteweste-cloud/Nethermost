class_name Deckwahl
extends Schirm
## Eine Karte aus dem Deck aussuchen: schaerfen, entfernen, verdoppeln oder tauschen. Rechts steht gross, was mit ihr geschieht.
const TITEL := {"schaerfen": ["Schärfe eine Karte", "Schärfen"], "entfernen": ["Entferne eine Karte", "Entfernen"], "verdoppeln": ["Verdopple eine Karte", "Verdoppeln"], "tauschen": ["Tausche eine Karte", "Tauschen"]}
const JE := 5
var tun := "schaerfen"
var zurueck := false                 # darf man abbrechen?
var _karten: Array[Kartenbild] = []
var _platz: Array[int] = []
var _roll := 0.0
var _gross: Kartenbild
var _neu: Kartenbild
static func neu(st_: Stand, tun_: String, zurueck_: bool) -> Deckwahl: var d := Deckwahl.new(); d.st = st_; d.tun = tun_; d.zurueck = zurueck_; d.kopf = true; return d
func _ready() -> void:
	_platz.assign(st.lauf.waehlbar(tun)); _platz.sort_custom(func(a: int, b: int) -> bool: return Stapelbild._rang(st.lauf.deck[a]) < Stapelbild._rang(st.lauf.deck[b]))
	for i in _platz.size(): var c := Kartenbild.neu(st.lauf.deck[_platz[i]]); _karten.append(c); add_child(c); c.setze(_ort(i), 0.0, 0.94)
	for n in 2:
		var c := Kartenbild.neu(st.lauf.deck[_platz[0]]); add_child(c); c.setze(Vector2(1050 + n * 10, 330 + n * 40), 0.0, 1.42); c.z_index = 30
		if n == 0: _gross = c
		else: _neu = c; c.vergleich = tun == "schaerfen"
	fest = true; grund("ort/tisch", 0.4); _fx.z_index = 70; add_child(_fx); super()
func _ort(i: int) -> Vector2: return Vector2(130 + (i % JE) * 160.0, 262 + (i / JE) * 220.0 - _roll)
func _baue() -> void: for i in _platz.size(): feld("p%d" % _platz[i], Rect2(_ort(i) - Vector2(75, 105), Vector2(150, 210)), _nimm.bind(i))
## Schaerfen bekommt seinen Schlag auf den Amboss, alles andere geht sofort
func _nimm(i: int) -> void:
	if tun != "schaerfen": Klang.spiele("karte"); ende(_platz[i]); return
	if gesperrt: return
	gesperrt = true; Klang.spiele("amboss"); var p := Vector2(1050, 562); _fx.funken(p, 46, 760, Color("ffc860")); _fx.ring(p, Color("ffd98a"), 280, 0.4); _fx.glanz(p, Color("ffd98a"), 380, 0.45); _fx.strahl(p, Color("ffc860"), 0.6); _neu.blitze(); await warte(0.5); fertig.emit(_platz[i])
var _fx := Effekt.neu()
func _zurueck() -> void: if zurueck: ende(-1)
func _ansehen() -> Dictionary: return {} if wahl >= _karten.size() else {"karten": _karten.map(func(c: Kartenbild) -> Dictionary: return c.karte), "i": wahl, "ort": _karten[wahl].ziel_ort, "mass": 1.04}
func _hinweise() -> Array: return ([["nein", "Zurück"]] if zurueck else []) + [["ja", TITEL[tun][1]]]
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _roll = clampf(_roll + (90.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -90.0), 0.0, _bis()); return
	super(e)
func _bis() -> float: return maxf(((_platz.size() - 1) / JE - 1) * 220.0 - 60.0, 0.0)
func _takt(d: float) -> void:
	if not Eingabe.maus: _roll = lerpf(_roll, clampf((wahl / JE) * 220.0 - 150.0, 0.0, _bis()), 1.0 - exp(-12.0 * d))
	for i in _karten.size(): var an := i == wahl; _karten[i].ziel_ort = _ort(i); _karten[i].ziel_mass = 1.04 if an else 0.94; _karten[i].z_index = 5 if an else 0; _karten[i].schein = 1.0 if an else 0.0; _karten[i].visible = _ort(i).y > ob - 60; felder[i].r.position = _ort(i) - Vector2(75, 105)
	var k: Dictionary = st.lauf.deck[_platz[wahl]]; var hoch := tun != "schaerfen"; _gross.karte = k; _gross.queue_redraw(); _gross.ziel_ort = Vector2(1050, 390) if hoch else Vector2(1050, 268); _gross.ziel_mass = 1.55 if hoch else 1.22
	_neu.visible = not hoch or tun == "verdoppeln"
	if _neu.visible:
		var q := k.duplicate()
		if tun == "schaerfen": q.plus = true
		else: _gross.ziel_ort = Vector2(1010, 380)
		_neu.karte = q; _neu.queue_redraw(); _neu.ziel_ort = Vector2(1050, 562) if tun == "schaerfen" else Vector2(1100, 410); _neu.ziel_mass = 1.42 if tun == "schaerfen" else 1.5; _neu.schein = 0.9; _neu.scheinfarbe = Stil.GRUEN if tun == "schaerfen" else Stil.GOLD
func _male_hinten(ci: CanvasItem) -> void: laterne(ci, zeit, Rect2(-190, -170, 620, 620), 0.26); umrande(ci); ci.draw_rect(Rect2(880, ob, re - 880, 800 - ob), Color(0.03, 0.05, 0.075, 0.66)); ci.draw_line(Vector2(880, ob), Vector2(880, 800), Color(0.7, 0.55, 0.3, 0.6), 2.0); staub(ci, zeit if st.opt.ruettel else 0.0, Rect2(li, 0, re - li, 800), 16)
func _male(ci: CanvasItem) -> void:
	kopfstreifen(ci, "ort/tisch", 132, Color(0.30, 0.31, 0.36), li, 880); Stil.zeile(ci, Vector2(460, 114), TITEL[tun][0], 44, Stil.GOLD, "titel", 0, 8)
	if Eingabe.maus: Stil.zeile(ci, Vector2(1050, 772), Sprache.f("Anklicken: %s", TITEL[tun][1]), 18, Stil.MATT, "text", 0, 4); if zurueck: Stil.zeile(ci, Vector2(li + 20, 786), "Rechtsklick: zurück", 17, Stil.MATT, "text", -1, 4)
	var c := _karten[wahl]; Erklaerung.neben(ci, c.karte, c.ziel_ort, c.ziel_mass, 874.0, 140.0)
	if tun == "tauschen": Stil.zeile(ci, Vector2(1050, 622), "gegen eine zufällige seltene Karte", 19, Stil.BEIN, "kursiv", 0, 5)
	elif tun == "entfernen": Stil.zeile(ci, Vector2(1050, 622), "verschwindet für immer aus dem Deck", 19, Stil.BEIN, "kursiv", 0, 5)
