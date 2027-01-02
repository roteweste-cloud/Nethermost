class_name Menuebild
extends Schirm
## Pausenmenue und Einstellungen. Liegt ueber allem und haelt das Spiel an.
const STUFEN := ["sprache", "musik", "klang", "schnell", "vollbild", "bilder", "ruettel", "buehne", "hand", "erklaeren", "vogel_direkt", "vogel_kette"]      # diese lassen sich seitlich verstellen
var im_lauf := false
var _frage := false                  # fragt gerade, ob wirklich aller Fortschritt weg soll
var _sicher := ""                    # dieser Punkt wartet auf den zweiten Druck
static func neu(st_: Stand, im_lauf_: bool) -> Menuebild: var m := Menuebild.new(); m.st = st_; m.im_lauf = im_lauf_; return m
func _ready() -> void: process_mode = PROCESS_MODE_ALWAYS; schleier(_hinten, 0.42); super()
func _baue() -> void:
	if _frage: feld("behalten", Rect2(390, 520, 500, 60), _frag.bind(false), true, {"text": "Nein, alles behalten"}); feld("loeschen", Rect2(390, 600, 500, 60), ende.bind("zurueckgesetzt"), true, {"text": "Ja, alles löschen"}); return
	var l := [["weiter", "Weiterspielen" if im_lauf else "Zurück"], ["musik", "Musik"], ["klang", "Geräusche"], ["schnell", "Kampftempo"], ["ruettel", "Bildwackeln"], ["buehne", "Bühnenlicht"], ["erklaeren", "Karten erklären"], ["vogel_direkt", "Vögel direkt"], ["vogel_kette", "Kettenflug"], ["bilder", "Bilder je Sekunde"], ["vollbild", "Vollbild"]]
	if not im_lauf: l.insert(1, ["sprache", "Sprache"]); l.append_array([["hand", "Schichtbuch"], ["zuruecksetzen", "Fortschritt zurücksetzen …"]])
	if im_lauf: l.append_array([["titel", "Speichern und zum Titel"], ["neustart", "Neu beginnen" if _sicher != "neustart" else "Diesen Abstieg aufgeben? Noch einmal drücken"], ["aufgeben", "Abstieg aufgeben" if _sicher != "aufgeben" else "Wirklich aufgeben? Noch einmal drücken"]])
	var y0 := 162.0 if l.size() > 11 else 190.0; var h := minf(56.0, (774.0 - y0) / l.size()); for i in l.size(): feld(l[i][0], Rect2(390, y0 + i * h, 500, h - 6), _tu.bind(l[i][0], 1), true, {"text": l[i][1]})
func _frag(an: bool) -> void: _frage = an; Klang.spiele("tick"); baue(); waehle("behalten" if an else "zuruecksetzen"); zeit = 0.0
func _tu(id: String, v: int) -> void:
	var o := st.opt
	match id:
		"weiter": ende("weiter"); return
		"musik", "klang": o[id] = (o[id] + 10) % 110 if v == 1 and not _seitlich else clampi(o[id] + v * 10, 0, 100)
		"vollbild", "ruettel", "buehne", "hand", "erklaeren", "vogel_direkt", "vogel_kette": o[id] = not o[id]
		"sprache": var alle := Sprache.LISTE.keys(); o.sprache = alle[posmod(alle.find(Sprache.jetzt) + v, alle.size())]
		"schnell": o.schnell = posmod(int(o.schnell) + v, 3)
		"bilder": o[id] = 40 if o[id] == 60 else 60
		"titel": ende("titel"); return
		"zuruecksetzen": _frag(true); return
		"aufgeben", "neustart":
			if _sicher == id: ende(id)
			else: _sicher = id; baue()
			return
	st.opt = o; wende_an(st); Klang.spiele("tick"); st.sichere()
var _seitlich := false
func _richtung(v: Vector2) -> void:
	if v.x != 0.0 and gewaehlt() in STUFEN: _seitlich = true; _tu(gewaehlt(), int(v.x)); _seitlich = false
	else: super(v); if _sicher != "" and gewaehlt() != _sicher: _sicher = ""; baue()
static func wende_an(s: Stand) -> void:
	Erklaerung.an = bool(s.opt.erklaeren); Klang.stelle(s.opt); Engine.max_fps = s.opt.bilder; if DisplayServer.get_name() == "headless": return      # Tests laufen auf Deutsch, ausser mit sprache=en
	Sprache.stelle(s.opt.sprache)
	var voll := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]; if voll != bool(s.opt.vollbild): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if s.opt.vollbild else DisplayServer.WINDOW_MODE_WINDOWED)
func _takt(_d: float) -> void: if zeit > 0.2 and Eingabe.gedrueckt("menue"): _zurueck()
func _zurueck() -> void:
	if _frage: _frag(false)
	else: ende("weiter")
func _hinweise() -> Array: return [["nein", "Zurück"], ["ja", "Ändern" if gewaehlt() in STUFEN else "Wählen"]]
func _male_hinten(ci: CanvasItem) -> void: male_schleier(ci)
## Was alles verschwindet, in Zahlen
func _verlust() -> Array:
	var f := st.fort; var l := [Sprache.f("%d Erz und dein ganzes Geäder", f.erz), Sprache.f("%d Abstiege im Schichtbuch, tiefste Sohle %d", [f.wert("runs"), f.wert("sohle_hoch")]), Sprache.f("%d Fährten und ihre Andenken in der Kaue", f.faehrten.size()), "alle Ränge, Figuren, Karten und gereiften Relikte"]
	if st.lauf != null: l.append(Sprache.f("dein laufender Abstieg mit %s", Helden.D[st.lauf.held()].name))
	return l
func _male(ci: CanvasItem) -> void:
	staub(ci, zeit if st.opt.ruettel else 0.0, Rect2(li, 0, re - li, 800), 22); ueberschrift(ci, "Alles zurücksetzen?" if _frage else "Pause" if im_lauf else "Einstellungen", "", 140); var o := st.opt
	if _frage:
		Stil.zeile(ci, Vector2(640, 214), "Das wird für immer gelöscht:", 25, Color("ffb0a0"), "titel", 0); var y := 262.0
		for s: String in _verlust(): Stil.zeile(ci, Vector2(640, y), s, 23, Stil.BEIN, "text", 0); y += 38.0
		Stil.zeile(ci, Vector2(640, 482), "Deine Einstellungen bleiben. Rückgängig machen geht nicht.", 19, Stil.MATT, "kursiv", 0)
	var gr := 22 if felder.size() > 11 else 25
	for f in felder:
		var r: Rect2 = f.r; var an := ist(f); if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(60, 26, 60, 26), false, Color(1.0, 0.6, 0.25, 0.35))
		var rot: bool = f.id in ["aufgeben", "neustart", "zuruecksetzen", "loeschen"]; Stil.tafel(ci, r, (Color("ff7a5c") if rot else Stil.GOLD) if an else Color(0.5, 0.45, 0.35, 0.5), Color(0.09, 0.15, 0.18) if an else Color(0.05, 0.08, 0.10)); var c := r.position + Vector2(24, r.size.y * 0.5 + gr * 0.34); var fa := Color("ffe3ae") if an else Stil.BEIN
		if f.id in ["weiter", "titel", "aufgeben", "neustart", "zuruecksetzen", "behalten", "loeschen"]: Stil.zeile(ci, r.get_center() + Vector2(0, gr * 0.32), f.text, gr, Color("ffb0a0") if rot else fa, "titel", 0); continue
		Stil.zeile(ci, c, f.text, gr, fa, "titel"); var rx := r.end.x - 24.0
		if f.id in ["musik", "klang"]: for i in 10: ci.draw_rect(Rect2(rx - 180 + i * 18, r.get_center().y - 8, 14, 16), Color("ffb24a") if i < o[f.id] / 10 else Color(0.16, 0.2, 0.22))
		elif f.id == "sprache": var n: String = Sprache.LISTE[Sprache.jetzt]; Stil.zeile(ci, Vector2(rx, c.y), n, 20 if gr < 25 else 22, Color("ffd98a"), "fett", 1); Flagge.marke(ci, Sprache.jetzt, Vector2(rx - Stil.breite(n, 20 if gr < 25 else 22, "fett") - 26, r.get_center().y), 14.0)
		else: Stil.zeile(ci, Vector2(rx, c.y), {"schnell": ["normal", "schnell", "blitzschnell"][int(o.schnell)], "vollbild": "an" if o.vollbild else "aus", "ruettel": "an" if o.ruettel else "aus", "buehne": "geht mit der Glut aus" if o.buehne else "immer hell", "erklaeren": "an" if o.erklaeren else "aus", "vogel_direkt": "sofort" if o.vogel_direkt else "erst wählen", "vogel_kette": "an" if o.vogel_kette else "aus", "hand": "Handschrift" if o.hand else "Druckschrift", "bilder": "40, schont den Akku" if o.bilder == 40 else "60"}[f.id], 20 if gr < 25 else 22, Color("ffd98a"), "fett", 1)
