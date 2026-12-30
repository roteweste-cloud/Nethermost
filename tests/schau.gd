extends SceneTree
## Fotografiert Bildschirme ausserhalb des Kampfs: tools/schau.sh <Zielordner> <Breite>x<Hoehe> geraet=pad|maus|taste saat=5 runs=6 bilder=titel;kaue;weg:4;fund:vogel;...
## Hinter dem Doppelpunkt: bei weg die Etage, bei fund der Name, sonst Tastendruecke (l r h u a b, y = gross ansehen), z. B. kaue:a
## wahl:hedwig,2.5 waehlt eine Figur an und wartet so lange, ein drittes Feld "fest" nimmt sie. frei=dritte_sohle,vierte_sohle erledigt Faehrten vorab
## waechterbeute = Beute mit einer legendaeren Karte, legenden=3 kennt je Figur schon drei
## Mit @gebiet geht es dorthin, z. B. weg:4@meer. beute:v = voller Guertel
var _q := {"geraet": "pad", "saat": "5", "runs": "6", "bilder": "titel"}
var s: Node
var _z := ""
func _initialize() -> void: _los.call_deferred()
## In einer Fremdsprache: was gemalt wurde und keine Uebersetzung hat
func _ohne() -> void: for t: String in Sprache.fehlt: print("WARN ohne Uebersetzung: ", t.replace("\n", " / "))
func _taste(c: String) -> void:
	var b: int = {"l": JOY_BUTTON_DPAD_LEFT, "r": JOY_BUTTON_DPAD_RIGHT, "h": JOY_BUTTON_DPAD_UP, "u": JOY_BUTTON_DPAD_DOWN, "x": JOY_BUTTON_X, "y": JOY_BUTTON_Y, "a": JOY_BUTTON_A, "b": JOY_BUTTON_B, "s": JOY_BUTTON_START, "z": JOY_BUTTON_LEFT_SHOULDER, "g": JOY_BUTTON_RIGHT_SHOULDER}[c]
	for an in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = an; Input.parse_input_event(e); await process_frame; await process_frame
	await create_timer(0.25).timeout
func _foto(n: String) -> void: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/%s.jpg" % [_z, n], 0.9)
## Schichtende: abschluss:kiste,1.4 wartet auf diesen Akt und dann so viele Sekunden. Frueheres laeuft schnell durch. Ein drittes Feld "um" dreht vorher alle Karten um
func _akt(t: String) -> void:
	var q := t.split(","); var b: Node = s.schirm; var bis := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < bis and b._akt != q[0]:
		if b._akt == "eigen" or b._akt == "kiste" and b._kiste_da >= 1.0 or b._akt == "figur" and b._licht >= 1.0: b._will.append("weiter")
		b._sprung = true; await process_frame
	b._sprung = false; b._eile = 1.0
	if "um" in q: while b._kiste_da < 1.0: await process_frame
	if "um" in q: b._will.append("weiter")
	await create_timer(float(q[1])).timeout
func _los() -> void:
	var a := OS.get_cmdline_user_args(); _z = a[0]; for t in a.slice(1): var i := t.find("="); _q[t.left(i)] = t.substr(i + 1)
	DirAccess.make_dir_recursive_absolute(_z + "/stand"); Stand.ordner = _z + "/stand/"; for n in DirAccess.get_files_at(Stand.ordner): DirAccess.remove_absolute(Stand.ordner + n)
	var st := Stand.new(); st.opt.vollbild = false; var bot := Bot.new(); bot.art = "gierig"
	for r in int(_q.runs): var l: Lauf = bot.run(100 + r, 2, st.fort.ausbau(), r % 2 == 0); st.fort.verbuche(l)
	if int(_q.runs) > 0: st.fort.erz += 400; for id: String in ["mitte", "risse_1", "risse_2a", "stuetzen_1", "lampe_1", "lampe_2b"]: if st.fort.kaufbar(id): st.fort.kaufe(id)
	st.fort.pruefe(); if _q.get("reif", "") != "": st.fort.gesamt["druck_frei_hoch"] = 12; st.fort.kaue.assign(["fuellort_plus", "laden_reroll"])
	st.fort.pruefe(); if _q.get("reif", "") != "": for r: String in st.fort.reife.keys().slice(0, 6): st.fort.reife[r] = 100 + 60 * randi_range(0, 4)
	if _q.get("reif", "") != "": for k: String in st.fort.gespielt.keys(): st.fort.gespielt[k] *= 9
	if _q.get("aspekt", "") != "": st.fort.faehrten.append_array(["jost_erste", "hedwig_erste", "pirmin_erste"]); st.fort.held = Helden.von(_q.aspekt)      # als waere die Figur schon gespielt
	var mit := {"aspekt": _q.get("aspekt", "hauerin")}; if _q.has("frei"): st.fort.faehrten.append_array((_q.frei as String).split(","))
	if _q.has("legenden"): for h: String in Helden.D: for id in Blatt.legenden(h).slice(0, int(_q.legenden)): st.fort.gespielt[id] = 3
	if _q.has("andenken"): st.fort.faehrten.assign(Faehrten.D.keys()); st.fort.abgeholt.assign(Faehrten.D.keys()); if _q.andenken == "alt": st.fort.aufgestellt.assign(Andenken.D.keys())
	st.lauf = Lauf.neu(int(_q.saat), st.fort.ausbau(), mit); st.sichere()
	var ein := root.get_node("Eingabe"); s = load("res://ansicht/spiel.tscn").instantiate(); root.add_child(s); Sprache.pruefe = Sprache.fremd(); await process_frame; ein.pad = _q.geraet == "pad"; ein.maus = _q.geraet == "maus"; await create_timer(1.0).timeout; var nr := 0; var wende := []
	for t: String in _q.bilder.split(";"):
		if s.schirm: s.schirm.process_mode = Node.PROCESS_MODE_DISABLED
		var zone := t.get_slice("@", 1) if "@" in t else "alter_mann"; var w := t.get_slice("@", 0).split(":"); var was: String = w[0]; var l := Lauf.neu(int(_q.saat) + nr, st.fort.ausbau(), mit); s.st.lauf = l; s.st.kampf = {}; var tasten := w[1] if w.size() > 1 else ""; nr += 1
		if not was in ["titel", "kaue", "geaeder", "sammlung", "faehrten", "buch", "abschluss", "wahl", "abstieg", "neuigkeiten"]:
			for r: String in ["bernstein", "korb", "lupe", "pfeife"]: l.nimm_relikt(r)
			l.zone = zone; l.sohle = Zonen.LISTE.find(zone) + 1; l.traenke.assign(["kaffee", "scheidewasser"] + (["leim"] if tasten == "v" else []))
			l.lohn = 187; l.erz = 34; l.schluss = "risse"; l.leben = 41
			match was:
				"weg":
					if tasten.is_valid_int(): for i in int(tasten): l.phase = "weg"; l.gehe(l.moeglich()[0]); l.phase = "weg"
					if tasten.is_valid_int(): tasten = ""
					l.verwerfungen.assign(["harter_berg", "tieferer_druck", "tieferer_druck"] if l.sohle > 2 else [])
				"fund": l.phase = "weg"; l.gehe(l.moeglich()[0]); l.phase = "fund"; l.angebot = {"id": tasten.get_slice(",", 0)}; tasten = tasten.get_slice(",", 1) if "," in tasten else ""
				"waechterbeute": l.gehe(l.moeglich()[0]); was = "beute"; l.phase = was; l.angebot = {"lohn": 80, "erz": 20, "als": "waechter", "karten": l._mit_legende("waechter", l._karten("waechter", 3)), "relikt": ""}
				"beute", "kampf": l.gehe(l.moeglich()[0]); if was == "beute": l.phase = "beute"; l.angebot = {"lohn": 34, "erz": 7, "als": "brocken", "karten": l._karten("brocken", 3), "relikt": "" if tasten in ["k", "e"] else "stimmgabel", "trank": "mondmilch" if Traenke.D.has("mondmilch") else "eisenbier"}; l.wuehlen = 1; if was == "beute" and tasten == "e": l.angebot["ersatz"] = l.deck[0].id; tasten = ""
				"waechter": l.etage = Weg.ETAGEN; l.phase = "kampf"; l.angebot = {"gegner": Zonen.gruppen(zone, "waechter")[nr % Zonen.gruppen(zone, "waechter").size()]}; was = "kampf"
				"handel": l.gehe(l.moeglich()[0]); l.phase = "handel"; l._lade_laden()
				"schlussstein": l.phase = was; l.angebot = {"wahl": ["risse", "stuetzen", "staub"]}
				"truhe": l.gehe(l.moeglich()[0]); l.phase = was; l.angebot = {"relikt": "taschenuhr"}
				"rast", "schaerfen": l.gehe(l.moeglich()[0]); l.phase = "rast"; l.stein = int(_q.get("stein", "0")); l.brand = int(_q.get("brand", "0")); for w_: String in (_q.get("gefangen", "") as String).split(",", false): l.gefangen.append({"id": w_, "n": Schwarm.zahm(w_)})
				"schichtende": l.start["probe"] = true; l.sohle = 2; l.phase = "wende"; l.angebot = {"wer": "buergermeister", "wahl": []}; was = "wende"
				"wende":      # wende:<Kapitel>,<Satz oder w fuer die Wahl>,<Herz 0 bis 4>  fuenfte: wende:7
					var q := (tasten + ",0,0").split(","); tasten = ""; l.phase = was; l.angebot = {"wer": Zonen.gruppen(zone, "waechter")[nr % 3][0], "wahl": l._herzen()}; st = s.st; st.fort.wesen = {}
					for n: String in Wesen.D: st.fort.wesen[n] = mini(int(q[0]), 6)
					if int(q[0]) == 6: st.fort.wesen["fuenfte"] = 1
					wende = q
				"segen": l = Lauf.neu(int(_q.saat) + nr, st.fort.ausbau().merged({"kaue": ["odilie_plus"]}, true), {"segen": true, "warm": tasten == "w"}); s.st.lauf = l; s.st.fort.kaue.assign(["odilie_plus"])
				"schrein": l.phase = was; l._lade_schrein()
				"ergebnis": s._ergebnis = ["Odilies Segen", "Du findest: Taschenuhr.\nEin Fluch heftet sich an dich: Grubenzweifel.", "weg/truhe"]
				"herzstueck": l.phase = was; l.angebot = {"wahl": ["herz_gold", "herz_feuer", "herz_hohl"]}
				"gepaeck": was = "weg"; tasten = "g" + tasten; for r: String in Relikte.D.keys().slice(20, 44): l.nimm_relikt(r)
				"gepaeck2": was = "weg"; tasten = "g" + tasten; l.verwerfungen.assign(Tiefe.VERWERFUNGEN.keys().slice(0, 5))
				"verwerfung": l.phase = was; l.angebot = {"wahl": ["loser_schutt", "undichter_guertel"]}
				"entfernen", "auswahl": l.phase = was; l.angebot = {"tun": "verdoppeln", "entfernen": 60}
		elif was == "abschluss":
			l.leben = 0; l.erz = 63; l.kaempfe = 9; l.gespielt = {"keil": 200}; l.reife = {"korb": 25, "bernstein": 6}; l.relikte.assign(["korb", "bernstein"]); l.stat = {"kaempfe": 9, "sohle_hoch": 3, "schlag_hoch": 260, "karten_hoch": 12, "sieg_kampf": 7, "sieg_brocken": 1, "sieg_waechter": 1, "unversehrt": 2}; l.sohle = 2; l.etage = 6; if "figur" in tasten: s.st.fort.wartend.append({"figur": _q.get("neu", "jost")})
			l.letzter = "steiger"; l.ausgang = "aufgefahren" if "auf" in t else "gefallen"; s._ende_lauf = l; s._ende_neu = s.st.fort.verbuche(l)
		else: s.st.lauf = null
		while s.wechselt: await process_frame
		s.geh(was); await process_frame; while s.wechselt: await process_frame
		if was == "buch" and tasten.length() > 2:      # buch:s14 oder buch:t_meer oder buch:g_ebbe,2 (Blatt)  dahinter um = mitten im Umschlagen
			var q := tasten.split(","); tasten = ""; var f: Fortschritt = s.st.fort; var b: Node = s.schirm; f.seiten.assign(Schichtbuch.D.keys().filter(func(id: String) -> bool: return id == q[0] or absi(id.hash()) % 5 > 0)); f.wesen = {"muhme": 6, "abendroth": 3, "ebbe": 6, "unruh": 2}; if q[0] == "g_fuenfte": f.wesen["fuenfte"] = 1
			f.ungelesen.assign(["s09", "s33"]); b._blaetter = Buchsatz.blaetter(f); b._blatt = -1 + (b._teilblatt(q[0].substr(2)) if q[0].begins_with("t_") else b._wo(q[0])) + (int(q[1]) if q.size() > 1 else 0); b._schlage(b._blatt + 1); await create_timer(0.13 if "um" in q else 0.8).timeout
		if not wende.is_empty():
			if wende[1] == "w": s.schirm._zur_wahl(); await create_timer(1.2).timeout; s.schirm.wahl = int(wende[2])
			elif wende[1] != "a": s.schirm._akt = "rede"; s.schirm._satz = mini(int(wende[1]), s.schirm._wort.zeilen.size() - 1); s.schirm._an = 0.0
			wende = []
		if was == "abschluss" and "," in tasten: await _akt(tasten); tasten = ""
		elif was == "wahl" and tasten != "":
			await create_timer(0.8).timeout; s.schirm.waehle("h_" + tasten.get_slice(",", 0)); if s.schirm._wer != tasten.get_slice(",", 0): s.schirm._zeige(tasten.get_slice(",", 0))
			await create_timer(0.3).timeout; if "fest" in tasten: s.schirm._nimm(tasten.get_slice(",", 0)); if "zeile" in tasten: s.schirm.waehle("a" + tasten.right(1))
			await create_timer(float(tasten.get_slice(",", 1))).timeout; tasten = ""
		elif was == "titel" and tasten in ["chronik", "sprache"]:      # Fenster ueber dem Titelbild
			await create_timer(1.2).timeout
			for f in s.schirm.felder.duplicate(): if f.id == ("version" if tasten == "chronik" else "sprache"): f.tun.call(); break
			tasten = ""; await create_timer(0.8).timeout
		elif was == "titel" and tasten.begins_with("nimm_"):      # titel:nimm_ru waehlt die Sprache wirklich aus, nur ohne sprache=...
			await create_timer(1.2).timeout
			for id: String in ["sprache", "s_" + tasten.substr(5)]:
				for f in s.schirm.felder.duplicate(): if f.id == id: f.tun.call(); break
				await create_timer(0.4).timeout
			tasten = ""; await create_timer(0.8).timeout
		else: await create_timer(1.5).timeout
		for c in tasten: if c in "lrhuabszgxy": await _taste(c)
		await create_timer(0.5).timeout; await _foto("%02d_%s" % [nr, was])
		if _q.has("bps"): Engine.max_fps = 0; await create_timer(0.3).timeout; var n := Engine.get_frames_drawn(); var z := Time.get_ticks_usec(); await create_timer(3.0).timeout; print("WARN %s: %.0f Bilder je Sekunde ungebremst, Skript %.2f ms" % [was, (Engine.get_frames_drawn() - n) * 1e6 / (Time.get_ticks_usec() - z), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0]); Engine.max_fps = 60
		if s.menue: s.menue._zurueck(); await process_frame; await process_frame
	_ohne(); quit()
