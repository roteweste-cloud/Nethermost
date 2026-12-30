class_name Figurenwahl
extends Schirm
## Wer faehrt hinab? Alle vier machen Pause auf der Foerderbuehne. Wer angewaehlt ist, tritt aus dem Schatten, daneben steht, wie sie sich spielt.
## Darunter ihre drei Faehigkeiten, jede mit einem Satz. Nach dem Waehlen lassen sie sich anwaehlen, dann liegt die ganze Beispielkarte daneben.
## Los geht es mit der Uebersicht: niemand ist angewaehlt, alle vier sitzen im Licht. Dorthin fuehrt auch jedes Zurueck.
## Erst waehlen, dann bestaetigen. Endet mit {held}, mit {aspekt, probe ...} fuer die Probeschicht eines Gesperrten oder mit "nein".
const FOLGE := ["marthe", "jost", "hedwig", "pirmin"]      # wie in wahl.gdshader
const ORT := {"marthe": Rect2(125, 420, 400, 368), "jost": Rect2(805, 330, 445, 440), "hedwig": Rect2(725, 66, 275, 402), "pirmin": Rect2(110, 16, 606, 402)}
const FARBE := {"marthe": Color("ff7038"), "jost": Color("ffa030"), "hedwig": Color("5f96ff"), "pirmin": Color("ffd23c")}
const SCHILD := {"marthe": Vector2(320, 690), "jost": Vector2(1010, 640), "hedwig": Vector2(890, 462), "pirmin": Vector2(400, 372)}     # hier steht bei einem Gesperrten, was noch fehlt
const MITTE := Rect2(538, 668, 256, 96)          # die Uebersicht, sie ist das fuenfte Feld
const TAFEL := Vector2(470, 652)
var _wer := ""                        # leer = Uebersicht
var _leer := 0.0                      # so lange zeigt die Maus schon auf niemanden
var _fest := false                    # gewaehlt, jetzt fehlt nur noch das Ja
var _geht := false
var _an := PackedFloat32Array([0, 0, 0, 0])
var _da := 0.0
var _seit := 0.0
var _bitte := 0.0                     # klingt ab, nachdem in der Uebersicht jemand auf Waehlen gedrueckt hat
var _nah := 1.0
var _mitte := Vector2(640, 440)
var _blitz := 0.0
var _bild := Sprite2D.new()
var _stoff := ShaderMaterial.new()
var _leben := WahlLeben.new()         # Voegel, Lot, Schal ... im selben Licht wie das Bild
var _karte: Kartenbild                # Beispielkarte zur angewaehlten Faehigkeit
var _zeile := -1
static func neu(st_: Stand) -> Figurenwahl: var b := Figurenwahl.new(); b.st = st_; return b
func _ready() -> void:
	grund("ort/wahl", 0.86); _stoff.shader = load("res://ansicht/wahl.gdshader"); _stoff.set_shader_parameter("maske", Stil.bild("ort/wahl_maske")); _lichte("schein", Stil.bild("ort/wahl_schein"))
	_lichte("farbe", PackedVector3Array(FOLGE.map(func(h: String) -> Vector3: var f: Color = FARBE[h]; return Vector3(f.r, f.g, f.b)))); var f := FOLGE.map(func(h: String) -> float: return 1.0 if _frei(h) else 0.0); _lichte("frei", Vector4(f[0], f[1], f[2], f[3])); _leben.frei = FOLGE.map(_frei); _leben.ruhig = not st.opt.ruettel; _stoff.set_shader_parameter("regung", 0.0 if _leben.ruhig else 1.0)
	_bild.texture = Stil.bild("ort/wahl"); _bild.centered = false; _bild.material = _stoff; _bild.add_child(_leben); super(); add_child(_bild); move_child(_bild, 1); waehle("h_")
## Ein Wert des Lichts fuer das Bild und alles, was sich darauf bewegt
func _lichte(n: String, w: Variant) -> void: _stoff.set_shader_parameter(n, w); _leben.licht(n, w)
func _frei(h: String) -> bool: return h in st.fort.figuren()
func _baue() -> void:
	grund("ort/wahl", 0.86); if ob < -1.0: _grund.modulate = Color(0.03, 0.045, 0.06)      # im hohen Fenster saehe man sonst oben alle Koepfe doppelt
	_stoff.set_shader_parameter("rand", Vector2(0.05 if li < -1.0 else 0.0, 0.06 if ob < -1.0 else 0.0)); if not _fest:
		feld("h_", MITTE, func() -> void: _bitte = 1.0)
		for h: String in ["pirmin", "hedwig", "marthe", "jost"]: feld("h_" + h, ORT[h], _nimm.bind(h))
	else:
		for i in 3: feld("a%d" % i, _zeilenfeld(i), _zeige_karte.bind(i))
		var x := _tafel().position.x; feld("los", Rect2(x, 704, 290, 64), _los); feld("anders", Rect2(x + 304, 704, 166, 64), _zurueck)
	_zeige_karte(-1)
func _tafel() -> Rect2: return Rect2(Vector2(40 + li * 0.5 if _wer in ["hedwig", "jost"] else 1240 - TAFEL.x - li * 0.5, 38), TAFEL)
func _zeilenfeld(i: int) -> Rect2: var r := _tafel(); return Rect2(r.position.x + 12, r.end.y - 246 + i * 73.0, r.size.x - 24, 70)
func _zeige(h: String) -> void:
	_wer = h; _seit = 0.0; _da = 0.0; _zeige_karte(-1); if h == "": Stil.wer = ""; return
	Stil.wer = h; _leben.reagiere(h); Klang.spiele("karte", 0.92 + 0.05 * FOLGE.find(h), -4.0)
## Neben der Tafel, zur Bildmitte hin
func _kartenort() -> Vector2: var r := _tafel(); return Vector2(r.end.x + 132.0 if r.position.x < 400.0 else r.position.x - 132.0, 520)
func _zeige_karte(i: int) -> void:
	if i == _zeile and (i < 0) == (_karte == null): return
	_zeile = i; if _karte: _karte.queue_free(); _karte = null
	if i < 0: return
	_karte = Kartenbild.neu({"id": Helden.VORSTELLUNG[_wer].zeig[i], "plus": false}); _karte.z_index = 62; _karte.modulate = Color(1, 1, 1, 0); add_child(_karte); _karte.setze(_kartenort(), 0.0, 1.12); Klang.spiele("karte", 1.1, -8.0)
func _nimm(h: String) -> void:
	if h != _wer: _zeige(h)
	_fest = true; baue(); waehle("los"); Klang.spiele("kiste" if _frei(h) else "nein", 1.2, -8.0)
func _zurueck() -> void:
	if _geht: return
	if _fest: _fest = false; baue(); waehle("h_"); Klang.spiele("tick")
	elif _wer != "" and not Eingabe.maus: waehle("h_"); Klang.spiele("tick")
	else: Stil.wer = ""; ende("nein")
func _los() -> void:
	if _geht: return
	_geht = true; _blitz = 1.0; Klang.spiele("figur" if _frei(_wer) else "klopfzeichen", 1.0, -6.0); await warte(0.55); Stil.wer = ""
	ende({"held": _wer} if _frei(_wer) else {"aspekt": Helden.D[_wer].aspekte[0], "tiefendruck": 0, "saat": 0, "tag": 0, "mods": [], "probe": true})
func _blaettere(v: int) -> void:
	if _geht: return
	var l: Array = ([] if _fest else [""]) + Helden.D.keys(); _zeige(l[posmod(l.find(_wer) + v, l.size())]); baue(); waehle("los" if _fest else "h_" + _wer)
func _takt(d: float) -> void:
	_seit += d; _da = minf(_da + d * 4.5, 1.0); _blitz = maxf(_blitz - d * 1.6, 0.0)
	if _ueber != null: return
	if Eingabe.gedrueckt("zieh"): _blaettere(-1)
	elif Eingabe.gedrueckt("ablage"): _blaettere(1)
	_bitte = maxf(_bitte - d * 1.4, 0.0); _leer = _leer + d if Eingabe.maus and not _fest and unter(Eingabe.maus_in(self)) < 0 else 0.0; if _leer > 0.25: waehle("h_")
	if not _fest and zeit > 0.5 and (_wer != "" or not Eingabe.maus or _leer == 0.0) and gewaehlt() != "h_" + _wer: _zeige(gewaehlt().substr(2))
	for i in 4: _an[i] = move_toward(_an[i], 1.0 if FOLGE[i] == _wer else 0.0, d * 4.5)
	_zeige_karte(int(gewaehlt().substr(1)) if _fest and not _geht and gewaehlt() in ["a0", "a1", "a2"] else -1); if _karte: _karte.modulate.a = minf(_karte.modulate.a + d * 7.0, 1.0)
	var w := 1.0 - exp(-5.0 * d); _nah = lerpf(_nah, (1.13 if _geht else 1.08) if _fest else 1.03 if _wer != "" else 1.0, w); _mitte = _mitte.lerp((ORT[_wer] as Rect2).get_center() if _wer != "" else Vector2(640, 440), w)
	_bild.scale = Vector2(1280, 800) / _bild.texture.get_size() * _nah; _bild.position = _mitte * (1.0 - _nah); _lichte("an", Vector4(_an[0], _an[1], _an[2], _an[3])); _lichte("ruhe", maxf(maxf(_an[0], _an[1]), maxf(_an[2], _an[3]))); _lichte("blitz", _blitz * _blitz); _stoff.set_shader_parameter("zeit", _leben._t); var sch := _leben.schub; _stoff.set_shader_parameter("schub", Vector4(sch[0], sch[1], sch[2], sch[3]))
func _ansehen() -> Dictionary: return {} if _karte == null or _geht else {"karten": Helden.VORSTELLUNG[_wer].zeig.map(func(id: String) -> Dictionary: return {"id": id, "plus": false}), "i": _zeile, "ort": _kartenort(), "mass": 1.12}
func _hinweise() -> Array: return [["nein", "Übersicht"], ["zieh", ""], ["ablage", "Blättern"]] if _zeile >= 0 else [["nein", "Zurück"], ["zieh", ""], ["ablage", "Blättern"]] if _wer == "" else [["nein", "Übersicht"], ["zieh", ""], ["ablage", "Blättern"], ["ja", "Wählen" if not _fest else "Hinab" if _frei(_wer) else "Ausprobieren"]]
## Welche Faehrte eine Figur bringt: [Text, Stand, Ziel, Beschriftung]
func _fehlt(h: String) -> Array:
	for id: String in Faehrten.D:
		var f: Dictionary = Faehrten.D[id]; if not Helden.D[h].aspekte[0] in f.gibt.get("aspekte", []): continue
		var n := mini(st.fort.wert(f.was), f.n); return [f.text, n, f.n, Sprache.f("Sohle %d von %d erreicht", [n, f.n]) if f.was == "sohle_hoch" else Sprache.f("%d von %d", [n, f.n])]
	return ["", 0, 1, ""]
func _male(ci: CanvasItem) -> void:
	var weg := 1.0 - _da if _wer != "" else minf(clampf(zeit * 1.5 - 0.3, 0.0, 1.0), _da)
	if weg > 0.0: Stil.zeile(ci, Vector2(666, 716), "Wer fährt hinab?", 50 + roundi(4.0 * sin(_bitte * PI)), Color(Stil.GOLD, weg), "titel", 0, 14); Stil.zeile(ci, Vector2(666, 746), "Such dir jemanden aus." if _bitte > 0.0 else "Noch machen sie Pause.", 21, Color(Stil.BEIN, weg), "kursiv", 0, 7)
	if _wer == "": for h: String in FOLGE: if _frei(h): var p: Vector2 = SCHILD[h]; p = _mitte + (p - _mitte) * _nah; Stil.zeile(ci, p, Helden.D[h].name, 32, Color((FARBE[h] as Color).lightened(0.35), weg), "titel", 0, 10); Stil.zeile(ci, p + Vector2(0, 24), Helden.D[h].beruf, 18, Color(Stil.BEIN, weg), "kursiv", 0, 7)
	for h: String in FOLGE: if not _frei(h) and not (h == _wer and _zeile >= 0): _male_schloss(ci, h)
	if _wer != "": _male_tafel(ci, _da * _da * (3.0 - 2.0 * _da))
	for f in felder:
		if f.id == "los": knopf(ci, f, Sprache.f("%s fährt hinab", Helden.D[_wer].name) if _frei(_wer) else "Probeschicht wagen", 28 if _frei(_wer) else 26)
		elif f.id == "anders": knopf(ci, f, "Andere", 24)
## Was bei einem Gesperrten noch fehlt, steht quer ueber seinem Schatten
func _male_schloss(ci: CanvasItem, h: String) -> void:
	var q := _fehlt(h); var hier := h == _wer; var m: Vector2 = SCHILD[h]; m = _mitte + (m - _mitte) * _nah; var f: Color = FARBE[h]
	if not hier: var q_a := 0.75 if _wer == "" else 0.75 * (1.0 - _da); Stil.zeile(ci, m + Vector2(0, 8), "Noch gesperrt", 23, Color(f.lightened(0.35), q_a), "titel", 0, 8); Stil.zeile(ci, m + Vector2(0, 32), Sprache.ohne_punkt(q[0]), 17, Color(Stil.BEIN, q_a), "kursiv", 0, 6); return
	var a := _da; var r := Rect2(m - Vector2(170, 52), Vector2(340, 104)); Stil.tafel(ci, r, Color(f, a), Color(0.03, 0.05, 0.07, 0.9 * a), 12.0); Stil.zeile(ci, m + Vector2(0, -14), Sprache.ohne_punkt(q[0]), 32, Color(Color("ffe3ae"), a), "titel", 0, 8)
	var b := Rect2(m + Vector2(-140, 0), Vector2(280, 14)); ci.draw_rect(b, Color(0.12, 0.17, 0.2, a)); var t: float = float(q[1]) / float(q[2]) * clampf(_seit * 1.8 - 0.2, 0.0, 1.0); if t > 0.0: ci.draw_rect(Rect2(b.position, Vector2(b.size.x * t, 14)), Color(f, a)); ci.draw_rect(Rect2(b.position, Vector2(b.size.x * t, 5)), Color(1, 1, 1, 0.3 * a))
	for i in range(1, int(q[2])): ci.draw_rect(Rect2(b.position.x + b.size.x * i / q[2] - 1, b.position.y, 2, 14), Color(0.03, 0.05, 0.07, a))
	ci.draw_rect(b, Color(f, 0.7 * a), false, 1.5); Stil.zeile(ci, m + Vector2(0, 38), q[3], 18, Color(Stil.BEIN, a), "fett", 0, 4)
func _male_tafel(ci: CanvasItem, a: float) -> void:
	var d: Dictionary = Helden.D[_wer]; var v: Dictionary = Helden.VORSTELLUNG[_wer]; var frei := _frei(_wer); var f: Color = FARBE[_wer] if frei else (FARBE[_wer] as Color).lerp(Color("8a949c"), 0.6); var r := _tafel(); r.position.y += 14.0 * (1.0 - a); var m := r.get_center().x; var x := r.position.x + 24; var b := r.size.x - 48; var y := r.position.y; var bein := Color(Stil.BEIN if frei else Color("b4bcc0"), a)
	ci.draw_texture_rect(Effekt.weich(), r.grow(70), false, Color(0, 0, 0, 0.7 * a)); Stil.tafel(ci, r, Color(f, a), Color(0.035, 0.06, 0.08, 0.93 * a), 14.0)
	Stil.zeile(ci, Vector2(x, y + 50), d.voll, 46 if Stil.breite(d.voll, 46, "titel") < 330 else 38, Color(Color(d.schrift) if frei else Color("c4ccd0"), a), "titel", -1, 8); Stil.zeile(ci, Vector2(x + 2, y + 76), d.beruf, 20, Color(Stil.MATT, a), "kursiv", -1, 4)
	Stil.zeile(ci, Vector2(r.end.x - 24, y + 40), "Anspruch", 15, Color(Stil.MATT, a), "text", 1); for i in 3: ci.draw_circle(Vector2(r.end.x - 60 + i * 16, y + 58), 5.2, Color(Color("ffb24a") if i < int(d.anspruch) else Color(0.2, 0.24, 0.26), a), true, -1.0, true)
	y += 90; y += Stil.satz(ci, Rect2(x, y, b, 0), v.satz, 19, bein) + 10
	var buehne := Rect2(x, y, b, 122); ci.draw_colored_polygon(Stil.achteck(buehne, 9), Color(0.02, 0.035, 0.05, 0.9 * a)); call("_zeig_" + _wer, ci, buehne, a); if not frei: ci.draw_colored_polygon(Stil.achteck(buehne, 9), Color(0.04, 0.06, 0.08, 0.35 * a))
	y += 152; Stil.zeile(ci, Vector2(x, y), v.kraft[0], 25, Color(Color("ffe3ae") if frei else Color("c4ccd0"), a), "titel"); y += 8; Stil.satz(ci, Rect2(x, y, b, 0), v.kraft[1], 16, bein)
	for i in 3:
		var ad: String = d.adern[i]; var q := _zeilenfeld(i); q.position.y += r.position.y - _tafel().position.y; var an := i == _zeile; var fa: Color = Stil.ADER[ad] if frei else (Stil.ADER[ad] as Color).lerp(Color("8a949c"), 0.55); ci.draw_colored_polygon(Stil.achteck(q, 8), Color(fa.darkened(0.72), (0.95 if an else 0.55) * a)); if an: ci.draw_rect(Rect2(q.position.x, q.position.y + 9, 3, q.size.y - 18), Color(fa, a))
		_kaertchen(ci, v.zeig[i], q.position + Vector2(35, 35), 41, fa, a * (1.0 if frei else 0.6)); Stil.zeile(ci, q.position + Vector2(70, 22), Stil.ADERNAME[ad], 21, Color(fa, a), "titel"); Stil.satz(ci, Rect2(q.position + Vector2(70, 25), Vector2(q.size.x - 78, 0)), Helden.ADERSATZ[ad], 15, bein)
	if _karte: Erklaerung.neben(ci, _karte.karte, _kartenort(), 1.12, INF if r.position.x < 400.0 else r.position.x - 200.0)
	var hoch := st.fort.wert("sohle_%s_hoch" % _wer); Stil.zeile(ci, Vector2(m, r.end.y - 11), "Noch nicht mit dir gefahren" if not frei else Sprache.f("Rang %d, war noch nicht unten", st.fort.rang(_wer)) if hoch == 0 else Sprache.f("Rang %d, tiefste Sohle %d", [st.fort.rang(_wer), hoch]), 16, Color(Color("ffd98a") if frei else Stil.MATT, a), "fett", 0)

# --- Vier kleine Vorfuehrungen: eine Runde dauert RUNDE Sekunden ---
const RUNDE := 5.2
static func _weich(t: float, ab: float, dauer: float) -> float: var q := clampf((t - ab) / dauer, 0.0, 1.0); return q * q * (3.0 - 2.0 * q)
func _t() -> float: return fmod(_seit, RUNDE)
static func _figurchen(ci: CanvasItem, id: String, p: Vector2, h: float, f: Color) -> void: var t := Stil.bild("figur/" + id); var g := t.get_size() * h / t.get_height(); ci.draw_texture_rect(t, Rect2(p - Vector2(g.x * 0.5, g.y), g), false, f)
static func _kaertchen(ci: CanvasItem, id: String, p: Vector2, b: float, rand: Color, a: float) -> void:
	var r := Rect2(p - Vector2(b * 0.5, b * 0.68), Vector2(b, b * 1.36)); ci.draw_colored_polygon(Stil.achteck(r.grow(3), 6), Color(rand, a)); var t := Stil.bild("karte/" + id); var g := t.get_size(); var w := g.y / 1.36; ci.draw_texture_rect_region(t, r, Rect2((g.x - w) * 0.5, 0, w, g.y), Color(1, 1, 1, a))
## Risse sammeln, dann bricht alles auf einmal
func _zeig_marthe(ci: CanvasItem, r: Rect2, a: float) -> void:
	var t := _t(); var g := Vector2(r.position.x + r.size.x * 0.68, r.end.y - 8); var bruch := _weich(t, 3.3, 0.12) * (1.0 - _weich(t, 4.7, 0.4)); var n := 0; for i in 3: if t > 0.6 + i * 0.8: n += 3
	var stoss := 0.0; for i in 3: stoss += maxf(0.0, 1.0 - absf(t - 0.65 - i * 0.8) * 7.0)
	kopfbild(ci, "marthe", Rect2(r.position.x + 22 + stoss * 14, r.position.y + 20, 82, 82), Color(1, 1, 1, a)); _figurchen(ci, "igel", g + Vector2((stoss + bruch * sin(t * 70.0)) * 5.0, 0), 104, Color(1.0 + bruch, 1.0 + bruch * 0.4, 1.0, a))
	for i in n: var w := i * 2.39996; var p := g + Vector2(cos(w) * (10 + i * 3.4), -52 + sin(w) * (8 + i * 3.2)); var q := p + Vector2.from_angle(w * 1.7) * (15.0 + bruch * 26.0); ci.draw_polyline(PackedVector2Array([p, p.lerp(q, 0.5) + Vector2(4, -3), q]), Color(Color("ff7a3c").lerp(Color("fff2c0"), bruch), a * (1.0 - _weich(t, 4.2, 0.4))), 2.6 + bruch * 2.0, true)
	if bruch > 0.0: ci.draw_texture_rect(Effekt.weich(), Rect2(g + Vector2(-90, -142), Vector2(180, 180)), false, Color(1.0, 0.55, 0.2, 0.75 * bruch * a)); Stil.zeile(ci, g + Vector2(66, -60 - 16 * _weich(t, 3.3, 1.2)), "−27", 38, Color(Color("ffe08a"), a * bruch), "zahl", 0, 8)
	Stil.zeile(ci, Vector2(r.position.x + 122, r.get_center().y + 7), "Bruch!" if t > 3.3 else Sprache.f("%d Risse", n), 24, Color(Stil.ADER.risse, a), "titel", -1, 5)
## Eine Karte liegt drei Zuege: kalt, glimmt, glueht, weissgluehend
func _zeig_jost(ci: CanvasItem, r: Rect2, a: float) -> void:
	var t := _t(); var s := mini(int(t / 1.05), 3); var f: Color = [Color("56636c"), Color("c85a24"), Color("ff9a2c"), Color("fff0c0")][s]; var puls := maxf(0.0, 1.0 - fmod(t, 1.05) * 3.0) if s > 0 and t < 4.2 else 0.0; var schlag := _weich(t, 4.2, 0.25); var p := Vector2(r.position.x + 252, r.get_center().y) + Vector2(96 * schlag, 0); var weg := a * (1.0 - _weich(t, 4.4, 0.3))
	kopfbild(ci, "jost", Rect2(r.position.x + 22, r.position.y + 20, 82, 82), Color(1, 1, 1, a)); if s > 0: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(70, 80) * (1.0 + puls * 0.3), Vector2(140, 160) * (1.0 + puls * 0.3)), false, Color(f, weg * (0.2 + s * 0.2)))
	_kaertchen(ci, "schuerhaken", p, 62 + puls * 5, f, weg); Stil.zeile(ci, Vector2(r.position.x + 116, r.get_center().y + 8), Glut.STUFENNAME[s], 19, Color(f.lightened(0.15), a), "titel", -1, 5)
	Stil.zeile(ci, Vector2(r.end.x - 62, r.get_center().y + 12 - schlag * 6), str([7, 9, 12, 16][s]), roundi(36 + puls * 12 + schlag * 14), Color(f.lightened(0.2), a), "zahl", 0, 7); Stil.zeile(ci, Vector2(r.end.x - 62, r.end.y - 14), "Schaden", 14, Color(Stil.MATT, a), "text", 0)
## Zahlen legen, bis das Soll genau aufgeht
func _zeig_hedwig(ci: CanvasItem, r: Rect2, a: float) -> void:
	var t := _t(); var y := r.get_center().y; var da := _weich(t, 2.6, 0.2) * (1.0 - _weich(t, 4.8, 0.3)); kopfbild(ci, "hedwig", Rect2(r.position.x + 22, r.position.y + 20, 82, 82), Color(1, 1, 1, a)); var s := (5 if t > 1.1 else 0) + (7 if t > 2.6 else 0); var c := Vector2(r.end.x - 74, y - 6)
	for i in 2: var w := _weich(t, 0.4 + i * 1.5, 0.7); var p := Vector2(r.position.x + 154 + i * 78, y + 80 - 80 * w); _kaertchen(ci, ["krumme_sieben", "passstueck"][1 - i], p, 58, Color("7fb2ff").lerp(Color("ffe08a"), da), a * w); ci.draw_circle(p + Vector2(-24, -34), 13, Color(Color("16263c"), a * w), true, -1.0, true); Stil.zeile(ci, p + Vector2(-24, -27), ["5", "7"][i], 20, Color(Color("ffe3ae"), a * w), "zahl", 0)
	ci.draw_arc(c, 36, 0, TAU, 48, Color(0.2, 0.28, 0.38, a), 7, true); if s > 0: ci.draw_arc(c, 36, -PI * 0.5, -PI * 0.5 + TAU * s / 12.0, 48, Color(Color("7fb2ff").lerp(Color("ffe08a"), da), a), 7, true)
	if da > 0.0: ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(80, 80), Vector2(160, 160)), false, Color(1.0, 0.85, 0.4, 0.55 * da * a))
	Stil.zeile(ci, c + Vector2(0, 9), "%d/12" % s, 23, Color(Stil.BEIN, a), "zahl", 0, 5); Stil.zeile(ci, Vector2(c.x, r.end.y - 9), "Genau: doppelt!" if da > 0.0 else "Soll", 15, Color(Color("ffe08a") if da > 0.0 else Stil.MATT, a), "fett", 0, 4)
## Lotte huepft: bei ihm bewacht sie, beim Gegner pickt sie, auf der Karte singt sie, im Kaefig waechst sie
func _zeig_pirmin(ci: CanvasItem, r: Rect2, a: float) -> void:
	var t := fmod(_seit, 6.4); var i := int(t / 1.6); var q := t - i * 1.6; var o := func(n: int) -> Vector2: return Vector2(r.position.x + 58 + n * 102.0, r.end.y - 34)
	kopfbild(ci, "pirmin", Rect2(o.call(0) - Vector2(32, 56), Vector2(64, 64)), Color(1, 1, 1, a)); _figurchen(ci, "igel", o.call(1) + Vector2(maxf(0.0, 1.0 - absf(q - 0.5) * 6.0) * 6.0 if i == 1 else 0.0, 10), 70, Color(1, 1, 1, a)); _kaertchen(ci, "stockhieb", o.call(2) + Vector2(0, -22), 48, Color("ffd84a") if i == 2 else Color("56636c"), a); Stil.symbol(ci, "ding/kaefig_auf", o.call(3) + Vector2(0, -22), 72, Color(1, 1, 1, a))
	var w := _weich(q, 1.15, 0.45); var p: Vector2 = o.call(i).lerp(o.call((i + 1) % 4), w); var fliegt := w > 0.0 and w < 1.0; var h := sin(w * PI) * (24.0 if i < 3 else 34.0); var haltung := ("auf" if fmod(_seit * 9.0, 2.0) < 1.0 else "ab") if fliegt else "sitz"; var g := 46.0
	Stil.symbol(ci, "vogel/0_" + haltung, p + Vector2(16, -58 - h + (absf(sin(q * 12.0)) * 4.0 if not fliegt else 0.0)), g, Color(1, 1, 1, a))
	for n in 4: Stil.zeile(ci, o.call(n) + Vector2(0, 25), ["bewacht", "pickt", "stärkt", "wächst"][n], 16, Color(Color("ffd84a") if n == i and not fliegt else Stil.MATT, a), "fett", 0, 4)
