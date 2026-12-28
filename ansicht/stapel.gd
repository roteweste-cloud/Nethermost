class_name Stapelbild
extends Node2D
## Zeigt einen Stapel als Raster zum Blaettern
signal zu
const JE := 6
const SCHRITT := Vector2(178, 240)
var _titel := ""
var _unter := ""
var _karten: Array[Kartenbild] = []
var _wahl := 0
var _roll := 0.0
static func neu(titel: String, unter: String, l: Array) -> Stapelbild:
	var s := Stapelbild.new(); s._titel = titel; s._unter = unter; var o := l.duplicate()
	o.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _rang(a) < _rang(b))
	for k: Dictionary in o: var c := Kartenbild.neu(k); s._karten.append(c); s.add_child(c)
	return s
static func _rang(k: Dictionary) -> String: var d := Blatt.daten(k.id); return "%s|%s|%s|%d" % ["9" if d.art == "staub" else str((d.ader as Array).size()), "".join(d.ader), d.name, 0 if k.plus else 1]
func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; for i in _karten.size(): _karten[i].setze(_ort(i), 0.0, 1.0)
	var kopf := Leinwand.neu(_male_kopf); kopf.z_index = 60; add_child(kopf)
func _ort(i: int) -> Vector2: var n := mini(_karten.size(), JE); return Vector2(640 + (i % JE - (n - 1) * 0.5) * SCHRITT.x, 250 + (i / JE) * SCHRITT.y - _roll)
func _process(d: float) -> void:
	queue_redraw(); if Eingabe.gedrueckt("nein") or Eingabe.gedrueckt("ja") or Eingabe.gedrueckt("zieh") or Eingabe.gedrueckt("ablage"): zu.emit(); return
	var n := _karten.size(); if Eingabe.schritt("links"): _wahl = posmod(_wahl - 1, n)
	if Eingabe.schritt("rechts"): _wahl = posmod(_wahl + 1, n)
	if Eingabe.schritt("hoch"): _wahl = maxi(_wahl - JE, _wahl % JE)
	if Eingabe.schritt("runter"): _wahl = mini(_wahl + JE, n - 1)
	if Eingabe.maus:
		for i in n: if _karten[i].trifft(Eingabe.ort): _wahl = i
	else: _roll = lerpf(_roll, maxf((_wahl / JE - 1) * SCHRITT.y, 0.0), 1.0 - exp(-12.0 * d))
	for i in n: var c := _karten[i]; c.ziel_ort = _ort(i); c.ziel_mass = 1.18 if i == _wahl else 1.0; c.z_index = 20 if i == _wahl else 0; c.schein = 0.9 if i == _wahl else 0.0
func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventMouseButton or not e.pressed: return
	var bis := maxf(((_karten.size() - 1) / JE - 1) * SCHRITT.y, 0.0)
	if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _roll = minf(_roll + 90.0, bis)
	elif e.button_index == MOUSE_BUTTON_WHEEL_UP: _roll = maxf(_roll - 90.0, 0.0)
	else: zu.emit()
	get_viewport().set_input_as_handled()
func _draw() -> void: draw_rect(Rect2(-1000, -800, 3300, 2400), Color(0.02, 0.035, 0.05, 0.93))
func _male_kopf(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(-1000, -800, 3300, 900), Color(0.02, 0.035, 0.05, 0.97)); Stil.zeile(ci, Vector2(640, 62), "%s · %d" % [_titel, _karten.size()], 44, Stil.GOLD, "titel", 0, 6); if _unter != "": Stil.zeile(ci, Vector2(640, 88), _unter, 17, Stil.MATT, "kursiv", 0)
