class_name Sammlungsbild
extends Schirm
## Alles bisher Entdeckte: Karten mit Praegung, Relikte mit Patina, Traenke. L1/R1 wechselt.
const JE_K := 6
const JE_R := 6
const TEILE := ["karten", "relikte", "traenke", "chronik"]
var R: int:                           # so viele Felder gehoeren den Reitern und dem Figurenwechsel
	get: return TEILE.size() + (1 if _figur_da() else 0)
func _figur_da() -> bool: return st.fort.figuren().size() > 1
var teil := "karten"
var _karten: Array[Kartenbild] = []
var _ids: Array = []
var _roll := 0.0
static func neu(st_: Stand) -> Sammlungsbild: var s := Sammlungsbild.new(); s.st = st_; return s
func _ready() -> void: fest = true; grund("ort/sammlung", 0.08); _wechsle("relikte" if _wartet_relikt() else "karten"); super()
func _wartet_relikt() -> bool: return st.fort.reife.keys().any(func(r: String) -> bool: return Patina.stufe(st.fort.reife[r]) >= 2 and not st.fort.eigen.has(r))
func _wechsle(t: String) -> void:
	Stil.wer = st.fort.held
	teil = t; _roll = 0.0; for c in _karten: c.queue_free()
	_karten.clear()
	if t == "karten":
		_ids = Blatt.pool("", st.fort.held); var frei: Array = st.fort.frei("karten") + Blatt.legenden(st.fort.held).filter(st.fort.kennt_karte); _ids.append_array(Blatt.legenden(st.fort.held)); _ids.sort_custom(func(a: String, b: String) -> bool: return ("0" if a in frei else "1") + Stapelbild._rang({"id": a, "plus": false}) < ("0" if b in frei else "1") + Stapelbild._rang({"id": b, "plus": false}))
		for i in _ids.size(): var c := Kartenbild.neu({"id": _ids[i], "plus": false, "nr": -i, "praeg": st.fort.praegstufe(_ids[i]) if _ids[i] in st.fort.aktiv else 0}); c.verdeckt = not _ids[i] in frei; _karten.append(c); add_child(c); c.setze(_ort(i), 0.0, 0.9)
	elif t == "chronik": _ids = range(st.fort.chronik.size()).map(func(i: int) -> String: return "c%d" % i)
	else: var frei := st.fort.frei(t); _ids = Relikte.D.keys() if t == "relikte" else Traenke.D.keys(); _ids.sort_custom(func(a: String, b: String) -> bool: return (0 if a in frei else 1) < (0 if b in frei else 1))
	if is_inside_tree(): baue()
## Je Reiter: Spalten, Zeilenhoehe, Feldgroesse
func _je() -> int: return 1 if teil == "chronik" else JE_K
func _hoch() -> float: return 208.0 if teil == "karten" else 68.0 if teil == "chronik" else 142.0
func _gr() -> Vector2: return Vector2(144, 202) if teil == "karten" else Vector2(846, 62) if teil == "chronik" else Vector2(130, 130)
func _ort(i: int) -> Vector2: return Vector2(474, 168 + i * 68.0 - _roll) if teil == "chronik" else Vector2(101 + (i % JE_K) * 146.0, 250 + (i / JE_K) * 208.0 - _roll) if teil == "karten" else Vector2(104 + (i % JE_R) * 142.0, 206 + (i / JE_R) * 142.0 - _roll)
func _baue() -> void:
	Stil.wer = st.fort.held
	for i in TEILE.size(): feld("t_" + TEILE[i], Rect2(li + 40 + i * 158, ob + 62, 150, 46), _wechsle.bind(TEILE[i]))
	if _figur_da(): feld("figur", Rect2(li + 40 + TEILE.size() * 158, ob + 62, 150, 46), _andere_figur)
	for i in _ids.size(): var g := _gr(); feld(_ids[i], Rect2(_ort(i) - g * 0.5, g), _druecke.bind(_ids[i]))
	if wahl < R and zeit < 0.1 and not _ids.is_empty(): wahl = R
## Karten und Praegungen gelten je Figur
func _andere_figur() -> void: st.fort.held = naechste_figur(st.fort.held, 1, false); st.sichere(); _wechsle(teil); waehle("figur")
func _druecke(id: String) -> void:
	var f := st.fort
	if teil == "karten":
		if not f.kennt_karte(id): return
		if f.schalte(id): Klang.spiele("schaerfen" if id in f.aktiv else "tick"); var c := _karten[_ids.find(id)]; c.karte["praeg"] = f.praegstufe(id) if id in f.aktiv else 0; c.queue_redraw()
		else: _ruettel = 1.0; Klang.spiele("nein"); _klage = "Legendäre Karten nehmen keine Prägung an." if Blatt.legendaer(id) else "Diese Karte ist noch blank. Spiele sie öfter." if f.praegstufe(id) == 0 else Sprache.f("Es wirken schon %d Prägungen. Nimm erst eine andere zurück.", f.plaetze()); _klage_zeit = 2.4
	elif teil == "chronik": DisplayServer.clipboard_set(str(f.chronik[int(id.substr(1))].saat)); Klang.spiele("tick"); _klage = "Saat kopiert."; _klage_zeit = 2.0; return
	elif teil == "relikte" and Patina.stufe(int(f.reife.get(id, 0))) >= 2: f.eigen[id] = 1 - int(f.eigen.get(id, 1)); Klang.spiele("ader")
	st.sichere()
var _klage := ""
var _klage_zeit := 0.0
func _zurueck() -> void: st.sichere(); ende()
func _ansehen() -> Dictionary:
	if teil != "karten" or not gewaehlt() in _ids or _karten[_ids.find(gewaehlt())].verdeckt: return {}
	var da := _karten.filter(func(c: Kartenbild) -> bool: return not c.verdeckt); var c := _karten[_ids.find(gewaehlt())]; return {"karten": da.map(func(q: Kartenbild) -> Dictionary: return q.karte), "i": da.find(c), "ort": c.ziel_ort, "mass": 1.0}
func _hinweise() -> Array:
	var id := gewaehlt(); var l := [["nein", "Kaue"], ["zieh", ""], ["ablage", "Blättern"]]; var f := st.fort
	if teil == "karten" and id in _ids and f.praegstufe(id) > 0: l.append(["ja", "Prägung abnehmen" if id in f.aktiv else "Prägung einsetzen"])
	elif teil == "chronik" and id in _ids: l.append(["ja", "Saat kopieren"])
	elif teil == "relikte" and Patina.stufe(int(f.reife.get(id, 0))) >= 2: l.append(["ja", "Eigenheit wechseln"])
	return l
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _roll = clampf(_roll + (90.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -90.0), 0.0, _bis()); return
	super(e)
func _bis() -> float: return maxf(_ids.size() * 68.0 - 560.0, 0.0) if teil == "chronik" else maxf((_ids.size() - 1) / JE_K * 208.0 - 380.0, 0.0) if teil == "karten" else maxf((_ids.size() - 1) / JE_R * 142.0 - 460.0, 0.0)
func _takt(d: float) -> void:
	_klage_zeit = maxf(_klage_zeit - d, 0.0); if _ueber != null: pass
	elif Eingabe.gedrueckt("zieh"): _blaettere(-1)
	elif Eingabe.gedrueckt("ablage"): _blaettere(1)
	if not Eingabe.maus and wahl >= R: _roll = lerpf(_roll, clampf((wahl - R) / _je() * _hoch() - 200.0, 0.0, _bis()), 1.0 - exp(-12.0 * d))
	for i in _ids.size():
		if i + R >= felder.size(): break
		var g := _gr(); felder[i + R].r.position = _ort(i) - g * 0.5
		if teil == "karten": var c := _karten[i]; var an := wahl == i + R; c.ziel_ort = _ort(i); c.ziel_mass = 1.0 if an else 0.9; c.schein = 1.0 if an else 0.0; c.z_index = 5 if an else 0; c.visible = _ort(i).y > ob - 100 and _ort(i).y < 920
func _blaettere(v: int) -> void: Klang.spiele("seite"); _wechsle(TEILE[posmod(TEILE.find(teil) + v, TEILE.size())]); wahl = R if not _ids.is_empty() else TEILE.find(teil)
func _male_hinten(ci: CanvasItem) -> void: 
	laterne(ci, zeit, Rect2(1114 - 230, 66 - 230, 460, 460), 0.30); laterne(ci, zeit + 7.0, Rect2(-220, -120, 560, 560), 0.10)
	for q: Array in [[Vector2(30, 712), Color(0.25, 0.95, 0.9), 0.0], [Vector2(80, 732), Color(1.0, 0.55, 0.2), 2.1]]: ci.draw_texture_rect(Effekt.weich(), Rect2(q[0] - Vector2(110, 110), Vector2(220, 220)), false, Color(q[1], 0.16 + 0.09 * sin(zeit * 1.3 + q[2])))
	umrande(ci); staub(ci, zeit if st.opt.ruettel else 0.0, Rect2(li, 0, 904 - li, 800), 18)
func _male(ci: CanvasItem) -> void:
	var f := st.fort; if teil == "chronik": _chronik(ci)
	elif teil != "karten": _dinge(ci)
	kopfstreifen(ci, "ort/sammlung", ob + 120.0, Color(0.8, 0.8, 0.83), li, 904); Stil.zeile(ci, Vector2(li + 40, ob + 48), "Sammlung", 46, Stil.GOLD, "titel", -1, 6)
	if _figur_da(): var h := felder[TEILE.size()]; Stil.tafel(ci, h.r, Stil.GOLD if ist(h) else Color(0.4, 0.42, 0.42, 0.6), Color(0.05, 0.08, 0.1), 7.0); kopfbild(ci, f.held, Rect2(h.r.position + Vector2(5, 4), Vector2(38, 38))); Stil.zeile(ci, h.r.position + Vector2(52, 31), Helden.D[f.held].name, 24, Color("ffe3ae"), "titel")
	for i in TEILE.size(): var q := felder[i]; var hier: bool = q.id == "t_" + teil; Stil.tafel(ci, q.r, Stil.GOLD if hier or ist(q) else Color(0.4, 0.42, 0.42, 0.6), Color(0.14, 0.22, 0.25) if hier else Color(0.05, 0.08, 0.1), 7.0); Stil.zeile(ci, (q.r as Rect2).get_center() + Vector2(0, 8), ["Karten", "Relikte", "Tränke", "Chronik"][i], 24, Color("ffe3ae") if hier else Stil.MATT, "titel", 0)
	var frei: Array = [] if teil == "chronik" else _ids.filter(f.kennt_karte) if teil == "karten" else f.frei(teil).filter(func(q: String) -> bool: return q in _ids); Stil.zeile(ci, Vector2(890, ob + 26), Sprache.f("Die letzten %d Abstiege", _ids.size()) if teil == "chronik" else Sprache.f("%d von %d entdeckt", [frei.size(), _ids.size()]), 20, Stil.BEIN, "text", 1); if teil == "karten": Stil.zeile(ci, Vector2(890, ob + 50), Sprache.f("Prägungen im Einsatz: %d von %d", [f.aktiv.size(), f.plaetze()]), 19, Color("ffd98a"), "fett", 1)
	var id := gewaehlt()
	if id in _ids:
		if teil == "karten": _karte_info(ci, id, id in frei)
		elif teil == "chronik": _chronik_info(ci, f.chronik[int(id.substr(1))])
		elif teil == "relikte": _relikt_info(ci, id, id in frei)
		else: _trank_info(ci, id, id in frei)
	if teil == "karten" and id in _ids: var c := _karten[_ids.find(id)]; if not c.verdeckt: Erklaerung.neben(ci, c.karte, c.ziel_ort, c.ziel_mass, 902.0, 126.0)
	verlauf(ci, Rect2(li, 735, 904 - li, 65), Color(0.03, 0.045, 0.06, 0), Color(0.03, 0.045, 0.06, 0.9)); if _klage_zeit > 0.0: Stil.zeile(ci, Vector2(460, 752), _klage, 21, Color(Stil.ROT, minf(_klage_zeit * 2.0, 1.0)), "fett", 0, 8)
	if Eingabe.maus: Stil.zeile(ci, Vector2(li + 20, 788), "Rechtsklick: zurück", 16, Stil.MATT, "text", -1, 4)
static func _datum(s: String) -> String: var t := s.split("-"); return s if Sprache.jetzt in ["en", "zh"] else "%d.%d.%s" % [int(t[2]), int(t[1]), t[0]] if t.size() == 3 else s
func _chronik(ci: CanvasItem) -> void:
	if _ids.is_empty(): Stil.zeile(ci, Vector2(480, 330), "Noch kein Abstieg liegt hinter dir.", 24, Stil.MATT, "kursiv", 0); return
	for i in _ids.size():
		var c := _ort(i); if c.y < ob + 60 or c.y > 860: continue
		var q: Dictionary = st.fort.chronik[i]; var r := Rect2(c - _gr() * 0.5, _gr()); var an := wahl == i + R; var auf: bool = q.ausgang == "aufgefahren"; Stil.tafel(ci, r, Stil.GOLD if an else Color(0.45, 0.42, 0.35, 0.5), Color(0.10, 0.16, 0.19) if an else Color(0.05, 0.08, 0.10)); Stil.symbol(ci, "weg/abstieg" if auf else "weg/waechter", r.position + Vector2(34, 31), 46)
		Stil.zeile(ci, r.position + Vector2(68, 27), Sprache.f("Sohle %d%s", [q.sohle, Sprache.t(", aufgefahren") if auf else Sprache.f(", Etage %d", (int(q.etage) + 1))]), 22, Stil.GOLD if auf else Stil.BEIN, "titel"); var a: Dictionary = Helden.ASPEKTE.get(q.aspekt, {}); Stil.zeile(ci, r.position + Vector2(68, 50), Sprache.t(a.get("name", "")) + (Sprache.f(" · Tiefendruck %d", q.druck) if int(q.druck) > 0 else "") + (Sprache.t(" · Tages-Abstieg") if int(q.tag) > 0 else ""), 16, Stil.MATT)
		for n in mini(q.relikte.size(), 10): if Stil.gibt("relikt/" + q.relikte[n]): Stil.symbol(ci, "relikt/" + q.relikte[n], r.position + Vector2(376 + n * 32, 31), 30)
		Stil.zeile(ci, Vector2(r.end.x - 16, r.position.y + 27), _datum(q.datum), 17, Stil.BEIN, "text", 1); Stil.zeile(ci, Vector2(r.end.x - 16, r.position.y + 50), Sprache.f("%d Erz", q.erz), 17, Color("ffd98a"), "zahl", 1)
func _chronik_info(ci: CanvasItem, q: Dictionary) -> void:
	var x := _x(); var b := 294.0; Stil.zeile(ci, Vector2(x, 178), Sprache.f("Sohle %d", q.sohle), 32, Stil.GOLD, "titel"); var g: String = q.gegner; var y := 190.0
	y += Stil.satz(ci, Rect2(x, y, b, 0), "Mit allem Erz aufgefahren." if q.ausgang == "aufgefahren" else Sprache.f("Gefallen: %s", Gegner.D[g].name) if Gegner.D.has(g) else "Aufgegeben.", 18) + 4.0; y += Stil.satz(ci, Rect2(x, y, b, 0), Sprache.f("%d Kämpfe, Saat %d", [q.kaempfe, q.saat]), 17, Stil.MATT) + 10.0
	var alle: Array = q.schluss.map(func(s: String) -> String: return "ss_" + s) + q.relikte; var m := clampf(b / maxf(ceilf(alle.size() / 3.0), 7.0), 18.0, 40.0); var je := maxi(int(b / m), 1); var n := 0
	for r: String in alle: if Stil.gibt("relikt/" + r): Stil.symbol(ci, "relikt/" + r, Vector2(x + (n % je + 0.5) * m, y + (n / je + 0.5) * m), m * 0.94); n += 1
	y += ceilf(n / float(je)) * m + 14.0; Stil.zeile(ci, Vector2(x, y + 14), Sprache.f("%d Karten", q.deck.size()), 20, Stil.BEIN, "titel"); y += 24.0; var z := {}
	for k: Array in q.deck: if Blatt.D.has(k[0]): var s: String = Sprache.t(Blatt.D[k[0]].name) + ("+" if k[1] else ""); z[s] = z.get(s, 0) + 1
	var namen := z.keys(); namen.sort(); var gr := 16; while gr > 12 and Stil.satzhoehe(", ".join(namen.map(func(s: String) -> String: return ("%d× " % z[s] if z[s] > 1 else "") + s)), gr, b) > 770.0 - y: gr -= 1
	Stil.satz(ci, Rect2(x, y, b, 0), ", ".join(namen.map(func(s: String) -> String: return ("%d× " % z[s] if z[s] > 1 else "") + s)), gr, Stil.BEIN)
func _x() -> float: return 966.0
func _karte_info(ci: CanvasItem, id: String, frei: bool) -> void:
	var f := st.fort; var x := _x(); var b := 294.0; if not frei: Stil.zeile(ci, Vector2(x, 210), "Noch unentdeckt", 28, Stil.MATT, "titel"); Stil.satz(ci, Rect2(x, 226, b, 0), Raenge.woher("karten", id), 19, Stil.MATT); return
	var n := int(f.gespielt.get(id, 0)); var s := f.praegstufe(id); Stil.zeile(ci, Vector2(x, 210), Blatt.D[id].name, 30, Stil.GOLD, "titel"); Stil.satz(ci, Rect2(x, 224, b, 0), Sprache.f("%d-mal gespielt", n), 19)
	_leiste(ci, Rect2(x, 260, b, 16), n, Fortschritt.PRAEG); var y := 300.0
	var haupt := Blatt.haupt({"id": id}); var pz: Array = Blatt.PRAEG.map(func(q: float) -> int: return roundi(q * 100))
	for i in [1, 2, 3]:
		var hat: bool = s >= i; var t: String = (Sprache.f("Beim ersten Ausspielen im Kampf %d %% stärker.", pz[i]) if haupt != "" else Sprache.f("Beim ersten Ausspielen im Kampf %d Deckung.", Blatt.PRAEG_DECKUNG[i])) if i < 3 else "Dazu einmal je Kampf: ziehe 1 Karte."
		Stil.zeile(ci, Vector2(x, y + 18), Sprache.f("%s, ab %d", [Fortschritt.PRAEGNAME[i], Fortschritt.PRAEG[i - 1]]), 21, Color("ffd98a") if hat else Stil.MATT, "titel"); y += 26.0 + Stil.satz(ci, Rect2(x, y + 26, b, 0), t, 18, Stil.BEIN if hat else Color(Stil.MATT, 0.7)) + 12.0
	if s > 0: Stil.zeile(ci, Vector2(x, y + 26), "Prägung im Einsatz" if id in f.aktiv else "Prägung ruht", 21, Stil.GRUEN if id in f.aktiv else Stil.MATT, "fett")
func _leiste(ci: CanvasItem, r: Rect2, n: int, stufen: Array) -> void:
	var s := 0; for g: int in stufen: if n >= g: s += 1
	ci.draw_colored_polygon(Stil.achteck(r, 5), Color(0.02, 0.04, 0.05)); for i in stufen.size(): var ab: int = 0 if i == 0 else stufen[i - 1]; var t := clampf(float(n - ab) / (stufen[i] - ab), 0.0, 1.0); var q := Rect2(r.position.x + 2 + i * r.size.x / stufen.size(), r.position.y + 2, (r.size.x / stufen.size() - 4) * t, r.size.y - 4); if t > 0.0: ci.draw_rect(q, Color("ffb24a") if i < s else Color("c98a4a"))
func _dinge(ci: CanvasItem) -> void:
	var f := st.fort; var frei := f.frei(teil); var rel := teil == "relikte"
	for i in range(0, _ids.size(), JE_R):      # Regalbretter, sie rollen mit
		var y := _ort(i).y + 48.0; if y < ob or y > 860: continue
		ci.draw_rect(Rect2(22, y + 15, 878, 13), Color(0, 0, 0, 0.28)); ci.draw_rect(Rect2(18, y, 884, 16), Color("4a3020")); ci.draw_rect(Rect2(18, y, 884, 4), Color("7d5535")); ci.draw_rect(Rect2(18, y + 15, 884, 1.5), Color("20140e"))
	for i in _ids.size():
		var c := _ort(i); if c.y < ob - 40 or c.y > 880: continue
		var id: String = _ids[i]; var an := wahl == i + R; var da := id in frei; var s := Patina.stufe(int(f.reife.get(id, 0))); var r := Rect2(c - Vector2(62, 62), Vector2(124, 124)); if an: ci.draw_texture_rect(Effekt.weich(), r.grow(36), false, Color(Stil.GOLD, 0.5))
		ci.draw_texture_rect(Effekt.weich(), Rect2(c + Vector2(-50, 34), Vector2(100, 26)), false, Color(0, 0, 0, 0.55)); var wiegt := 0.05 * sin(zeit * 3.4) if an and da and st.opt.ruettel else 0.0
		ci.draw_set_transform(c + Vector2(0, 46), wiegt); Stil.symbol(ci, ("relikt/" if rel else "trank/") + id, Vector2(0, -51), 100 if an else 94, Color.WHITE if da else Color(0.02, 0.035, 0.045, 0.82)); ci.draw_set_transform(Vector2.ZERO); if an: ci.draw_polyline(_zu(Stil.achteck(r, 9)), Color(Stil.GOLD, 0.85), 1.5, true)
		if rel: for k in 3: ci.draw_circle(c + Vector2(-14 + k * 14, 57), 4.5, Color("ffb24a") if k < s else Color(0.2, 0.24, 0.26), true, -1.0, true)
		if rel and s >= 2 and not f.eigen.has(id): ci.draw_circle(c + Vector2(54, -54), 12, Color("d8432f"), true, -1.0, true); Stil.zeile(ci, c + Vector2(54, -47), "!", 19, Color.WHITE, "zahl", 0)
func _trank_info(ci: CanvasItem, id: String, frei: bool) -> void:
	var x := _x(); var b := 294.0; if not frei: Stil.zeile(ci, Vector2(x, 210), "Noch unentdeckt", 28, Stil.MATT, "titel"); Stil.satz(ci, Rect2(x, 226, b, 0), Raenge.woher("traenke", id), 19, Stil.MATT); return
	var d: Dictionary = Traenke.D[id]; var t := tranktext(id, null); Stil.symbol(ci, "trank/" + id, Vector2(x + b * 0.5, 230), 150); Stil.zeile(ci, Vector2(x, 342), t[0], 28 if Stil.breite(t[0], 28, "titel") < b else 23, Stil.GOLD, "titel"); var y := 356.0 + Stil.satz(ci, Rect2(x, 356, b, 0), t[1], 20) + 16.0
	if not d.get("waechst", []).is_empty(): y += Stil.satz(ci, Rect2(x, y, b, 0), "Mit jeder Sohle wird er stärker.", 18, Color("ffd98a")) + 8.0
	if d.has("ader"): Stil.satz(ci, Rect2(x, y, b, 0), Sprache.f("Findet sich nur, wenn dein Deck auf %s setzt.", Stil.ADERNAME[d.ader]), 18, Stil.MATT)
func _relikt_info(ci: CanvasItem, id: String, frei: bool) -> void:
	var f := st.fort; var x := _x(); var b := 294.0; if not frei: Stil.zeile(ci, Vector2(x, 210), "Noch unentdeckt", 28, Stil.MATT, "titel"); Stil.satz(ci, Rect2(x, 226, b, 0), Raenge.woher("relikte", id), 19, Stil.MATT); return
	var n := int(f.reife.get(id, 0)); var s := Patina.stufe(n); Stil.zeile(ci, Vector2(x, 176), Relikte.D[id].name, 28 if Stil.breite(Relikte.D[id].name, 28, "titel") < b else 23, Stil.GOLD, "titel"); Stil.zeile(ci, Vector2(x, 200), Patina.STUFENNAME[s], 19, Color("ffd98a"), "kursiv")
	var y := 214.0; y += Stil.satz(ci, Rect2(x, y, b, 0), Patina.EINS[id].text if s > 0 else Relikte.D[id].text, 19) + 14.0; Stil.zeile(ci, Vector2(x, y + 14), Sprache.f("%d gewonnene Kämpfe zusammen", n), 17, Stil.MATT); y += 22.0; _leiste(ci, Rect2(x, y, b, 16), n, Patina.SCHWELLE); y += 34.0
	if s == 0: Stil.zeile(ci, Vector2(x, y + 14), Sprache.f("Ab %d Kämpfen:", Patina.SCHWELLE[0]), 18, Stil.MATT, "fett"); y += 20.0 + Stil.satz(ci, Rect2(x, y + 20, b, 0), Patina.EINS[id].text, 18, Color(Stil.MATT, 0.85)) + 14.0
	Stil.zeile(ci, Vector2(x, y + 16), Sprache.t("Eigenheit") + (Sprache.t(", wähle eine:") if s >= 2 else Sprache.f(" ab %d Kämpfen:", Patina.SCHWELLE[1])), 19, Stil.BEIN if s >= 2 else Stil.MATT, "fett"); y += 26.0
	for i in 2:
		var e: String = Patina.eigen_von(id, i, f.held); var an := s >= 2 and int(f.eigen.get(id, -1)) == i; var t := Patina.eigen_text(e, s); var h := Stil.satzhoehe(t, 17, b - 24) + 38.0; Stil.tafel(ci, Rect2(x, y, b, h), Stil.GOLD if an else Color(0.4, 0.42, 0.42, 0.5), Color(0.15, 0.2, 0.18) if an else Color(0.05, 0.08, 0.1)); Stil.zeile(ci, Vector2(x + 12, y + 24), Patina.EIGEN[e].name, 21, Color("ffe3ae") if an else Stil.MATT, "titel"); Stil.satz(ci, Rect2(x + 12, y + 30, b - 24, 0), t, 17, Stil.BEIN if s >= 2 else Stil.MATT); y += h + 8.0
	Stil.satz(ci, Rect2(x, y + 4, b, 0), Sprache.f("Ab %d Kämpfen wirkt sie doppelt.", Patina.SCHWELLE[2]), 17, Color("ffd98a") if s >= 3 else Stil.MATT)
