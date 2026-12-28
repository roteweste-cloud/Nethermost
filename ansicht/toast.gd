class_name Meldungen
extends CanvasLayer
## Kleine Tafeln oben rechts, wenn mitten im Abstieg etwas gelingt. Sperrt nichts und nimmt keine Eingaben an.
const DAUER := 3.6
const HOCH := 66.0
var _l: Array[Dictionary] = []       # {bild, titel, text, farbe, t, y}
var _flaeche := Leinwand.neu(_male)
func _ready() -> void: layer = 40; process_mode = PROCESS_MODE_ALWAYS; add_child(_flaeche)
func zeige(bild: String, titel: String, text: String, farbe := Stil.GOLD, laut := "toast") -> void:
	if _l.is_empty(): Klang.spiele(laut)
	_l.append({"bild": bild, "titel": titel, "text": text, "farbe": farbe, "t": 0.0, "y": -1.0})
func anzahl() -> int: return _l.size()
func _process(d: float) -> void:
	_flaeche.visible = not _l.is_empty(); for i in mini(_l.size(), 3): var q := _l[i]; q.t += d; q.y = float(i) if q.y < 0.0 else move_toward(q.y, float(i), d * 5.0)
	_l = _l.filter(func(q: Dictionary) -> bool: return q.t < DAUER)
func _male(ci: CanvasItem) -> void:
	var s := ci.get_viewport_rect().size
	for i in mini(_l.size(), 3):
		var q := _l[i]; if q.y < 0.0: continue
		var da := ease(clampf(q.t * 4.0, 0.0, 1.0), 0.3) * clampf((DAUER - q.t) * 3.0, 0.0, 1.0); var b := clampf(maxf(Stil.breite(q.titel, 22, "titel"), Stil.breite(q.text, 16)) + 92.0, 260.0, 430.0); var r := Rect2(s.x - (b + 56.0) * da, 92.0 + q.y * (HOCH + 8.0), b, HOCH)
		ci.draw_texture_rect(Effekt.weich(), r.grow_individual(40, 26, 40, 26), false, Color(q.farbe, 0.4 * da * maxf(1.0 - q.t, 0.25))); Stil.tafel(ci, r, Color(q.farbe, da), Color(0.055, 0.09, 0.115, 0.97 * da), 9.0); Stil.symbol(ci, q.bild, r.position + Vector2(38, HOCH * 0.5), 52.0 * (1.0 + 0.35 * maxf(1.0 - q.t * 4.0, 0.0)), Color(1, 1, 1, da))
		Stil.zeile(ci, r.position + Vector2(72, 28), q.titel, 22, Color(q.farbe, da), "titel"); var gr := 16; while gr > 12 and Stil.breite(q.text, gr) > b - 84.0: gr -= 1
		Stil.zeile(ci, r.position + Vector2(72, 51), q.text, gr, Color(Stil.BEIN, da))
