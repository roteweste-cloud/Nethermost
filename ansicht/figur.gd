class_name Figur
extends Node2D
## Eine gemalte Figur auf der Buehne. Ursprung ist der Fusspunkt. Heldin schaut nach rechts, Gegner nach links.
## hoch = Hoehe in Bildpunkten, fuss = waagerechter Fusspunkt im Bild, schwebt = Abstand vom Boden,
## weh1/weh2 = wehende Stellen (Mitte, Halbmesser) mit Kraft in Bildpunkten, farbe = Splitter beim Treffer und beim Tod
const D := {
	"marthe": {"hoch": 336, "fuss": 0.47, "farbe": "5a7f86", "weh1": [0.08, 0.20, 0.30, 0.22], "weh2": [0.10, 0.68, 0.26, 0.22], "kraft": [9, 5], "schlag": ["marthe_schlag", 0.42]},
	"odilie": {"hoch": 356, "fuss": 0.42, "farbe": "c9a03a"},
	"tropfling": {"hoch": 176, "fuss": 0.52, "farbe": "4fb8bd"},
	"stuetzennager": {"hoch": 236, "fuss": 0.55, "farbe": "7d9b3c"},
	"sinterkriecher": {"hoch": 226, "fuss": 0.5, "farbe": "e59a7c", "weh1": [0.88, 0.15, 0.25, 0.25], "kraft": [6, 0]},
	"balgtier": {"hoch": 262, "fuss": 0.55, "farbe": "8a3f63", "weh1": [0.05, 0.62, 0.14, 0.2], "kraft": [5, 0]},
	"verirrter": {"hoch": 310, "fuss": 0.55, "farbe": "4b5a86"},
	"lampenmotte": {"hoch": 196, "fuss": 0.55, "schwebt": 108, "farbe": "c25a73", "weh1": [0.85, 0.25, 0.45, 0.42], "kraft": [9, 0]},
	"wurzelgreifer": {"hoch": 300, "fuss": 0.6, "farbe": "8a4a42"},
	"grubenpferd": {"hoch": 322, "fuss": 0.58, "farbe": "a9b7d6", "weh1": [0.35, 0.08, 0.35, 0.2], "weh2": [0.95, 0.5, 0.2, 0.3], "kraft": [5, 6]},
	"russkind": {"hoch": 196, "fuss": 0.6, "farbe": "3a2f55"},
	"foerdermann": {"hoch": 372, "fuss": 0.52, "farbe": "a85a34"},
	"steiger": {"hoch": 384, "fuss": 0.68, "farbe": "3f8f80"},
	"mottenlampe": {"hoch": 352, "fuss": 0.5, "schwebt": 46, "farbe": "b54a62", "weh1": [0.8, 0.25, 0.45, 0.45], "kraft": [8, 0]},
	"foerdermaschine": {"hoch": 424, "fuss": 0.55, "farbe": "a3392f"},
	"alter_mann": {"hoch": 432, "fuss": 0.6, "farbe": "3c5f66", "weh1": [0.38, 0.55, 0.18, 0.22], "kraft": [5, 0]},
}
static var _gitter := {}
var id := ""
var held := false
var mass := 1.0
var hoch := 300.0
var breit := 200.0
var schwebt := 0.0
var farbe := Color.WHITE
var ort := Vector2.ZERO:              # Platz auf der Buehne, Bewegungen kommen als versatz dazu
	set(v): ort = v; _setze()
var versatz := Vector2.ZERO:
	set(v): versatz = v; _setze()
var lehnen := 0.0:
	set(v): lehnen = v; _mat.set_shader_parameter("lehnen", v)
var stauchen := 0.0:
	set(v): stauchen = v; _mat.set_shader_parameter("stauchen", v)
var blitz := 0.0:
	set(v): blitz = v; _mat.set_shader_parameter("blitz", v)
var gluehen := 1.0:
	set(v): gluehen = v; _mat.set_shader_parameter("gluehen", v)
var _mat := ShaderMaterial.new()
var _bild := MeshInstance2D.new()
var _schatten := Sprite2D.new()
var _tw: Tween
var _zeit := 0.0

static func neu(id_: String, mass_ := 1.0) -> Figur:
	var f := Figur.new(); var d: Dictionary = D[id_]; f.id = id_; f.held = id_ == "marthe"; f.mass = mass_; f.hoch = d.hoch * mass_; f.schwebt = d.get("schwebt", 0) * mass_; f.farbe = Color(d.farbe); f._zeit = randf() * 9.0; f._baue(); return f
static func schattenbild() -> Texture2D:
	if not _gitter.has("schatten"):
		var g := Gradient.new(); g.set_color(0, Color(0.01, 0.02, 0.04, 0.72)); g.set_color(1, Color(0.01, 0.02, 0.04, 0)); var t := GradientTexture2D.new(); t.gradient = g; t.width = 256; t.height = 64; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5); _gitter["schatten"] = t
	return _gitter["schatten"]
func _baue() -> void:
	var d: Dictionary = D[id]; _mat.shader = load("res://ansicht/figur.gdshader"); _mat.set_shader_parameter("ab", _zeit); _mat.set_shader_parameter("hoch", hoch)
	for w: String in ["weh1", "weh2"]: if d.has(w): _mat.set_shader_parameter(w, Vector4(d[w][0], d[w][1], d[w][2], d[w][3]))
	if d.has("kraft"): _mat.set_shader_parameter("wehkraft", Vector2(d.kraft[0], d.kraft[1]) * mass)
	_bild.material = _mat; _bild.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _schatten.texture = schattenbild(); add_child(_schatten); add_child(_bild); zeige(id, d.fuss)
	_schatten.scale = Vector2(breit * 0.95 / 256.0, breit * 0.95 / 256.0 * 0.8); _schatten.modulate.a = 1.0 if schwebt == 0.0 else 0.55
## Wechselt das Bild, zum Beispiel in die Schlaghaltung
func zeige(n: String, fuss: float) -> void:
	var t := Stil.bild("figur/" + n); var b := hoch * t.get_width() / t.get_height(); if n == id: breit = b
	var k := "%s|%d" % [n, roundi(hoch)]; if not _gitter.has(k): _gitter[k] = _netz(b, fuss)
	_bild.mesh = _gitter[k]; _bild.texture = t; _mat.set_shader_parameter("glut", Stil.bild("figur/" + n + "_glut"))
func _netz(b: float, fuss: float) -> ArrayMesh:
	const NX := 18; const NY := 22
	var p := PackedVector2Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for y in NY + 1: for x in NX + 1:
		var u := Vector2(float(x) / NX, float(y) / NY); uv.append(u); p.append(Vector2((u.x - fuss) * b, (u.y - 0.985) * hoch))
		if x < NX and y < NY: var i := y * (NX + 1) + x; ix.append_array([i, i + 1, i + NX + 2, i, i + NX + 2, i + NX + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _process(d: float) -> void: _zeit += d; if schwebt > 0.0: _setze()
func _setze() -> void:
	var s := schwebt + (sin(_zeit * 1.7) * 9.0 * mass if schwebt > 0.0 else 0.0); position = ort + Vector2(versatz.x, 0); _bild.position = Vector2(0, versatz.y - s); _schatten.scale.y = _schatten.scale.x * 0.8
func mitte() -> Vector2: return position + Vector2(0, versatz.y - schwebt - hoch * 0.5)
func kopf() -> Vector2: return ort + Vector2((0.5 - D[id].fuss) * breit, -schwebt - hoch)
## Waagerechte Mitte des Bilds am Boden, dort haengt der Lebensbalken
func boden() -> Vector2: return ort + Vector2((0.5 - D[id].fuss) * breit * 0.7, 0)
func flaeche() -> Rect2: return Rect2(ort + Vector2(-D[id].fuss * breit, -schwebt - hoch), Vector2(breit, hoch + schwebt * 0.4))
## Trifft der Zeiger die Figur? Es gilt ihr Standplatz und, mitten in einer Bewegung, auch die Stelle, an der man sie sieht
func trifft(p: Vector2) -> bool: return flaeche().grow(16).has_point(p) or flaeche().grow(16).has_point(p - versatz)

# --- Bewegungen. Jede gibt die Zeit bis zum Aufprall zurueck ---
func _neu() -> Tween:
	if _tw and _tw.is_valid(): _tw.kill()
	if D[id].has("schlag"): zeige(id, D[id].fuss)
	_tw = create_tween(); return _tw
func schlage(weit := 95.0) -> float:
	var r := 1.0 if held else -1.0; var t := _neu(); var d: Dictionary = D[id]
	t.tween_property(self, "versatz", Vector2(-26 * r, 0), 0.10).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); t.parallel().tween_property(self, "lehnen", -0.10 * r, 0.10); t.parallel().tween_property(self, "stauchen", 0.05, 0.10)
	if d.has("schlag"): t.tween_callback(zeige.bind(d.schlag[0], d.schlag[1]))
	t.tween_property(self, "versatz", Vector2(weit * r, 0), 0.08).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(self, "lehnen", 0.16 * r, 0.08); t.parallel().tween_property(self, "stauchen", -0.03, 0.08)
	t.tween_property(self, "lehnen", 0.10 * r, 0.06); t.tween_interval(0.2)
	if d.has("schlag"): t.tween_callback(zeige.bind(id, d.fuss))
	t.tween_property(self, "versatz", Vector2.ZERO, 0.22).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC); t.parallel().tween_property(self, "lehnen", 0.0, 0.22); t.parallel().tween_property(self, "stauchen", 0.0, 0.22); return 0.18
## Kraft sammeln statt schlagen
func wirke() -> float:
	var t := _neu(); t.tween_property(self, "stauchen", 0.06, 0.09); t.tween_property(self, "stauchen", -0.045, 0.10).set_ease(Tween.EASE_OUT); t.parallel().tween_property(self, "versatz", Vector2(0, -9), 0.10); t.parallel().tween_property(self, "gluehen", 3.2, 0.10)
	t.tween_property(self, "stauchen", 0.0, 0.18); t.parallel().tween_property(self, "versatz", Vector2.ZERO, 0.16); t.parallel().tween_property(self, "gluehen", 1.0, 0.45); return 0.14
func wanke(kraft := 1.0, f := Color.WHITE) -> void:
	var r := -1.0 if held else 1.0; var t := _neu(); _mat.set_shader_parameter("blitzfarbe", f); blitz = 0.85
	t.tween_property(self, "versatz", Vector2(20 * r * kraft, 0), 0.05); t.parallel().tween_property(self, "lehnen", 0.09 * r * kraft, 0.05); t.parallel().tween_property(self, "blitz", 0.0, 0.16)
	t.tween_property(self, "versatz", Vector2.ZERO, 0.26).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); t.parallel().tween_property(self, "lehnen", 0.0, 0.26); t.parallel().tween_property(self, "stauchen", 0.0, 0.1)
func leuchte(f: Color, stark := 0.55) -> void: _mat.set_shader_parameter("blitzfarbe", f); blitz = stark; create_tween().tween_property(self, "blitz", 0.0, 0.35)
func ruhe() -> void:
	if _tw and _tw.is_valid(): _tw.kill()
	versatz = Vector2.ZERO; lehnen = 0.0; stauchen = 0.0; blitz = 0.0
