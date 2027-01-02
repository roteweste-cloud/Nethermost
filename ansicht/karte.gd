class_name Kartenbild
extends Node2D
## Eine Spielkarte als Emaille-Marke. Mittelpunkt ist der Ursprung, Aufteilung in Einheiten von 156 x 218 (siehe tools/bilder/rahmen.py).
## masse = Groesse, in der gezeichnet wird. So bleibt auch die vergroesserte Karte gestochen scharf.
const G := Vector2(156, 218)
const BILDFELD := Rect2(8.7, 39.2, 138.6, 95.6)
const TEXTFELD := Rect2(13, 140.5, 130, 67.5)
const TEXTFELD_L := Rect2(12, 153, 132, 55)      # legendaer: Der Name steht unter der Figur, darunter der Text
const WEIT := Rect2(-26, -26, 208, 270)          # so gross sind die Lagen der legendaeren Karten, Bruchstuecke und Figur ragen ueber den Rand
const ZEICHEN := Vector2(20.5, 122)              # wo das Zeichen der Kartenart liegt, auch in der aufgefaecherten Hand zu sehen
var karte := {}
var masse := 1.0:
	set(v): if not is_equal_approx(v, masse): masse = v; queue_redraw()
var spielbar := true:
	set(v): if v != spielbar: spielbar = v; queue_redraw()
var schein := 0.0:                    # Leuchten rundherum, 0 bis 1
	set(v): if absf(v - schein) > 0.01 or (v == 0.0 and schein != 0.0): schein = v; queue_redraw()
var scheinfarbe := Stil.GOLD
var live := {}:                       # Werte, die im Kampf gerade anders wirken als aufgedruckt (Kampf.live)
	set(v): if v != live: live = v; queue_redraw()
var licht := -99:                     # was sie gerade kostet, wenn es vom Aufdruck abweicht
	set(v): if v != licht: licht = v; queue_redraw()
var landet := false:                  # Hedwig: Mit ihr ginge das Soll genau auf
	set(v): if v != landet: landet = v; queue_redraw()
var passts := 0:                      # Hedwig Hover-Hilfe: 2 = direkter Partner (Gold), 1 = 3+-Kombi (Blau-Silber)
	set(v): if v != passts: passts = v; queue_redraw()
var vergleich := false                # geschaerfte Karte: Aenderungen gruen
var _glanz: Sprite2D                  # Lichtschimmer auf geschaerften und gepraegten Karten
var _hof: Sprite2D                    # atmender Schein hinter legendaeren Karten
var _glanz_wie := []
var behalten := false:
	set(v): if v != behalten: behalten = v; queue_redraw()
var verdeckt := false
# Bewegung: die Hand gibt nur Ziele vor
var ziel_ort := Vector2.ZERO
var ziel_dreh := 0.0
var ziel_mass := 1.0
var frei := false                     # fliegt gerade selbst, die Hand laesst sie in Ruhe
var tempo := 16.0

static func neu(k: Dictionary) -> Kartenbild: var b := Kartenbild.new(); b.karte = k; b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; return b
## Der Rang steckt im Rahmen: g = Blech, h = Emaille, s = ein Riss, k = die Ader laeuft hindurch, l = der Rahmen ist gesprengt
static func rang(k: Dictionary) -> String: var r: String = Blatt.daten(k.id).rang; return r if r in ["g", "s", "k", "l"] else "h"
## Die Kartenart steckt in der Form des Fensters: a = Ecke ab, h = Bogen, s = Stufen, x = gerade
static func form(k: Dictionary) -> String: return {"angriff": "a", "handgriff": "h", "schicht": "s"}.get(Blatt.daten(k.id).art, "x")
## Kartenart -> Zeichen. Es ist in jedem Rang gleich
const ART := {"angriff": ["karte/art_angriff"], "handgriff": ["karte/art_handgriff"], "schicht": ["karte/art_schicht"], "fluch": ["zeichen/fluch"], "staub": ["zeichen/schutt"]}
## Ader -> Farbe der Emaille und der leuchtenden Risse darin
const EMAIL := {"": [Color("2c7c86"), Color("5fe0e8")], "risse": [Color("c5402c"), Color("ff7a22")], "stuetzen": [Color("6f9238"), Color("ffc23c")], "staub": [Color("8a4aa0"), Color("d678ff")],
	"glut": [Color("d6791c"), Color("ffd45a")], "meiler": [Color("6e6f35"), Color("ffb04a")], "rauch": [Color("7f8aad"), Color("dfe6ff")], "mass": [Color("3f6fc0"), Color("8fd0ff")], "peilung": [Color("c9a24a"), Color("fff0a0")], "festpunkt": [Color("c24a62"), Color("ffb08a")],
	"schwarm": [Color("d59b28"), Color("ffe37a")], "lockruf": [Color("2f9a70"), Color("8affc8")], "kaefig": [Color("a84a5e"), Color("ffb0a0")], "muell": [Color("5a5c60"), Color.WHITE], "fluch": [Color("4c2c56"), Color.WHITE]}
static func adern(k: Dictionary) -> Array: var d := Blatt.daten(k.id); return ["fluch"] if d.art == "fluch" else ["muell"] if Blatt.hindernis(k.id) else d.ader if not d.ader.is_empty() else [""]
static func farbe(k: Dictionary) -> Color: var a: Array = Blatt.daten(k.id).ader; return Stil.ADER["" if a.is_empty() else a[0]]
func _process(d: float) -> void:
	_pruefe_glanz(); if frei: return
	var w := 1.0 - exp(-tempo * d); position = position.lerp(ziel_ort, w); rotation = lerp_angle(rotation, ziel_dreh, w)
	masse = ziel_mass; var s := lerpf(scale.x * _alt, ziel_mass, w) / ziel_mass; scale = Vector2(s, s); _alt = ziel_mass
## Der Schimmer liegt als eigene Flaeche darueber, damit die Karte selbst nicht in jedem Bild neu gemalt wird
func _pruefe_glanz() -> void:
	var wie := [masse, karte.get("plus", false), karte.get("praeg", 0), verdeckt, spielbar, karte.id]; if wie == _glanz_wie: return
	_glanz_wie = wie; var an: bool = not verdeckt and (wie[1] or wie[2] > 0); var l: bool = not verdeckt and rang(karte) == "l"
	if l and _hof == null:
		if _atem == null: _atem = ShaderMaterial.new(); _atem.shader = load("res://ansicht/karte_glut.gdshader")
		_hof = Sprite2D.new(); _hof.texture = Stil.bild("karte/schein"); _hof.material = _atem; _hof.show_behind_parent = true; add_child(_hof)
	if _hof != null: _hof.visible = l; _hof.scale = Vector2(236, 298) * masse / _hof.texture.get_size(); _hof.self_modulate = Color(EMAIL[adern(karte)[0]][1], 0.5 if spielbar else 0.2)
	if not an and _glanz == null: return
	if _glanz == null:
		_glanz = Sprite2D.new(); if _weiss == null: var b := Image.create(4, 4, false, Image.FORMAT_RGBA8); b.fill(Color.WHITE); _weiss = ImageTexture.create_from_image(b); _schimmer = ShaderMaterial.new(); _schimmer.shader = load("res://ansicht/karte.gdshader")
		_glanz.texture = _weiss; _glanz.material = _schimmer; add_child(_glanz)
	_glanz.visible = an; _glanz.scale = (G - Vector2(8, 8)) * masse / 4.0; _glanz.self_modulate = Color(Color("a8ffc0") if wie[1] else Color("ffc89a"), 0.20 * (1.0 if spielbar else 0.4))
static var _weiss: Texture2D
static var _schimmer: ShaderMaterial
static var _atem: ShaderMaterial
## Kurzes goldenes Aufleuchten, zum Beispiel wenn sie mitten im Kampf geschaerft wird
func blitze() -> void: modulate = Color(2.4, 2.0, 1.2); create_tween().tween_property(self, "modulate", Color.WHITE, 0.55)
var _alt := 1.0                       # masse des letzten Bilds, damit der Sprung zwischen den Zeichengroessen unsichtbar bleibt
func setze(p: Vector2, dreh: float, m: float) -> void: position = p; ziel_ort = p; rotation = dreh; ziel_dreh = dreh; masse = m; ziel_mass = m; _alt = m; scale = Vector2.ONE
## p in Bildkoordinaten
func trifft(p: Vector2) -> bool: return Rect2(-G * 0.5 * masse, G * masse).has_point(get_global_transform_with_canvas().affine_inverse() * p)
func _r(q: Rect2) -> Rect2: return Rect2((q.position - G * 0.5) * masse, q.size * masse)
func _draw() -> void:
	var m := masse
	if schein > 0.0: draw_texture_rect(Stil.bild("karte/schein"), _r(Rect2(Vector2(-24, -24), G + Vector2(48, 48))), false, Color(scheinfarbe, schein))
	draw_texture_rect(Stil.bild("karte/schein"), Rect2((-G * 0.5 - Vector2(18, 14)) * m, (G + Vector2(40, 40)) * m), false, Color(0, 0, 0, 0.5))
	if verdeckt: _rueckseite(); return
	var grau := Color.WHITE if spielbar else Color(0.62, 0.66, 0.72); var d := Blatt.daten(karte.id)
	var ra := rang(karte); var fo := form(karte); var sagenhaft := ra == "l"
	if sagenhaft: _male_gesprengt(fo, grau)
	else: _male_rahmen(ra, fo, grau)
	# Kartenart: immer dasselbe gemalte Zeichen auf der Kante zwischen Bild und Text
	var za: Array = ART.get(d.art, []); if not za.is_empty(): Stil.symbol(self, za[0], ((Vector2(14, 133) if sagenhaft else ZEICHEN) - G * 0.5) * m, (28.0 if fo == "x" else 40.0 if sagenhaft else 42.0) * m, grau)
	# Name
	var n := Blatt.name(karte); var gr := 18 if sagenhaft else 17; var zu := 13.0 if Hedwigbild.eigen(karte) and not Blatt.hindernis(karte.id) and not sagenhaft else 0.0; while gr > 12 and Stil.breite(n, roundi(gr * m), "titel") > (108.0 if sagenhaft else 132 - zu * 1.2) * m: gr -= 1      # links sitzt ihre Zahl
	var dunkel := ra in ["k", "l"]; var nf := (Color("a8ffc0") if karte.plus else Color("ffdf9c")) if dunkel else (Color("0d3a1e") if karte.plus else Color("1a1410")); if dunkel and not spielbar: nf = nf.darkened(0.3)
	Stil.zeile(self, (Vector2(87 if sagenhaft else 78 + zu * 0.6, (139.5 if sagenhaft else 28.6) + gr * 0.27) - G * 0.5) * m, n, roundi(gr * m), nf, "titel", 0, roundi(3 * m) if sagenhaft else 0)
	# Kosten als leuchtende Lampen, bei Hedwig als Zahl
	var c := Blatt.kosten(karte, Stil.wer) if licht == -99 else licht; if Hedwigbild.eigen(karte): c = -1
	var l := Stil.bild("ding/kosten"); var kg := 21.0
	if d.has("alles") and c >= 0: draw_texture_rect(l, _r(Rect2(4, -3, kg, kg)), false, Color(1.12, 1.1, 1.0)); Stil.zeile(self, (Vector2(37, 14) - G * 0.5) * m, "alles", roundi(14 * m), Color("ffe3ae"), "fett", 0, roundi(4 * m)); c = -1
	for i in maxi(c, 1 if c == 0 else 0): draw_texture_rect(l, _r(Rect2(4 + i * 19.0, -3, kg, kg)), false, (Color(1.12, 1.1, 1.0) if spielbar else Color(0.75, 0.5, 0.45)) if c > 0 else Color(0.30, 0.36, 0.44))
	# Text
	var s := Blatt.text_neu(karte) if vergleich else Blatt.text(karte, live); var f := _r(TEXTFELD_L if sagenhaft else TEXTFELD); var tg := 15.0
	while tg > 12.0 and Stil.satzhoehe(s, roundi(tg * m), f.size.x) > f.size.y: tg -= 0.5
	Stil.satz(self, f, s, roundi(tg * m), Stil.BEIN if spielbar else Color(0.72, 0.74, 0.74), true, true)
	# Praegung: ein, zwei oder drei Niete in Bronze, Silber, Gold
	var pr: int = karte.get("praeg", 0)
	for i in pr: var p := (Vector2(78 + (i - (pr - 1) * 0.5) * 13.0, 133.5) - G * 0.5) * m; var h: Color = [Color("e09a5c"), Color("dbe6ee"), Color("ffd667")][pr - 1]; for z: Array in [[6.6, Color("20150c")], [5.2, h.darkened(0.25)], [3.0, h.lightened(0.35)]]: var w: float = z[0] * m; draw_colored_polygon(PackedVector2Array([p + Vector2(0, -w), p + Vector2(w, 0), p + Vector2(0, w), p + Vector2(-w, 0)]), z[1])
	if karte.has("eis"): draw_colored_polygon(Stil.achteck(_r(Rect2(3, 3, 150, 212)), 9 * m), Color(0.45, 0.78, 0.95, 0.42)); Stil.symbol(self, "zeichen/frost", (Vector2(78, 86) - G * 0.5) * m, 74 * m, Color(1, 1, 1, 0.92))
	Jostbild.male_karte(self); if Hedwigbild.eigen(karte) and not karte.has("eis"): Hedwigbild.male_zahl(self, Blatt.kosten(karte, Stil.wer) if licht == -99 else licht)
	# Der Steiger zeigt auf diese Karte, der Buergermeister hat sie fuer ungueltig erklaert
	if karte.has("befehl"): draw_polyline(_rand(5.0), Color("ffd25a"), 3.5 * m, true); draw_polyline(_rand(1.0), Color(1.0, 0.75, 0.3, 0.45), 5.0 * m, true); Stil.symbol(self, "zeichen/stock", (Vector2(18, 84) - G * 0.5) * m, 38 * m)
	if passts == 2: draw_polyline(_rand(2.0), Color("ffe08a"), 3.2 * m, true)
	elif passts == 1: draw_polyline(_rand(2.0), Color(0.56, 0.80, 1.0, 0.85), 2.2 * m, true)
	if karte.has("stempel"):
		draw_set_transform((Vector2(66, 88) - G * 0.5) * m, -0.32); var r := Rect2(Vector2(-54, -15) * m, Vector2(108, 30) * m); draw_rect(r, Color(0.98, 0.93, 0.84, 0.80)); draw_rect(r, Color("c4221c"), false, 3.0 * m); draw_rect(r.grow(-4.5 * m), Color("c4221c"), false, 1.2 * m); Stil.zeile(self, Vector2(0, 7.5) * m, "UNGÜLTIG", roundi(20.5 * m), Color("c4221c"), "zahl", 0); draw_set_transform(Vector2.ZERO)
	if behalten: Stil.symbol(self, "ding/tasche", (Vector2(139, 8) - G * 0.5) * m, 30 * m)
func _rand(w: float) -> PackedVector2Array: var p := Stil.achteck(_r(Rect2(Vector2.ZERO, G).grow(-w)), 9 * masse); p.append(p[0]); return p
# --- Die Lagen des Rahmens (siehe tools/bilder/rahmen.py) ---
## Umriss des Fensters, ein klein wenig groesser als das Loch im Rahmen
static var _fenster := {}
static func fenster(fo: String) -> PackedVector2Array:
	if not _fenster.has(fo):
		var a := BILDFELD.position; var b := BILDFELD.end; var l := PackedVector2Array()
		match fo:
			"a": l = [Vector2(a.x, a.y + 9), Vector2(a.x + 9, a.y), Vector2(b.x, a.y), Vector2(b.x, b.y - 17), Vector2(a.x + 63, b.y), Vector2(a.x, b.y)]
			"h": l = [Vector2(a.x, b.y)]; for i in 33: var w := PI * i / 32.0; l.append(Vector2(78 - 69.3 * cos(w), a.y + 26.8 - 26.8 * sin(w)))
			"s": l = [Vector2(a.x, a.y + 16), Vector2(a.x + 13, a.y + 16), Vector2(a.x + 13, a.y + 8), Vector2(a.x + 28, a.y + 8), Vector2(a.x + 28, a.y), Vector2(b.x - 28, a.y), Vector2(b.x - 28, a.y + 8), Vector2(b.x - 13, a.y + 8), Vector2(b.x - 13, a.y + 16), Vector2(b.x, a.y + 16), b, Vector2(a.x, b.y)]
			_: l = [a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]
		if fo == "h": l.append(b)
		_fenster[fo] = l
	return _fenster[fo]
## Eine Lage in der Farbe der Ader. Zwei Adern teilen sie sich an einer gezackten Naht
static func _naht(r: Rect2) -> PackedVector2Array:
	var o := PackedVector2Array(); var y := r.position.y; while y < r.end.y + 0.1: o.append(Vector2(78 + (y - 109) * 0.22 + 4.5 - absf(fposmod(y / 13.0, 2.0) - 1.0) * 9.0, y)); y = minf(floorf(y / 13.0 + 1.001) * 13.0, r.end.y) if y < r.end.y else r.end.y + 1.0
	return o
static func lage(ci: CanvasItem, n: String, r: Rect2, m: float, a: Color, b: Color, zwei: bool) -> void:
	var t := Stil.bild("karte/" + n); if not zwei: ci.draw_texture_rect(t, Rect2((r.position - G * 0.5) * m, r.size * m), false, a); return
	var naht := _naht(r)
	for q: Array in [[r.position.x, a], [r.end.x, b]]:
		var l := naht.duplicate(); l.append(Vector2(q[0], r.end.y)); l.append(Vector2(q[0], r.position.y)); var uv := PackedVector2Array(); var ort := PackedVector2Array()
		for p in l: uv.append((p - r.position) / r.size); ort.append((p - G * 0.5) * m)
		ci.draw_colored_polygon(ort, q[1], uv, t)
func _toene(i: int, grau: Color) -> Array: var a := adern(karte); return [EMAIL[a[0]][i] * grau, EMAIL[a[-1]][i] * grau, a.size() > 1]
func _male_rahmen(ra: String, fo: String, grau: Color) -> void:
	var m := masse; var ganz := Rect2(Vector2.ZERO, G); var e := _toene(0, grau)
	if ra != "g":
		lage(self, "email_k" if ra == "k" else "email_h", ganz, m, e[0], e[1], e[2])
		for q: Array in [[0.0, 40.0], [134.0, 218.0]] if e[2] else []:
			var l := _naht(Rect2(0, q[0], 156, q[1] - q[0])); for i in l.size(): l[i] = (l[i] - G * 0.5) * m
			draw_polyline(l, Color(0.16, 0.10, 0.05), 1.6 * m, true)
	var t := Stil.bild("karte/" + karte.id); var bg := t.get_size(); var hoch := bg.x * BILDFELD.size.y / BILDFELD.size.x; var ort := PackedVector2Array(); var uv := PackedVector2Array()
	for p in fenster(fo): var u := (p - BILDFELD.position) / BILDFELD.size; ort.append((p - G * 0.5) * m); uv.append(Vector2(u.x, 0.5 + (u.y - 0.5) * hoch / bg.y))
	draw_colored_polygon(ort, grau, uv, t); draw_texture_rect(Stil.bild("karte/rahmen_%s_%s" % [ra, fo]), _r(ganz), false, grau)
	if ra in ["s", "k"]: draw_texture_rect(Stil.bild("karte/ader_%s_%s" % [ra, fo]), _r(ganz), false, grau)
## Legendaer: hinten der Ort und die offene Ader, davor die Bruchstuecke, davor die freigestellte Figur, unten Name und Text
func _male_gesprengt(fo: String, grau: Color) -> void:
	var m := masse; var e := _toene(0, grau); var g := _toene(1, grau); draw_texture_rect(Stil.bild("karte/%s_ort" % karte.id), _r(Rect2(6, 4, 146, 148)), false, grau)
	lage(self, "legende_hinten", WEIT, m, g[0], g[1], g[2]); lage(self, "email_l", WEIT, m, e[0], e[1], e[2]); lage(self, "ader_l", WEIT, m, g[0], g[1], g[2])
	draw_texture_rect(Stil.bild("karte/%s_frei" % karte.id), _r(WEIT), false, grau); draw_texture_rect(Stil.bild("karte/rahmen_l_" + fo), _r(WEIT), false, grau); lage(self, "ader_l_" + fo, WEIT, m, g[0], g[1], g[2])
func _rueckseite() -> void:
	lage(self, "email_h", Rect2(Vector2.ZERO, G), masse, EMAIL[""][0], Color.WHITE, false); draw_texture_rect(Stil.bild("karte/rahmen_s_x"), _r(Rect2(Vector2.ZERO, G)), false); var t := Stil.bild("karte/ruecken"); var g := t.get_size(); var b := g.y * 137.0 / 170.0
	draw_texture_rect_region(t, _r(Rect2(9.5, 20, 137, 188)), Rect2((g.x - b) * 0.5, 0, b, g.y))
