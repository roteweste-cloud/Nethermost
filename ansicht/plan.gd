class_name Planbild
extends Schirm
## Der Grubenplan: 14 Etagen im Querschnitt des Bergs, ganz unten der Waechter. Man waehlt immer nur den naechsten Knoten.
const ART := {
	"kampf": ["Kampf", "Gegner im Weg. Danach Lohn und eine von drei Karten."], "brennend": ["Brennender Brocken", ""], "brocken": ["Brocken", "Viel gefährlicher als ein Kampf, unter halbem Leben wird er wütend. Dafür Erz, viel Lohn und ein Relikt."],
	"fund": ["Fund", "Etwas, das hier nicht hingehört. Es lässt dir die Wahl."], "troedler": ["Trödler Krummholz", "Karten, Relikte und Tränke gegen Lohn. Er nimmt dir auch eine Karte ab."],
	"fuellort": ["Nachtlager", "Rasten oder eine Karte schärfen."], "schrein": ["Schrein der Tiefe", "Verdoppeln, opfern oder einen Fluch auf dich nehmen. Er verlangt immer etwas Großes."], "truhe": ["Truhe", "Ein Relikt, ganz umsonst."], "waechter": ["Der Wächter der Sohle", "Wer hier vorbei will, muss durch ihn. Danach entscheidest du: auffahren oder tiefer."],
	"dunkel": ["Unbeleuchtete Strecke", "Erst aus der Nähe erkennst du, was dort wartet. Dafür gibt es dort mehr zu holen."],
}
const DUNKEL := {"kampf": "Unbeleuchtet: die Hälfte mehr Lohn und eine Karte mehr zur Wahl.", "brocken": "Unbeleuchtet: die Hälfte mehr Lohn und eine Karte mehr zur Wahl.", "fund": "Unbeleuchtet: 15 Lohn liegen am Weg.", "troedler": "Unbeleuchtet: alles 20 % billiger.", "fuellort": "Unbeleuchtet: Die Rast heilt die Hälfte mehr."}
const ZEILE := 90.0
const OBEN := 290.0
const LEGENDE := ["kampf", "brocken", "brennend", "fund", "troedler", "fuellort", "schrein", "truhe", "dunkel"]
var _filter := ""                    # diese Art leuchtet auf dem ganzen Plan
var _zeigt := []                     # Knoten unter der Maus: [Etage, Spalte]
var _licht := {}                     # Knoten auf Wegen durch den gezeigten: "etage_spalte" -> true
var _licht_fuer := []
var _roll := 0.0
var _ziel := 0.0
var _frei := 0.0                     # so lange bleibt die Ansicht, wohin man sie geschoben hat
var _hoehe := 1707.0
var _geht := -1                      # Spalte, zu der die Figur gerade unterwegs ist
var _weg := 0.0
var _plan: Array[Dictionary]
var _ton := Color(0.70, 0.72, 0.78)      # Farbe des Gebiets
static func neu(st_: Stand) -> Planbild: var p := Planbild.new(); p.st = st_; p.kopf = true; return p
func _ready() -> void:
	_plan = st.lauf.plan; if st.lauf.zone != Zonen.LISTE[0]: var q := Color(Zonen.D[st.lauf.zone].ton as String); _ton = Color.from_hsv(q.h, q.s * 0.62, 0.92)
	super(); var l := st.lauf; _ziel = _rollziel(); _roll = _ziel
	if l.etage < 0: Klang.spiele("sohle", maxf(1.06 - 0.03 * l.sohle, 0.8)); _roll = _hoehe - 800.0; zeit = -0.9 if tempo < 30.0 else 0.0      # neue Sohle: erst einmal ganz hinuntersehen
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
	if _ueber == null and not gesperrt and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in LEGENDE.size(): if _legende_feld(i).has_point(Eingabe.maus_in(self)): _filter = "" if _filter == LEGENDE[i] else LEGENDE[i]; Klang.spiele("tick"); get_viewport().set_input_as_handled(); return
	if _ueber == null and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _frei = 3.0; _ziel = clampf(_ziel + (110.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -110.0), 0.0, _hoehe - 800.0 + ob); return
	if _ueber == null and e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: _frei = 3.0; _ziel = clampf(_ziel - e.relative.y, 0.0, _hoehe - 800.0 + ob); _roll = _ziel; return
	super(e)
func _hinweise() -> Array: return [["behalten", "Suchen" if _filter == "" else Sprache.f("Suche: %s", _legendenname(_filter))], ["ja", "Hingehen"]]
static func _legendenname(a: String) -> String: return {"brennend": "Brennend", "troedler": "Trödler", "dunkel": "Ohne Licht", "schrein": "Schrein"}.get(a, ART[a][0])
static func _legendenbild(a: String) -> String: return "zeichen/brennend" if a == "brennend" else "weg/" + a
## Alle Knoten, die von (e, s) aus noch kommen koennen, und alle, ueber die man von hier aus dorthin kommt
func _beleuchte(q: Array) -> void:
	if q == _licht_fuer: return
	_licht_fuer = q; _licht.clear(); if q.is_empty(): return
	var l := st.lauf; var e: int = q[0]; var reihe_: Array = [q[1]]
	while e < Weg.ETAGEN and not reihe_.is_empty():
		var n := []
		for s: int in reihe_:
			_licht["%d_%d" % [e, s]] = true; for t: int in _plan[e][s].nach: if not t in n: n.append(t)
		reihe_ = n; e += 1
	_licht["%d_0" % Weg.ETAGEN] = true; if q[0] <= l.etage: return
	var erreichbar := [{}]; for s: int in l.moeglich(): erreichbar[0][s] = true
	for i in range(l.etage + 1, q[0]):
		var w := {}; for s: int in erreichbar[-1]: for t: int in _plan[i][s].nach: w[t] = true
		erreichbar.append(w)
	if not erreichbar[-1].has(q[1]): _licht.clear(); _licht["%d_%d" % q] = true; return      # dorthin kommt sie nicht mehr
	var ziel := {q[1]: true}
	for i in range(q[0] - 1, l.etage, -1):
		var vor := {}; for s: int in erreichbar[i - l.etage - 1]: if _plan[i][s].nach.any(func(t: int) -> bool: return ziel.has(t)): vor[s] = true; _licht["%d_%d" % [i, s]] = true
		ziel = vor
func _unter_maus() -> Array:
	var p := Eingabe.maus_in(self); for e in Weg.ETAGEN: for s: int in _plan[e]: if _b(_ort(e, s)).distance_to(p) < 30.0: return [e, s]
	return [Weg.ETAGEN, 0] if _b(_ort(Weg.ETAGEN, 0)).distance_to(p) < 62.0 else []
func _legende_kasten() -> Rect2:
	var r := Rect2(li + 14, ob + 92, 136, 12 + LEGENDE.size() * 28); if re - li < 1300 and _roll < 150: r.position.y = ob + 150
	return r
func _legende_feld(i: int) -> Rect2: var r := _legende_kasten(); return Rect2(r.position + Vector2(0, 6 + i * 28), Vector2(r.size.x, 28))
func _takt(d: float) -> void:
	if _ueber == null and Eingabe.gedrueckt("behalten"): var fi := LEGENDE.find(_filter) + 1; _filter = LEGENDE[fi] if fi < LEGENDE.size() else ""; Klang.spiele("tick")
	_zeigt = _unter_maus() if Eingabe.maus and _ueber == null and _geht < 0 else []; var g := gewaehlt()
	_beleuchte(_zeigt if not _zeigt.is_empty() and _zeigt[0] < Weg.ETAGEN else [st.lauf.etage + 1, int(g.substr(1))] if not Eingabe.maus and g != "" and st.lauf.etage + 1 < Weg.ETAGEN else [])
	if zeit < 0.0: _roll = lerpf(_roll, _ziel, 1.0 - exp(-3.2 * d)); return
	_frei = maxf(_frei - d, 0.0); if _frei == 0.0: _ziel = _rollziel()
	_roll = lerpf(_roll, _ziel, 1.0 - exp(-7.0 * d)) if tempo < 30.0 else _ziel; for i in felder.size(): var p := _b(_ort(st.lauf.etage + 1, st.lauf.moeglich()[i])); felder[i].r.position = p - felder[i].r.size * 0.5
func _sieht(e: int, s: int) -> bool: return not _plan[e][s].dunkel or e <= st.lauf.etage or (e == st.lauf.etage + 1 and s in st.lauf.moeglich())
func _male_hinten(ci: CanvasItem) -> void:
	var t := Stil.bild("ort/plan"); ci.draw_rect(Rect2(li, ob, re - li, 800 - ob), Color("1a0f26")); ci.draw_texture_rect(t, Rect2(li, ob - _roll, re - li, _hoehe), false, _ton); PlanLeben.male(ci, Vector2(li, ob - _roll), (re - li) / 1500.0, Vector2(ob, 800), _ton, st.lauf.zone, zeit + 1.0 if st.opt.ruettel else 0.0)
	# Weiter unten wird es dunkler
	if st.lauf.sohle > 1: ci.draw_rect(Rect2(li, ob, re - li, 800 - ob), Color(0.02, 0.03, 0.07, minf(0.05 * st.lauf.sohle, 0.3)))
	var l := st.lauf; var m := l.moeglich()
	for e in range(-1, Weg.ETAGEN):
		var von: Array = [0] if e < 0 else _plan[e].keys()
		for s: int in von:
			var ziele: Array = Weg.einstiege(_plan) if e < 0 else [0] if e == Weg.ETAGEN - 1 else _plan[e][s].nach
			for n: int in ziele:
				var gegangen := e < l.etage and _spur(e) == s and _spur(e + 1) == n; var offen := e == l.etage and (e < 0 or s == l.spalte) and n in m; var a := _b(_ort(e, s)); var b := _b(_ort(e + 1, n)); if b.y < ob - 60 or a.y > 860: continue
				_strecke(ci, a, b, gegangen, offen, offen and gewaehlt() == "k%d" % n, e < l.etage and not gegangen, _licht.size() > 1 and _licht.has("%d_%d" % [e + 1, n]) and (_licht.has("%d_%d" % [e, s]) or (e == l.etage and offen)))
var _spuren := {}
func _spur(e: int) -> int: return st.lauf.spalte if e == st.lauf.etage else int(st.lauf.spur[e]) if e >= 0 and e < st.lauf.spur.size() else 0
func _strecke(ci: CanvasItem, a: Vector2, b: Vector2, gegangen: bool, offen: bool, an: bool, vorbei: bool, hell := false) -> void:
	var q := (b - a).orthogonal().normalized() * (float(hash([roundi(a.x), roundi(b.x)]) % 17) - 8.0); var p := PackedVector2Array(); for i in 11: var t := i / 10.0; p.append(a.lerp(b, t) + q * sin(t * PI))
	ci.draw_polyline(p, Color(0.03, 0.04, 0.07, 0.5 if vorbei else 0.72), 13.0, true); var f := Stil.GOLD if gegangen else Color("ffe2a6") if an else Color("e8d2a0") if offen else Color(0.62, 0.66, 0.68)
	if gegangen: ci.draw_polyline(p, Color(f, 0.9), 3.5, true); return
	if hell: ci.draw_polyline(p, Color(1.0, 0.72, 0.3, 0.30), 9.0, true); f = Color("ffd98a"); offen = true
	var lauf := fposmod(zeit * 0.9, 1.0) if an else 0.0
	for i in 7: var t := (i + 0.5 + lauf) / 7.0; if t > 0.12 and t < 0.88: ci.draw_circle(a.lerp(b, t) + q * sin(t * PI), 3.2 if offen else 2.3, Color(f, 1.0 if offen else 0.28 if vorbei else 0.6))
func _male(ci: CanvasItem) -> void:
	var l := st.lauf; var m := l.moeglich(); var an_p := Vector2.ZERO; var an_k := {}; var maus_da := not _zeigt.is_empty()
	for e in Weg.ETAGEN:
		for s: int in _plan[e]:
			var p := _b(_ort(e, s)); if p.y < ob - 50 or p.y > 850: continue
			var k: Dictionary = _plan[e][s]; var offen := e == l.etage + 1 and s in m; var war := e <= l.etage and _spur(e) == s; var vorbei := e <= l.etage and not war; var an := offen and gewaehlt() == "k%d" % s; var art: String = k.art if _sieht(e, s) else "dunkel"
			_knoten(ci, p, art, offen, an, war, vorbei, k.dunkel and _sieht(e, s) and not war); if (an and not maus_da) or _zeigt == [e, s]: an_p = p; an_k = {"art": art, "dunkel": k.dunkel, "brennt": k.get("brennt", "") if art == "brocken" else ""}
			if k.has("brennt") and art == "brocken" and not vorbei: Stil.symbol(ci, "zeichen/brennend", p + Vector2(20, -20), 30.0 + 3.0 * sin(zeit * 7.0 + p.x))
			if art == "brocken" and not vorbei and not war: ci.draw_circle(p + Vector2(22, 20), 14.0, Color(0.03, 0.05, 0.08, 0.92), true, -1.0, true); Stil.symbol(ci, "weg/sammlung", p + Vector2(22, 20), 23.0)      # hier gibt es sicher ein Relikt
			if (_filter == art or (_filter == "brennend" and art == "brocken" and k.has("brennt"))) and not war and not vorbei: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(70, 70), Vector2(140, 140)), false, Color(1.0, 0.8, 0.3, 0.34 + 0.12 * sin(zeit * 4.0))); ci.draw_arc(p, 36.0, 0, TAU, 40, Color("ffd98a"), 3.0, true)
	var w := _b(_ort(Weg.ETAGEN, 0)); if w.y < 930:
		var an := l.etage == Weg.ETAGEN - 1; ci.draw_texture_rect(Effekt.weich(), Rect2(w - Vector2(130, 130), Vector2(260, 260)), false, Color(1.0, 0.25, 0.12, 0.45 + 0.15 * sin(zeit * 2.2))); Stil.symbol(ci, "weg/waechter", w, 128.0 if an else 116.0); if (an and not maus_da) or _zeigt == [Weg.ETAGEN, 0]: an_p = w; an_k = {"art": "waechter", "dunkel": false}
	var hier := _ort(l.etage, l.spalte); if _geht >= 0: hier = hier.lerp(_ort(l.etage + 1, _geht), _weg)
	var h := _b(hier); var t := Stil.bild("figur/" + l.held()); var g := t.get_size() * 74.0 / t.get_height(); ci.draw_texture_rect(Effekt.weich(), Rect2(h.x - 50, h.y - 70, 100, 100), false, Color(1.0, 0.7, 0.3, 0.5)); ci.draw_texture_rect(t, Rect2(h.x - g.x * 0.47, h.y - g.y + 10.0 - absf(sin(_weg * PI * 4.0)) * 5.0, g.x, g.y), false)
	if l.etage < 0 and _geht < 0: Stil.zeile(ci, _b(Vector2(640, OBEN - 180)), Zonen.D[l.zone].name, 52, Stil.GOLD, "titel", 0, 12); Stil.zeile(ci, _b(Vector2(640, OBEN - 152)), Sprache.f("Sohle %d. %s", [l.sohle, Zonen.D[l.zone].satz]), 21, Stil.BEIN, "kursiv", 0, 7); if l.sohle > maxi(st.fort.wert("sohle_hoch"), 1): Stil.zeile(ci, _b(Vector2(640, OBEN - 124)), "So tief warst du noch nie.", 23, Color(1.0, 0.85, 0.45, 0.8 + 0.2 * sin(zeit * 3.0)), "titel", 0, 7)
	if not an_k.is_empty() and _geht < 0: _tafel(ci, an_p, an_k)
	_legende(ci); _waechter(ci)
func _knoten(ci: CanvasItem, p: Vector2, art: String, offen: bool, an: bool, war: bool, vorbei: bool, licht_aus: bool) -> void:
	var g := 60.0 if an else 52.0 + (sin(zeit * 4.0) * 2.5 if offen else 0.0) if offen else 42.0
	if offen: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(g, g) * 1.15, Vector2(g, g) * 2.3), false, Color(1.0, 0.66, 0.25, 0.75 if an else 0.42 + 0.12 * sin(zeit * 4.0)))
	ci.draw_circle(p, g * 0.60, Color(0.03, 0.05, 0.08, 0.5 if vorbei else 0.86), true, -1.0, true); ci.draw_arc(p, g * 0.60, 0, TAU, 32, Stil.GOLD if war or an else Color("d9c08c") if offen else Color(0.55, 0.6, 0.62, 0.25 if vorbei else 0.6), 2.5 if offen or war else 1.5, true)
	Stil.symbol(ci, "weg/" + art, p, g * 0.94, Color(0.42, 0.46, 0.52, 0.6) if vorbei else Color.WHITE if offen or war else Color(0.86, 0.88, 0.92)); if licht_aus: Stil.symbol(ci, "weg/dunkel", p + Vector2(g, -g) * 0.48, 26)
func _tafel(ci: CanvasItem, p: Vector2, k: Dictionary) -> void:
	var a: Array = ART[k.art]; var brennt: bool = k.get("brennt", "") != ""; var l := [[a[0] if not brennt else ART.brennend[0], a[1], Stil.GOLD, ""]]; if k.dunkel and k.art != "dunkel": l.append(["", DUNKEL.get(k.art, ART.dunkel[1]), Color("c9a8f0"), "weg/dunkel"])
	if brennt: l.append(["Noch schwerer", Kampf.BRENNT[k.brennt] + ".", Color("ff9a86"), "zeichen/brennend"]); l.append(["Dafür mehr Beute", "Doppeltes Erz, ein Trank, und eine deiner Karten wird geschärft.", Color("d79aff"), "weg/erz"])
	if k.art == "waechter": for g: Array in st.lauf.waechter(): l.append([Gegner.D[g[0]].name, Deutung.WAECHTER[g[0]], Color("ff9a86"), ""])
	var x := re - 262.0; var y := clampf(p.y - 34.0, ob + 90.0, 640.0); ci.draw_line(Vector2(p.x + 40.0, p.y), Vector2(x - 6.0, y + 34.0), Color(Stil.GOLD, 0.35), 1.5, true); Kampfbild.tafeln(ci, Vector2(x, y), 250.0, l)
func _legende(ci: CanvasItem) -> void:
	Stil.tafel(ci, _legende_kasten(), Color(0.7, 0.55, 0.3, 0.5), Color(0.04, 0.06, 0.09, 0.78))
	for i in LEGENDE.size():
		var a: String = LEGENDE[i]; var r := _legende_feld(i); var an := _filter == a or (Eingabe.maus and r.has_point(Eingabe.maus_in(self))); if an: ci.draw_rect(r.grow_individual(-3, 0, -3, 0), Color(1.0, 0.75, 0.3, 0.26 if _filter == a else 0.13))
		Stil.symbol(ci, _legendenbild(a), r.position + Vector2(20, 14), 24); Stil.zeile(ci, r.position + Vector2(38, 20), _legendenname(a), 16, Color("ffe3ae") if an else Stil.BEIN)
## Unten links: wer am Ende der Sohle wartet und was gerade gegen sie gilt
func _waechter(ci: CanvasItem) -> void:
	var l := st.lauf; var y := 792.0
	for g: Array in l.waechter():
		var r := Rect2(li + 14, y - 92.0, 372, 84); y -= 90.0; Stil.tafel(ci, r, Color(0.85, 0.4, 0.28, 0.7), Color(0.05, 0.06, 0.09, 0.9)); var t := Stil.bild("figur/" + g[0]); var m := 74.0 / maxf(t.get_width(), t.get_height()); var gr := t.get_size() * m
		ci.draw_texture_rect(Effekt.weich(), Rect2(r.position + Vector2(-6, -8), Vector2(100, 100)), false, Color(1.0, 0.35, 0.18, 0.35)); ci.draw_texture_rect(t, Rect2(r.position + Vector2(44, 42) - gr * 0.5, gr), false)
		Stil.zeile(ci, r.position + Vector2(90, 24), Gegner.D[g[0]].name, 21 if Stil.breite(Gegner.D[g[0]].name, 21, "titel") < 272 else 17, Color("ffb09a"), "titel"); Stil.satz(ci, Rect2(r.position + Vector2(90, 29), Vector2(274, 0)), Deutung.WAECHTER[g[0]], 15, Stil.BEIN)
	var n := {}; for v in l.verwerfungen: n[v] = n.get(v, 0) + 1
	var i := 0; var zeig := ""
	for v: String in n:
		var c := Vector2(li + 32 + i * 36, y - 22.0); i += 1; var an := Eingabe.maus and Eingabe.maus_in(self).distance_to(c) < 17.0; if an: zeig = v
		ci.draw_circle(c, 16.0, Color(0.10, 0.03, 0.04, 0.85), true, -1.0, true); ci.draw_arc(c, 16.0, 0, TAU, 24, Color("ff8a6a") if an else Color(0.6, 0.3, 0.25, 0.8), 1.5, true); Stil.symbol(ci, Deutung.VERWERFUNG[v], c, 25.0); if n[v] > 1: Stil.zeile(ci, c + Vector2(12, 14), "×%d" % n[v], 14, Color.WHITE, "zahl", 0, 4)
	if zeig != "": Kampfbild.tafeln(ci, Vector2(li + 14, 0), 250.0, [[Tiefe.verwerfung(zeig).name, Tiefe.verwerfung(zeig).text, Color("ff9a86"), ""]], y - 44.0)
