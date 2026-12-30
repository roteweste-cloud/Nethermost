extends Pruefer
## Eine Uebersetzung im Ganzen: tests/sprachen.gd -- en. Vollstaendig, gleiche Platzhalter, alle Mehrzahlformen, Stichworte in ihrer Farbe, Zeichen in den Schriften,
## Karten und Buchseiten passen, Unterstreichungen stehen im Text, Regeln und Spielstaende bleiben von der Sprache unberuehrt.
## ohne_uebersetzung.txt = Textstuecke aus dem Code, die niemand liest (Pfade, Kennungen, Wortanfaenge)
const FORMEN := {"en": 2, "es": 2, "pt": 2, "ru": 3, "zh": 1}
var _s := "en"
var K: GDScript
var _platz := RegEx.create_from_string("%[+]?[ds]|%%|\\{(\\w+)(\\|[^{}]*)?\\}")
func _initialize() -> void: _los.call_deferred()
func _los() -> void:
	K = load("res://ansicht/karte.gd")
	for a: String in OS.get_cmdline_user_args(): if FORMEN.has(a): _s = a
	var ohne := {}; for z: String in FileAccess.get_file_as_string("res://tests/ohne_uebersetzung.txt").split("\n"): ohne[z.replace("\\n", "\n")] = true
	var alle: Array = Texte.alle().filter(func(q: Array) -> bool: return not ohne.has(q[1]))
	Sprache.stelle(_s); gleich(Sprache.jetzt, _s, "Sprache gestellt"); _woerter(alle); _zeichen(alle); _karten(); _buch(); _knoepfe(); _regeln(); Sprache.stelle("de"); gleich(Sprache.t("Deckung"), "Deckung", "Zurueck auf Deutsch"); fertig("sprachen " + _s)
func _teile(s: String) -> Array:
	var o := []
	for m: RegExMatch in _platz.search_all(s):
		var n := m.get_string(1); if n == "" or not n.is_valid_int(): o.append(m.get_string() if n == "" else n.trim_prefix("4"))
	o.sort(); return o
func _woerter(alle: Array) -> void:
	var eigen := {}
	for q: Array in alle:
		var u := Sprache._suche(q[1]); ok(u != "", "Fehlt (%s): %s" % [q[0], (q[1] as String).left(90)]); if u == "": continue
		eigen[q[1]] = u; var a := _teile(q[1]); var b := _teile(u)
		if "%" in q[1] and not _stellen(u): gleich(b, a, "Stellen in " + q[1])
		var x := {}; var y := {}; for n: String in a + b: x[n] = n in a; y[n] = n in b
		if not "%" in q[1]: gleich(y, x, "Platzhalter in " + q[1])
		for m: RegExMatch in Sprache._mehrzahl.search_all(u): gleich(m.get_string(2).split("|").size(), FORMEN[_s], "Mehrzahlformen in " + u)
		for z: String in ["ä", "ö", "ü", "ß", "„"]: ok(not z in u or _s in ["es", "pt"] and z == "ü", "Deutscher Rest: " + u)
	for k: String in eigen: ok(not eigen.has(eigen[k]) or eigen[eigen[k]] == eigen[k], "Doppelt uebersetzt: %s > %s > %s" % [k, eigen[k], eigen.get(eigen[k], "")])
func _stellen(u: String) -> bool: return Sprache._stelle.search(u) != null
func _zeichen(alle: Array) -> void:
	var fehlt := {}; var t: Array = alle.map(func(q: Array) -> String: return Sprache.t(q[1]))
	for art: String in ["text", "titel", "kursiv", "fett"]: for s: String in t: for i in s.length(): if s.unicode_at(i) > 32 and not Stil.schrift(art).has_char(s.unicode_at(i)): fehlt[art + " " + s[i]] = true
	for id: String in Schichtbuch.D: for a: Array in Schichtbuch.abschnitte(id):
		var f := Buchsatz.schrift(Schichtbuch.HAENDE[a[1]], false); for i in (a[0] as String).length(): var c: int = a[0].unicode_at(i); if c > 32 and not c in [160, 183] and not (f as FontVariation).base_font.has_char(c): fehlt["Hand %s %s" % [a[1], a[0][i]]] = true
	ok(fehlt.is_empty(), "Zeichen fehlen: " + ", ".join(fehlt.keys()))
## Welche Adern ein Text faerbt
func _adern(s: String) -> Dictionary:
	var o := {}; for z: Array in Stil.setze(s, 15, 400.0): for w: Array in z[1]: var f := Stil.wortfarbe(w[1], Color.BLACK); if f != Color.BLACK: o[f.to_html()] = true
	return o
func _karten() -> void:
	var l := []; var de := {}
	for id: String in Blatt.D: for plus: bool in [false, true]: for h: String in (["marthe", "hedwig"] if Blatt.held(id) == "" else [Blatt.held(id)]): l.append([Blatt.neu(id, 1, plus), h])
	Sprache.stelle("de"); for q: Array in l: Stil.wer = q[1]; de[q] = _adern(Blatt.text(q[0]))
	Sprache.stelle(_s)
	for q: Array in l:
		var k: Dictionary = q[0]; Stil.wer = q[1]; var sagenhaft: bool = K.rang(k) == "l"; var feld: Rect2 = K.TEXTFELD_L if sagenhaft else K.TEXTFELD; var s := Blatt.text(k); var n := Blatt.name(k); var u := _adern(s)
		ok(Stil.satzhoehe(s, 12, feld.size.x) <= feld.size.y, "Text passt nicht auf %s: %s" % [n, s]); ok(not "{" in s and not "|" in s and not "#" in s, "Platzhalter offen: " + s)
		ok(de[q].keys().all(func(f: String) -> bool: return u.has(f)), "Stichwortfarben %s: %s statt %s | %s" % [k.id, _namen(u.keys()), _namen(de[q].keys()), s])
		ok(Stil.breite(n, 12, "titel") <= (108.0 if sagenhaft else 116.4 if Blatt.held(k.id) == "hedwig" else 132.0), "Name zu lang: " + n)
	Stil.wer = "marthe"
func _namen(a: Array) -> Array: return a.map(_nenne)
func _nenne(f: String) -> String:
	for q: String in Stil.ADER: if (Stil.ADER[q] as Color).to_html() == f: return q
	return "deckung" if f == Stil.BLAU.to_html() else "licht" if f == Stil.GOLD.to_html() else f
func _buch() -> void:
	for id: String in Schichtbuch.D:
		var t := Sprache.t(Schichtbuch.D[id].text)
		for m: Array in Schichtbuch.MARKEN.get(id, []): if not (m[1] as String).is_valid_int(): gleich(t.count(Sprache.t(m[1])), 1, "%s: Marke „%s“" % [id, Sprache.t(m[1])])
		for m: Array in Schichtbuch.STIMMEN.get(id, []): ok(Sprache.t(m[0]) in t, "%s: Stimme „%s“" % [id, Sprache.t(m[0])])
		if Schichtbuch.RAND.has(id): ok(Sprache.t(Schichtbuch.RAND[id][0]).to_lower() in t.to_lower(), "%s: Randwort „%s“" % [id, Sprache.t(Schichtbuch.RAND[id][0])])
		for druck: bool in [false, true]: ok(Buchsatz.setze(Schichtbuch.abschnitte(id), druck, Vector2(Buchsatz.RECHTS.size.x, Buchsatz.RECHTS.size.y - 96.0))[2], "%s passt nicht auf die Seite, Druck %s" % [id, druck])
func _knoepfe() -> void:
	for q: Array in [["Spielen‖Titel", 290], ["In die Kaue", 246], ["Neuigkeiten", 246], ["Einstellungen", 246], ["Beenden", 246], ["Zug beenden", 150]]: ok(Stil.breite(q[0], 17, "titel") <= q[1] - 30, "Knopf zu lang: " + Sprache.t(q[0]))
	for d: Dictionary in Relikte.D.values(): ok(Stil.breite(d.name, 18, "titel") <= 290, "Relikt zu lang: " + Sprache.t(d.name))
## Zettel am Brett: Aufgabe hoechstens zwei Zeilen, Belohnung lesbar, und beides zusammen nie mehr als drei
	var t := Stil.schrift("text"); var fett := Stil.schrift("fett")
	for id: String in Faehrten.D:
		var auf := roundi(t.get_multiline_string_size(Sprache.umbruch(Sprache.t(Faehrten.D[id].text)), HORIZONTAL_ALIGNMENT_LEFT, 238, 15).y / t.get_height(15)); var lohn: String = Fortschritt.lohn(id); var gr := 14; var eine := Stil.breite(lohn, 16, "fett") <= 236.0
		while gr > 8 and fett.get_multiline_string_size(Sprache.umbruch(lohn), HORIZONTAL_ALIGNMENT_LEFT, 236, gr).y > fett.get_height(gr) * 2.5: gr -= 1
		ok(auf <= (2 if eine else 1), "Zettel %s zu voll: %s / %s" % [id, Sprache.t(Faehrten.D[id].text), lohn]); ok(eine or gr >= 12, "Belohnung %s zu klein (%d): %s" % [id, gr, lohn])
## Derselbe Berg in beiden Sprachen, und ein Stand laesst sich in der einen speichern und in der anderen laden
func _regeln() -> void:
	for h: String in Helden.D:
		var o := []; for s: String in ["de", _s]: Sprache.stelle(s); var b := Bot.new(); b.art = "gierig"; var l: Lauf = b.run(77, 2, Fortschritt.new().ausbau(), 99, {"aspekt": Helden.D[h].aspekte[0]}); o.append(JSON.stringify(l.sichern()))
		ok(o[0] == o[1], "%s: Der Berg haengt an der Sprache" % h)
	Stil.wer = "marthe"
