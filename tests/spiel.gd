extends SceneTree
## Spielt ganze Abstiege vom Titel bis zum Ende durch das echte Spiel: Titel, Kaempfe, Kartenwahl, Ende, neuer Titel.
## Aufruf: tests/spiel.gd -- <erste Saat> <Abstiege> [Bildordner]
var _n := 0
var _bad := 0
var _ordner := ""
func ok(c: bool, t: String) -> void:
	_n += 1
	if not c:
		_bad += 1
		if _bad < 12: print("FEHLER  ", t)
func _initialize() -> void: _los.call_deferred()
func _knopf(b: int) -> void:
	for an in [true, false]:
		var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = an; Input.parse_input_event(e); await process_frame; await process_frame
func _foto(name: String) -> void:
	if _ordner == "": return
	await create_timer(0.9).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/%s.jpg" % [_ordner, name], 0.9)
func _warte(s: Node, phase: String) -> bool:
	var t := Time.get_ticks_msec()
	while s._phase != phase and Time.get_ticks_msec() - t < 4000: await process_frame
	await create_timer(0.4).timeout; return s._phase == phase
func _los() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 2: _ordner = a[2]
	else: root.size = Vector2i(1280, 800)
	var ein := root.get_node("Eingabe"); ein.pad = true; ein.maus = false; var bot := Bot.new(); bot.art = "gierig"; var kaempfe := 0; var tief := 0
	var s: Node = load("res://ansicht/spiel.tscn").instantiate(); s.tempo = 60.0; root.add_child(s); await process_frame; await _foto("titel")
	for n in int(a[1]):
		s.saat = int(a[0]) + n; ok(await _warte(s, "titel"), "Saat %d: kein Titel" % s.saat); await _knopf(JOY_BUTTON_A); var erste := true
		while s.lauf != null and s._phase != "ende" and _bad < 20:
			ok(s._phase == "kampf", "Saat %d: Kampf erwartet, Phase %s" % [s.saat, s._phase]); if s._phase != "kampf": break
			var bild: Node = s._bild; var k: Kampf = bild.k; kaempfe += 1; var deck: int = s.lauf.deck.size(); var schutz := 0
			while is_instance_valid(bild) and k.ausgang == "" and schutz < 400:
				schutz += 1
				while bild.beschaeftigt and k.ausgang == "": await process_frame
				if erste and schutz == 1: await _foto("kampf")
				var weg: Array = bot._suche(k); var i := -1
				for j in k.hand.size(): if not weg.is_empty() and k.hand[j].id == weg[0][0] and k.hand[j].plus == weg[0][1] and k.kann(j): i = j
				if i < 0: bild.beende_zug()
				elif bild.nimm(i):
					if weg[0][2] >= 0: bild.ziel = weg[0][2]
					bild.spiele()
				await process_frame
			ok(k.ausgang != "", "Saat %d: Kampf ohne Ende" % s.saat)
			if k.ausgang == "sieg":
				ok(await _warte(s, "beute"), "Saat %d: keine Beute nach dem Sieg" % s.saat); ok(s._karten.size() == s.lauf.angebot.karten.size() and s._karten.size() >= 3, "Kartenwahl stimmt nicht"); if erste: await _foto("beute")
				var nimmt := kaempfe % 3 != 0; await _knopf(JOY_BUTTON_DPAD_RIGHT); ok(s._wahl == 1, "Auswahl bewegt sich nicht"); await _knopf(JOY_BUTTON_A if nimmt else JOY_BUTTON_B)
				ok(s.lauf.deck.size() == deck + (1 if nimmt else 0), "Saat %d: Deck %d statt %d" % [s.saat, s.lauf.deck.size(), deck + (1 if nimmt else 0)]); erste = false
			else: ok(await _warte(s, "ende"), "Saat %d: kein Ende nach dem Tod" % s.saat)
		if s.lauf: tief = maxi(tief, s.lauf.sohle)
		if n == 0: await _foto("ende")
		await create_timer(0.4).timeout; await _knopf(JOY_BUTTON_A)
	print("TESTS spiel: %d, Fehler %d   (%d Abstiege, %d Kaempfe, tiefste Sohle %d)" % [_n, _bad, int(a[1]), kaempfe, tief]); quit(1 if _bad else 0)
