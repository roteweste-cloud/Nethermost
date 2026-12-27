class_name Sammlungsbild
extends Schirm
## Alles bisher Entdeckte: Karten mit Praegung und Relikte mit Patina. L1/R1 wechselt.
const JE_K := 6
const JE_R := 6
var teil := "karten"
var _karten: Array[Kartenbild] = []
var _ids: Array = []
var _roll := 0.0
static func neu(st_: Stand) -> Sammlungsbild: var s := Sammlungsbild.new(); s.st = st_; return s
func _ready() -> void: _wechsle("relikte" if _wartet_relikt() else "karten"); super()
func _wartet_relikt() -> bool: return st.fort.reife.keys().any(func(r: String) -> bool: return Patina.stufe(st.fort.reife[r]) >= 2 and not st.fort.eigen.has(r))
func _wechsle(t: String) -> void:
	teil = t; _roll = 0.0; for c in _karten: c.queue_free()
	_karten.clear()
	if t == "karten":
		var frei := st.fort.frei("karten"); _ids = Blatt.pool(); _ids.sort_custom(func(a: String, b: String) -> bool: return ("0" if a in frei else "1") + Stapelbild._rang({"id": a, "plus": false}) < ("0" if b in frei else "1") + Stapelbild._rang({"id": b, "plus": false}))
		for i in _ids.size(): var c := Kartenbild.neu({"id": _ids[i], "plus": false, "nr": -i, "praeg": st.fort.praegstufe(_ids[i]) if _ids[i] in st.fort.aktiv else 0}); c.verdeckt = not _ids[i] in frei; _karten.append(c); add_child(c); c.setze(_ort(i), 0.0, 0.9)
	else: var frei := st.fort.frei("relikte"); _ids = Relikte.D.keys(); _ids.sort_custom(func(a: String, b: String) -> bool: return (0 if a in frei else 1) < (0 if b in frei else 1))
	if is_inside_tree(): baue()
func _ort(i: int) -> Vector2: return Vector2(112 + (i % JE_K) * 150.0, 250 + (i / JE_K) * 208.0 - _roll) if teil == "karten" else Vector2(104 + (i % JE_R) * 142.0, 206 + (i / JE_R) * 142.0 - _roll)
func _baue() -> void:
	feld("t_karten", Rect2(li + 40, ob + 62, 170, 46), _wechsle.bind("karten")); feld("t_relikte", Rect2(li + 222, ob + 62, 170, 46), _wechsle.bind("relikte"))
	for i in _ids.size(): var g := Vector2(144, 202) if teil == "karten" else Vector2(130, 130); feld(_ids[i], Rect2(_ort(i) - g * 0.5, g), _druecke.bind(_ids[i]))
	if wahl < 2 and zeit < 0.1: wahl = 2
func _druecke(id: String) -> void:
	var f := st.fort
	if teil == "karten":
		if not id in f.frei("karten"): return
		if f.schalte(id): Klang.spiele("schaerfen" if id in f.aktiv else "tick"); var c := _karten[_ids.find(id)]; c.karte["praeg"] = f.praegstufe(id) if id in f.aktiv else 0; c.queue_redraw()
		else: _ruettel = 1.0; Klang.spiele("nein"); _klage = "Diese Karte ist noch blank. Spiele sie öfter." if f.praegstufe(id) == 0 else "Es wirken schon %d Prägungen. Nimm erst eine andere zurück." % f.plaetze(); _klage_zeit = 2.4
	elif Patina.stufe(int(f.reife.get(id, 0))) >= 2: f.eigen[id] = 1 - int(f.eigen.get(id, 1)); Klang.spiele("ader")
	st.sichere()
var _klage := ""
var _klage_zeit := 0.0
func _zurueck() -> void: st.sichere(); ende()
func _hinweise() -> Array:
	var id := gewaehlt(); var l := [["nein", "Kaue"], ["zieh", ""], ["ablage", "Blättern"]]; var f := st.fort
	if teil == "karten" and id in _ids and f.praegstufe(id) > 0: l.append(["ja", "Prägung abnehmen" if id in f.aktiv else "Prägung einsetzen"])
	elif teil == "relikte" and Patina.stufe(int(f.reife.get(id, 0))) >= 2: l.append(["ja", "Eigenheit wechseln"])
	return l
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _roll = clampf(_roll + (90.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -90.0), 0.0, _bis()); return
	super(e)
func _bis() -> float: return maxf((_ids.size() - 1) / JE_K * 208.0 - 380.0, 0.0) if teil == "karten" else maxf((_ids.size() - 1) / JE_R * 142.0 - 460.0, 0.0)
func _takt(d: float) -> void:
	_klage_zeit = maxf(_klage_zeit - d, 0.0); if Eingabe.gedrueckt("zieh"): _wechsle("karten")
	elif Eingabe.gedrueckt("ablage"): _wechsle("relikte")
	if not Eingabe.maus and wahl >= 2: _roll = lerpf(_roll, clampf((wahl - 2) / JE_K * (208.0 if teil == "karten" else 142.0) - 200.0, 0.0, _bis()), 1.0 - exp(-12.0 * d))
	for i in _ids.size():
		if i + 2 >= felder.size(): break
		var g := Vector2(144, 202) if teil == "karten" else Vector2(130, 130); felder[i + 2].r.position = _ort(i) - g * 0.5
		if teil == "karten": var c := _karten[i]; var an := wahl == i + 2; c.ziel_ort = _ort(i); c.ziel_mass = 1.0 if an else 0.9; c.schein = 1.0 if an else 0.0; c.z_index = 5 if an else 0; c.visible = _ort(i).y > ob - 100 and _ort(i).y < 920
func _male_hinten(ci: CanvasItem) -> void: ci.draw_rect(Rect2(-1000, -800, 3300, 2400), Color(0.035, 0.055, 0.075)); ci.draw_rect(Rect2(946, ob, re - 946, 800 - ob), Color(0.05, 0.09, 0.115)); ci.draw_line(Vector2(946, ob), Vector2(946, 800), Color(0.7, 0.55, 0.3, 0.6), 2.0)
func _male(ci: CanvasItem) -> void:
	var f := st.fort; if teil == "relikte": _relikte(ci)
	ci.draw_rect(Rect2(li, ob, 946 - li, 120), Color(0.035, 0.055, 0.075, 0.97)); Stil.zeile(ci, Vector2(li + 40, ob + 48), "Sammlung", 46, Stil.GOLD, "titel", -1, 6)
	for i in 2: var q := felder[i]; var hier: bool = q.id == "t_" + teil; Stil.tafel(ci, q.r, Stil.GOLD if hier or ist(q) else Color(0.4, 0.42, 0.42, 0.6), Color(0.14, 0.22, 0.25) if hier else Color(0.05, 0.08, 0.1), 7.0); Stil.zeile(ci, (q.r as Rect2).get_center() + Vector2(0, 8), ["Karten", "Relikte"][i], 24, Color("ffe3ae") if hier else Stil.MATT, "titel", 0)
	var frei := f.frei(teil); Stil.zeile(ci, Vector2(926, ob + 48), "%d von %d entdeckt" % [frei.size(), _ids.size()], 20, Stil.BEIN, "text", 1); if teil == "karten": Stil.zeile(ci, Vector2(926, ob + 94), "Prägungen im Einsatz: %d von %d" % [f.aktiv.size(), f.plaetze()], 19, Color("ffd98a"), "fett", 1)
	var id := gewaehlt()
	if id in _ids:
		if teil == "karten": _karte_info(ci, id, id in frei)
		else: _relikt_info(ci, id, id in frei)
	verlauf(ci, Rect2(li, 735, 946 - li, 65), Color(0.035, 0.055, 0.075, 0), Color(0.035, 0.055, 0.075, 0.97)); if _klage_zeit > 0.0: Stil.zeile(ci, Vector2(460, 752), _klage, 21, Color(Stil.ROT, minf(_klage_zeit * 2.0, 1.0)), "fett", 0, 8)
	if Eingabe.maus: Stil.zeile(ci, Vector2(li + 20, 788), "Rechtsklick: zurück", 16, Stil.MATT, "text", -1, 4)
func _x() -> float: return 966.0
func _karte_info(ci: CanvasItem, id: String, frei: bool) -> void:
	var f := st.fort; var x := _x(); var b := 294.0; if not frei: Stil.zeile(ci, Vector2(x, 210), "Noch unentdeckt", 28, Stil.MATT, "titel"); Stil.satz(ci, Rect2(x, 226, b, 0), "Welche Fährte dorthin führt, steht am Brett.", 19, Stil.MATT); return
	var n := int(f.gespielt.get(id, 0)); var s := f.praegstufe(id); Stil.zeile(ci, Vector2(x, 210), Blatt.D[id].name, 30, Stil.GOLD, "titel"); Stil.satz(ci, Rect2(x, 224, b, 0), "%d-mal gespielt" % n, 19)
	_leiste(ci, Rect2(x, 260, b, 16), n, Fortschritt.PRAEG); var y := 300.0
	var haupt := Blatt.haupt({"id": id}); var pz := [0, 20, 30, 30]
	for i in [1, 2, 3]:
		var hat: bool = s >= i; var t: String = ("Beim ersten Ausspielen im Kampf %d %% stärker." % pz[i] if haupt != "" else "Beim ersten Ausspielen im Kampf %d Deckung." % Blatt.PRAEG_DECKUNG[i]) if i < 3 else "Dazu einmal je Kampf: ziehe 1 Karte."
		Stil.zeile(ci, Vector2(x, y + 18), "%s, ab %d" % [Fortschritt.PRAEGNAME[i], Fortschritt.PRAEG[i - 1]], 21, Color("ffd98a") if hat else Stil.MATT, "titel"); y += 26.0 + Stil.satz(ci, Rect2(x, y + 26, b, 0), t, 18, Stil.BEIN if hat else Color(Stil.MATT, 0.7)) + 12.0
	if s > 0: Stil.zeile(ci, Vector2(x, y + 26), "Prägung im Einsatz" if id in f.aktiv else "Prägung ruht", 21, Stil.GRUEN if id in f.aktiv else Stil.MATT, "fett")
func _leiste(ci: CanvasItem, r: Rect2, n: int, stufen: Array) -> void:
	var s := 0; for g: int in stufen: if n >= g: s += 1
	ci.draw_colored_polygon(Stil.achteck(r, 5), Color(0.02, 0.04, 0.05)); for i in stufen.size(): var ab: int = 0 if i == 0 else stufen[i - 1]; var t := clampf(float(n - ab) / (stufen[i] - ab), 0.0, 1.0); var q := Rect2(r.position.x + 2 + i * r.size.x / stufen.size(), r.position.y + 2, (r.size.x / stufen.size() - 4) * t, r.size.y - 4); if t > 0.0: ci.draw_rect(q, Color("ffb24a") if i < s else Color("c98a4a"))
func _relikte(ci: CanvasItem) -> void:
	var f := st.fort; var frei := f.frei("relikte")
	for i in _ids.size():
		var c := _ort(i); if c.y < ob - 40 or c.y > 880: continue
		var id: String = _ids[i]; var an := wahl == i + 2; var da := id in frei; var s := Patina.stufe(int(f.reife.get(id, 0))); var r := Rect2(c - Vector2(62, 62), Vector2(124, 124)); if an: ci.draw_texture_rect(Effekt.weich(), r.grow(36), false, Color(Stil.GOLD, 0.5))
		Stil.tafel(ci, r, Stil.GOLD if an else Color(0.45, 0.42, 0.35, 0.6), Color(0.09, 0.14, 0.17)); Stil.symbol(ci, "relikt/" + id, c - Vector2(0, 6), 92, Color.WHITE if da else Color(0.02, 0.03, 0.05, 0.9)); for k in 3: ci.draw_circle(c + Vector2(-14 + k * 14, 50), 4.5, Color("ffb24a") if k < s else Color(0.2, 0.24, 0.26), true, -1.0, true)
		if s >= 2 and not f.eigen.has(id): ci.draw_circle(c + Vector2(54, -54), 12, Color("d8432f"), true, -1.0, true); Stil.zeile(ci, c + Vector2(54, -47), "!", 19, Color.WHITE, "zahl", 0)
func _relikt_info(ci: CanvasItem, id: String, frei: bool) -> void:
	var f := st.fort; var x := _x(); var b := 294.0; if not frei: Stil.zeile(ci, Vector2(x, 210), "Noch unentdeckt", 28, Stil.MATT, "titel"); Stil.satz(ci, Rect2(x, 226, b, 0), "Welche Fährte dorthin führt, steht am Brett.", 19, Stil.MATT); return
	var n := int(f.reife.get(id, 0)); var s := Patina.stufe(n); Stil.zeile(ci, Vector2(x, 176), Relikte.D[id].name, 28 if Stil.breite(Relikte.D[id].name, 28, "titel") < b else 23, Stil.GOLD, "titel"); Stil.zeile(ci, Vector2(x, 200), Patina.STUFENNAME[s], 19, Color("ffd98a"), "kursiv")
	var y := 214.0; y += Stil.satz(ci, Rect2(x, y, b, 0), Patina.EINS[id].text if s > 0 else Relikte.D[id].text, 19) + 14.0; Stil.zeile(ci, Vector2(x, y + 14), "%d gewonnene Kämpfe zusammen" % n, 17, Stil.MATT); y += 22.0; _leiste(ci, Rect2(x, y, b, 16), n, Patina.SCHWELLE); y += 34.0
	if s == 0: Stil.zeile(ci, Vector2(x, y + 14), "Ab %d Kämpfen:" % Patina.SCHWELLE[0], 18, Stil.MATT, "fett"); y += 20.0 + Stil.satz(ci, Rect2(x, y + 20, b, 0), Patina.EINS[id].text, 18, Color(Stil.MATT, 0.85)) + 14.0
	Stil.zeile(ci, Vector2(x, y + 16), "Eigenheit" + (", wähle eine:" if s >= 2 else " ab %d Kämpfen:" % Patina.SCHWELLE[1]), 19, Stil.BEIN if s >= 2 else Stil.MATT, "fett"); y += 26.0
	for i in 2:
		var e: String = Patina.ZWEI[id][i]; var an := s >= 2 and int(f.eigen.get(id, -1)) == i; var t := Patina.eigen_text(e, s); var h := Stil.satzhoehe(t, 17, b - 24) + 38.0; Stil.tafel(ci, Rect2(x, y, b, h), Stil.GOLD if an else Color(0.4, 0.42, 0.42, 0.5), Color(0.15, 0.2, 0.18) if an else Color(0.05, 0.08, 0.1)); Stil.zeile(ci, Vector2(x + 12, y + 24), Patina.EIGEN[e].name, 21, Color("ffe3ae") if an else Stil.MATT, "titel"); Stil.satz(ci, Rect2(x + 12, y + 30, b - 24, 0), t, 17, Stil.BEIN if s >= 2 else Stil.MATT); y += h + 8.0
	Stil.satz(ci, Rect2(x, y + 4, b, 0), "Ab %d Kämpfen wirkt sie doppelt." % Patina.SCHWELLE[2], 17, Color("ffd98a") if s >= 3 else Stil.MATT)
