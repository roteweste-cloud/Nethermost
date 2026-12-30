class_name Titelbild
extends Schirm
## Blick in den Schacht: Sohle unter Sohle, und ganz unten sieht etwas zurueck.
const AUGE := Vector2(0.3645, 0.783)      # als Anteil am Bild
const PILZE := [Vector2(0.45, 0.075), Vector2(0.223, 0.098), Vector2(0.039, 0.43), Vector2(0.03, 0.585), Vector2(0.60, 0.225), Vector2(0.675, 0.45), Vector2(0.645, 0.74), Vector2(0.085, 0.775)]
## Gemaltes Logo (tools/bilder/bogen.py logo), alles in Bildpunkten der Vorlage: Mitte und Breite des Rings
const LOGO := 336.0
const RING := Vector2(545.2, 493.7)
const RINGBREITE := 347.9
var _auge := Auge.new()
var _war := 0
var _fuss := Vector2.ZERO                  # Lage des Bilds ohne die langsame Fahrt
var _gross := Vector2.ONE
var _puls := 0.0
static func neu(st_: Stand) -> Titelbild: var t := Titelbild.new(); t.st = st_; return t
func _ready() -> void: grund("ort/titel"); super(); _grund.add_child(HeldenAmSchacht.new()); _auge.z_index = 60; add_child(_auge); _klopfe()
func _richte_ein() -> void: super(); _gross = _grund.scale; _fuss = _grund.position; _auge.position = _logo_ort() + RING * _logo_mass(); _auge.gross(RINGBREITE * _logo_mass())
func _logo_mass() -> float: return LOGO / Stil.bild("ding/logo").get_width()
func _logo_ort() -> Vector2: return Vector2(re - 210.0 - RING.x * _logo_mass(), 20.0)
func _bei(p: Vector2) -> Vector2: return _grund.position + p * _grund.texture.get_size() * _grund.scale
## Das Zeichen von unten: dreimal kurz, einmal lang. Beim ersten Mal nach dem Start zuckt das Auge danach, hoeren laesst es sich hier nicht: ueber der leise einsetzenden Musik klang das wie Gepolter
static var _geklopft := false
func _klopfe() -> void:
	if _geklopft: return
	_geklopft = true; await get_tree().create_timer(0.7).timeout; if not is_inside_tree(): return
	for o: float in [0.0, 0.26, 0.26, 0.46]:
		if o > 0.0: await get_tree().create_timer(o).timeout
		if not is_inside_tree(): return
		_puls = 1.6 if o > 0.4 else 1.0; _auge.erschrick(1.0 if o > 0.4 else 0.5)
func _baue() -> void:
	var l := []; if st.lauf != null: l.append(["weiter", "Weiterspielen", ende.bind("weiter")])
	else: l.append(["spielen", "Spielen", ende.bind("wahl")])
	l.append(["kaue", "In die Kaue", ende.bind("kaue")]); l.append(["neuigkeiten", Neuigkeitenbild.aufschrift(), ende.bind("neuigkeiten")]); l.append(["menue", "Einstellungen", func() -> void: st.menue.emit()]); l.append(["beenden", "Beenden", ende.bind("beenden")])
	for i in l.size(): var g := i == 0; feld(l[i][0], Rect2(re - 372, 346, 324, 84) if g else Rect2(re - 350, 382 + i * 70, 280, 60), l[i][2], true, {"text": l[i][1]})
func _hinweise() -> Array: return [["ja", "Wählen"]]
func _takt(d: float) -> void:
	if wahl != _war and wahl < felder.size(): _war = wahl; _auge.sieh(felder[wahl].r.get_center())
	_puls = maxf(_puls - d * 2.2, 0.0); for f in felder: if f.id == "neuigkeiten": f.text = Neuigkeitenbild.aufschrift()
	var n := 1.018 + 0.018 * sin(zeit * 0.13 - 1.57); var m := _fuss + AUGE * _grund.texture.get_size() * _gross; _grund.scale = _gross * n; _grund.position = m + (_fuss - m) * n
func _male_hinten(ci: CanvasItem) -> void:
	var a := _bei(AUGE); var g := 0.30 + 0.09 * sin(zeit * 1.3) + 0.05 * sin(zeit * 5.1) + _puls * 0.45; for q: Array in [[150.0, 0.55], [56.0, 1.0]]: var r: float = q[0] * (1.0 + _puls * 0.25); ci.draw_texture_rect(Effekt.weich(), Rect2(a - Vector2(r, r * 0.8), Vector2(r * 2.0, r * 1.6)), false, Color(1.0, 0.62, 0.2, g * q[1]))
	for i in PILZE.size(): var p := _bei(PILZE[i]); var r := 52.0; ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(0.4, 1.0, 0.7, 0.13 + 0.07 * sin(zeit * 0.9 + i * 1.7)))
	for i in 46:       # Funken und Staub steigen aus der Tiefe
		var t := fmod(zeit * (0.035 + 0.02 * fmod(i * 0.37, 1.0)) + i * 0.6180, 1.0); var w := i * 2.39996 + zeit * 0.05; var p := a + Vector2(cos(w), sin(w) * 0.72 - 0.35 * t) * (24.0 + 760.0 * t * t); var gr := 2.0 + 6.0 * t; ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(gr, gr), Vector2(gr, gr) * 2.0), false, Color(1.0, 0.78 + 0.1 * sin(i), 0.45, 0.75 * sin(t * PI)))
	ci.draw_polygon(PackedVector2Array([Vector2(re - 640, ob), Vector2(re, ob), Vector2(re, 800), Vector2(re - 640, 800)]), PackedColorArray([Color(0.02, 0.02, 0.045, 0), Color(0.02, 0.02, 0.045, 0.85), Color(0.02, 0.02, 0.045, 0.85), Color(0.02, 0.02, 0.045, 0)]))
func _male(ci: CanvasItem) -> void:
	var x := re - 210.0; var m := _logo_mass(); var t := Stil.bild("ding/logo"); ci.draw_texture_rect(t, Rect2(_logo_ort(), t.get_size() * m), false)
	if st.lauf: Stil.zeile(ci, Vector2(x, 326), "%s wartet auf Sohle %d, %d Leben" % [Helden.D[st.lauf.held()].name, st.lauf.sohle, st.lauf.leben], 19, Color("ffe3ae"), "text", 0, 6)
	elif st.kaputt: Stil.satz(ci, Rect2(re - 400, 300, 380, 0), "Dein alter Spielstand ließ sich nicht lesen. Er liegt noch im Speicherordner.", 17, Stil.ROT, true)
	for f in felder:
		knopf(ci, f, f.text, 36 if f == felder[0] else 23); var neu: bool = f.id == "neuigkeiten" and (Update.zustand == Update.NEUES or (st.opt.gesehen != Update.version() and st.fort.wert("runs") > 0)); if neu: ci.draw_circle(f.r.position + Vector2(f.r.size.x - 12, 8), 11, Color("d8402f")); Stil.zeile(ci, f.r.position + Vector2(f.r.size.x - 12, 14), "!", 18, Color.WHITE, "zahl", 0)
	Stil.zeile(ci, Vector2(li + 18, 786), "Version " + Update.version(), 15, Stil.MATT, "text", -1, 4)
