class_name Abschlussbild
extends Schirm
## Schichtende. Das Ende eines Abstiegs in Akten: Abrechnung, Fundstuecke, Eigenheit, der Balken mit einer Kiste, neue Figuren, Uebersicht.
## Soll zuegig sein: ohne Druecken unter 12 Sekunden bis zur Uebersicht, noetig sind hoechstens zwei Druecke (Kiste, Uebersicht) und einer je Eigenheit oder neuer Figur.
## _ablauf() spielt sie der Reihe nach. Ein Druck beschleunigt, der naechste springt zum naechsten Akt, Halten geht gleich zur Uebersicht.
## Kisten und neue Figuren liegen in st.fort.wartend und verlassen es erst, wenn sie hier aufgegangen sind. So geht nichts verloren, wenn jemand mittendrin beendet.
signal _bild(d: float)
const BALKEN := Rect2(240, 590, 800, 44)
const TOPF := Vector2(640, 556)
const HALTEN := 0.65
const REKORD := {"sohle_hoch": "Tiefste Sohle", "tiefendruck_hoch": "Höchster Tiefendruck", "schlag_hoch": "Härtester Schlag", "karten_hoch": "Meiste Karten im Zug", "risse_hoch": "Meiste Risse", "staub_hoch": "Meist verpuffter Staub", "schichten_hoch": "Meiste Schichten", "relikte_hoch": "Meiste Relikte", "rauch_hoch": "Dichtester Rauch", "landung_hoch": "Punktlandungen im Kampf", "umgesetzt_hoch": "Meiste Flüge im Zug", "voegel_hoch": "Meiste Vögel", "kraft_hoch": "Stärkster Vogel"}
var _neu := {}
var _l: Lauf
var _akt := "schicht"                 # schicht, funde, eigen, balken, kiste, figur, uebersicht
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
# Abrechnung und Fundstuecke
var _zeilen: Array[Dictionary] = []
var _stempel: Array[Dictionary] = []
var _erz := -1.0                      # so viel Erz steht gerade da, -1 = noch gar nichts
var _funde: Array[Dictionary] = []    # {art, id, t, auf} t = Zeit seit dem Erscheinen, auf = Zeit seit die Kruste ab ist, beides -1 = noch nicht
var _eigen := ""                      # Relikt, das gerade seine Eigenheit bekommt
var _ablage: Array = []               # [Bild, Titel, Text, Farbe]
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
	grund("ort/wende" if _auf() else "ort/" + _l.zone, 0.45 if _auf() else 0.58); _rang = _neu.vor[0]; _ep = _neu.vor[1]; Stil.wer = _l.held()
	for q: Array in _neu.ep: _zeilen.append({"s": q[0], "n": q[1], "ep": q[2], "k": -1.0})
	if not _neu.faehrten.is_empty(): _zeilen.append({"s": "Fährten", "n": _neu.faehrten.size(), "ep": _neu.faehrten.reduce(func(x: int, f: String) -> int: return x + int(Faehrten.D[f].ep), 0), "k": -1.0})
	for n: String in REKORD: if n in _neu.rekorde and _stempel.size() < 2: _stempel.append({"s": REKORD[n], "n": int(_l.stat[n]), "t": -1.0})
	super(); _wer = Figur.neu(_l.held(), 0.98); _wer.ort = Vector2(215, 556); add_child(_wer); move_child(_wer, 2); if not _auf(): _wer.modulate = Color(0.55, 0.62, 0.78)
	_fx = Effekt.neu(); _fx.z_index = 70; add_child(_fx); _ablauf()
func _auf() -> bool: return _l.ausgang == "aufgefahren"
func _exit_tree() -> void: Stil.wer = ""

# --- Takt ---
func _takt(d: float) -> void:
	if _akt != "uebersicht" and (Eingabe.haelt("ja") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and not gesperrt and _ueber == null: _halte += d; if _halte > HALTEN: _alles = true; _sprung = true
	else: _halte = 0.0
	var e := d * _eile; _seit += e; _kante = maxf(_kante - d * 3.0, 0.0); _blitz = maxf(_blitz - d * 2.4, 0.0); _puls = maxf(_puls - d * 1.6, 0.0); _gross[1] += e; for q in _zeilen: if q.k >= 0.0: q["t"] = q.get("t", 0.0) + e
	for q in _stempel: if q.t >= 0.0: q.t += e
	for q in _funde: for n: String in ["t", "auf"]: if q[n] >= 0.0: q[n] += e
	_topf = move_toward(_topf, _topf_soll, e * maxf(absf(_topf_soll - _topf) * 5.0, 40.0)); for q in _flug: q.t += e; if q.t >= 1.0 and not q.da: q.da = true; _puls = maxf(_puls, 0.3); _laut("funke", 0.8 + 0.7 * q.wo, -4.0)
	_flug = _flug.filter(func(q: Dictionary) -> bool: return q.t < 1.0)
	position.y = get_viewport_rect().size.y - 800 + sin(zeit * 61.0) * 5.0 * _kante; for i in _karten.size(): _karten[i].dran = _akt in ["kiste", "uebersicht"] and gewaehlt() == "k%d" % i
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
			for i in _karten.size(): var g := Fundkarte.G * _karten[i].mass; feld("k%d" % i, Rect2(_karten[i].ort - g * 0.5, g), sieh_an)
			feld("weiter", Rect2(515, 712, 250, 62), _will.append.bind("weiter"))
		"eigen":
			for i in 2: feld("e%d" % i, Rect2(500 + i * 340.0, 236, 320, 260), _will.append.bind("e%d" % i))
			feld("weiter", Rect2(700, 520, 260, 58), _will.append.bind("weiter"))
		"figur":
			if _licht < 1.0: feld("weiter", Rect2(li, ob, re - li, 800 - ob), _druecke); return
			feld("spielen", Rect2(700, 700, 270, 62), _will.append.bind("spielen")); feld("weiter", Rect2(996, 700, 200, 62), _will.append.bind("weiter"))
		"uebersicht": feld("saat", Rect2(246, 712, 240, 62), func() -> void: DisplayServer.clipboard_set(str(_l.saat)); _kopiert = true); feld("weiter", Rect2(510, 712, 220, 62), ende.bind("kaue")); feld("noch", Rect2(754, 712, 280, 62), ende.bind("wahl")); _kartenfelder()
		_: feld("weiter", Rect2(li, ob, re - li, 800 - ob), _druecke)
func _kartenfelder() -> void: for i in _karten.size(): if _karten[i].was == "karten": var g := Fundkarte.G * _karten[i].mass; feld("k%d" % i, Rect2(_karten[i].ort - g * 0.5, g), sieh_an)
func _ansehen() -> Dictionary:
	if not gewaehlt().begins_with("k") or not (_akt == "uebersicht" or _akt == "kiste" and _kiste_da >= 1.0): return {}
	var c := _karten[int(gewaehlt().substr(1))]; if c.was != "karten": return {}
	var da := _karten.filter(func(q: Fundkarte) -> bool: return q.was == "karten"); return {"karten": da.map(func(q: Fundkarte) -> Dictionary: return {"id": q.id, "plus": false}), "i": da.find(c), "ort": c.ort, "mass": c.mass * 1.07}
func _hinweise() -> Array:
	if _akt in ["uebersicht", "eigen"] or (_akt == "figur" and _licht >= 1.0): return [["ja", "Wählen"]]
	if _akt == "kiste" and _kiste_da >= 1.0: return [["ja", "Weiter"]]
	return [["ja", "Schneller, halten: überspringen"]]

# --- Ablauf ---
func _ablauf() -> void:
	Klang.spiele("fund" if _auf() else "fall"); await _warte(0.4); await _akt_schicht()
	if not (_neu.reif + _neu.gepraegt + _neu.faehrten + _neu.seiten).is_empty(): _wer.visible = false; _geh_akt("funde"); await _akt_funde(); await _akt_eigen()
	_wer.visible = false; _geh_akt("balken"); await _akt_balken(); await _akt_figuren(); _uebersicht()
## Erfahrung fliegt von p in den Topf
func _wirf(p: Vector2, n: int) -> void:
	_topf_soll += n; if _sprung or tempo >= 30.0: return
	var m := clampi(n / 8, 2, 7); for i in m: _flug.append({"p": p + Vector2(randf_range(-26, 26), randf_range(-9, 9)), "b": Vector2(randf_range(-150, 150), randf_range(-130, -20)), "t": -i * 0.045, "da": false, "wo": float(i) / m, "g": randf_range(5.0, 10.0)})
func _zeilenort(i: int) -> float: return 172.0 + i * 39.0
func _akt_schicht() -> void:
	for i in _zeilen.size():
		var q := _zeilen[i]; q.k = 0.0; _laut("tick", 0.9 + i * 0.05, -3.0); await _lauf(0.15, func(k: float) -> void: q.k = k); _wirf(Vector2(850, _zeilenort(i) - 6), q.ep); await _warte(0.08)
	if _neu.erz > 0: _laut("lohn"); await _lauf(0.35, func(k: float) -> void: _erz = _neu.erz * k); _puls = 0.5
	for q in _stempel: q.t = 0.0; await _warte(0.10); _laut("stempel", 1.0, -4.0); _stark(0.3); await _warte(0.15)
	for q in _stempel: q.t = maxf(q.t, 1.0)
	await _warte(0.6); _flug.clear()

# --- Fundstuecke: alle zusammen auf einer Seite ---
func _akt_funde() -> void:
	for q: Array in [["reif", _neu.reif], ["praeg", _neu.gepraegt], ["faehrte", _neu.faehrten], ["seite", _neu.seiten]]: for id: String in q[1]: _funde.append({"art": q[0], "id": id, "t": -1.0, "auf": -1.0})
	var je := minf(0.13, 1.1 / _funde.size())
	for q in _funde: q.t = 0.0; _laut("karte", 0.95 + randf() * 0.2, -5.0); _ablage.append(_kurz(q)); await _warte(je)
	await _warte(0.35)
	for i in _funde.size():
		var q := _funde[i]; if q.art != "reif": continue
		q.auf = 0.0; var p := _fundort(i).position + Vector2(62, 74); _laut("bruch", 1.2 + i * 0.05, -7.0); _laut("ader", 1.0, -4.0); if not _sprung and _gross_da(i): _fx.splitter(p, Color("6b4a2c"), 12, 300, 34); _fx.funken(p, 10, 300, Color("ffd08a"))
		await _warte(0.35)
	await _warte(1.4 + 0.9 * mini(_neu.reif.size(), 2))
## [Bild, Titel, Text, Farbe] eines Fundstuecks, fuer die kleine Tafel und die Uebersicht
func _kurz(q: Dictionary) -> Array:
	match q.art:
		"reif": return ["relikt/" + q.id, Relikte.D[q.id].name, Sprache.f("ist jetzt %s", Patina.STUFENNAME[Patina.stufe(st.fort.reife[q.id])]), Color("ffbe7a")]
		"praeg": return ["ding/kosten", Blatt.D[q.id].name, Sprache.f("%s, %s", [Fortschritt.PRAEGNAME[st.fort.praegstufe(q.id)], "wirkt schon" if q.id in st.fort.aktiv else "ruht in der Sammlung"]), Color("9fd6e0")]
		"faehrte": return ["weg/faehrten", Faehrten.D[q.id].name, "Fährte erledigt, wartet am Brett", Stil.GOLD]
	return ["weg/buch", Schichtbuch.D[q.id].titel, "Neue Seite im Schichtbuch", Color("e6d2a4")]
const FUND_B := 372.0
## Die ersten drei gereiften Relikte bekommen eine grosse Tafel, alles andere eine kleine darunter
func _gross_da(i: int) -> bool: return i < 3 and _funde[i].art == "reif"
func _fundort(i: int) -> Rect2:
	var gr := mini(_neu.reif.size(), 3); if i < gr: return reihe(gr, i, FUND_B, 188.0, 112.0, 16.0)
	var k := i - gr; var n := _funde.size() - gr; var z := k / 3; var in_z := mini(n - z * 3, 3); return reihe(in_z, k % 3, FUND_B, 58.0, (316.0 if gr > 0 else 150.0) + z * 66.0, 16.0)
## Was vorher auf dem Relikt stand und was jetzt gilt
func _vorher_nachher(id: String) -> Array:
	var s := Patina.stufe(st.fort.reife[id]); var e := int(st.fort.eigen.get(id, -1)); if s <= 1: return [Relikte.D[id].text, Patina.EINS[id].text]
	if e < 0: return ["", "Es bekommt eine Eigenheit. Du hast die Wahl zwischen zweien."]
	var q := Patina.eigen_von(id, e, _l.held()); return ["" if s == 2 else Patina.eigen_text(q, 2), Sprache.f("%s: %s", [Patina.EIGEN[q].name, Patina.eigen_text(q, s)])]
## Ein Relikt, das reif genug ist, bekommt seine Eigenheit gleich hier. „Später“ geht immer, die Sammlung erinnert daran
func _akt_eigen() -> void:
	for id: String in _neu.reif:
		if _alles or Patina.stufe(st.fort.reife[id]) < 2 or st.fort.eigen.has(id): continue
		_eigen = id; _will.clear(); _geh_akt("eigen"); waehle("e0"); _laut("seite"); var a := await _antwort(); if a.begins_with("e"): st.fort.eigen[id] = int(a.substr(1)); st.sichere(); _laut("ader"); _puls = 0.5
	_eigen = ""

# --- Balken und Kisten ---
func _akt_balken() -> void:
	_topf = _topf_soll; _flug.clear(); var rest := roundi(_topf_soll); await _warte(0.3)
	var anteil := 0.0; var r := _rang; var da := _ep; var n_ := rest; while n_ > 0: var g := Raenge.kosten(r + 1); var k := mini(n_, g - roundi(da)); anteil += float(k) / g; n_ -= k; da = 0.0; r += 1
	var dauer := clampf(0.8 + anteil * 0.8, 0.9, 2.4)      # alle Raenge zusammen, nicht jeder einzeln
	while rest > 0:
		var ganz := Raenge.kosten(_rang + 1); var von := _ep; var n := mini(rest, ganz - roundi(_ep)); var ton := [0.0]; var t0 := _topf_soll
		await _lauf(dauer * n / ganz / anteil, func(k: float) -> void:
			_ep = von + n * k; _topf_soll = t0 - n * k; _topf = _topf_soll; var voll := _ep / ganz; _druck_voll = 0.6 * smoothstep(0.86, 1.0, voll)
			if zeit - ton[0] > 0.07 and k < 1.0: ton[0] = zeit; _laut("balken", 0.7 + 1.0 * voll, -6.0); _fx.funken(_spitze(), 1, 220, Color("ffd27a")))
		rest -= n
		if roundi(_ep) >= ganz: await _aufstieg()
		else: _druck_voll = 0.0; _laut("relikt_ping", 1.0, -4.0); await _warte(0.5)
	_topf_soll = 0.0; _topf = 0.0; await _warte(0.25); _gross[0] = ""; await _oeffne(st.fort.wartend.filter(func(q: Dictionary) -> bool: return q.has("rang")))
func _spitze() -> Vector2: return Vector2(BALKEN.position.x + BALKEN.size.x * clampf(_ep / Raenge.kosten(_rang + 1), 0.0, 1.0), BALKEN.get_center().y)
func _aufstieg() -> void:
	_laut("rang", 1.0, -3.0); _stark(0.6); _blitz = 0.35; _puls = 1.0; _rang += 1; _ep = 0.0; _druck_voll = 0.0; _gross = [Sprache.f("Rang %d", _rang), 0.0]
	if not _sprung: _fx.ring(BALKEN.get_center(), Color("ffd27a"), 420, 0.6, 14); _fx.funken(BALKEN.get_center(), 26, 620, Color("ffd98a"))
	await _warte(0.55)
## Eine Kiste fuer alles, was wartet: jeden neuen Rang und auch Schichten, deren Auswertung nie zu Ende lief
func _zusammen(l: Array) -> Dictionary:
	var k := {"held": l[-1].held, "rang": l[-1].rang, "ab": l[0].rang, "name": l[-1].name if l.size() == 1 else Sprache.f("%d neue Ränge", l.size()), "erz": 0}; for was: String in Raenge.TEILE: k[was] = []
	for q: Dictionary in l: k.erz += int(q.erz); for was: String in Raenge.TEILE: for id: String in q[was]: if not id in k[was]: k[was].append(id)
	return k
func _oeffne(alle: Array) -> void:
	if alle.is_empty(): return
	var k := _zusammen(alle); for q: Dictionary in alle: st.fort.wartend.erase(q)
	st.sichere(); _will.clear(); _kiste = k; _kiste_da = 0.0; _deckel = 0.0; var l := []; for was: String in Raenge.TEILE: for id: String in k[was]: l.append([was, id])
	# Das Beste zuletzt
	var fund := l.map(func(q: Array) -> Fundkarte: return Fundkarte.neu(q[0], q[1], 1.0)); fund.sort_custom(func(a: Fundkarte, b: Fundkarte) -> bool: return a.stufe < b.stufe); if int(k.erz) > 0: fund.append(Fundkarte.neu("erz", str(int(k.erz)), 1.0))
	for q: Fundkarte in fund: _bekommen.append([q.was, q.id])
	if _alles:
		for q: Fundkarte in fund: q.free()
		return
	_geh_akt("kiste"); _kiste_ort = Vector2(640, -260); await _lauf(0.3, func(t: float) -> void: _kiste_ort = Vector2(640, lerpf(-260, 400, t * t))); _laut("schwer", 0.9, -4.0); _stark(0.6); if not _sprung: _fx.wolke(Vector2(640, 500), 8, Color("7a6450"), 150, 80, 50)
	await _warte(0.4); _laut("kiste", 1.0, -2.0); _deckel = 1.0; _stark(0.4); _blitz = 0.25; if not _sprung: _fx.strahl(Vector2(640, 390), Color("ffd070"), 0.9); _fx.funken(Vector2(640, 370), 24, 560, Color("ffd98a"))
	await _warte(0.2); var n := fund.size(); var zeilen := 1 if n <= 7 else 2 if n <= 16 else 3; var je := ceili(n / float(zeilen)); var m := 1.35 if n <= 4 else 1.05 if n <= 7 else 0.92 if zeilen == 2 else minf(0.76, 1180.0 / je / (Fundkarte.G.x + 14.0))
	for i in n:
		var q: Fundkarte = fund[i]; var z := i / je; var y := 400.0 if zeilen == 1 else 288.0 + z * 214.0 if zeilen == 2 else 228.0 + z * 180.0; var in_reihe := mini(n - z * je, je); q._m = m; q.mass = m; q.position = Vector2(640, 390); q.scale = Vector2(0.2, 0.2); q.ort = Vector2(640 + ((i % je) - (in_reihe - 1) * 0.5) * minf(Fundkarte.G.x * m + 28.0, 1180.0 / je), y); q.z_index = 20; add_child(q); _karten.append(q); _laut("karte", 0.9 + i * 0.03, -3.0); await _warte(minf(0.06, 0.6 / n))
	await _warte(0.25); var flott := clampf(7.0 / n, 0.35, 1.0); for q in _karten: await _drehe(q, flott)
	_kiste_da = 1.0; baue(); waehle("weiter")
	while true: var a := await _antwort(); if a in ["", "weiter"]: break
	for q in _karten: q.ort = Vector2(1096, 612); q.mass = 0.1
	_laut("zug", 1.2, -4.0); _kiste_da = 0.0; await _warte(0.22); for q in _karten: q.queue_free()
	_karten.clear(); _kiste = {}; _will.clear(); _geh_akt("balken")
## Umdrehen geht von selbst. Nur Kostbares bebt vorher kurz
func _drehe(k: Fundkarte, flott := 1.0) -> void:
	var f: Color = Fundkarte.FARBE[k.stufe]; var p := k.ort
	if k.stufe == 3: _laut("beben", 1.0, -3.0); k.bebt = 0.6; await _warte(0.3 * flott)
	k.drehe(0.2); _laut("dreh%d" % k.stufe, 1.0, -3.0); if not _sprung and k.stufe >= 2: _fx.funken(p, [0, 0, 10, 28][k.stufe], [0, 0, 340, 560][k.stufe], f); _fx.ring(p, f, 120.0 * k.stufe, 0.4, 8.0)
	await _warte([0.0, 0.08, 0.12, 0.3][k.stufe] * flott)

# --- Neue Figur ---
func _akt_figuren() -> void:
	for q: Dictionary in st.fort.wartend.filter(func(w: Dictionary) -> bool: return w.has("figur")):
		if not _alles: await _enthuelle(q.figur)
		st.fort.wartend.erase(q); st.sichere(); if gesperrt: return
		if _alles: _ablage.append(["weg/abstieg", Helden.D[q.figur].voll, "steigt jetzt mit hinab", Color(Helden.D[q.figur].schrift)])
func _enthuelle(h: String) -> void:
	_figur = h; _licht = 0.0; _will.clear(); _geh_akt("figur"); var f := Figur.neu(h, 1.5); f.ort = Vector2(330, 700); f.modulate = Color(0, 0, 0); add_child(f); move_child(f, 2); _laut("klopfzeichen"); await _warte(1.2)
	_laut("figur"); await _lauf(1.1, func(k: float) -> void: _licht = k * 0.98; f.modulate = Color(0, 0, 0).lerp(Color(1.7, 1.45, 1.1), k * k)); _licht = 1.0; _blitz = 0.7; _stark(1.0)
	if not _sprung: _fx.ring(f.mitte(), Color(Helden.D[h].schrift), 620, 0.9, 24); _fx.funken(f.mitte(), 90, 900, Color(Helden.D[h].schrift)); _fx.strahl(Vector2(330, 700), Color("ffd98a"), 2.0)
	create_tween().tween_property(f, "modulate", Color.WHITE, 0.6); f.leuchte(Color("ffd98a"), 0.6); baue(); waehle("spielen"); var a := await _antwort(); f.queue_free(); _figur = ""
	if a == "spielen": st.fort.wartend = st.fort.wartend.filter(func(q: Dictionary) -> bool: return q.get("figur", "") != h); st.fort.held = h; st.sichere(); ende("abstieg")
func _uebersicht() -> void:
	if gesperrt: return
	_rang = st.fort.rang(_l.held()); _ep = st.fort.ep(_l.held()); _topf = 0.0; _topf_soll = 0.0; _druck_voll = 0.0; _erz = _neu.erz; _gross[0] = ""; _flug.clear(); _wer.visible = true; _geh_akt("uebersicht"); waehle("noch")
	var n := _bekommen.size(); var je := maxi(mini(n, 8), 1) if n <= 8 else ceili(n / 2.0); var m := 0.92 if n <= 5 else 0.74 if n <= 8 else 0.6 if n <= 16 else 0.5
	for i in n: var k := Fundkarte.neu(_bekommen[i][0], _bekommen[i][1], m); k.offen = true; k.z_index = 20; k.ort = Vector2(815 + ((i % je) - (minf(je, n - (i / je) * je) - 1) * 0.5) * minf(Fundkarte.G.x * m + 12.0, 800.0 / je), (270.0 if n <= je else 236.0) + (i / je) * (Fundkarte.G.y * m + 12.0)); k.position = k.ort + Vector2(0, 40 + i * 12); add_child(k); _karten.append(k)
	baue(); waehle("noch"); _laut("sieg", 1.0, -4.0)

# --- Malen ---
func _male_hinten(ci: CanvasItem) -> void:
	verlauf(ci, Rect2(li, ob, re - li, 300 - ob), Color(0.015, 0.025, 0.05, 0.75), Color(0.015, 0.025, 0.05, 0.0)); verlauf(ci, Rect2(li, 480, re - li, 330), Color(0.015, 0.025, 0.05, 0.0), Color(0.015, 0.025, 0.05, 0.85))
	if _akt in ["kiste", "figur", "funde", "eigen"]: ci.draw_rect(Rect2(li - 20, ob - 20, re - li + 40, 860 - ob), Color(0.01, 0.02, 0.04, minf(_seit * 4.0, 1.0) * (0.68 if _akt == "figur" else 0.46)))
	staub(ci, zeit if st.opt.ruettel else 0.0, Rect2(li, 0, re - li, 800))
	if _akt == "kiste": var h := _deckel * 0.55 + 0.05 * sin(zeit * 3.0); ci.draw_texture_rect(Effekt.weich(), Rect2(640 - 620, 400 - 420, 1240, 840), false, Color(1.0, 0.62, 0.2, h * 0.6))
	if _akt == "figur": ci.draw_texture_rect(Effekt.weich(), Rect2(330 - 460, 400 - 460, 920, 920), false, Color(Color(Helden.D[_figur].schrift) if _figur != "" else Color.WHITE, 0.12 + 0.03 * sin(zeit * 2.0) + 0.34 * _licht))
	if _akt == "kiste" and not _kiste.is_empty(): _male_kiste(ci)
func _male_kiste(ci: CanvasItem) -> void:
	if _kiste_da > 0.0 or not _karten.is_empty(): return
	var g := 330.0; ci.draw_texture_rect(Effekt.weich(), Rect2(_kiste_ort + Vector2(-210, 70), Vector2(420, 90)), false, Color(0, 0, 0, 0.7)); Stil.symbol(ci, "ding/kiste_auf" if _deckel > 0.0 else "ding/kiste", _kiste_ort, g)
func _male(ci: CanvasItem) -> void:
	match _akt:
		"schicht": _kopf(ci); _male_schicht(ci); _balken(ci)
		"funde": _male_funde(ci); _balken(ci)
		"eigen": _male_eigen(ci); _balken(ci)
		"balken": _kopf(ci); _balken(ci); _naechstes(ci, 1.0)
		"kiste": _male_kistentext(ci)
		"figur": if _figur != "": _male_figur(ci)
		"uebersicht": _male_uebersicht(ci)
	for q in _flug: if q.t > 0.0: var t: float = q.t; var a: Vector2 = q.p; var m: Vector2 = a.lerp(TOPF, 0.45) + q.b; var p := a.lerp(m, t).lerp(m.lerp(TOPF, t), t); ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(q.g, q.g) * 2.2, Vector2(q.g, q.g) * 4.4), false, Color(1.0, 0.68, 0.24, 0.8)); ci.draw_circle(p, q.g * 0.42, Color("fff0c0"), true, -1.0, true)
	if _gross[0] != "": var t: float = _gross[1]; var k := 1.0 + 0.7 * pow(maxf(1.0 - t * 4.5, 0.0), 2.0); ci.draw_set_transform(Vector2(640, 380), 0.0, Vector2(k, k)); Stil.zeile(ci, Vector2(0, 0), _gross[0], 104, Color(Stil.GOLD, clampf(t * 8.0, 0.0, 1.0)), "titel", 0, 26); ci.draw_set_transform(Vector2.ZERO)
	if _blitz > 0.0: ci.draw_rect(Rect2(li - 20, ob - 20, re - li + 40, 860 - ob), Color(1.0, 0.92, 0.72, _blitz * _blitz * 0.5))
	if _halte > 0.15 and _akt != "uebersicht": var k := clampf(_halte / HALTEN, 0.0, 1.0); ci.draw_arc(Vector2(re - 44, ob + 44), 18, -PI * 0.5, -PI * 0.5 + TAU * k, 32, Stil.GOLD, 5.0, true)
	elif Eingabe.maus and _akt in ["schicht", "funde", "balken"]: Stil.zeile(ci, Vector2(re - 18, 786), "Klicken: schneller, halten: überspringen", 16, Stil.MATT, "text", 1, 4)
func _kopf(ci: CanvasItem) -> void:
	Stil.zeile(ci, Vector2(640, 84), "Tageslicht" if _auf() else "Deine Marke bleibt unten", 66, Stil.GOLD if _auf() else Color("b9c6d6"), "titel", 0, 13)
	Stil.zeile(ci, Vector2(640, 118), ("Du fährst auf, mit allem Erz in den Taschen." if _auf() else Sprache.f("Gefallen auf Sohle %d%s. Drei Fünftel deines Erzes kommen trotzdem oben an.", [_l.sohle, "" if _l.letzter == "" else Sprache.reihe(["", Gegner.D[_l.letzter].name], ", ")])), 20, Stil.BEIN, "kursiv", 0, 6)
func _male_schicht(ci: CanvasItem) -> void:
	for i in _zeilen.size():
		var q := _zeilen[i]; if q.k < 0.0: continue
		var y := _zeilenort(i); var a: float = clampf(q.k * 2.0, 0.0, 1.0); var x := 420.0 - 40.0 * (1.0 - a); var frisch := maxf(1.0 - q.get("t", 0.0) * 1.6, 0.0); ci.draw_colored_polygon(Stil.achteck(Rect2(x, y - 25, 480, 34), 6), Color(Color(0.05, 0.085, 0.11).lerp(Color(0.42, 0.27, 0.09), frisch), 0.9 * a))
		Stil.zeile(ci, Vector2(x + 16, y), q.s, 22, Color(Stil.BEIN, a)); if q.n > 1: Stil.zeile(ci, Vector2(x + 330, y), str(maxi(roundi(q.n * q.k), 1)), 23, Color(Stil.MATT, a), "zahl", 1)
		Stil.zeile(ci, Vector2(x + 464, y), "+%d" % roundi(q.ep * q.k), 25, Color(Color("ffd98a").lerp(Color.WHITE, frisch), a), "zahl", 1)
	if _erz >= 0.0: var y := _zeilenort(_zeilen.size()) + 10.0; ci.draw_colored_polygon(Stil.achteck(Rect2(420, y - 27, 480, 40), 6), Color(0.16, 0.11, 0.05, 0.92)); Stil.symbol(ci, "weg/erz", Vector2(446, y - 7), 38); Stil.zeile(ci, Vector2(472, y + 2), "Erz", 24, Color("ffe3ae"), "titel"); Stil.zeile(ci, Vector2(884, y + 3), "+%d" % roundi(_erz), 30, Color("ffd98a"), "zahl", 1)
	var l := [["Sohle", _l.sohle], ["Relikte", _l.relikte.size()], ["Karten im Deck", _l.deck.size()]]; for i in l.size(): var a := clampf(zeit * 3.0 - 1.5 - i * 0.4, 0.0, 1.0); Stil.zeile(ci, Vector2(950, 176 + i * 30), l[i][0], 19, Color(Stil.MATT, a), "text", -1, 5); Stil.zeile(ci, Vector2(1200, 176 + i * 30), str(l[i][1]), 21, Color(Stil.BEIN, a), "zahl", 1, 5)
	for i in _stempel.size():
		var q := _stempel[i]; if q.t < 0.0: continue
		var k := 1.0 + 2.2 * pow(maxf(1.0 - q.t * 9.0, 0.0), 2.0); var a := clampf(q.t * 14.0, 0.0, 1.0); var f := Color(Color("ff8a4a"), a); ci.draw_set_transform(Vector2(1082, 300 + i * 66), -0.055 if i % 2 == 0 else 0.035, Vector2(k, k)); var b := maxf(Stil.breite(q.s, 19, "fett"), 150.0) + 82.0
		ci.draw_rect(Rect2(-b * 0.5, -25, b, 50), Color(0.10, 0.04, 0.03, 0.72 * a)); ci.draw_rect(Rect2(-b * 0.5, -25, b, 50), f, false, 3.0); Stil.zeile(ci, Vector2(-b * 0.5 + 12, -5), "REKORD", 13, f, "zahl"); Stil.zeile(ci, Vector2(-b * 0.5 + 12, 15), q.s, 19, Color(Stil.BEIN, a), "fett"); Stil.zeile(ci, Vector2(b * 0.5 - 12, 12), str(q.n), 32, f, "zahl", 1); ci.draw_set_transform(Vector2.ZERO)
func _male_funde(ci: CanvasItem) -> void:
	Stil.zeile(ci, Vector2(640, 84), "Das bringst du mit", 46, Stil.GOLD, "titel", 0, 11)
	for i in _funde.size():
		var q := _funde[i]; if q.t < 0.0: continue
		var r := _fundort(i); if r.end.y > 556.0: Stil.zeile(ci, Vector2(640, 566), Sprache.f("und %d weitere", (_funde.size() - i)), 18, Stil.MATT, "kursiv", 0, 5); break
		var a := clampf(q.t * 6.0, 0.0, 1.0); r.position.y += 16.0 * (1.0 - a) * (1.0 - a); var k := _kurz(q); var f: Color = k[3]
		if _gross_da(i): _male_reif(ci, r, q, k, a); continue
		Stil.tafel(ci, r, Color(f, 0.65 * a), Color(0.05, 0.08, 0.10, 0.94 * a), 8.0)
		if q.art == "praeg": Figurenwahl._kaertchen(ci, q.id, r.position + Vector2(33, 29), 33.0, f, a)
		else: Stil.symbol(ci, k[0], r.position + Vector2(33, 29), 46, Color(1, 1, 1, a))
		var gr := 21; while gr > 13 and Stil.breite(k[1], gr, "titel") > r.size.x - 76.0: gr -= 1
		Stil.zeile(ci, r.position + Vector2(64, 26), k[1], gr, Color(Color("ffe3ae"), a), "titel"); Stil.zeile(ci, r.position + Vector2(64, 46), k[2], 16, Color(f, 0.9 * a))
## Grosse Tafel eines gereiften Relikts: Die Kruste springt ab, darunter steht, was vorher galt und was jetzt gilt
func _male_reif(ci: CanvasItem, r: Rect2, q: Dictionary, k: Array, a: float) -> void:
	var auf: bool = q.auf >= 0.0; var t: float = maxf(q.auf, 0.0); var f: Color = k[3]; var c := r.position + Vector2(62, 74); var s := Patina.stufe(st.fort.reife[q.id]); Stil.tafel(ci, r, Color(f, (1.0 if auf else 0.5) * a), Color(0.06, 0.085, 0.10, 0.95 * a), 11.0)
	ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(74, 74), Vector2(148, 148)), false, Color(1.0, 0.62, 0.26, (0.34 if auf else 0.1) * a)); Stil.symbol(ci, k[0], c + (Vector2.ZERO if auf else Vector2(sin(zeit * 60.0), cos(zeit * 53.0)) * 1.4), 92.0 * (1.0 + 0.22 * pow(maxf(1.0 - t * 5.0, 0.0), 2.0) if auf else 0.92), Color(1, 1, 1, a) if auf else Color(0.40, 0.32, 0.25, a))
	for i in 3: ci.draw_circle(c + Vector2(-18 + i * 18, 64), 5.0, Color(Color("ffb24a") if i < (s if auf else s - 1) else Color(0.2, 0.24, 0.26), a), true, -1.0, true)
	var x := r.position.x + 122.0; var b := r.size.x - 134.0; var gr := 23; while gr > 15 and Stil.breite(k[1], gr, "titel") > b: gr -= 1
	Stil.zeile(ci, Vector2(x, r.position.y + 29), k[1], gr, Color(Color("ffe3ae"), a), "titel"); Stil.zeile(ci, Vector2(x, r.position.y + 48), k[2], 16, Color(f, a), "kursiv"); if not auf: return
	var w := clampf(t * 4.0, 0.0, 1.0); var v := _vorher_nachher(q.id); var g := 16; while g > 12 and Stil.satzhoehe(v[0], g - 1, b) + Stil.satzhoehe(v[1], g, b) > 118.0: g -= 1
	var y := r.position.y + 56.0; if v[0] != "": y += Stil.satz(ci, Rect2(x, y, b, 0), v[0], g - 1, Color(Stil.MATT, 0.75 * w)) + 3.0; ci.draw_colored_polygon(PackedVector2Array([Vector2(x, y + 1), Vector2(x + 14, y + 1), Vector2(x + 7, y + 8)]), Color(f, w)); y += 11.0
	Stil.satz(ci, Rect2(x, y, b, 0), v[1], g, Color(Stil.BEIN, w))
## Zwei Eigenheiten zur Wahl
func _male_eigen(ci: CanvasItem) -> void:
	if _eigen == "": return
	var d: Dictionary = Relikte.D[_eigen]; var c := Vector2(290, 300); Stil.zeile(ci, Vector2(640, 84), "Welche Eigenheit bekommt es?", 46, Color("ffbe7a"), "titel", 0, 11); Stil.zeile(ci, Vector2(640, 116), "In der Sammlung kannst du sie später jederzeit wechseln.", 19, Stil.BEIN, "kursiv", 0, 6)
	ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(180, 180), Vector2(360, 360)), false, Color(1.0, 0.62, 0.26, 0.34)); Stil.symbol(ci, "relikt/" + _eigen, c + Vector2(0, 4.0 * sin(zeit * 1.8)), 190); Stil.zeile(ci, Vector2(290, 428), d.name, 31 if Stil.breite(d.name, 31, "titel") < 340 else 24, Color("ffe3ae"), "titel", 0, 7); Stil.satz(ci, Rect2(120, 440, 340, 0), Patina.EINS[_eigen].text, 17, Stil.BEIN, true)
	for i in 2: var e := Patina.eigen_von(_eigen, i, _l.held()); wahltafel(ci, felder[i], {"titel": Patina.EIGEN[e].name, "text": Patina.eigen_text(e, Patina.stufe(st.fort.reife[_eigen])), "farbe": Color("ffbe7a"), "bild": "relikt/" + _eigen, "bildgroesse": 84.0, "schrift": 20})
	knopf(ci, felder[2], "Später", 23)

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
	if _topf >= 0.5 and not _akt in ["uebersicht", "eigen"]: Stil.zeile(ci, TOPF + Vector2(0, 8), Sprache.f("+%d Erfahrung", roundi(_topf)), roundi(34 * (1.0 + 0.16 * _puls)), Color("ffd98a"), "zahl", 0, 9)
	if _akt in ["balken", "uebersicht"]: Stil.zeile(ci, Vector2(640, 672), Sprache.f("Noch %d Erfahrung bis Rang %d", [ganz - roundi(_ep), _rang + 1]) if roundi(_ep) < ganz else Sprache.f("Rang %d", (_rang + 1)), 25, Stil.BEIN, "fett", 0, 7)
	else: Stil.zeile(ci, Vector2(640, 668), Sprache.f("%s, Rang %d", [Helden.D[_l.held()].name, _rang]), 21, Stil.BEIN, "kursiv", 0, 6)
## Was der naechste Rang bringt, als Schattenriss
func _naechstes(ci: CanvasItem, a: float) -> void:
	var p := Raenge.paket(_l.held(), _rang + 1); var l := []; for was: String in Raenge.TEILE: for id: String in p[was]: if not id in _bekannt(was): l.append([was, id])
	var x := 1096.0; var y := 520.0; var n := mini(l.size(), 7)
	if n > 0: ci.draw_texture_rect(Effekt.weich(), Rect2(x - n * 19 - 60, y - 58, n * 38 + 120, 116), false, Color(1.0, 0.62, 0.24, 0.62 * a))
	for i in n:
		var q: Array = l[l.size() - 1 - i]; var c := Vector2(x + (i - (n - 1) * 0.5) * 38.0, y)
		if q[0] == "karten": ci.draw_colored_polygon(Stil.achteck(Rect2(c - Vector2(15, 21), Vector2(30, 42)), 4), Color(0.05, 0.035, 0.03, a)); ci.draw_polyline(_zu(Stil.achteck(Rect2(c - Vector2(15, 21), Vector2(30, 42)), 4)), Color(0.95, 0.66, 0.30, 0.8 * a), 1.5, true); Stil.zeile(ci, c + Vector2(0, 9), "?", 26, Color(0.8, 0.6, 0.3, 0.75 * a), "titel", 0)
		else: Stil.symbol(ci, ("relikt/" if q[0] == "relikte" else "trank/") + q[1], c, 50, Color(0.95, 0.66, 0.30, 0.55 * a)); Stil.symbol(ci, ("relikt/" if q[0] == "relikte" else "trank/") + q[1], c, 45, Color(0.05, 0.035, 0.03, a))
	Stil.zeile(ci, Vector2(x, y - 32), Sprache.f("Rang %d: %s", [_rang + 1, p.name]), 19, Color(Color("ffd98a"), a), "titel", 0, 6)
var _merk_frei := {}
func _bekannt(was: String) -> Array:
	if not _merk_frei.has(was): _merk_frei[was] = st.fort.frei(was)
	return _merk_frei[was]
func _male_kistentext(ci: CanvasItem) -> void:
	if _kiste.is_empty(): return
	Stil.zeile(ci, Vector2(640, 78), _kiste.name, 58, Stil.GOLD, "titel", 0, 13); Stil.zeile(ci, Vector2(640, 112), Sprache.f("%s, Rang %s", [Helden.D[_kiste.held].name, str(_kiste.rang) if _kiste.ab == _kiste.rang else Sprache.f("%d bis %d", [_kiste.ab, _kiste.rang])]), 21, Stil.BEIN, "kursiv", 0, 6); if _kiste_da < 1.0: return
	knopf(ci, felder[-1], "Weiter", 24)
	for q in _karten: if q.offen and q.mass > 1.0: Stil.zeile(ci, q.ort + Vector2(0, Fundkarte.G.y * 0.5 * q.mass + 30), ["", "Gewöhnlich", "Selten", "Kostbar", "Legendär"][q.stufe] if q.was == "karten" else Fundkarte.ART[q.was], 18, Fundkarte.FARBE[q.stufe], "fett", 0, 6)
	for i in _karten.size(): if gewaehlt() == "k%d" % i and _karten[i].was == "karten": Erklaerung.neben(ci, {"id": _karten[i].id, "plus": false}, _karten[i].ort, _karten[i].mass * 1.07)
func _male_figur(ci: CanvasItem) -> void:
	var d: Dictionary = Helden.D[_figur]; var v: Dictionary = Helden.VORSTELLUNG[_figur]; var a := clampf(_licht * 1.6 - 0.6, 0.0, 1.0); Stil.zeile(ci, Vector2(930, 180), "Jemand Neues am Schacht" if _licht > 0.1 else "Da steht jemand im Dunkeln", 25, Color(Stil.BEIN, clampf(_seit * 1.5, 0.0, 1.0)), "kursiv", 0, 8); if a <= 0.0: return
	Stil.zeile(ci, Vector2(930, 262), d.voll, 78 if Stil.breite(d.voll, 78, "titel") < 560 else 58, Color(Color(d.schrift), a), "titel", 0, 16); Stil.zeile(ci, Vector2(930, 298), d.beruf, 25, Color(Stil.MATT, a), "kursiv", 0, 6); var y := 326.0 + Stil.satz(ci, Rect2(690, 326, 480, 0), v.satz, 23, Color(Stil.BEIN, a), true) + 22.0
	var h := Stil.satzhoehe(v.kraft[1], 19, 420) + 62.0; Stil.tafel(ci, Rect2(690, y, 480, h), Color(Color(d.schrift), a), Color(0.05, 0.08, 0.10, 0.95 * a), 12.0); Stil.zeile(ci, Vector2(930, y + 34), v.kraft[0], 28, Color(Color("ffe3ae"), a), "titel", 0); Stil.satz(ci, Rect2(720, y + 44, 420, 0), v.kraft[1], 19, Color(Stil.BEIN, a), true); y += h + 34.0
	for i in 3: var ad: String = d.adern[i]; Stil.zeile(ci, Vector2(770 + i * 160, y), Stil.ADERNAME[ad], 25, Color(Stil.ADER[ad], a), "titel", 0, 7)
	if _licht >= 1.0 and felder.size() > 1: knopf(ci, felder[0], "Gleich spielen"); knopf(ci, felder[1], "Später", 23)
func _male_uebersicht(ci: CanvasItem) -> void:
	Stil.zeile(ci, Vector2(640, 70), "Schichtende", 58, Stil.GOLD if _auf() else Color("b9c6d6"), "titel", 0, 13); var t := Sprache.f("Sohle %d, %d Kämpfe", [_l.sohle, _l.kaempfe]) if _l.kaempfe != 1 else Sprache.f("Sohle %d, ein Kampf", _l.sohle); Stil.zeile(ci, Vector2(640, 102), t, 20, Stil.BEIN, "kursiv", 0, 6)
	Stil.symbol(ci, "weg/erz", Vector2(re - 236, ob + 40), 50); Stil.zeile(ci, Vector2(re - 206, ob + 52), Sprache.f("%d Erz", st.fort.erz), 32, Color("ffd98a"), "zahl", -1, 8); if _neu.erz > 0: Stil.zeile(ci, Vector2(re - 206, ob + 76), Sprache.f("+%d aus dieser Schicht", _neu.erz), 17, Stil.MATT, "text", -1, 5)
	if not _bekommen.is_empty(): Stil.zeile(ci, Vector2(815, 146), "Neu für deine nächsten Abstiege" if _bekommen.size() > 1 else "Neu für deinen nächsten Abstieg", 26, Color("ffe3ae"), "titel", 0, 8)
	else: Stil.zeile(ci, Vector2(815, 250), "Heute keine Kiste.", 34, Color("ffe3ae"), "titel", 0, 9); Stil.zeile(ci, Vector2(815, 284), "Aber viel fehlt nicht mehr." if _ep > Raenge.kosten(_rang + 1) * 0.5 else "Jede Schicht füllt die Ader ein Stück.", 21, Stil.BEIN, "kursiv", 0, 6)
	var n := mini(_ablage.size(), 6); for i in n:
		var q: Array = _ablage[i]; var r := Rect2(430 + (i % 3) * 246.0, (400.0 if n > 3 else 430.0) + (i / 3) * 46.0 + (24.0 if _bekommen.size() > 0 else -40.0), 238, 40); if _bekommen.size() > 8: continue
		Stil.tafel(ci, r, Color(q[3], 0.6), Color(0.05, 0.08, 0.10, 0.92), 7.0); Stil.symbol(ci, q[0], r.position + Vector2(21, 20), 32); var gr := 17; while gr > 12 and Stil.breite(q[1], gr, "fett") > 190: gr -= 1
		Stil.zeile(ci, r.position + Vector2(42, 26), q[1], gr, q[3], "fett")
	_balken(ci); _naechstes(ci, 1.0); knopf(ci, felder[0], "Saat kopiert" if _kopiert else "Saat kopieren", 22); knopf(ci, felder[1], "Zur Kaue"); knopf(ci, felder[2], "Noch ein Abstieg", 24)
