class_name Texte
## Sammelt alles, was uebersetzt werden muss: [[Herkunft, deutscher Text], ...] in der Reihenfolge, in der es im Spiel zusammengehoert.
## Benutzt von tests/sprachen.gd und tools/sprachen.py. Oberflaechentexte stehen im Code zwischen Anfuehrungszeichen, Tabellen werden ganz durchgegangen.
const TABELLEN := ["daten/helden", "daten/marthe", "daten/jost", "daten/hedwig", "daten/pirmin", "daten/fuer_alle", "daten/flueche", "daten/traenke", "daten/relikte", "daten/patina", "daten/segen", "daten/geaeder", "daten/faehrten", "daten/raenge", "daten/andenken", "daten/zonen", "daten/alter_mann", "daten/unterhollern", "daten/meer", "daten/himmel", "daten/sprueche", "daten/funde", "daten/gespraeche", "daten/wesen", "daten/schichtbuch"]
const WEG := ["bild", "tun", "haken", "mod", "lauf", "wenn", "was", "ader", "held", "art", "rang", "teil", "hand", "zug", "takt", "tod", "eigen", "karten", "relikte", "traenke", "gibt", "farbe", "klang", "ort", "teilchen", "schwer", "leicht", "zuege", "ruft", "adern", "aspekte", "deck", "wahl_id", "gruppe", "braucht"]
static var _wort := RegEx.create_from_string("[A-Za-zÄÖÜäöüß]{2}")
static var _name := RegEx.create_from_string("^[a-z0-9_/#.:~]+$")
## Kleingeschriebene Einzelwoerter, die man liest. Sonst sind solche Woerter im Code Kennungen
const KLEIN := ["kalt", "glimmt", "alles", "an", "aus", "sofort", "normal", "schnell", "blitzschnell", "aufgegangen", "billiger", "bewacht", "pickt", "steht", "leer", "abgeholt", "selten", "kostbar", "blank", "angelaufen", "gereift"]
static func ist_text(s: String) -> bool: return s in KLEIN or _wort.search(s) != null and _name.search(s) == null and not "res://" in s
static func alle() -> Array:
	var o := []; var da := {}
	var neu := func(wo: String, s: String) -> void: if not da.has(s) and ist_text(s): da[s] = true; o.append([wo, s])
	for n: String in TABELLEN: _tabelle(n, neu)
	for n: String in ["ansicht/stil", "ansicht/deutung", "regeln/tiefe", "regeln/fortschritt", "regeln/kampf", "regeln/glut", "regeln/schwarm"]: _tabelle(n, neu)
	for id: String in Funde.D:
		var basis: Dictionary = Funde.D[id]
		var teile := [basis]
		if basis.has("spaeter"): teile.append(basis.spaeter)
		if basis.has("schritte"): for sc: Dictionary in basis.schritte.values(): teile.append(sc)
		for h: String in ["jost", "hedwig", "pirmin"]:
			if basis.has("held") and basis.held != h: continue
			for d: Dictionary in teile:
				var l := []; if d.has("name"): l.append(d.name)
				if d.has("text"): l.append(d.text)
				for w: Dictionary in d.get("wahl", []): for k: String in ["text", "folge", "dann", "sonst"]: if w.has(k): l.append(w[k])
				for s: String in l: neu.call("funde %s %s" % [id, h], Funde.folge(s, h))
	neu.call("segen", "In den ersten %d Kämpfen beginnen alle Gegner mit 1 Leben." % Lauf.AUFWAERMEN)
	for dir: String in ["ansicht", "ansicht/held", "kern", "regeln"]:
		for f in DirAccess.get_files_at("res://" + dir): if f.ends_with(".gd"): for s: String in _code(dir + "/" + f): neu.call(dir.get_file() + "/" + f, s)
	for l: Array in Schichtbuch.MARKEN.values() + [Schichtbuch.RAND.values()]: for m: Array in l: var w: String = m[1] if m[1] is String else m[0]; if _wort.search(w) != null and not da.has(w): da[w] = true; o.append(["schichtbuch", w])
	for q: Array in o.duplicate():      # Hedwig liest Soll statt Licht
		if "Licht" in q[1] and not q[0].get_slice(" ", 0) in ["marthe", "jost", "pirmin", "hedwig", "gespraeche", "wesen", "schichtbuch", "funde", "faehrten", "andenken", "sprueche"]: neu.call("hedwig " + q[0], Mass.sprich_vorlage(q[1]))
	return o
static func _tabelle(n: String, neu: Callable) -> void:
	var s: Script = load("res://%s.gd" % n); var k := s.get_script_constant_map()
	for c: String in k: if not c in ["ERSATZ", "ANDERS", "WAHN", "STIMMUNG", "HAENDE", "WICHTIG", "WORTFARBE", "WORTFARBEN", "TITELBILD"]: _gehe(n.get_file() + " " + (c if c != "D" else ""), k[c], neu)
static func _gehe(wo: String, x: Variant, neu: Callable) -> void:
	if x is String: _spruch(wo, x, neu)
	elif x is Dictionary:
		for k: Variant in x:
			if not k in WEG: _gehe(wo + " " + str(k), x[k], neu)
	elif x is Array:
		for q: Variant in x: _gehe(wo, q, neu)
static func _spruch(wo: String, s: String, neu: Callable) -> void:
	var i := s.find(": "); if i > 0 and (s.left(i) in ["O", "M", "J", "H", "P", "-"] or Wesen.D.has(s.left(i))): s = s.substr(i + 2)
	neu.call(wo, s)
## Texte zwischen Anfuehrungszeichen, ohne Kommentare, Pfade und Kennungen
static func _code(pfad: String) -> Array:
	var o := []
	for z in FileAccess.get_file_as_string("res://" + pfad).split("\n"):
		if z.strip_edges().begins_with("##") or z.strip_edges().left(6) in ["\"en\": ", "\"zh\": ", "\"ru\": ", "\"es\": ", "\"pt\": "]: continue
		var i := 0
		while i < z.length():
			if z[i] == "#": break
			if z[i] == "\"":
				var j := i + 1; while j < z.length() and z[j] != "\"": j += 2 if z[j] == "\\" else 1
				var s := z.substr(i + 1, j - i - 1).c_unescape(); var vor := z.left(i)
				if ist_text(s) and not vor.ends_with("push_error(") and not vor.ends_with("create_from_string(") and not "print(" in vor and not "fehlt.append" in vor: o.append(s)
				i = j
			i += 1
	return o
