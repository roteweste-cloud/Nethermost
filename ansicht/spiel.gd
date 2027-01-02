extends Node2D
## Ablauf des ganzen Spiels: Titel, Kaue mit ihren Orten, Abstieg (ein Bildschirm je lauf.phase) und Abschluss.
## Gespeichert wird nach jedem Schritt und im Kampf nach jeder Karte. "wo" sagt, welcher Bildschirm gerade steht.
var st: Stand
var tempo := 1.0             # schneller fuer Tests, ab 30 ohne Wartezeiten und Blenden
var saat := 0                # fester Startwert fuer Tests, 0 = zufaellig
var wo := ""
var schirm: Node2D
var kampf: Kampf
var menue: Menuebild
var wechselt := false
var _meldung := ""             # Ergebnis eines Updates, einmal gezeigt
var _ende_lauf: Lauf
var _ende_neu := {}
var _schleier := ColorRect.new()
var _woher := "titel"          # von wo es zur Figurenwahl ging, dorthin fuehrt auch ihr Zurueck
var _kaue_ort := ""            # zuletzt in der Kaue gewaehlter Ort (fuer Rueckkehr aus Geaeder/Sammlung/...)
var _ergebnis := []            # [Titel, Text]: was Segen oder Schrein gebracht haben
var meldungen := Meldungen.new()
const DAHEIM := ["titel", "wahl", "neuigkeiten", "kaue", "geaeder", "sammlung", "faehrten", "abstieg", "buch", "abschluss"]      # hier spielt immer das Lied der Kaue
## Was man hoert, wenn man an einem Ort ankommt
const ORTSLAUT := {"handel": "laden", "rast": "lager"}

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); if "--installiere" in a: return       # dieser Prozess tauscht nur die Dateien aus (kern/update.gd)
	st = Stand.lade(); if "--pruefe" in a: _pruefe(); return
	var cl := CanvasLayer.new(); cl.layer = 50; _schleier.color = Color("05080c"); _schleier.set_anchors_preset(Control.PRESET_FULL_RECT); _schleier.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(_schleier); add_child(cl); add_child(meldungen)
	st.menue.connect(oeffne_menue); Menuebild.wende_an(st); get_tree().auto_accept_quit = true
	if "--aktualisiert" in a: _meldung = Sprache.f("Das Update ist fertig. Du spielst jetzt Version %s.", Update.version())
	elif "--update-fehler" in a: _meldung = "Das Update hat nicht geklappt, die bisherige Version ist unverändert. Läuft Nethermost vielleicht noch ein zweites Mal?"
	elif st.opt.suchen: Update.suche()
	geh("titel" if _meldung == "" else "neuigkeiten")
## Jede Figur in drei Haltungen und drei Stufen ihrer Eigenkraft
func _heldenbilder() -> Array:
	var o := []; for h: String in Helden.D: for q: String in ["", "_schlag", "_abwehr"]: for s: String in ["", "_2", "_3"]: o.append(h + q + s)
	return o
## Selbstprobe eines Pakets: jedes Bild und jede Schrift muss da sein, dann Ende
func _pruefe() -> void:
	var fehlt := []; for id: String in Blatt.D: if id != "verdeckt" and Stil.bild("karte/" + id) == null: fehlt.append("karte/" + id)
	for id: String in Blatt.D: if Blatt.legendaer(id): for q: String in ["_ort", "_frei"]: if Stil.bild("karte/" + id + q) == null: fehlt.append("karte/" + id + q)
	for i in Schwarm.NAMEN.size(): for q: String in ["sitz", "auf", "ab"]: if Stil.bild("vogel/%d_%s" % [i, q]) == null: fehlt.append("vogel/%d_%s" % [i, q])
	for id: String in Relikte.D.keys() + Relikte.HERZ.keys() + Relikte.TIEFEN_HERZ.keys() + Relikte.SCHLUSSSTEINE.keys().map(func(a: String) -> String: return "ss_" + a): if Stil.bild("relikt/" + id) == null: fehlt.append("relikt/" + id)
	for id: String in Traenke.D.keys() + ["leer", "trank", "scherben"]: if Stil.bild("trank/" + id) == null: fehlt.append("trank/" + id)
	for id: String in Gegner.D: if not Figur.D.has(id): fehlt.append("Figur.D " + id)
	for b: String in Deutung.VERWERFUNG.values() + Planbild.LEGENDE.map(Planbild._legendenbild) + ["zeichen/brennend", "zeichen/vorausschau", "zeichen/fluch", "ding/faust", "ding/kiste", "ding/kiste_auf", "ding/lore", "ding/siegel", "ort/titel", "ort/plan_lore", "ort/wahl", "ort/wahl_maske", "ort/wahl_schein"] + Deutung.TEIL.values().map(func(q: String) -> String: return "zeichen/" + q) + Deutung.HIEBSTUFEN.map(func(q: Array) -> String: return "zeichen/" + q[1]) + Segen.D.values().map(func(q: Dictionary) -> String: return q.bild) + Fortschritt.KAUE.values().map(func(q: Dictionary) -> String: return q.bild) + Deutung.ABSICHT.values().map(func(q: Array) -> String: return "zeichen/" + q[0]) + Deutung.EIGEN.values().map(func(q: Array) -> String: return "zeichen/" + q[0]) + Deutung.ZUSTAND.keys().map(func(q: String) -> String: return Deutung.zeichen(q)): if Stil.bild(b) == null: fehlt.append(b)
	var sprache := Sprache.jetzt
	for q: String in Sprache.LISTE:
		Sprache.stelle(q); if q != "de" and Sprache.jetzt == q and Sprache._suche("Neuigkeiten") == "": fehlt.append("sprachen/" + q)
		if Neuigkeitenbild._datei("" if q == "de" else "." + q) == "": fehlt.append("CHANGELOG " + q)
		for art: String in ["titel", "text", "fett"]: if not Stil.schrift(art).has_char(Sprache.LISTE[q].unicode_at(0)): fehlt.append("Schrift %s %s" % [q, art])
	Sprache.stelle(sprache)
	for v: String in Tiefe.VERWERFUNGEN.keys() + Tiefe.ENDLOS.keys(): if not Deutung.VERWERFUNG.has(v): fehlt.append("Verwerfung " + v)
	for z: String in Zonen.LISTE: for g: Array in Zonen.gruppen(z, "waechter"): if not Deutung.WAECHTER.has(g[0]): fehlt.append("Hinweis " + g[0])
	for id: String in Funde.D: if Stil.bild("fund/" + id) == null: fehlt.append("fund/" + id)
	for id: String in Figur.D.keys() + ["haustuer_offen"] + _heldenbilder(): for q: String in ["", "_glut"]: if Stil.bild("figur/" + id + q) == null: fehlt.append("figur/" + id + q)
	for n: String in Regung.GELENK: for q: String in ["_glied", "_weh"]: if Stil.bild("regung/" + n + q) == null: fehlt.append("regung/" + n + q)
	for n: String in Jostlage.D: for q: String in ["", "_maske"]: if Stil.bild("regung/jost_" + n + q) == null: fehlt.append("regung/jost_" + n + q)
	for w: String in Wesen.D.keys() + ["fuenfte"]: if not Stil.gibt("ort/wesen_" + w): fehlt.append("ort/wesen_" + w)
	for id: String in ["plan", "plan_unterhollern", "plan_meer", "plan_himmel", "plan_alt", "plan_hart_unterhollern", "plan_hart_meer", "plan_hart_himmel", "plan_hart_alt", "kaue", "troedler", "rast", "geaeder", "buch", "wende", "schacht", "brett", "gepaeck", "tisch", "sammlung"] + Zonen.LISTE + Zonen.LISTE.map(func(q: String) -> String: return _waechterort(q)): if Stil.bild("ort/" + id) == null: fehlt.append("ort/" + id)
	for id: String in Andenken.D.keys().map(func(a: String) -> String: return "andenken/" + a) + ["andenken/hellebarde"] + Helden.ASPEKTE.keys().map(func(a: String) -> String: return "aspekt/" + a) + KaueLeben.KOERBE.keys().map(func(a: String) -> String: return "kaue/" + a) + Faehrten.D.keys().map(Brettbild.lohnbild): if Stil.bild(id) == null: fehlt.append(id)
	for id: String in WahlLeben.ORT.keys().map(func(q: String) -> String: return "wahl/" + q) + Kartenbild.ART.values().map(func(q: Array) -> String: return q[0]): if Stil.bild(id) == null: fehlt.append(id)
	for id: String in Andenken.D: if not KaueLeben.PLATZ.has(id): fehlt.append("Platz in der Kaue: " + id)
	fehlt.append_array(Klang.fehlt()); print("START %s %s %s" % ["ok" if fehlt.is_empty() else "FEHLT " + ", ".join(fehlt), ProjectSettings.get_setting("application/config/version"), Engine.get_architecture_name()]); get_tree().quit(0 if fehlt.is_empty() else 1)
func _process(_d: float) -> void: if menue == null and not wechselt and wo != "" and Eingabe.gedrueckt("menue"): oeffne_menue()
func _notification(w: int) -> void: if w == NOTIFICATION_WM_CLOSE_REQUEST and st: st.sichere()

# --- Wechsel ---
func geh(w: String) -> void:
	if wechselt: return
	wechselt = true; if schirm: schirm.process_mode = PROCESS_MODE_DISABLED; await _blende(1.0, 0.16); schirm.queue_free(); schirm = null
	wo = w; Stil.wer = st.lauf.held() if st.lauf != null and not w in DAHEIM else ""; schirm = _bau(w); if not schirm is Kampfbild: schirm.tempo = tempo
	add_child(schirm); schirm.fertig.connect(_fertig, CONNECT_DEFERRED); Klang.musik.callv(_stueck(w))
	await get_tree().process_frame; wechselt = false; _blende(0.0, 0.24)
## [Stueck, Sohle, gegen einen Brocken]. Jedes Gebiet hat eine Musik fuer unterwegs und eine fuer Kaempfe, jeder Waechter seine eigene
func _stueck(w: String) -> Array:
	if w in DAHEIM or st.lauf == null: return ["kaue"]
	var l := st.lauf; var heim: bool = l.zone == Zonen.LISTE[0]; if w != "kampf": return ["abstieg" if heim else l.zone, l.sohle]
	if l.kampfart() == "waechter": return ["waechter_" + l.angebot.gegner[0], l.sohle]
	return ["kampf" if heim else "kampf_" + l.zone, l.sohle, l.kampfart() == "brocken"]
static func _waechterort(zone: String) -> String: return "waechter" if zone == Zonen.LISTE[0] else zone + "_waechter"
func _blende(a: float, t: float) -> void:
	if tempo >= 30.0: _schleier.color.a = a; return
	var w := create_tween(); w.tween_property(_schleier, "color:a", a, t); await w.finished
func oeffne_menue() -> void:
	if menue != null or wechselt: return
	menue = Menuebild.neu(st, not wo in ["titel", "neuigkeiten"] and st.lauf != null); menue.z_index = 1000; menue.top_level = true; add_child(menue); get_tree().paused = true; menue.fertig.connect(_menue_zu, CONNECT_DEFERRED)
func _menue_zu(was: Variant) -> void:
	menue.queue_free(); menue = null; get_tree().paused = false; if schirm is Kampfbild: schirm.tempo = _kampftempo(); schirm.ruettel = st.opt.ruettel; schirm.buehne = st.opt.buehne; schirm.vogel_direkt = st.opt.vogel_direkt; schirm.vogel_kette = st.opt.vogel_kette
	match was:
		"titel": st.sichere(); geh("titel")
		"zurueckgesetzt": st.setze_zurueck(); _ende_lauf = null; _ende_neu = {}; _ergebnis = []; _woher = "titel"; _kaue_ort = ""; Klang.spiele("stempel"); geh("titel")
		"aufgeben": st.lauf.gib_auf(); st.kampf = {}; weiter()
		"neustart": var w: Dictionary = st.lauf.start.duplicate(true); st.lauf.gib_auf(); st.fort.verbuche(st.lauf); st.lauf = null; w["saat"] = w.tag if int(w.get("tag", 0)) > 0 else 0; beginne(w)

# --- Bildschirme bauen ---
func _bau(w: String) -> Node2D:
	var l := st.lauf
	match w:
		"titel": return Titelbild.neu(st)
		"neuigkeiten": var n := Neuigkeitenbild.neu(st, _meldung); _meldung = ""; return n
		"kaue": return Kauenbild.neu(st, _kaue_ort)
		"geaeder": return Geaederbild.neu(st)
		"sammlung": return Sammlungsbild.neu(st)
		"faehrten": return Brettbild.neu(st)
		"buch": return Buchbild.neu(st)
		"wahl": return Figurenwahl.neu(st)
		"abstieg": return Abstiegsbild.neu(st)
		"ergebnis": return Wahlschirm.neu(st, {"titel": _ergebnis[0], "ort": "ort/wende" if _ergebnis[0] == "Der Schrein" else "ort/kaue", "dunkel": 0.6, "b": 560.0, "h": 320.0, "y": 230.0, "strahl": true, "laut": "truhe", "wahl": [{"id": "weiter", "titel": "So geht es hinab", "text": _ergebnis[1], "bild": _ergebnis[2], "schrift": 22, "fuss": "Weiter"}]})
		"segen": return _bau_segen()
		"schrein": return _bau_schrein()
		"abschluss": return Abschlussbild.neu(st, _ende_lauf, _ende_neu)
		"weg": return Planbild.neu(st)
		"kampf": return _bau_kampf()
		"beute": return Beutebild.neu(st)
		"handel": return Handelsbild.neu(st)
		"fund": return Fundbild.neu(st)
		"auswahl": return Deckwahl.neu(st, l.angebot.tun, false)
		"schaerfen": return Deckwahl.neu(st, "schaerfen", true)
		"entfernen": return Deckwahl.neu(st, "entfernen", true)
		"schlussstein": return Wahlschirm.neu(st, {"titel": "Ein Schlussstein", "unter": "Er trägt diesen ganzen Abstieg. Du kannst nur einen mitnehmen.", "ort": "ort/rast", "dunkel": 0.55, "wahl": (l.angebot.wahl as Array).map(func(a: String) -> Dictionary: var s: Dictionary = Relikte.SCHLUSSSTEINE[a]; return {"id": a, "titel": s.name, "text": s.text, "farbe": Stil.ADER[s.ader], "bild": "relikt/ss_" + a, "fuss": Stil.ADERNAME[s.ader]})})
		"herzstueck": return Wahlschirm.neu(st, {"titel": "Herzstücke", "unter": "Was der Wächter bewacht hat. Jedes gibt viel und nimmt etwas. Du kannst sie auch liegen lassen.", "ort": "ort/wende", "dunkel": 0.55, "knopf": "Liegen lassen", "wahl": (l.angebot.wahl as Array).map(func(a: String) -> Dictionary: var s := Relikte.daten(a); return {"id": a, "titel": s.name, "text": s.text, "farbe": Color("ff9a6a"), "bild": "relikt/" + a})})
		"truhe":
			var r: String = l.angebot.relikt; var t: Array = Schirm.relikttext(r, l) if r != "" else ["Leer", "Hier war schon jemand. Vielleicht du."]
			return Wahlschirm.neu(st, {"titel": "Die Truhe", "unter": "Verschlossen war sie nicht. Nur gemieden.", "ort": "ort/rast", "dunkel": 0.5, "b": 360.0, "strahl": r != "", "laut": "truhe", "wahl": [{"id": "nimm", "titel": t[0], "text": t[1], "bild": "relikt/" + r if r != "" else "weg/truhe", "bildgroesse": 150.0, "schrift": 20, "fuss": "Mitnehmen" if r != "" else "Weiter"}]})
		"rast":
			var n := mini(l.rastheilung(), l.leben_max - l.leben); var sh := l.lauf_wert("schaerf_heil")
			var darf := l.kann_rasten(); var o := {"titel": Sprache.t("Nachtlager"), "unter": Sprache.t("Ein Strohsack, eine Decke und ein Feuer, das noch glimmt. Für ein paar Stunden ist der Berg still."), "ort": "ort/rast", "dunkel": 0.18, "h": 300.0, "wahl": [{"id": "raste", "titel": Sprache.t("Rasten"), "an": darf, "text": Sprache.t("Du kommst nicht zur Ruhe. Etwas, das du trägst, lässt dich nicht.") if not darf else Sprache.f("Du heilst %d Leben.\n%d von %d werden zu %d.", [n, l.leben, l.leben_max, l.leben + n]) if n > 0 else Sprache.t("Du bist unverletzt. Es riecht trotzdem nach Suppe."), "farbe": Color("ff9a6a"), "bild": "weg/fuellort"}, {"id": "schaerfe", "titel": Sprache.t("Schärfen"), "text": Sprache.t("Eine Karte deiner Wahl wird für diesen Abstieg besser.") + (Sprache.f("\nDazu heilst du %d Leben.", sh) if sh > 0 else ""), "farbe": Color("8fd0dc"), "bild": "relikt/schleifstein", "an": not l.waehlbar("schaerfen").is_empty()}]}
			if l.hat_kaue("fuellort_plus"):
				o.wahl.append({"id": "saeubere", "titel": "Säubern", "text": "Entferne eine Karte aus dem Deck. Geht einmal je Sohle.", "farbe": Color("c9a8f0"), "bild": "relikt/besen", "an": l.kann_saeubern()}); o.wahl.append({"id": "staehle", "titel": "Stählen", "text": Sprache.f("Im nächsten Kampf beginnst du mit 2 Wucht. Dazu heilst du %d Leben.", mini(5, l.leben_max - l.leben)), "farbe": Color("ffc860"), "bild": "zeichen/wucht"}); o["b"] = 272.0
			if l.kann_abschlagen() and l.stein <= 0 and l.abweichung > 0: o.wahl.append({"id": "abschlagen", "titel": "Nachmessen", "text": Sprache.f("Eine Abweichung weniger, %d bleiben.\nDas Soll schwankt weniger, Punktlandungen treffen dafür schwächer.", (l.abweichung - 1)), "farbe": Color("9fc4ff"), "bild": "ding/lot"}); o["b"] = 292.0 if o.wahl.size() < 4 else 272.0 if o.wahl.size() < 5 else 226.0
			elif l.kann_abschlagen() and not l.gefangen.is_empty(): var wer: Dictionary = l.gefangen[Schwarm.schwacher_fang(l.gefangen)]; o.wahl.append({"id": "abschlagen", "titel": "Freilassen", "text": Sprache.f("%s darf gehen, %d bleiben.\nJe Kampf %d Leben weniger Futter.", [Gegner.D[wer.id].name, l.gefangen.size() - 1, Schwarm.FUTTER]), "farbe": Color("e88a9c"), "bild": "ding/kaefig_auf"}); o["b"] = 292.0 if o.wahl.size() < 4 else 272.0 if o.wahl.size() < 5 else 226.0
			elif l.kann_abschlagen() and l.stein <= 0: o.wahl.append({"id": "abschlagen", "titel": "Ausheilen", "text": Sprache.f("Ein Brandmal weniger, %d bleiben.\nHöchstes Leben +%d.", [l.brand - 1, Glut.BRAND_LEBEN]), "farbe": Color("ffb48a"), "bild": "zeichen/brandmal"}); o["b"] = 292.0 if o.wahl.size() < 4 else 272.0 if o.wahl.size() < 5 else 226.0
			elif l.kann_abschlagen(): o.wahl.append({"id": "abschlagen", "titel": "Abschlagen", "text": Sprache.f("Ein Stein weniger im Arm, %d bleiben.\nAngriffe −1, Heilung +%d %%.", [l.stein - 1, Ader.STEIN_HEIL]), "farbe": Color("8fd0dc"), "bild": "ding/faust"}); o["b"] = 292.0 if o.wahl.size() < 4 else 272.0 if o.wahl.size() < 5 else 226.0
			if not darf: o["knopf"] = "Weitergehen"
			return Wahlschirm.neu(st, o)
		"wende": return Begegnung.neu(st)
		"verwerfung": return Wahlschirm.neu(st, {"titel": "Eine Verwerfung", "unter": "Das Gestein ist hier verrutscht. Such dir aus, womit du leben kannst.", "ort": "ort/wende", "dunkel": 0.5, "wahl": (l.angebot.wahl as Array).map(func(v: String) -> Dictionary: var d := Tiefe.verwerfung(v); return {"id": v, "titel": d.name, "text": d.text, "farbe": Color("ff8a6a"), "bild": Deutung.VERWERFUNG[v], "fuss": "bleibt bis zum Ende"})})
	push_error("Unbekannter Ort " + w); return Titelbild.neu(st)
func _bau_segen() -> Node2D:
	var l := st.lauf; var farben := {"sicher": Color("8fd0dc"), "deck": Stil.GOLD, "taktik": Color("a8e090"), "gier": Color("ff7a8a"), "warm": Color("ffb26a"), "herz": Color("ff9a6a")}; var fuss := {"sicher": "ohne Haken", "deck": "für dein Deck", "taktik": "für den Anfang", "gier": "gegen einen Preis", "warm": "weil es zuletzt so kurz war", "herz": "statt des Schlusssteins"}; var n: int = l.angebot.wahl.size()
	return Wahlschirm.neu(st, {"titel": "Odilies Segen", "unter": "„Nimm wenigstens etwas mit, Kind.“", "ort": "ort/kaue", "dunkel": 0.62, "b": 272.0 if n <= 4 else 226.0, "wahl": range(n).map(func(i: int) -> Dictionary: var q: Dictionary = l.angebot.wahl[i]; return {"id": "s%d" % i, "titel": q.name, "text": Sprache.t(Mass.sprich(q.text, l.held())) if q.art != "herz" else Sprache.t(Mass.sprich(Relikte.HERZ[q.tun[0][1]].text, l.held())) + Sprache.t(" Dafür gibt es auf der ersten Sohle keinen Schlussstein."), "farbe": farben[q.art], "bild": q.bild, "fuss": fuss[q.art]})})
func _bau_schrein() -> Node2D:
	var l := st.lauf; var a := l.angebot; var opfer: String = a.opfer; var fluch: Dictionary = Blatt.daten(a.fluch); var karte := {"id": a.karte, "plus": true}
	return Wahlschirm.neu(st, {"titel": "Schrein der Tiefe", "unter": "Jemand hat hier Kerzen hingestellt. Sie brennen nach unten.", "ort": "ort/wende", "dunkel": 0.5, "h": 370.0, "y": 200.0, "b": 310.0, "knopf": "Weitergehen", "wahl": [
		{"id": "verdoppeln", "titel": "Verdoppeln", "text": "Nimm eine Karte aus deinem Deck ein zweites Mal mit.", "farbe": Stil.GOLD, "bild": "weg/schrein"},
		{"id": "opfern", "titel": "Opfern", "text": Sprache.f("Gib „%s“ her und bekomme 2 andere Relikte.", Relikte.daten(opfer).name) if opfer != "" else "Du hast kein Relikt, das er haben will.", "farbe": Color("8fd0dc"), "bild": "relikt/" + opfer if opfer != "" else "weg/truhe", "an": opfer != ""},
		{"id": "fluch", "titel": "Auf dich nehmen", "text": Sprache.f("Du bekommst „%s“: %s\nDafür kommt der Fluch „%s“ ins Deck: %s", [Blatt.name(karte), Blatt.text(karte), fluch.name, Blatt.text({"id": a.fluch, "plus": false})]), "schrift": 16, "farbe": Color("c98aff"), "bild": "zeichen/fluch"}]})
## Was im laufenden Abstieg gerade gelungen ist, meldet sich oben rechts
func _melde() -> void:
	if st.lauf == null or st.lauf.phase == "ende": return
	for q: Array in st.fort.pruefe_live(st.lauf, kampf if st.lauf.phase == "kampf" and not st.kampf.is_empty() else null):
		match q[0]:
			"faehrte": meldungen.zeige("weg/faehrten", Sprache.f("Fährte: %s", Faehrten.D[q[1]].name), Fortschritt.lohn(q[1]))
			"patina": meldungen.zeige("relikt/" + q[1], Sprache.f("%s reift", Relikte.D[q[1]].name), Sprache.t("Eine neue Stufe Patina, ab dem nächsten Abstieg."), Color("ffbe7a"))
			"praegung": meldungen.zeige("ding/kosten", Sprache.f("Prägung: %s", Blatt.D[q[1]].name), "Ab dem nächsten Abstieg kannst du sie einsetzen.", Color("9fd6e0"))
func _kampftempo() -> float: return tempo * [1.0, 1.8, 3.2][clampi(int(st.opt.schnell), 0, 2)]
func _bau_kampf() -> Kampfbild:
	var l := st.lauf; kampf = Kampf.laden(st.kampf) if not st.kampf.is_empty() else l.beginne_kampf(); if st.kampf.is_empty(): st.kampf = kampf.sichern(); st.sichere()
	var b := Kampfbild.neu(kampf, {"sohle": l.sohle, "etage": l.etage + 1, "ort": "Wächter" if l.etage >= Weg.ETAGEN else Sprache.f("Etage %d", (l.etage + 1)), "lohn": l.lohn, "plaetze": l.guertel(), "relikte": l.relikte, "schluss": l.schluss, "steine": l.steine(), "verwerfungen": l.verwerfungen, "patina": l.ausbau.get("patina", {}), "bild": "ort/" + (_waechterort(l.zone) if l.etage >= Weg.ETAGEN else l.zone), "lehre": st.fort.wert("runs") == 0 and l.kaempfe == 0})
	b.tempo = _kampftempo(); b.ruettel = st.opt.ruettel; b.buehne = st.opt.buehne; b.vogel_direkt = st.opt.vogel_direkt; b.vogel_kette = st.opt.vogel_kette; b.menue.connect(oeffne_menue); b.stand.connect(func() -> void: st.kampf = kampf.sichern(); _melde(); st.sichere()); return b

# --- Was nach einem Bildschirm geschieht ---
func _fertig(was: Variant) -> void:
	if wechselt: return
	# Das alte Bild steht still und malt zu Ende, bevor sich der Stand darunter aendert
	wechselt = true; schirm.process_mode = PROCESS_MODE_DISABLED; await get_tree().process_frame; wechselt = false; var l := st.lauf
	match wo:
		"titel":
			if was == "beenden": st.sichere(); get_tree().quit()
			elif was == "weiter": weiter()
			else: _woher = "titel"; _kaue_ort = ""; geh(was)
		"neuigkeiten": geh("titel")
		"kaue":
			if was != "abstieg": _kaue_ort = was; geh(was)
			elif st.lauf != null: weiter()
			else: _woher = "kaue"; _kaue_ort = "abstieg"; geh("wahl")
		"abstieg":
			if was is String: geh("wahl")
			else: beginne(was)
		"wahl":
			if was is String: geh(_woher)
			elif was.has("held"): st.fort.held = was.held; st.sichere(); geh("abstieg")
			else: beginne(was)
		"abschluss": _woher = "kaue"; _kaue_ort = ""; geh(was)
		"ergebnis": weiter()
		"segen": _zeige_ergebnis("Odilies Segen", l.nimm_segen(int(was.substr(1))), "zeichen/fluch" if l.deck.any(func(k: Dictionary) -> bool: return Blatt.fluch(k.id)) else "weg/truhe")
		"schrein": Klang.spiele("fluch" if was == "fluch" else "ja"); _zeige_ergebnis("Der Schrein", l.nimm_schrein("" if was == "nein" else was), "weg/schrein")
		"geaeder", "sammlung", "faehrten", "buch": geh("kaue")
		"weg":
				l.gehe(was); if l.knoten().dunkel: Klang.spiele("licht_aus")
				if ORTSLAUT.has(l.phase): Klang.spiele(ORTSLAUT[l.phase])
				weiter()
		"kampf": l.beende_kampf(was); st.kampf = {}; weiter()
		"beute": l.nimm_beute(was); weiter()
		"schlussstein": Klang.spiele("schlussstein"); l.nimm_schlussstein(was); weiter()
		"truhe": l.nimm_truhe(); weiter()
		"rast":
			if was == "raste": Klang.spiele("heilen"); l.raste(); weiter()
			elif was == "saeubere": Klang.spiele("besen"); l.saeubere(); weiter()
			elif was == "staehle": Klang.spiele("amboss"); l.staehle(); weiter()
			elif was == "abschlagen": Klang.spiele("fang" if l.gefangen.is_empty() else "gitter"); l.schlage_ab(); weiter()
			elif was == "nein": l.geh_weiter(); weiter()
			else: geh("schaerfen")
		"schaerfen":
			if was >= 0: l.schaerfe(was)
			weiter()
		"handel":
			if was == "entfernen": geh("entfernen")
			else: l.verlasse(); weiter()
		"entfernen":
			if was >= 0: Klang.spiele("besen"); l.entferne(was)
			weiter()
		"fund": weiter()
		"auswahl": l.waehle_karte(was); weiter()
		"wende":
			if was == "auf": Klang.spiele("korb_auf"); l.fahre_auf()
			else:
				Klang.spiele("korb_ab"); if was != "tiefer": Klang.spiele("herzschlag")
				l.tiefer("" if was == "tiefer" else was); if l.sohle > st.fort.wert("sohle_hoch"): meldungen.zeige("weg/abstieg", Sprache.f("Neuer Rekord: Sohle %d", l.sohle), "So tief warst du noch nie.", Color("ffd25a"), "sieg")
			weiter()
		"herzstueck":
			if was != "nein": Klang.spiele("herzschlag")
			l.nimm_herzstueck("" if was == "nein" else was); weiter()
		"verwerfung": Klang.spiele("verwerfung"); l.nimm_verwerfung(was); weiter()
## w = was am Schacht gewaehlt wurde: {aspekt, tiefendruck, saat, tag, mods, probe}. Der Tages-Abstieg beginnt ohne eigenen Ausbau, damit fuer alle dasselbe gilt.
func beginne(w := {}) -> void:
	if st.lauf == null:
		var le := st.fort.letzter; var tag := int(w.get("tag", 0)); var start := {"aspekt": w.get("aspekt", "hauerin"), "tiefendruck": int(w.get("tiefendruck", 0)), "tag": tag, "mods": w.get("mods", []), "probe": w.get("probe", false), "segen": true, "warm": tag == 0 and le.get("ausgang", "") == "gefallen" and le.get("gegner", "") != "" and int(le.sohle) == 1 and int(le.etage) < 6}
		var sa := int(w.get("saat", 0)); st.lauf = Lauf.neu(sa if sa > 0 else saat if saat else randi(), {} if tag > 0 else _ausbau(Helden.von(start.aspekt), start.probe), start); st.kampf = {}; Klang.spiele("korb_ab", 1.0, -6.0); Klang.spiele("klopfzeichen", 0.92, -4.0)
	weiter()
## Geaeder und Praegungen gelten je Figur. Wer in der Probeschicht jemanden ausprobiert, der noch nicht frei ist, bleibt sonst bei der alten Figur
func _ausbau(h: String, probe: bool) -> Dictionary:
	var vor := st.fort.held; st.fort.held = h; var a := st.fort.ausbau(); if probe: st.fort.held = vor
	return a
func _zeige_ergebnis(titel: String, text: String, bild: String) -> void:
	st.sichere(); if text.strip_edges() == "": weiter()
	else: _ergebnis = [titel, text.strip_edges(), bild]; geh("ergebnis")
## Zum Bildschirm, der zur Phase des Abstiegs passt. Ein beendeter Abstieg wird genau einmal verbucht.
func weiter() -> void:
	if st.lauf.phase == "ende": _ende_lauf = st.lauf; _ende_neu = st.fort.verbuche(st.lauf); st.lauf = null; st.kampf = {}; st.sichere(); geh("abschluss"); return
	_melde(); st.sichere(); geh(st.lauf.phase)
