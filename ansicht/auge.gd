class_name Auge
extends Sprite2D
## Das Auge im o des Logos. Es sucht: Der Blick springt, verharrt, streift langsam weiter, und ab und zu blinzelt es. Bilder aus tools/bilder/bogen.py logo
const ZIELE := [Vector2(-1.0, 0.15), Vector2(-0.8, 0.8), Vector2(-0.9, -0.5), Vector2(-0.35, 0.9), Vector2(0.9, 0.1), Vector2(0.75, 0.8), Vector2(0.85, -0.55), Vector2(0.3, -0.7)]      # erst links, dann rechts
var blick := Vector2.ZERO
var zu := 1.0                 # beim Start noch geschlossen, dann schlaegt es auf
var schreck := 0.0            # 1 = weit offen, starrt geradeaus
var _ziel := Vector2.ZERO
var _eile := 14.0
var _warte := 1.1             # so lange bleibt der Blick noch, wo er ist
var _blinzeln := 3.2
var _lid := -1.0              # Zeit im Lidschlag, unter 0 = keiner
var _schmal := 0.0            # zusammengekniffen, wenn es etwas genauer ansieht
var _seite := false
var _pupille := 1.0
var _r := RandomNumberGenerator.new()      # eigener Zufall, damit das Auge keine Saat verstellt
var _mat := ShaderMaterial.new()

func _init() -> void:
	texture = Stil.bild("ding/logo_auge"); texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _mat.shader = load("res://ansicht/auge.gdshader"); material = _mat
	_mat.set_shader_parameter("iris", Stil.bild("ding/logo_iris")); _mat.set_shader_parameter("lid", Stil.bild("ding/logo_lid"))
## Breite im Spiel
func gross(b: float) -> void: scale = Vector2.ONE * b / texture.get_width()
## Sieht kurz dorthin, p im Raum des Elternknotens
func sieh(p: Vector2) -> void: var v := p - position; _ziel = Vector2(clampf(v.x / 180.0, -1.0, 1.0), clampf(v.y / 180.0, -1.0, 1.0)); _eile = 16.0; _warte = 0.9; _schmal = 0.1
func erschrick(k: float) -> void: schreck = k; _ziel = Vector2.ZERO; _eile = 22.0; _warte = maxf(_warte, 1.3); _lid = -1.0; _schmal = 0.0
func blinzle() -> void: if _lid < 0.0: _lid = 0.0
func _suche() -> void:
	var a := _r.randf(); _schmal = 0.0
	if a < 0.22: _ziel = Vector2(clampf(-_ziel.x + _r.randf_range(-0.2, 0.2), -1.0, 1.0), clampf(_ziel.y + _r.randf_range(-0.2, 0.2), -1.0, 1.0)); _eile = 1.7; _warte = _r.randf_range(1.5, 2.1); _schmal = 0.22      # streift langsam hinueber
	elif a < 0.40: _ziel = (_ziel + Vector2(_r.randf_range(-0.35, 0.35), _r.randf_range(-0.3, 0.3))).clamp(-Vector2.ONE, Vector2.ONE); _eile = 18.0; _warte = _r.randf_range(0.25, 0.6); _schmal = 0.16               # sieht noch einmal genauer hin
	elif a < 0.48: _ziel = Vector2.ZERO; _eile = 9.0; _warte = _r.randf_range(1.0, 1.6)                                                                                                                  # sieht dich an
	else:
		_seite = not _seite; _ziel = ZIELE[_r.randi_range(0, 3) + (4 if _seite else 0)]; _eile = 15.0; _warte = _r.randf_range(0.55, 1.5); if _r.randf() < 0.3: blinzle()
func _process(d: float) -> void:
	_warte -= d; if _warte <= 0.0: _suche()
	blick = blick.lerp(_ziel, 1.0 - exp(-_eile * d)); schreck = maxf(schreck - d * 0.8, 0.0)
	_blinzeln -= d; if _blinzeln <= 0.0: _blinzeln = _r.randf_range(2.6, 6.0); blinzle()
	var soll := _schmal + 0.05 * (1.0 - schreck); if _lid >= 0.0: _lid += d; soll = 1.0 if _lid < 0.09 else soll; if _lid > 0.12: _lid = -1.0
	zu = lerpf(zu, soll, 1.0 - exp(-(34.0 if _lid >= 0.0 else 13.0) * d))
	_pupille = lerpf(_pupille, 0.5 if schreck > 0.25 else 1.0 + 0.25 * absf(_ziel.x - blick.x) - _schmal * 1.2 + 0.05 * sin(Time.get_ticks_msec() * 0.0021), 1.0 - exp(-9.0 * d))
	_mat.set_shader_parameter("blick", blick); _mat.set_shader_parameter("zu", clampf(zu, 0.0, 1.0)); _mat.set_shader_parameter("pupille", _pupille); _mat.set_shader_parameter("glut", 0.12 + 0.08 * sin(Time.get_ticks_msec() * 0.0013) + schreck)
