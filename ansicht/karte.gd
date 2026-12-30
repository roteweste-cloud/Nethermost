class_name Kartenbild
extends Node2D
## Eine Spielkarte als Emaille-Marke. Mittelpunkt ist der Ursprung, Aufteilung in Einheiten von 156 x 218 (siehe tools/bilder/rahmen.py).
## masse = Groesse, in der gezeichnet wird. So bleibt auch die vergroesserte Karte gestochen scharf.
const G := Vector2(156, 218)
const BILDFELD := Rect2(9.5, 40.5, 137, 91)
const TEXTFELD := Rect2(13, 136.5, 130, 72)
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
var vergleich := false                # geschaerfte Karte: Aenderungen gruen
var _glanz: Sprite2D                  # Lichtschimmer auf kostbaren, geschaerften und gepraegten Karten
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
static func rahmen(k: Dictionary) -> String:
	var d := Blatt.daten(k.id); if Blatt.hindernis(k.id): return "karte/rahmen_%s_h" % ("fluch" if d.art == "fluch" else "muell")
	var a: Array = d.ader; return "karte/rahmen_%s_%s" % ["allgemein" if a.is_empty() else "_".join(a), "s" if d.rang == "s" else "k" if d.rang == "k" else "h"]
## Kartenart -> [Zeichen, Farbton, kleine Marke am Bild]
const ART := {"angriff": ["karte/art_angriff", Color("f27a50"), true], "handgriff": ["karte/art_handgriff", Color("4fa9bd"), true], "schicht": ["karte/art_schicht", Color("d9a53c"), true], "fluch": ["zeichen/fluch", Color("9a6ab8"), false], "staub": ["zeichen/schutt", Color("8a8f94"), false]}
static func farbe(k: Dictionary) -> Color: var a: Array = Blatt.daten(k.id).ader; return Stil.ADER["" if a.is_empty() else a[0]]
func _process(d: float) -> void:
	_pruefe_glanz(); if frei: return
	var w := 1.0 - exp(-tempo * d); position = position.lerp(ziel_ort, w); rotation = lerp_angle(rotation, ziel_dreh, w)
	masse = ziel_mass; var s := lerpf(scale.x * _alt, ziel_mass, w) / ziel_mass; scale = Vector2(s, s); _alt = ziel_mass
## Der Schimmer liegt als eigene Flaeche darueber, damit die Karte selbst nicht in jedem Bild neu gemalt wird
func _pruefe_glanz() -> void:
	var wie := [masse, karte.get("plus", false), karte.get("praeg", 0), verdeckt, spielbar, karte.id]; if wie == _glanz_wie: return
	_glanz_wie = wie; var k: bool = Blatt.daten(karte.id).rang == "k"; var an: bool = not verdeckt and (k or wie[1] or wie[2] > 0); if not an and _glanz == null: return
	if _glanz == null:
		_glanz = Sprite2D.new(); if _weiss == null: var b := Image.create(4, 4, false, Image.FORMAT_RGBA8); b.fill(Color.WHITE); _weiss = ImageTexture.create_from_image(b); _schimmer = ShaderMaterial.new(); _schimmer.shader = load("res://ansicht/karte.gdshader")
		_glanz.texture = _weiss; _glanz.material = _schimmer; add_child(_glanz)
	_glanz.visible = an; _glanz.scale = (G - Vector2(8, 8)) * masse / 4.0; _glanz.self_modulate = Color(Color("ffd98a") if k else Color("a8ffc0") if wie[1] else Color("ffc89a"), (0.34 if k else 0.20) * (1.0 if spielbar else 0.4))
static var _weiss: Texture2D
static var _schimmer: ShaderMaterial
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
	var t := Stil.bild("karte/" + karte.id); var bg := t.get_size(); var q := Vector2(bg.x, bg.x * BILDFELD.size.y / BILDFELD.size.x); draw_texture_rect_region(t, _r(BILDFELD), Rect2(Vector2(0, (bg.y - q.y) * 0.5), q), grau)
	draw_texture_rect(Stil.bild(rahmen(karte)), _r(Rect2(Vector2.ZERO, G)), false, grau)
	# Kartenart: Ton und grosses blasses Zeichen hinter dem Text, dazu eine kleine Marke am Bild, die auch in der aufgefaecherten Hand zu sehen ist
	var za: Array = ART.get(d.art, []); if not za.is_empty():
		var ton: Color = za[1]; draw_colored_polygon(Stil.achteck(_r(Rect2(11, 136.5, 134, 72)), 3 * m), Color(ton.darkened(0.66), 0.62 if spielbar else 0.4)); Stil.symbol(self, za[0], (Vector2(78, 172.5) - G * 0.5) * m, 64 * m, Color(ton, 0.24 if spielbar else 0.14))
		if za[2]: var ma := Rect2(8.5, 40, 25, 25); draw_colored_polygon(Stil.achteck(_r(ma), 5 * m), Color(0.03, 0.045, 0.06, 0.92)); draw_colored_polygon(Stil.achteck(_r(ma.grow(-1.6)), 4 * m), (ton.darkened(0.42) if spielbar else Color("3a4046"))); Stil.symbol(self, za[0], (ma.get_center() - G * 0.5) * m, 17.5 * m, Color("fff3dc") if spielbar else Color(0.7, 0.72, 0.74))
	# Name
	var n := Blatt.name(karte); var gr := 17; var zu := 13.0 if Hedwigbild.eigen(karte) and not Blatt.hindernis(karte.id) else 0.0; while gr > 12 and Stil.breite(n, roundi(gr * m), "titel") > (132 - zu * 1.2) * m: gr -= 1      # links sitzt ihre Zahl
	Stil.zeile(self, (Vector2(78 + zu * 0.6, 28.6 + gr * 0.27) - G * 0.5) * m, n, roundi(gr * m), Color("1a1410") if not karte.plus else Color("0d3a1e"), "titel", 0)
	# Kosten als leuchtende Lampen, bei Hedwig als Zahl
	var c := Blatt.kosten(karte, Stil.wer) if licht == -99 else licht; if Hedwigbild.eigen(karte): c = -1
	var l := Stil.bild("ding/kosten"); var kg := 21.0
	if d.has("alles") and c >= 0: draw_texture_rect(l, _r(Rect2(4, -3, kg, kg)), false, Color(1.12, 1.1, 1.0)); Stil.zeile(self, (Vector2(37, 14) - G * 0.5) * m, "alles", roundi(14 * m), Color("ffe3ae"), "fett", 0, roundi(4 * m)); c = -1
	for i in maxi(c, 1 if c == 0 else 0): draw_texture_rect(l, _r(Rect2(4 + i * 19.0, -3, kg, kg)), false, (Color(1.12, 1.1, 1.0) if spielbar else Color(0.75, 0.5, 0.45)) if c > 0 else Color(0.30, 0.36, 0.44))
	# Text
	var s := Blatt.text_neu(karte) if vergleich else Blatt.text(karte, live); var f := _r(TEXTFELD); var tg := 15.0
	while tg > 12.0 and Stil.satzhoehe(s, roundi(tg * m), f.size.x) > f.size.y: tg -= 0.5
	Stil.satz(self, f, s, roundi(tg * m), Stil.BEIN if spielbar else Color(0.72, 0.74, 0.74), true, true)
	# Praegung: ein, zwei oder drei Niete in Bronze, Silber, Gold
	var pr: int = karte.get("praeg", 0)
	for i in pr: var p := (Vector2(78 + (i - (pr - 1) * 0.5) * 13.0, 133.5) - G * 0.5) * m; var h: Color = [Color("e09a5c"), Color("dbe6ee"), Color("ffd667")][pr - 1]; for z: Array in [[6.6, Color("20150c")], [5.2, h.darkened(0.25)], [3.0, h.lightened(0.35)]]: var w: float = z[0] * m; draw_colored_polygon(PackedVector2Array([p + Vector2(0, -w), p + Vector2(w, 0), p + Vector2(0, w), p + Vector2(-w, 0)]), z[1])
	if karte.has("eis"): draw_colored_polygon(Stil.achteck(_r(Rect2(3, 3, 150, 212)), 9 * m), Color(0.45, 0.78, 0.95, 0.42)); Stil.symbol(self, "zeichen/frost", (Vector2(78, 86) - G * 0.5) * m, 74 * m, Color(1, 1, 1, 0.92))
	Jostbild.male_karte(self); if Hedwigbild.eigen(karte) and not karte.has("eis"): Hedwigbild.male_zahl(self, Blatt.kosten(karte, Stil.wer) if licht == -99 else licht)
	# Der Steiger zeigt auf diese Karte, der Buergermeister hat sie fuer ungueltig erklaert
	if karte.has("befehl"): draw_polyline(_rand(5.0), Color("ffd25a"), 3.5 * m, true); draw_polyline(_rand(1.0), Color(1.0, 0.75, 0.3, 0.45), 5.0 * m, true); Stil.symbol(self, "zeichen/stock", (Vector2(18, 122) - G * 0.5) * m, 38 * m)
	if karte.has("stempel"):
		draw_set_transform((Vector2(66, 88) - G * 0.5) * m, -0.32); var r := Rect2(Vector2(-54, -15) * m, Vector2(108, 30) * m); draw_rect(r, Color(0.98, 0.93, 0.84, 0.80)); draw_rect(r, Color("c4221c"), false, 3.0 * m); draw_rect(r.grow(-4.5 * m), Color("c4221c"), false, 1.2 * m); Stil.zeile(self, Vector2(0, 7.5) * m, "UNGÜLTIG", roundi(20.5 * m), Color("c4221c"), "zahl", 0); draw_set_transform(Vector2.ZERO)
	if behalten: Stil.symbol(self, "ding/tasche", (Vector2(139, 8) - G * 0.5) * m, 30 * m)
func _rand(w: float) -> PackedVector2Array: var p := Stil.achteck(_r(Rect2(Vector2.ZERO, G).grow(-w)), 9 * masse); p.append(p[0]); return p
func _rueckseite() -> void:
	draw_texture_rect(Stil.bild("karte/rahmen_allgemein_s"), _r(Rect2(Vector2.ZERO, G)), false); var t := Stil.bild("karte/ruecken"); var g := t.get_size(); var b := g.y * 137.0 / 170.0
	draw_texture_rect_region(t, _r(Rect2(9.5, 20, 137, 188)), Rect2((g.x - b) * 0.5, 0, b, g.y))
