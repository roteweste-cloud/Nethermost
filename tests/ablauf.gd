extends SceneTree
## Spielt ganze Kaempfe ueber die Oberflaeche, mit echten Ereignissen von Controller oder Maus, und vergleicht nach jeder Handlung Anzeige und Regeln.
## Aufruf: tests/ablauf.gd -- pad|maus <erste Saat> <Kaempfe> [Figur]
var _n := 0
var _bad := 0
var _pad := true
var s: Node2D
var k: Kampf
func ok(c: bool, t: String) -> void:
	_n += 1
	if not c: _bad += 1; if _bad < 12: print("FEHLER  ", t)
func _initialize() -> void: _los.call_deferred()
func _knopf(b: int) -> void:
	for an in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = an; Input.parse_input_event(e); await process_frame; await process_frame
func _maus(p: Vector2, taste := 0, an := true) -> void:
	var q: Vector2 = s.get_global_transform_with_canvas() * p; var m := InputEventMouseMotion.new(); m.position = q; m.global_position = q; m.relative = Vector2(9, 9); Input.parse_input_event(m); await process_frame; await process_frame
	if taste: var e := InputEventMouseButton.new(); e.button_index = taste; e.pressed = an; e.position = q; e.global_position = q; Input.parse_input_event(e); await process_frame; await process_frame
func _ruhe() -> void:
	var w := 0; while is_instance_valid(s) and s.beschaeftigt and k.ausgang == "": await process_frame; w += 1; if w > 4000: ok(false, "Anzeige haengt"); return
	await process_frame
func _los() -> void:
	root.size = Vector2i(1280, 800); await process_frame; var a := OS.get_cmdline_user_args(); _pad = a[0] == "pad"; var ein := root.get_node("Eingabe"); ein.pad = _pad; ein.maus = not _pad; var bot := Bot.new(); bot.art = "gierig"; var zuege := 0
	var held := a[3] if a.size() > 3 else "marthe"; var gruppen := []; var karten := Blatt.pool("", held); var rel: Array = Relikte.D.keys() + Relikte.HERZ.keys() + Relikte.TIEFEN_HERZ.keys(); var tr: Array = Traenke.D.keys()
	for z: String in Zonen.LISTE: for q: String in ["leicht", "schwer", "brocken", "waechter"]: gruppen.append_array(Zonen.gruppen(z, q))
	for n in int(a[2]):
		var saat := int(a[1]) + n; seed(saat); var deck := []; for i in 16: deck.append(Blatt.neu(karten[randi() % karten.size()], i, randf() < 0.3))
		k = Kampf.beginne({"held": held, "leben": 72, "max": 72, "deck": deck, "relikte": [rel[saat * 5 % rel.size()], rel[(saat * 7 + 3) % rel.size()]], "traenke": [tr[saat * 3 % tr.size()], tr[(saat * 11 + 1) % tr.size()]], "gegner": gruppen[saat * 37 % gruppen.size()], "sohle": 1, "saat": saat}); s = load("res://ansicht/kampf.gd").neu(k, {}); s.tempo = 60.0; root.add_child(s); await _ruhe(); await _antworte(bot)
		while k.ausgang == "" and k.zug < 14 and _bad < 30:
			if n % 2 == 0 and k.zug == 1 and k.gespielt == 0 and k.h.arm < 0 and k.kann_arm(): await _arm(k.lebende()[-1]); await _ruhe()
			var weg: Array = bot._suche(k); var schritt: Array = weg[0] if not weg.is_empty() else []; var i := -1
			for j in k.hand.size(): if not schritt.is_empty() and bot._kenn(k.hand[j]) == str(schritt[1]) and k.kann(j): i = j
			if held == "jost" and n % 3 == 0 and k.zug == 2 and k.h.feuer_weg == 0 and range(k.hand.size()).any(func(q: int) -> bool: return k.kann_feuer(q)): await _feuer()
			elif not schritt.is_empty() and schritt[0].begins_with("!"): await _trink(k.traenke.find(schritt[0].substr(1)), schritt[2])
			elif not schritt.is_empty() and schritt[0] == "feuer": await _feuer()
			elif held == "hedwig" and k.kann_irren() and (n % 3 == 0 or (not schritt.is_empty() and schritt[0] == "irrt")): await _irre()
			elif held == "hedwig" and k.kann_oben() and (n % 2 == 0 or (not schritt.is_empty() and schritt[0] == "oben")): await _oben(schritt[2] if not schritt.is_empty() and schritt[0] == "oben" else k.lebende()[-1])
			elif not schritt.is_empty() and schritt[0] == "flug" and k.kann_fliegen(): await _flug(schritt[1], schritt[2], schritt[3])
			elif not schritt.is_empty() and schritt[0] == "fang": await _fange(schritt[2])
			elif not schritt.is_empty() and schritt[0] == "arm": await _arm(schritt[2])
			elif i < 0: await _ende(); zuege += 1
			else: await _spiele(i, schritt[2])
			if k.ausgang == "": await _ruhe(); await _antworte(bot); if k.ausgang == "": _vergleiche()
		var q := 0; while k.ausgang != "" and not k.ereignisse.is_empty() and q < 400: await process_frame; q += 1
		if k.ausgang != "": ok(s.figuren.filter(func(f: Variant) -> bool: return f != null and is_instance_valid(f)).size() == k.lebende().size(), "Saat %d: gefallene Gegner stehen noch" % saat)
		s.queue_free(); await process_frame
	print("TESTS ablauf_%s_%s: %d, Fehler %d   (%d Kaempfe, %d Zuege, Auswahlen: %s, Arm %d-mal)" % [a[0], held, _n, _bad, int(a[2]), zuege, ", ".join(_arten.keys()), _arme]); quit(1 if _bad else 0)
var _arten := {}
var _letzte := ""
## Beantwortet offene Auswahlen ueber die Oberflaeche
func _antworte(bot: Bot) -> void:
	while k.ausgang == "" and not k.wahl.is_empty():
		var q: Dictionary = k.wahl[0]; var a := bot.antwort(q); var w: Node = s._auswahl; var war := k.wahl.size(); var was := str(q); _arten[q.was] = true
		ok(s.modus == s.AUSWAHL and w != null, "Auswahl %s nicht offen" % q.was); if w == null: return
		for i: int in a:
			if _pad:
				var t := 0; while w.wahl != i and t < 60: await _knopf(JOY_BUTTON_DPAD_DOWN if i / 6 > w.wahl / 6 else JOY_BUTTON_DPAD_UP if i / 6 < w.wahl / 6 else JOY_BUTTON_DPAD_RIGHT if i > w.wahl else JOY_BUTTON_DPAD_LEFT); t += 1
				ok(w.wahl == i, "Auswahl: Karte %d nicht erreicht" % i); await _knopf(JOY_BUTTON_A)
			else:
				w._roll = clampf(w._ort(i).y + w._roll - 400.0, 0.0, w._bis()); var p: Vector2 = w._ort(i); await _maus(p, MOUSE_BUTTON_LEFT); if is_instance_valid(w): await _maus(p, MOUSE_BUTTON_LEFT, false)
		if is_instance_valid(w) and not w.is_queued_for_deletion() and not w.einzeln():
			ok(w.an.size() == a.size(), "%d statt %d angehakt" % [w.an.size(), a.size()])
			if _pad: await _knopf(JOY_BUTTON_X)
			else: await _maus(w.knopf().get_center(), MOUSE_BUTTON_LEFT); await _maus(Vector2(640, 620), MOUSE_BUTTON_LEFT, false)
		ok(k.wahl.size() < war or k.wahl.is_empty() or str(k.wahl[0]) != was, "Auswahl %s nicht beantwortet" % q.was); if _bad > 20: return
		await _ruhe()
func _ende() -> void:
	var z := k.zug
	if _pad:
		for w in [1.0, 0.0]:
			var e := InputEventJoypadMotion.new(); e.axis = JOY_AXIS_TRIGGER_RIGHT; e.axis_value = w; Input.parse_input_event(e); var t := 0
			while w > 0.0 and k.zug == z and k.ausgang == "" and t < 3000: await process_frame; t += 1
			await process_frame
	else: await _maus(s._knopffeld().get_center(), MOUSE_BUTTON_LEFT); await _maus(s._knopffeld().get_center(), MOUSE_BUTTON_LEFT, false)
	ok(k.zug > z or k.ausgang != "", "Zug liess sich nicht beenden")
func _trink(i: int, ziel: int) -> void:
	var n := k.traenke.size(); var id: String = k.traenke[i]; var einer: bool = Traenke.D[id].ziel == "einer"
	if _pad:
		for w in [1.0, 0.0]: var e := InputEventJoypadMotion.new(); e.axis = JOY_AXIS_TRIGGER_LEFT; e.axis_value = w; Input.parse_input_event(e); await process_frame; await process_frame
		ok(s.modus == s.GURT, "Guertel nicht offen"); var t := 0; while s.gurt != i and t < 9: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		await _knopf(JOY_BUTTON_A); t = 0; while einer and s.ziel != ziel and t < 6: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		if einer: await _knopf(JOY_BUTTON_A)
	else:
		var p: Vector2 = s._gurt_feld(i).get_center(); await _maus(p, MOUSE_BUTTON_LEFT); await _maus(p, MOUSE_BUTTON_LEFT, false); if s.modus == s.GURT: await _maus(p, MOUSE_BUTTON_LEFT); await _maus(p, MOUSE_BUTTON_LEFT, false)
		if einer: var hin: Vector2 = s.figuren[ziel].mitte(); await _maus(hin, MOUSE_BUTTON_LEFT); await _maus(hin, MOUSE_BUTTON_LEFT, false)
	ok(k.traenke.size() == n - 1 or k.ausgang != "", "Trank %s wurde nicht getrunken (Modus %d)" % [id, s.modus])
func _arm(ziel: int) -> void:
	var allein := k.lebende().size() == 1
	if k.h.arm >= 0:      # erst herunter, dann gegen den anderen
		if _pad: await _knopf(JOY_BUTTON_Y)
		else: await _maus(s._armort(), MOUSE_BUTTON_LEFT); await _maus(s._armort(), MOUSE_BUTTON_LEFT, false)
		await _ruhe()
	var war: int = k.h.arm
	if _pad:
		await _knopf(JOY_BUTTON_Y); var t := 0
		if not allein: ok(s.modus == s.ARM, "Arm: kein Zielen"); while s.ziel != ziel and t < 6: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		if not allein: await _knopf(JOY_BUTTON_A)
	else:
		await _maus(s._armort(), MOUSE_BUTTON_LEFT); await _maus(s._armort(), MOUSE_BUTTON_LEFT, false)
		if not allein: var hin: Vector2 = s.figuren[ziel].mitte(); await _maus(hin, MOUSE_BUTTON_LEFT); await _maus(hin, MOUSE_BUTTON_LEFT, false)
	ok(war < 0 and k.h.arm == ziel, "Arm nicht gehoben: %d statt %d" % [k.h.arm, ziel]); _arme += 1
	if _arme % 5 == 1:      # wieder herunter und noch einmal hoch
		await _ruhe(); if _pad: await _knopf(JOY_BUTTON_Y)
		else: await _maus(s._armort(), MOUSE_BUTTON_LEFT); await _maus(s._armort(), MOUSE_BUTTON_LEFT, false)
		ok(k.h.arm == -1, "Arm laesst sich nicht senken"); await _ruhe(); k.hebe_arm(ziel); s._spiele_ab()
var _arme := 0
## Josts Eigenkraft: Haken nehmen, einmal weglegen, wieder nehmen, Karte aufnehmen, werfen. Danach ist sie aus dem Deck
func _feuer() -> void:
	var i := -1; for j in k.hand.size(): if k.kann_feuer(j): i = j
	var c: Dictionary = k.hand[i]; var einer: bool = Blatt.daten(c.id).ziel == "einer"; var ziel: int = k.lebende()[-1]; var mal: int = k.h.brand
	for an: bool in [true, false, true]:
		if _pad: await _knopf(JOY_BUTTON_Y)
		else: await _maus(s._armort(), MOUSE_BUTTON_LEFT); await _maus(s._armort(), MOUSE_BUTTON_LEFT, false)
		ok(s.feuer == an, "Haken: %s statt %s" % [s.feuer, an])
	if _pad:
		var t := 0; while s.hand.wahl != i and t < 14: await _knopf(JOY_BUTTON_DPAD_RIGHT if s.hand.wahl < i else JOY_BUTTON_DPAD_LEFT); t += 1
		await _knopf(JOY_BUTTON_A); ok(s.modus == 1 and k.h.feuer_weg == 0, "Karte %s nicht aufgenommen" % c.id); t = 0
		while einer and s.ziel != ziel and t < 6: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		await _knopf(JOY_BUTTON_A)
	else:
		var p: Vector2 = s.hand.platz(i) + Vector2(0, -20); var hin: Vector2 = s.figuren[ziel].mitte() if einer else Vector2(640, 300)
		await _maus(p); await _maus(p, MOUSE_BUTTON_LEFT); await _maus(p, MOUSE_BUTTON_LEFT, false); await _maus(hin, MOUSE_BUTTON_LEFT); await _maus(hin, MOUSE_BUTTON_LEFT, false)
	ok(c.nr in k.geopfert and k.h.brand == mal + 1 and not s.feuer, "%s ging nicht ins Feuer" % c.id); _arme += 1
func _druecke_knopf(b: int, p: Vector2) -> void:
	if _pad: await _knopf(b)
	else: await _maus(p, MOUSE_BUTTON_LEFT); await _maus(p, MOUSE_BUTTON_LEFT, false)
## Hedwigs Eigenkraft: Lot nehmen, weglegen, wieder nehmen, bestaetigen
func _irre() -> void:
	var war: int = k.h.abweichung; await _druecke_knopf(JOY_BUTTON_Y, s._armort()); ok(s.modus == s.ARM and s.armtat == "irrt" and k.h.irrt_weg == 0, "Lot nicht genommen")
	if _pad: await _knopf(JOY_BUTTON_B)
	else: await _maus(Vector2(640, 300), MOUSE_BUTTON_LEFT); await _maus(Vector2(640, 300), MOUSE_BUTTON_LEFT, false)
	ok(s.modus == s.WAHL and k.h.irrt_weg == 0, "Lot nicht weggelegt"); await _druecke_knopf(JOY_BUTTON_Y, s._armort()); await _druecke_knopf(JOY_BUTTON_A, s._armort())
	ok(k.h.irrt_weg == 1 and k.h.abweichung == war + 1, "Der Berg hat sich nicht geirrt"); _arme += 1
## Wartet, bis Pirmin wieder ruhig schwebt, niemand mehr nachrueckt und der Vogel sitzt
func _sitzt(v: int) -> void:
	var ruhig := 0; var war := Vector2.INF; var t := 0
	while ruhig < 12 and t < 600: await process_frame; var p: Vector2 = s.pirmin.vogelort(v) + s.pirmin.kaefig() * 3.0; ruhig = ruhig + 1 if p.distance_to(war) < 1.5 and s.pirmin._haltung() == "" else 0; war = p; t += 1
## Pirmin setzt einen Vogel um: mal ziehen, mal zweimal tippen, mal erst zurueckgelegt
func _flug(v: int, ort: int, karte: int) -> void:
	var war: int = k.h.umgesetzt; var fl: int = k.h.fluege; var pi: RefCounted = s.pirmin; var t := 0; _arme += 1; _arten["(Flug)"] = true
	await _sitzt(v)
	if _pad:
		await _knopf(JOY_BUTTON_LEFT_STICK); ok(s.modus == s.FLUG, "Vogel-Modus geht nicht auf")
		if _arme % 4 == 0:
			await _knopf(JOY_BUTTON_B); ok(s.modus == s.WAHL if s.vogel_direkt else (pi.stufe == 0 and s.modus == s.FLUG), "Zurueck aus Flug geht nicht")
			if s.modus == s.WAHL: await _knopf(JOY_BUTTON_LEFT_STICK)
		if pi.stufe == 0:
			while pi.vogel != v and t < 9: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
			await _knopf(JOY_BUTTON_A)
		else:
			while pi.vogel != v and t < 9: await _knopf(JOY_BUTTON_RIGHT_SHOULDER); t += 1
		t = 0; while pi.platz != [ort, karte] and t < 24: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		ok(pi.platz == [ort, karte], "Platz %d nicht erreicht, sondern %s" % [ort, pi.platz]); await _knopf(JOY_BUTTON_A)
		if s.modus == s.FLUG: await _knopf(JOY_BUTTON_B)
	else:
		var hin: Vector2 = s.figuren[ort].mitte() if ort >= 0 else s.held.mitte() if ort == Schwarm.PIRMIN else pi.kaefig() if ort == Schwarm.KAEFIG else s.hand.platz(range(k.hand.size()).filter(func(i: int) -> bool: return k.hand[i].nr == karte)[0]) + Vector2(0, -20)
		var p: Vector2 = pi.vogelort(v) - Vector2(0, 16); await _maus(p); ok(s.schau == ["vogel", v], "Maus zeigt %s statt Vogel %d" % [s.schau, v]); p = pi.vogelort(v) - Vector2(0, 16); await _maus(p, MOUSE_BUTTON_LEFT); ok(s.modus == s.FLUG and pi.vogel == v, "Vogel %d nicht genommen" % v)
		if _arme % 4 == 0: await _maus(p, MOUSE_BUTTON_LEFT, false); await _maus(p, MOUSE_BUTTON_RIGHT); await _maus(p, MOUSE_BUTTON_RIGHT, false); ok(s.modus == s.WAHL, "Vogel nicht zurueckgesetzt"); await _sitzt(v)
		if _arme % 4 == 0: p = pi.vogelort(v) - Vector2(0, 16); await _maus(p); await _maus(p, MOUSE_BUTTON_LEFT)
		if _arme % 2: await _maus(p.lerp(hin, 0.5)); await _maus(hin); ok(pi.platz == [ort, karte], "Ziehen zeigt auf %s statt %s" % [pi.platz, [ort, karte]]); await _maus(hin, MOUSE_BUTTON_LEFT, false)
		else: await _maus(p, MOUSE_BUTTON_LEFT, false); await _maus(hin); ok(pi.platz == [ort, karte], "Zeigen auf %s statt %s" % [pi.platz, [ort, karte]]); await _maus(hin, MOUSE_BUTTON_LEFT); await _maus(hin, MOUSE_BUTTON_LEFT, false)
		if s.modus == s.FLUG: await _maus(hin, MOUSE_BUTTON_RIGHT); await _maus(hin, MOUSE_BUTTON_RIGHT, false)
	ok(k.h.umgesetzt > war or k.ausgang != "", "Vogel %d flog nicht nach %d (Fluege %d)" % [v, ort, fl])
## Kaefig zu: mit zwei Schritten, auch wenn nur einer passt
func _fange(ziel: int) -> void:
	var war := k.gefangen.size(); await _druecke_knopf(JOY_BUTTON_Y, s._armort()); ok(s.modus == s.ARM, "Kaefig nicht genommen")
	if _pad:
		var t := 0; while s.ziel != ziel and t < 6: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		await _knopf(JOY_BUTTON_A)
	else: var hin: Vector2 = s.figuren[ziel].mitte(); await _maus(hin, MOUSE_BUTTON_LEFT); await _maus(hin, MOUSE_BUTTON_LEFT, false)
	ok(k.gefangen.size() == war + 1, "Niemand gefangen"); _arten["(Fang)"] = true
## Ich weiss, was kommt: die oberste Karte vom Stapel spielen
func _oben(ziel: int) -> void:
	var c: Dictionary = k.zieh[-1]; var einer: bool = Blatt.daten(c.id).ziel == "einer"; var war := k.gespielt; await _druecke_knopf(JOY_BUTTON_LEFT_SHOULDER, s.hedwig.ort(0)); ok(s.modus == s.ARM and s.armtat == "oben", "Oberste Karte nicht genommen")
	if _pad:
		var t := 0; while einer and s.ziel != ziel and t < 6: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		await _knopf(JOY_BUTTON_A)
	else: var hin: Vector2 = s.figuren[ziel].mitte() if einer else Vector2(640, 300); await _maus(hin, MOUSE_BUTTON_LEFT); await _maus(hin, MOUSE_BUTTON_LEFT, false)
	ok(k.gespielt == war + 1 or k.ausgang != "", "Oberste Karte %s nicht gespielt" % c.id); _arten["(oben)"] = true
func _spiele(i: int, ziel: int) -> void:
	_letzte = k.hand[i].id
	var c: Dictionary = k.hand[i]; var vorher := k.gespielt; var z := k.zug; var einer: bool = Blatt.daten(c.id).ziel == "einer"
	if _pad:
		var t := 0; while s.hand.wahl != i and t < 14: await _knopf(JOY_BUTTON_DPAD_RIGHT if s.hand.wahl < i else JOY_BUTTON_DPAD_LEFT); t += 1
		await _knopf(JOY_BUTTON_A); ok(s.modus == 1, "Karte %s nicht aufgenommen" % c.id); t = 0
		while einer and s.ziel != ziel and t < 6: await _knopf(JOY_BUTTON_DPAD_RIGHT); t += 1
		await _knopf(JOY_BUTTON_A)
	else:
		var p: Vector2 = s.hand.platz(i) + Vector2(0, -20); await _maus(p); ok(s.hand.wahl == i, "Maus waehlt %d statt %d" % [s.hand.wahl, i]); var hin: Vector2 = s.figuren[ziel].mitte() if einer else Vector2(640, 300)
		await _maus(p, MOUSE_BUTTON_LEFT)
		if i % 2: await _maus(p.lerp(hin, 0.5)); await _maus(hin, MOUSE_BUTTON_LEFT, false)   # ziehen und loslassen
		else: await _maus(p, MOUSE_BUTTON_LEFT, false); await _maus(hin, MOUSE_BUTTON_LEFT); await _maus(hin, MOUSE_BUTTON_LEFT, false)
	ok(k.gespielt == vorher + 1 or k.zug != z or k.ausgang != "", "Karte %s wurde nicht gespielt (Zug %d, Ziel %d, Saat %d)" % [c.id, k.zug, ziel, k.z.seed])
func _vergleiche() -> void:
	ok(str(s.hand.karten.map(func(c: Node2D) -> String: return c.karte.id)) == str(k.hand.map(func(c: Dictionary) -> String: return c.id)), "Hand stimmt nicht: %s statt %s" % [s.hand.karten.map(func(c: Node2D) -> String: return c.karte.id), k.hand.map(func(c: Dictionary) -> String: return c.id)])
	if k.misst(): ok(s.b.obere == k.obere() and s.b.dann == k.naechstes_soll(), "Offene Karten oder naechstes Soll stimmen nicht")
	if s.pirmin != null: ok(s.b.voegel == k.voegel and s.b.gefangen == k.gefangen and s.pirmin._v.size() == k.voegel.size(), "Voegel oder Gefangene stimmen nicht")
	ok(s.b.meiler == k.meiler, "Meiler stimmt nicht"); ok(s._pf.size() == k.stuetzen.size(), "Stuetzen: %d statt %d" % [s._pf.size(), k.stuetzen.size()]); ok(s.figuren.filter(func(f: Variant) -> bool: return f != null).size() == k.lebende().size(), "Figuren stimmen nicht: Saat %d Zug %d, offen %s, letzte %s" % [k.z.seed, k.zug, k.ereignisse.map(func(e: Dictionary) -> String: return e.art), _letzte])
	ok(s.b.h == k.h and s.b.gegner == k.gegner and s.b.zieh == k.zieh.size(), "Anzeigestand stimmt nicht")
	ok(s.droht >= 0, "Drohung")
