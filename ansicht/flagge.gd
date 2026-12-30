class_name Flagge
## Grubenmarken mit Flagge: rund, emailliert, in Messing gefasst. Alles gezeichnet, damit sie in jeder Groesse scharf bleiben.
## Masse der Flaechen in Radien, die Marke reicht von -1 bis 1. Jede Flaeche wird einmal auf den Kreis zugeschnitten
static var _flaechen := {}
static func _kreis(r: float, n := 48) -> PackedVector2Array:
	var o := PackedVector2Array(); for i in n: o.append(Vector2.from_angle(TAU * i / n) * r)
	return o
static func _eck(x: float, y: float, b: float, h: float) -> PackedVector2Array: return PackedVector2Array([Vector2(x, y), Vector2(x + b, y), Vector2(x + b, y + h), Vector2(x, y + h)])
static func _stern(c: Vector2, r: float, dreh := -PI * 0.5) -> PackedVector2Array:
	var o := PackedVector2Array(); for i in 10: o.append(c + Vector2.from_angle(dreh + i * PI / 5.0) * (r if i % 2 == 0 else r * 0.40))
	return o
## Band durch die Mitte, b breit, um v zur Seite versetzt
static func _band(w: float, b: float, v := 0.0) -> PackedVector2Array:
	var l := Vector2.from_angle(w); var q := l.orthogonal(); return PackedVector2Array([-l * 2.0 + q * (v - b), l * 2.0 + q * (v - b), l * 2.0 + q * (v + b), -l * 2.0 + q * (v + b)])
static func _male(s: String) -> Array:
	match s:
		"de": return [[_eck(-1, -1, 2, 0.67), "1d1a1c"], [_eck(-1, -0.33, 2, 0.66), "c8202a"], [_eck(-1, 0.33, 2, 0.67), "f2b62e"]]
		"ru": return [[_eck(-1, -1, 2, 0.67), "f1ede4"], [_eck(-1, -0.33, 2, 0.66), "2450a0"], [_eck(-1, 0.33, 2, 0.67), "c92a2c"]]
		"es": return [[_eck(-1, -1, 2, 2), "b9222b"], [_eck(-1, -0.5, 2, 1), "f4bd2f"], [_eck(-0.58, -0.24, 0.36, 0.34), "a8322c"], [PackedVector2Array([Vector2(-0.58, 0.10), Vector2(-0.22, 0.10), Vector2(-0.40, 0.30)]), "a8322c"], [_eck(-0.55, -0.36, 0.30, 0.08), "c9862a"]]
		"zh":
			var o := [[_eck(-1, -1, 2, 2), "cf2a26"], [_stern(Vector2(-0.30, -0.08), 0.42), "f8d24a"]]
			for p: Vector2 in [Vector2(0.24, -0.52), Vector2(0.48, -0.24), Vector2(0.48, 0.12), Vector2(0.24, 0.38)]: o.append([_stern(p, 0.15, (Vector2(-0.30, -0.08) - p).angle()), "f8d24a"])
			return o
		"pt": return [[_eck(-1, -1, 2, 2), "1f9447"], [PackedVector2Array([Vector2(0, -0.70), Vector2(0.88, 0), Vector2(0, 0.70), Vector2(-0.88, 0)]), "f6cf3a"], [_kreis(0.40), "27418f"], ["bogen", "f1ede4"]]
	var w := 0.62; return [[_eck(-1, -1, 2, 2), "24407f"], [_band(w, 0.19), "f1ede4"], [_band(-w, 0.19), "f1ede4"], [_band(w, 0.065), "c5262f"], [_band(-w, 0.065), "c5262f"], [_band(0, 0.33), "f1ede4"], [_band(PI * 0.5, 0.33), "f1ede4"], [_band(0, 0.19), "c5262f"], [_band(PI * 0.5, 0.19), "c5262f"]]
static func _teile(s: String) -> Array:
	if _flaechen.has(s): return _flaechen[s]
	var o := []
	for q: Array in _male(s):
		if q[0] is String:
			var b := PackedVector2Array(); for i in 13: b.append(Vector2(0, 0.95) + Vector2.from_angle(lerpf(-PI * 0.5 - 0.40, -PI * 0.5 + 0.40, i / 12.0)))
			o.append([b, Color(q[1]), true])
		else:
			for p: PackedVector2Array in Geometry2D.intersect_polygons(q[0], _kreis(1.0)): o.append([p, Color(q[1]), false])
	_flaechen[s] = o; return o
## c = Mitte, r = Radius mit Fassung, licht = Helligkeit, an = gerade gewaehlt
static func marke(ci: CanvasItem, s: String, c: Vector2, r: float, licht := 1.0, an := false) -> void:
	var l := Color(licht, licht, licht); var i := r * 0.86; var auf := Transform2D(0.0, Vector2(i, i), 0.0, c)
	ci.draw_circle(c + Vector2(0, r * 0.10), r * 1.08, Color(0, 0, 0, 0.45), true, -1.0, true); ci.draw_circle(c, r, Color("5b3c17") * l, true, -1.0, true); ci.draw_circle(c, r * 0.96, (Color("ffd98a") if an else Color("c8963f")) * l, true, -1.0, true); ci.draw_circle(c, r * 0.89, Color("4a3012") * l, true, -1.0, true)
	for q: Array in _teile(s):
		if q[2]: ci.draw_polyline(auf * (q[0] as PackedVector2Array), q[1] * l, r * 0.10, true)
		else: ci.draw_colored_polygon(auf * (q[0] as PackedVector2Array), q[1] * l)
	ci.draw_arc(c, i, 0.0, TAU, 48, Color(0.10, 0.06, 0.03, 0.55), maxf(r * 0.07, 1.0), true); ci.draw_arc(c, r * 0.95, PI * 1.05, PI * 1.72, 20, Color(1, 0.96, 0.82, 0.75 * licht), maxf(r * 0.05, 1.0), true)      # Glanz auf dem Messing
	ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(i * 0.85, i * 0.95), Vector2(i * 1.2, i * 0.95)), false, Color(1, 1, 1, 0.34 * licht))      # und auf dem Email
