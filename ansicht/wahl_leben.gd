class_name WahlLeben
extends Node2D
## Was sich in der Figurenwahl bewegt: von Pirmins Voegeln ruehrt sich immer nur einer, der Kaefig schaukelt, Hedwigs Lot pendelt, Schal, Zopf, Rock und Fluegel wehen, Josts Ofen raucht.
## Vorgabe des Nutzers: dezent, und jede Figur bewegt sich gleich viel. Jede hat ihren Atem und zwei kleine Bewegungen, beim Anwaehlen einen kurzen Anstoss.
## Haengt am Bild, alle Masse sind Bildpunkte von kunst/ort/wahl.jpg. Teile und Orte aus tools/bilder/wahlbild.py. Atem, Feuer und Mantel macht wahl.gdshader
const ORT := {"vogel_0": Vector2(203, 385), "vogel_3": Vector2(357, 367), "vogel_2": Vector2(620, 12), "vogel_5": Vector2(760, 288), "vogel_6": Vector2(847, 280), "vogel_7": Vector2(964, 252), "flieger": Vector2(1208, 164), "flieger_l": Vector2(1152, 150), "flieger_r": Vector2(1274, 106), "vogel_4": Vector2(910, 494),
	"kaefig": Vector2(840, 505), "lot": Vector2(1432, 352), "fluegel_l": Vector2(341, 90), "fluegel_r": Vector2(717, 95), "zopf": Vector2(420, 775), "schal": Vector2(239, 900), "rock": Vector2(230, 1110), "rauch": Vector2(2090, 244)}
## Fusspunkte der sitzenden Voegel
const SITZ := {0: Vector2(322, 568), 3: Vector2(480, 545), 2: Vector2(698, 146), 5: Vector2(846, 458), 6: Vector2(948, 434), 7: Vector2(1040, 420)}
const REIHE := [5, 0, 7, 2, 3, 6]          # in dieser Folge ist je einer dran
const DRAN := 3.4                           # so lange
const FLIEGER := Vector2(1300, 280)
const HAKEN := Vector2(937, 520)            # hier haengt der Kaefig am Balken
const HAND := Vector2(1547, 345)            # hier haelt Hedwig die Kette
const AMSEL := Vector2(1000, 660)
const FOLGE := ["marthe", "jost", "hedwig", "pirmin"]
var ruhig := false                           # Bildwackeln aus: nur das Licht bewegt sich
var frei := [true, true, true, true]
var schub := PackedFloat32Array([0, 0, 0, 0])      # klingt ab, nachdem jemand angewaehlt wurde
var _t := 0.0
var _stoffe: Array[ShaderMaterial] = []
var _teil := {}
var _vogel := {}                             # Nummer -> Knoten am Fusspunkt
var _kaefig := Node2D.new()
var _amsel := Node2D.new()
var _flieger := Node2D.new()
var _schatten := Leinwand.neu(_male_schatten)
var _hell := Leinwand.neu(_male_hell)
var _an := Vector4.ZERO

func _init() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_setze("fluegel_l", 3, self, ORT.fluegel_l, {"anker": Vector2(254, 150), "laenge": 330.0, "richtung": Vector2(-0.6, 0.8), "hub": 3.0, "welle": 0.006, "tempo": 1.3}); _setze("fluegel_r", 3, self, ORT.fluegel_r, {"anker": Vector2(45, 193), "laenge": 150.0, "richtung": Vector2(1, -0.35), "hub": 2.5, "welle": 0.006, "tempo": 1.3})
	_setze("schal", 0, self, ORT.schal, {"anker": Vector2(321, 31), "laenge": 300.0, "richtung": Vector2(-1, 0.25), "hub": 17.0, "welle": 0.022, "tempo": 2.6}); _setze("zopf", 0, self, ORT.zopf, {"anker": Vector2(196, 25), "laenge": 240.0, "richtung": Vector2(-0.7, 0.7), "hub": 13.0, "welle": 0.018, "tempo": 1.9})
	_setze("rock", 0, self, ORT.rock, {"anker": Vector2(205, 82), "laenge": 190.0, "richtung": Vector2(-1, 0.1), "hub": 10.0, "welle": 0.03, "tempo": 2.2})
	add_child(_kaefig); _kaefig.position = HAKEN; _setze("kaefig", 3, _kaefig, ORT.kaefig - HAKEN); _kaefig.add_child(_amsel); _amsel.position = AMSEL - HAKEN; _setze("vogel_4", 3, _amsel, ORT.vogel_4 - AMSEL)
	add_child(_schatten)
	for i: int in SITZ: var k := Node2D.new(); k.position = SITZ[i]; add_child(k); _setze("vogel_%d" % i, 3, k, ORT["vogel_%d" % i] - SITZ[i]); _vogel[i] = k
	_setze("lot", 2, self, HAND); _teil.lot.offset = ORT.lot - HAND
	add_child(_flieger); _flieger.position = FLIEGER; for q: Array in [["flieger_l", Vector2(1262, 262)], ["flieger_r", Vector2(1322, 284)], ["flieger", FLIEGER]]: _setze(q[0], 3, _flieger, q[1] - FLIEGER); _teil[q[0]].offset = ORT[q[0]] - q[1]
	_setze("rauch", 1, self, ORT.rauch, {"anker": Vector2(130, 440), "richtung": Vector2(0.72, -0.62)}, 2)
	var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; _hell.material = m; add_child(_hell)
## Ein Teil an seinen Platz p im Elternknoten. wer = Stelle in FOLGE
func _setze(n: String, wer: int, eltern: Node, p: Vector2, werte := {}, art := -1) -> Sprite2D:
	var s := Sprite2D.new(); s.texture = Stil.bild("wahl/" + n); s.centered = false; s.position = p; var m := ShaderMaterial.new(); m.shader = preload("res://ansicht/wahl_teil.gdshader"); s.material = m; _stoffe.append(m)
	var g := Vector4.ZERO; g[wer] = 1.0; m.set_shader_parameter("wer", g); m.set_shader_parameter("mass", s.texture.get_size()); m.set_shader_parameter("ort", ORT[n]); m.set_shader_parameter("art", art if art >= 0 else 0 if werte.is_empty() else 1)
	for k: String in werte: m.set_shader_parameter(k, werte[k])
	_teil[n] = s; eltern.add_child(s); return s
## Dieselben Werte wie im Bild: an, frei, ruhe, blitz, farbe, schein
func licht(n: String, w: Variant) -> void:
	if n == "an": _an = w
	for m in _stoffe: m.set_shader_parameter(n, w)
func reagiere(h: String) -> void: var i := FOLGE.find(h); if i >= 0 and not ruhig: schub[i] = 1.0
## So weit hebt der Atem die Figur an dieser Stelle (u im ganzen Bild, 0 bis 1). Dieselben Zahlen wie in wahl.gdshader
func _hauch(u: Vector2, mitte: Vector2, weit: Vector2, hub: float, welle: float) -> Vector2: var d := (u - mitte) / weit; return Vector2(0, -1600.0 * hub * welle * exp(-d.dot(d)))
static func _weich(a: float) -> float: a = clampf(a, 0.0, 1.0); return a * a * (3.0 - 2.0 * a)
func _process(d: float) -> void:
	for i in 4: schub[i] = move_toward(schub[i], 0.0, d * 0.7)
	if ruhig: _hell.queue_redraw(); return
	_t += d; var boe := 0.75 + 0.25 * sin(_t * 0.6) * sin(_t * 0.23 + 1.0)
	for n: String in ["schal", "zopf", "rock", "fluegel_l", "fluegel_r", "rauch"]: var m: ShaderMaterial = _teil[n].material; m.set_shader_parameter("zeit", _t); m.set_shader_parameter("wind", boe + (0.7 * _weich(schub[0]) if n in ["schal", "zopf", "rock"] else 0.9 * _weich(schub[3]) if n != "rauch" else 0.0))
	var a := sin(_t * 1.5); _teil.schal.position = ORT.schal + _hauch(Vector2(0.217, 0.585), Vector2(0.265, 0.545), Vector2(0.075, 0.11), 0.0029, a); _teil.zopf.position = ORT.zopf + _hauch(Vector2(0.24, 0.50), Vector2(0.265, 0.545), Vector2(0.075, 0.11), 0.0029, a)
	_teil.lot.rotation = (0.034 + 0.022 * _weich(schub[2])) * sin(_t * 1.35) + 0.007 * sin(_t * 2.9)
	_kaefig.rotation = (0.009 + 0.010 * _weich(schub[3])) * sin(_t * 1.6 + 1.0); _amsel.rotation = -_kaefig.rotation * 0.7
	for i: int in SITZ: _huepfe(i)
	_flieger.position = FLIEGER + Vector2(4.0 * sin(_t * 0.55), 5.0 * sin(_t * 0.9)); var f := sin(_t * 5.0) * (0.75 + 0.25 * sin(_t * 0.7)); _teil.flieger_r.rotation = 0.05 * f; _teil.flieger_l.rotation = -0.06 * f
	_schatten.queue_redraw(); _hell.queue_redraw()
## Reihum: kleiner Hopser, dann neigt er den Kopf und sieht sich um. Alle anderen atmen nur
func _huepfe(i: int) -> void:
	var k: Node2D = _vogel[i]; var z := fposmod(_t, DRAN) if REIHE[int(_t / DRAN) % REIHE.size()] == i else -1.0; var hoch := sin(z / 0.34 * PI) * 7.0 if z >= 0.0 and z < 0.34 else 0.0
	k.position = SITZ[i] + Vector2(0, -hoch); if i == 2: k.position += _hauch(Vector2(0.273, 0.09), Vector2(0.262, 0.17), Vector2(0.06, 0.11), 0.0013, sin(_t * 1.9 + 1.0))
	k.rotation = 0.07 * _weich((z - 1.0) / 0.3) * _weich((2.6 - z) / 0.4); k.scale = Vector2(1.0, 1.0 + 0.005 * sin(_t * 2.6 + i * 2.37))
func _male_schatten(ci: CanvasItem) -> void:
	for i: int in SITZ:
		if i == 2: continue
		var p: Vector2 = SITZ[i]; var weg := clampf(1.0 - (p.y - _vogel[i].position.y) / 40.0, 0.3, 1.0); var g := Vector2(104, 30) * (1.15 - 0.15 * weg); ci.draw_texture_rect(Effekt.weich(), Rect2(p - g * 0.5 + Vector2(-8, -4), g), false, Color(0.02, 0.02, 0.04, 0.55 * weg))
static func _schein(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
## Dampf, Funken und das Blitzen des Einglases. Wer noch gesperrt ist, bleibt dunkel; wer im Schatten steht, leuchtet schwaecher
func _male_hell(ci: CanvasItem) -> void:
	var l := []; var ruhe := maxf(maxf(_an.x, _an.y), maxf(_an.z, _an.w)); for i in 4: l.append((lerpf(lerpf(0.8, 0.25, ruhe), 1.0, _an[i])) if frei[i] else 0.0)
	var t := _t
	if l[0] > 0.0 and not ruhig: for i in 7: var q := fposmod(t * 0.2 + i / 7.0, 1.0); _schein(ci, Vector2(822 + sin(q * 5.0 + i + t * 0.4) * (5.0 + 14.0 * q), 1098 - 120.0 * q), 13.0 + 24.0 * q, Color(0.75, 0.72, 0.68, 0.17 * l[0] * sin(q * PI) * (1.0 - q * 0.4)))
	if l[1] > 0.0:
		var g := 0.5 + 0.25 * sin(Time.get_ticks_msec() * 0.0021) + 0.15 * sin(Time.get_ticks_msec() * 0.0073); _schein(ci, Vector2(1912, 1122), 130.0, Color(1.0, 0.45, 0.1, (0.05 + 0.13 * g + 0.3 * schub[1]) * l[1])); _schein(ci, Vector2(2340, 1080), 150.0, Color(1.0, 0.42, 0.1, (0.05 + 0.12 * g + 0.3 * schub[1]) * l[1]))
		if not ruhig: for i in 9: var q := fposmod(t * (0.26 + i * 0.02) + i * 0.137, 1.0); ci.draw_circle([Vector2(1912, 1090), Vector2(2340, 1010), Vector2(2170, 1420)][i % 3] + Vector2(sin(i * 2.4 + t) * 26.0, -150.0 * q), 3.2, Color(1.0, 0.65, 0.25, 0.8 * l[1] * sin(q * PI)))
	if l[2] > 0.0:
		var b := pow(maxf(sin(t * 0.7 + 0.6), 0.0), 40.0) + 0.6 * _weich(schub[2] * 1.6 - 0.6); _schein(ci, Vector2(1700, 243), 30.0 + 26.0 * b, Color(1.0, 0.85, 0.45, (0.16 + 0.5 * b) * l[2]))
		if b > 0.05: for v: Vector2 in [Vector2(1, 0), Vector2(0, 1)]: var p := Vector2(1700, 243); var g := 46.0 * b; ci.draw_colored_polygon(PackedVector2Array([p + v * g, p + v.orthogonal() * g * 0.13, p - v * g, p - v.orthogonal() * g * 0.13]), Color(1.0, 0.93, 0.7, b * l[2]))
