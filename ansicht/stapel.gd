class_name Stapelbild
extends Node2D
## Zeigt einen Stapel als Raster zum Blaettern. Sortiert nach Ader, Kosten oder, wo sie bekannt ist, nach Reihenfolge (behalten bzw. Klick auf die Knoepfe)
signal zu
const JE := 6
const SCHRITT := Vector2(178, 240)
var _titel := ""
var _unter := ""
var _karten: Array[Kartenbild] = []
var _wahl := 0
var _roll := 0.0
var _folge := false                    # die Reihenfolge ist kein Geheimnis
var _sortiert := "ader"
var _t := 0.0                          # beim Oeffnen werden die Karten reihum auf den Tisch gelegt
static func neu(titel: String, unter: String, l: Array, folge := false) -> Stapelbild:
	var s := Stapelbild.new(); s._titel = titel; s._unter = unter; s._folge = folge
	for i in l.size(): var c := Kartenbild.neu(l[i]); c.set_meta("i", i); s._karten.append(c); s.add_child(c)
	s._sortiere("ader"); return s
func _arten() -> Array: return ["ader", "kosten"] + (["folge"] if _folge else [])
func _sortiere(wie: String) -> void:
	_sortiert = wie; var alt := _karten[_wahl] if _wahl < _karten.size() else null; _karten.sort_custom(func(a: Kartenbild, b: Kartenbild) -> bool: return _wert(a) < _wert(b)); if is_inside_tree(): _wahl = maxi(_karten.find(alt), 0)
func _wert(c: Kartenbild) -> String:
	var i: int = c.get_meta("i"); return "%03d" % i if _sortiert == "folge" else ("%02d|" % (90 if Blatt.hindernis(c.karte.id) else maxi(Blatt.kosten(c.karte, Stil.wer), 0)) if _sortiert == "kosten" else "") + "%s|%03d" % [_rang(c.karte), i]
## Eine Zeile ueber den ganzen Stapel: Arten und mittlere Kosten
static func fassung(l: Array) -> String:
	var n := {"angriff": 0, "handgriff": 0, "schicht": 0, "fluch": 0, "staub": 0}; var licht := 0; var zahlt := 0
	for k: Dictionary in l: n[Blatt.daten(k.id).art] += 1; if not Blatt.hindernis(k.id): licht += maxi(Blatt.kosten(k, Stil.wer), 0); zahlt += 1
	var o := []; for q: Array in [["angriff", "Angriff", "Angriffe"], ["handgriff", "Handgriff", "Handgriffe"], ["schicht", "Schicht", "Schichten"], ["fluch", "Fluch", "Flüche"], ["staub", "Hindernis", "Hindernisse"]]: if n[q[0]] > 0: o.append("%d %s" % [n[q[0]], q[1] if n[q[0]] == 1 else q[2]])
	if zahlt > 0: o.append(("im Schnitt Zahl %s" if Stil.wer == "hedwig" else "im Schnitt %s Licht") % ("%.1f" % (float(licht) / zahlt)).replace(".", ","))
	return " · ".join(o)
func _knopf(i: int) -> Rect2: return Rect2(960 + i * 104, 68, 98, 30)
static func _rang(k: Dictionary) -> String: var d := Blatt.daten(k.id); return "%s|%s|%s|%d" % ["9" if Blatt.hindernis(k.id) else str((d.ader as Array).size()), "".join(d.ader), d.name, 0 if k.plus else 1]
func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; for i in _karten.size(): _karten[i].setze(Vector2(640, 940) if i < 24 else _ort(i), 0.0, 1.0)
	var kopf := Leinwand.neu(_male_kopf); kopf.z_index = 60; add_child(kopf)
func _ort(i: int) -> Vector2: var n := mini(_karten.size(), JE); return Vector2(640 + (i % JE - (n - 1) * 0.5) * SCHRITT.x, 250 + (i / JE) * SCHRITT.y - _roll)
func _process(d: float) -> void:
	_t += d; queue_redraw(); if Eingabe.gedrueckt("nein") or Eingabe.gedrueckt("ja") or Eingabe.gedrueckt("zieh") or Eingabe.gedrueckt("ablage"): zu.emit(); return
	if Eingabe.gedrueckt("behalten"): Klang.spiele("karte"); _sortiere(_arten()[(_arten().find(_sortiert) + 1) % _arten().size()])
	var n := _karten.size(); if Eingabe.schritt("links"): _wahl = posmod(_wahl - 1, n)
	if Eingabe.schritt("rechts"): _wahl = posmod(_wahl + 1, n)
	if Eingabe.schritt("hoch"): _wahl = maxi(_wahl - JE, _wahl % JE)
	if Eingabe.schritt("runter"): _wahl = mini(_wahl + JE, n - 1)
	if Eingabe.maus:
		for i in n: if _karten[i].trifft(Eingabe.ort): _wahl = i
	else: _roll = lerpf(_roll, maxf((_wahl / JE - 1) * SCHRITT.y, 0.0), 1.0 - exp(-12.0 * d))
	for i in n: var c := _karten[i]; if _t >= i * 0.016 or i >= 24: c.ziel_ort = _ort(i); c.ziel_mass = 1.18 if i == _wahl else 1.0; c.z_index = 20 if i == _wahl else 0; c.schein = 0.9 if i == _wahl else 0.0
func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventMouseButton or not e.pressed: return
	var bis := maxf(((_karten.size() - 1) / JE - 1) * SCHRITT.y, 0.0)
	if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _roll = minf(_roll + 90.0, bis)
	elif e.button_index == MOUSE_BUTTON_WHEEL_UP: _roll = maxf(_roll - 90.0, 0.0)
	else:
		if e.button_index == MOUSE_BUTTON_LEFT: for i in _arten().size(): if _knopf(i).has_point(Eingabe.maus_in(self)): Klang.spiele("karte"); _sortiere(_arten()[i]); get_viewport().set_input_as_handled(); return
		zu.emit()
	get_viewport().set_input_as_handled()
func _draw() -> void:
	var t := Stil.bild("ort/tisch"); var b := t.get_width() * 800.0 / t.get_height(); draw_rect(Rect2(-1000, -800, 3300, 2400), Color("0d1016")); draw_texture_rect(t, Rect2(640 - b * 0.5, 0, b, 800), false, Color(0.62, 0.64, 0.7)); _licht(self)
	var s := get_viewport_rect().size; Schirm.rahme(self, 640 - s.x * 0.5, 640 + s.x * 0.5, 800 - s.y, 640 - b * 0.5, Color("0d1016"))
## Die Laterne links oben flackert ueber den Tisch
func _licht(ci: CanvasItem) -> void: var f := 0.8 + 0.12 * sin(_t * 5.3) * sin(_t * 2.1) + 0.08 * sin(_t * 1.4); ci.draw_texture_rect(Effekt.weich(), Rect2(-190, -170, 620, 620), false, Color(1.0, 0.62, 0.22, 0.26 * f))
func _male_kopf(ci: CanvasItem) -> void:
	# Oben liegt der Tisch noch einmal ueber den Karten, die darunter wegrollen
	var t := Stil.bild("ort/tisch"); var m := t.get_height() / 800.0; var b := t.get_width() / m; ci.draw_rect(Rect2(-1000, -800, 3300, 801), Color("0d1016")); ci.draw_texture_rect_region(t, Rect2(640 - b * 0.5, 0, b, 104), Rect2(0, 0, t.get_width(), 104 * m), Color(0.30, 0.31, 0.36)); Schirm.verlauf(ci, Rect2(640 - b * 0.5, 104, b, 16), Color(0, 0, 0, 0.45), Color(0, 0, 0, 0))
	Stil.zeile(ci, Vector2(640, 52), "%s · %d" % [_titel, _karten.size()], 42, Stil.GOLD, "titel", 0, 6); Stil.zeile(ci, Vector2(640, 76), fassung(_karten.map(func(c: Kartenbild) -> Dictionary: return c.karte)), 18, Stil.BEIN, "text", 0)
	if _unter != "": Stil.zeile(ci, Vector2(640, 95), _unter, 16, Stil.MATT, "kursiv", 0)
	var a := _arten(); for i in a.size(): var r := _knopf(i); var an: bool = a[i] == _sortiert; Stil.tafel(ci, r, Stil.GOLD if an else Color(0.4, 0.42, 0.42, 0.6), Color(0.14, 0.22, 0.25) if an else Color(0.05, 0.08, 0.1), 6.0); Stil.zeile(ci, r.get_center() + Vector2(0, 6), {"ader": "Ader", "kosten": "Zahl" if Stil.wer == "hedwig" else "Kosten", "folge": "Reihenfolge"}[a[i]], 17, Color("ffe3ae") if an else Stil.MATT, "fett", 0)
	Schirm.taste(ci, Vector2(940, 83), "behalten")
	if _wahl < _karten.size() and (not Eingabe.maus or _karten[_wahl].trifft(Eingabe.ort)): var c := _karten[_wahl]; Erklaerung.neben(ci, c.karte, c.ziel_ort, c.ziel_mass, INF, 106.0)
