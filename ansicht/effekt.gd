class_name Effekt
extends Node2D
## Splitter, Funken, Staub, Schockringe, Risse und Zahlen. Eine Liste einfacher Teilchen, gezeichnet in einem Rutsch.
## Die Schwester `hell` zeichnet alles Leuchtende addierend darueber.
var hell: Effekt
var _t: Array[Dictionary] = []
static var _weich: Texture2D

static func neu() -> Effekt:
	var e := Effekt.new(); e.hell = Effekt.new(); var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; e.hell.material = m; e.add_child(e.hell); return e
static func weich() -> Texture2D:
	if _weich == null: var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.35, Color(1, 1, 1, 0.6)); var t := GradientTexture2D.new(); t.gradient = g; t.width = 128; t.height = 128; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5); _weich = t
	return _weich
func anzahl() -> int: return _t.size() + (hell._t.size() if hell else 0)
func dazu(q: Dictionary) -> void:
	if _t.size() > 420: _t.pop_front()
	q.t = -q.get("ab", 0.0); q.p0 = q.p; _t.append(q)

func splitter(p: Vector2, f: Color, n: int, kraft := 320.0, weit := 22.0, richtung := 0.0) -> void:
	for i in n:
		var w := randf() * TAU; var g := randf_range(4.0, 13.0); var e := PackedVector2Array()
		var m := randi_range(3, 5); for k in m: e.append(Vector2.from_angle(TAU * k / m + randf_range(-0.4, 0.4)) * g * randf_range(0.6, 1.2))
		dazu({"art": "splitter", "p": p + Vector2.from_angle(w) * randf() * weit, "v": Vector2.from_angle(w) * kraft * randf_range(0.3, 1.0) + Vector2(richtung * kraft * 0.7, -kraft * 0.35), "g": 980.0, "d": randf_range(0.45, 0.85), "f": f.lightened(randf_range(-0.0, 0.3)).darkened(randf_range(0.0, 0.35)), "form": e, "r": randf() * TAU, "vr": randf_range(-9, 9)})
func funken(p: Vector2, n: int, kraft := 460.0, f := Color(1.0, 0.62, 0.22)) -> void:
	for i in n: hell.dazu({"art": "funke", "p": p, "v": Vector2.from_angle(randf() * TAU) * kraft * randf_range(0.25, 1.0), "g": 520.0, "d": randf_range(0.18, 0.5), "f": f, "gr": randf_range(1.5, 3.2)})
func wolke(p: Vector2, n: int, f: Color, weit := 40.0, gr := 60.0, hoch := 30.0) -> void:
	for i in n: dazu({"art": "wolke", "p": p + Vector2(randf_range(-weit, weit), randf_range(-weit, weit) * 0.6), "v": Vector2(randf_range(-50, 50), randf_range(-hoch, 4)), "g": 0.0, "d": randf_range(0.5, 1.1), "f": f, "gr": gr * randf_range(0.6, 1.2)})
func glanz(p: Vector2, f: Color, gr := 160.0, d := 0.3) -> void: hell.dazu({"art": "glanz", "p": p, "v": Vector2.ZERO, "g": 0.0, "d": d, "f": f, "gr": gr})
func ring(p: Vector2, f: Color, gr := 160.0, d := 0.35, dick := 12.0) -> void: hell.dazu({"art": "ring", "p": p, "v": Vector2.ZERO, "g": 0.0, "d": d, "f": f, "gr": gr, "dick": dick, "r": randf() * TAU})
## Gluehende Risse, die von p aus nach aussen laufen
func risse(p: Vector2, n: int, lang := 80.0, d := 0.55) -> void:
	for i in n:
		var w := TAU * i / n + randf_range(-0.35, 0.35); var l := PackedVector2Array([Vector2.ZERO]); var q := Vector2.ZERO
		for k in 5: w += randf_range(-0.6, 0.6); q += Vector2.from_angle(w) * lang / 5.0 * randf_range(0.7, 1.2); l.append(q)
		hell.dazu({"art": "riss", "p": p, "v": Vector2.ZERO, "g": 0.0, "d": d * randf_range(0.8, 1.2), "f": Color(1.0, 0.36, 0.12), "form": l})
## stufe 1 bis 3 = schwerer Treffer: springt weiter auf, federt nach und bleibt laenger stehen
func zahl(p: Vector2, s: String, f: Color, gr := 34, bild := "", ab := 0.0, stufe := 0) -> void:
	dazu({"art": "zahl", "p": p + Vector2(randf_range(-10, 10), 0), "v": Vector2(randf_range(-22, 22), -150 + stufe * 14), "g": 230.0 - stufe * 30, "d": 0.95 + stufe * 0.16, "stufe": stufe, "f": f, "gr": gr, "s": s, "bild": bild, "ab": ab})
## Lichtbuendel nach oben, fuer Truhen und frisch Geschaerftes
func strahl(p: Vector2, f: Color, d := 0.9) -> void: for i in 7: hell.dazu({"art": "strahl", "p": p, "v": Vector2.ZERO, "g": 0.0, "d": d * randf_range(0.8, 1.2), "f": f, "gr": randf_range(240, 420), "w": randf_range(-0.75, 0.75), "ab": randf_range(0.0, 0.12)})
## Zerlegt ein Bild in Scherben, die auseinanderfallen. r = Feld auf der Buehne
func scherben(t: Texture2D, r: Rect2, richtung := 1.0, nx := 7, ny := 8, kraft := 1.0) -> void:
	var e := []; for y in ny + 1: for x in nx + 1: e.append(Vector2(clampf((x + (randf_range(-0.32, 0.32) if x > 0 and x < nx else 0.0)) / nx, 0, 1), clampf((y + (randf_range(-0.32, 0.32) if y > 0 and y < ny else 0.0)) / ny, 0, 1)))
	for y in ny: for x in nx:
		var i := y * (nx + 1) + x; var u := PackedVector2Array([e[i], e[i + 1], e[i + nx + 2], e[i + nx + 1]]); var m := (u[0] + u[1] + u[2] + u[3]) * 0.25; var form := PackedVector2Array(); for q in u: form.append((q - m) * r.size)
		var aus := (m - Vector2(0.5, 0.65)); dazu({"art": "scherbe", "p": r.position + m * r.size, "v": (Vector2(aus.x * 420 + richtung * randf_range(40, 190), aus.y * 330 - randf_range(40, 230))) * kraft, "g": 900.0, "d": randf_range(0.55, 1.0), "ab": randf_range(0.0, 0.07), "f": Color.WHITE, "form": form, "uv": u, "tex": t, "r": 0.0, "vr": randf_range(-5, 5)})

func _process(d: float) -> void:
	if _t.is_empty(): return
	var weg := false
	for q in _t:
		q.t += d; if q.t < 0.0: continue
		q.v.y += q.g * d; q.p += q.v * d; if q.has("vr"): q.r += q.vr * d
		if q.art in ["wolke", "funke"]: q.v *= exp(-2.2 * d)
		if q.t >= q.d: weg = true
	if weg: _t = _t.filter(func(q: Dictionary) -> bool: return q.t < q.d)
	queue_redraw()
func _draw() -> void:
	for q in _t:
		if q.t < 0.0:
			if q.art == "scherbe": draw_set_transform(q.p); draw_polygon(q.form, PackedColorArray([q.f]), q.uv, q.tex)
			continue
		var k: float = q.t / q.d; var f: Color = q.f; draw_set_transform(q.p, q.get("r", 0.0))
		match q.art:
			"splitter": f.a *= 1.0 - k * k; draw_colored_polygon(q.form, f)
			"scherbe": f.a = 1.0 - k * k * k; f = f.darkened(k * 0.5); draw_polygon(q.form, PackedColorArray([f]), q.uv, q.tex)
			"funke": f.a *= 1.0 - k; draw_line(Vector2.ZERO, -q.v * 0.035, f, q.gr, true)
			"wolke": var g: float = q.gr * (0.6 + k * 0.9); f.a *= sin(minf(k * 1.25 + 0.12, 1.0) * PI) * 0.55; draw_texture_rect(weich(), Rect2(-g, -g, g * 2, g * 2), false, f)
			"strahl": var g: float = q.gr * minf(k * 4.0, 1.0); f.a *= (1.0 - k) * 0.5; var r := Vector2.from_angle(-PI * 0.5 + q.w); var s := r.orthogonal() * g * 0.13; draw_polygon(PackedVector2Array([Vector2.ZERO, r * g + s, r * g - s]), PackedColorArray([f, Color(f, 0.0), Color(f, 0.0)]))
			"glanz": var g: float = q.gr * (0.75 + k * 0.4); f.a *= (1.0 - k) * (1.0 - k); draw_texture_rect(weich(), Rect2(-g, -g, g * 2, g * 2), false, f)
			"ring":
				var g: float = q.gr * (1.0 - pow(1.0 - k, 3.0)); f.a *= 1.0 - k; var n := 10 if q.gr < 200.0 else 72; var l := PackedVector2Array(); for i in n + 1: l.append(Vector2.from_angle(TAU * i / n) * g * (1.0 if i % 2 or n > 10 else 0.9))      # kleine Ringe kantig wie Fels, grosse rund
				draw_polyline(l, f, q.dick * (1.0 - k) + 1.0, true)
			"riss":
				var bis := clampi(ceili(k * 14.0) + 1, 2, q.form.size()); var l: PackedVector2Array = q.form.slice(0, bis); f.a *= 1.0 - k * k; draw_polyline(l, f, 7.0 * (1.0 - k * 0.6), true); draw_polyline(l, Color(1.0, 0.85, 0.45, f.a), 2.5 * (1.0 - k * 0.5), true)
			"zahl":
				var s: float = 1.0 + (0.7 + 0.45 * q.stufe) * maxf(1.0 - q.t * 9.0, 0.0) + (0.10 * q.stufe * sin(q.t * 34.0) * exp(-q.t * 7.0)); f.a *= 1.0 - smoothstep(0.65, 1.0, k); draw_set_transform(q.p, 0.0, Vector2(s, s)); var x := 0.0
				if q.bild != "": x = q.gr * 0.42; Stil.symbol(self, q.bild, Vector2(-Stil.breite(q.s, q.gr, "zahl") * 0.5 - q.gr * 0.18, -q.gr * 0.3), q.gr * 1.0, Color(1, 1, 1, f.a))
				Stil.zeile(self, Vector2(x, 0), q.s, q.gr, f, "zahl", 0, maxi(q.gr / 5, 5))
	draw_set_transform(Vector2.ZERO)
