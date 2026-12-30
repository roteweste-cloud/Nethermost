class_name Sprache
## Uebersetzung. Deutsch ist Quelle und Schluessel: In daten/ und im Code steht deutscher Text, die Uebersetzungen liegen in sprachen/<Kennung>.po.
## Fertige Texte uebersetzt Stil beim Malen von selbst. Alles Zusammengesetzte braucht f() oder t(), bevor Zahlen und Namen hineinkommen.
## In Uebersetzungen erlaubt: {n|card|cards} waehlt die Form nach dem Wert n (bei %-Vorlagen nach der Stelle: {0|card|cards}), # darin steht fuer die Zahl selbst: {n|once|# times}. {0} {1} setzen Werte in eigener Reihenfolge ein.
const LISTE := {"de": "Deutsch", "en": "English", "zh": "简体中文", "ru": "Русский", "es": "Español", "pt": "Português (Brasil)"}
static var jetzt := "de"
static var _po: Translation
static var _merk := {}
static var _merk_h := {}
static var _fertig := {}
static var _mehrzahl := RegEx.create_from_string("\\{(\\w+)\\|([^{}]*)\\}")
static var _stelle := RegEx.create_from_string("\\{(\\d)\\}")
static var _zahl := RegEx.create_from_string("-?\\d+")
## Nur fuer Tests: was gemalt werden sollte und keine Uebersetzung hat
static var fehlt := {}
static var pruefe := false

## Sprache des Geraets, wenn es sie hier gibt, sonst Englisch
static func system() -> String: var s := OS.get_locale_language(); return s if LISTE.has(s) else "en"
## s = "" nimmt die Sprache des Geraets. Aufruf mit sprache=en geht vor (Tests und Bilder)
static func stelle(s: String) -> void:
	for a: String in OS.get_cmdline_user_args(): if a.begins_with("sprache="): s = a.trim_prefix("sprache=")
	if not LISTE.has(s): s = system()
	if s == jetzt and (s == "de" or _po != null): return
	jetzt = s; _po = null if s == "de" else load("res://sprachen/%s.po" % s); _merk.clear(); _merk_h.clear(); Stil.vergiss(); Buchsatz.vergiss()
static func fremd() -> bool: return jetzt != "de"
## Ein ganzer Text. Was nicht im Woerterbuch steht (Zahlen, schon Uebersetztes), kommt unveraendert zurueck.
## Hat ein deutsches Wort zwei Bedeutungen, trennt sie ein Zusatz: "Umsetzen‖Vogel". Er wird nie gemalt
## Fuer Hedwig wird zuerst Licht in Soll umgerechnet, diese Fassungen haben eigene Eintraege
static func t(s: String) -> String:
	if jetzt == "de" or s == "": return s if not "‖" in s else s.get_slice("‖", 0)
	var merk := _merk_h if Stil.wer == "hedwig" else _merk; if merk.has(s): return merk[s]
	var o := _suche(Mass.sprich_vorlage(s) if Stil.wer == "hedwig" else s); if o == "": o = _suche(s)
	if o == "" and s.length() > 1 and s.ends_with("+"): o = _suche(s.left(-1)); if o != "": o += "+"
	if o == "" and "\n" in s:      # hinten kann etwas angehaengt sein, was schon uebersetzt ist
		var i := s.rfind("\n")
		while i > 0 and o == "":
			o = _suche(s.left(i)); if o != "": o += s.substr(i)
			i = s.rfind("\n", i - 1) if i > 0 else -1
	if o == "": o = s; if pruefe and not _fertig.has(s): _melde(s)
	if merk.size() > 6000: merk.clear()
	merk[s] = o; if pruefe: for z in o.split("\n"): _fertig[z] = true
	if pruefe: _fertig[o] = true
	return o
static func _suche(s: String) -> String: return String(_po.get_message(s)) if _po != null else ""
## Vorlage mit %-Stellen. Auch die eingesetzten Texte werden uebersetzt
static func f(s: String, w: Variant) -> String:
	if jetzt == "de": return s % w
	var a: Array = w.duplicate() if w is Array else [w]; for i in a.size(): if a[i] is String: a[i] = t(a[i])
	var v := t(s); if "|" in v: v = _formen(v, a)
	if _stelle.search(v) == null: v = v % a
	else:
		for i in a.size(): v = v.replace("{%d}" % i, str(a[i]))
		v = v.replace("%%", "%")
	if pruefe: _fertig[v] = true
	return v
## Vorlage mit {n}, wie auf den Karten. w = Werte, auch schon als [+7] markiert
static func fuelle(s: String, w: Dictionary) -> String:
	if jetzt == "de": return s.format(w)
	var v := t(s); if "|" in v: v = _formen(v, w)
	if "{4" in v: w = w.duplicate(); for n: String in w.keys(): w["4" + n] = Mass.mal_licht(str(w[n]))
	v = v.format(w); if pruefe: _fertig[v] = true
	return v
static func _formen(v: String, w: Variant) -> String:
	var o := ""; var ab := 0
	for m: RegExMatch in _mehrzahl.search_all(v):
		var k := m.get_string(1); var x: Variant = w[int(k)] if w is Array else (Mass.mal_licht(str(w[k.substr(1)])) if k.begins_with("4") else w[k]); var z := _zahl.search(str(x)); var q := m.get_string(2).split("|")
		o += v.substr(ab, m.get_start() - ab) + q[mini(form(absi(int(z.get_string())) if z else 2), q.size() - 1)].replace("#", str(x)); ab = m.get_end()
	return o + v.substr(ab)
## Welche Form eine Zahl verlangt: 0 = Einzahl. Russisch hat drei, Chinesisch eine
static func form(n: int) -> int:
	match jetzt:
		"zh": return 0
		"pt": return 0 if n < 2 else 1
		"ru":
			if n % 10 == 1 and n % 100 != 11: return 0
			return 1 if n % 10 in [2, 3, 4] and not n % 100 in [12, 13, 14] else 2
	return 0 if n == 1 else 1
## Als Ueberschrift, ohne den Punkt am Satzende
static func ohne_punkt(s: String) -> String:
	var o := t(s).trim_suffix(".").trim_suffix("。"); if pruefe: _fertig[o] = true
	return o
## Woertliche Rede in den Anfuehrungszeichen der Sprache. Im Spanischen und Russischen steht der Punkt dahinter
static func zitat(s: String) -> String:
	s = t(s); if jetzt in ["es", "ru"] and s.ends_with(".") and not s.ends_with("..."): return f("„%s“", s.trim_suffix(".")) + "."
	return f("„%s“", s)
## Eine Nachkommastelle, nach Landessitte mit Komma oder Punkt
static func komma(x: float) -> String: var o := "%.1f" % x; return o if jetzt in ["en", "zh"] else o.replace(".", ",")
static func gross(s: String) -> String: return s.left(1).to_upper() + s.substr(1)
## Aufzaehlung: "a, b und c" ohne das letzte Komma
static func reihe(l: Array, wort := " und ") -> String: return ("，" if jetzt == "zh" and wort == ", " else t(wort)).join(PackedStringArray(l.map(func(q: Variant) -> String: return t(str(q)))))
static func _melde(s: String) -> void: if RegEx.create_from_string("[A-Za-zÄÖÜäöüß]{2}").search(s) != null: fehlt[s] = true

# --- Trennen ohne Leerzeichen ---
## Zerlegt einen Absatz in Stuecke, zwischen denen umbrochen werden darf: [[Text, Leerzeichen davor], ...]. Chinesisch bricht zwischen allen Zeichen,
## aber nie vor schliessenden und nie nach oeffnenden Satzzeichen. ganz = Woerter, die zusammenbleiben (Stichworte)
const VORN := "“‘（《【「"
const HINTEN := "，。！？；：、”’）》】」…—·%"
## Fuer Godots eigenen Umbruch: Im Chinesischen steht an jeder erlaubten Stelle ein unsichtbares Trennzeichen
static func umbruch(s: String) -> String:
	if jetzt != "zh": return s
	var l := PackedStringArray()
	for z: String in s.split("\n"):
		var o := ""; for q: Array in stuecke(z): o += (" " if q[1] else "\u200b" if o != "" else "") + q[0]
		l.append(o)
	return "\n".join(l)
static func stuecke(s: String, ganz: Array = []) -> Array:
	var o := []
	if jetzt != "zh":
		for w: String in s.split(" ", false): o.append([w, true])
		return o
	var i := 0; var leer := false; var kleb := false
	while i < s.length():
		var c := s[i]; if c == " ": leer = true; i += 1; kleb = false; continue
		var w := c
		if c == "[": w = s.substr(i, s.find("]", i) - i + 1)
		elif c.unicode_at(0) < 0x2000: while i + w.length() < s.length() and s[i + w.length()] != " " and s.unicode_at(i + w.length()) < 0x2000 and s[i + w.length()] != "[": w += s[i + w.length()]
		else: for g: String in ganz: if g.length() > w.length() and s.substr(i, g.length()) == g: w = g
		if not o.is_empty() and not leer and (kleb or w in HINTEN): o[-1][0] += w
		else: o.append([w, leer])
		kleb = w in VORN; leer = false; i += w.length()
	return o
