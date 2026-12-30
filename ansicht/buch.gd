class_name Buchbild
extends Schirm
## Das Schichtbuch als aufgeschlagenes Buch: links die Zeichnung, rechts der Text in der Handschrift dessen, der die Seite geschrieben hat.
## Am Rand fuenf Register (schichtbuch.gd). Jedes beginnt mit einer Uebersicht aus kleinen Skizzen, fehlende Seiten sind leere Klebestellen.
## Das Gesinde steht im letzten Register: je Wesen ein Portraet und die Kapitel, die schon gehoert wurden (wesen.gd).
## Ein Blatt = {art: teil|seite|wesen, teil, id, n}. Zeichnungen: kunst/buch/<id>.png
static func neu(st_: Stand) -> Buchbild: var b := Buchbild.new(); b.st = st_; return b
const TINTE := Color("3a2a1c")
const ROT := Color("7a2f1c")
const DAUER := 0.42                   # so lange schlaegt eine Seite um
var _blaetter: Array[Dictionary] = []
var _blatt := 0
var _alt := 0                         # von hier wird gerade umgeschlagen
var _um := 1.0                        # 0 bis 1, 1 = liegt
var _v := 1
var _seit := 0.0                      # Sekunden seit dem Aufschlagen
var _neu := false                     # zum ersten Mal offen: Die Seite schreibt sich vor den Augen selbst
var _atem := ShaderMaterial.new()
var _unruhe := 0.0
var _lage := Transform2D.IDENTITY      # Verzerrung des umschlagenden Blatts
func _ready() -> void:
	_blaetter = Buchsatz.blaetter(st.fort); var neu_da := _naechste_neue(); if neu_da >= 0: _blatt = neu_da
	strecke = true; grund("ort/buch", 0.0); super(); _atem.shader = preload("res://ansicht/buch.gdshader"); _grund.material = _atem; _gelesen()
func _da(id: String) -> bool: return not Buchsatz.kapitel(id, st.fort).is_empty() if id.begins_with("g_") else id in st.fort.seiten
## Das Blatt einer Seite. Beim Gesinde das mit dem neuesten Kapitel, wenn es ungelesen ist
func _wo(id: String) -> int:
	var o := -1; for i in _blaetter.size(): if _blaetter[i].id == id and (o < 0 or id in st.fort.ungelesen): o = i
	return o
func _naechste_neue() -> int:
	for id: String in st.fort.ungelesen: var i := _wo(id); if i >= 0: return i
	return -1
func _teilblatt(t: String) -> int:
	for i in _blaetter.size(): if _blaetter[i].art == "teil" and _blaetter[i].teil == t: return i
	return 0
func _gelesen() -> void:
	_seit = 0.0; _neu = _blaetter[_blatt].id in st.fort.ungelesen; if _stimmung(_blaetter[_blatt])[1] >= 2.9: Klang.spiele("klopfzeichen", 0.8, -14.0)
	st.fort.ungelesen.erase(_blaetter[_blatt].id)
func _schlage(i: int) -> void:
	i = clampi(i, 0, _blaetter.size() - 1); if i == _blatt: return
	var von: String = _blaetter[_blatt].id; _alt = _blatt; _v = 1 if i > _blatt else -1; _blatt = i; _um = 0.0; _gelesen(); Klang.spiele("seite"); baue(); if _blaetter[i].art == "teil" and von != "": waehle(von)

# --- Bedienung ---
## Lage im Hintergrundbild (1920 x 1200) auf dem Schirm: Deckel und Kanten wandern in breiten Fenstern nach aussen
func _im_bild(x: float, y: float) -> Vector2: return _grund.position + Vector2(x, y) * _grund.scale
func _reiter(i: int) -> Rect2: return Rect2(_im_bild(1628, 0).x, 122 + i * 74, 152, 58)
func _baue() -> void:
	if _blaetter.is_empty(): return
	var b := _blaetter[_blatt]
	if b.art == "teil":
		var l := Schichtbuch.im_teil(b.teil); for i in l.size(): if _da(l[i]): feld(l[i], _platz(i, l.size()), _schlage_id.bind(l[i]))
	else: feld("vor", Rect2(850, 96, _im_bild(1620, 0).x - 850, 600), _schlage.bind(_blatt + 1), _blatt + 1 < _blaetter.size()); feld("zurueck", Rect2(_im_bild(285, 0).x, 96, 430 - _im_bild(285, 0).x, 600), _schlage.bind(_blatt - 1))
	for i in Schichtbuch.TEILE.size(): var t: String = Schichtbuch.TEILE.keys()[i]; feld("t_" + t, _reiter(i), func() -> void: _schlage(_teilblatt(t)))
func _schlage_id(id: String) -> void: _schlage(_wo(id))
## Auf einer Seite blaettert der Stick, in der Uebersicht waehlt er
func _richtung(v: Vector2) -> void:
	if _blaetter[_blatt].art != "teil" and v.x != 0.0: _schlage(_blatt + int(v.x))
	else: super(v)
## Wie unruhig ein Blatt ist. Beim Gesinde wird es mit den Kapiteln unruhiger
func _stimmung(b: Dictionary) -> Array: return [0.0, 0.4] if b.art == "teil" else [0.8 + b.n * 0.25, 1.1 + b.n * 0.35] if b.art == "wesen" else Schichtbuch.stimmung(b.id)
## Die Uhr des Buchs. Ohne Bildwackeln liegt es still
func _uhr() -> float: return zeit if st.opt.ruettel else 0.0
## Licht der Lampe um 1.0: Es zittert, und ab und zu duckt sich die Flamme. Je unruhiger die Seite, desto oefter
func _flamme() -> float:
	var u := _uhr(); if u <= 0.0: return 1.0
	return 1.0 + (sin(u * 7.3) * 0.35 + sin(u * 11.9 + 1.0) * 0.3 + sin(u * 2.1) * 0.5) * 0.13 - pow(maxf(sin(u * 0.63 + sin(u * 0.21) * 2.0), 0.0), 40.0) * (0.35 + 0.15 * _unruhe) * (0.7 + 0.3 * sin(u * 31.0))
func _takt(d: float) -> void:
	_seit += d * minf(tempo, 30.0); _unruhe = lerpf(_unruhe, _stimmung(_blaetter[_blatt])[1], 1.0 - exp(-2.5 * d)); _atem.set_shader_parameter("zeit", _uhr()); _atem.set_shader_parameter("unruhe", _unruhe); _atem.set_shader_parameter("flamme", _flamme())
	if _um < 1.0: _um = minf(_um + d * minf(tempo, 30.0) / DAUER, 1.0)
	if gesperrt or zeit < 0.12: return
	if Eingabe.gedrueckt("zieh"): _schlage(_blatt - 1)
	elif Eingabe.gedrueckt("ablage"): _schlage(_blatt + 1)
	elif Eingabe.gedrueckt("behalten") and _naechste_neue() >= 0: _schlage(_naechste_neue())
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _schlage(_blatt + (1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)); return
	super(e)
func _zurueck() -> void:
	if _blaetter[_blatt].art != "teil": _schlage(_teilblatt(_blaetter[_blatt].teil))
	else: st.sichere(); ende()
func _hinweise() -> Array:
	var ueber: bool = _blaetter[_blatt].art == "teil"; var o := [["behalten", "Nächste neue"]] if _naechste_neue() >= 0 else []
	return o + [["zieh", ""], ["ablage", "Blättern"], ["nein", "Kaue" if ueber else "Übersicht"]] + ([["ja", "Aufschlagen"]] if ueber else [])

# --- Malen ---
func _male(ci: CanvasItem) -> void:
	_tisch(ci); _male_reiter(ci); var b := _blaetter[_blatt]; var falz := _im_bild(960, 0).x; _lage = Transform2D.IDENTITY; ci.draw_set_transform_matrix(_lage)
	if _um >= 1.0: _seite(ci, b, true); _seite(ci, b, false); _lage = Transform2D.IDENTITY; ci.draw_set_transform_matrix(_lage); _regung(ci); return
	# Unten liegt schon, was das umschlagende Blatt freigibt. Das Blatt selbst klappt erst zum Falz hin zusammen und auf der anderen Seite wieder auf
	var a := _blaetter[_alt]; var vor := _v > 0; _seite(ci, a if vor else b, true); _seite(ci, b if vor else a, false)
	var w := smoothstep(0.0, 1.0, _um) * PI; var erste := w < PI * 0.5; var links := erste != vor; var s := maxf(absf(cos(w)), 0.02); var hub := sin(w) * (0.10 if not links else -0.10)
	var r := Rect2(_im_bild(338, 0).x, 72, falz - _im_bild(338, 0).x, 630) if links else Rect2(falz, 72, _im_bild(1592, 0).x - falz, 630); var liegt := Rect2(r.position + Vector2(-20 if links else 0, 6), r.size + Vector2(20, 0))
	_lage = Transform2D.IDENTITY; ci.draw_set_transform_matrix(_lage); ci.draw_rect(liegt, Color(0.15, 0.08, 0.03, 0.22 * sin(w))); _lage = Transform2D(Vector2(s, -hub * s), Vector2(0, 1), Vector2(falz * (1.0 - s), hub * s * falz)); ci.draw_set_transform_matrix(_lage)
	ci.draw_texture_rect_region(_grund.texture, r, Rect2((r.position - _grund.position) / _grund.scale, r.size / _grund.scale), Color(pow(0.95, 0.08 + 0.24 * _unruhe), pow(0.89, 0.08 + 0.24 * _unruhe), pow(0.78, 0.08 + 0.24 * _unruhe))); _seite(ci, a if erste else b, links); ci.draw_rect(r, Color(0.2, 0.1, 0.04, 0.20 * sin(w))); _lage = Transform2D.IDENTITY; ci.draw_set_transform_matrix(_lage)
func _male_reiter(ci: CanvasItem) -> void:
	var i := 0
	for t: String in Schichtbuch.TEILE:
		var d: Dictionary = Schichtbuch.TEILE[t]; var r := _reiter(i); var hier: bool = _blaetter[_blatt].teil == t; var an := gewaehlt() == "t_" + t; i += 1; r.size.x += 16.0 if hier or an else 0.0
		if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(20, 26, 40, 26), false, Color(1.0, 0.65, 0.3, 0.55))
		var ab := Tinte.reiter(ci, r, t, d.farbe if hier or an else d.farbe.darkened(0.28), i, _uhr(), 0.92 + 0.08 * _flamme()); Stil.symbol(ci, d.bild, r.position + Vector2(33, r.size.y * 0.5) + ab * 0.3, 34.0, Color.WHITE if hier or an else Color(0.8, 0.78, 0.74))
		var dn := Sprache.t(d.name); var h: Dictionary = {"schrift": "hand_eigen"}; var gr := 24 if _druck() else 29; while Buchsatz.schrift(h, _druck()).get_string_size(dn, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > 88.0: gr -= 1
		ci.draw_string_outline(Buchsatz.schrift(h, _druck()), Vector2(r.position.x + 56, r.get_center().y + 9) + ab, dn, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, 5, Color(0.08, 0.04, 0.02, 0.55)); ci.draw_string(Buchsatz.schrift(h, _druck()), Vector2(r.position.x + 56, r.get_center().y + 9) + ab, dn, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color("fff0d2") if hier or an else Color("e2cfa8"))
		var neue := st.fort.ungelesen.filter(func(q: String) -> bool: return Schichtbuch.teil_von(q) == t).size(); if neue > 0: ci.draw_circle(Vector2(r.end.x - 8, r.position.y + 2) + ab, 12, Color("a92a1c"), true, -1.0, true); ci.draw_arc(Vector2(r.end.x - 8, r.position.y + 2) + ab, 9.0, 0, TAU, 20, Color(1, 0.7, 0.55, 0.5), 1.2, true); Stil.zeile(ci, Vector2(r.end.x - 8, r.position.y + 8) + ab, str(neue), 16, Color.WHITE, "zahl", 0)      # Siegellack
## Der Tisch lebt mit: Lichthof der Lampe, Falter, Staub im Licht, Dampf ueber dem Kaffee
func _tisch(ci: CanvasItem) -> void:
	var u := _uhr(); var w := Effekt.weich(); var lampe := _im_bild(75, 95); var hell := _flamme(); for g: float in [150.0, 420.0]: ci.draw_texture_rect(w, Rect2(lampe - Vector2(g, g), Vector2(g, g) * 2.0), false, Color(1.0, 0.62, 0.22, clampf((hell - 0.55) * (0.62 if g < 200.0 else 0.34), 0.0, 0.5)))
	if u <= 0.0: return
	for i in 9: var q := fposmod(u * 0.055 * (0.7 + 0.6 * (Tinte.wuerfel(i, 1.0) + 0.5)) + i * 0.111, 1.0); var p := _im_bild(1850, 200) + Vector2(sin(q * 5.0 + i + u * 0.3) * 16.0 + Tinte.wuerfel(i, 2.0) * 26.0, -q * 150.0); var g := 14.0 + q * 34.0; ci.draw_texture_rect(w, Rect2(p - Vector2(g, g), Vector2(g, g) * 2.0), false, Color(0.95, 0.90, 0.84, sin(q * PI) * 0.15))
	for i in 26: var q := fposmod(u * 0.02 * (0.6 + Tinte.wuerfel(i, 3.0) + 0.5) + i * 0.0385, 1.0); var p := Vector2(li + 560.0 * (Tinte.wuerfel(i, 4.0) + 0.5) + sin(u * 0.4 + i) * 22.0, ob + 460.0 * (1.0 - q)); ci.draw_circle(p, 1.3, Color(1.0, 0.85, 0.55, sin(q * PI) * 0.55 * hell))
	Tinte.falter(ci, lampe + Vector2(46, 34), u)
## Was sich von selbst regt: Die Ecke unten rechts hebt sich ab und zu, und auf unruhigen Seiten wandert etwas unter dem Papier
func _regung(ci: CanvasItem) -> void:
	var u := _uhr(); if u <= 0.0: return
	if _unruhe > 1.7:
		var q := fposmod(u * 0.085, 1.0); var stark := sin(minf(q * 2.0, 1.0) * PI) * minf(_unruhe - 1.7, 1.0); var p := Vector2(lerpf(270, 600, minf(q * 2.0, 1.0)), 400 + sin(q * 21.0 + floorf(u * 0.085) * 2.0) * 150.0); var w := Effekt.weich()
		ci.draw_texture_rect(w, Rect2(p + Vector2(-48, -20), Vector2(110, 70)), false, Color(0.25, 0.13, 0.04, 0.24 * stark)); ci.draw_texture_rect(w, Rect2(p + Vector2(-46, -34), Vector2(84, 50)), false, Color(1.0, 0.97, 0.86, 0.3 * stark))
	if _blatt + 1 < _blaetter.size():
		var e := _im_bild(1588, 1048); var s := 5.0 + 34.0 * pow(maxf(sin(u * 0.55), 0.0), 5.0); var a := e - Vector2(s, 0); var c := e - Vector2(0, s * 1.15); var f := e - Vector2(s * 0.92, s * 1.05)
		ci.draw_colored_polygon(PackedVector2Array([a, e, c]), Color("c9b48a")); ci.draw_colored_polygon(PackedVector2Array([a + Vector2(-3, 2), c + Vector2(-3, 3), f + Vector2(-5, -2)]), Color(0.2, 0.1, 0.03, 0.25)); ci.draw_colored_polygon(PackedVector2Array([a, c, f]), Color("eddfbd"))
## Eine Haelfte eines Blatts
func _seite(ci: CanvasItem, b: Dictionary, links: bool) -> void:
	var m := _stimmung(b); var saat := float(absi((b.id + b.teil + str(b.n)).hash()) % 997) + (0.5 if links else 0.0); var blatt := Buchsatz.LINKS if links else Buchsatz.RECHTS; Tinte.spuren(ci, blatt, saat, m[1])
	if b.art != "teil" and not _druck(): _kleckse(ci, b, blatt, links, m[1], saat)
	match b.art:
		"teil": _uebersicht(ci, b.teil, links)
		"seite":
			var d: Dictionary = Schichtbuch.D[b.id]
			if links:
				var wahn: String = "" if _druck() else Schichtbuch.WAHN.get(b.id, ""); var z := Rect2(238, 122, 380, 500)
				_rand(ci, b.id, d, wahn); _zeichnung(ci, b.id, Rect2(z.get_center() - Vector2(112, 112), Vector2(224, 224)) if wahn == "spirale" else z.grow(-34) if wahn != "" else z); Stil.zeile(ci, Vector2(272, 684), Sprache.f("Seite %d", (Schichtbuch.D.keys().find(b.id) + 1)), 18, Color(TINTE, 0.55), "kursiv"); return
			_text(ci, Buchsatz.RECHTS, d.titel, d.von, Schichtbuch.abschnitte(b.id), 29, Schichtbuch.MARKEN.get(b.id, []))
		"wesen":
			var k := Buchsatz.kapitel(b.id, st.fort); var w := Wesen.daten(b.id.substr(2)); var h: Dictionary = Schichtbuch.HAENDE.eigen
			if links and b.n == 0: _zeichnung(ci, b.id, Rect2(238, 104, 380, 486)); _hand(ci, Vector2(Buchsatz.LINKS.get_center().x, 628), w.name, h, 38, h.farbe, true); _hand(ci, Vector2(Buchsatz.LINKS.get_center().x, 660), w.bei, h, 26, Color(h.farbe, 0.75), true); return
			var i: int = b.n * 2 - (1 if links else 0)
			if i < k.size(): _text(ci, Buchsatz.LINKS if links else Buchsatz.RECHTS, k[i][0], "", [[k[i][1], "eigen", _stimmung(b), false]])
			elif w.rat is Array and k.size() >= Wesen.KAPITEL: _text(ci, Rect2(Buchsatz.RECHTS.position + Vector2(0, 170), Vector2(Buchsatz.RECHTS.size.x, 300)), "", "", [[Sprache.zitat(w.rat[1]), "eigen", [1.0, 1.6], false]], 34)
## Ueberschrift, Verfasser und Text, ab = Abschnitte je Schreiber (Schichtbuch.abschnitte). Die Schrift wird nur so klein wie noetig und nie kleiner als KLEINSTE_HAND
func _text(ci: CanvasItem, r: Rect2, titel: String, von: String, ab: Array, gross := 29, marken := []) -> void:
	titel = Sprache.t(titel); von = Sprache.t(von); marken = marken.map(func(q: Array) -> Array: return [q[0], Sprache.t(q[1])]); var y := r.position.y; var h: Dictionary = Schichtbuch.HAENDE[ab[0][1]]; var f := Buchsatz.schrift(h, _druck()); var saat := float(ab[0][0].length()); var seit := _seit - DAUER * 0.8 if _neu else 1000.0; var ruhig := [0.4, 0.9]
	if titel != "": var tg := Buchsatz.titelgroesse(titel, h, _druck(), r.size.x - 10); _zeile(ci, Vector2(r.position.x, y), titel, f, tg, h.farbe.darkened(0.15), [0.9, 1.4], saat, 1000.0); _strich(ci, Vector2(r.position.x, y + 42), minf(f.get_string_size(titel, HORIZONTAL_ALIGNMENT_LEFT, -1, tg).x + 12, r.size.x), Color(h.farbe, 0.6)); y += 50.0
	if von != "": _zeile(ci, Vector2(r.position.x + 8, y - 2), von, f, Buchsatz.grad(h, _druck(), 21), Color(h.farbe, 0.72), ruhig, saat + 3.0, 1000.0); y += 34.0
	var satz := Buchsatz.setze(ab, _druck(), Vector2(r.size.x, r.end.y - y), gross)
	if not _druck(): Tinte.satz(ci, _lage, Vector2(r.position.x, y), satz[1], ab.map(func(q: Array) -> Array: return [Stil.schrift(Schichtbuch.HAENDE[q[1]].schrift), Schichtbuch.HAENDE[q[1]].farbe, q[2]]), marken, saat, seit, r.size.x); return
	for z: Array in satz[1]: y += z[3]; ci.draw_string(f, Vector2(r.position.x, y - z[3] + z[2] * 0.9), z[0], HORIZONTAL_ALIGNMENT_LEFT, -1, z[2], Schichtbuch.HAENDE[ab[z[1]][1]].farbe)
func _druck() -> bool: return not st.opt.hand
## Eine einzelne Zeile ab der oberen Kante
func _zeile(ci: CanvasItem, p: Vector2, s: String, f: Font, gr: int, farbe: Color, m: Array, saat: float, seit: float) -> void:
	if _druck(): ci.draw_string(f, p + Vector2(0, gr * 0.9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, farbe)
	else: Tinte.satz(ci, _lage, p, [[s, 0, gr, float(gr)]], [[f, farbe, m]], [], saat, seit, 0.0)
func _hand(ci: CanvasItem, p: Vector2, s: String, h: Dictionary, gr: int, f: Color, mittig := false) -> void: s = Sprache.t(s); var t := Buchsatz.schrift(h, _druck()); ci.draw_string(t, p - Vector2(t.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x * 0.5 if mittig else 0.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, f)
## Von Hand gezogener Strich
func _strich(ci: CanvasItem, p: Vector2, b: float, f: Color) -> void:
	var l := PackedVector2Array(); for i in 13: l.append(p + Vector2(b * i / 12.0, sin(i * 1.7 + b) * 1.3 - i * 0.25))
	ci.draw_polyline(l, f, 2.0, true)
## Kleckse in der Tinte des Schreibers. Auf den schlimmsten Seiten laufen sie langsam aus
func _kleckse(ci: CanvasItem, b: Dictionary, r: Rect2, links: bool, m: float, saat: float) -> void:
	var h: Dictionary = Schichtbuch.HAENDE[Schichtbuch.D[b.id].hand if b.art == "seite" else "eigen"]
	for i in int(m * (1.4 if links else 0.8)):
		var p := r.position + r.size * (Vector2(0.03 + 0.94 * float(Tinte.wuerfel(i, saat) > 0.0), 0.5 + Tinte.wuerfel(i, saat + 1.0) * 0.96) if links else Vector2(0.5 + Tinte.wuerfel(i, saat) * 0.8, 0.985 + Tinte.wuerfel(i, saat + 1.0) * 0.04)) + Vector2(Tinte.wuerfel(i, saat + 2.0) * 24.0, 0)
		Tinte.klecks(ci, p, 3.5 + m * 2.6 * (Tinte.wuerfel(i, saat + 3.0) + 0.6), Color(h.farbe, 0.8), saat + i, _uhr(), minf(_seit * 3.0, 60.0) if m > 2.5 and i % 2 == 0 and p.y < 560.0 else 0.0)
## Immer dieselben Worte rund um die Zeichnung, jedes Mal schiefer
func _rand(ci: CanvasItem, id: String, d: Dictionary, wahn: String) -> void:
	if _druck() or not Schichtbuch.RAND.has(id): return
	var h: Dictionary = Schichtbuch.HAENDE[Schichtbuch.RAND[id][2] if Schichtbuch.RAND[id].size() > 2 else d.hand]; var q: Array = Schichtbuch.RAND[id].duplicate(); q[0] = Sprache.t(q[0]); var f := Buchsatz.schrift(h, false); var n := int(q[1]); var auf := clampf((_seit - 1.2) * 0.22, 0.0, 1.0) if _neu else 1.0; var r := Buchsatz.LINKS
	match wahn:
		"spirale": Tinte.spirale(ci, _lage, r.get_center() - Vector2(0, 18), 172.0, 104.0, q[0], f, Color(h.farbe, 0.85), auf); return
		"striche": Tinte.striche(ci, r, Color(h.farbe, 0.6), 7.0, auf); return
		"dicht":
			for i in int(30 * auf):
				var gr := 24 + int(pow(Tinte.wuerfel(i, 41.0) + 0.5, 3.0) * 34.0); var b := f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var steil := Tinte.wuerfel(i, 42.0) > 0.30; var hoechstens := r.size.y * 0.86 if steil else r.size.x * 0.8
				if Sprache.fremd() and b > hoechstens: gr = int(gr * hoechstens / b); b = f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x      # laengere Worte kleiner statt gar nicht
				var w := (PI * 0.5 * (1.0 if i % 2 == 0 else -1.0) if steil else 0.0) + Tinte.wuerfel(i, 43.0) * 0.32; var halb := Vector2(absf(cos(w)) * b + absf(sin(w)) * gr, absf(sin(w)) * b + absf(cos(w)) * gr) * 0.5
				if halb.x * 2.0 > r.size.x: continue
				var c := r.get_center() + (r.size * 0.5 - halb).max(Vector2.ZERO) * Vector2(Tinte.wuerfel(i, 44.0), Tinte.wuerfel(i, 45.0)) * 2.0; ci.draw_set_transform_matrix(_lage * Transform2D(w, c)); ci.draw_string(f, Vector2(-b * 0.5, gr * 0.3), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(h.farbe, 0.35 + 0.55 * i / 30.0))
			ci.draw_set_transform_matrix(_lage); return
	for i in n:
		var gr := 24 + int(Tinte.wuerfel(i, 21.0) * 10.0 + i * 0.8); var b := f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var unten := i % 2 == 0; var y := (598.0 + i * 11.0) if unten else (128.0 + i * 12.0); var p := Vector2(266.0 + maxf(330.0 - b, 0.0) * (Tinte.wuerfel(i, d.titel.length()) + 0.5), y)
		var da := clampf((_seit - 1.6 - i * 0.45) * 2.0, 0.0, 1.0) if _neu else 1.0; ci.draw_set_transform_matrix(_lage * Transform2D(Tinte.wuerfel(i, 23.0) * (0.05 + i * 0.022), p)); ci.draw_string(f, Vector2.ZERO, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(h.farbe, da * (0.5 + 0.4 * i / n)))
	ci.draw_set_transform_matrix(_lage)

# --- Zeichnungen und Uebersicht ---
## Lage der i-ten Skizze. Wenige Seiten stehen gross, viele klein
func _platz(i: int, n: int) -> Rect2:
	var sp := 2 if n <= 16 else 4; var ze := 2 if n <= 8 else 3 if n <= 12 else 4 if n <= 16 else 5; var je := sp * ze; var r := Buchsatz.LINKS if i < je else Buchsatz.RECHTS; var j := i % je; var oben := 60.0; var g := Vector2(r.size.x / sp, (r.size.y - oben) / ze)
	return Rect2(r.position + Vector2(0, oben) + Vector2(j % sp, j / sp) * g, g).grow(-5)
func _uebersicht(ci: CanvasItem, t: String, links: bool) -> void:
	var l := Schichtbuch.im_teil(t); var d: Dictionary = Schichtbuch.TEILE[t]; var da := l.filter(_da).size()
	var hand: Dictionary = Schichtbuch.HAENDE.reuss
	if links: _hand(ci, Vector2(Buchsatz.LINKS.position.x + 4, 142), d.name, hand, 42, ROT); _strich(ci, Vector2(Buchsatz.LINKS.position.x + 4, 152), Buchsatz.LINKS.size.x - 12, Color(ROT, 0.5))
	else:
		var hier := gewaehlt(); var s := Sprache.f("%d von %d Seiten", [da, l.size()])
		if t == "gesinde": s = "" if da > 0 else "Hier steht noch niemand."
		if hier in l: s = Wesen.daten(hier.substr(2)).name if t == "gesinde" else Schichtbuch.D[hier].titel
		_hand(ci, Vector2(Buchsatz.RECHTS.get_center().x, 142), s, hand, 28, TINTE, true)
	for i in l.size():
		var r := _platz(i, l.size()); if (r.position.x < 640) != links: continue
		if not _da(l[i]): _klebestelle(ci, r.grow(-r.size.x * 0.06)); continue
		var an: bool = gewaehlt() == l[i]; if an: ci.draw_texture_rect(Effekt.weich(), r.grow(18), false, Color(0.85, 0.42, 0.12, 0.55))
		_zeichnung(ci, l[i], r.grow(3) if an else r); if l[i] in st.fort.ungelesen: ci.draw_circle(Vector2(r.end.x - 6, r.position.y + 6), 7, Color("c8402c"), true, -1.0, true)
## Vier Fotoecken ohne Bild
func _klebestelle(ci: CanvasItem, r: Rect2) -> void:
	var e := minf(r.size.x, r.size.y) * 0.17; var f := Color(TINTE, 0.20)
	for q: Array in [[r.position, 1, 1], [Vector2(r.end.x, r.position.y), -1, 1], [r.end, -1, -1], [Vector2(r.position.x, r.end.y), 1, -1]]: ci.draw_colored_polygon(PackedVector2Array([q[0], q[0] + Vector2(e * q[1], 0), q[0] + Vector2(0, e * q[2])]), f)
	ci.draw_rect(r, Color(TINTE, 0.05))
## Die Zeichnung einer Seite, leicht schief. Manche sind auf Zettel gemalt und eingeklebt, die uebrigen stehen direkt im Buch
func _zeichnung(ci: CanvasItem, id: String, r: Rect2) -> void:
	var h := absi(id.hash()); var n := "buch/" + id; var fertig_ := Stil.gibt(n); var t := Stil.bild(n if fertig_ else "weg/buch"); var g := t.get_size(); var m := minf(r.size.x / g.x, r.size.y / g.y) * ((0.86 if h % 3 == 0 and not id.begins_with("g_") else 0.97) if fertig_ else 0.45); g *= m
	var kleb := h % 3 == 0 and not id.begins_with("g_"); var dreh := (float(h / 7 % 100) / 100.0 - 0.5) * 0.07
	ci.draw_set_transform_matrix(_lage * Transform2D(dreh, r.get_center()) * Transform2D(0, -r.get_center()))
	var z := Rect2(r.get_center() - g * 0.5, g)
	if kleb or not fertig_:
		var p := z.grow(minf(r.size.x, r.size.y) * (0.03 if fertig_ else 0.16)); ci.draw_rect(Rect2(p.position + Vector2(2, 4), p.size), Color(0.2, 0.1, 0.0, 0.22)); ci.draw_rect(p, Color("fbf4e2")); var b := p.size.x * 0.24; ci.draw_rect(Rect2(p.get_center().x - b * 0.5, p.position.y - b * 0.16, b, b * 0.32), Color(0.86, 0.76, 0.5, 0.75))
	ci.draw_texture_rect(t, z, false, Color.WHITE if fertig_ else Color(0.45, 0.36, 0.28, 0.5))
	ci.draw_set_transform_matrix(_lage)
