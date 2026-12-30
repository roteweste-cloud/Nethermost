class_name Grosskarte
extends Node2D
## Eine Karte gross ansehen, mit allen Begriffen daneben. Liegt ueber jedem Bildschirm, der Karten zeigt, und veraendert nichts.
## Links und rechts blaettern durch die Karten der Anzeige, "ja" zeigt die geschaerfte Fassung. "nein", "arm" oder ein Klick daneben schliesst.
signal zu
const MASS := 2.8
const MITTE := Vector2(640, 392)
const TAFEL := 1.25                   # so viel groesser als im Spiel stehen die Begriffe daneben
var karten: Array = []                # Karten als {id, plus, ...}
var i := 0
var scharf := false
var _bild: Kartenbild
var _t := 0.0
var _oben := Leinwand.neu(_male)
var _neben := Leinwand.neu(_male_begriffe)
static func neu(l: Array, i_: int) -> Grosskarte: var g := Grosskarte.new(); g.karten = l; g.i = i_; return g
## Der Lupenknopf sitzt innen an der rechten oberen Ecke einer Karte mit dieser Mitte und Groesse
static func lupe(mitte: Vector2, mass: float) -> Rect2: return Rect2(mitte + Vector2(Kartenbild.G.x, -Kartenbild.G.y) * 0.5 * mass + Vector2(-35, -5), Vector2(40, 40))
static func male_lupe(ci: CanvasItem, r: Rect2) -> void:
	var an := r.has_point(Eingabe.maus_in(ci)); var c := r.get_center(); var f := Color("fff0c8") if an else Stil.BEIN; if an: ci.draw_texture_rect(Effekt.weich(), r.grow(16), false, Color(Stil.GOLD, 0.6))
	ci.draw_circle(c, 18, Color("0b1218"), true, -1.0, true); ci.draw_circle(c, 17, Color(0.22, 0.36, 0.40) if an else Color(0.10, 0.17, 0.21), true, -1.0, true); ci.draw_arc(c, 17, 0, TAU, 32, Stil.GOLD, 1.5, true)
	ci.draw_arc(c - Vector2(2.5, 2.5), 6.5, 0, TAU, 24, f, 2.4, true); ci.draw_line(c + Vector2(2.6, 2.6), c + Vector2(9, 9), f, 3.6, true)
func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; Schirm.schleier(self, 0.26); _oben.z_index = 5; add_child(_oben); _neben.scale = Vector2(TAFEL, TAFEL); _neben.z_index = 5; add_child(_neben); _lege(0); Klang.spiele("karte", 0.9)
func _karte() -> Dictionary: var k: Dictionary = karten[i]; return k.merged({"plus": true}, true) if scharf and kann_scharf() else k
func kann_scharf() -> bool: var k: Dictionary = karten[i]; return not k.get("plus", false) and not Blatt.hindernis(k.id)
## v = aus welcher Richtung die Karte hereinkommt
func _lege(v: int) -> void:
	if _bild: _bild.queue_free()
	_bild = Kartenbild.neu(_karte()); _bild.vergleich = scharf and kann_scharf(); add_child(_bild); _bild.setze(MITTE + Vector2(v * 90, 0), 0.0, MASS); _bild.ziel_ort = MITTE; if v == 0: _bild.scale = Vector2(0.86, 0.86)
	_bild.modulate = Color(1, 1, 1, 0); _bild.create_tween().tween_property(_bild, "modulate", Color.WHITE, 0.14)
func blaettere(v: int) -> void: if karten.size() > 1: i = posmod(i + v, karten.size()); _lege(v); Klang.spiele("karte", 1.05, -4.0)
func schaerfe() -> void:
	if not kann_scharf(): Klang.spiele("nein"); return
	scharf = not scharf; _lege(0); _bild.scale = Vector2.ONE; Klang.spiele("tick")
func _pfeil(v: int) -> Rect2: return Rect2(MITTE.x + v * 268.0 - 28.0, MITTE.y - 44.0, 56, 88)
func knopf() -> Rect2: return Rect2(MITTE.x - 150, 728, 300, 46)
func _process(d: float) -> void:
	_t += d; queue_redraw(); if _t < 0.12: return
	if Eingabe.gedrueckt("nein") or Eingabe.gedrueckt("arm"): zu.emit()
	elif Eingabe.gedrueckt("ja"): schaerfe()
	elif Eingabe.schritt("links"): blaettere(-1)
	elif Eingabe.schritt("rechts"): blaettere(1)
func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventMouseButton: return
	get_viewport().set_input_as_handled(); if not e.pressed or _t < 0.12: return
	var p := Eingabe.maus_in(self)
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP: blaettere(-1)
		MOUSE_BUTTON_WHEEL_DOWN: blaettere(1)
		MOUSE_BUTTON_RIGHT: zu.emit()
		MOUSE_BUTTON_LEFT:
			if karten.size() > 1: for v: int in [-1, 1]: if _pfeil(v).has_point(p): blaettere(v); return
			if kann_scharf() and knopf().has_point(p): schaerfe()
			elif not _bild.trifft(Eingabe.ort): zu.emit()
func _draw() -> void: Schirm.male_schleier(self, minf(_t * 6.0, 1.0))
func _male(ci: CanvasItem) -> void:
	if karten.size() > 1:
		for v: int in [-1, 1]:
			var r := _pfeil(v); var c := r.get_center(); var an := Eingabe.maus and r.has_point(Eingabe.maus_in(self)); Stil.tafel(ci, r, Stil.GOLD if an else Color(0.6, 0.48, 0.28, 0.6), Color(0.14, 0.22, 0.25, 0.95) if an else Color(0.05, 0.08, 0.10, 0.9), 9.0)
			ci.draw_polyline(PackedVector2Array([c + Vector2(-7 * v, -16), c + Vector2(8 * v, 0), c + Vector2(-7 * v, 16)]), Color("ffe3ae") if an else Stil.BEIN, 5.0, true)
		Stil.zeile(ci, Vector2(MITTE.x - 268, MITTE.y + 72), "%d/%d" % [i + 1, karten.size()], 20, Stil.MATT, "zahl", 0, 5)
	if kann_scharf():
		var r := knopf(); var an := Eingabe.maus and r.has_point(Eingabe.maus_in(self)); Stil.tafel(ci, r, Stil.GRUEN if scharf or an else Color(0.6, 0.48, 0.28, 0.6), Color(0.10, 0.20, 0.17, 0.96) if scharf else Color(0.05, 0.08, 0.10, 0.94), 9.0)
		Stil.zeile(ci, r.get_center() + Vector2(0, 7), "Wieder ungeschärft" if scharf else "Geschärft ansehen", 21, Color("a8ffc0") if scharf else Stil.BEIN, "titel", 0, 4); Schirm.taste(ci, Vector2(r.position.x + 4, r.position.y + 6), "ja")
	var ende := 640.0 + get_viewport_rect().size.x * 0.5
	if Eingabe.maus: Stil.zeile(ci, Vector2(ende - 20, 786), "Daneben klicken: zurück", 17, Stil.MATT, "text", 1, 4)
	else: var w := Stil.breite("Zurück", 17); Stil.zeile(ci, Vector2(ende - 18 - w, 786), "Zurück", 17, Stil.BEIN, "text", -1, 5); Schirm.taste(ci, Vector2(ende - 25 - w - Schirm.tastenbreite("nein") * 0.5, 781), "nein")
## Hier stehen die Begriffe immer, auch wenn sie im Menue abgeschaltet sind: Wer gross ansieht, will es wissen
func _male_begriffe(ci: CanvasItem) -> void:
	var l := Erklaerung.begriffe(_karte(), true); if l.is_empty(): return
	var w := 226.0; var p := Vector2(MITTE.x + 314.0, 0) / TAFEL; var h := Erklaerung.hoehe(l, w); while l.size() > 1 and h > 730.0 / TAFEL: l.pop_back(); h = Erklaerung.hoehe(l, w)
	p.y = maxf(MITTE.y / TAFEL - h * 0.5, 24.0); Kampfbild.tafeln(ci, p, w, l)
