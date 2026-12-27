extends Node2D
## Rahmen des Spiels. Vorlaeufig eine Probegrube: Titel, Kaempfe, Kartenwahl. Den Weg waehlt noch das Spiel, der Grubenplan kommt als Naechstes.
var lauf: Lauf
var tempo := 1.0             # schneller fuer Tests
var saat := 0                # fester Startwert fuer Tests, 0 = zufaellig
var _bild: Kampfbild
var _phase := "titel"
var _karten: Array[Kartenbild] = []
var _wahl := 0
var _unterwegs: Array[String] = []
var _gewinn := ""
var _zeit := 0.0
var _held: Figur
var _grund := Sprite2D.new()

func _ready() -> void:
	if "--pruefe" in OS.get_cmdline_user_args(): print("START ok ", ProjectSettings.get_setting("application/config/version"), " ", Engine.get_architecture_name()); set_process(false); get_tree().quit(); return
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _grund.texture = Stil.bild("ort/alter_mann"); _grund.centered = false; add_child(_grund); add_child(Leinwand.neu(_male_hinten)); _held = Figur.neu("marthe", 1.45); _held.ort = Vector2(330, 664); add_child(_held); var v := Leinwand.neu(_male); v.z_index = 60; add_child(v)
	get_viewport().size_changed.connect(_richte_ein); _richte_ein()
func _richte_ein() -> void:
	var s := get_viewport_rect().size; position = Vector2(s.x * 0.5 - 640, s.y - 800); var m := maxf(1.23, s.x / 1280.0 * 1.03); _grund.scale = Vector2(m, m) * 0.5; _grund.position = Vector2(640 - 640 * m, 556 - 600 * m)
func _process(d: float) -> void:
	_zeit += d; if _phase == "kampf": return
	_grund.modulate = _grund.modulate.lerp(Color(0.62, 0.66, 0.74) if _phase == "titel" else Color(0.34, 0.38, 0.46), 1.0 - exp(-4.0 * d)); _held.visible = _phase == "titel"
	if _phase == "beute":
		if Eingabe.maus:
			if _karte_unter() >= 0: _wahl = _karte_unter()
		else:
			if Eingabe.schritt("links"): _wahl = posmod(_wahl - 1, _karten.size())
			if Eingabe.schritt("rechts"): _wahl = posmod(_wahl + 1, _karten.size())
		for i in _karten.size(): var c := _karten[i]; c.ziel_ort = Vector2(640 + (i - (_karten.size() - 1) * 0.5) * minf(262.0, 960.0 / maxf(_karten.size() - 1, 1)), 400); c.ziel_mass = 1.62 if i == _wahl else 1.42; c.schein = 1.0 if i == _wahl else 0.0; c.z_index = 10 if i == _wahl else 0
	if _zeit < 0.35: return
	if Eingabe.gedrueckt("ja"): _weiter(true)
	elif Eingabe.gedrueckt("nein"): _weiter(false)
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _phase != "kampf" and _zeit > 0.35:
		if _phase != "beute": _weiter(true)
		elif _karte_unter() >= 0: _wahl = _karte_unter(); _weiter(true)
		elif Eingabe.maus_in(self).y > 640.0: _weiter(false)
func _karte_unter() -> int:
	for i in _karten.size(): if _karten[i].trifft(Eingabe.ort): return i
	return -1
func _weiter(ja: bool) -> void:
	_zeit = 0.0
	match _phase:
		"titel":
			if ja: lauf = Lauf.neu(saat if saat else randi()); _naechster_kampf()
		"beute":
			for c in _karten: c.queue_free()
			_karten.clear(); lauf.nimm_beute(_wahl if ja else -1); _wahl = 0; _naechster_kampf()
		"ende": lauf = null; _phase = "titel"
## Geht den Grubenplan weiter, bis ein Kampf ansteht. Rast, Truhe und Schlussstein erledigt sie unterwegs von selbst.
func _naechster_kampf() -> void:
	_unterwegs.clear()
	while lauf.phase != "kampf" and lauf.phase != "ende":
		match lauf.phase:
			"weg":
				var m := lauf.moeglich(); var ziel: int = m[0]
				if lauf.etage + 1 < Weg.ETAGEN: for s: int in m: if lauf.plan[lauf.etage + 1][s].art in ["kampf", "fuellort"] and lauf.plan[lauf.etage + 1][ziel].art not in ["kampf", "fuellort"]: ziel = s
				lauf.gehe(ziel)
			"schlussstein": var a := lauf.adern(); var id: String = a[0] if not a.is_empty() else "risse"; _unterwegs.append("Schlussstein „%s“ gefunden" % Relikte.SCHLUSSSTEINE[id].name); lauf.nimm_schlussstein(id)
			"truhe": _unterwegs.append("Relikt „%s“ gefunden" % Relikte.D[lauf.angebot.relikt].name if lauf.angebot.relikt != "" else "Leere Truhe"); lauf.nimm_truhe()
			"rast": _unterwegs.append("Gerastet, bis zu %d Leben" % lauf.rastwert()); lauf.raste()
			"handel": lauf.verlasse()
			"wende": _unterwegs.append("Eine Sohle tiefer"); lauf.tiefer()
			"verwerfung": var v: String = lauf.angebot.wahl[0]; _unterwegs.append("Verwerfung „%s“: %s" % [Tiefe.VERWERFUNGEN[v].name, Tiefe.VERWERFUNGEN[v].text]); lauf.nimm_verwerfung(v)
			_: lauf.phase = "weg"
	_phase = "kampf"; _held.visible = false; var k := lauf.beginne_kampf(); _bild = Kampfbild.neu(k, {"sohle": lauf.sohle, "etage": lauf.etage + 1, "ort": "Wächter" if lauf.etage >= Weg.ETAGEN else "Etage %d" % (lauf.etage + 1), "lohn": lauf.lohn, "relikte": lauf.relikte, "schluss": lauf.schluss}); _bild.position = Vector2.ZERO; _bild.top_level = true; _bild.tempo = tempo; add_child(_bild); _bild.fertig.connect(_nach_kampf)
func _nach_kampf(k: Kampf) -> void:
	lauf.beende_kampf(k); _bild.queue_free(); _bild = null; _zeit = 0.0
	if lauf.phase == "ende": _phase = "ende"; return
	_phase = "beute"; _gewinn = "%d Lohn" % lauf.angebot.lohn + (" · Relikt „%s“" % Relikte.D[lauf.angebot.relikt].name if lauf.angebot.get("relikt", "") != "" else "")
	for i in lauf.angebot.karten.size(): var q: Dictionary = lauf.angebot.karten[i]; var c := Kartenbild.neu({"id": q.id, "plus": q.plus, "nr": -5 - i}); c.setze(Vector2(640 + (i - 1) * 262.0, 900), 0.0, 1.42); _karten.append(c); add_child(c)
func _male_hinten(ci: CanvasItem) -> void:
	if _phase == "titel": ci.draw_texture_rect(Effekt.weich(), Rect2(-60, 24, 780, 780), false, Color(1.0, 0.5, 0.15, 0.30 + 0.05 * sin(_zeit * 6.0) * sin(_zeit * 2.3)))
func _male(ci: CanvasItem) -> void:
	match _phase:
		"titel":
			Stil.zeile(ci, Vector2(850, 330), "Nethermost", 132, Stil.GOLD, "titel", 0, 16); Stil.zeile(ci, Vector2(850, 378), "Unter der letzten Sohle ist noch eine.", 25, Stil.BEIN, "kursiv", 0, 6)
			Stil.zeile(ci, Vector2(850, 540), ("Klicke" if Eingabe.maus else "Drücke %s" % Eingabe.name_von("ja")) + ", um hinabzusteigen", 26, Color(Stil.BEIN, 0.75 + 0.25 * sin(_zeit * 3.0)), "fett", 0, 8); Stil.zeile(ci, Vector2(850, 770), "Version %s · Probegrube, der Weg wählt sich noch selbst" % ProjectSettings.get_setting("application/config/version"), 16, Stil.MATT, "text", 0, 4)
		"beute":
			Stil.zeile(ci, Vector2(640, 110), "Nimm eine Marke mit", 58, Stil.GOLD, "titel", 0, 10); Stil.zeile(ci, Vector2(640, 146), _gewinn, 20, Stil.BEIN, "text", 0, 5)
			Stil.zeile(ci, Vector2(640, 700), "Klicke eine Karte an, darunter klicken verzichtet" if Eingabe.maus else "%s Nehmen     %s Verzichten" % [Eingabe.name_von("ja"), Eingabe.name_von("nein")], 20, Stil.MATT, "text", 0, 5)
			for i in _unterwegs.size(): Stil.zeile(ci, Vector2(640, 734 + i * 20), _unterwegs[i], 16, Stil.MATT, "kursiv", 0, 4)
		"ende": Stil.zeile(ci, Vector2(640, 330), "Deine Marke bleibt unten", 74, Color("b9c6d6"), "titel", 0, 12); Stil.zeile(ci, Vector2(640, 392), "Sohle %d, %d Kämpfe, %d Erz" % [lauf.sohle, lauf.kaempfe, lauf.erz], 26, Stil.BEIN, "text", 0, 6); Stil.zeile(ci, Vector2(640, 520), ("Klicke" if Eingabe.maus else "Drücke %s" % Eingabe.name_von("ja")) + " für einen neuen Abstieg", 24, Stil.MATT, "fett", 0, 6)
