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
const VERWERFUNGSBILD := {"harter_berg": "zeichen/panzer", "wilder_berg": "zeichen/wucht", "schwere_brocken": "weg/brocken", "matte_wetter": "zeichen/nagen", "unruhiger_berg": "zeichen/takt", "loser_schutt": "zeichen/schutt", "giftige_wetter": "zeichen/zehrung", "kalte_sohle": "zeichen/frost", "rostige_nieten": "zeichen/rost", "enge_taschen": "ding/tasche",
	"knappes_oel": "ding/lampe_aus", "alte_rechnung": "weg/troedler", "magerer_lohn": "ding/lohn", "truebes_licht": "weg/dunkel", "undichter_guertel": "trank/scherben"}
const MUSIK := {"titel": "kaue", "neuigkeiten": "kaue", "kaue": "kaue", "geaeder": "kaue", "sammlung": "kaue", "faehrten": "kaue", "buch": "kaue", "abschluss": "kaue"}

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); if "--installiere" in a: return       # dieser Prozess tauscht nur die Dateien aus (kern/update.gd)
	st = Stand.lade(); if "--pruefe" in a: _pruefe(); return
	var cl := CanvasLayer.new(); cl.layer = 50; _schleier.color = Color("05080c"); _schleier.set_anchors_preset(Control.PRESET_FULL_RECT); _schleier.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(_schleier); add_child(cl)
	st.menue.connect(oeffne_menue); Menuebild.wende_an(st); get_tree().auto_accept_quit = true
	if "--aktualisiert" in a: _meldung = "Das Update ist fertig. Du spielst jetzt Version %s." % Update.version()
	elif "--update-fehler" in a: _meldung = "Das Update hat nicht geklappt, die bisherige Version ist unverändert. Läuft Nethermost vielleicht noch ein zweites Mal?"
	elif st.opt.suchen: Update.suche()
	geh("titel" if _meldung == "" else "neuigkeiten")
## Selbstprobe eines Pakets: jedes Bild und jede Schrift muss da sein, dann Ende
func _pruefe() -> void:
	var fehlt := []; for id: String in Blatt.D: if Stil.bild("karte/" + id) == null: fehlt.append("karte/" + id)
	for id: String in Relikte.D.keys() + Relikte.HERZ.keys() + Relikte.SCHLUSSSTEINE.keys().map(func(a: String) -> String: return "ss_" + a): if Stil.bild("relikt/" + id) == null: fehlt.append("relikt/" + id)
	for id: String in Traenke.D.keys() + ["leer", "trank", "scherben"]: if Stil.bild("trank/" + id) == null: fehlt.append("trank/" + id)
	for id: String in Gegner.D: if not Figur.D.has(id): fehlt.append("Figur.D " + id)
	for b: String in VERWERFUNGSBILD.values() + Deutung.ABSICHT.values().map(func(q: Array) -> String: return "zeichen/" + q[0]) + Deutung.EIGEN.values().map(func(q: Array) -> String: return "zeichen/" + q[0]) + Deutung.ZUSTAND.keys().map(func(q: String) -> String: return Deutung.zeichen(q)): if Stil.bild(b) == null: fehlt.append(b)
	for v: String in Tiefe.VERWERFUNGEN: if not VERWERFUNGSBILD.has(v): fehlt.append("Verwerfung " + v)
	for id: String in Funde.D: if Stil.bild("fund/" + id) == null: fehlt.append("fund/" + id)
	for id: String in Figur.D: if Stil.bild("figur/" + id) == null: fehlt.append("figur/" + id)
	for id: String in ["plan", "kaue", "troedler", "rast", "geaeder", "buch", "wende"] + Zonen.LISTE + Zonen.LISTE.map(func(q: String) -> String: return _waechterort(q)): if Stil.bild("ort/" + id) == null: fehlt.append("ort/" + id)
	fehlt.append_array(Klang.fehlt()); print("START %s %s %s" % ["ok" if fehlt.is_empty() else "FEHLT " + ", ".join(fehlt), ProjectSettings.get_setting("application/config/version"), Engine.get_architecture_name()]); get_tree().quit(0 if fehlt.is_empty() else 1)
func _process(_d: float) -> void: if menue == null and not wechselt and wo != "" and Eingabe.gedrueckt("menue"): oeffne_menue()
func _notification(w: int) -> void: if w == NOTIFICATION_WM_CLOSE_REQUEST and st: st.sichere()

# --- Wechsel ---
func geh(w: String) -> void:
	if wechselt: return
	wechselt = true; if schirm: schirm.process_mode = PROCESS_MODE_DISABLED; await _blende(1.0, 0.16); schirm.queue_free(); schirm = null
	wo = w; schirm = _bau(w); if not schirm is Kampfbild: schirm.tempo = tempo
	add_child(schirm); schirm.fertig.connect(_fertig, CONNECT_DEFERRED); Klang.musik(_stueck(w))
	await get_tree().process_frame; wechselt = false; _blende(0.0, 0.24)
## Jedes Gebiet hat eine Musik fuer unterwegs und eine fuer Kaempfe, Brocken und Waechter teilen sich eine
func _stueck(w: String) -> String:
	if MUSIK.has(w) or st.lauf == null: return MUSIK.get(w, "kaue")
	var z := st.lauf.zone; if w == "kampf": return "waechter" if st.lauf.kampfart() != "kampf" else "kampf" if z == Zonen.LISTE[0] else "kampf_" + z
	return "abstieg" if z == Zonen.LISTE[0] else z
static func _waechterort(zone: String) -> String: return "waechter" if zone == Zonen.LISTE[0] else zone + "_waechter"
func _blende(a: float, t: float) -> void:
	if tempo >= 30.0: _schleier.color.a = a; return
	var w := create_tween(); w.tween_property(_schleier, "color:a", a, t); await w.finished
func oeffne_menue() -> void:
	if menue != null or wechselt: return
	menue = Menuebild.neu(st, not wo in ["titel", "neuigkeiten"] and st.lauf != null); menue.z_index = 1000; menue.top_level = true; add_child(menue); get_tree().paused = true; menue.fertig.connect(_menue_zu, CONNECT_DEFERRED)
func _menue_zu(was: Variant) -> void:
	menue.queue_free(); menue = null; get_tree().paused = false; if schirm is Kampfbild: schirm.tempo = _kampftempo(); schirm.ruettel = st.opt.ruettel
	match was:
		"titel": st.sichere(); geh("titel")
		"aufgeben": st.lauf.gib_auf(); st.kampf = {}; weiter()

# --- Bildschirme bauen ---
func _bau(w: String) -> Node2D:
	var l := st.lauf
	match w:
		"titel": return Titelbild.neu(st)
		"neuigkeiten": var n := Neuigkeitenbild.neu(st, _meldung); _meldung = ""; return n
		"kaue": return Kauenbild.neu(st)
		"geaeder": return Geaederbild.neu(st)
		"sammlung": return Sammlungsbild.neu(st)
		"faehrten": return Brettbild.neu(st)
		"buch": return Buchbild.neu(st)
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
			return Wahlschirm.neu(st, {"titel": "Die Truhe", "unter": "Verschlossen war sie nicht. Nur gemieden.", "ort": "ort/rast", "dunkel": 0.5, "b": 360.0, "wahl": [{"id": "nimm", "titel": t[0], "text": t[1], "bild": "relikt/" + r if r != "" else "weg/truhe", "bildgroesse": 150.0, "schrift": 20, "fuss": "Mitnehmen" if r != "" else "Weiter"}]})
		"rast":
			var n := mini(l.rastwert(), l.leben_max - l.leben); var sh := l.lauf_wert("schaerf_heil")
			var darf := l.kann_rasten(); var o := {"titel": "Füllort", "unter": "Hier hält der Förderkorb seit Jahren nicht mehr. Das Feuer brennt trotzdem.", "ort": "ort/rast", "dunkel": 0.18, "h": 300.0, "wahl": [{"id": "raste", "titel": "Rasten", "an": darf, "text": "Du kommst nicht zur Ruhe. Etwas, das du trägst, lässt dich nicht." if not darf else "Du heilst %d Leben.\n%d von %d werden zu %d." % [n, l.leben, l.leben_max, l.leben + n] if n > 0 else "Du bist unverletzt. Es riecht trotzdem nach Suppe.", "farbe": Color("ff9a6a"), "bild": "weg/fuellort"}, {"id": "schaerfe", "titel": "Schärfen", "text": "Eine Karte deiner Wahl wird für diesen Abstieg besser." + ("\nDazu heilst du %d Leben." % sh if sh > 0 else ""), "farbe": Color("8fd0dc"), "bild": "relikt/wetzstein" if Stil.gibt("relikt/wetzstein") else "zeichen/wucht", "an": not l.waehlbar("schaerfen").is_empty()}]}
			if not darf: o["knopf"] = "Weitergehen"
			return Wahlschirm.neu(st, o)
		"wende":
			var s := l.sohle; var wohin := "Wohin der Berg dich diesmal führt, weiß niemand."; if s < Zonen.LISTE.size(): var q: String = Zonen.LISTE[s]; wohin = "Darunter: %s." % Zonen.D[q].name if st.fort.wert("ort_" + q) > 0 else "Was dort liegt, steht auf keinem Plan."
			return Wahlschirm.neu(st, {"titel": "Der Schacht", "unter": "Der Wächter von Sohle %d ist still. Der Korb fährt nur nach oben." % s, "ort": "ort/wende", "dunkel": 0.12, "b": 350.0, "h": 400.0, "wahl": [{"id": "auf", "titel": "Auffahren", "text": "Der Abstieg endet hier, bei Tageslicht.\nDu nimmst alle %d Erz mit nach oben." % l.erz, "farbe": Color("ffd08a"), "bild": "weg/abstieg"}, {"id": "tiefer", "titel": "Tiefer", "text": "Sohle %d: Gegner haben %d %% mehr Leben und machen %d %% mehr Schaden, das Erz wird mehr. Die Hälfte deiner Wunden heilt, dafür kommt eine Verwerfung dazu. Fällst du, bleiben dir 60 %% vom Erz.\n%s" % [s + 1, roundi((Tiefe.leben(s + 1) / Tiefe.leben(s) - 1.0) * 100), roundi((Tiefe.schaden(s + 1) / Tiefe.schaden(s) - 1.0) * 100), wohin], "farbe": Color("ff7a8a"), "bild": "weg/waechter", "schrift": 17}]})
		"verwerfung": return Wahlschirm.neu(st, {"titel": "Eine Verwerfung", "unter": "Das Gestein ist hier verrutscht. Such dir aus, womit du leben kannst.", "ort": "ort/wende", "dunkel": 0.5, "wahl": (l.angebot.wahl as Array).map(func(v: String) -> Dictionary: var d: Dictionary = Tiefe.VERWERFUNGEN[v]; return {"id": v, "titel": d.name, "text": d.text, "farbe": Color("ff8a6a"), "bild": VERWERFUNGSBILD[v], "fuss": "bleibt bis zum Ende"})})
	push_error("Unbekannter Ort " + w); return Titelbild.neu(st)
func _kampftempo() -> float: return tempo * (1.7 if st.opt.schnell else 1.0)
func _bau_kampf() -> Kampfbild:
	var l := st.lauf; kampf = Kampf.laden(st.kampf) if not st.kampf.is_empty() else l.beginne_kampf(); if st.kampf.is_empty(): st.kampf = kampf.sichern(); st.sichere()
	var b := Kampfbild.neu(kampf, {"sohle": l.sohle, "etage": l.etage + 1, "ort": "Wächter" if l.etage >= Weg.ETAGEN else "Etage %d" % (l.etage + 1), "lohn": l.lohn, "plaetze": l.guertel(), "relikte": l.relikte, "schluss": l.schluss, "patina": l.ausbau.get("patina", {}), "bild": "ort/" + (_waechterort(l.zone) if l.etage >= Weg.ETAGEN else l.zone), "lehre": st.fort.wert("runs") == 0 and l.kaempfe == 0})
	b.tempo = _kampftempo(); b.ruettel = st.opt.ruettel; b.menue.connect(oeffne_menue); b.stand.connect(func() -> void: st.kampf = kampf.sichern(); st.sichere()); return b

# --- Was nach einem Bildschirm geschieht ---
func _fertig(was: Variant) -> void:
	if wechselt: return
	# Das alte Bild steht still und malt zu Ende, bevor sich der Stand darunter aendert
	wechselt = true; schirm.process_mode = PROCESS_MODE_DISABLED; await get_tree().process_frame; wechselt = false; var l := st.lauf
	match wo:
		"titel":
			if was == "beenden": st.sichere(); get_tree().quit()
			elif was == "weiter": weiter()
			else: geh(was)
		"neuigkeiten": geh("titel")
		"kaue":
			if was != "abstieg": geh(was)
			else: beginne()
		"geaeder", "sammlung", "faehrten", "buch", "abschluss": geh("kaue")
		"weg": l.gehe(was); weiter()
		"kampf": l.beende_kampf(was); st.kampf = {}; weiter()
		"beute": l.nimm_beute(was); weiter()
		"schlussstein": l.nimm_schlussstein(was); weiter()
		"truhe": l.nimm_truhe(); weiter()
		"rast":
			if was == "raste": Klang.spiele("heilen"); l.raste(); weiter()
			elif was == "nein": l.geh_weiter(); weiter()
			else: geh("schaerfen")
		"schaerfen":
			if was >= 0: l.schaerfe(was)
			weiter()
		"handel":
			if was == "entfernen": geh("entfernen")
			else: l.verlasse(); weiter()
		"entfernen":
			if was >= 0: l.entferne(was)
			weiter()
		"fund": weiter()
		"auswahl": l.waehle_karte(was); weiter()
		"wende":
			if was == "auf": l.fahre_auf()
			else: l.tiefer()
			weiter()
		"herzstueck": l.nimm_herzstueck("" if was == "nein" else was); weiter()
		"verwerfung": l.nimm_verwerfung(was); weiter()
func beginne() -> void:
	if st.lauf == null: st.lauf = Lauf.neu(saat if saat else randi(), st.fort.ausbau()); st.kampf = {}
	weiter()
## Zum Bildschirm, der zur Phase des Abstiegs passt. Ein beendeter Abstieg wird genau einmal verbucht.
func weiter() -> void:
	if st.lauf.phase == "ende": _ende_lauf = st.lauf; _ende_neu = st.fort.verbuche(st.lauf); st.lauf = null; st.kampf = {}; st.sichere(); geh("abschluss"); return
	st.sichere(); geh(st.lauf.phase)
