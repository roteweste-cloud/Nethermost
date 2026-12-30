class_name PlanTiefe
## Der Grubenplan unterhalb der ersten Sohle: je Gebiet ein eigenes Gemaelde und je tiefer, desto seltsamer. Lichter brennen, Wasser und Sterne regen sich,
## und selten geschieht etwas, das man fast uebersieht: Ein Fenster geht aus, jemand mit rotem Schal steht da und ist dann weg, das Licht klopft dreimal kurz und einmal lang.
## Orte in Bildpunkten der 1500 x 2000 grossen Bilder. Alles haengt nur an der Zeit t. t = 0: alles steht still (Bildwackeln aus)
const FENSTER := {
	"unterhollern": [Vector2(200, 735), Vector2(284, 735), Vector2(1303, 1323), Vector2(1371, 1468)], "meer": [Vector2(1275, 690), Vector2(1203, 1516)],
	"himmel": [Vector2(197, 403), Vector2(313, 342), Vector2(342, 471), Vector2(168, 552), Vector2(1348, 316), Vector2(1171, 494), Vector2(1345, 494), Vector2(1439, 500), Vector2(1410, 613), Vector2(1281, 703)], "alt": [], "hart_unterhollern": [], "hart_meer": [], "hart_himmel": [], "hart_alt": []}
const ROT := Color(1.0, 0.22, 0.12)
const GRUEN := Color(0.82, 0.95, 0.42)
## Ort, Halbmesser, dazu die Farbe, wenn es nicht warm leuchtet. Mit hart_ faengt an, was ab der sechsten Sohle gilt
const LICHT := {
	"unterhollern": [[Vector2(226, 960), 230.0], [Vector2(1274, 980), 230.0], [Vector2(80, 1548), 150.0], [Vector2(242, 1603), 80.0]], "meer": [[Vector2(316, 542), 90.0], [Vector2(177, 1060), 150.0], [Vector2(413, 1445), 130.0], [Vector2(1268, 1116), 90.0], [Vector2(1074, 1297), 60.0], [Vector2(1345, 1652), 100.0]],
	"himmel": [[Vector2(458, 1190), 150.0], [Vector2(1113, 990), 120.0]], "alt": [[Vector2(255, 484), 130.0], [Vector2(1294, 1006), 170.0], [Vector2(135, 1570), 170.0]],
	"hart_unterhollern": [[Vector2(210, 613), 260.0, ROT], [Vector2(226, 1000), 200.0], [Vector2(1242, 1000), 210.0], [Vector2(97, 1581), 170.0], [Vector2(355, 1468), 150.0]], "hart_meer": [[Vector2(419, 558), 130.0, ROT], [Vector2(184, 1048), 160.0, GRUEN], [Vector2(1268, 1113), 90.0, GRUEN], [Vector2(1068, 1294), 70.0, GRUEN], [Vector2(742, 1903), 330.0, ROT]],
	"hart_himmel": [[Vector2(458, 1187), 140.0], [Vector2(1177, 1468), 230.0, ROT]], "hart_alt": [[Vector2(358, 316), 110.0], [Vector2(1294, 1016), 190.0, ROT], [Vector2(145, 1580), 150.0]]}
## Dieses Licht klopft: dreimal kurz, einmal lang
const KLOPFT := {"unterhollern": [Vector2(80, 1548), 190.0], "meer": [Vector2(1300, 548), 200.0], "himmel": [Vector2(458, 1190), 190.0], "alt": [Vector2(1294, 1006), 210.0], "hart_unterhollern": [Vector2(210, 613), 300.0], "hart_meer": [Vector2(1290, 548), 190.0], "hart_himmel": [Vector2(458, 1187), 190.0], "hart_alt": [Vector2(1294, 1016), 230.0]}
## Hier steht manchmal jemand: Fuesse, Hoehe
const JEMAND := {"unterhollern": [Vector2(262, 520), 78.0], "meer": [Vector2(1392, 1690), 84.0], "himmel": [Vector2(1150, 968), 74.0], "alt": [Vector2(196, 1690), 120.0], "hart_unterhollern": [Vector2(1355, 1008), 74.0], "hart_meer": [Vector2(1213, 1712), 74.0], "hart_himmel": [Vector2(1087, 990), 82.0], "hart_alt": [Vector2(194, 1690), 120.0]}
const SEESTERNE := [Vector2(503, 1890), Vector2(942, 1861), Vector2(1032, 1897), Vector2(613, 1813), Vector2(600, 1926), Vector2(1097, 1852)]
const UHR := Vector2(1287, 426)
const MOND := Vector2(1184, 1471)
const LID := Vector2(774, 1984)
const AUGE := Vector2(748, 1861)

## Welches Gemaelde. Der Alte Mann kommt ab der fuenften Sohle wieder und sieht dann anders aus
static func bild(zone: String, sohle: int) -> String: return "" if sohle <= 1 else ("hart_" if sohle > 5 else "") + ("alt" if zone == Zonen.LISTE[0] else zone)
## 0 auf der zweiten Sohle, 1 ab der achten
static func tief(sohle: int) -> float: return clampf((sohle - 2) / 6.0, 0.0, 1.0)
static func gespiegelt(sohle: int) -> bool: return sohle > 6 and sohle % 2 == 1
static func _z(i: float, k: float) -> float: return Tinte.wuerfel(i, k) + 0.5
## Wie sehr sich das Gestein hier gerade verzieht. In der Mitte, wo die Wege laufen, nie
static func zug(p: Vector2, sohle: int, t: float) -> Vector2:
	var k := clampf((sohle - 3) / 5.0, 0.0, 1.0); if k <= 0.0 or t <= 0.0: return Vector2.ZERO
	var rand := smoothstep(230.0, 560.0, absf(p.x - 750.0)); var aussen := 1.0 - smoothstep(600.0, 750.0, absf(p.x - 750.0)); return Vector2(20.0 * aussen * sin(p.y * 0.0061 + t * 0.21), 24.0 * sin(p.y * 0.0043 + p.x * 0.004 + t * 0.17)) * rand * k * (1.5 if sohle > 5 else 1.0)
static func male(ci: CanvasItem, o: Vector2, m: float, sicht: Vector2, zone: String, sohle: int, t: float) -> void:
	var n := bild(zone, sohle); var b := Stil.bild("ort/plan_" + n); var s := gespiegelt(sohle); var k := tief(sohle); var ort := func(p: Vector2) -> Vector2: var q := p + zug(p, sohle, t); return o + Vector2(1500.0 - q.x if s else q.x, q.y) * m
	# Bild in Kacheln, an den Raendern dunkler, je tiefer desto mehr
	const X := [0.0, 95.0, 190.0, 300.0, 520.0, 980.0, 1200.0, 1310.0, 1405.0, 1500.0]; const H := 80.0; var stich: Color = Color.WHITE.lerp(Color(0.86, 0.78, 0.98), k)
	for y in 25:
		var oben := y * H; if o.y + (oben + H + 30.0) * m < sicht.x or o.y + (oben - 30.0) * m > sicht.y: continue
		for x in X.size() - 1:
			var e := PackedVector2Array(); var u := PackedVector2Array(); var f := PackedColorArray()
			for q: Vector2 in [Vector2(X[x], oben), Vector2(X[x + 1], oben), Vector2(X[x + 1], oben + H), Vector2(X[x], oben + H)]:
				e.append(o + Vector2(1500.0 - q.x if s else q.x, q.y) * m if q.y == 0.0 or q.y == 2000.0 else ort.call(q)); u.append(q / Vector2(1500, 2000))
				var hell := 1.0 - (0.10 + 0.34 * k) * smoothstep(420.0, 750.0, absf(q.x - 750.0)); f.append(Color(stich.r * hell, stich.g * hell, stich.b * hell))
			ci.draw_polygon(e, f, u, b)
	var da := func(p: Vector2, r: float) -> bool: var y := o.y + p.y * m; return y > sicht.x - r * m and y < sicht.y + r * m
	var w := Effekt.weich(); var takt := 58.0 - 34.0 * k
	for i in LICHT[n].size(): var q: Array = LICHT[n][i]; if da.call(q[0], q[1]): var f := PlanLeben._flackern(t, i * 5.1); PlanLeben._schein(ci, w, ort.call(q[0]), q[1] * m, Color(q[2] if q.size() > 2 else Color(1.0, 0.70, 0.30), 0.05 + 0.15 * f))
	if t <= 0.0: return
	# Fenster gehen aus, eine Weile spaeter wieder an
	for i in FENSTER[n].size():
		var p: Vector2 = FENSTER[n][i]; if not da.call(p, 60.0): continue
		var q := fposmod(t / (takt * 0.7) + _z(i, 3.0 + sohle), 1.0); var aus := smoothstep(0.60, 0.605, q) * (1.0 - smoothstep(0.86, 0.865, q)); if aus > 0.0: PlanLeben._schein(ci, w, ort.call(p), 58.0 * m, Color(0.07, 0.05, 0.13, 0.85 * aus)); PlanLeben._schein(ci, w, ort.call(p), 58.0 * m, Color(0.07, 0.05, 0.13, 0.85 * aus))
		else: PlanLeben._schein(ci, w, ort.call(p), 62.0 * m, Color(1.0, 0.72, 0.3, 0.10 + 0.05 * sin(t * 1.3 + i * 2.0)))
	var kl: Array = KLOPFT[n]; if da.call(kl[0], kl[1]): var an := klopfen(fposmod(t, takt * 0.6)); if an > 0.0: PlanLeben._schein(ci, w, ort.call(kl[0]), kl[1] * m, Color(1.0, 0.86, 0.55, 0.55 * an))
	match n:
		"unterhollern":
			if da.call(UHR, 60.0): _uhr(ci, ort.call(UHR), 32.0 * m, t, Color("e9dcc0"))
			for i in 12: _motte(ci, ort.call(LICHT[n][i % 4][0]), m, i, t)
		"meer":
			for i in 5: PlanLeben._fische(ci, o, m, i, t, da)
			for i in SEESTERNE.size(): if da.call(SEESTERNE[i], 70.0): var a := 0.5 + 0.5 * sin(t * 0.8 + i * 1.7); PlanLeben._schein(ci, w, ort.call(SEESTERNE[i]), (46.0 + 14.0 * a) * m, Color(1.0, 0.78, 0.4, 0.12 + 0.28 * a))
			if da.call(KLOPFT[n][0], 100.0): _kegel(ci, ort.call(KLOPFT[n][0]), 620.0 * m, t * 0.22)
			for i in 26: var q := fposmod(t * (0.018 + 0.02 * _z(i, 5.0)) + _z(i, 6.0), 1.0); var p := Vector2(1500.0 * _z(i, 7.0) + 14.0 * sin(t * 1.4 + i), 1950.0 - 1500.0 * q); if da.call(p, 10.0): ci.draw_arc(o + p * m, (2.5 + 4.0 * _z(i, 8.0)) * m, 0.0, TAU, 10, Color(0.7, 0.95, 0.95, 0.38 * sin(q * PI)), 1.2, true)
			_auge(ci, ort.call(Vector2(364, 1103)), 10.0 * m, fposmod(t, takt), takt)
		"himmel":
			for i in 34: PlanLeben._stern(ci, o, m, i, t, da)
			for i in 3: var q := fposmod(t * 0.13 + i * 0.37, 1.0); var p := Vector2([610.0, 865.0, 760.0][i], 215.0 + 900.0 * q * q); if da.call(p, 12.0): ci.draw_circle(o + Vector2(1500.0 - p.x if s else p.x, p.y) * m, 3.4 * m, Color(0.55, 0.9, 0.92, 0.75 * (1.0 - q)), true, -1.0, true)
			if da.call(MOND, 170.0): var a := smoothstep(0.35, 0.45, fposmod(t / takt, 1.0)) * (1.0 - smoothstep(0.8, 0.9, fposmod(t / takt, 1.0))); var c: Vector2 = ort.call(MOND); for q: Array in [[-t * 0.35, 98.0, 7.0], [-t * 0.03 + 1.0, 64.0, 10.0]]: ci.draw_line(c, c + Vector2.from_angle(q[0]) * q[1] * m, Color(0.16, 0.10, 0.24, 0.72 * a), q[2] * m, true)
		"alt":
			if da.call(LID, 420.0):
				# Es liegt ruhig da. Manchmal, tief unten, wird der Spalt heller
				var a := 0.5 + 0.5 * sin(t * 0.42); var auf := pow(maxf(sin(t * TAU / (takt * 1.3)), 0.0), 12.0) * (0.35 + 0.65 * k); var c: Vector2 = ort.call(LID)
				for i in 13: var r := PI + PI * (i + 0.5) / 13.0; PlanLeben._schein(ci, w, c + Vector2.from_angle(r) * 318.0 * m, (54.0 + 34.0 * auf) * m, Color(1.0, 0.16, 0.10, (0.10 + 0.14 * a + 0.34 * auf) * sin((i + 0.5) / 13.0 * PI)))
			for i in 14: var q := fposmod(t * (0.03 + 0.02 * _z(i, 11.0)) + _z(i, 12.0), 1.0); var p := Vector2(120 + 1260 * _z(i, 13.0) + 30.0 * sin(t * 0.5 + i), 300 + 1500.0 * _z(i, 14.0) - 120.0 * q); if da.call(p, 8.0): ci.draw_circle(o + p * m, 2.2 * m, Color(1.0, 0.82, 0.55, 0.42 * sin(q * PI)))
		"hart_unterhollern":
			# Das Haus sieht her
			var q := fposmod(t / (takt * 0.8) + 0.3, 1.0); var a := smoothstep(0.55, 0.6, q) * (1.0 - smoothstep(0.80, 0.81, q)); if a > 0.0 and da.call(Vector2(1335, 1420), 160.0): for p: Vector2 in [Vector2(1248, 1426), Vector2(1419, 1410)]: PlanLeben._schein(ci, w, ort.call(p), 74.0 * m, Color(ROT, 0.75 * a)); PlanLeben._schein(ci, w, ort.call(p), 20.0 * m, Color(1.0, 0.75, 0.45, 0.9 * a))
			for i in 9: var p := Vector2(110 + 260 * _z(i, 61.0), 1800 + 170 * _z(i, 62.0)); if da.call(p, 30.0): var c: Vector2 = ort.call(p); var l := (14.0 + 26.0 * _z(i, 63.0)) * m; ci.draw_line(c - Vector2(l, 0), c + Vector2(l, 0), Color(1.0, 0.62, 0.25, 0.40 * pow(0.5 + 0.5 * sin(t * 1.1 + i * 1.9), 2.0)), 3.0 * m, true)
		"hart_meer":
			for i in 18:      # Augen im Tang: paarweise, blinzeln, und manchmal sind alle auf einmal zu
				var p := Vector2(50 + 350 * _z(i, 64.0), 1370 + 350 * _z(i, 65.0)); if not da.call(p, 20.0): continue
				var a := (1.0 if sin(t * (0.5 + 0.4 * _z(i, 66.0)) + i * 2.3) > -0.82 else 0.0) * (0.0 if fposmod(t, takt) < 2.2 else 1.0); var c: Vector2 = ort.call(p); if a > 0.0: for d: float in [-1.0, 1.0]: PlanLeben._schein(ci, w, c + Vector2(d * 9.0 * m, 0), 11.0 * m, Color(GRUEN, 0.55)); ci.draw_circle(c + Vector2(d * 9.0 * m, 0), 2.6 * m, Color("f2f7c0"), true, -1.0, true)
			_kegel(ci, ort.call(KLOPFT[n][0]), 700.0 * m, t * 0.31, GRUEN)
			# Etwas unvorstellbar Grosses zieht durch die Mitte
			var q := fposmod(t / (takt * 1.4), 1.0) * 2.6; if q < 1.0: var x := lerpf(-500.0, 2000.0, q); for i in 7: PlanLeben._schein(ci, w, o + Vector2(x - i * 150.0, 880.0 + 40.0 * sin(t * 0.5 - i * 0.6)) * m, (330.0 - i * 34.0) * m, Color(0.0, 0.02, 0.05, 0.34))
		"hart_himmel":
			for i in 24: PlanLeben._stern(ci, o, m, i, t, da)
			for i in 26:      # das Facettenauge: Lichter laufen in Wellen darueber
				var d := Vector2.from_angle(i * 2.4) * 205.0 * sqrt((i + 0.5) / 26.0); var p := Vector2(203, 532) + d; if p.x > 8.0 and da.call(p, 30.0): PlanLeben._schein(ci, w, ort.call(p), 34.0 * m, Color(ROT, 0.75 * pow(maxf(sin(t * 1.3 - d.length() * 0.022), 0.0), 5.0)))
			if da.call(Vector2(1268, 516), 150.0): for i in 16: var q := fposmod(t * 0.11 + _z(i, 67.0), 1.0); ci.draw_circle(ort.call(Vector2(1268, 516) + Vector2.from_angle(q * 9.0 + i * 1.7) * 190.0 * (1.0 - q)), 3.2 * m * (1.0 - q * 0.6), Color(0.86, 0.80, 1.0, 0.7 * sin(q * PI)), true, -1.0, true)
		"hart_alt":
			if da.call(AUGE, 330.0): _lid(ci, ort, m, t, k)
	# Jemand mit rotem Schal. Sieht her, rueckt nicht naeher, ist weg
	var je: Array = JEMAND[n]; var q := fposmod(t / takt + 0.55, 1.0); if da.call(je[0], je[1]): var a := smoothstep(0.0, 0.05, q) * (1.0 - smoothstep(0.13, 0.145, q)); if a > 0.0: _jemand(ci, ort.call(je[0]), je[1] * m, a * 0.92, -1.0 if s else 1.0, t)
## 0 bis 1: dreimal kurz, einmal lang
static func klopfen(q: float) -> float:
	for l: Array in [[1.0, 0.16], [1.45, 0.16], [1.9, 0.16], [2.45, 0.75]]: if q > l[0] and q < l[0] + l[1] + 0.12: return minf(1.0, (l[0] + l[1] + 0.12 - q) / 0.12)
	return 0.0
static func _jemand(ci: CanvasItem, p: Vector2, h: float, a: float, s: float, t: float) -> void:
	var f := Color(0.10, 0.06, 0.14, a); var l := PackedVector2Array(); for q: Vector2 in [Vector2(-0.13, 0), Vector2(-0.17, -0.45), Vector2(-0.14, -0.74), Vector2(-0.05, -0.80), Vector2(0.05, -0.80), Vector2(0.14, -0.74), Vector2(0.17, -0.45), Vector2(0.13, 0)]: l.append(p + q * h)
	ci.draw_colored_polygon(l, f); ci.draw_circle(p + Vector2(0, -0.89) * h, 0.10 * h, f, true, -1.0, true); var rot := Color(0.86, 0.17, 0.13, a); ci.draw_line(p + Vector2(-0.12, -0.77) * h, p + Vector2(0.12, -0.77) * h, rot, 0.08 * h, true)
	var schal := PackedVector2Array(); for i in 6: schal.append(p + Vector2(s * (0.10 + i * 0.055), -0.76 + i * 0.035 + 0.02 * sin(t * 2.0 - i * 0.9)) * h)
	ci.draw_polyline(schal, rot, 0.06 * h, true)
## Laeuft rueckwaerts
static func _uhr(ci: CanvasItem, p: Vector2, r: float, t: float, f: Color) -> void:
	ci.draw_circle(p, r, f, true, -1.0, true); var tinte := Color("2a1c33"); for i in 12: var d := Vector2.from_angle(i * TAU / 12.0); ci.draw_line(p + d * r * 0.78, p + d * r * 0.93, tinte, maxf(1.0, r * 0.07), true)
	ci.draw_line(p, p + Vector2.from_angle(-t * 0.25) * r * 0.72, tinte, maxf(1.2, r * 0.09), true); ci.draw_line(p, p + Vector2.from_angle(-t * 0.021 - 1.0) * r * 0.46, tinte, maxf(1.5, r * 0.13), true)
static func _motte(ci: CanvasItem, c0: Vector2, m: float, i: int, t: float) -> void:
	var a := t * (1.1 + 0.8 * _z(i, 21.0)) * (1.0 if i % 2 == 0 else -1.0) + i * 2.4; var r := 30.0 + 40.0 * _z(i, 22.0); var c := c0 + Vector2(cos(a) * r * 1.25, sin(a * 1.3) * r * 0.8) * m; var g := 6.0 * m * (0.35 + 0.75 * absf(sin(t * 16.0 + i)))
	for s: float in [-1.0, 1.0]: ci.draw_colored_polygon(PackedVector2Array([c, c + Vector2(s * g, -5.4 * m), c + Vector2(s * g, 2.7 * m)]), Color("d8b98a"))
## Lichtkegel des Leuchtturms, wandert langsam hin und her
static func _kegel(ci: CanvasItem, p: Vector2, r: float, t: float, f := Color(1.0, 0.86, 0.55)) -> void:
	var w := PI + 0.42 * sin(t); for s: float in [0.0, PI]: ci.draw_polygon(PackedVector2Array([p, p + Vector2.from_angle(w + s - 0.10) * r, p + Vector2.from_angle(w + s + 0.10) * r]), PackedColorArray([Color(f, 0.22), Color(f, 0.0), Color(f, 0.0)]))
## Der Wal schlaeft. Meistens
static func _auge(ci: CanvasItem, p: Vector2, r: float, q: float, takt: float) -> void:
	var auf := smoothstep(takt * 0.5, takt * 0.5 + 1.6, q) * (1.0 - smoothstep(takt * 0.5 + 5.0, takt * 0.5 + 6.2, q)); if auf < 0.03: return
	var l := PackedVector2Array(); for i in 16: var a := i * TAU / 16.0; l.append(p + Vector2(cos(a) * r, sin(a) * r * 0.62 * auf))
	ci.draw_colored_polygon(l, Color("f0b850")); ci.draw_circle(p + Vector2(r * 0.15, 0), r * 0.36 * auf, Color("160d22"), true, -1.0, true)
## Das Auge ganz unten. Es blinzelt, und danach glueht es kurz heller
static func _lid(ci: CanvasItem, ort: Callable, m: float, t: float, _k: float) -> void:
	var q := fposmod(t, 9.5); var zu := smoothstep(0.0, 0.22, q) * (1.0 - smoothstep(0.42, 0.85, q)); var glut := 0.5 + 0.5 * sin(t * 0.9) + 1.6 * smoothstep(0.6, 0.9, q) * exp(-maxf(q - 0.9, 0.0) * 1.2)
	PlanLeben._schein(ci, Effekt.weich(), ort.call(AUGE), 260.0 * m, Color(ROT, 0.10 + 0.13 * glut)); if zu < 0.02: return
	var l := PackedVector2Array(); var kante := PackedVector2Array()
	for i in 21: var x := -1.0 + i * 0.1; l.append(ort.call(AUGE + Vector2(x * 268.0, -118.0 * (1.0 - x * x) - 6.0)))
	for i in 21: var x := 1.0 - i * 0.1; var p: Vector2 = ort.call(AUGE + Vector2(x * 268.0, lerpf(-118.0, 122.0, zu) * (1.0 - x * x))); kante.append(p); if i > 0 and i < 20: l.append(p)
	ci.draw_colored_polygon(l, Color("2b1827")); ci.draw_polyline(kante, Color("120812"), 9.0 * m, true)
## Im Kampf: Weit hinten zieht ab und zu ein Schatten vorbei, und tief unten sehen zwei Lichter her
static func kampf(ci: CanvasItem, sohle: int, t: float) -> void:
	if sohle <= 1 or t <= 0.0: return
	var k := tief(sohle); var w := Effekt.weich(); var takt := 46.0 - 20.0 * k; var q := fposmod(t / takt + 0.2, 1.0) * 5.0; var a := 0.20 + 0.22 * k
	if q < 1.0: var x := lerpf(1500.0, 420.0, q) if int(t / takt + 0.2) % 2 == 0 else lerpf(420.0, 1500.0, q); for i in 3: ci.draw_texture_rect(w, Rect2(x - 190 + i * 60, 170 + 14.0 * sin(t * 0.8 + i), 260, 330), false, Color(0.02, 0.01, 0.06, a * sin(q * PI)))
	if sohle < 3: return
	var b := fposmod(t / takt + 0.65, 1.0) * takt; var n := floorf(t / takt + 0.65); var auf := smoothstep(0.0, 1.2, b) * (1.0 - smoothstep(5.0, 5.2, b)) * (0.0 if absf(b - 2.6) < 0.09 else 1.0); if auf <= 0.0: return
	var p := Vector2(620 + 180 * _z(n, 51.0), 250 + 60 * _z(n, 52.0)); for s: float in [-1.0, 1.0]: ci.draw_texture_rect(w, Rect2(p + Vector2(s * 9.0 - 8.0, -8.0), Vector2(16, 16)), false, Color(1.0, 0.80, 0.45, 0.40 * auf)); ci.draw_circle(p + Vector2(s * 9.0, 0), 1.7, Color(1.0, 0.92, 0.7, 0.75 * auf), true, -1.0, true)
