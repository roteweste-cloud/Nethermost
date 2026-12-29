class_name KaueLeben
extends Node2D
## Die Kaue lebt: Koerbe schwingen, der Topf dampft, Ofen und Laternen flackern, Glut laeuft durch die Adern, im Schacht ziehen Nebel und Lichter vorbei.
## Dazu alles, was sich mit der Zeit ansammelt: Andenken von den Faehrten und Spuren der freigeschalteten Figuren.
## Haengt am Grundbild, gemalt wird in Bildpunkten von kunst/ort/kaue.jpg (2048 x 1152). Orte stehen in halben Rohbildpunkten (1344 breit), M rechnet um. Teile aus tools/bilder/bilder_1_0.py
const M := 2048.0 / 1344.0
const R := 2048.0 / 2688.0             # Rohbild zu Grundbild
const LATERNEN := [Vector2(296, 167), Vector2(337, 197), Vector2(380, 217), Vector2(425, 227), Vector2(465, 226), Vector2(565, 313), Vector2(595, 327), Vector2(622, 332), Vector2(651, 332), Vector2(706, 352), Vector2(731, 364), Vector2(759, 369), Vector2(966, 368), Vector2(999, 369), Vector2(1034, 357), Vector2(1111, 352), Vector2(1177, 349), Vector2(1262, 320)]
const ADERN := [[Vector2(28, 315), Vector2(60, 345), Vector2(82, 400), Vector2(85, 450), Vector2(60, 500)], [Vector2(85, 450), Vector2(112, 492), Vector2(118, 558)], [Vector2(450, 56), Vector2(411, 88), Vector2(408, 118), Vector2(376, 118), Vector2(372, 150), Vector2(326, 160)], [Vector2(290, 385), Vector2(300, 425), Vector2(345, 445), Vector2(368, 512)], [Vector2(714, 52), Vector2(690, 82), Vector2(640, 118)]]
const OFEN := Vector2(232, 596)
const TOPF := Vector2(222, 488)
const LAMPE := Vector2(1215, 512)
## Bild -> [Ausschnitt links oben im Rohbild, Haken im Rohbild (x, Hoehe des Knotens), Ausschlag, Tempo]
const KOERBE := {"korb_3": [Vector2(1490, 495), Vector2(1534, 574), 0.012, 0.7], "korb_2": [Vector2(1430, 0), Vector2(1520, 302), 0.016, 0.83], "korb_4": [Vector2(1870, 0), Vector2(1978, 306), 0.018, 0.74], "korb_1": [Vector2(110, 0), Vector2(338, 125), 0.026, 0.62], "korb_5": [Vector2(2130, 0), Vector2(2326, 92), 0.024, 0.57]}
## Andenken -> [Standpunkt (unten Mitte), Hoehe]. haengt = Standpunkt ist oben
const PLATZ := {
	"grubenlampe": [Vector2(263, 322), 52.0, true], "sohlenglocke": [Vector2(720, 392), 56.0, true], "brockenzahn": [Vector2(705, 672), 62.0], "waechterhelm": [Vector2(638, 550), 54.0],
	"werkzeugbrett": [Vector2(607, 452), 56.0, true], "goldhammer": [Vector2(494, 580), 42.0], "pilzglas": [Vector2(262, 268), 40.0], "spieluhr": [Vector2(612, 652), 58.0],
	"holzbaer": [Vector2(535, 690), 72.0], "kleiner_meiler": [Vector2(925, 716), 66.0], "messrad": [Vector2(1110, 708), 92.0], "sternmodell": [Vector2(1031, 584), 56.0],
	"nistkasten": [Vector2(608, 198), 44.0], "goldkaefig": [Vector2(724, 262), 62.0, true]}
const VOEGEL := [Vector2(536, 209), Vector2(577, 222), Vector2(625, 236), Vector2(667, 247)]      # auf dem Gelaender, Pirmins Voegel 0, 2, 3 und 7
var figuren: Array = []                # freigeschaltete Figuren
var da: Array = []                     # Andenken, die schon stehen
var ruhig := false                     # Bildwackeln aus: alles haengt und steht still, nur das Licht bleibt
var zeigt := ""                        # Andenken unter der Maus
var _t := 0.0
var _hinten := Leinwand.neu(_male_hinten)
var _dinge := Leinwand.neu(_male_dinge)
var _vorn := Leinwand.neu(_male_licht)
var _korb := {}
var _fx := Effekt.neu()
var _kommt: Array = []                 # noch nicht gezeigte Andenken, das erste faellt gerade
var _fall := -0.7                      # Zeit seit dem Loslassen
signal steht(id: String)

func _init() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(_hinten); add_child(_dinge)
	for n: String in KOERBE:
		var q: Array = KOERBE[n]; var k := Node2D.new(); var haken := Vector2(q[1].x, -60.0) * R; k.position = haken; var b := Sprite2D.new(); b.texture = Stil.bild("kaue/" + n); b.centered = false; b.position = (q[0] as Vector2) * R - haken
		var kette := Leinwand.neu(_kette.bind(float(q[1].y + 64.0 if n != "korb_3" else 128.0) * R, 1.0 if n in ["korb_1", "korb_5"] else 0.62)); k.add_child(kette); k.add_child(b); _korb[n] = k; add_child(k)
	add_child(_vorn); var hell := CanvasItemMaterial.new(); hell.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; _vorn.material = hell; add_child(_fx)
## Kette vom Fels bis zum Knoten: breite und schmale Glieder im Wechsel
func _kette(ci: CanvasItem, lang: float, dick: float) -> void:
	var g := 15.0 * dick
	for i in ceili(lang / g):
		var y := lang - i * g
		if i % 2 == 0: ci.draw_line(Vector2(0, y), Vector2(0, y - g * 0.9), Color("10141a"), 4.5 * dick)
		else: ci.draw_rect(Rect2(-4.5 * dick, y - g * 1.12, 9.0 * dick, g * 1.24), Color("10141a"), false, 3.6 * dick); ci.draw_line(Vector2(-4.5 * dick, y - g), Vector2(-4.5 * dick, y - 2), Color("3a4148"), 1.2 * dick)
## Neue Andenken fallen eins nach dem anderen an ihren Platz
func bringe(l: Array) -> void: _kommt = l.duplicate(); _fall = -0.7
func _process(d: float) -> void:
	_t += d; var boe := 0.65 + 0.35 * sin(_t * 0.31) * sin(_t * 0.13 + 1.0)
	for n: String in KOERBE: var q: Array = KOERBE[n]; _korb[n].rotation = 0.0 if ruhig else q[2] * boe * sin(_t * q[3] * 2.0 + q[1].x * 0.01)
	if not _kommt.is_empty():
		_fall += d; if _fall >= 0.42 and not _kommt[0] in da:
			var id: String = _kommt[0]; da.append(id); var p := mitte(id) + Vector2(0, hoehe(id) * 0.4); _fx.wolke(p, 7, Color(0.85, 0.7, 0.5, 0.7), 26.0, 34.0, 20.0); _fx.funken(p, 16, 330.0, Color("ffd98a")); _fx.glanz(mitte(id), Color(1.0, 0.8, 0.4), 130.0, 0.7); steht.emit(id)
		if _fall > 1.5: _kommt.pop_front(); _fall = -0.1
	for c: CanvasItem in [_hinten, _dinge, _vorn]: c.queue_redraw()
# --- Orte ---
static func hoehe(id: String) -> float: return PLATZ[id][1] * M
static func mitte(id: String) -> Vector2: var q: Array = PLATZ[id]; return (q[0] as Vector2) * M + Vector2(0, hoehe(id) * (0.5 if q.size() > 2 else -0.5))
## Welches Andenken steht hier? p in Bildpunkten des Grundbilds
func unter(p: Vector2) -> String:
	for id: String in da: if mitte(id).distance_to(p) < hoehe(id) * 0.55: return id
	return ""
# --- Malen ---
static func _schein(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
static func _flackern(t: float, i: float) -> float: return 0.6 + 0.2 * sin(t * 5.1 + i * 2.7) * sin(t * 2.3 + i) + 0.2 * sin(t * 1.3 + i * 1.9)
func _male_hinten(ci: CanvasItem) -> void:
	# Im Schacht: ziehender Nebel, und ab und zu faehrt weit hinten ein Licht vorbei
	for i in 7:
		var q := fposmod(_t * 0.028 + i / 7.0, 1.0); _schein(ci, Vector2(lerpf(800, 930, 0.5 + 0.5 * sin(i * 2.4)) + 26.0 * sin(_t * 0.3 + i), 590 - 170.0 * q) * M, (52.0 + 30.0 * q) * M, Color(0.55, 0.95, 0.95, 0.15 * sin(q * PI)))
	var f := fposmod(_t, 17.0) / 8.0; if f < 1.0 and not ruhig: var p := Vector2(938, lerpf(92, 372, f * f * (3.0 - 2.0 * f))) * M; _schein(ci, p, 46.0, Color(1.0, 0.75, 0.35, 0.5 * sin(f * PI))); ci.draw_circle(p, 4.0, Color(1.0, 0.9, 0.6, sin(f * PI)))
func _male_dinge(ci: CanvasItem) -> void:
	if "jost" in figuren: _lege(ci, "andenken/hellebarde", Vector2(985, 520) * M, 150.0 * M, -0.1)
	if "hedwig" in figuren: var w := 0.0 if ruhig else 0.05 * sin(_t * 1.25); var o := Vector2(540, 284) * M; ci.draw_line(o, o + Vector2(0, 30).rotated(w) * M, Color("c79a3f"), 2.5, true); var t := Stil.bild("ding/lot"); var g := t.get_size() * 46.0 * M / t.get_height(); ci.draw_set_transform(o, w); ci.draw_texture_rect(t, Rect2(Vector2(-g.x * 0.5, 28.0 * M), g), false, Color(0.92, 0.88, 0.85)); ci.draw_set_transform(Vector2.ZERO)
	for id: String in PLATZ:
		var kommt: bool = not _kommt.is_empty() and _kommt[0] == id; if not id in da and not (kommt and _fall > 0.0): continue
		var q: Array = PLATZ[id]; var m := mitte(id); var h := hoehe(id); var w := 0.0; var weg := Vector2.ZERO; var dehn := Vector2.ONE
		if kommt and _fall < 0.42: weg.y = -420.0 * (1.0 - pow(_fall / 0.42, 2.0)); w = 0.25 * (1.0 - _fall / 0.42)
		elif kommt: var a := _fall - 0.42; var s := sin(a * 22.0) * exp(-a * 6.0) * 0.16; dehn = Vector2(1.0 + s, 1.0 - s)
		if q.size() > 2 and id != "werkzeugbrett":     # haengt und pendelt um den Haken
			var o := (q[0] as Vector2) * M; w += 0.0 if ruhig or id == "sohlenglocke" else 0.035 * sin(_t * 1.1 + o.x); if id in ["goldkaefig"]: ci.draw_line(o + Vector2(0, -8) + weg, Vector2(o.x + 6.0, -20.0) + weg, Color("1c1714"), 3.0, true)
			ci.draw_set_transform(o + weg, w, dehn); _bild(ci, "andenken/" + id, Vector2(0, h * 0.5), h, _ton(id))
		else:
			if weg == Vector2.ZERO: _schein(ci, m + Vector2(0, h * 0.46), h * 0.5, Color(0.02, 0.02, 0.05, 0.45))
			ci.draw_set_transform(m + Vector2(0, h * 0.5) + weg, w, dehn); _bild(ci, "andenken/" + id, Vector2(0, -h * 0.5), h, _ton(id))
		ci.draw_set_transform(Vector2.ZERO); if weg == Vector2.ZERO: _regt(ci, id, m, h)
	if "pirmin" in figuren: for i in VOEGEL.size(): _vogel(ci, i)
	# Dampf ueber dem Topf
	for i in 9: var q := fposmod(_t * 0.17 + i / 9.0, 1.0); _schein(ci, (TOPF + Vector2(sin(q * 5.0 + i + _t * 0.4) * (4.0 + 12.0 * q), -4.0 - 92.0 * q)) * M, (9.0 + 17.0 * q) * M, Color(0.95, 0.9, 0.85, 0.34 * sin(q * PI) * (1.0 - q * 0.4)))
func _ton(id: String) -> Color: return Color(1.25, 1.2, 1.1) if id == zeigt else Color(0.9, 0.86, 0.85)
static func _bild(ci: CanvasItem, n: String, p: Vector2, h: float, f: Color) -> void: var t := Stil.bild(n); var g := t.get_size() * h / t.get_height(); ci.draw_texture_rect(t, Rect2(p - g * 0.5, g), false, f)
static func _lege(ci: CanvasItem, n: String, p: Vector2, h: float, w: float) -> void: ci.draw_set_transform(p, w); _bild(ci, n, Vector2.ZERO, h, Color(0.86, 0.84, 0.86)); ci.draw_set_transform(Vector2.ZERO)
## Kleine Eigenheiten der Andenken
func _regt(ci: CanvasItem, id: String, m: Vector2, h: float) -> void:
	match id:
		"grubenlampe": _schein(ci, m + Vector2(0, h * 0.12), h * 0.9, Color(1.0, 0.7, 0.3, 0.32 * _flackern(_t, 3.0)))
		"pilzglas": _schein(ci, m, h * 0.95, Color(0.3, 1.0, 0.85, 0.22 + 0.12 * sin(_t * 1.3)))
		"kleiner_meiler": for i in 5: var q := fposmod(_t * 0.13 + i * 0.2, 1.0); _schein(ci, m + Vector2(sin(q * 4.0 + i) * 9.0, -h * 0.5 - 80.0 * q), 9.0 + 20.0 * q, Color(0.75, 0.72, 0.8, 0.36 * sin(q * PI)))
		"brockenzahn": _schein(ci, m, h * 0.6, Color(1.0, 0.45, 0.12, 0.16 + 0.12 * sin(_t * 1.7)))
		"sternmodell", "goldhammer", "goldkaefig": var b := pow(maxf(sin(_t * 0.8 + h), 0.0), 30.0); if b > 0.03: _stern(ci, m + Vector2(h * 0.2, -h * 0.25), 15.0 * b, Color(1.0, 0.95, 0.75, b))
static func _stern(ci: CanvasItem, p: Vector2, g: float, c: Color) -> void: for v: Vector2 in [Vector2(1, 0), Vector2(0, 1)]: ci.draw_colored_polygon(PackedVector2Array([p + v * g, p + v.orthogonal() * g * 0.16, p - v * g, p - v.orthogonal() * g * 0.16]), c)
## Pirmins Voegel huepfen, drehen sich um und schlagen ab und zu mit den Fluegeln
func _vogel(ci: CanvasItem, i: int) -> void:
	var p: Vector2 = VOEGEL[i] * M; var z := fposmod(_t + i * 3.7, 9.0 + i * 1.3); var hops := absf(sin(z * 9.0)) * 7.0 if z < 0.7 else 0.0; var schlaegt := z > 5.0 and z < 5.5; if ruhig: hops = 0.0; schlaegt = false
	var art := "sitz" if not schlaegt else "auf" if fmod(z * 7.0, 1.0) < 0.5 else "ab"; var g: float = [62.0, 66.0, 70.0, 62.0][i]; var t := Stil.bild("vogel/%d_%s" % [[0, 2, 3, 7][i], art]); var links := int((_t + i * 5.0) / (6.0 + i)) % 2 == 0
	ci.draw_set_transform(p + Vector2(0, -hops), 0.0, Vector2(-1 if links else 1, 1)); ci.draw_texture_rect(t, Rect2(Vector2(-g * 0.5, -g * 0.75), Vector2(g, g)), false, Color(0.95, 0.92, 0.9)); ci.draw_set_transform(Vector2.ZERO)
## Alles Leuchtende liegt addierend ueber dem Bild
func _male_licht(ci: CanvasItem) -> void:
	for i in LATERNEN.size(): var f := _flackern(_t, i * 1.7); _schein(ci, LATERNEN[i] * M, (24.0 + 7.0 * f) * M, Color(1.0, 0.6, 0.2, 0.08 + 0.24 * f))
	var o := _flackern(_t * 1.6, 0.0); _schein(ci, OFEN * M, 74.0 * M * (0.9 + 0.15 * o), Color(1.0, 0.42, 0.1, 0.10 + 0.26 * o)); _schein(ci, (OFEN + Vector2(10, 90)) * M, 120.0 * M, Color(1.0, 0.45, 0.12, 0.05 + 0.12 * o))
	var l := _flackern(_t, 9.0); _schein(ci, LAMPE * M, 88.0 * M, Color(1.0, 0.7, 0.3, 0.10 + 0.12 * l))
	for i in 6: var q := fposmod(_t * (0.24 + i * 0.03) + i * 0.17, 1.0); ci.draw_circle((OFEN + Vector2(sin(i * 2.4 + _t) * 16.0, 10 - 80.0 * q)) * M, 2.2, Color(1.0, 0.65, 0.25, 0.8 * sin(q * PI)))
	# Glut laeuft durch die Adern
	for i in ADERN.size():
		var a: Array = ADERN[i]; var puls := 0.5 + 0.5 * sin(_t * 0.9 + i * 1.4); for k in a.size() - 1: _schein(ci, (a[k] as Vector2).lerp(a[k + 1], 0.5) * M, 44.0 * M, Color(1.0, 0.22, 0.08, 0.05 + 0.13 * puls))
		var z := fposmod(_t * 0.16 + i * 0.31, 1.0) * (a.size() - 1); var k := mini(int(z), a.size() - 2); _schein(ci, (a[k] as Vector2).lerp(a[k + 1], z - k) * M, 17.0 * M, Color(1.0, 0.75, 0.35, 0.6 * sin(z / (a.size() - 1) * PI)))
	# Lichtbahnen im Schacht
	for i in 3: var x := 830.0 + i * 46.0 + 14.0 * sin(_t * 0.17 + i * 2.0); var s := 0.05 + 0.03 * sin(_t * 0.4 + i * 1.7); ci.draw_polygon(PackedVector2Array([Vector2(x - 12, 74) * M, Vector2(x + 14, 74) * M, Vector2(x + 34, 330) * M, Vector2(x - 30, 330) * M]), PackedColorArray([Color(0.5, 1.0, 0.95, s * 1.7), Color(0.5, 1.0, 0.95, s * 1.7), Color(0.5, 1.0, 0.95, 0), Color(0.5, 1.0, 0.95, 0)]))
	for i in 14: var q := fposmod(_t * 0.03 + i * 0.137, 1.0); var p := Vector2(420.0 + 640.0 * fposmod(i * 0.618, 1.0) + 24.0 * sin(_t * 0.4 + i), 700.0 - 560.0 * q) * M; ci.draw_circle(p, 1.8, Color(1.0, 0.85, 0.55, 0.45 * sin(q * PI)))
