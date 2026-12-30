class_name Neuigkeitenbild
extends Schirm
## Was sich geaendert hat (CHANGELOG.md) und das Update. Rechts blaettern: L1/R1, rechter Stick, Mausrad oder Ziehen.
const FELD := Rect2(500, 112, 0, 620)
var _hinweis := ""
var _blatt := RichTextLabel.new()
var _stand := "-"
var _lage := -1                       # zuletzt gezeigter Zustand des Updates
static func neu(st_: Stand, hinweis := "") -> Neuigkeitenbild: var n := Neuigkeitenbild.new(); n.st = st_; n._hinweis = hinweis; return n
static func aufschrift() -> String: return Sprache.f("Update auf %s", Update.neu.version) if Update.zustand == Update.NEUES else "Neuigkeiten"
static func _datei(s: String) -> String: return FileAccess.get_file_as_string("res://CHANGELOG%s.md" % s).replace("\r", "")
## In der Sprache des Spiels. Deutsch und Englisch sind vollstaendig, die anderen beginnen mit 1.4.0, darunter steht der Rest auf Englisch
static func chronik() -> String:
	if not Sprache.fremd(): return _datei("")
	var o := _datei("." + Sprache.jetzt); if o == "" or Sprache.jetzt == "en": return o if o != "" else _datei(".en")
	for t: String in _datei(".en").split("\n## ").slice(1): if not ("\n## " + t.get_slice(" ", 0) + " ") in o: o = o.strip_edges(false, true) + "\n\n## " + t
	return o
## Jede Version teilt sich in diese Gruppen. In CHANGELOG.md steht der Name allein und fett in einer Zeile, so sieht es auch auf GitHub und in aelteren Fassungen des Spiels ordentlich aus
const GRUPPEN := {"Neu": "f2b84b", "Verbessert": "9ed16a", "Angepasst": "6fc3d8", "Behoben": "ff8a6a"}
## In den uebersetzten Dateien stehen die Gruppen auf Englisch, gezeigt werden sie in der Sprache des Spiels
const ANDERS := {"New": "Neu", "Improved": "Verbessert", "Changed": "Angepasst", "Fixed": "Behoben"}
const ZAHL := {"Neu": "%d neu", "Verbessert": "%d verbessert", "Angepasst": "%d angepasst", "Behoben": "%d behoben"}
static func gruppe(l: String) -> String:
	var s := l.strip_edges(); if s.length() < 5 or not s.begins_with("**") or not s.ends_with("**"): return ""
	s = s.substr(2, s.length() - 4); s = ANDERS.get(s, s); return s if GRUPPEN.has(s) else ""
## Gruppe -> Zahl der Punkte in einem Abschnitt, "" = ohne Gruppe
static func zaehle(abschnitt: String) -> Dictionary:
	var o := {}; var g := ""
	for l: String in abschnitt.split("\n"):
		if gruppe(l) != "": g = gruppe(l)
		elif l.begins_with("- "): o[g] = int(o.get(g, 0)) + 1
	return o
## Aus der Textdatei wird Schrift: Ueberschriften in Frakturgold mit einer Zeile, was drinsteckt, Gruppen als farbige Schilder, Hervorhebungen fett
static func gestalte(s: String) -> String:
	var z := PackedStringArray(); var fett := RegEx.create_from_string("\\*\\*(.+?)\\*\\*"); var farbe := "f3e9d2"; var teile := s.replace("\r", "").replace("[", "[lb]").split("\n"); var i := -1
	for l: String in teile:
		i += 1; var g := gruppe(l)
		if g != "": farbe = GRUPPEN[g]; z.append("[font_size=19][bgcolor=#%s][color=#0d161d][b]  %s  [/b][/color][/bgcolor][/font_size]" % [farbe, Sprache.t(g)]); continue
		l = fett.sub(l, "[b][color=#ffd98a]$1[/color][/b]", true)
		if l.begins_with("# "): continue
		if l.begins_with("## "):
			farbe = "f3e9d2"; z.append("[i][font_size=34][color=#f2b84b]%s[/color][/font_size][/i]" % l.substr(3)); var bis := i + 1
			while bis < teile.size() and not teile[bis].begins_with("## "): bis += 1
			var n := zaehle("\n".join(teile.slice(i, bis))); var kurz := GRUPPEN.keys().filter(func(q: String) -> bool: return n.has(q)).map(func(q: String) -> String: return "[color=#%s]%s[/color]" % [GRUPPEN[q], Sprache.f(ZAHL[q], n[q])])
			if not kurz.is_empty(): z.append("[font_size=18]%s[/font_size]" % "  ·  ".join(kurz))
		elif l.begins_with("- "): z.append("[indent][color=#%s]•[/color] %s[/indent]" % [farbe, l.substr(2)])
		else: z.append(l)
	return _trenne("\n".join(z).strip_edges())
## Chinesisch: erlaubte Trennstellen zwischen den Auszeichnungen setzen
static func _trenne(s: String) -> String:
	if Sprache.jetzt != "zh": return s
	var o := ""; var i := 0
	for m: RegExMatch in RegEx.create_from_string("\\[[^\\]]*\\]").search_all(s): o += Sprache.umbruch(s.substr(i, m.get_start() - i)) + m.get_string(); i = m.get_end()
	return o + Sprache.umbruch(s.substr(i))
func _ready() -> void:
	grund("ort/wende", 0.62); super(); _lege_blatt()
func _lege_blatt() -> void:
	_blatt.bbcode_enabled = true; _blatt.focus_mode = Control.FOCUS_NONE; _blatt.mouse_filter = Control.MOUSE_FILTER_PASS; _blatt.z_index = 61; _blatt.add_theme_constant_override("line_separation", 4); _blatt.add_theme_color_override("default_color", Stil.BEIN)
	for q: Array in [["normal_font", "text"], ["bold_font", "fett"], ["italics_font", "titel"]]: _blatt.add_theme_font_override(q[0], Stil.schrift(q[1]))
	for n: String in ["normal", "bold", "italics"]: _blatt.add_theme_font_size_override(n + "_font_size", 21)
	add_child(_blatt); _richte_ein(); if st.opt.gesehen != Update.version(): st.opt.gesehen = Update.version(); st.sichere()
func _tafel() -> Rect2: return Rect2(470, ob + 100, re - 40 - 470, 650 - ob)
func _richte_ein() -> void: super(); var r := _tafel().grow_individual(-28, -20, -16, -20); _blatt.position = r.position; _blatt.size = r.size
func _baue() -> void:
	var u := Update; var l := []
	if u.zustand == u.ENTPACKT: feld("warten", Rect2(li + 50, 380, 350, 58), func() -> void: pass, false, {"text": "Gleich fertig …"}); return
	if u.zustand == u.LAEDT: l.append(["abbrechen", "Abbrechen", func() -> void: u.brich_ab()])
	elif not u.neu.is_empty(): l.append(["laden", "Jetzt aktualisieren", func() -> void: st.sichere(); u.lade()])
	elif u.moeglich(): l.append(["suchen", "Nach Updates suchen", func() -> void: _hinweis = ""; u.suche()])
	if u.moeglich(): l.append(["auto", Sprache.t("Beim Start suchen: an" if st.opt.suchen else "Beim Start suchen: aus"), func() -> void: st.opt.suchen = not st.opt.suchen; st.sichere(); baue()])
	if u.zustand == u.FEHLER: l.append(["seite", "Downloadseite öffnen", func() -> void: OS.shell_open(u.SEITE)])
	l.append(["zurueck", "Zurück", ende])
	for i in l.size(): feld(l[i][0], Rect2(li + 50, 380 + i * 70, 350, 58), l[i][2], true, {"text": l[i][1]})
func _zurueck() -> void: if Update.zustand != Update.ENTPACKT: ende()
func _hinweise() -> Array: return ([["nein", "Zurück"]] if Update.zustand != Update.ENTPACKT else []) + [["zieh", ""], ["ablage", "Blättern"], ["ja", "Wählen"]]
func _takt(d: float) -> void:
	if Update.zustand != _lage: _lage = Update.zustand; baue()
	var s: String = Update.neu.get("version", ""); if s != _stand: _stand = s; _blatt.text = gestalte((Update.notizen(Update.neu.text) + "\n\n" if not Update.neu.is_empty() else "") + chronik())
	var bar := _blatt.get_v_scroll_bar(); var y := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y); if absf(y) > 0.2: bar.value += y * 900.0 * d
	for q: Array in [["zieh", -1.0], ["ablage", 1.0]]: if Eingabe.gedrueckt(q[0]): bar.value += q[1] * _blatt.size.y * 0.8; Klang.spiele("seite")
func _input(e: InputEvent) -> void: if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and _tafel().has_point(Eingabe.maus_in(self)): _blatt.get_v_scroll_bar().value -= e.relative.y
func _male(ci: CanvasItem) -> void:
	var u := Update; Stil.zeile(ci, Vector2(li + 50, 150), "Neuigkeiten", 58, Stil.GOLD, "titel", -1, 12); Stil.zeile(ci, Vector2(li + 52, 190), Sprache.f("Installiert: Version %s", u.version()), 21, Stil.BEIN, "text", -1, 5); Stil.tafel(ci, _tafel())
	var mb: float = u.neu.get("groesse", 0) / 1048576.0; var s := _hinweis; var f := Stil.MATT if _hinweis == "" else Stil.GRUEN
	match u.zustand:
		u.RUHE: if s == "" and not u.moeglich(): s = "Updates gibt es nur im fertigen Spielpaket."
		u.SUCHT: s = "Suche nach Updates …"
		u.AKTUELL: if s == "": s = "Das ist die neueste Version."
		u.NEUES: s = Sprache.f("Version %s ist da (%d MB). Das Spiel startet danach neu, dein Spielstand bleibt erhalten.", [u.neu.version, ceili(mb)]); f = Stil.GRUEN
		u.LAEDT: s = Sprache.f("Lade Version %s: %d von %d MB", [u.neu.version, int(u.anteil() * mb), ceili(mb)]); f = Stil.GRUEN
		u.ENTPACKT: s = "Prüfe und entpacke. Gleich startet das Spiel neu, das Bild wird kurz schwarz."; f = Stil.GRUEN
		u.FEHLER: s = u.meldung; f = Stil.ROT
	if s != "": Stil.satz(ci, Rect2(li + 52, 214, 370, 0), s, 20, f)
	if u.zustand == u.LAEDT: ci.draw_rect(Rect2(li + 52, 330, 346, 12), Color(0.1, 0.14, 0.17)); ci.draw_rect(Rect2(li + 52, 330, 346 * u.anteil(), 12), Stil.GOLD)
	for q in felder: knopf(ci, q, q.text, 23)
