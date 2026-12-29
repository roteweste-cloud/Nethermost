class_name HeldenAmSchacht
extends Node2D
## Die vier am Rand des Schachts leben: Schal, Zopf, Rock und Mantel wehen, das Lot pendelt, der Ofen raucht und glimmt, Pirmin bewegt die Fluegel und ein Vogel kreist um ihn. Und ganz unten lebt auch etwas.
## Haengt am Grundbild, alle Masse sind Bildpunkte von kunst/ort/titel.jpg. Teile und Orte aus tools/bilder/startbild.py
const ORT := {"schal": Vector2(316, 1163), "rock": Vector2(363, 1261), "mantel": Vector2(758, 1399), "lot": Vector2(729, 1401), "fluegel_l": Vector2(929, 1359), "fluegel_r": Vector2(997, 1333), "pirmin": Vector2(962, 1351), "rauch": Vector2(438, 1084)}
const HUEFTE := Vector2(818, 1418)         # hier haengt die Kette des Lots
const SCHULTER_L := Vector2(1014, 1405)
const SCHULTER_R := Vector2(1019, 1402)
const OFEN := Vector2(650, 1358)
const LATERNE := Vector2(933, 1500)
const TIEFE := Vector2(933, 1252)          # Mitte des Auges im Abgrund
var _t := 0.0
var _teil := {}
var _vogel := Sprite2D.new()
var _schatten := Sprite2D.new()          # hebt ihn von Pirmins gelben Fluegeln ab
var _tief := Sprite2D.new()
var _licht := Node2D.new()
var _boe := 0.0
var _blick := Vector2.ZERO                 # das Auge in der Tiefe: traege, nur ein Hauch
var _ziel := Vector2.ZERO
var _warte := 2.0
var _lid := 9.0                            # Zeit bis zum naechsten Lidschlag, unter 0 laeuft er
var _r := RandomNumberGenerator.new()      # eigener Zufall, damit das Startbild keine Saat verstellt

func _init() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_tief.texture = Stil.bild("titel/auge"); _tief.position = TIEFE; _tief.material = _mat("tiefe"); add_child(_tief)
	_setze("rauch", ORT.rauch, "rauch"); _setze("schal", ORT.schal, "wehen", {"anker": Vector2(130, 34), "laenge": 112.0, "richtung": Vector2(-1, 0.35), "hub": 7.5, "welle": 0.062, "tempo": 4.3})
	_setze("rock", ORT.rock, "wehen", {"anker": Vector2(80, 22), "laenge": 84.0, "richtung": Vector2(-0.25, 1), "hub": 5.0, "welle": 0.05, "tempo": 3.1}); _setze("mantel", ORT.mantel, "wehen", {"anker": Vector2(74, 20), "laenge": 92.0, "richtung": Vector2(0, 1), "hub": 5.0, "welle": 0.042, "tempo": 2.5})
	_setze("lot", HUEFTE); _schatten.texture = Effekt.weich(); _schatten.modulate = Color(0.12, 0.05, 0.02, 0.6); _schatten.show_behind_parent = true; _vogel.add_child(_schatten); add_child(_vogel); _setze("pirmin", ORT.pirmin); _setze("fluegel_l", SCHULTER_L); _setze("fluegel_r", SCHULTER_R); _licht.draw.connect(_leuchte); add_child(_licht)
func _mat(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://ansicht/titel_%s.gdshader" % n); return m
## Teil n mit Drehpunkt p an seinen gemalten Platz
func _setze(n: String, p: Vector2, art := "", werte := {}) -> void:
	var s := Sprite2D.new(); s.texture = Stil.bild("titel/" + n); s.centered = false; s.offset = ORT[n] - p; s.position = p; _teil[n] = s; add_child(s)
	if art != "": var m := _mat(art); s.material = m; m.set_shader_parameter("mass", s.texture.get_size()); for k: String in werte: m.set_shader_parameter(k, werte[k])
func _process(d: float) -> void:
	_t += d; _boe = 0.72 + 0.28 * sin(_t * 0.61) * sin(_t * 0.23 + 1.0) + 0.2 * maxf(sin(_t * 0.37), 0.0)      # der Wind aus dem Schacht kommt in Boeen
	for n: String in ["schal", "rock", "mantel"]: _teil[n].material.set_shader_parameter("zeit", _t); _teil[n].material.set_shader_parameter("wind", _boe)
	_teil.rauch.material.set_shader_parameter("zeit", _t); _teil.lot.rotation = 0.085 * sin(_t * 1.75) + 0.02 * sin(_t * 0.9)
	var f := sin(_t * 1.5) * 0.5 + 0.5; var zuck := pow(maxf(sin(_t * 0.52), 0.0), 24.0) * sin(_t * 15.0)      # ruhiges Heben, ab und zu schuettelt er sie
	_teil.fluegel_l.rotation = 0.075 * f + 0.05 * zuck; _teil.fluegel_l.scale.x = 1.0 + 0.05 * f; _teil.fluegel_r.rotation = -0.075 * f - 0.05 * zuck; _teil.fluegel_r.scale.x = 1.0 + 0.05 * f
	_fliege(); _spaehe(d); _licht.queue_redraw()
## Der Vogel kreist um Pirmin: hinten herum verdecken ihn Kopf und Schultern
func _fliege() -> void:
	var w := _t * 1.15; var tief := sin(w); var hinten := tief < 0.0; _vogel.position = Vector2(1020 + cos(w) * 122.0, 1362 + tief * 34.0 + 11.0 * sin(_t * 2.3) + 8.0 * sin(_t * 0.7))
	var gleitet := fmod(_t, 3.4) > 2.7; _vogel.texture = Stil.bild("vogel/0_" + ("auf" if gleitet or fmod(_t * 5.5, 1.0) < 0.5 else "ab")); _vogel.flip_h = not hinten
	_vogel.scale = Vector2.ONE * (0.33 + 0.05 * tief); _vogel.scale.x *= clampf(absf(tief) * 2.2, 0.45, 1.0); _vogel.rotation = (0.16 if hinten else -0.16) * cos(w); _schatten.visible = not hinten; _schatten.position = Vector2(0, 26); _schatten.scale = Vector2(210, 170) / _schatten.texture.get_size(); _vogel.modulate = Color(0.8, 0.82, 0.9) if hinten else Color.WHITE
	move_child(_vogel, _teil.pirmin.get_index() - (1 if _vogel.get_index() < _teil.pirmin.get_index() else 0) if hinten else get_child_count() - 2)
func _spaehe(d: float) -> void:
	_warte -= d; if _warte <= 0.0: _warte = _r.randf_range(2.4, 5.5); _ziel = Vector2(_r.randf_range(-1.0, 1.0), _r.randf_range(-0.6, 0.6))
	_blick = _blick.lerp(_ziel, 1.0 - exp(-1.5 * d)); _lid -= d; if _lid < -1.1: _lid = _r.randf_range(9.0, 17.0)
	var m: ShaderMaterial = _tief.material; m.set_shader_parameter("blick", _blick); m.set_shader_parameter("weite", 1.0 + 0.13 * sin(_t * 0.8)); m.set_shader_parameter("zu", sin(clampf(-_lid / 1.1, 0.0, 1.0) * PI))
func _schein(p: Vector2, r: float, c: Color) -> void: _licht.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
func _leuchte() -> void:
	var g := 0.5 + 0.25 * sin(_t * 2.1) + 0.15 * sin(_t * 7.3) + 0.1 * sin(_t * 12.7); _schein(OFEN, 58.0, Color(1.0, 0.5, 0.12, 0.10 + 0.26 * g)); _schein(OFEN + Vector2(0, -28), 22.0, Color(1.0, 0.45, 0.1, 0.05 + 0.25 * g))
	_schein(LATERNE, 62.0, Color(1.0, 0.85, 0.45, 0.13 + 0.05 * sin(_t * 1.7) + 0.03 * sin(_t * 9.1)))
	for i in 5: var q := fmod(_t * 0.42 + i * 0.2, 1.0); _schein(OFEN + Vector2(sin(i * 2.4 + _t) * 14.0 - 34.0 * q, -20 - 95.0 * q), 2.6, Color(1.0, 0.65, 0.25, 0.9 * sin(q * PI)))      # Funken
