class_name Planbild
extends Schirm
## Der Grubenplan: 14 Etagen im Querschnitt des Bergs, ganz unten der Waechter. Man waehlt immer nur den naechsten Knoten.
const ART := {
	"kampf": ["Kampf", "Gegner im Weg. Danach Lohn und eine von drei Karten."], "brocken": ["Brocken", "Ein harter Gegner. Dafür Erz, viel Lohn und ein Relikt."],
	"fund": ["Fund", "Etwas, das hier nicht hingehört. Es lässt dir die Wahl."], "troedler": ["Trödler Krummholz", "Karten, Relikte und Tränke gegen Lohn. Er nimmt dir auch eine Karte ab."],
	"fuellort": ["Füllort", "Rasten oder eine Karte schärfen."], "truhe": ["Truhe", "Ein Relikt, ganz umsonst."], "waechter": ["Der Wächter der Sohle", "Wer hier vorbei will, muss durch ihn. Danach entscheidest du: auffahren oder tiefer."],
	"dunkel": ["Unbeleuchtete Strecke", "Erst aus der Nähe erkennst du, was dort wartet. Dafür gibt es dort mehr zu holen."],
}
const DUNKEL := {"kampf": "Unbeleuchtet: die Hälfte mehr Lohn und eine Karte mehr zur Wahl.", "brocken": "Unbeleuchtet: die Hälfte mehr Lohn und eine Karte mehr zur Wahl.", "fund": "Unbeleuchtet: 15 Lohn liegen am Weg.", "troedler": "Unbeleuchtet: alles 20 % billiger.", "fuellort": "Unbeleuchtet: Die Rast heilt die Hälfte mehr."}
const ZEILE := 90.0
const OBEN := 290.0
var _roll := 0.0
var _ziel := 0.0
var _frei := 0.0                     # so lange bleibt die Ansicht, wohin man sie geschoben hat
var _hoehe := 1707.0
var _geht := -1                      # Spalte, zu der Marthe gerade unterwegs ist
var _weg := 0.0
var _plan: Array[Dictionary]
var _ton := Color(0.70, 0.72, 0.78)      # Farbe des Gebiets
static func neu(st_: Stand) -> Planbild: var p := Planbild.new(); p.st = st_; p.kopf = true; return p
func _ready() -> void:
	_plan = st.lauf.plan; if st.lauf.zone != Zonen.LISTE[0]: var q := Color(Zonen.D[st.lauf.zone].ton as String); _ton = Color.from_hsv(q.h, q.s * 0.62, 0.92)
	super(); var l := st.lauf; _ziel = _rollziel(); _roll = _ziel
	if l.etage < 0: _roll = _hoehe - 800.0; zeit = -0.9 if tempo < 30.0 else 0.0      # neue Sohle: erst einmal ganz hinuntersehen
func _richte_ein() -> void:
	super(); _hoehe = (re - li) / 1500.0 * 2000.0
func _rollziel() -> float: return clampf(_ort(mini(st.lauf.etage + 1, Weg.ETAGEN), 0).y - 330.0, 0.0, _hoehe - 800.0 + ob)
## Platz eines Knotens auf der Karte, ohne Rollen
func _ort(e: int, s: int) -> Vector2:
	if e >= Weg.ETAGEN: return Vector2(640, OBEN + Weg.ETAGEN * ZEILE + 38.0)
	if e < 0: return Vector2(640, OBEN - 84.0)
	var h := hash([st.lauf.saat, st.lauf.sohle, e, s]); return Vector2(640 + (s - 2.5) * 138.0 + (h % 41 - 20), OBEN + e * ZEILE + ((h / 41) % 25 - 12))
func _b(p: Vector2) -> Vector2: return p + Vector2(0, ob - _roll)
func _baue() -> void:
	var l := st.lauf; var m := l.moeglich()
	for s: int in m: var p := _b(_ort(l.etage + 1, s)); var g := 58.0 if l.etage + 1 < Weg.ETAGEN else 96.0; feld("k%d" % s, Rect2(p - Vector2(g, g) * 0.62, Vector2(g, g) * 1.24), _gehe.bind(s))
	if wahl == 0 and zeit <= 0.0 and m.size() > 2: wahl = m.size() / 2
func _gehe(s: int) -> void:
	_geht = s; gesperrt = true; Klang.spiele("schritte"); var t := create_tween(); t.tween_property(self, "_weg", 1.0, 0.42 / minf(tempo, 30.0)).set_trans(Tween.TRANS_SINE); t.tween_callback(func() -> void: fertig.emit(s))
## Links und rechts gehen der Reihe nach durch, hoch und runter schieben nur den Plan
func nachbar(i: int, v: Vector2) -> int: return clampi(i + int(v.x), 0, maxi(felder.size() - 1, 0))
func _richtung(v: Vector2) -> void:
	if v.x != 0.0: super(v)
	else: _frei = 2.2; _ziel = clampf(_ziel + v.y * 150.0, 0.0, _hoehe - 800.0 + ob)
func _unhandled_input(e: InputEvent) -> void:
	if _ueber == null and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _frei = 3.0; _ziel = clampf(_ziel + (110.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -110.0), 0.0, _hoehe - 800.0 + ob); return
	if _ueber == null and e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: _frei = 3.0; _ziel = clampf(_ziel - e.relative.y, 0.0, _hoehe - 800.0 + ob); _roll = _ziel; return
	super(e)
func _hinweise() -> Array: return [["ja", "Hingehen"]]
func _takt(d: float) -> void:
	if zeit < 0.0: _roll = lerpf(_roll, _ziel, 1.0 - exp(-3.2 * d)); return
	_frei = maxf(_frei - d, 0.0); if _frei == 0.0: _ziel = _rollziel()
	_roll = lerpf(_roll, _ziel, 1.0 - exp(-7.0 * d)) if tempo < 30.0 else _ziel; for i in felder.size(): var p := _b(_ort(st.lauf.etage + 1, st.lauf.moeglich()[i])); felder[i].r.position = p - felder[i].r.size * 0.5
func _sieht(e: int, s: int) -> bool: return not _plan[e][s].dunkel or e <= st.lauf.etage or (e == st.lauf.etage + 1 and s in st.lauf.moeglich())
func _male_hinten(ci: CanvasItem) -> void:
	var t := Stil.bild("ort/plan"); ci.draw_rect(Rect2(li, ob, re - li, 800 - ob), Color("1a0f26")); ci.draw_texture_rect(t, Rect2(li, ob - _roll, re - li, _hoehe), false, _ton)
	# Weiter unten wird es dunkler
	if st.lauf.sohle > 1: ci.draw_rect(Rect2(li, ob, re - li, 800 - ob), Color(0.02, 0.03, 0.07, minf(0.05 * st.lauf.sohle, 0.3)))
	var l := st.lauf; var m := l.moeglich()
	for e in range(-1, Weg.ETAGEN):
		var von: Array = [0] if e < 0 else _plan[e].keys()
		for s: int in von:
			var ziele: Array = Weg.einstiege(_plan) if e < 0 else [0] if e == Weg.ETAGEN - 1 else _plan[e][s].nach
			for n: int in ziele:
				var gegangen := e < l.etage and _spur(e) == s and _spur(e + 1) == n; var offen := e == l.etage and (e < 0 or s == l.spalte) and n in m; var a := _b(_ort(e, s)); var b := _b(_ort(e + 1, n)); if b.y < ob - 60 or a.y > 860: continue
				_strecke(ci, a, b, gegangen, offen, offen and gewaehlt() == "k%d" % n, e < l.etage and not gegangen)
var _spuren := {}
func _spur(e: int) -> int: return st.lauf.spalte if e == st.lauf.etage else int(st.lauf.spur[e]) if e >= 0 and e < st.lauf.spur.size() else 0
func _strecke(ci: CanvasItem, a: Vector2, b: Vector2, gegangen: bool, offen: bool, an: bool, vorbei: bool) -> void:
	var q := (b - a).orthogonal().normalized() * (float(hash([roundi(a.x), roundi(b.x)]) % 17) - 8.0); var p := PackedVector2Array(); for i in 11: var t := i / 10.0; p.append(a.lerp(b, t) + q * sin(t * PI))
	ci.draw_polyline(p, Color(0.03, 0.04, 0.07, 0.5 if vorbei else 0.72), 13.0, true); var f := Stil.GOLD if gegangen else Color("ffe2a6") if an else Color("e8d2a0") if offen else Color(0.62, 0.66, 0.68)
	if gegangen: ci.draw_polyline(p, Color(f, 0.9), 3.5, true); return
	var lauf := fposmod(zeit * 0.9, 1.0) if an else 0.0
	for i in 7: var t := (i + 0.5 + lauf) / 7.0; if t > 0.12 and t < 0.88: ci.draw_circle(a.lerp(b, t) + q * sin(t * PI), 3.2 if offen else 2.3, Color(f, 1.0 if offen else 0.28 if vorbei else 0.6))
func _male(ci: CanvasItem) -> void:
	var l := st.lauf; var m := l.moeglich(); var an_p := Vector2.ZERO; var an_k := {}
	for e in Weg.ETAGEN:
		for s: int in _plan[e]:
			var p := _b(_ort(e, s)); if p.y < ob - 50 or p.y > 850: continue
			var k: Dictionary = _plan[e][s]; var offen := e == l.etage + 1 and s in m; var war := e <= l.etage and _spur(e) == s; var vorbei := e <= l.etage and not war; var an := offen and gewaehlt() == "k%d" % s; var art: String = k.art if _sieht(e, s) else "dunkel"
			_knoten(ci, p, art, offen, an, war, vorbei, k.dunkel and _sieht(e, s) and not war); if an: an_p = p; an_k = {"art": art, "dunkel": k.dunkel}
	var w := _b(_ort(Weg.ETAGEN, 0)); if w.y < 930:
		var an := l.etage == Weg.ETAGEN - 1; ci.draw_texture_rect(Effekt.weich(), Rect2(w - Vector2(130, 130), Vector2(260, 260)), false, Color(1.0, 0.25, 0.12, 0.45 + 0.15 * sin(zeit * 2.2))); Stil.symbol(ci, "weg/waechter", w, 128.0 if an else 116.0); if an: an_p = w; an_k = {"art": "waechter", "dunkel": false}
	var hier := _ort(l.etage, l.spalte); if _geht >= 0: hier = hier.lerp(_ort(l.etage + 1, _geht), _weg)
	var h := _b(hier); var t := Stil.bild("figur/marthe"); var g := t.get_size() * 74.0 / t.get_height(); ci.draw_texture_rect(Effekt.weich(), Rect2(h.x - 50, h.y - 70, 100, 100), false, Color(1.0, 0.7, 0.3, 0.5)); ci.draw_texture_rect(t, Rect2(h.x - g.x * 0.47, h.y - g.y + 10.0 - absf(sin(_weg * PI * 4.0)) * 5.0, g.x, g.y), false)
	if l.etage < 0 and _geht < 0: Stil.zeile(ci, _b(Vector2(640, OBEN - 180)), Zonen.D[l.zone].name, 52, Stil.GOLD, "titel", 0, 12); Stil.zeile(ci, _b(Vector2(640, OBEN - 152)), "Sohle %d. %s" % [l.sohle, Zonen.D[l.zone].satz], 21, Stil.BEIN, "kursiv", 0, 7)
	if not an_k.is_empty() and _geht < 0: _tafel(ci, an_p, an_k)
	_legende(ci)
func _knoten(ci: CanvasItem, p: Vector2, art: String, offen: bool, an: bool, war: bool, vorbei: bool, licht_aus: bool) -> void:
	var g := 60.0 if an else 52.0 + (sin(zeit * 4.0) * 2.5 if offen else 0.0) if offen else 42.0
	if offen: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(g, g) * 1.15, Vector2(g, g) * 2.3), false, Color(1.0, 0.66, 0.25, 0.75 if an else 0.42 + 0.12 * sin(zeit * 4.0)))
	ci.draw_circle(p, g * 0.60, Color(0.03, 0.05, 0.08, 0.5 if vorbei else 0.86), true, -1.0, true); ci.draw_arc(p, g * 0.60, 0, TAU, 32, Stil.GOLD if war or an else Color("d9c08c") if offen else Color(0.55, 0.6, 0.62, 0.25 if vorbei else 0.6), 2.5 if offen or war else 1.5, true)
	Stil.symbol(ci, "weg/" + art, p, g * 0.94, Color(0.42, 0.46, 0.52, 0.6) if vorbei else Color.WHITE if offen or war else Color(0.86, 0.88, 0.92)); if licht_aus: Stil.symbol(ci, "weg/dunkel", p + Vector2(g, -g) * 0.48, 26)
func _tafel(ci: CanvasItem, p: Vector2, k: Dictionary) -> void:
	var a: Array = ART[k.art]; var l := [[a[0], a[1], Stil.GOLD, ""]]; if k.dunkel and k.art != "dunkel": l.append(["", DUNKEL.get(k.art, ART.dunkel[1]), Color("c9a8f0"), "weg/dunkel"])
	var x := re - 262.0; var y := clampf(p.y - 34.0, ob + 90.0, 640.0); ci.draw_line(Vector2(p.x + 40.0, p.y), Vector2(x - 6.0, y + 34.0), Color(Stil.GOLD, 0.35), 1.5, true); Kampfbild.tafeln(ci, Vector2(x, y), 250.0, l)
func _legende(ci: CanvasItem) -> void:
	var r := Rect2(li + 14, ob + 92, 128, 208); if re - li < 1300 and _roll < 150: r.position.y = ob + 150
	Stil.tafel(ci, r, Color(0.7, 0.55, 0.3, 0.5), Color(0.04, 0.06, 0.09, 0.78)); var i := 0
	for a: String in ["kampf", "brocken", "fund", "troedler", "fuellort", "truhe", "dunkel"]: Stil.symbol(ci, "weg/" + a, r.position + Vector2(20, 20 + i * 28), 24); Stil.zeile(ci, r.position + Vector2(38, 26 + i * 28), {"troedler": "Trödler", "dunkel": "Ohne Licht"}.get(a, ART[a][0]), 16, Stil.BEIN); i += 1
