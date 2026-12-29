class_name Tinte
## Handschrift, die lebt: Woerter sitzen schief, werden bei Unruhe zu einzelnen zittrigen Buchstaben, dazu Gestrichenes, Eingekreistes, Kleckse und Flecken.
## stimmung = [Anfang, Ende] einer Seite, 0 ordentlich, 1 hastig, 2 gehetzt, 3 verstoert. Alles haengt nur an Wortnummer, Saat und zeit, nichts muss gemerkt werden.
const TEMPO := 26.0                   # Woerter je Sekunde, wenn eine neue Seite sich selbst schreibt
static func wuerfel(i: float, k: float) -> float: return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0) - 0.5
static var _worte := {}
## [[Wort, x, Breite, x jedes Buchstabens], ...]
static func worte(z: String, f: Font, gr: int) -> Array:
	var k := [z, f.get_instance_id(), gr].hash(); if _worte.has(k): return _worte[k]
	var o := []; var bis := ""
	for w: String in z.split(" "):
		var x := f.get_string_size(bis, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var b := PackedFloat32Array(); for i in w.length(): b.append(f.get_string_size(w.left(i), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x)
		o.append([w, x, f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x, b]); bis += w + " "
	if _worte.size() > 600: _worte.clear()
	_worte[k] = o; return o
static func nackt(w: String) -> String: return w.lstrip("„(").rstrip(".,:;!?“)")
## Stellen, an denen die Wortfolge s in l steht: [erstes Wort, Anzahl], leer = kommt nicht vor
static func finde(l: Array, s: String) -> Array:
	var q := Array(s.split(" ")).map(nackt)
	for i in l.size() - q.size() + 1:
		var da := true; for j in q.size(): if nackt(l[i + j]) != q[j]: da = false; break
		if da: return [i, q.size()]
	return []
## Schreibt gesetzte Zeilen (Buchsatz.setze). wer = [[Schrift, Farbe, Stimmung], ...] je Abschnitt. geschrieben = Sekunden seit dem Aufschlagen (gross = steht schon da), marken = [[streich|unter|kreis, Wortfolge], ...]
static func satz(ci: CanvasItem, lage: Transform2D, p: Vector2, zeilen: Array, wer: Array, marken: Array, saat: float, zeit: float, geschrieben: float, breite := 330.0) -> void:
	var flach := []; var je := []; je.resize(wer.size()); je.fill(0); for z: Array in zeilen: if z[0] != "": var q: PackedStringArray = z[0].split(" "); flach.append_array(q); je[z[1]] += q.size()
	var n := 0; var zn := 0; var y := p.y; var kaesten := []; var stoss := pow(maxf(sin(zeit * 0.8 + saat), 0.0), 30.0); var ab := 0; var dran := 0
	for z: Array in zeilen:
		if z[1] != dran: dran = z[1]; ab = n
		if z[0] == "": y += z[3]; continue
		var gr: int = z[2]; var f: Font = wer[dran][0]; var farbe: Color = wer[dran][1]; var st: Array = wer[dran][2]; y += z[3]; var grund := y - float(z[3]) + gr * 0.9; var steil := 0.0; var m := 0.0; var ende := 0.0
		for w: Array in worte(z[0], f, gr):
			m = 0.7 + 0.8 * lerpf(st[0], st[1], float(n - ab) / maxf(je[dran] - 1, 1.0)); if w[1] == 0.0: steil = (wuerfel(zn, saat) * 0.026 - 0.002) * m + maxf(m - 2.3, 0.0) * 0.05 * (0.4 + wuerfel(zn, saat + 5.0))
			var da := clampf(geschrieben * TEMPO - n, 0.0, 1.0); var ort := Vector2(p.x + w[1] + wuerfel(n, 1.0) * m * 1.6, grund + steil * w[1] + wuerfel(n, 2.0) * m * 2.3 + sin(zeit * 1.2 + n * 1.7) * 0.28 * m); ende = w[1] + w[2]
			ort += Vector2(sin(zeit * 47.0 + n * 9.0), cos(zeit * 53.0 + n * 5.0)) * stoss * m * 0.5; kaesten.append([Rect2(p.x + w[1], grund + steil * w[1] - gr * 0.58, w[2], gr * 0.68), farbe])
			if da > 0.0:
				var fa := Color(farbe, farbe.a * da * (1.0 - 0.08 * m * (wuerfel(n, 3.0) + 0.5))); var dreh := wuerfel(n, 4.0) * m * 0.036; var gross := 1.0 - (wuerfel(n, 5.0) + 0.5) * m * 0.03
				if m < 2.45: ci.draw_set_transform_matrix(lage * Transform2D(dreh, Vector2(gross, gross), 0.0, ort)); ci.draw_string(f, Vector2.ZERO, w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr, fa)
				else:
					for i in w[0].length():      # ab und zu steht ein Buchstabe spiegelverkehrt
						var k: int = n * 31 + i; var s: float = gross * (1.0 + wuerfel(k, 10.0) * (m - 2.0) * 0.32); var breit: float = (w[3][i + 1] if i + 1 < w[3].size() else w[2]) - w[3][i]; var kehrt := m > 2.8 and wuerfel(k, 11.0) > 0.45
						ci.draw_set_transform_matrix(lage * Transform2D(dreh + wuerfel(k, 6.0) * (m - 1.8) * 0.30, Vector2(-s if kehrt else s, s), 0.0, ort + Vector2(w[3][i] + (breit if kehrt else 0.0), wuerfel(k, 7.0) * (m - 1.8) * 4.6))); ci.draw_string(f, Vector2.ZERO, w[0][i], HORIZONTAL_ALIGNMENT_LEFT, -1, gr, fa)
				if m > 1.3 and m < 2.45 and wuerfel(n, 8.0) > 0.24: ci.draw_set_transform_matrix(lage * Transform2D(dreh, Vector2(gross, gross), 0.0, ort + Vector2(0.9, 0.5))); ci.draw_string(f, Vector2.ZERO, w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(fa, fa.a * 0.55))      # zu fest aufgedrueckt
			n += 1
		zn += 1
		if m > 1.5 and breite - ende > 62.0 and wuerfel(zn, saat + 17.0) > 0.18 and geschrieben * TEMPO > n:      # verschrieben und wild ausgekratzt
			ci.draw_set_transform_matrix(lage); var l := PackedVector2Array(); var b := minf(breite - ende - 16.0, 34.0 + 40.0 * (wuerfel(zn, saat + 18.0) + 0.5)); for i in 30: l.append(Vector2(p.x + ende + 12.0 + b * i / 29.0 + wuerfel(i, saat) * 8.0, grund - gr * 0.25 + (gr * 0.26 if i % 2 == 0 else -gr * 0.26) * (0.7 + wuerfel(i, saat + zn)))) 
			ci.draw_polyline(l, Color(farbe, 0.75), 2.0, true)
	ci.draw_set_transform_matrix(lage)
	for q: Array in marken:
		var wo := finde(flach, q[1]); if wo.is_empty(): continue
		var i: int = wo[0]; var ende: int = wo[0] + wo[1]
		while i < ende:      # je Zeile ein Stueck
			var r: Rect2 = kaesten[i][0]; var farbe: Color = kaesten[i][1]; i += 1; while i < ende and kaesten[i][0].position.x > r.position.x: r = r.merge(kaesten[i][0]); i += 1
			var t := clampf((geschrieben * TEMPO - i) * 0.09, 0.0, 1.0); if t > 0.0: marke(ci, q[0], r, farbe, saat + i, t)
static func marke(ci: CanvasItem, art: String, r: Rect2, f: Color, saat: float, t: float) -> void:
	var l := PackedVector2Array(); var c := r.get_center()
	match art:
		"streich": for i in 34: var u := i / 33.0; var hin := absf(fposmod(u * 1.5, 1.0) * 2.0 - 1.0); l.append(Vector2(lerpf(r.end.x + 4, r.position.x - 3, hin), c.y + 3.0 + wuerfel(i, saat) * 5.0 + (u - 0.5) * 6.0))
		"unter": for i in 34: var u := i / 33.0; var hin := absf(fposmod(u * 1.5, 1.0) * 2.0 - 1.0); l.append(Vector2(lerpf(r.end.x + 3, r.position.x - 2, hin), r.end.y + 2.0 + u * 4.0 + wuerfel(i, saat) * 1.6))
		"kreis": for i in 46: var u := i / 45.0; var w := -2.2 + u * TAU * 1.7; l.append(c + Vector2(cos(w) * (r.size.x * 0.5 + 9.0 + u * 3.0), sin(w) * (r.size.y * 0.62 + 3.0 + u * 2.5)) + Vector2(wuerfel(i, saat), wuerfel(i, saat + 1.0)) * 1.6)
	l = l.slice(0, maxi(int(l.size() * t), 2)); ci.draw_polyline(l, Color(f, 0.8), 2.0, true)
## Klecks, der sich langsam regt. laeuft = Laenge des Tropfens, der nach unten zieht
static func klecks(ci: CanvasItem, p: Vector2, r: float, f: Color, saat: float, zeit: float, laeuft := 0.0) -> void:
	var l := PackedVector2Array(); for i in 26: var w := i * TAU / 26.0; l.append(p + Vector2.from_angle(w) * r * (1.0 + wuerfel(i, saat) * 0.34 + 0.05 * sin(zeit * 0.9 + i * 0.8 + saat)))
	ci.draw_colored_polygon(l, f); for i in 5: var w := wuerfel(i, saat + 3.0) * TAU; ci.draw_circle(p + Vector2.from_angle(w) * r * (1.5 + wuerfel(i, saat + 4.0)), r * (0.13 + 0.12 * wuerfel(i, saat + 5.0)), f, true, -1.0, true)
	if laeuft > 0.0: var e := p + Vector2(wuerfel(saat, 9.0) * 4.0, r * 0.6 + laeuft); ci.draw_line(p, e, f, r * 0.24, true); ci.draw_circle(e, r * 0.2, f, true, -1.0, true)
## Gebrauchsspuren einer Buchseite: Russ und Kaffeerand
static func spuren(ci: CanvasItem, r: Rect2, saat: float, m: float) -> void:
	var w := Effekt.weich(); for i in 3 + int(m * 1.5): var g := Vector2(70 + 90 * (wuerfel(i, saat) + 0.5), 50 + 60 * (wuerfel(i, saat + 1.0) + 0.5)); var p := r.position + r.size * Vector2(wuerfel(i, saat + 2.0) * 1.05 + 0.5, wuerfel(i, saat + 3.0) * 1.05 + 0.5); ci.draw_texture_rect(w, Rect2(p - g, g * 2.0), false, Color(0.20, 0.12, 0.05, 0.10 + 0.05 * m))
	if wuerfel(saat, 11.0) > 0.12: var c := r.position + r.size * Vector2(0.5 + wuerfel(saat, 12.0) * 0.6, 0.72 + wuerfel(saat, 13.0) * 0.4); for i in 4: var a := wuerfel(i, saat + 14.0) * TAU; ci.draw_arc(c, 46.0 + i * 1.3, a, a + 3.6, 40, Color(0.40, 0.22, 0.08, 0.13), 2.2, true)
## Worte im Kreis, von aussen nach innen, bis kein Platz mehr ist. Der Kreis dreht sich kaum merklich
static func spirale(ci: CanvasItem, lage: Transform2D, c: Vector2, aussen: float, innen: float, s: String, f: Font, farbe: Color, zeit: float, da: float) -> void:
	var r := aussen; var w := -PI * 0.5; var i := 0; var gr := 23
	while r > innen and i < 420 * da:
		var z := (s + "  ")[i % (s.length() + 2)]; var b := maxf(f.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x, 5.0); ci.draw_set_transform_matrix(lage * Transform2D(w + PI * 0.5 + zeit * 0.012 + wuerfel(i, 31.0) * 0.16, c + Vector2.from_angle(w + zeit * 0.012) * (r + wuerfel(i, 32.0) * 2.5))); ci.draw_string(f, Vector2.ZERO, z, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, farbe)
		w += b / r; r -= b / r / TAU * 28.0; i += 1
	ci.draw_set_transform_matrix(lage)
## Strichlisten, immer vier und einer quer
static func striche(ci: CanvasItem, r: Rect2, farbe: Color, saat: float, da: float) -> void:
	var n := 0
	for y in range(int(r.position.y), int(r.end.y) - 26, 36): for x in range(int(r.position.x), int(r.end.x) - 34, 45):
		n += 1; if n > 130 * da: return
		var o := Vector2(x, y) + Vector2(wuerfel(n, saat), wuerfel(n, saat + 1.0)) * 7.0
		for i in 4: ci.draw_line(o + Vector2(i * 7 + wuerfel(n * 5 + i, saat + 2.0) * 3.0, wuerfel(n * 5 + i, saat + 3.0) * 5.0), o + Vector2(i * 7 + wuerfel(n * 5 + i, saat + 4.0) * 5.0, 25.0 + wuerfel(n * 5 + i, saat + 5.0) * 6.0), farbe, 2.0, true)
		ci.draw_line(o + Vector2(28, 4), o + Vector2(-4, 21), farbe, 2.0, true)
## Lesezeichen aus Stoff, Leder oder Papier, das rechts aus dem Buch haengt. Der Rand ist ausgefranst, die Naht handgenaeht, das freie Ende bewegt sich
static func reiter(ci: CanvasItem, r: Rect2, art: String, f: Color, saat: float, zeit: float, licht: float) -> Vector2:
	var weht := func(x: float) -> float: return sin(zeit * 0.9 + saat * 2.0 + x * 0.018) * 2.6 * (x / r.size.x)
	var o := PackedVector2Array(); var u := PackedVector2Array(); var n := 22
	for i in n + 1: var x := r.size.x * i / n; o.append(r.position + Vector2(x, weht.call(x) + wuerfel(i, saat) * 2.4)); u.append(r.position + Vector2(x, r.size.y + weht.call(x) + wuerfel(i, saat + 1.0) * 2.4))
	var spitz := PackedVector2Array()
	match art:
		"zeche": for i in 4: spitz.append(r.position + Vector2(r.size.x + [6, 13, 13, 6][i], r.size.y * [0.12, 0.35, 0.65, 0.88][i] + weht.call(r.size.x)))      # Lederriemen, rund
		"meer": for i in 9: spitz.append(r.position + Vector2(r.size.x + (15.0 if i % 2 == 0 else 3.0) + wuerfel(i, saat) * 8.0, r.size.y * (i + 0.5) / 9.0 + weht.call(r.size.x)))      # ausgefranstes Segeltuch
		"himmel": spitz.append(r.position + Vector2(r.size.x - 15, r.size.y * 0.5 + weht.call(r.size.x)))      # Samtband mit Kerbe
		"gesinde": for i in 7: spitz.append(r.position + Vector2(r.size.x + sin(i * PI / 6.0) * 5.0 + (4.0 if i % 2 == 0 else 0.0), r.size.y * (i + 0.5) / 7.0 + weht.call(r.size.x)))      # Schuerzensaum
		_: spitz.append(r.position + Vector2(r.size.x + 15, r.size.y * 0.5 + weht.call(r.size.x)))      # Tapetenstreifen, Giebel
	u.reverse(); var p := o.duplicate(); p.append_array(spitz); p.append_array(u); ci.draw_colored_polygon(Transform2D(0, Vector2(-4, -6)) * p, Color(0, 0, 0, 0.38)); var h := f * Color(licht, licht, licht); ci.draw_colored_polygon(p, h)
	var naht := h.lightened(0.42); for i in range(1, n - 1): if i % 2 == 1: for y: PackedVector2Array in [o, u]: var a := y[i]; var b := y[i + 1]; var ein := Vector2(0, 6 if y == o else -6); ci.draw_line(a + ein, b + ein, Color(naht, 0.7), 1.6, true)
	match art:
		"unterhollern": for i in range(2, n, 4): ci.draw_line(o[i] + Vector2(0, 9), u[n - i] - Vector2(0, 9), Color(h.darkened(0.3), 0.35), 3.0, true)
		"himmel": for i in 7: var c := r.position + r.size * Vector2(0.10 + 0.13 * i, 0.5 + wuerfel(i, saat + 6.0) * 0.72); var g := 1.6 + 1.4 * absf(sin(zeit * 0.9 + i * 2.1)); for k in 2: var e := Vector2.from_angle(k * PI * 0.5) * g * 1.7; ci.draw_line(c - e, c + e, Color(1.0, 0.86, 0.5, 0.75), 1.2, true)
		"meer": for i in 5: ci.draw_arc(r.position + r.size * Vector2(0.14 + 0.19 * i, 0.94), 12.0, PI * 1.1, PI * 1.9, 10, Color(naht, 0.4), 1.6, true)
	ci.draw_texture_rect(Effekt.weich(), Rect2(r.position - Vector2(22, 12), Vector2(56, r.size.y + 24)), false, Color(0, 0, 0, 0.5)); return Vector2(0, weht.call(r.size.x * 0.55))
## Falter an der Lampe
static func falter(ci: CanvasItem, p: Vector2, zeit: float) -> void:
	var o := p + Vector2(sin(zeit * 1.3) * 74.0 + sin(zeit * 3.1) * 22.0, cos(zeit * 1.7) * 40.0 + sin(zeit * 4.3) * 14.0); var fl := absf(sin(zeit * 21.0)); var dreh := Transform2D(sin(zeit * 1.9) * 0.9, o)
	for s in [-1.0, 1.0]: ci.draw_colored_polygon(dreh * PackedVector2Array([Vector2.ZERO, Vector2(s * 15.0 * (0.3 + 0.7 * fl), -9), Vector2(s * 13.0 * (0.3 + 0.7 * fl), 7)]), Color(0.30, 0.17, 0.09, 0.92))
	ci.draw_line(dreh * Vector2(0, -4), dreh * Vector2(0, 5), Color(0.35, 0.22, 0.12), 2.0, true)
