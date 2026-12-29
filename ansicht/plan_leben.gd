class_name PlanLeben
## Was sich auf dem Grubenplan regt, waehrend man ueberlegt: Laternen flackern, Pilze und Kristalle glimmen, die Glut unten atmet, ab und zu rollt die Lore,
## und je Gebiet laeuft, flattert, schwimmt oder treibt etwas durch die Schichten. Liegt unter Wegen und Knoten, die selbst ruhig bleiben.
## Alle Orte in Bildpunkten von kunst/ort/plan.jpg. Alles haengt nur an der Zeit t, nichts wird gemerkt. t = 0: alles steht still (Bildwackeln aus)
const LATERNEN := [Vector2(1305, 635), Vector2(177, 888), Vector2(1295, 1072), Vector2(208, 1318)]
const PILZE := [[Vector2(97, 1175), Color("5ff0cf")], [Vector2(1290, 1375), Color("ffb04a")]]
const KRISTALLE := [[Vector2(1412, 740), Color("5ff0cf")], [Vector2(1423, 998), Color("5ff0cf")], [Vector2(1420, 1190), Color("ffb04a")], [Vector2(103, 1357), Color("5ff0cf")], [Vector2(145, 1443), Color("c9a4ff")]]
const LORE := Vector2(1329, 1082)
const LORE_ALLE := 34.0               # Sekunden von einer Fahrt zur naechsten
## Oberkanten der Gesteinsschichten, dort laufen die Kaefer
const SCHICHTEN := [
	[Vector2(0, 378), Vector2(110, 380), Vector2(230, 410), Vector2(400, 370), Vector2(510, 352), Vector2(640, 385), Vector2(840, 442), Vector2(1000, 402), Vector2(1100, 378), Vector2(1210, 355), Vector2(1500, 395)],
	[Vector2(250, 498), Vector2(330, 478), Vector2(520, 468), Vector2(640, 490), Vector2(880, 550), Vector2(1030, 520), Vector2(1190, 475), Vector2(1400, 500)],
	[Vector2(360, 702), Vector2(510, 682), Vector2(680, 735), Vector2(930, 770), Vector2(1000, 745), Vector2(1180, 703), Vector2(1330, 725)],
	[Vector2(300, 920), Vector2(440, 915), Vector2(540, 905), Vector2(700, 965), Vector2(900, 985), Vector2(1000, 960), Vector2(1190, 915)],
	[Vector2(330, 1165), Vector2(520, 1130), Vector2(720, 1188), Vector2(1000, 1212), Vector2(1150, 1165), Vector2(1280, 1180)],
	[Vector2(400, 1375), Vector2(540, 1345), Vector2(720, 1400), Vector2(950, 1432), Vector2(1190, 1378), Vector2(1260, 1400)],
	[Vector2(330, 1520), Vector2(520, 1495), Vector2(830, 1585), Vector2(1000, 1560), Vector2(1200, 1538), Vector2(1330, 1600)],
]
const KAEFER := {"alter_mann": 9, "unterhollern": 4, "meer": 3, "himmel": 3}
## o = linke obere Ecke des Plans auf dem Schirm, m = Massstab, sicht = [oben, unten] des Fensters, ton = Farbe des Gebiets
static func male(ci: CanvasItem, o: Vector2, m: float, sicht: Vector2, ton: Color, zone: String, t: float) -> void:
	var da := func(p: Vector2, r: float) -> bool: var y := o.y + p.y * m; return y > sicht.x - r * m and y < sicht.y + r * m
	_lore(ci, o, m, ton, t, da); var w := Effekt.weich()
	for i in LATERNEN.size():
		var p: Vector2 = LATERNEN[i]; if not da.call(p, 130.0): continue
		var f := _flackern(t, i * 7.3); _schein(ci, w, o + p * m, 118.0 * m * (0.94 + 0.08 * f), Color(1.0, 0.66, 0.24, 0.16 + 0.24 * f)); _schein(ci, w, o + p * m, 34.0 * m, Color(1.0, 0.88, 0.5, 0.25 + 0.5 * f))
	for l: Array in [PILZE, KRISTALLE]:
		for i in l.size():
			var p: Vector2 = l[i][0]; if not da.call(p, 80.0): continue
			var a := 0.5 + 0.5 * sin(t * (0.8 + i * 0.13) + i * 2.1); _schein(ci, w, o + p * m, (62.0 + 12.0 * a) * m, Color(l[i][1], 0.14 + 0.30 * a))
			if l == KRISTALLE and t > 0.0: var b := pow(maxf(sin(t * 0.7 + i * 1.9), 0.0), 26.0); if b > 0.02: _funkeln(ci, o + (p + Vector2(4, -20)) * m, 13.0 * m * b, Color(1, 1, 1, b))
	if da.call(Vector2(750, 1880), 420.0): var a := 0.5 + 0.5 * sin(t * 0.85); for q: Array in [[Vector2(750, 1930), 520.0, 0.20], [Vector2(640, 1830), 260.0, 0.12], [Vector2(900, 1860), 240.0, 0.10]]: _schein(ci, w, o + q[0] * m, q[1] * m * (0.95 + 0.07 * a), Color(1.0, 0.30, 0.10, q[2] * (0.45 + 0.9 * a)))
	if t <= 0.0: return
	for i in 16:      # Funken aus der Glut
		var q := fposmod(t * (0.05 + 0.02 * _z(i, 1.0)) + _z(i, 2.0), 1.0); var p := Vector2(420 + 660 * _z(i, 3.0) + 26.0 * sin(t * 0.9 + i), 1960 - 420.0 * q); if da.call(p, 10.0): ci.draw_circle(o + p * m, (1.6 + 1.4 * _z(i, 4.0)) * m, Color(1.0, 0.55 + 0.3 * _z(i, 5.0), 0.25, 0.85 * sin(q * PI)))
	for i in int(KAEFER.get(zone, 5)): _kaefer(ci, o, m, i, t, da)
	match zone:
		"unterhollern": for i in 12: _motte(ci, o, m, i, t, da)
		"meer": for i in 5: _fische(ci, o, m, i, t, da)
		"himmel": for i in 34: _stern(ci, o, m, i, t, da)
		_: pass
static func _z(i: float, k: float) -> float: return Tinte.wuerfel(i, k) + 0.5
## 0 bis 1, meist oben, ab und zu ein Aussetzer
static func _flackern(t: float, s: float) -> float: return clampf(0.62 + 0.14 * sin(t * 7.1 + s) + 0.10 * sin(t * 12.7 + s * 2.0) + 0.14 * sin(t * 2.3 + s * 3.0) - 0.5 * pow(maxf(sin(t * 0.53 + s * 5.0), 0.0), 60.0) * (0.5 + 0.5 * sin(t * 31.0)), 0.0, 1.0)
static func _schein(ci: CanvasItem, w: Texture2D, p: Vector2, r: float, f: Color) -> void: ci.draw_texture_rect(w, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, f)
static func _funkeln(ci: CanvasItem, p: Vector2, r: float, f: Color) -> void: 
	var l := PackedVector2Array(); for i in 8: l.append(p + Vector2.from_angle(i * PI / 4.0) * (r if i % 2 == 0 else r * 0.16))
	if r > 1.0: ci.draw_colored_polygon(l, f)
## Steht meistens. Dann rollt sie nach rechts aus dem Bild und kommt nach einer Weile zurueck
static func lore_weg(t: float) -> float: var q := fposmod(t, LORE_ALLE); return 250.0 * (smoothstep(16.0, 21.0, q) - smoothstep(27.0, 33.0, q))
static func _lore(ci: CanvasItem, o: Vector2, m: float, ton: Color, t: float, da: Callable) -> void:
	if not da.call(LORE + Vector2(40, 30), 60.0): return
	var x := lore_weg(t); var faehrt := absf(lore_weg(t + 0.1) - x) > 0.3; var b := Stil.bild("ort/plan_lore"); var p := o + (LORE + Vector2(x, (absf(sin(x * 0.35)) * -1.2) if faehrt else 0.0)) * m; ci.draw_texture_rect(b, Rect2(p, b.get_size() * m), false, ton)
	if faehrt: for i in 3: var q := fposmod(t * 5.0 + i * 0.33, 1.0); ci.draw_circle(p + Vector2(20 + 34 * (i % 2) - 10.0 * q, 58 - 8.0 * q) * m, 1.3 * m, Color(1.0, 0.8, 0.4, 0.8 * (1.0 - q)))
## Punkt und Richtung auf einer Schicht, u = 0 bis 1
static func _auf(l: Array, u: float) -> Array:
	var lang := 0.0; for i in l.size() - 1: lang += (l[i] as Vector2).distance_to(l[i + 1])
	var s := u * lang; for i in l.size() - 1:
		var a: Vector2 = l[i]; var b: Vector2 = l[i + 1]; var d := a.distance_to(b); if s <= d or i == l.size() - 2: return [a.lerp(b, minf(s / d, 1.0)), (b - a).angle()]
		s -= d
	return [l[0], 0.0]
## Kaefer laufen ein Stueck, halten an, laufen weiter und kehren am Ende um
static func _kaefer(ci: CanvasItem, o: Vector2, m: float, i: int, t: float, da: Callable) -> void:
	var l: Array = SCHICHTEN[(i * 3 + 1) % SCHICHTEN.size()]; var w := t * (0.55 + 0.4 * _z(i, 11.0)) + 9.0 * _z(i, 12.0); var laeuft := 1.0 - cos(w); var u := fposmod((w - sin(w)) * 0.011 + _z(i, 13.0) * 2.0, 2.0); var hin := u < 1.0
	var q := _auf(l, u if hin else 2.0 - u); var p: Vector2 = q[0]; if not da.call(p, 12.0): return
	var g := (6.5 + 3.0 * _z(i, 14.0)) * m; var r: float = q[1] + (0.0 if hin else PI); var oben := Vector2.UP.rotated(q[1]); ci.draw_set_transform(o + p * m + oben * g * 0.5, r, Vector2(1.0, 1.0 if hin else -1.0)); var schwarz := Color(0.07, 0.05, 0.08, 0.95); var glanz: Color = [Color("4fd0b0"), Color("ff9a3c"), Color("b48cff")][i % 3]
	for n in 3: var x := (n - 1) * g * 0.55; var tritt := sin(t * 22.0 + n * 2.1) * 0.35 * g * minf(laeuft, 1.0); ci.draw_line(Vector2(x, 0), Vector2(x + tritt, g * 0.62), schwarz, maxf(1.0, g * 0.14), true)
	ci.draw_circle(Vector2(g * 0.95, -g * 0.05), g * 0.36, schwarz, true, -1.0, true); ci.draw_line(Vector2(g * 1.15, -g * 0.2), Vector2(g * 1.7, -g * (0.55 + 0.12 * sin(t * 6.0 + i))), schwarz, 1.0, true)
	var ruecken := PackedVector2Array(); for n in 11: var a := PI + PI * n / 10.0; ruecken.append(Vector2(cos(a) * g, sin(a) * g * 0.86 + g * 0.18))
	ci.draw_colored_polygon(ruecken, schwarz); ci.draw_arc(Vector2(-g * 0.05, g * 0.12), g * 0.62, PI * 1.12, PI * 1.6, 8, Color(glanz, 0.95), maxf(1.4, g * 0.24), true); ci.draw_set_transform(Vector2.ZERO)
## Motten taumeln um die Laternen
static func _motte(ci: CanvasItem, o: Vector2, m: float, i: int, t: float, da: Callable) -> void:
	var p: Vector2 = LATERNEN[i % 4]; if not da.call(p, 120.0): return
	var a := t * (1.1 + 0.8 * _z(i, 21.0)) * (1.0 if i % 2 == 0 else -1.0) + i * 2.4; var r := 26.0 + 34.0 * _z(i, 22.0) + 11.0 * sin(t * 3.1 + i * 1.7); var c := o + (p + Vector2(cos(a) * r * 1.25, sin(a * 1.3) * r * 0.8 + 5.0 * sin(t * 9.0 + i))) * m; var f := absf(sin(t * 16.0 + i)); var g := 6.0 * m
	for s: float in [-1.0, 1.0]: ci.draw_colored_polygon(PackedVector2Array([c, c + Vector2(s * g * (0.35 + 0.75 * f), -g * 0.9), c + Vector2(s * g * (0.45 + 0.6 * f), g * 0.45)]), Color("d8b98a"))
	ci.draw_line(c - Vector2(0, g * 0.45), c + Vector2(0, g * 0.5), Color("5a4030"), maxf(1.0, g * 0.25), true)
## Kleine Schwaerme ziehen quer durch den Fels, als waere er Wasser
static func _fische(ci: CanvasItem, o: Vector2, m: float, i: int, t: float, da: Callable) -> void:
	var hin := 1.0 if i % 2 == 0 else -1.0; var u := fposmod(t * (0.016 + 0.01 * _z(i, 31.0)) + _z(i, 32.0), 1.0); var y := 460.0 + i * 265.0; if not da.call(Vector2(0, y), 80.0): return
	for n in 6:
		var p := Vector2(-90 + 1680 * u + (_z(n, 33.0 + i) - 0.5) * 120.0, y + (_z(n, 34.0 + i) - 0.5) * 66.0 + 16.0 * sin(t * 0.7 + n * 0.8 + i)); if hin < 0.0: p.x = 1500 - p.x
		var g := (7.0 + 3.5 * _z(n, 35.0)) * m; var s := sin(t * 9.0 + n * 1.9) * 0.45; ci.draw_set_transform(o + p * m, 0.10 * sin(t * 0.7 + n), Vector2(hin, 1.0)); var f := Color(0.72, 0.96, 0.95, 0.55 + 0.3 * sin(t * 1.4 + n * 2.0) * 0.5)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(g * 1.3, 0), Vector2(g * 0.3, -g * 0.5), Vector2(-g * 0.8, 0), Vector2(g * 0.3, g * 0.5)]), f); ci.draw_colored_polygon(PackedVector2Array([Vector2(-g * 0.65, 0), Vector2(-g * 1.45, -g * (0.5 + s * 0.4)), Vector2(-g * 1.45, g * (0.5 - s * 0.4))]), Color(f, f.a * 0.8))
	ci.draw_set_transform(Vector2.ZERO)
## Sterne im Fels, die auf und ab glimmen, dazu selten eine Sternschnuppe
static func _stern(ci: CanvasItem, o: Vector2, m: float, i: int, t: float, da: Callable) -> void:
	var p := Vector2(60 + 1380 * _z(i, 41.0), 330 + 1300 * _z(i, 42.0)); if da.call(p, 20.0): var a := pow(0.5 + 0.5 * sin(t * (0.5 + 0.9 * _z(i, 43.0)) + i * 1.3), 3.0); _funkeln(ci, o + p * m, (3.0 + 6.0 * _z(i, 44.0)) * a * m, Color(1.0, 0.95, 0.75, 0.9 * a)); ci.draw_circle(o + p * m, 1.6 * m, Color(1, 1, 0.9, 0.25 + 0.6 * a))
	if i > 1: return
	var takt := t / 11.0 + i * 0.5; var q := fposmod(takt, 1.0) * 12.0; if q > 1.0: return
	var n := floorf(takt); var von := Vector2(200 + 900 * _z(n, 45.0 + i), 420 + 1000 * _z(n, 46.0 + i)); var bis := von + Vector2(380, 150) * q; if da.call(bis, 40.0): for k in 8: var c := von.lerp(bis, 1.0 - k * 0.07 * (1.0 - q * 0.3)); ci.draw_circle(o + c * m, (2.6 - k * 0.28) * m, Color(1.0, 0.95, 0.8, sin(q * PI) * (1.0 - k / 8.0)))
