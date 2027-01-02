extends SceneTree
## Spielt ganze Abstiege vom Titel bis in die Kaue durch das echte Spiel: jeder Bildschirm, mit echten Tasten- oder Mausereignissen.
## Prueft dabei, dass jedes Feld mit dem Steuerkreuz erreichbar ist, dass der Spielstand nach jedem Schritt derselbe ist und dass man mitten im Abstieg neu starten kann.
## Aufruf: tests/spiel.gd -- pad|maus <erste Saat> <Abstiege> [Runs Vorlauf]
##         dahinter held=jost: alle Abstiege mit dieser Figur
## Oder:   tests/spiel.gd -- pad|maus <Saat> alt <Ordner> <Anfang der Namen>: oeffnet Spielstaende einer frueheren Fassung (<Ordner>/*/stand.dat) und spielt jeden ein paar Schritte weiter
var _n := 0
var _bad := 0
var _pad := true
var s: Node
var _gesehen := {}
var _bot: Bot
var _figur := ""
func ok(c: bool, t: String) -> void:
	_n += 1
	if not c: _bad += 1; if _bad < 12: print("FEHLER  ", t)
func _initialize() -> void: _los.call_deferred()
func _knopf(b: int) -> void:
	for an in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = an; Input.parse_input_event(e); await process_frame; await process_frame
func _klick(n: Node2D, p: Vector2, b := MOUSE_BUTTON_LEFT) -> void:
	var q: Vector2 = n.get_global_transform_with_canvas() * p; var m := InputEventMouseMotion.new(); m.position = q; m.global_position = q; m.relative = Vector2(9, 9); Input.parse_input_event(m); await process_frame; await process_frame
	for an in [true, false]: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = an; e.position = q; e.global_position = q; Input.parse_input_event(e); await process_frame; await process_frame
func _steht(w: String) -> bool:
	var t := Time.get_ticks_msec(); while (s.wechselt or s.wo != w) and Time.get_ticks_msec() - t < 5000: await process_frame
	await create_timer(0.14).timeout; await process_frame; ok(s.wo == w, "Bildschirm %s erwartet, da ist %s" % [w, s.wo]); return s.wo == w
## Jedes Feld muss von ueberall aus erreichbar sein, sonst kommt man mit dem Controller nicht hin
func _erreichbar(b: Node) -> void:
	for start: int in [b.wahl, 0, b.felder.size() - 1]:
		var da := {start: true}; var offen := [start]
		while not offen.is_empty():
			var i: int = offen.pop_back()
			for v: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				var j: int = b.nachbar(i, v); if not da.has(j): da[j] = true; offen.append(j)
		var fehlt := range(b.felder.size()).filter(func(i: int) -> bool: return not da.has(i)).map(func(i: int) -> String: return b.felder[i].id)
		ok(fehlt.is_empty(), "%s: von %s aus nicht erreichbar: %s" % [s.wo, b.felder[start].id if start < b.felder.size() and start >= 0 else "?", ", ".join(fehlt)])
## Waehlt ein Feld aus und drueckt. Mit dem Controller geht es wirklich ueber das Steuerkreuz
func _druecke(id: String, b: Node = null) -> void:
	if b == null: b = s.schirm
	var ziel := -1; for i in b.felder.size(): if b.felder[i].id == id: ziel = i
	ok(ziel >= 0, "%s: Feld %s fehlt" % [s.wo, id]); if ziel < 0: return
	if not _pad:
		var schutz := 0; while (b.felder[ziel].r as Rect2).get_center().y > 760.0 and schutz < 40: schutz += 1; var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_DOWN; e.pressed = true; Input.parse_input_event(e); await process_frame; await process_frame
		await _klick(b, (b.felder[ziel].r as Rect2).get_center()); return
	var weg := {b.wahl: []}; var offen := [b.wahl]
	while not offen.is_empty() and not weg.has(ziel):
		var i: int = offen.pop_front()
		for q: Array in [[Vector2.LEFT, JOY_BUTTON_DPAD_LEFT], [Vector2.RIGHT, JOY_BUTTON_DPAD_RIGHT], [Vector2.UP, JOY_BUTTON_DPAD_UP], [Vector2.DOWN, JOY_BUTTON_DPAD_DOWN]]: var j: int = b.nachbar(i, q[0]); if not weg.has(j): weg[j] = weg[i] + [q[1]]; offen.append(j)
	for t: int in weg.get(ziel, []): await _knopf(t)
	ok(b.wahl == ziel, "%s: Steuerkreuz landet auf %s statt %s" % [s.wo, b.gewaehlt(), id]); await _knopf(JOY_BUTTON_A)
## Die angewaehlte Karte gross ansehen, blaettern, schaerfen und wieder zu. Danach muss alles sein wie vorher
func _gross(b: Node) -> void:
	for i in b.felder.size():
		if not _pad: b.wahl = i
		elif i > 0 and b._ansehen().is_empty(): b.wahl = i
		if not b._ansehen().is_empty(): break
	var q: Dictionary = b._ansehen(); ok(not q.is_empty(), "%s: keine Karte zum Ansehen" % s.wo); if q.is_empty(): return
	var vor := str(s.st.lauf.sichern()) if s.st.lauf != null else str(s.st.fort.sichern()); var id: String = b.gewaehlt()
	if _pad: await _knopf(JOY_BUTTON_Y)
	else:      # erst auf die Karte, dann erscheint ihre Lupe
		var m := InputEventMouseMotion.new(); m.position = b.get_global_transform_with_canvas() * q.ort; m.global_position = m.position; m.relative = Vector2(9, 9); Input.parse_input_event(m); await process_frame; await process_frame; ok(b._ansehen().get("i", -1) == q.i, "%s: Zeiger waehlt die Karte nicht an" % s.wo)
		await _klick(b, load("res://ansicht/grosskarte.gd").lupe(q.ort, q.mass).get_center())
	await create_timer(0.16).timeout; var g: Node = b._ueber; ok(g != null and "scharf" in g, "%s: Karte geht nicht gross auf" % s.wo); if g == null or not "scharf" in g: return
	if g.karten.size() > 1: var war: int = g.i; await _weiter(g); ok(g.i == (war + 1) % g.karten.size(), "Grosse Karte blaettert nicht")
	if g.kann_scharf():
		if _pad: await _knopf(JOY_BUTTON_A)
		else: await _klick(g, g.knopf().get_center())
		ok(g.scharf, "Grosse Karte zeigt nicht geschaerft")
	if _pad: await _knopf(JOY_BUTTON_B)
	else: await _klick(g, Vector2(200, 700))
	await create_timer(0.2).timeout; ok(b._ueber == null, "%s: Grosse Karte geht nicht zu" % s.wo); ok(s.schirm == b and (not _pad or b.gewaehlt() == id) and vor == (str(s.st.lauf.sichern()) if s.st.lauf != null else str(s.st.fort.sichern())), "%s: Ansehen hat etwas veraendert" % s.wo); _gesehen["gross_" + s.wo] = true
func _weiter(g: Node) -> void:
	if _pad: await _knopf(JOY_BUTTON_DPAD_RIGHT)
	else: await _klick(g, g._pfeil(1).get_center())
func _gespeichert() -> void:
	var g: Object = s.st.lade(); ok(g.lauf != null and s.st.lauf != null and str(g.lauf.sichern()) == str(s.st.lauf.sichern()) and str(g.fort.sichern()) == str(s.st.fort.sichern()), "%s: Spielstand weicht ab" % s.wo)
func _neustart() -> void:
	var wo: String = s.wo; s.queue_free(); await process_frame; await process_frame; await _starte(); if await _steht("titel"): await _druecke("weiter"); await _steht(wo)
func _starte() -> void: s = load("res://ansicht/spiel.tscn").instantiate(); s.tempo = 60.0; s.saat = 1; root.add_child(s); await process_frame; var ein := root.get_node("Eingabe"); ein.pad = _pad; ein.maus = not _pad
func _kampf() -> void:
	var bild: Node = s.schirm; var k: Kampf = bild.k; var schutz := 0; var mitte := randi_range(2, 12)
	while is_instance_valid(bild) and k.ausgang == "" and schutz < 500:
		schutz += 1; while is_instance_valid(bild) and bild.beschaeftigt and k.ausgang == "": await process_frame
		if k.ausgang != "": break
		if not k.wahl.is_empty(): ok(bild.modus == bild.AUSWAHL, "Auswahl nicht offen"); _gesehen["auswahl_" + k.wahl[0].was] = true; await _gross_im_kampf(bild); bild.beantworte(_bot.antwort(k.wahl[0])); await process_frame; continue
		if k.zug > 40: _gesehen["patt"] = true; k.verliere(9999); bild._spiele_ab(); await process_frame; continue      # zwei, die sich nur noch heilen
		if schutz == mitte: ok(str(s.st.lade().kampf) == str(k.sichern()), "Kampf nicht gespeichert"); await _neustart(); bild = s.schirm; k = bild.k; continue
		var weg: Array = _bot._suche(k); var i := -1
		if bild.modus == bild.FLUG and (weg.is_empty() or weg[0][0] != "flug"): bild.tue("nein")
		for j in k.hand.size(): if not weg.is_empty() and _bot._kenn(k.hand[j]) == str(weg[0][1]) and k.kann(j): i = j
		if not weg.is_empty() and weg[0][0].begins_with("!"):
			var vor := k.traenke.size(); bild.greife(k.traenke.find(weg[0][0].substr(1))); if bild.modus == bild.WURF: bild.ziel = weg[0][2]; bild.trinke()
			ok(k.traenke.size() == vor - 1 or k.ausgang != "", "Trank %s nicht getrunken" % weg[0][0]); _gesehen["trank"] = true
		elif not weg.is_empty() and weg[0][0] == "arm":
			if k.h.arm >= 0: bild.tue("arm"); while bild.beschaeftigt: await process_frame
			bild.tue("arm"); if bild.modus == bild.ARM: bild.ziel = weg[0][2]; bild.tue("ja")
			ok(k.h.arm == weg[0][2], "Arm nicht gehoben"); _gesehen["arm"] = true
		elif not weg.is_empty() and weg[0][0] == "feuer":
			var f: int = weg[0][1]
			var n := k.geopfert.size(); bild.tue("arm"); if bild.nimm(f): bild.ziel = weg[0][2] if weg[0][2] >= 0 else bild.ziel; bild.spiele()
			ok(k.geopfert.size() == n + 1, "Karte ging nicht ins Feuer"); _gesehen["feuer"] = true
		elif not weg.is_empty() and weg[0][0] == "irre":
			bild.tue("arm"); ok(bild.modus == bild.ARM, "Lot nicht genommen"); bild.tue("ja"); ok(k.h.irrt_weg == 1 or k.ausgang != "", "Der Berg hat sich nicht geirrt"); _gesehen["irrt"] = true
		elif not weg.is_empty() and weg[0][0] == "flug":
			var war: int = k.h.umgesetzt; var pi: RefCounted = bild.pirmin; if bild.modus != bild.FLUG: bild.tue("vogel")
			ok(bild.modus == bild.FLUG, "Vogel nicht genommen"); pi.vogel = weg[0][1]; pi._manuell = true; if pi.stufe == 0: bild.tue("ja")
			else: pi._erster_platz()
			var t := 0
			while pi.platz != [weg[0][2], weg[0][3]] and t < 24: bild.tue("rechts"); t += 1
			bild.tue("ja")
			ok(k.h.umgesetzt > war or k.ausgang != "", "Vogel fliegt nicht"); _gesehen["flug"] = true
		elif not weg.is_empty() and weg[0][0] == "fang":
			var war := k.gefangen.size(); bild.tue("arm"); ok(bild.modus == bild.ARM, "Kaefig nicht genommen"); bild.ziel = weg[0][2]; bild.tue("ja"); ok(k.gefangen.size() == war + 1, "Niemand gefangen"); _gesehen["fang"] = true
		elif not weg.is_empty() and weg[0][0] == "oben":
			var n := k.gespielt; bild.greife_oben(); if weg[0][2] >= 0: bild.ziel = weg[0][2]
			bild.tue("ja"); ok(k.gespielt == n + 1 or k.ausgang != "", "Oberste Karte nicht gespielt"); _gesehen["oben"] = true
		elif i < 0: bild.beende_zug()
		elif bild.nimm(i):
			if weg[0][2] >= 0: bild.ziel = weg[0][2]
			bild.spiele()
		await process_frame
	ok(k.ausgang != "", "Kampf ohne Ende")
func _gross_im_kampf(bild: Node) -> void:
	if not _pad or _gesehen.has("gross_auswahl"): return
	var a: Node = bild._auswahl; await create_timer(0.1).timeout; await _knopf(JOY_BUTTON_Y); await create_timer(0.16).timeout; ok(a.gross != null, "Auswahl im Kampf: Karte geht nicht gross auf"); if a.gross == null: return
	await _knopf(JOY_BUTTON_A); ok(is_instance_valid(a) and a.an.is_empty() and bild.modus == bild.AUSWAHL, "Ansehen im Kampf waehlt aus"); await _knopf(JOY_BUTTON_B); await create_timer(0.1).timeout; ok(a.gross == null, "Auswahl im Kampf: Karte geht nicht zu"); _gesehen["gross_auswahl"] = true
func _los() -> void:
	root.size = Vector2i(1280, 800); var a := OS.get_cmdline_user_args(); for q in a: if q.begins_with("held="): _figur = q.substr(5)
	_pad = a[0] == "pad"; seed(int(a[1])); _bot = Bot.new(); _bot.art = "gierig"; Stand.ordner = "user://test_%x_%s_%s/" % [ProjectSettings.globalize_path("res://").hash(), a[0], a[1]]; DirAccess.make_dir_recursive_absolute(Stand.ordner)
	for n in DirAccess.get_files_at(Stand.ordner): DirAccess.remove_absolute(Stand.ordner + n)
	if a[2] == "alt": await _alte(a[3], a[4].split(",")); return
	var st := Stand.new(); st.opt.vollbild = false; if _figur != "": st.fort.faehrten.append_array(["erster_waechter", "dritte_sohle", "vierte_sohle"]); st.fort.held = _figur
	for r in int(a[3]) if a.size() > 3 else 0: st.fort.verbuche(_bot.run(900 + r, 2, st.fort.ausbau(), r % 2 == 0))
	st.fort.erz += 200 * int(a.size() > 3); st.sichere(); await _starte(); _schalter(); var tief := 0; var schritte := 0
	for n in int(a[2]):
		s.saat = int(a[1]) + n; if await _steht("titel"): _erreichbar(s.schirm)
		if n % 2 == 1: await _druecke("spielen")
		else: await _druecke("kaue"); await _kaue_runde()
		await _abstieg(n, "titel" if n % 2 == 1 else "kaue")
		while s.st.lauf != null and _bad < 20 and schritte < 700:
			schritte += 1; await _ergebnis(); var l: Lauf = s.st.lauf; tief = maxi(tief, l.sohle); if not await _steht(l.phase): break
			_gesehen[s.wo] = true; _gespeichert(); if randi() % 9 == 0 and s.wo != "kampf": await _neustart(); l = s.st.lauf
			if s.wo != "kampf": _erreichbar(s.schirm); if randi() % 12 == 0: await _nebenbei()
			await _schritt(l)
		await _auswertung(n % 3); await _steht("kaue"); if _pad: await _knopf(JOY_BUTTON_B)
		else: await _klick(s.schirm, Vector2(640, 780), MOUSE_BUTTON_RIGHT)
	await _zuruecksetzen()
	for n in DirAccess.get_files_at(Stand.ordner): DirAccess.remove_absolute(Stand.ordner + n)
	DirAccess.remove_absolute(Stand.ordner); print("TESTS spiel_%s: %d, Fehler %d   (%d Abstiege, tiefste Sohle %d, %d Schritte, gesehen: %s)" % [a[0], _n, _bad, int(a[2]), tief, schritte, ", ".join(_gesehen.keys())]); quit(1 if _bad else 0)
## Ein Besuch bei allem, was in der Kaue steht
func _kaue_runde() -> void:
	await _steht("kaue"); _erreichbar(s.schirm); await _druecke("reden"); var z := 0; while not s.schirm._rede.is_empty() and z < 30: z += 1; await _druecke("weiter")
	ok(z > 0 and z < 30, "Gespraech endet nicht"); ok(s.schirm.felder[s.schirm.wahl].id != "reden", "Fokus springt nach Gespraech auf Odilie zurueck"); await create_timer(0.2).timeout
	for o: String in ["geaeder", "sammlung", "faehrten", "buch"]:
		await _ort(o); ok(s.schirm.felder[s.schirm.wahl].id == o, "Kaue vergisst Auswahl %s" % o)
	await _druecke("abstieg")
## Schichtende: art 0 = Akt fuer Akt durchdruecken und jede Eigenheit waehlen, 1 = Eigenheiten auf spaeter, 2 = lange halten und alles ueberspringen
func _schalter() -> void:
	var e: GDScript = load("res://ansicht/erklaerung.gd"); var k := {"id": "haarriss", "plus": false}; var men: GDScript = load("res://ansicht/menue.gd")
	for an: bool in [false, true]: s.st.opt.erklaeren = an; s.st.sichere(); men.wende_an(s.st); ok(e.an == an and e.begriffe(k).is_empty() != an, "Schalter Karten erklaeren wirkt nicht"); ok(s.st.lade().opt.erklaeren == an, "Schalter nicht gespeichert")
func _auswertung(art: int) -> void:
	if not await _steht("abschluss"): return
	var b: Node = s.schirm; var bis := Time.get_ticks_msec() + 30000; var offen: int = s.st.fort.wartend.size(); _gesehen["auswertung%d" % art] = true; var kisten := 0; var war := ""; if art == 2: b._alles = true
	while is_instance_valid(b) and b._akt != "uebersicht" and Time.get_ticks_msec() < bis:
		var id := "weiter"; if b._akt != war: war = b._akt; kisten += int(war == "kiste")
		if b._akt == "kiste" and b._kiste_da >= 1.0: _gesehen["kiste"] = true; _erreichbar(b); ok(b._karten.all(func(q: Node) -> bool: return q.offen), "Kiste: Karte bleibt verdeckt")
		if b._akt == "eigen": _gesehen["eigenheit"] = true; _erreichbar(b); if art == 0: id = "e1"
		if b._akt == "figur" and b._licht >= 1.0: _gesehen["neue_figur"] = true; _erreichbar(b)
		if b.felder.any(func(f: Dictionary) -> bool: return f.id == id): await _druecke(id)
		await process_frame
	ok(kisten <= 1, "%d Kisten statt einer" % kisten); if art == 0: ok(s.st.fort.eigen.size() >= b._neu.reif.filter(func(r: String) -> bool: return Patina.stufe(s.st.fort.reife[r]) == 2).size(), "Eigenheit nicht gespeichert")
	ok(b._akt == "uebersicht", "Auswertung bleibt haengen in " + b._akt); ok(s.st.fort.wartend.is_empty(), "%d von %d Kisten nicht gezeigt" % [s.st.fort.wartend.size(), offen]); await create_timer(0.2).timeout; _erreichbar(b); ok(str(s.st.lade().fort.sichern()) == str(s.st.fort.sichern()), "Auswertung nicht gespeichert"); await _druecke("weiter")
func _alte(ordner: String, namen: PackedStringArray) -> void:
	var anzahl := 0; var eigener := Stand.ordner
	for d: String in DirAccess.get_directories_at(ordner):
		if not Array(namen).any(func(q: String) -> bool: return d.begins_with(q)): continue
		Stand.ordner = "%s/%s/" % [ordner, d]; var st := Stand.lade(); ok(not st.kaputt, d + ": nicht lesbar"); st.opt.vollbild = false; Stand.ordner = eigener; st.sichere(); anzahl += 1; var vor := _bad
		await _starte(); if not await _steht("titel"): break
		if st.lauf == null: await _druecke("kaue"); await _steht("kaue"); _erreichbar(s.schirm); for o: String in ["geaeder", "sammlung", "faehrten", "buch"]: await _ort(o)
		else:
			var phase := st.lauf.phase; await _druecke("weiter")
			for i in 5:
				if s.st.lauf == null: await _auswertung(0); await _steht("kaue"); _gesehen["abschluss"] = true; break
				await _ergebnis(); if not await _steht(s.st.lauf.phase): break
				_gesehen[s.wo] = true; _gespeichert(); if s.wo != "kampf": _erreichbar(s.schirm)
				if i == 1 and s.wo != "kampf": await _nebenbei()
				await _schritt(s.st.lauf)
			if _bad > vor: print("   ", d, " (", phase, ")")
		s.queue_free(); await process_frame; await process_frame
	for n in DirAccess.get_files_at(eigener): DirAccess.remove_absolute(eigener + n)
	DirAccess.remove_absolute(eigener); print("TESTS altstand: %d, Fehler %d   (%d Staende, gesehen: %s)" % [_n, _bad, anzahl, ", ".join(_gesehen.keys())]); quit(1 if _bad else 0)
func _bis(c: Callable) -> void:
	var t := Time.get_ticks_msec(); while not c.call() and Time.get_ticks_msec() - t < 2500: await process_frame
	await process_frame
## Schachteingang: Tiefendruck und Aspekt waehlen, Saat eintippen, einmal auch der Tages-Abstieg
func _abstieg(n: int, woher: String) -> void:
	if not await _steht("wahl"): return
	_erreichbar(s.schirm); _gesehen["wahl"] = true; if _pad: await _knopf(JOY_BUTTON_B)
	else: await _klick(s.schirm, Vector2(640, 780), MOUSE_BUTTON_RIGHT)
	if not await _steht(woher): return
	await _druecke("spielen" if woher == "titel" else "abstieg"); if not await _steht("wahl"): return
	var frei: Array = s.st.fort.frei("aspekte").filter(func(q: String) -> bool: return _figur in ["", Helden.von(q)]); var a: String = frei[randi() % frei.size()]; var h := Helden.von(a); var w: Node = s.schirm
	if _pad: ok(w._wer == "" and w.gewaehlt() == "h_", "Figurenwahl steht nicht auf der Uebersicht"); await _druecke("h_marthe"); await _druecke("anders"); await create_timer(0.1).timeout; ok(w._wer == "" and not w._fest, "Zurueck fuehrt nicht zur Uebersicht")
	for q: String in Helden.D: if not q in s.st.fort.figuren(): await _druecke("h_" + q); ok(w._fest and w._wer == q, "Gesperrte Figur zeigt sich nicht"); _erreichbar(w); await _druecke("anders"); _gesehen["gesperrt"] = true; break
	await _druecke("h_" + h); ok(w._fest and w._wer == h, "Figur nicht gewaehlt"); _erreichbar(w); await _druecke("los"); if not await _steht("abstieg"): return
	var b: Node = s.schirm; _erreichbar(b); _gesehen["abstieg"] = true; ok(s.st.fort.held == h and b.figur == h, "Am Schacht steht %s statt %s" % [b.figur, h])
	await _druecke("a_" + a); ok(b.aspekt == a, "Aspekt nicht gewaehlt")
	if s.st.fort.druck_max() > 0: await _druecke("plus"); ok(b.druck > 0, "Tiefendruck steigt nicht")
	await _druecke("saat"); await create_timer(0.2).timeout; var f: Node = b._ueber; ok(f != null, "Saatfeld fehlt"); if f == null: return
	var war: Node = s.schirm; s.schirm = f; _erreichbar(f); await _druecke("z4"); await _druecke("z2"); ok(f.wert == "42", "Saat ist " + f.wert); await _druecke("fertig"); s.schirm = war; await create_timer(0.25).timeout; ok(b.saat == 42, "Saat nicht uebernommen")
	if "probe" in OS.get_cmdline_user_args():
		await _druecke("probe"); await _bis(func() -> bool: return s.st.lauf != null); ok(s.st.lauf != null and s.st.lauf.probe() and s.st.lauf.etage == Lauf.PROBE_AB, "Probeschicht falsch begonnen"); _gesehen["probe"] = true; return
	if n % 2 == 1 or int(OS.get_cmdline_user_args()[1]) % 20 == 0: await _druecke("tag"); ok(b.tages, "Tages-Abstieg geht nicht an")
	var tag: bool = b.tages; await _druecke("los"); await _bis(func() -> bool: return s.st.lauf != null); ok(s.st.lauf != null and s.st.lauf.phase == "segen" and (s.st.lauf.saat == 42 or tag) and (int(s.st.lauf.start.tag) > 0) == tag, "Abstieg falsch begonnen")
## Die Tafel, die nach Segen oder Schrein zeigt, was es war
func _ergebnis() -> void:
	var t := Time.get_ticks_msec(); while s.wechselt and Time.get_ticks_msec() - t < 5000: await process_frame
	if s.wo != "ergebnis" and s.st.lauf != null and s.wo != s.st.lauf.phase: await _bis(func() -> bool: return s.st.lauf == null or s.wo == "ergebnis" or s.wo == s.st.lauf.phase)
	if s.wo == "ergebnis": await _steht("ergebnis"); _gesehen["ergebnis"] = true; await _druecke("weiter"); await _bis(func() -> bool: return s.wo != "ergebnis")
func _schritt(l: Lauf) -> void:
	var b: Node = s.schirm; var vor := str(l.sichern())
	match l.phase:
		"kampf": await _kampf(); await _bis(func() -> bool: return s.st.lauf == null or s.st.lauf.phase != "kampf"); return
		"weg": await _druecke("k%d" % l.moeglich()[randi() % l.moeglich().size()])
		"handel":
			if not _gesehen.has("gross_handel"): await _gross(b)
			for f: Dictionary in b.felder.duplicate(): if f.id != "weiter" and f.id != "entfernen" and f.an and randi() % 2 == 0: var g := l.lohn; await _druecke(f.id); ok(l.lohn < g, "Kauf ohne Bezahlung"); break
			if l.angebot.entfernen <= l.lohn: var d := l.deck.size(); await _druecke("entfernen"); if await _steht("entfernen"): await _druecke(s.schirm.felder[0].id); await _steht("handel"); ok(l.deck.size() == d - 1, "Karte nicht entfernt")
			await _druecke("weiter")
		"rast" when l.kann_abschlagen() and randi() % 2 == 0: var war := l.stein + l.brand + l.abweichung + l.gefangen.size(); await _druecke("abschlagen"); ok(l.stein + l.brand + l.abweichung + l.gefangen.size() == war - 1, "Stein nicht abgeschlagen"); _gesehen["abschlagen"] = true
		"rast" when l.hat_kaue("fuellort_plus") and randi() % 2 == 0: var was := "saeubere" if l.kann_saeubern() and randi() % 2 == 0 else "staehle"; _gesehen[was] = true; await _druecke(was)
		"rast": await _druecke("schaerfe" if randi() % 2 == 0 and not l.waehlbar("schaerfen").is_empty() else "raste" if l.kann_rasten() else "nein"); await process_frame; if l.phase == "rast" and await _steht("schaerfen"): await _druecke(s.schirm.felder[randi() % s.schirm.felder.size()].id)
		"fund":
			var frei: Array = range(l.fund().wahl.size()).filter(func(i: int) -> bool: return l.fund_geht(i)); ok(not frei.is_empty(), "Fund ohne Ausweg: " + str(l.angebot)); await _druecke("f%d" % frei[randi() % frei.size()]); await create_timer(0.14).timeout; await _druecke("weiter")
		"wende":
			var n := 0; while b._akt != "wahl" and n < 14: n += 1; await _druecke("weiter"); await process_frame
			ok(b._akt == "wahl" and l.angebot.get("gehoert", false), "Erzaehlung endet nicht"); await _bis(func() -> bool: return not b.felder.is_empty()); _erreichbar(b); _gesehen["wesen"] = true; _gespeichert(); vor = str(l.sichern())
			var herz: Array = l.angebot.wahl + ["tiefer"]; await _druecke(herz[randi() % herz.size()] if l.sohle < (2 if l.probe() else 3) else "auf")
		"beute":
			if b._moment: _erreichbar(b); _gesehen["relikt"] = true; await _druecke("mitnehmen"); ok(not b._moment, "Relikt-Moment endet nicht")
			if b._voll and randi() % 2 == 0:
				var neu: String = l.angebot.trank; await _druecke("trank"); _erreichbar(b); await _druecke("g%d" % (randi() % l.traenke.size())); ok(neu in l.traenke and l.angebot.trank == "", "Tausch am Guertel"); _gesehen["tausch"] = true; vor = str(l.sichern())
			else: ok(b._voll or l.angebot.get("trank", "") == "", "Trank nicht eingesteckt")
			if not _gesehen.has("gross_beute"): await _gross(b)
			var felder: Array = b.felder.filter(func(f: Dictionary) -> bool: return f.id != "trank"); await _druecke(felder[randi() % felder.size()].id)
		_: var felder: Array = b.felder.filter(func(f: Dictionary) -> bool: return f.an); await _druecke(felder[randi() % felder.size()].id)
	await _bis(func() -> bool: return s.st.lauf != l or str(l.sichern()) != vor); ok(s.st.lauf == null or l.phase == "beute" or str(l.sichern()) != vor, "Schritt ohne Wirkung in " + s.wo)
func _druecke_zurueck(b: Node) -> void:
	if _pad: await _knopf(JOY_BUTTON_B)
	else: await _klick(b, Vector2(1240, 780), MOUSE_BUTTON_RIGHT)
	await create_timer(0.1).timeout
## Kaue: Ort betreten, etwas druecken, zurueck
func _ort(o: String) -> void:
	await _druecke(o); if not await _steht(o): return
	_gesehen[o] = true; _erreichbar(s.schirm); var b: Node = s.schirm
	if o == "faehrten" and not s.st.fort.zu_holen().is_empty():
		var erste: String = b._ids[0]; await _druecke(erste); ok(erste in s.st.fort.abgeholt, "Faehrte nicht abgeholt"); if s.st.fort.zu_holen().size() > 1: await _druecke("alle"); ok(s.st.fort.zu_holen().is_empty() or s.st.fort.zu_holen().size() == 1, "Alle abholen"); ok(str(s.st.lade().fort.sichern()) == str(s.st.fort.sichern()), "Abholen nicht gespeichert"); _gesehen["abgeholt"] = true
	if o == "geaeder":
		for id: String in Geaeder.D:
			var wer := Helden.ader_von(Geaeder.D[id].ast); if not s.st.fort.kaufbar(id) or (wer != "" and not wer in s.st.fort.figuren()): continue
			if wer != "" and s.st.fort.held != wer: await _druecke("h_" + wer); ok(s.st.fort.held == wer, "Figur wechselt im Geäder nicht")
			var e: int = s.st.fort.erz; await _druecke(id); ok(s.st.fort.erz != e and s.st.fort.hat(id), "Kauf im Geäder ohne Wirkung"); break
		for id: String in Fortschritt.KAUE: if not id in s.st.fort.kaue and s.st.fort.erz >= int(Fortschritt.KAUE[id].preis): await _druecke("kaue_" + id); ok(id in s.st.fort.kaue, "Ausbau ohne Wirkung"); break
	elif o == "sammlung":
		if b._figur_da(): var h: String = s.st.fort.held; await _druecke("figur"); ok(s.st.fort.held != h, "Figur wechselt nicht"); await _druecke("figur")
		for t: String in ["relikte", "traenke", "chronik", "karten"]: await _druecke("t_" + t); ok(b.teil == t, "Reiter wechselt nicht"); if t != "karten": _erreichbar(b)
		if not _gesehen.has("gross_sammlung"): await _gross(b)
	elif o == "buch":
		if b._blaetter[b._blatt].art != "teil": var i: int = b._blatt; if _pad: await _knopf(JOY_BUTTON_RIGHT_SHOULDER); ok(b._blatt == mini(i + 1, b._blaetter.size() - 1), "Blaettern geht nicht"); await _druecke_zurueck(b); ok(b._blaetter[b._blatt].art == "teil", "Keine Uebersicht")
		for t: String in ["meer", "gesinde", "zeche"]: await _druecke("t_" + t); ok(b._blaetter[b._blatt].teil == t and b._blaetter[b._blatt].art == "teil", "Register wechselt nicht"); _erreichbar(b)
		var da: Array = b.felder.filter(func(f: Dictionary) -> bool: return f.id.begins_with("s")); if not da.is_empty(): var id: String = da[randi() % da.size()].id; await _druecke(id); ok(b._blaetter[b._blatt].id == id and not id in s.st.fort.ungelesen, "Seite geht nicht auf"); await _druecke_zurueck(b); ok(b.gewaehlt() == id, "Zurueck landet nicht auf der Skizze")
	if _pad: await _knopf(JOY_BUTTON_B)
	else: await _klick(b, Vector2(1240, 780), MOUSE_BUTTON_RIGHT)
	await _steht("kaue")
## Einstellungen vom Titel aus: erst Nein, dann Zurueck, dann wirklich alles loeschen
func _zuruecksetzen() -> void:
	if not await _steht("titel"): return
	s.st.opt.musik = 30; s.st.lauf = Lauf.neu(5, s.st.fort.ausbau()); s.st.sichere(); var vor := str(s.st.fort.sichern()); var leer := str(Stand.new().fort.sichern()); ok(vor != leer, "Nichts zum Loeschen da")
	for i in 3:
		s.oeffne_menue(); await create_timer(0.25).timeout; await _druecke("zuruecksetzen", s.menue); await create_timer(0.25).timeout; ok(s.menue._frage and s.menue.gewaehlt() == "behalten", "Nachfrage steht nicht auf Nein"); _erreichbar(s.menue)
		if i < 2:
			if i == 0: await _druecke("behalten", s.menue)
			else: s.menue._zurueck()
			await process_frame; ok(s.menue != null and not s.menue._frage and str(s.st.fort.sichern()) == vor and s.st.lauf != null, "Nein loescht trotzdem"); s.menue._zurueck(); await create_timer(0.2).timeout; continue
		await _druecke("loeschen", s.menue); await create_timer(0.3).timeout
	await _steht("titel"); ok(s.menue == null and not paused, "Menue bleibt offen"); ok(str(s.st.fort.sichern()) == leer and s.st.lauf == null and s.st.kampf.is_empty(), "Fortschritt noch da")
	var g: Stand = s.st.lade(); ok(str(g.fort.sichern()) == leer and g.lauf == null and int(g.opt.musik) == 30, "Geloeschtes kommt aus der Datei zurueck"); DirAccess.remove_absolute(Stand.ordner + Stand.NAME); ok(str(Stand.lade().fort.sichern()) == leer, "Geloeschtes kommt aus der Sicherheitskopie zurueck"); s.st.sichere(); await _druecke("kaue")
## Deck, Gepaeck und Menue auf und wieder zu, ohne dass sich etwas aendert
func _nebenbei() -> void:
	if s.wo == "wende" and s.schirm._akt != "wahl": s.schirm._zur_wahl(); await create_timer(0.7).timeout      # vorher gibt es keine Kopfleiste
	var vor := str(s.st.lauf.sichern()); var b: Node = s.schirm; var knoepfe: Array = b._kopfknoepfe()
	for i in 3:
		if _pad: await _knopf([JOY_BUTTON_START, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_SHOULDER][i])
		else: await _klick(b, (knoepfe[i][0] as Rect2).get_center())
		await create_timer(0.25).timeout; ok(s.menue != null if i == 0 else b._ueber != null, "%s: Ueberlagerung %d geht nicht auf" % [s.wo, i])
		if _pad: await _knopf(JOY_BUTTON_B)
		elif i == 0: await _klick(s.menue, (s.menue.felder[0].r as Rect2).get_center())
		else: await _klick(b, Vector2(40, 780), MOUSE_BUTTON_RIGHT)
		await create_timer(0.25).timeout; ok(s.menue == null and b._ueber == null and not paused, "%s: Ueberlagerung %d geht nicht zu" % [s.wo, i])
	ok(str(s.st.lauf.sichern()) == vor, "Nebenbei etwas veraendert")
