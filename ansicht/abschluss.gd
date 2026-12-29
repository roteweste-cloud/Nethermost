class_name Abschlussbild
extends Schirm
## Schichtende. Das Ende eines Abstiegs in Akten: Schicht, Erz, Fundstuecke, der Balken mit seinen Kisten, neue Figuren, Uebersicht.
## _ablauf() spielt sie der Reihe nach. Ein Druck beschleunigt, der naechste springt zum naechsten Akt, Halten geht gleich zur Uebersicht.
## Kisten und neue Figuren liegen in st.fort.wartend und verlassen es erst, wenn sie hier aufgegangen sind. So geht nichts verloren, wenn jemand mittendrin beendet.
signal _bild(d: float)
const BALKEN := Rect2(240, 590, 800, 44)
const TOPF := Vector2(640, 556)
const MITTE := Vector2(640, 320)
const LORE := Vector2(640, 440)
const HALTEN := 0.65
const REKORD := {"sohle_hoch": "Tiefste Sohle", "tiefendruck_hoch": "Höchster Tiefendruck", "schlag_hoch": "Härtester Schlag", "karten_hoch": "Meiste Karten im Zug", "risse_hoch": "Meiste Risse", "staub_hoch": "Meist verpuffter Staub", "schichten_hoch": "Meiste Schichten", "relikte_hoch": "Meiste Relikte", "rauch_hoch": "Dichtester Rauch", "landung_hoch": "Punktlandungen im Kampf", "umgesetzt_hoch": "Meiste Flüge im Zug", "voegel_hoch": "Meiste Vögel", "kraft_hoch": "Stärkster Vogel"}
var _neu := {}
var _l: Lauf
var _akt := "schicht"                 # schicht, erz, funde, balken, kiste, figur, uebersicht
var _seit := 0.0                      # Zeit in diesem Akt
var _eile := 1.0
var _sprung := false                  # bis zum naechsten Akt ohne Warten
var _alles := false                   # bis zur Uebersicht ohne Warten
var _halte := 0.0
var _will: Array[String] = []         # was gedrueckt wurde, solange der Ablauf auf eine Antwort wartet
var _fx: Effekt
var _wer: Figur
var _kante := 0.0                     # Erschuetterung
var _blitz := 0.0
# Balken
var _rang := 0
var _ep := 0.0
var _topf := 0.0                      # gesammelte Erfahrung, wie sie gerade dasteht
var _topf_soll := 0.0
var _druck_voll := 0.0                # kurz vor dem Bersten
var _puls := 0.0
var _gross := ["", 0.0]               # grosse Schrift in der Mitte: Text, Alter
var _flug: Array[Dictionary] = []     # Erfahrung auf dem Weg in den Topf
# Schicht, Erz, Fundstuecke
var _zeilen: Array[Dictionary] = []
var _stempel: Array[Dictionary] = []
var _brocken: Array[Dictionary] = []
var _erz := 0.0
var _lore := 0.0                      # Versatz, wenn sie davonrollt
var _fund := {}
var _ablage: Array = []               # [Bild, Titel, Text, Farbe]
var _karte: Kartenbild
# Kiste und Figur
var _kiste := {}
var _deckel := 0.0                    # 0 zu, 1 offen
var _kiste_ort := Vector2.ZERO
var _kiste_da := 0.0
var _karten: Array[Fundkarte] = []
var _bekommen: Array = []             # [was, id] fuer die Uebersicht
var _figur := ""
var _licht := 0.0
var _kopiert := false
static func neu(st_: Stand, l: Lauf, neu_: Dictionary) -> Abschlussbild: var a := Abschlussbild.new(); a.st = st_; a._l = l; a._neu = neu_; return a
func _ready() -> void:
	grund("ort/wende" if _auf() else "ort/" + _l.zone, 0.55 if _auf() else 0.76); _rang = _neu.vor[0]; _ep = _neu.vor[1]; Stil.wer = _l.held()
	for q: Array in _neu.ep: _zeilen.append({"s": q[0], "n": q[1], "ep": q[2], "k": -1.0})
	for n: String in REKORD: if n in _neu.rekorde and _stempel.size() < 4: _stempel.append({"s": REKORD[n], "n": int(_l.stat[n]), "t": -1.0})
	super(); _wer = Figur.neu(_l.held(), 0.98); _wer.ort = Vector2(215, 556); add_child(_wer); move_child(_wer, 2); if not _auf(): _wer.modulate = Color(0.55, 0.62, 0.78)
	_fx = Effekt.neu(); _fx.z_index = 70; add_child(_fx); _ablauf()
func _auf() -> bool: return _l.ausgang == "aufgefahren"
func _exit_tree() -> void: Stil.wer = ""

# --- Takt ---
func _takt(d: float) -> void:
	if _akt != "uebersicht" and (Eingabe.haelt("ja") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and not gesperrt: _halte += d; if _halte > HALTEN: _alles = true; _sprung = true
	else: _halte = 0.0
	var e := d * _eile; _seit += e; _kante = maxf(_kante - d * 3.0, 0.0); _blitz = maxf(_blitz - d * 2.4, 0.0); _puls = maxf(_puls - d * 1.6, 0.0); _gross[1] += e; for q in _zeilen: if q.k >= 0.0: q["t"] = q.get("t", 0.0) + e
	for q in _stempel: if q.t >= 0.0: q.t += e
	if _fund.has("t"): _fund.t += e
	_topf = move_toward(_topf, _topf_soll, e * maxf(absf(_topf_soll - _topf) * 5.0, 40.0)); for q in _flug: q.t += e; if q.t >= 1.0 and not q.da: q.da = true; _puls = maxf(_puls, 0.3); _laut("funke", 0.8 + 0.7 * q.wo, -4.0)
	_flug = _flug.filter(func(q: Dictionary) -> bool: return q.t < 1.0)
	for q in _brocken: _falle(q, e)
	position.y = get_viewport_rect().size.y - 800 + sin(zeit * 61.0) * 9.0 * _kante; for i in _karten.size(): _karten[i].dran = _akt == "kiste" and gewaehlt() == "k%d" % i
	_bild.emit(e)
func _warte(s: float) -> void: var t := 0.0; while t < s and not _sprung and tempo < 30.0: t += await _bild
## Ruft c mit 0 bis 1, am Ende immer mit 1
func _lauf(s: float, c: Callable) -> void:
	var t := 0.0; while t < s and not _sprung and tempo < 30.0: c.call(t / s); t += await _bild
	c.call(1.0)
func _laut(n: String, hoehe := 1.0, laut := 0.0) -> void: if not _sprung and tempo < 30.0: Klang.spiele(n, hoehe, laut)
func _stark(k: float) -> void: if not _sprung and st.opt.ruettel: _kante = maxf(_kante, k)
func _geh_akt(a: String) -> void:
	_akt = a; _seit = 0.0; if not _alles: _sprung = false; _eile = 1.0
	baue()
func _druecke() -> void:
	if _eile < 2.0: _eile = 3.5
	else: _sprung = true
## Wartet, bis etwas gedrueckt wird. Leer = alles ueberspringen
func _antwort() -> String:
	_sprung = false; _eile = 1.0
	while _will.is_empty() and not _alles: await _bild
	return "" if _alles else _will.pop_front()
func _baue() -> void:
	match _akt:
		"kiste":
			if _kiste_da < 1.0: feld("weiter", Rect2(li, ob, re - li, 800 - ob), _druecke); return
			for i in _karten.size(): var g := Fundkarte.G * _karten[i].mass; feld("k%d" % i, Rect2(_karten[i].ort - g * 0.5, g), _will.append.bind("k%d" % i))
			feld("weiter", Rect2(515, 712, 250, 62), _will.append.bind("weiter"))
		"figur":
			if _licht < 1.0: feld("weiter", Rect2(li, ob, re - li, 800 - ob), _druecke); return
			feld("spielen", Rect2(700, 700, 270, 62), _will.append.bind("spielen")); feld("weiter", Rect2(996, 700, 200, 62), _will.append.bind("weiter"))
		"uebersicht": feld("saat", Rect2(246, 712, 240, 62), func() -> void: DisplayServer.clipboard_set(str(_l.saat)); _kopiert = true); feld("weiter", Rect2(510, 712, 220, 62), ende.bind("kaue")); feld("noch", Rect2(754, 712, 280, 62), ende.bind("abstieg"))
		_: feld("weiter", Rect2(li, ob, re - li, 800 - ob), _druecke)
func _hinweise() -> Array:
	if _akt == "uebersicht" or (_akt == "figur" and _licht >= 1.0): return [["ja", "Wählen"]]
	if _akt == "kiste" and _kiste_da >= 1.0: return [["ja", "Umdrehen" if gewaehlt() != "weiter" else "Weiter"]]
	return [["ja", "Schneller, halten: überspringen"]]

# --- Ablauf ---
func _ablauf() -> void:
	Klang.spiele("fund" if _auf() else "fall"); await _warte(0.7); await _akt_schicht()
	if _neu.erz > 0: _geh_akt("erz"); await _akt_erz()
	if not (_neu.reif + _neu.gepraegt + _neu.faehrten + _neu.seiten).is_empty(): _wer.visible = false; _geh_akt("funde"); await _akt_funde()
	_wer.visible = false; _geh_akt("balken"); await _akt_balken(); await _akt_figuren(); _uebersicht()
## Erfahrung fliegt von p in den Topf
func _wirf(p: Vector2, n: int) -> void:
	_topf_soll += n; if _sprung or tempo >= 30.0: return
	var m := clampi(n / 5, 3, 14); for i in m: _flug.append({"p": p + Vector2(randf_range(-26, 26), randf_range(-9, 9)), "b": Vector2(randf_range(-150, 150), randf_range(-130, -20)), "t": -i * 0.045, "da": false, "wo": float(i) / m, "g": randf_range(5.0, 10.0)})
func _zeilenort(i: int) -> float: return 176.0 + i * 39.0
func _akt_schicht() -> void:
	for i in _zeilen.size():
		var q := _zeilen[i]; q.k = 0.0; _laut("tick", 0.9 + i * 0.05); await _lauf(0.24, func(k: float) -> void: q.k = k); _wirf(Vector2(850, _zeilenort(i) - 6), q.ep); _laut("lohn", 0.8 + i * 0.06, -6.0); await _warte(0.2)
	for q in _stempel: q.t = 0.0; await _warte(0.11); _laut("stempel"); _stark(0.5); await _warte(0.32)
	for q in _stempel: q.t = maxf(q.t, 1.0)
	await _warte(1.0); _flug.clear()
func _akt_erz() -> void:
	var n := clampi(int(_neu.erz) / 4, 6, 30)
	for i in n:
		var reihe_ := 0; var rest := i; while rest >= 8 - reihe_: rest -= 8 - reihe_; reihe_ += 1; if reihe_ > 6: reihe_ = 0
		_brocken.append({"p": LORE + Vector2(randf_range(-160, 160), -560 - randf() * 60), "v": Vector2(randf_range(-20, 20), 120), "z": LORE + Vector2((rest - (7 - reihe_) * 0.5) * 33.0 + randf_range(-5, 5), -28 - reihe_ * 25.0 + randf_range(-4, 4)), "g": randf_range(46, 64), "r": randf() * TAU, "ab": i * 0.055, "da": false, "h": 0.75 + 0.5 * i / n, "e": float(_neu.erz) / n})
	await _warte(0.9 + n * 0.055); for q in _brocken: q.da = true; q.p = q.z
	_erz = _neu.erz; _puls = 1.0; _fx.ring(LORE - Vector2(0, 60), Color("ffb24a"), 280, 0.5); _laut("relikt_ping", 1.0, 3.0); await _warte(0.95); _laut("zug"); await _lauf(0.5, func(k: float) -> void: _lore = k * k * 1100.0); _brocken.clear()
func _falle(q: Dictionary, d: float) -> void:
	if q.da: return
	q.ab -= d; if q.ab > 0.0: return
	q.v.y += 2100.0 * d; q.p += q.v * d; q.p.x = lerpf(q.p.x, q.z.x, 1.0 - exp(-7.0 * d)); q.r += 5.0 * d
	if q.p.y >= q.z.y: q.p = q.z; q.da = true; _erz = minf(_erz + q.e, _neu.erz); _laut("lohn", q.h, -5.0); _fx.funken(q.p, 4, 260, Color("ffc35a")); _fx.splitter(q.p, Color("c98a3a"), 2, 170)

# --- Fundstuecke ---
func _akt_funde() -> void:
	var l := []; for r: String in _neu.reif: l.append(["reif", r])
	for k: String in _neu.gepraegt: l.append(["praeg", k])
	for f: String in _neu.faehrten: l.append(["faehrte", f])
	for s: String in _neu.seiten: l.append(["seite", s])
	for i in l.size():
		if not _sprung and _eile < 2.0: _eile = clampf(l.size() / 5.0, 1.0, 1.9)
		var id: String = l[i][1]; _fund = {"art": l[i][0], "id": id, "t": 0.0, "offen": false}; _seit = 0.0
		match l[i][0]:
			"reif": await _reif(id)
			"praeg": await _praege(id)
			"faehrte": await _siegel(id)
			"seite": _laut("seite"); await _warte(0.25); _fund.offen = true; _fund.t = 0.0; _fx.glanz(MITTE, Color("e6d2a4"), 260); await _warte(1.3); _ablage.append(["weg/buch", "Neue Seite", Schichtbuch.D[id].titel, Color("e6d2a4")])
		if _karte: _karte.queue_free(); _karte = null
		_fund = {}; _laut("tick", 1.3); await _warte(0.16)
	await _warte(0.4)
## Die Kruste platzt ab, darunter glaenzt die naechste Stufe
func _reif(r: String) -> void:
	var s := Patina.stufe(st.fort.reife[r]); _laut("tief", 1.3, -8.0); await _warte(0.35)
	for i in 3:
		_laut("riss", 0.9 + i * 0.12); _stark(0.2); if not _sprung: _fx.risse(MITTE - Vector2(0, 40), 2 + i, 90.0 + i * 25, 0.8)
		await _warte(0.2)
	_fund.offen = true; _fund.t = 0.0; _laut("bruch", 1.15, -3.0); _laut("ader"); _stark(0.8)
	if not _sprung: _fx.scherben(Stil.bild("relikt/" + r), Rect2(MITTE - Vector2(120, 160), Vector2(240, 240)), 0.0, 6, 6, 1.4); _fx.splitter(MITTE - Vector2(0, 40), Color("6b4a2c"), 34, 560, 70); _fx.ring(MITTE - Vector2(0, 40), Color("ffbe7a"), 340, 0.6); _fx.strahl(MITTE + Vector2(0, 20), Color("ffbe7a"), 1.3); _fx.funken(MITTE - Vector2(0, 40), 40, 620, Color("ffd08a"))
	await _warte(1.7); _ablage.append(["relikt/" + r, Relikte.D[r].name, Patina.STUFENNAME[s], Color("ffbe7a")])
## Der Hammer schlaegt die Niete in die Karte
func _praege(k: String) -> void:
	var s := st.fort.praegstufe(k); _karte = Kartenbild.neu({"id": k, "plus": false, "nr": -1, "praeg": s - 1}); _karte.z_index = 20; _karte.frei = true; add_child(_karte); _karte.setze(MITTE - Vector2(0, 30), 0.0, 1.5); _laut("karte"); await _warte(0.75)
	_fund.offen = true; _fund.t = 0.0; _karte.karte["praeg"] = s; _karte.queue_redraw(); _karte.blitze(); _laut("amboss", 1.0 + s * 0.06); _stark(1.0); var p := MITTE + Vector2(0, 7)
	if not _sprung: _fx.funken(p, 46, 720, Color("ffd98a")); _fx.ring(p, Color("9fd6e0"), 300, 0.5); _fx.glanz(p, Color("ffe6b0"), 300, 0.4)
	await _warte(1.4); _ablage.append(["ding/kosten", Blatt.D[k].name, Fortschritt.PRAEGNAME[s], Color("9fd6e0")])
func _siegel(f: String) -> void:
	_laut("seite", 0.9); await _warte(0.5); _fund.offen = true; _fund.t = 0.0; _laut("stempel", 0.8); _laut("toast"); _stark(0.6); if not _sprung: _fx.splitter(MITTE + Vector2(215, 20), Color("c4392c"), 16, 320); _fx.ring(MITTE + Vector2(215, 20), Stil.GOLD, 210, 0.45)
	await _warte(0.3); _wirf(MITTE + Vector2(0, 60), int(Faehrten.D[f].ep)); await _warte(1.25); _ablage.append(["weg/faehrten", Faehrten.D[f].name, Brettbild.lohn(f), Stil.GOLD])

# --- Balken und Kisten ---
func _akt_balken() -> void:
	_topf = _topf_soll; _flug.clear(); var ab := int(_neu.vor[0]); var frueher := st.fort.wartend.filter(func(q: Dictionary) -> bool: return q.has("rang") and not (q.held == _l.held() and int(q.rang) > ab))
	for q: Dictionary in frueher: await _oeffne(q)      # von Schichten, deren Auswertung nie zu Ende lief
	var rest := roundi(_topf_soll); await _warte(0.5)
	while rest > 0:
		var ganz := Raenge.kosten(_rang + 1); var von := _ep; var n := mini(rest, ganz - roundi(_ep)); var ton := [0.0]; var t0 := _topf_soll
		await _lauf(0.35 + 1.5 * n / ganz, func(k: float) -> void:
			var w := k * k * (3.0 - 2.0 * k); _ep = von + n * w; _topf_soll = t0 - n * w; _topf = _topf_soll; var voll := _ep / ganz; _druck_voll = smoothstep(0.82, 1.0, voll)
			if zeit - ton[0] > 0.055 and k < 1.0: ton[0] = zeit; _laut("balken", 0.7 + 1.0 * voll, -3.0); _fx.funken(_spitze(), 3, 260, Color("ffd27a")))
		rest -= n
		if roundi(_ep) >= ganz: await _aufstieg()
		else: _druck_voll = 0.0; _laut("relikt_ping"); _fx.ring(_spitze(), Color("ffd27a"), 90, 0.4); await _warte(0.9)
	_topf_soll = 0.0; _topf = 0.0
func _spitze() -> Vector2: return Vector2(BALKEN.position.x + BALKEN.size.x * clampf(_ep / Raenge.kosten(_rang + 1), 0.0, 1.0), BALKEN.get_center().y)
func _aufstieg() -> void:
	_laut("hitstop"); var m := BALKEN.get_center(); if not _sprung: for i in 9: _fx.risse(BALKEN.position + Vector2(BALKEN.size.x * (i + 0.5) / 9.0, 22), 3, 85, 0.9)
	await _warte(0.42); _laut("rang"); _stark(1.6); _blitz = 0.75; _puls = 1.0; _rang += 1; _ep = 0.0; _druck_voll = 0.0; _gross = ["Rang %d" % _rang, 0.0]
	if not _sprung:
		for i in 13: _fx.splitter(BALKEN.position + Vector2(BALKEN.size.x * (i + 0.5) / 13.0, 22), Color("f0a63c") if i % 2 else Color("8a4a24"), 7, 620, 30)
		_fx.ring(m, Color("ffd27a"), 640, 0.8, 22); _fx.glanz(m, Color("ffb648"), 620, 0.6); _fx.funken(m, 70, 900, Color("ffd98a")); for x: float in [340.0, 640.0, 940.0]: _fx.strahl(Vector2(x, m.y), Color("ffc65a"), 1.4)
	await _warte(1.25); _gross[0] = ""; for q: Dictionary in st.fort.wartend: if q.get("held", "") == _l.held() and int(q.get("rang", 0)) == _rang: await _oeffne(q); return
func _oeffne(k: Dictionary) -> void:
	st.fort.wartend.erase(k); st.sichere(); _will.clear(); _kiste = k; _kiste_da = 0.0; _deckel = 0.0; var l := []; for was: String in Raenge.TEILE: for id: String in k[was]: l.append([was, id])
	# Das Beste zuletzt: so steigt die Spannung von links nach rechts
	var fund := l.map(func(q: Array) -> Fundkarte: return Fundkarte.neu(q[0], q[1], 1.0)); fund.sort_custom(func(a: Fundkarte, b: Fundkarte) -> bool: return a.stufe < b.stufe); if int(k.erz) > 0: fund.append(Fundkarte.neu("erz", str(int(k.erz)), 1.0))
	for q: Fundkarte in fund: _bekommen.append([q.was, q.id])
	if _alles:
		for q: Fundkarte in fund: q.free()
		return
	_geh_akt("kiste"); _kiste_ort = Vector2(640, -260); await _lauf(0.32, func(t: float) -> void: _kiste_ort = Vector2(640, lerpf(-260, 400, t * t))); _laut("schwer", 0.9); _stark(1.2); if not _sprung: _fx.wolke(Vector2(640, 500), 16, Color("7a6450"), 170, 90, 60); _fx.splitter(Vector2(640, 500), Color("6b5236"), 16, 330, 90)
	await _warte(0.45); for i in 3: _laut("klopf", 0.9 + i * 0.12); _stark(0.35); await _lauf(0.2, func(t: float) -> void: _kiste_ort = Vector2(640 + sin(t * TAU * 1.5) * (7.0 + i * 5.0), 400 - absf(sin(t * PI)) * (5.0 + i * 5.0))); await _warte(0.14)
	_laut("kiste"); _deckel = 1.0; _stark(1.0); _blitz = 0.6; if not _sprung: _fx.strahl(Vector2(640, 390), Color("ffd070"), 1.8); _fx.strahl(Vector2(640, 390), Color("fff0c0"), 1.2); _fx.funken(Vector2(640, 370), 60, 820, Color("ffd98a")); _fx.ring(Vector2(640, 380), Color("ffd98a"), 420, 0.6)
	await _warte(0.25); var n := fund.size(); var je := n if n <= 7 else ceili(n / 2.0); var m := 1.35 if n <= 4 else 1.05 if n <= 7 else 0.92
	for i in n:
		var q: Fundkarte = fund[i]; var y := 400.0 if n <= 7 else 288.0 + (i / je) * 214.0; var in_reihe := je if i < je else n - je; q._m = m; q.mass = m; q.position = Vector2(640, 390); q.scale = Vector2(0.2, 0.2); q.ort = Vector2(640 + ((i % je) - (in_reihe - 1) * 0.5) * minf(Fundkarte.G.x * m + 28.0, 1180.0 / je), y); q.z_index = 20; add_child(q); _karten.append(q); _laut("karte", 0.9 + i * 0.05); await _warte(0.09)
	await _warte(0.3); _kiste_da = 1.0; baue(); waehle("k0")
	while true:
		var a := await _antwort(); if a == "": break
		if a != "weiter":
			var i := int(a.substr(1)); if not _karten[i].offen: await _drehe(_karten[i]); _naechste(i)
			continue
		if _karten.all(func(q: Fundkarte) -> bool: return q.offen): break
		for q in _karten: if not q.offen: await _drehe(q, true)
		waehle("weiter")
	for q in _karten: q.ort = Vector2(1096, 612); q.mass = 0.1
	_laut("zug", 1.2); _kiste_da = 0.0; await _warte(0.28); for q in _karten: q.queue_free()
	_karten.clear(); _kiste = {}; _will.clear(); _geh_akt("balken")
func _naechste(i: int) -> void:
	if Eingabe.maus: return
	for j in _karten.size(): var k := (i + 1 + j) % _karten.size(); if not _karten[k].offen: waehle("k%d" % k); return
	waehle("weiter")
## Umdrehen: je kostbarer, desto laenger bebt die Karte vorher
func _drehe(k: Fundkarte, flott := false) -> void:
	var f: Color = Fundkarte.FARBE[k.stufe]; var p := k.ort
	if k.stufe == 2: k.bebt = 0.45; _laut("riss", 1.2, -4.0); await _warte(0.12 if flott else 0.26)
	elif k.stufe == 3:
		_laut("beben")
		for i in 4:
			k.bebt = 0.3 + i * 0.25; _stark(0.15 + i * 0.12); if not _sprung: _fx.risse(p, 3 + i, 90 + i * 22, 0.7)
			await _warte(0.10 if flott else 0.2)
	k.drehe(0.2 if k.stufe == 1 else 0.28); _laut("dreh%d" % k.stufe); await _warte(0.1 if k.stufe == 1 else 0.14)
	if not _sprung:
		_fx.funken(p, [0, 10, 26, 70][k.stufe], [0, 300, 480, 860][k.stufe], f); _fx.ring(p, f, [0, 130, 230, 430][k.stufe], 0.45, 8.0 + k.stufe * 4)
		if k.stufe >= 2: _fx.glanz(p, f, 170.0 * k.stufe, 0.45)
		if k.stufe == 3: _fx.strahl(p + Vector2(0, 60), f, 1.6); _fx.strahl(p + Vector2(0, 60), Color.WHITE, 1.0); _fx.splitter(p, f, 26, 620, 60); _blitz = 0.7; _stark(1.7)
		elif k.stufe == 2: _stark(0.4)
	await _warte(0.06 if flott and k.stufe == 1 else 0.2 if k.stufe < 3 else 0.55)

# --- Neue Figur ---
func _akt_figuren() -> void:
	for q: Dictionary in st.fort.wartend.filter(func(w: Dictionary) -> bool: return w.has("figur")):
		if not _alles: await _enthuelle(q.figur)
		st.fort.wartend.erase(q); st.sichere(); if gesperrt: return
		if _alles: _ablage.append(["weg/abstieg", Helden.D[q.figur].voll, "steigt jetzt mit hinab", Color(Helden.D[q.figur].schrift)])
func _enthuelle(h: String) -> void:
	_figur = h; _licht = 0.0; _will.clear(); _geh_akt("figur"); var f := Figur.neu(h, 1.5); f.ort = Vector2(330, 700); f.modulate = Color(0, 0, 0); add_child(f); move_child(f, 2); _laut("klopfzeichen"); await _warte(1.9)
	_laut("figur"); await _lauf(1.1, func(k: float) -> void: _licht = k * 0.98; f.modulate = Color(0, 0, 0).lerp(Color(1.7, 1.45, 1.1), k * k)); _licht = 1.0; _blitz = 1.0; _stark(1.4)
	if not _sprung: _fx.ring(f.mitte(), Color(Helden.D[h].schrift), 620, 0.9, 24); _fx.funken(f.mitte(), 90, 900, Color(Helden.D[h].schrift)); _fx.strahl(Vector2(330, 700), Color("ffd98a"), 2.0)
	create_tween().tween_property(f, "modulate", Color.WHITE, 0.6); f.leuchte(Color("ffd98a"), 0.6); baue(); waehle("spielen"); var a := await _antwort(); f.queue_free(); _figur = ""
	if a == "spielen": st.fort.wartend = st.fort.wartend.filter(func(q: Dictionary) -> bool: return q.get("figur", "") != h); st.fort.held = h; st.sichere(); ende("abstieg")
func _uebersicht() -> void:
	if gesperrt: return
	_rang = st.fort.rang(_l.held()); _ep = st.fort.ep(_l.held()); _topf = 0.0; _topf_soll = 0.0; _druck_voll = 0.0; _erz = _neu.erz; _gross[0] = ""; _brocken.clear(); _flug.clear(); _wer.visible = true; _geh_akt("uebersicht"); waehle("noch")
	var n := _bekommen.size(); var je := maxi(mini(n, 8), 1) if n <= 16 else ceili(n / 2.0); var m := 0.92 if n <= 5 else 0.74 if n <= 8 else 0.66 if n <= 16 else 0.5
	for i in n: var k := Fundkarte.neu(_bekommen[i][0], _bekommen[i][1], m); k.offen = true; k.z_index = 20; k.ort = Vector2(815 + ((i % je) - (minf(je, n - (i / je) * je) - 1) * 0.5) * minf(Fundkarte.G.x * m + 12.0, 800.0 / je), (270.0 if n <= je else 236.0) + (i / je) * (Fundkarte.G.y * m + 12.0)); k.position = k.ort + Vector2(0, 40 + i * 12); add_child(k); _karten.append(k)
	_laut("sieg", 1.0, -4.0)

# --- Malen ---
func _male_hinten(ci: CanvasItem) -> void:
	verlauf(ci, Rect2(li, ob, re - li, 300 - ob), Color(0.015, 0.025, 0.05, 0.75), Color(0.015, 0.025, 0.05, 0.0)); verlauf(ci, Rect2(li, 480, re - li, 330), Color(0.015, 0.025, 0.05, 0.0), Color(0.015, 0.025, 0.05, 0.85))
	if _akt in ["kiste", "figur", "funde"]: ci.draw_rect(Rect2(li - 20, ob - 20, re - li + 40, 860 - ob), Color(0.01, 0.02, 0.04, minf(_seit * 4.0, 1.0) * (0.86 if _akt == "figur" else 0.66)))
	if _akt == "kiste": var h := _deckel * 0.55 + 0.05 * sin(zeit * 3.0); ci.draw_texture_rect(Effekt.weich(), Rect2(640 - 620, 400 - 420, 1240, 840), false, Color(1.0, 0.62, 0.2, h * 0.6))
	if _akt == "figur": ci.draw_texture_rect(Effekt.weich(), Rect2(330 - 460, 400 - 460, 920, 920), false, Color(Color(Helden.D[_figur].schrift) if _figur != "" else Color.WHITE, 0.12 + 0.03 * sin(zeit * 2.0) + 0.34 * _licht))
	if _akt == "funde" and _fund.get("offen", false): _strahlen(ci, MITTE - Vector2(0, 30), {"reif": Color("ffb05a"), "praeg": Color("8fd6e0"), "faehrte": Stil.GOLD, "seite": Color("e6d2a4")}[_fund.art], 0.34)
	if _akt == "kiste" and not _kiste.is_empty(): _male_kiste(ci)
## Ruhig drehende Lichtstrahlen hinter einem Fund
func _strahlen(ci: CanvasItem, p: Vector2, f: Color, a: float) -> void: for i in 14: var v := Vector2.from_angle(zeit * 0.22 + TAU * i / 14.0); var q := v.orthogonal() * 52.0; var l := 520.0 + 60.0 * sin(zeit * 1.3 + i * 2.1); ci.draw_polygon(PackedVector2Array([p, p + v * l + q, p + v * l - q]), PackedColorArray([Color(f, a), Color(f, 0.0), Color(f, 0.0)]))
func _male_kiste(ci: CanvasItem) -> void:
	if _kiste_da > 0.0 or not _karten.is_empty(): return
	var g := 330.0; ci.draw_texture_rect(Effekt.weich(), Rect2(_kiste_ort + Vector2(-210, 70), Vector2(420, 90)), false, Color(0, 0, 0, 0.7)); Stil.symbol(ci, "ding/kiste_auf" if _deckel > 0.0 else "ding/kiste", _kiste_ort, g)
func _male(ci: CanvasItem) -> void:
	match _akt:
		"schicht": _kopf(ci); _male_schicht(ci); _balken(ci)
		"erz": _kopf(ci); _male_erz(ci); _balken(ci)
		"funde": _male_fund(ci); _balken(ci); _male_ablage(ci)
		"balken": _kopf(ci); _balken(ci); _naechstes(ci, 1.0)
		"kiste": _male_kistentext(ci)
		"figur": if _figur != "": _male_figur(ci)
		"uebersicht": _male_uebersicht(ci)
	for q in _flug: if q.t > 0.0: var t: float = q.t; var a: Vector2 = q.p; var m: Vector2 = a.lerp(TOPF, 0.45) + q.b; var p := a.lerp(m, t).lerp(m.lerp(TOPF, t), t); ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(q.g, q.g) * 2.2, Vector2(q.g, q.g) * 4.4), false, Color(1.0, 0.68, 0.24, 0.8)); ci.draw_circle(p, q.g * 0.42, Color("fff0c0"), true, -1.0, true)
	if _gross[0] != "": var t: float = _gross[1]; var k := 1.0 + 1.6 * pow(maxf(1.0 - t * 4.5, 0.0), 2.0); ci.draw_set_transform(Vector2(640, 380), 0.0, Vector2(k, k)); Stil.zeile(ci, Vector2(0, 0), _gross[0], 150, Color(Stil.GOLD, clampf(t * 8.0, 0.0, 1.0)), "titel", 0, 26); ci.draw_set_transform(Vector2.ZERO)
	if _blitz > 0.0: ci.draw_rect(Rect2(li - 20, ob - 20, re - li + 40, 860 - ob), Color(1.0, 0.92, 0.72, _blitz * _blitz * 0.5))
	if _halte > 0.15 and _akt != "uebersicht": var k := clampf(_halte / HALTEN, 0.0, 1.0); ci.draw_arc(Vector2(re - 44, ob + 44), 18, -PI * 0.5, -PI * 0.5 + TAU * k, 32, Stil.GOLD, 5.0, true)
	elif Eingabe.maus and _akt in ["schicht", "erz", "funde", "balken"]: Stil.zeile(ci, Vector2(re - 18, 786), "Klicken: schneller, halten: überspringen", 16, Stil.MATT, "text", 1, 4)
func _kopf(ci: CanvasItem) -> void:
	Stil.zeile(ci, Vector2(640, 84), "Tageslicht" if _auf() else "Deine Marke bleibt unten", 66, Stil.GOLD if _auf() else Color("b9c6d6"), "titel", 0, 13)
	Stil.zeile(ci, Vector2(640, 118), ("Du fährst auf, mit allem Erz in den Taschen." if _auf() else "Gefallen auf Sohle %d%s. Drei Fünftel deines Erzes kommen trotzdem oben an." % [_l.sohle, "" if _l.letzter == "" else ", " + Gegner.D[_l.letzter].name]), 20, Stil.BEIN, "kursiv", 0, 6)
func _male_schicht(ci: CanvasItem) -> void:
	for i in _zeilen.size():
		var q := _zeilen[i]; if q.k < 0.0: continue
		var y := _zeilenort(i); var a: float = clampf(q.k * 2.0, 0.0, 1.0); var x := 420.0 - 40.0 * (1.0 - a); var frisch := maxf(1.0 - q.get("t", 0.0) * 1.6, 0.0); ci.draw_colored_polygon(Stil.achteck(Rect2(x, y - 25, 480, 34), 6), Color(Color(0.05, 0.085, 0.11).lerp(Color(0.42, 0.27, 0.09), frisch), 0.9 * a))
		Stil.zeile(ci, Vector2(x + 16, y), q.s, 22, Color(Stil.BEIN, a)); if q.n > 1: Stil.zeile(ci, Vector2(x + 330, y), str(maxi(roundi(q.n * q.k), 1)), 23, Color(Stil.MATT, a), "zahl", 1)
		Stil.zeile(ci, Vector2(x + 464, y), "+%d" % roundi(q.ep * q.k), 25, Color(Color("ffd98a").lerp(Color.WHITE, frisch), a), "zahl", 1)
	var l := [["Sohle", _l.sohle], ["Relikte", _l.relikte.size()], ["Karten im Deck", _l.deck.size()]]; for i in l.size(): var a := clampf(zeit * 3.0 - 1.5 - i * 0.4, 0.0, 1.0); Stil.zeile(ci, Vector2(950, 176 + i * 30), l[i][0], 19, Color(Stil.MATT, a), "text", -1, 5); Stil.zeile(ci, Vector2(1200, 176 + i * 30), str(l[i][1]), 21, Color(Stil.BEIN, a), "zahl", 1, 5)
	for i in _stempel.size():
		var q := _stempel[i]; if q.t < 0.0: continue
		var k := 1.0 + 2.2 * pow(maxf(1.0 - q.t * 9.0, 0.0), 2.0); var a := clampf(q.t * 14.0, 0.0, 1.0); var f := Color(Color("ff8a4a"), a); ci.draw_set_transform(Vector2(1082, 300 + i * 66), -0.055 if i % 2 == 0 else 0.035, Vector2(k, k)); var b := maxf(Stil.breite(q.s, 19, "fett"), 150.0) + 82.0
		ci.draw_rect(Rect2(-b * 0.5, -25, b, 50), Color(0.10, 0.04, 0.03, 0.72 * a)); ci.draw_rect(Rect2(-b * 0.5, -25, b, 50), f, false, 3.0); Stil.zeile(ci, Vector2(-b * 0.5 + 12, -5), "REKORD", 13, f, "zahl"); Stil.zeile(ci, Vector2(-b * 0.5 + 12, 15), q.s, 19, Color(Stil.BEIN, a), "fett"); Stil.zeile(ci, Vector2(b * 0.5 - 12, 12), str(q.n), 32, f, "zahl", 1); ci.draw_set_transform(Vector2.ZERO)
func _male_erz(ci: CanvasItem) -> void:
	var v := Vector2(_lore, 0); var s := 1.0 + 0.22 * _puls; Stil.zeile(ci, Vector2(640, 236), "+%d Erz" % roundi(_erz), roundi(76 * s), Color("ffd98a"), "zahl", 0, 14)
	var l := _brocken.duplicate(); l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.z.y < b.z.y)
	for q: Dictionary in l: if q.ab <= 0.0: ci.draw_set_transform(q.p + v, q.r); Stil.symbol(ci, "weg/erz", Vector2.ZERO, q.g)
	ci.draw_set_transform(Vector2.ZERO); Stil.symbol(ci, "ding/lore", LORE + v + Vector2(0, 14 + 5.0 * _puls), 330)
func _male_fund(ci: CanvasItem) -> void:
	if _fund.is_empty(): return
	var t: float = _fund.t; var auf: bool = _fund.offen; var id: String = _fund.id; var c := MITTE - Vector2(0, 40); var a := clampf(t * 3.0, 0.0, 1.0) if auf else 0.0
	match _fund.art:
		"reif":
			var s := Patina.stufe(st.fort.reife[id]); var g := 230.0 * (1.0 + 0.5 * pow(maxf(1.0 - t * 5.0, 0.0), 2.0)) if auf else 200.0 * ease(clampf(t * 5.0, 0.0, 1.0), 0.3); var r := Vector2(sin(zeit * 70.0), cos(zeit * 64.0)) * (0.0 if auf else 1.0 + 5.0 * clampf(t, 0.0, 1.0))
			ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(230, 230), Vector2(460, 460)), false, Color(1.0, 0.62, 0.26, 0.55 if auf else 0.12)); Stil.symbol(ci, "relikt/" + id, c + r, g, Color.WHITE if auf else Color(0.34, 0.27, 0.21)); Stil.zeile(ci, Vector2(640, 86), "Ein Relikt reift", 40, Color("ffbe7a"), "titel", 0, 10)
			for i in 3: ci.draw_circle(Vector2(610 + i * 30, 424), 8.0 + (5.0 * maxf(1.0 - t * 3.0, 0.0) if auf and i == s - 1 else 0.0), Color("ffb24a") if i < (s if auf else s - 1) else Color(0.16, 0.19, 0.21), true, -1.0, true)
			if auf: Stil.zeile(ci, Vector2(640, 466), "%s ist jetzt %s" % [Relikte.D[id].name, Patina.STUFENNAME[s]], 32, Color(Color("ffe3ae"), a), "titel", 0, 8); Stil.satz(ci, Rect2(400, 480, 480, 0), "Wähle in der Sammlung eine Eigenheit." if s == 2 else Patina.EINS[id].text if s == 1 else "Die Eigenheit wirkt doppelt.", 20, Color(Stil.BEIN, a), true)
		"praeg":
			Stil.zeile(ci, Vector2(640, 86), "Neue Prägung", 40, Color("9fd6e0"), "titel", 0, 10); if not auf: var k := clampf((t - 0.45) / 0.3, 0.0, 1.0); if k > 0.0: var g := 9.0 * lerpf(9.0, 1.0, k * k); var p := MITTE + Vector2(0, lerpf(-170, 7, k * k)); ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -g), p + Vector2(g, 0), p + Vector2(0, g), p + Vector2(-g, 0)]), Color("ffe6b0", k))
			if auf: Stil.zeile(ci, Vector2(640, 484), "%s: %s" % [Blatt.D[id].name, Fortschritt.PRAEGNAME[st.fort.praegstufe(id)]], 30, Color(Color("cfeef4"), a), "titel", 0, 8); Stil.zeile(ci, Vector2(640, 510), "Die Prägung wirkt schon." if id in st.fort.aktiv else "Setze sie in der Sammlung ein.", 19, Color(Stil.BEIN, a), "text", 0, 6)
		"faehrte":
			var x := 60.0 * (1.0 - ease(clampf((1.0 if auf else t) * 4.0, 0.0, 1.0), 0.3)); var r := Rect2(340 + x, 210, 600, 220); Stil.zeile(ci, Vector2(640, 86), "Fährte erledigt", 40, Stil.GOLD, "titel", 0, 10); Stil.tafel(ci, r, Color("c79a4c"), Color(0.17, 0.115, 0.075, 0.97), 13.0); Stil.symbol(ci, "weg/faehrten", r.position + Vector2(82, 84), 104)
			Stil.zeile(ci, r.position + Vector2(154, 62), Faehrten.D[id].name, 36 if Stil.breite(Faehrten.D[id].name, 36, "titel") < 420 else 27, Color("ffe3ae"), "titel"); Stil.satz(ci, Rect2(r.position + Vector2(154, 78), Vector2(400, 0)), Faehrten.D[id].text, 20)
			if auf: Stil.satz(ci, Rect2(r.position + Vector2(24, 164), Vector2(430, 0)), Brettbild.lohn(id), 18, Color(Color("ffd98a"), a)); var k := 1.0 + 2.4 * pow(maxf(1.0 - t * 8.0, 0.0), 2.0); ci.draw_set_transform(MITTE + Vector2(222, 36), 0.24, Vector2(k, k)); Stil.symbol(ci, "ding/siegel", Vector2.ZERO, 122, Color(1, 1, 1, clampf(t * 10.0, 0.0, 1.0))); ci.draw_set_transform(Vector2.ZERO)
		"seite": Stil.zeile(ci, Vector2(640, 86), "Neue Seite im Schichtbuch", 40, Color("e6d2a4"), "titel", 0, 10); Stil.symbol(ci, "weg/buch", c + Vector2(0, 30 * maxf(1.0 - t * 4.0, 0.0) if not auf else 0.0), 230); if auf: Stil.zeile(ci, Vector2(640, 450), Schichtbuch.D[id].titel, 32, Color(Color("ffe3ae"), a), "titel", 0, 8)
## Was schon erledigt ist, stapelt sich am linken Rand
func _male_ablage(ci: CanvasItem) -> void: for i in mini(_ablage.size(), 9): var q: Array = _ablage[_ablage.size() - 1 - i]; var y := 470.0 - i * 44.0; var a := 1.0 - i * 0.1; Stil.symbol(ci, q[0], Vector2(li + 44, y), 40, Color(1, 1, 1, a)); Stil.zeile(ci, Vector2(li + 72, y + 6), q[1], 17, Color(q[3], a), "fett", -1, 5)

## Der Balken: eine Erzader im dunklen Stein, die sich mit gluehenden Stuecken fuellt
static var _stuecke: Array = []
func _balken(ci: CanvasItem) -> void:
	var r := BALKEN; var ganz := Raenge.kosten(_rang + 1); var voll := clampf(_ep / ganz, 0.0, 1.0); var x1 := r.position.x + r.size.x * voll; var beb := Vector2(sin(zeit * 90.0), cos(zeit * 81.0)) * 2.4 * _druck_voll; r.position += beb
	if _stuecke.is_empty(): var z := RandomNumberGenerator.new(); z.seed = 7; var x := 0.0; while x < 1.0: var b := z.randf_range(0.018, 0.036); _stuecke.append([x, minf(x + b, 1.0), z.randf_range(-0.3, 0.3), z.randf_range(0.0, 1.0), z.randf_range(-0.011, 0.011)]); x += b
	ci.draw_texture_rect(Effekt.weich(), Rect2(r.position.x - 60, r.position.y - 46, r.size.x * voll + 120, r.size.y + 92), false, Color(1.0, 0.55, 0.16, (0.28 + 0.45 * _druck_voll + 0.3 * _puls) * minf(voll * 8.0, 1.0)))
	ci.draw_colored_polygon(Stil.achteck(r.grow(9), 15), Color("1b1512")); ci.draw_colored_polygon(Stil.achteck(r.grow(6), 13), Color("5a4433")); ci.draw_colored_polygon(Stil.achteck(r.grow(1), 9), Color("0d1319"))
	for q: Array in _stuecke:
		var a: float = r.position.x + q[0] * r.size.x; var b: float = r.position.x + q[1] * r.size.x; var s: float = q[4] * r.size.x; var an := a < x1; var e := minf(b, x1) if an else b; var h := r.size.y - 6.0; var y := r.position.y + 3.0; var m: float = y + h * (0.5 + q[2])
		var g: float = q[3]; var warm := 0.5 + 0.5 * sin(zeit * (1.5 + g * 2.0) + g * 9.0); var f := Color("c9621c").lerp(Color("f7a62e"), g) if an else Color("19242c").lerp(Color("22313a"), g); if an: f = f.lerp(Color("fff0c0"), 0.12 * warm + 0.5 * _druck_voll + 0.35 * _puls)
		if e - a < 1.0: continue
		var sp := clampf(a + s, a, e); ci.draw_colored_polygon(PackedVector2Array([Vector2(a, y), Vector2(e, y), Vector2(e, m), Vector2(a, m + 3)]), f.lightened(0.16)); ci.draw_colored_polygon(PackedVector2Array([Vector2(a, m + 3), Vector2(e, m), Vector2(e, y + h), Vector2(a, y + h)]), f.darkened(0.16)); if sp > a + 1.0: ci.draw_colored_polygon(PackedVector2Array([Vector2(a, m + 3), Vector2(sp, y), Vector2(a, y)]), Color(f.lightened(0.34), 0.7))
	if voll > 0.0 and voll < 1.0: ci.draw_texture_rect(Effekt.weich(), Rect2(x1 - 46, r.get_center().y - 52, 92, 104), false, Color(1.0, 0.86, 0.5, 0.55 + 0.2 * sin(zeit * 9.0))); ci.draw_rect(Rect2(x1 - 2, r.position.y + 2, 4, r.size.y - 4), Color("fff4d0"))
	# Rang links, naechste Kiste rechts
	var c := Vector2(r.position.x - 34, r.get_center().y); var gr := 43.0 * (1.0 + 0.35 * _puls); for q: Array in [[gr + 5, Color("1b1512")], [gr, Color("c98a3a")], [gr - 6, Color("3a2415")]]: ci.draw_colored_polygon(Stil.achteck(Rect2(c - Vector2(q[0], q[0]), Vector2(q[0], q[0]) * 2.0), q[0] * 0.55), q[1])
	Stil.zeile(ci, c + Vector2(0, -14), "Rang", 14, Color("ffd98a"), "fett", 0); Stil.zeile(ci, c + Vector2(0, 21), str(_rang), 38, Color("ffe3ae"), "zahl", 0)
	var k := Vector2(r.end.x + 46, r.get_center().y - 4); ci.draw_texture_rect(Effekt.weich(), Rect2(k - Vector2(80, 80), Vector2(160, 160)), false, Color(1.0, 0.7, 0.3, 0.16 + 0.6 * _druck_voll)); Stil.symbol(ci, "ding/kiste", k + beb * 1.6, 96.0 * (1.0 + 0.12 * _druck_voll))
	if _topf >= 0.5 and _akt != "uebersicht": Stil.zeile(ci, TOPF + Vector2(0, 8), "+%d Erfahrung" % roundi(_topf), roundi(34 * (1.0 + 0.16 * _puls)), Color("ffd98a"), "zahl", 0, 9)
	if _akt in ["balken", "uebersicht"]: Stil.zeile(ci, Vector2(640, 672), "Noch %d Erfahrung bis Rang %d" % [ganz - roundi(_ep), _rang + 1] if roundi(_ep) < ganz else "Rang %d" % (_rang + 1), 25, Stil.BEIN, "fett", 0, 7)
	else: Stil.zeile(ci, Vector2(640, 668), "%s, Rang %d" % [Helden.D[_l.held()].name, _rang], 21, Stil.BEIN, "kursiv", 0, 6)
## Was der naechste Rang bringt, als Schattenriss
func _naechstes(ci: CanvasItem, a: float) -> void:
	var p := Raenge.paket(_l.held(), _rang + 1); var l := []; for was: String in Raenge.TEILE: for id: String in p[was]: if not id in _bekannt(was): l.append([was, id])
	var x := 1096.0; var y := 520.0; var n := mini(l.size(), 7)
	if n > 0: ci.draw_texture_rect(Effekt.weich(), Rect2(x - n * 19 - 60, y - 58, n * 38 + 120, 116), false, Color(1.0, 0.62, 0.24, 0.62 * a))
	for i in n:
		var q: Array = l[l.size() - 1 - i]; var c := Vector2(x + (i - (n - 1) * 0.5) * 38.0, y)
		if q[0] == "karten": ci.draw_colored_polygon(Stil.achteck(Rect2(c - Vector2(15, 21), Vector2(30, 42)), 4), Color(0.05, 0.035, 0.03, a)); ci.draw_polyline(_zu(Stil.achteck(Rect2(c - Vector2(15, 21), Vector2(30, 42)), 4)), Color(0.95, 0.66, 0.30, 0.8 * a), 1.5, true); Stil.zeile(ci, c + Vector2(0, 9), "?", 26, Color(0.8, 0.6, 0.3, 0.75 * a), "titel", 0)
		else: Stil.symbol(ci, ("relikt/" if q[0] == "relikte" else "trank/") + q[1], c, 50, Color(0.95, 0.66, 0.30, 0.55 * a)); Stil.symbol(ci, ("relikt/" if q[0] == "relikte" else "trank/") + q[1], c, 45, Color(0.05, 0.035, 0.03, a))
	Stil.zeile(ci, Vector2(x, y - 32), "Rang %d: %s" % [_rang + 1, p.name], 19, Color(Color("ffd98a"), a), "titel", 0, 6)
var _merk_frei := {}
func _bekannt(was: String) -> Array:
	if not _merk_frei.has(was): _merk_frei[was] = st.fort.frei(was)
	return _merk_frei[was]
func _male_kistentext(ci: CanvasItem) -> void:
	if _kiste.is_empty(): return
	Stil.zeile(ci, Vector2(640, 78), _kiste.name, 58, Stil.GOLD, "titel", 0, 13); Stil.zeile(ci, Vector2(640, 112), "%s, Rang %d" % [Helden.D[_kiste.held].name, _kiste.rang], 21, Stil.BEIN, "kursiv", 0, 6); if _kiste_da < 1.0: return
	var zu := _karten.filter(func(q: Fundkarte) -> bool: return not q.offen).size(); knopf(ci, felder[-1], "Weiter" if zu == 0 else "Alle umdrehen", 24)
	for q in _karten: if q.offen and q.mass > 1.0: Stil.zeile(ci, q.ort + Vector2(0, Fundkarte.G.y * 0.5 * q.mass + 30), ["", "Gewöhnlich", "Selten", "Kostbar"][q.stufe] if q.was == "karten" else Fundkarte.ART[q.was], 18, Fundkarte.FARBE[q.stufe], "fett", 0, 6)
func _male_figur(ci: CanvasItem) -> void:
	var d: Dictionary = Helden.D[_figur]; var v: Dictionary = Helden.VORSTELLUNG[_figur]; var a := clampf(_licht * 1.6 - 0.6, 0.0, 1.0); Stil.zeile(ci, Vector2(930, 180), "Jemand Neues am Schacht" if _licht > 0.1 else "Da steht jemand im Dunkeln", 25, Color(Stil.BEIN, clampf(_seit * 1.5, 0.0, 1.0)), "kursiv", 0, 8); if a <= 0.0: return
	Stil.zeile(ci, Vector2(930, 262), d.voll, 78 if Stil.breite(d.voll, 78, "titel") < 560 else 58, Color(Color(d.schrift), a), "titel", 0, 16); Stil.zeile(ci, Vector2(930, 298), d.beruf, 25, Color(Stil.MATT, a), "kursiv", 0, 6); var y := 326.0 + Stil.satz(ci, Rect2(690, 326, 480, 0), v.satz, 23, Color(Stil.BEIN, a), true) + 22.0
	var h := Stil.satzhoehe(v.kraft[1], 19, 420) + 62.0; Stil.tafel(ci, Rect2(690, y, 480, h), Color(Color(d.schrift), a), Color(0.05, 0.08, 0.10, 0.95 * a), 12.0); Stil.zeile(ci, Vector2(930, y + 34), v.kraft[0], 28, Color(Color("ffe3ae"), a), "titel", 0); Stil.satz(ci, Rect2(720, y + 44, 420, 0), v.kraft[1], 19, Color(Stil.BEIN, a), true); y += h + 34.0
	for i in 3: var ad: String = d.adern[i]; Stil.zeile(ci, Vector2(770 + i * 160, y), Stil.ADERNAME[ad], 25, Color(Stil.ADER[ad], a), "titel", 0, 7)
	if _licht >= 1.0 and felder.size() > 1: knopf(ci, felder[0], "Gleich spielen"); knopf(ci, felder[1], "Später", 23)
func _male_uebersicht(ci: CanvasItem) -> void:
	Stil.zeile(ci, Vector2(640, 70), "Schichtende", 58, Stil.GOLD if _auf() else Color("b9c6d6"), "titel", 0, 13); var t := "Sohle %d, %d Kämpfe" % [_l.sohle, _l.kaempfe] if _l.kaempfe != 1 else "Sohle %d, ein Kampf" % _l.sohle; Stil.zeile(ci, Vector2(640, 102), t, 20, Stil.BEIN, "kursiv", 0, 6)
	Stil.symbol(ci, "weg/erz", Vector2(re - 236, ob + 40), 50); Stil.zeile(ci, Vector2(re - 206, ob + 52), "%d Erz" % st.fort.erz, 32, Color("ffd98a"), "zahl", -1, 8); if _neu.erz > 0: Stil.zeile(ci, Vector2(re - 206, ob + 76), "+%d aus dieser Schicht" % _neu.erz, 17, Stil.MATT, "text", -1, 5)
	if not _bekommen.is_empty(): Stil.zeile(ci, Vector2(815, 146), "Neu für deine nächsten Abstiege" if _bekommen.size() > 1 else "Neu für deinen nächsten Abstieg", 26, Color("ffe3ae"), "titel", 0, 8)
	else: Stil.zeile(ci, Vector2(815, 250), "Heute keine Kiste.", 34, Color("ffe3ae"), "titel", 0, 9); Stil.zeile(ci, Vector2(815, 284), "Aber viel fehlt nicht mehr." if _ep > Raenge.kosten(_rang + 1) * 0.5 else "Jede Schicht füllt die Ader ein Stück.", 21, Stil.BEIN, "kursiv", 0, 6)
	var n := mini(_ablage.size(), 6); for i in n:
		var q: Array = _ablage[i]; var r := Rect2(430 + (i % 3) * 246.0, (400.0 if n > 3 else 430.0) + (i / 3) * 46.0 + (24.0 if _bekommen.size() > 0 else -40.0), 238, 40); if _bekommen.size() > 8: continue
		Stil.tafel(ci, r, Color(q[3], 0.6), Color(0.05, 0.08, 0.10, 0.92), 7.0); Stil.symbol(ci, q[0], r.position + Vector2(21, 20), 32); var gr := 17; while gr > 12 and Stil.breite(q[1], gr, "fett") > 190: gr -= 1
		Stil.zeile(ci, r.position + Vector2(42, 26), q[1], gr, q[3], "fett")
	_balken(ci); _naechstes(ci, 1.0); knopf(ci, felder[0], "Saat kopiert" if _kopiert else "Saat kopieren", 22); knopf(ci, felder[1], "Zur Kaue"); knopf(ci, felder[2], "Noch ein Abstieg", 24)
