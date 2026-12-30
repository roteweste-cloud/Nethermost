class_name Regung
extends Node2D
## Bewegung der Helden im Kampf. Alles haengt nur von der Zeit ab: stell(zeit, was, seit) setzt ein Bild.
## Marthe, Hedwig und Pirmin sind je Haltung ein Bild, dessen Glieder sich um Gelenke drehen (Karten aus tools/bilder/helden_glieder.py). Jost siehe held/jost_regung.gd.
## Masse in Bildpunkten der Vorlage, Ursprung ist der Fusspunkt, Winkel in Grad, im Uhrzeigersinn
const TRIFFT := {"marthe": 0.36, "hedwig": 0.40, "pirmin": 0.40}
const HIEB := 0.36                    # Abwehr: so lange nach dem Heben faellt der Hieb
## Gelenke im Bild
const GELENK := {
	"marthe": [Vector2(430, 215), Vector2(645, 335), Vector2(600, 235), Vector2(500, 190)], "marthe_schlag": [Vector2(590, 325), Vector2(645, 400), Vector2(600, 235), Vector2(500, 190)], "marthe_abwehr": [Vector2(520, 290), Vector2(640, 400), Vector2(600, 235), Vector2(500, 190)],
	"hedwig": [Vector2(530, 370), Vector2(345, 600), Vector2(510, 315), Vector2(0, 0)], "hedwig_schlag": [Vector2(640, 385), Vector2(320, 780), Vector2(590, 380), Vector2(0, 0)], "hedwig_abwehr": [Vector2(470, 270), Vector2(0, 0), Vector2(400, 250), Vector2(0, 0)],
	"pirmin": [Vector2(410, 470), Vector2(630, 420), Vector2(262, 680), Vector2(640, 485)], "pirmin_schlag": [Vector2(400, 470), Vector2(520, 370), Vector2(785, 650), Vector2(0, 0)], "pirmin_abwehr": [Vector2(400, 420), Vector2(660, 480), Vector2(262, 680), Vector2(0, 0)]}
## Koerperhoehen ueber dem Fusspunkt, siehe held.gdshader
const LEIB := {
	"marthe": {"h_leib": Vector2(110, 480), "h_knie": Vector2(90, 330), "h_brust": Vector2(380, 560), "h_schulter": Vector2(540, 680), "h_hals": Vector2(640, 740), "rumpf": Vector2(100, 130)},
	"hedwig": {"h_leib": Vector2(320, 720), "h_knie": Vector2(320, 560), "h_brust": Vector2(470, 600), "h_schulter": Vector2(590, 700), "h_hals": Vector2(650, 740), "rumpf": Vector2(-110, 120)},
	"pirmin": {"h_leib": Vector2(-400, 500), "h_knie": Vector2(-400, -300), "h_brust": Vector2(340, 460), "h_schulter": Vector2(430, 540), "h_hals": Vector2(530, 620), "rumpf": Vector2(0, 120)}}
## Leerlauf: je Glied [Ausschlag in Grad, wie oft in 12,8 Sekunden, Versatz], dazu Atem je Runde, Gewicht, Pendeln des ganzen Bilds
const RUHE := {
	"marthe": {"glied": [[3.4, 4, 0.9], [3.6, 4, 1.7], [1.5, 4, 0.5], [6.0, 5, 0.0]], "atem": 4, "gewicht": 11.0, "federn": 7.0, "dreh": 0.0},
	"hedwig": {"glied": [[3.2, 4, 0.8], [4.5, 3, 1.2], [2.0, 2, 0.4], [0.0, 1, 0.0]], "atem": 4, "gewicht": 6.0, "federn": 3.0, "dreh": 2.6},
	"pirmin": {"glied": [[7.5, 8, 0.0], [-7.5, 8, 0.0], [6.0, 4, 1.4], [2.4, 4, 0.9]], "atem": 4, "gewicht": 5.0, "federn": 0.0, "dreh": 1.5}}
var id := ""
var versatz := Vector2.ZERO           # so weit traegt die Bewegung die ganze Figur, in Bildpunkten der Buehne
var soll := ""                        # Haltung, die gerade zu sehen sein soll: "", "schlag" oder "abwehr"
var weit := 95.0                      # so weit springt der Schlag vor
var _mat: ShaderMaterial
var _da := ""
var _winkel: Array = [0.0, 0.0, 0.0, 0.0]
var _fuss := Vector2.ZERO
var _g := Vector2.ONE
var _karten: Array = []               # die beiden Bewegungskarten zum Nachschlagen, fuer alles, was auf der Figur sitzt
var _rest: Array = []                 # Unterschied zur vorigen Bewegung, klingt ab. So gibt es nie einen Sprung
var _war: Array = []
var _neu := false
var _haltung := ""

static func neu(id_: String, mat: ShaderMaterial) -> Regung: var r: Regung = Jostregung.new() if id_ == "jost" else Regung.new(); r.id = id_; r._mat = mat; r.baue(); return r
func baue() -> void: _mat.shader = load("res://ansicht/held.gdshader"); for n: String in LEIB[id]: _mat.set_shader_parameter(n, LEIB[id][n])
func alle(n: String, w: Variant) -> void: _mat.set_shader_parameter(n, w)
## Neues Bild: seine Karten und Gelenke. n = Name ohne Bildstufe
func bild(n: String, _stufe: int, fuss := 0.5, g := Vector2(1000, 1000)) -> void:
	_fuss = Vector2(fuss * g.x, 0.985 * g.y); _g = g; _da = n; var a := Stil.bild("regung/" + n + "_glied"); var b := Stil.bild("regung/" + n + "_weh"); _mat.set_shader_parameter("glied", a); _mat.set_shader_parameter("maske", b); _karten = [_nachschlag(a), _nachschlag(b)]
	for i in 4: _mat.set_shader_parameter("gelenk" + str(i + 1), GELENK[n][i] - _fuss)
static var _bilder := {}
static func _nachschlag(t: Texture2D) -> Image:
	if not _bilder.has(t): _bilder[t] = t.get_image()
	return _bilder[t]
func trifft(was: String) -> float: return TRIFFT[id] if was == "schlag" else 0.14
func dauer(was: String) -> float: return {"schlag": 1.15, "abwehr": 1.25, "ducken": 0.6, "wirke": 0.75}.get(was, 0.0)
## Eine neue Bewegung faengt an
func beginne() -> void: _neu = true
## Gleitet vom letzten Bild in die neue Bewegung
func glatt(v: Array, d: float) -> Array:
	if _neu and _war.size() == v.size(): _rest = range(v.size()).map(func(i: int) -> float: return _war[i] - v[i])
	_neu = false; if not _rest.is_empty(): var k := exp(-d * 16.0); for i in v.size(): _rest[i] *= k; v[i] += _rest[i]
	_war = v.duplicate(); return v
## Wohin sich ein Punkt des Bilds (Anteile von links und oben) durch die Glieder bewegt, in Bildpunkten der Buehne
func an(u: float, v: float) -> Vector2:
	if _karten.is_empty(): return Vector2.ZERO
	var g: Image = _karten[0]; var p := Vector2(u, v) * _g; var x := clampi(int(u * g.get_width()), 0, g.get_width() - 1); var y := clampi(int(v * g.get_height()), 0, g.get_height() - 1); var a := g.get_pixel(x, y); var b := (_karten[1] as Image).get_pixel(x, y); var o := Vector2.ZERO; var w := [a.r, a.g, a.b, b.b]
	for i in 4: if w[i] > 0.0: var q: Vector2 = p - GELENK[_da][i]; o += w[i] * (q.rotated(deg_to_rad(_winkel[i])) - q)
	var f := p - _fuss + o; return ((f).rotated(rotation_soll) - (p - _fuss)) * masstab
var rotation_soll := 0.0
var masstab := 1.0
## Verlauf aus Stuetzpunkten [Zeit, Wert, Art]: "" weich, "raus" schnell los und sanft aus, "rein" anziehend, "=" gerade
static func lauf(t: float, l: Array) -> float:
	if t <= l[0][0]: return l[0][1]
	for i in range(1, l.size()):
		if t < l[i][0]:
			var u: float = (t - l[i - 1][0]) / (l[i][0] - l[i - 1][0]); var a: String = l[i][2] if l[i].size() > 2 else ""
			match a:
				"raus": u = 1.0 - pow(1.0 - u, 3.0)
				"rein": u = u * u
				"=": pass
				_: u = u * u * (3.0 - 2.0 * u)
			return lerpf(l[i - 1][1], l[i][1], u)
	return l[-1][1]
static func nach(t: float, hub: float, tempo: float, daempf: float) -> float: return 0.0 if t < 0.0 else hub * exp(-daempf * t) * sin(t * tempo)
## Hin und zurueck: holt bis vor aus, trifft bei T, haelt bis T + 0.34 und kommt heim
static func _hieb(s: float, T: float, aus: float, hin: float, ende: float) -> float: return lauf(s, [[0.0, 0.0], [T * 0.68, aus, "raus"], [T * 0.74, aus], [T, hin, "rein"], [T + 0.34, hin * 0.8], [ende, 0.0]])
func stell(z: float, was := "", s := 0.0, d := 0.0) -> void:
	var w := TAU / 12.8 * z; var r: Dictionary = RUHE[id]; var n: float = r.atem; var atem := sin(w * n); var sch := sin(w * n - 0.55); var gew: float = r.gewicht * sin(w * 2.0) + r.gewicht * 0.3 * sin(w * 3.0 + 1.0); var leh := 0.008 * sin(w * 2.0 - 0.4); var stau: float = r.federn * (0.5 - 0.5 * cos(w * n)); var schw := 6.0 * cos(w * 2.0); var glut := 1.0; var v := Vector2.ZERO; var dr: float = r.dreh * sin(w * 2.0 + 0.3)
	var g: Array = r.glied.map(func(q: Array) -> float: return q[0] * sin(w * q[1] - q[2])); if _haltung != "": g[0] *= 0.35      # im gehobenen Arm liegt Kraft
	soll = _haltung
	match was:
		"schlag":
			var T: float = TRIFFT[id]; var e := 1.10; var ruhig := lauf(s, [[0.0, 1.0], [0.15, 0.15], [0.9, 0.15], [e, 1.0]]); for i in 4: g[i] *= ruhig
			if s > T - 0.055 and s < T + 0.40: soll = "schlag"
			var im := soll == "schlag"; v.x = _hieb(s, T, -30.0, weit, 0.98); schw += lauf(s, [[0.0, 0.0], [T * 0.7, -18.0], [T + 0.03, 46.0, "rein"], [T + 0.35, -10.0], [e, 0.0]]); glut = lauf(s, [[0.0, 1.0], [T * 0.7, 1.4], [T, 2.6, "rein"], [0.9, 1.0]]); atem = atem * ruhig + _hieb(s, T, 1.2, -0.8, 1.0); sch = sch * ruhig + _hieb(s, T, 1.2, -0.6, 1.0)
			match id:
				"marthe": leh += _hieb(s, T, -0.075, 0.075, 1.0) + nach(s - T, 0.014, 18.0, 6.0); stau += _hieb(s, T, 20.0, 30.0, 1.0); g[0] += lauf(s, [[T - 0.055, 24.0], [T, -4.0, "="], [T + 0.10, 3.0], [T + 0.20, 0.0], [T + 0.39, 12.0, "rein"]]) if im else lauf(s, [[0.0, 0.0], [T * 0.70, 24.0, "raus"], [T - 0.056, 14.0, "rein"], [T + 0.40, 16.0], [e, 0.0]]); g[1] += nach(s - T, 12.0, 15.0, 5.0) if im else _hieb(s, T, 10.0, -8.0, e); g[2] += _hieb(s, T, -5.0, 5.0, 1.0); g[3] += _hieb(s, T, 8.0, -14.0, e)
				"hedwig": dr += lauf(s, [[0.0, 0.0], [T * 0.70, -13.0, "raus"], [T - 0.056, 8.0, "rein"], [T - 0.054, -20.0], [T, 2.0, "="], [T + 0.12, -2.5], [T + 0.25, 0.0], [T + 0.39, -10.0, "rein"], [T + 0.401, 10.0], [e, 0.0]]); v.y = -_hieb(s, T, 26.0, 8.0, 1.0); g[0] += lauf(s, [[T - 0.055, -28.0], [T, 4.0, "="], [T + 0.12, -2.0], [T + 0.3, 0.0]]) if im else _hieb(s, T, -20.0, 0.0, e); g[1] += _hieb(s, T, -9.0, 13.0, e) + nach(s - T, 9.0, 13.0, 4.0); g[2] += _hieb(s, T, -5.0, 6.0, 1.0)
				"pirmin": dr += _hieb(s, T, -8.0, 7.0, 1.0); v.y = lauf(s, [[0.0, 0.0], [T * 0.7, -34.0, "raus"], [T, 12.0, "rein"], [T + 0.3, 4.0], [1.0, 0.0]]); g[0] += lauf(s, [[0.0, 0.0], [T * 0.65, 17.0, "raus"], [T, -20.0, "rein"], [T + 0.22, 9.0], [T + 0.42, -6.0], [e, 0.0]]); g[1] += lauf(s, [[0.0, 0.0], [T * 0.65, -17.0, "raus"], [T, 20.0, "rein"], [T + 0.22, -9.0], [T + 0.42, 6.0], [e, 0.0]]); g[2] += (lauf(s, [[T - 0.055, 58.0], [T + 0.02, -24.0, "="], [T + 0.05, -24.0]]) if s < T + 0.05 else -24.0 * exp(-4.0 * (s - T - 0.05)) * cos((s - T - 0.05) * 12.0)) if im else _hieb(s, T, 26.0, -10.0, e); g[3] += _hieb(s, T, -10.0, 0.0, e)
		"abwehr":
			var T := HIEB; var e := 1.20; var ruhig := lauf(s, [[0.0, 1.0], [0.15, 0.25], [0.8, 0.25], [e, 1.0]]); for i in 4: g[i] *= ruhig
			if s > 0.10 and s < 0.86: soll = "abwehr"
			v.x = lauf(s, [[0.0, 0.0], [0.2, 8.0], [T, 10.0], [T + 0.06, -30.0, "raus"], [T + 0.34, 4.0], [0.86, 0.0]]); stau += lauf(s, [[0.0, 0.0], [0.16, 24.0], [T, 16.0], [T + 0.06, 34.0, "raus"], [T + 0.36, 10.0], [e, 0.0]]) * (0.0 if id == "pirmin" else 1.0); leh += lauf(s, [[0.0, 0.0], [T, 0.02], [T + 0.06, -0.06, "raus"], [T + 0.34, 0.01], [e, 0.0]]); schw += lauf(s, [[T, 0.0], [T + 0.06, -34.0, "raus"], [T + 0.3, 12.0], [e, 0.0]]); glut = lauf(s, [[T, 1.0], [T + 0.03, 2.8], [T + 0.5, 1.0]])
			match id:
				"marthe": g[0] += lauf(s, [[0.10, 40.0], [0.22, -5.0], [T, 0.0], [T + 0.06, -13.0, "raus"], [T + 0.32, 2.0], [0.74, 0.0], [0.86, 30.0]]) if soll == "abwehr" else lauf(s, [[0.0, 0.0], [0.10, 16.0], [0.86, 14.0], [e, 0.0]]); g[1] += nach(s - T, 10.0, 15.0, 5.0)
				"hedwig": dr += lauf(s, [[0.0, 0.0], [0.10, 9.0], [0.101, -10.0], [0.24, 0.0], [T, 0.0], [T + 0.06, -8.0, "raus"], [T + 0.3, 4.0], [T + 0.45, 0.0], [0.86, -8.0], [0.861, 8.0], [e, 0.0]]); g[0] += lauf(s, [[0.10, 30.0], [0.26, -4.0], [T, 0.0]]) + nach(s - T, -11.0, 15.0, 5.0) if soll == "abwehr" else 0.0; g[1] += nach(s, 9.0, 11.0, 3.0)
				"pirmin": dr += lauf(s, [[0.0, 0.0], [T, 3.0], [T + 0.06, -8.0, "raus"], [T + 0.36, 2.0], [e, 0.0]]); g[1] += lauf(s, [[0.10, -26.0], [0.24, 4.0], [T, 0.0], [T + 0.06, -9.0, "raus"], [T + 0.3, 3.0], [0.72, 0.0], [0.86, -20.0]]) if soll == "abwehr" else lauf(s, [[0.0, 0.0], [0.10, 14.0], [0.86, 14.0], [e, 0.0]]); g[0] += lauf(s, [[0.0, 0.0], [0.10, -12.0], [0.24, 5.0], [T, 0.0], [T + 0.07, 12.0], [e, 0.0]]); g[2] += nach(s - T, 17.0, 11.0, 3.2)
		"ducken": stau += lauf(s, [[0.0, 0.0], [0.10, 34.0, "raus"], [0.25, 26.0], [0.58, 0.0]]); v.x = lauf(s, [[0.0, 0.0], [0.06, -14.0, "raus"], [0.4, 0.0]]); g[0] += lauf(s, [[0.0, 0.0], [0.12, -8.0], [0.5, 0.0]]); schw += lauf(s, [[0.0, 0.0], [0.1, -22.0], [0.5, 0.0]])
		"wirke": atem += lauf(s, [[0.0, 0.0], [0.14, 1.6, "raus"], [0.7, 0.0]]); sch += lauf(s, [[0.0, 0.0], [0.14, 2.0, "raus"], [0.7, 0.0]]); var k := lauf(s, [[0.0, 0.0], [0.14, 1.0, "raus"], [0.3, 0.9], [0.72, 0.0]]); var auf: Array = {"marthe": [9.0, -8.0, -4.0, 10.0], "hedwig": [-13.0, 9.0, -4.0, 0.0], "pirmin": [14.0, -14.0, 14.0, -9.0]}[id]; for i in 4: g[i] += auf[i] * k
	var a := glatt([atem, sch, gew, leh, stau, schw, glut, v.x, v.y, dr], d); versatz = Vector2(a[7], a[8]); rotation_soll = deg_to_rad(a[9]); _winkel = g
	for q: Array in [["zeit", z], ["atem", a[0]], ["schultern", a[1]], ["gewicht", a[2]], ["leib_lehnen", a[3]], ["leib_stauchen", a[4]], ["schwung", a[5]], ["glutkraft", a[6]], ["winkel", Vector4(deg_to_rad(g[0]), deg_to_rad(g[1]), deg_to_rad(g[2]), deg_to_rad(g[3]))]]: _mat.set_shader_parameter(q[0], q[1])
## r = Ausschnitt im Bild
static func netz(r: Rect2, fuss: Vector2, nx: int, ny: int) -> ArrayMesh:
	var p := PackedVector2Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for y in ny + 1: for x in nx + 1:
		var u := Vector2(float(x) / nx, float(y) / ny); uv.append(u); p.append(r.position + u * r.size - fuss)
		if x < nx and y < ny: var i := y * (nx + 1) + x; ix.append_array([i, i + 1, i + nx + 2, i, i + nx + 2, i + nx + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
