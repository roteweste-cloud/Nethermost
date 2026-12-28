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
	var d := Blatt.daten(k.id); if d.art == "staub": return "karte/rahmen_muell_h"
	var a: Array = d.ader; return "karte/rahmen_%s_%s" % ["allgemein" if a.is_empty() else "_".join(a), "s" if d.rang == "s" else "k" if d.rang == "k" else "h"]
static func farbe(k: Dictionary) -> Color: var a: Array = Blatt.daten(k.id).ader; return Stil.ADER["" if a.is_empty() else a[0]]
func _process(d: float) -> void:
	if frei: return
	var w := 1.0 - exp(-tempo * d); position = position.lerp(ziel_ort, w); rotation = lerp_angle(rotation, ziel_dreh, w)
	masse = ziel_mass; var s := lerpf(scale.x * _alt, ziel_mass, w) / ziel_mass; scale = Vector2(s, s); _alt = ziel_mass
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
	# Name
	var n := Blatt.name(karte); var gr := 17; while gr > 12 and Stil.breite(n, roundi(gr * m), "titel") > 132 * m: gr -= 1
	Stil.zeile(self, (Vector2(78, 28.6 + gr * 0.27) - G * 0.5) * m, n, roundi(gr * m), Color("1a1410") if not karte.plus else Color("0d3a1e"), "titel", 0)
	# Kosten als leuchtende Lampen
	var c := Blatt.kosten(karte); var l := Stil.bild("ding/kosten"); var kg := 21.0
	if d.has("alles") and c >= 0: draw_texture_rect(l, _r(Rect2(4, -3, kg, kg)), false, Color(1.12, 1.1, 1.0)); Stil.zeile(self, (Vector2(37, 14) - G * 0.5) * m, "alles", roundi(14 * m), Color("ffe3ae"), "fett", 0, roundi(4 * m)); c = -1
	for i in maxi(c, 1 if c == 0 else 0): draw_texture_rect(l, _r(Rect2(4 + i * 19.0, -3, kg, kg)), false, (Color(1.12, 1.1, 1.0) if spielbar else Color(0.75, 0.5, 0.45)) if c > 0 else Color(0.30, 0.36, 0.44))
	# Text
	var s := Blatt.text(karte); var f := _r(TEXTFELD); var tg := 15.0
	while tg > 12.0 and Stil.satzhoehe(s, roundi(tg * m), f.size.x) > f.size.y: tg -= 0.5
	Stil.satz(self, f, s, roundi(tg * m), Stil.BEIN if spielbar else Color(0.72, 0.74, 0.74), true, true)
	# Praegung: ein, zwei oder drei Niete in Bronze, Silber, Gold
	var pr: int = karte.get("praeg", 0)
	for i in pr: var p := (Vector2(78 + (i - (pr - 1) * 0.5) * 13.0, 133.5) - G * 0.5) * m; var h: Color = [Color("e09a5c"), Color("dbe6ee"), Color("ffd667")][pr - 1]; for z: Array in [[6.6, Color("20150c")], [5.2, h.darkened(0.25)], [3.0, h.lightened(0.35)]]: var w: float = z[0] * m; draw_colored_polygon(PackedVector2Array([p + Vector2(0, -w), p + Vector2(w, 0), p + Vector2(0, w), p + Vector2(-w, 0)]), z[1])
	if karte.has("eis"): draw_colored_polygon(Stil.achteck(_r(Rect2(3, 3, 150, 212)), 9 * m), Color(0.45, 0.78, 0.95, 0.42)); Stil.symbol(self, "zeichen/frost", (Vector2(78, 86) - G * 0.5) * m, 74 * m, Color(1, 1, 1, 0.92))
	if behalten: Stil.symbol(self, "ding/tasche", (Vector2(139, 8) - G * 0.5) * m, 30 * m)
func _rueckseite() -> void:
	draw_texture_rect(Stil.bild("karte/rahmen_allgemein_s"), _r(Rect2(Vector2.ZERO, G)), false); var t := Stil.bild("karte/ruecken"); var g := t.get_size(); var b := g.y * 137.0 / 170.0
	draw_texture_rect_region(t, _r(Rect2(9.5, 20, 137, 188)), Rect2((g.x - b) * 0.5, 0, b, g.y))
