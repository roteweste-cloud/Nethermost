class_name Figur
extends Node2D
## Eine gemalte Figur auf der Buehne. Ursprung ist der Fusspunkt. Heldin schaut nach rechts, Gegner nach links.
## hoch = Hoehe in Bildpunkten, fuss = waagerechter Fusspunkt im Bild, schwebt = Abstand vom Boden,
## weh1/weh2 = wehende Stellen (Mitte, Halbmesser) mit Kraft in Bildpunkten, farbe = Splitter beim Treffer und beim Tod
## teile = was sich beim Handeln regt: Zugname -> [Mitte x, y, Halbmesser x, y in Anteilen des Bilds, Weg x, y in Bildpunkten, fein]. fein = klein und mitten im Bild
## scheitel = oberster Punkt des Kopfs im Bild, wenn Rauch, Waffe oder Kette darueber hinausragen. Dort haengen Sprechblasen und Zahlen
## bunt = leuchtet in den Farben des Bilds statt orange (Glutkarten aus tools/bilder/leuchten.py)
const D := {
	"marthe": {"hoch": 350, "fuss": 0.476, "farbe": "5a7f86", "weh1": [0.24, 0.10, 0.22, 0.14], "weh2": [0.10, 0.62, 0.24, 0.18], "kraft": [7, 5], "schlag": ["marthe_schlag", 0.489], "abwehr": ["marthe_abwehr", 0.476]},
	"jost": {"hoch": 500, "fuss": 0.488, "scheitel": [0.52, 0.31], "farbe": "4a5a34", "schlag": ["jost_schlag", 0.438], "abwehr": ["jost_abwehr", 0.548], "wehrt": true, "licht": [-23, -192], "schein": 0.4},
	"hedwig": {"hoch": 380, "bunt": true, "fuss": 0.759, "scheitel": [0.638, 0.07], "farbe": "2f5fa8", "schlag": ["hedwig_schlag", 0.545], "abwehr": ["hedwig_abwehr", 0.526], "wehrt": true, "licht": [-36, -92], "schein": 0.35},
	"pirmin": {"hoch": 440, "bunt": true, "fuss": 0.56, "schwebt": 26, "farbe": "d8a63a", "schlag": ["pirmin_schlag", 0.502], "abwehr": ["pirmin_abwehr", 0.531], "wehrt": true, "licht": [-150, -90], "schein": 0.35},
	"odilie": {"hoch": 356, "fuss": 0.42, "farbe": "c9a03a"},
	"tropfling": {"hoch": 176, "fuss": 0.52, "farbe": "4fb8bd"},
	"sinterkriecher": {"hoch": 226, "fuss": 0.5, "farbe": "e59a7c", "weh1": [0.88, 0.15, 0.25, 0.25], "kraft": [6, 0]},
	"balgtier": {"hoch": 262, "fuss": 0.55, "farbe": "8a3f63", "weh1": [0.05, 0.62, 0.14, 0.2], "kraft": [5, 0]},
	"verirrter": {"hoch": 310, "fuss": 0.55, "farbe": "4b5a86"},
	"lampenmotte": {"hoch": 196, "fuss": 0.55, "schwebt": 108, "farbe": "c25a73", "weh1": [0.85, 0.25, 0.45, 0.42], "kraft": [9, 0]},
	"wurzelgreifer": {"hoch": 300, "fuss": 0.6, "farbe": "8a4a42"},
	"grubenpferd": {"hoch": 322, "fuss": 0.58, "farbe": "a9b7d6", "weh1": [0.35, 0.08, 0.35, 0.2], "weh2": [0.95, 0.5, 0.2, 0.3], "kraft": [5, 6], "bunt": true, "teile": {"ohren": [0.22, 0.09, 0.14, 0.09, 7, -9, 1], "scharren": [0.14, 0.70, 0.13, 0.20, -12, 16, 0], "tritt": [0.40, 0.76, 0.14, 0.20, -26, 6, 0], "durchgehen": [0.26, 0.72, 0.30, 0.24, -30, -10, 0]}},
	"russkind": {"hoch": 196, "fuss": 0.6, "farbe": "3a2f55"},
	"foerdermann": {"hoch": 372, "fuss": 0.52, "farbe": "a85a34"},
	"steiger": {"hoch": 384, "fuss": 0.68, "farbe": "3f8f80", "bunt": true, "teile": {"ruege": [0.12, 0.235, 0.20, 0.09, -16, 0, 0], "stock": [0.87, 0.34, 0.16, 0.50, -8, -34, 0], "erstarren": [0.6, 0.5, 0.3, 0.5, 0, 5, 0]}},
	"mottenlampe": {"hoch": 352, "fuss": 0.5, "schwebt": 46, "farbe": "b54a62", "weh1": [0.8, 0.25, 0.45, 0.45], "kraft": [8, 0]},
	"foerdermaschine": {"hoch": 424, "fuss": 0.55, "farbe": "a3392f"},
	"alter_mann": {"hoch": 432, "fuss": 0.6, "farbe": "3c5f66", "weh1": [0.38, 0.55, 0.18, 0.22], "kraft": [5, 0]},
	"stuetzennager": {"hoch": 236, "fuss": 0.55, "farbe": "7d9b3c"},
	"leerer_kittel": {"hoch": 250, "fuss": 0.59, "farbe": "a5524a", "weh1": [0.85, 0.8, 0.25, 0.25], "weh2": [0.15, 0.4, 0.18, 0.2], "kraft": [7, 4], "bunt": true, "teile": {"aermel": [0.12, 0.44, 0.20, 0.20, -34, 6, 0], "umarmen": [0.24, 0.48, 0.32, 0.26, -30, 4, 0], "haengen": [0.62, 0.62, 0.4, 0.4, 0, 12, 0], "kragen": [0.46, 0.2, 0.12, 0.24, 0, -6, 1]}},
	"lorenspinne": {"hoch": 200, "fuss": 0.63, "farbe": "a0562c"},
	"sporenpilz": {"hoch": 200, "fuss": 0.52, "farbe": "c03a6e"},
	"laternenwicht": {"hoch": 205, "fuss": 0.7, "farbe": "33406e", "weh1": [0.75, 0.6, 0.2, 0.3], "kraft": [5, 0]},
	"briefschwarm": {"hoch": 185, "fuss": 0.5, "farbe": "e6c98f", "schwebt": 84, "weh1": [0.8, 0.25, 0.35, 0.4], "weh2": [0.25, 0.3, 0.25, 0.35], "kraft": [9, 6]},
	"schutzmann": {"hoch": 272, "fuss": 0.57, "farbe": "4b6b7c"},
	"waeschegeist": {"hoch": 242, "fuss": 0.49, "farbe": "8fc7c4", "schwebt": 14, "weh1": [0.75, 0.85, 0.35, 0.3], "weh2": [0.1, 0.45, 0.2, 0.25], "kraft": [8, 6]},
	"kehrmaennchen": {"hoch": 190, "fuss": 0.66, "farbe": "7d7a3a", "weh1": [0.85, 0.45, 0.2, 0.3], "kraft": [4, 0]},
	"schluesselhund": {"hoch": 212, "fuss": 0.4, "farbe": "a5712c", "weh1": [0.95, 0.4, 0.15, 0.3], "kraft": [6, 0]},
	"droschke": {"hoch": 285, "fuss": 0.48, "farbe": "6a2c50"},
	"haustuer": {"hoch": 318, "fuss": 0.48, "farbe": "3a7a52", "bunt": true, "teile": {"klopfer": [0.46, 0.35, 0.09, 0.07, 0, -11, 1], "spalt": [0.46, 0.505, 0.15, 0.05, 0, -5, 1], "klemmen": [0.5, 0.77, 0.55, 0.09, 0, -9, 0], "zufallen": [0.46, 0.40, 0.36, 0.42, -16, 0, 0]}},
	"gasmann": {"hoch": 292, "fuss": 0.67, "farbe": "c08a26", "weh1": [0.15, 0.3, 0.2, 0.25], "kraft": [8, 0]},
	"uhrmann": {"hoch": 300, "fuss": 0.51, "farbe": "9a4a28"},
	"dachkatze": {"hoch": 166, "fuss": 0.45, "farbe": "c0502a", "weh1": [0.9, 0.2, 0.18, 0.3], "kraft": [7, 0]},
	"leuchtqualle": {"hoch": 215, "fuss": 0.5, "farbe": "c23a6a", "schwebt": 86, "weh1": [0.3, 0.75, 0.45, 0.35], "kraft": [9, 0]},
	"ankerkrebs": {"hoch": 226, "fuss": 0.64, "farbe": "3f7f86"},
	"glockenfisch": {"hoch": 198, "fuss": 0.5, "farbe": "b8782c", "schwebt": 78, "weh1": [0.95, 0.35, 0.2, 0.35], "weh2": [0.5, 0.85, 0.3, 0.2], "kraft": [7, 4]},
	"treibholzmann": {"hoch": 300, "fuss": 0.63, "farbe": "b07a3c"},
	"netzfrau": {"hoch": 304, "fuss": 0.5, "farbe": "3f7a56", "weh1": [0.2, 0.12, 0.28, 0.16], "kraft": [7, 0]},
	"flaschengeist": {"hoch": 276, "fuss": 0.42, "farbe": "a04ac0", "schwebt": 26, "weh1": [0.5, 0.15, 0.45, 0.25], "weh2": [0.3, 0.6, 0.3, 0.25], "kraft": [9, 5]},
	"rohrmuraene": {"hoch": 236, "fuss": 0.85, "farbe": "7a8a2c"},
	"igel": {"hoch": 200, "fuss": 0.34, "farbe": "5a3f62", "weh1": [0.95, 0.8, 0.1, 0.15], "kraft": [4, 0]},
	"matrose": {"hoch": 288, "fuss": 0.59, "farbe": "3f7f70", "weh1": [0.85, 0.6, 0.2, 0.3], "kraft": [5, 0]},
	"moewe": {"hoch": 186, "fuss": 0.5, "farbe": "d89a5a", "schwebt": 88, "weh1": [0.85, 0.3, 0.3, 0.4], "weh2": [0.1, 0.2, 0.25, 0.35], "kraft": [8, 6]},
	"hauskrabbe": {"hoch": 292, "fuss": 0.59, "farbe": "b8402f"},
	"fangarm": {"hoch": 236, "fuss": 0.47, "farbe": "7a3a80"},
	"fallstern": {"hoch": 168, "fuss": 0.5, "farbe": "f07a22", "schwebt": 96, "weh1": [0.8, 0.2, 0.4, 0.3], "kraft": [8, 0]},
	"wolkenschaf": {"hoch": 214, "fuss": 0.6, "farbe": "5a5c9c", "weh1": [0.5, 0.95, 0.6, 0.1], "kraft": [3, 0]},
	"papierdrachen": {"hoch": 188, "fuss": 0.5, "farbe": "d8482c", "schwebt": 104, "weh1": [0.9, 0.4, 0.25, 0.4], "weh2": [0.6, 0.2, 0.3, 0.3], "kraft": [9, 6]},
	"wetterhahn": {"hoch": 268, "fuss": 0.57, "farbe": "3f7f68", "weh1": [0.9, 0.3, 0.2, 0.3], "kraft": [5, 0]},
	"mondmotte": {"hoch": 206, "fuss": 0.5, "farbe": "4a4a8c", "schwebt": 92, "weh1": [0.8, 0.25, 0.4, 0.45], "kraft": [9, 0]},
	"regenmacher": {"hoch": 262, "fuss": 0.72, "farbe": "d8a02c"},
	"kraehe": {"hoch": 214, "fuss": 0.5, "farbe": "2c3c66", "schwebt": 34, "weh1": [0.8, 0.2, 0.35, 0.35], "weh2": [0.4, 0.2, 0.2, 0.25], "kraft": [7, 5]},
	"blitzgaenger": {"hoch": 278, "fuss": 0.28, "farbe": "6ac8d8", "weh1": [0.8, 0.2, 0.3, 0.25], "weh2": [0.15, 0.35, 0.2, 0.25], "kraft": [6, 6]},
	"himmelstraeger": {"hoch": 296, "fuss": 0.56, "farbe": "a8642c"},
	"windsbraut": {"hoch": 292, "fuss": 0.5, "farbe": "4fa89c", "schwebt": 8, "weh1": [0.7, 0.7, 0.4, 0.35], "weh2": [0.75, 0.12, 0.35, 0.2], "kraft": [10, 8]},
	"reifkind": {"hoch": 182, "fuss": 0.62, "farbe": "5aa8c8"},
	"nachtwaechter": {"hoch": 366, "fuss": 0.62, "farbe": "33664c", "weh1": [0.85, 0.75, 0.25, 0.3], "kraft": [6, 0]},
	"drehorgel": {"hoch": 326, "fuss": 0.46, "farbe": "a8342c"},
	"karussell": {"hoch": 366, "fuss": 0.49, "farbe": "b84a34", "bunt": true, "teile": {"drehen": [0.5, 0.56, 0.62, 0.22, -26, 0, 0], "schneller": [0.5, 0.56, 0.62, 0.22, 30, 0, 0], "abwurf": [0.13, 0.57, 0.18, 0.18, -40, -16, 0], "leer": [0.47, 0.39, 0.15, 0.07, 0, 5, 1]}},
	"leuchtturm": {"hoch": 392, "fuss": 0.41, "farbe": "b8442f"},
	"galionsfigur": {"hoch": 368, "fuss": 0.65, "farbe": "b8843c", "weh1": [0.8, 0.12, 0.3, 0.2], "kraft": [7, 0]},
	"taucher": {"hoch": 372, "fuss": 0.48, "farbe": "a8782c", "weh1": [0.85, 0.08, 0.2, 0.15], "kraft": [6, 0]},
	"gewitter": {"hoch": 366, "fuss": 0.51, "farbe": "4c4070", "schwebt": 8, "weh1": [0.5, 0.95, 0.5, 0.12], "kraft": [6, 0]},
	"halbmond": {"hoch": 384, "fuss": 0.65, "farbe": "e8982c"},
	"vogelscheuche": {"hoch": 396, "fuss": 0.63, "farbe": "7a3a52", "weh1": [0.75, 0.65, 0.25, 0.25], "kraft": [6, 0]},
	"mundloch": {"hoch": 418, "fuss": 0.5, "farbe": "6a6f52"},
	"turmuhr": {"hoch": 440, "fuss": 0.57, "farbe": "8a7a5a"},
	"buergermeister": {"hoch": 418, "fuss": 0.52, "farbe": "7a2430", "weh1": [0.8, 0.8, 0.25, 0.2], "kraft": [5, 0], "bunt": true, "teile": {"stempel": [0.28, 0.17, 0.30, 0.26, -34, 66, 0], "verordnung": [0.28, 0.17, 0.30, 0.26, -34, 66, 0], "erlass": [0.84, 0.30, 0.18, 0.22, 10, -22, 0], "steuer": [0.72, 0.60, 0.16, 0.12, -18, 0, 0], "rede": [0.55, 0.20, 0.13, 0.13, 0, -10, 1]}},
	"letzte_bahn": {"hoch": 372, "fuss": 0.33, "farbe": "3a6a4c"},
	"krake": {"hoch": 420, "fuss": 0.5, "farbe": "8a2c5c", "weh1": [0.1, 0.6, 0.2, 0.4], "weh2": [0.9, 0.55, 0.2, 0.4], "kraft": [6, 6]},
	"heimkehr": {"hoch": 416, "fuss": 0.52, "farbe": "2f6a5c", "weh1": [0.55, 0.3, 0.4, 0.3], "kraft": [8, 0]},
	"wal": {"hoch": 372, "fuss": 0.5, "farbe": "3a6a8c", "schwebt": 58, "weh1": [0.92, 0.12, 0.2, 0.25], "weh2": [0.45, 0.85, 0.25, 0.25], "kraft": [7, 5]},
	"sonne": {"hoch": 408, "fuss": 0.53, "farbe": "5a3030"},
	"himmelsschmied": {"hoch": 432, "fuss": 0.41, "farbe": "33407a"},
	"klopferin": {"hoch": 436, "fuss": 0.65, "farbe": "2f6a66", "weh1": [0.75, 0.8, 0.3, 0.25], "kraft": [7, 0]},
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
	set(v): lehnen = v; _wert("lehnen", v)
var stauchen := 0.0:
	set(v): stauchen = v; _wert("stauchen", v)
var blitz := 0.0:
	set(v): blitz = v; _wert("blitz", v)
var gluehen := 1.0:
	set(v): gluehen = v; _wert("gluehen", v)
var risse := 0.0                      # Ziele, denen der Shader weich nachlaeuft: 0 bis 1
var wut := 0.0
var brennend := 0.0
var dunkel := 0.0                     # so weit ist die Buehne abgedunkelt, von 0 bis 1
var feuer := 1.0                      # wie viel von der Glut im Felsarm brennt
var _zustand := {"risse": 0.0, "wut": 0.0, "brennend": 0.0, "dunkel": 0.0, "feuer": 1.0}
var stufe := 1                        # Felsarm: bis zum Ellbogen, bis zur Schulter, bis ins Gesicht
var _haltung := ["", 0.0]             # Bild, zu dem jede Bewegung zurueckkehrt. Leer = das eigene
var _tt: Tween
var _mat := ShaderMaterial.new()
var _bild := MeshInstance2D.new()
var _schatten := Sprite2D.new()
var _tw: Tween
var _zeit := 0.0
var _regung: Regung                   # nur Helden: Leerlauf, Schlag und Abwehr mit eigenen Gliedern (regung.gd)
var _was := ""                        # ihre laufende Bewegung und seit wann
var _seit := 0.0
var tempo := 1.0                       # so schnell laeuft der Kampf (Einstellung)
var _hieb := false                    # Abwehr: Trifft sie wirklich etwas?
func _wert(n: String, w: Variant) -> void:
	if _regung != null: _regung.alle(n, w)
	else: _mat.set_shader_parameter(n, w)

static func neu(id_: String, mass_ := 1.0) -> Figur:
	var f := Figur.new(); var d: Dictionary = D[id_]; f.id = id_; f.held = Helden.D.has(id_); f.mass = mass_; f.hoch = d.hoch * mass_; f.schwebt = d.get("schwebt", 0) * mass_; f.farbe = Color(d.farbe); f._zeit = randf() * 9.0; f._baue(); return f
## Steinstufe 1, 2 oder 3 zu 0 bis 5 Stein im Arm
static func steinstufe(n: int) -> int: return 1 if n < 2 else 2 if n < 4 else 3
static func schattenbild() -> Texture2D:
	if not _gitter.has("schatten"):
		var g := Gradient.new(); g.set_color(0, Color(0.01, 0.02, 0.04, 0.72)); g.set_color(1, Color(0.01, 0.02, 0.04, 0)); var t := GradientTexture2D.new(); t.gradient = g; t.width = 256; t.height = 64; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5); _gitter["schatten"] = t
	return _gitter["schatten"]
func _baue() -> void:
	var d: Dictionary = D[id]
	if held: _regung = Regung.neu(id, _mat); add_child(_regung); _regung.masstab = hoch / 1000.0; _regung.visible = id == "jost"; _bild.visible = id != "jost"
	else: _mat.shader = load("res://ansicht/figur.gdshader")
	_wert("ab", _zeit); _wert("hoch", hoch); _wert("bunt", 1.0 if d.has("bunt") else 0.0); _wert("lampe", 1.0 if held and not d.has("bunt") else 0.0)
	for w: String in ["weh1", "weh2"]: if d.has(w): _wert(w, Vector4(d[w][0], d[w][1], d[w][2], d[w][3]))
	if d.has("kraft"): _wert("wehkraft", Vector2(d.kraft[0], d.kraft[1]) * mass)
	_bild.material = _mat; _bild.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _schatten.texture = schattenbild(); add_child(_schatten); move_child(_schatten, 0); add_child(_bild); zeige(id, d.fuss)
	_schatten.scale = Vector2(breit * 0.95 / 256.0, breit * 0.95 / 256.0 * 0.8); _schatten.modulate.a = 1.0 if schwebt == 0.0 else 0.55
## Helden: jedes Bild neu aus der Zeit
func _rege_held(d: float) -> void:
	if _was != "":
		_seit += d * tempo; var bis := Regung.HIEB if id != "jost" else Jostregung.HIEB_TRIFFT; if _was == "abwehr" and not _hieb and _seit > bis - 0.02 and _seit < bis + 0.4: _seit = bis + 0.42; _regung.beginne()      # ohne Hieb faellt der Rueckstoss weg
		if _seit >= _regung.dauer(_was): _was = ""; _regung.beginne()
	_regung._haltung = "abwehr" if _haltung[0] != "" else ""; _regung.stell(_zeit, _was, _seit, d)
	if id != "jost":
		var q := [id, D[id].fuss]; if _regung.soll == "schlag": q = D[id].schlag
		elif _regung.soll == "abwehr": q = D[id].abwehr
		if _zeigt != q[0]: zeige(q[0], q[1])
	_setze()
var _zeigt := ""
func tue(was: String, ab := 0.0) -> void: _was = was; _seit = ab; _regung.beginne()
## So weit bewegt sich ein Punkt des Bilds (Anteile) gerade mit seinem Glied
func regung_an(u: float, v: float) -> Vector2: return _regung.an(u, v) if _regung != null else Vector2.ZERO
## Wechselt das Bild, zum Beispiel in die Schlaghaltung
func zeige(n: String, fuss: float) -> void:
	_zeigt = n; var grund := n
	if held and stufe > 1 and Stil.gibt("figur/%s_%d" % [n, stufe]): n += "_%d" % stufe
	if not Stil.gibt("figur/" + n): n = id; fuss = D[id].fuss
	var t := Stil.bild("figur/" + n); var b := hoch * t.get_width() / t.get_height(); if n == id: breit = b; _wert("masse", Vector2(b, hoch))
	if held:
		var g := t.get_size(); if id != "jost" or _bild.texture == null or _bild.texture != t: _regung.bild(grund, stufe if n != id else 1) if id == "jost" else _regung.bild(grund, stufe, fuss, g)
		var m := hoch / g.y; _bild.scale = Vector2(m, m); _regung.scale = Vector2(m, m); _regung.masstab = m; var kh := "h|" + n; if not _gitter.has(kh): _gitter[kh] = Regung.netz(Rect2(Vector2.ZERO, g), Vector2(fuss * g.x, 0.985 * g.y), 60, 60)
		_bild.mesh = _gitter[kh]; _bild.texture = t; _mat.set_shader_parameter("glut", Stil.bild("figur/" + n + "_glut")); return
	var k := "%s|%d" % [n, roundi(hoch)]; if not _gitter.has(k): _gitter[k] = _netz(b, fuss)
	_bild.mesh = _gitter[k]; _bild.texture = t; _wert("glut", Stil.bild("figur/" + n + "_glut"))
## Bild, in dem sie stehen bleibt, zum Beispiel mit erhobenem Arm oder mit offener Tuer. Ohne Angabe das eigene
func halte(n := "", fuss := 0.0) -> void:
	if _haltung[0] == n: return
	_haltung = [n, fuss]; if not (_tw and _tw.is_valid() and _tw.is_running()): _stelle()
func _stelle() -> void:
	if _haltung[0] == "": zeige(id, D[id].fuss)
	else: zeige(_haltung[0], _haltung[1])
func setze_stein(n: int) -> void: var s := steinstufe(n); if s != stufe: stufe = s; _stelle()
## Laesst ein Teil sich regen und aufleuchten: hin und zurueck, mal Male. Gibt false zurueck, wenn die Figur es nicht hat
func rege(n: String, mal := 1, dauer := 0.30) -> bool:
	if not D[id].get("teile", {}).has(n): return false
	var q: Array = D[id].teile[n]; if _tt and _tt.is_valid(): _tt.kill()
	_wert("teil", Vector4(q[0], q[1], q[2], q[3])); _wert("teil_fein", float(q[6])); _tt = create_tween(); var weg := Vector2(q[4], q[5]) * mass
	for i in mal: _tt.tween_method(_teil.bind(weg), 0.0, 1.0, dauer * 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); _tt.tween_method(_teil.bind(weg), 1.0, 0.0, dauer * 0.65).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	return true
func _teil(a: float, weg: Vector2) -> void: _wert("teil_an", clampf(a, 0.0, 1.0)); _wert("teil_weg", weg * a)
## Punkt des Bilds (Anteile von links und oben) auf der Buehne
func punkt(u: float, v: float) -> Vector2: return position + Vector2((u - D[id].fuss) * breit, versatz.y - schwebt + (v - 0.985) * hoch)
func _netz(b: float, fuss: float) -> ArrayMesh:
	const NX := 18; const NY := 22
	var p := PackedVector2Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for y in NY + 1: for x in NX + 1:
		var u := Vector2(float(x) / NX, float(y) / NY); uv.append(u); p.append(Vector2((u.x - fuss) * b, (u.y - 0.985) * hoch))
		if x < NX and y < NY: var i := y * (NX + 1) + x; ix.append_array([i, i + 1, i + NX + 2, i, i + NX + 2, i + NX + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _process(d: float) -> void:
	_zeit += d; if _regung != null: _rege_held(d)
	elif schwebt > 0.0: _setze()
	for n: String in _zustand: var soll: float = get(n); if _zustand[n] != soll: _zustand[n] = move_toward(_zustand[n], soll, d * 2.2); _wert(n, _zustand[n])
func _setze() -> void:
	var s := schwebt + (sin(_zeit * 1.7) * 9.0 * mass if schwebt > 0.0 else 0.0); var v := versatz + (_regung.versatz if _regung != null else Vector2.ZERO); position = ort + Vector2(v.x, 0); _bild.position = Vector2(0, v.y - s); if _regung != null: _bild.rotation = _regung.rotation_soll; _regung.position = _bild.position
	_schatten.scale.y = _schatten.scale.x * 0.8
func mitte() -> Vector2: return position + Vector2(0, versatz.y - schwebt - hoch * (0.985 - D[id].scheitel[1] if D[id].has("scheitel") else 1.0) * 0.5)
func kopf() -> Vector2:
	if D[id].has("scheitel"): var s: Array = D[id].scheitel; return ort + Vector2((s[0] - D[id].fuss) * breit, (s[1] - 0.985) * hoch - schwebt)
	return ort + Vector2((0.5 - D[id].fuss) * breit, -schwebt - hoch)
## Waagerechte Mitte des Bilds am Boden, dort haengt der Lebensbalken
func boden() -> Vector2: return ort + Vector2((0.5 - D[id].fuss) * breit * 0.7, 0)
func flaeche() -> Rect2: return Rect2(ort + Vector2(-D[id].fuss * breit, -schwebt - hoch), Vector2(breit, hoch + schwebt * 0.4))
## Trifft der Zeiger die Figur? Es gilt ihr Standplatz und, mitten in einer Bewegung, auch die Stelle, an der man sie sieht
func trifft(p: Vector2) -> bool: return flaeche().grow(16).has_point(p) or flaeche().grow(16).has_point(p - versatz)

# --- Bewegungen. Jede gibt die Zeit bis zum Aufprall zurueck ---
## Helden: Was vom letzten Treffer uebrig ist, gleitet zurueck, die neue Bewegung laeuft schon
func _heim() -> void: var t := _neu().set_parallel(); t.tween_property(self, "versatz", Vector2.ZERO, 0.1); t.tween_property(self, "lehnen", 0.0, 0.1); t.tween_property(self, "stauchen", 0.0, 0.1); t.tween_property(self, "blitz", 0.0, 0.1)
func _neu() -> Tween:
	if _tw and _tw.is_valid(): _tw.kill()
	if D[id].has("schlag") and not held: _stelle()
	_tw = create_tween(); return _tw
func schlage(weit := 95.0) -> float:
	if _regung != null: _heim(); _regung.weit = weit; var ab := 0.14 if _was == "schlag" and _seit >= _regung.trifft("schlag") else 0.0; tue("schlag", ab); return _regung.trifft("schlag") - ab      # der naechste Hieb einer Folge holt kuerzer aus
	var r := 1.0 if held else -1.0; var t := _neu(); var d: Dictionary = D[id]
	t.tween_property(self, "versatz", Vector2(-26 * r, 0), 0.10).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); t.parallel().tween_property(self, "lehnen", -0.10 * r, 0.10); t.parallel().tween_property(self, "stauchen", 0.05, 0.10)
	if d.has("schlag"): t.tween_callback(zeige.bind(d.schlag[0], d.schlag[1]))
	t.tween_property(self, "versatz", Vector2(weit * r, 0), 0.08).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(self, "lehnen", 0.16 * r, 0.08); t.parallel().tween_property(self, "stauchen", -0.03, 0.08)
	t.tween_property(self, "lehnen", 0.10 * r, 0.06); t.tween_interval(0.2)
	if d.has("schlag"): t.tween_callback(_stelle)
	t.tween_property(self, "versatz", Vector2.ZERO, 0.22).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC); t.parallel().tween_property(self, "lehnen", 0.0, 0.22); t.parallel().tween_property(self, "stauchen", 0.0, 0.22); return 0.18
## Deckung nehmen oder einen Hieb abwettern: kurz in die Abwehrhaltung. Nur fuer Figuren, deren Abwehrbild nicht schon der Eigenkraft gehoert
func wehre(stoss := 0.0) -> void:
	if _regung != null:
		_heim(); _hieb = stoss > 0.0; if not D[id].get("wehrt", false): if _haltung[0] == "": tue("ducken")
		elif _hieb: tue("abwehr", (Jostregung.HIEB_TRIFFT if id == "jost" else Regung.HIEB) - 0.03)
		elif _was != "abwehr": tue("abwehr")
		return
	if not D[id].get("wehrt", false): return
	var t := _neu(); zeige(D[id].abwehr[0], D[id].abwehr[1])
	t.tween_property(self, "versatz", Vector2(-10 - stoss, 0), 0.06); t.parallel().tween_property(self, "stauchen", 0.04, 0.06)
	t.tween_property(self, "versatz", Vector2(4, 0), 0.20).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); t.parallel().tween_property(self, "stauchen", 0.0, 0.18)
	t.tween_interval(0.28); t.tween_callback(_stelle); t.tween_property(self, "versatz", Vector2.ZERO, 0.16); t.parallel().tween_property(self, "lehnen", 0.0, 0.16)
## Der Fang: Arm hoch, der Hieb zerschellt daran. Danach senkt sie ihn wieder
func fange() -> void:
	if _regung != null: _heim(); _haltung = ["", 0.0]; _hieb = true; tue("abwehr", Regung.HIEB - 0.03); gluehen = 4.0; create_tween().tween_property(self, "gluehen", 1.0, 0.8); return
	var t := _neu(); zeige(D[id].abwehr[0], D[id].abwehr[1]); _haltung = ["", 0.0]; gluehen = 4.0
	t.tween_property(self, "versatz", Vector2(-22, 0), 0.05); t.parallel().tween_property(self, "lehnen", -0.05, 0.05); t.parallel().tween_property(self, "stauchen", 0.05, 0.05)
	t.tween_property(self, "versatz", Vector2(12, 0), 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); t.parallel().tween_property(self, "lehnen", 0.03, 0.2); t.parallel().tween_property(self, "stauchen", 0.0, 0.2); t.parallel().tween_property(self, "gluehen", 1.0, 0.8)
	t.tween_interval(0.25); t.tween_callback(_stelle); t.tween_property(self, "versatz", Vector2.ZERO, 0.2); t.parallel().tween_property(self, "lehnen", 0.0, 0.2)
## Kraft sammeln statt schlagen
func wirke() -> float:
	if _regung != null and id != "jost": tue("wirke")
	var t := _neu(); t.tween_property(self, "stauchen", 0.06, 0.09); t.tween_property(self, "stauchen", -0.045, 0.10).set_ease(Tween.EASE_OUT); t.parallel().tween_property(self, "versatz", Vector2(0, -9), 0.10); t.parallel().tween_property(self, "gluehen", 3.2, 0.10)
	t.tween_property(self, "stauchen", 0.0, 0.18); t.parallel().tween_property(self, "versatz", Vector2.ZERO, 0.16); t.parallel().tween_property(self, "gluehen", 1.0, 0.45); return 0.14
func wanke(kraft := 1.0, f := Color.WHITE) -> void:
	var r := -1.0 if held else 1.0; var t := _neu(); _wert("blitzfarbe", f); blitz = 0.85
	t.tween_property(self, "versatz", Vector2(20 * r * kraft, 0), 0.05); t.parallel().tween_property(self, "lehnen", 0.09 * r * kraft, 0.05); t.parallel().tween_property(self, "blitz", 0.0, 0.16)
	t.tween_property(self, "versatz", Vector2.ZERO, 0.26).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); t.parallel().tween_property(self, "lehnen", 0.0, 0.26); t.parallel().tween_property(self, "stauchen", 0.0, 0.1)
func leuchte(f: Color, stark := 0.55) -> void: _wert("blitzfarbe", f); blitz = stark; create_tween().tween_property(self, "blitz", 0.0, 0.35)
func ruhe() -> void:
	if _tw and _tw.is_valid(): _tw.kill()
	_was = ""; versatz = Vector2.ZERO; lehnen = 0.0; stauchen = 0.0; blitz = 0.0; _stelle()
