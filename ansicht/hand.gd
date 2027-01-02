class_name Handfaecher
extends Node2D
## Die Karten auf der Hand: Faecher, Auswahl und alle Fluege vom und zum Stapel. Koordinaten der Buehne (1280 x 800).
const GROSS := 1.42
var karten: Array[Kartenbild] = []
var wahl := -1:
	set(v): wahl = clampi(v, -1, karten.size() - 1)
var auf: Kartenbild                   # aufgenommene Karte
var auf_ort := Vector2(640, 628)
var auf_mass := 1.32
var ruhig := false                    # waehrend etwas geschieht, bleibt die Buehne frei
var unten := 0.0                      # 1 = Hand faehrt aus dem Bild
var stapel := Vector2(60, 742)
var ablage := Vector2(1220, 742)
var tempo := 1.0

func gewaehlt() -> Kartenbild: return karten[wahl] if wahl >= 0 and wahl < karten.size() else null
func platz(i: int) -> Vector2:
	var n := karten.size(); var a := minf(116.0, 640.0 / maxf(n - 1, 1)); var m := i - (n - 1) * 0.5; return Vector2(640 + m * a, 736 + m * m * (1.1 if n > 6 else 2.2))
func ordne() -> void:
	var n := karten.size()
	for i in n:
		var c := karten[i]; var m := i - (n - 1) * 0.5; c.z_index = i; c.ziel_mass = 1.0; c.ziel_ort = platz(i) + Vector2(0, unten * 190.0); c.ziel_dreh = m * (0.028 if n > 6 else 0.04)
		if c == auf: c.z_index = 40; c.ziel_ort = auf_ort; c.ziel_dreh = 0.0; c.ziel_mass = auf_mass
		elif i == wahl and auf == null and not ruhig: c.z_index = 30; c.ziel_mass = GROSS; c.ziel_dreh = 0.0; c.ziel_ort = Vector2(c.ziel_ort.x, 796 - Kartenbild.G.y * GROSS * 0.5)
		elif wahl >= 0 and auf == null and not ruhig:
			var a := absi(i - wahl); c.ziel_ort.x += signi(i - wahl) * (56.0 if a == 1 else 30.0 if a == 2 else 14.0)
			if c.passts == 2: c.ziel_ort.y -= 18.0
func _process(_d: float) -> void: ordne()
## Karte unter dem Zeiger. Die gewaehlte bleibt gewaehlt, solange der Zeiger in ihrer Naehe ist.
func unter(p: Vector2) -> int:
	if karten.is_empty(): return -1
	var g := gewaehlt(); if p.y < 640.0: return wahl if g != null and p.y > 474.0 and absf(p.x - g.ziel_ort.x) < 112.0 else -1
	var b := -1; var best := 96.0
	for i in karten.size():
		var d := absf(p.x - platz(i).x) - (14.0 if i == wahl else 0.0); if d < best: best = d; b = i
	return b

static func gleich(a: Dictionary, b: Dictionary) -> bool: return a.id == b.id and a.nr == b.nr
## Bringt die Karten auf den Stand der Regeln. Neue kommen von woher, ueberzaehlige fliegen nach wohin ("ablage", "staub" oder "" = verschwinden)
func gleiche_ab(soll: Array, woher: Vector2, wohin := "ablage") -> void:
	var alt := karten.duplicate(); var neu: Array[Kartenbild] = []; var merk := gewaehlt()
	for k: Dictionary in soll:
		var da: Kartenbild = null
		for c: Kartenbild in alt: if gleich(c.karte, k): da = c; break
		if da:
			alt.erase(da); if da.karte != k: if (k.plus and not da.karte.plus) or (k.has("frei") and not da.karte.has("frei")): da.blitze()
			if da.karte != k: da.karte = k; da.queue_redraw()
		else: da = Kartenbild.neu(k); da.setze(woher, randf_range(-0.3, 0.3), 1.0); da.scale = Vector2(0.25, 0.25); da._alt = 1.0; add_child(da)
		neu.append(da)
	karten = neu
	for c: Kartenbild in alt: wirf(c, wohin)
	if merk != null and merk in karten: wahl = karten.find(merk)
	else: wahl = wahl
	if auf != null and not auf in karten: auf = null
func wirf(c: Kartenbild, wohin: String) -> void:
	c.frei = true; c.z_index = 50; c.behalten = false; c.schein = 0.0; var t := create_tween().set_speed_scale(tempo)
	if wohin == "ablage": t.tween_property(c, "position", ablage, 0.26).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(c, "scale", Vector2(0.18, 0.18), 0.26); t.parallel().tween_property(c, "rotation", c.rotation + 0.9, 0.26)
	else: t.tween_property(c, "modulate", Color(1.6, 0.8, 1.9, 0.0), 0.22); t.parallel().tween_property(c, "scale", c.scale * 1.12, 0.22); t.parallel().tween_property(c, "position", c.position - Vector2(0, 40), 0.22)
	t.tween_callback(c.queue_free)
## Gespielte Karte: kurz in die Mitte, dann in die Ablage, zur Schicht oder zerfallen
func spiele(k: Dictionary, wie: String, zu: Vector2, zerfaellt: Callable) -> void:
	var c: Kartenbild = null
	for x in karten: if gleich(x.karte, k): c = x; break
	if auf != null and gleich(auf.karte, k): c = auf
	if c == null: return
	karten.erase(c); auf = null; wahl = wahl; c.frei = true; c.z_index = 50; c.schein = 0.0; c.behalten = false; var t := create_tween().set_speed_scale(tempo)
	t.tween_property(c, "position", Vector2(640, 215), 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); t.parallel().tween_property(c, "scale", Vector2.ONE * 0.9 / c.masse, 0.13); t.parallel().tween_property(c, "rotation", 0.0, 0.1); t.tween_interval(0.16)
	match wie:
		"schicht": t.tween_property(c, "position", zu, 0.24).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(c, "scale", Vector2.ONE * 0.16 / c.masse, 0.24)
		"einmalig": t.tween_callback(func() -> void: zerfaellt.call(c)); t.tween_property(c, "modulate:a", 0.0, 0.05)
		_: t.tween_property(c, "position", ablage, 0.24).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(c, "scale", Vector2.ONE * 0.17 / c.masse, 0.24); t.parallel().tween_property(c, "rotation", 1.0, 0.24)
	t.tween_callback(c.queue_free)
