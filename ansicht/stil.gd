class_name Stil
## Farben, Schriften, Bilder und Textsatz der ganzen Oberflaeche. Masse gelten fuer 1280 x 800.
const BEIN := Color("f3e9d2")
const MATT := Color("a9b3b0")
const GOLD := Color("f2b84b")
const NACHT := Color("0b1218")
const BLAU := Color("6fc3d8")
const GRUEN := Color("9ed16a")
const ROT := Color("ff6a4a")
const ADER := {"risse": Color("ff6a3c"), "stuetzen": Color("a9cc55"), "staub": Color("cf86f0"), "glut": Color("ffc23a"), "meiler": Color("9aa04c"), "rauch": Color("a9b4d6"), "mass": Color("7fb2ff"), "peilung": Color("ffd873"), "festpunkt": Color("ff7f98"), "schwarm": Color("ffd84a"), "lockruf": Color("74f0b4"), "kaefig": Color("e88a9c"), "": Color("63c0c8")}
const ADERNAME := {"risse": "Risse", "stuetzen": "Stützen", "staub": "Staub", "glut": "Glut", "meiler": "Meiler", "rauch": "Rauch", "mass": "Maß", "peilung": "Peilung", "festpunkt": "Festpunkte", "schwarm": "Schwarm", "lockruf": "Lockruf", "kaefig": "Käfig", "": "Allgemein"}
## Wessen Kampf oder Abstieg gerade zu sehen ist. Hedwig rechnet in Mass statt in Licht, ihre Karten und Texte sehen dann anders aus
static var wer := ""
const BESSER := Color("7ef28a")          # Zahl auf einer Karte, die gerade hoeher ist als aufgedruckt
const SCHLECHTER := Color("ff6a5a")
const KLEINSTE := 12

static var _bilder := {}
static var _schriften := {}
static func bild(n: String) -> Texture2D:
	if not _bilder.has(n):
		var t: Texture2D = null
		for x: String in [".png", ".jpg"]: if ResourceLoader.exists("res://kunst/" + n + x): t = load("res://kunst/" + n + x); break
		if t == null: push_error("Bild fehlt: " + n)
		_bilder[n] = t
	return _bilder[n]
static func gibt(n: String) -> bool: return ResourceLoader.exists("res://kunst/" + n + ".png") or ResourceLoader.exists("res://kunst/" + n + ".jpg")
## art: text, fett, kursiv, zahl (sehr fett) oder titel
static func schrift(art := "text") -> Font:
	if not _schriften.has(art):
		var v := FontVariation.new(); var q: Array = {"text": ["Alegreya", 540], "fett": ["Alegreya", 760], "zahl": ["Alegreya", 900], "kursiv": ["Alegreya-Kursiv", 520], "titel": ["GrenzeGotisch", 560],
			"hand_reuss": ["LaBelleAurore", 400], "hand_amt": ["CedarvilleCursive", 400], "hand_lot": ["NothingYouCouldDo", 400], "hand_hedwig": ["OvertheRainbow", 400], "hand_voss": ["Zeyada", 400], "hand_hauer": ["CoveredByYourGrace", 400],
			"hand_kind": ["GochiHand", 400], "hand_kratzer": ["JustMeAgainDownHere", 400], "hand_fluechtig": ["ReenieBeanie", 400], "hand_eigen": ["Caveat", 620], "hand_wahn": ["BethEllen", 400], "hand_arzt": ["SquarePeg", 400]}[art]; var ts := TextServerManager.get_primary_interface()
		v.base_font = load("res://kunst/schrift/%s.ttf" % q[0]); v.variation_opentype = {ts.name_to_tag("wght"): q[1]}; v.opentype_features = {ts.name_to_tag("lnum"): 1}; v.fallbacks = [load("res://kunst/schrift/Alegreya.ttf")]; _schriften[art] = v
	return _schriften[art]
static func breite(s: String, gr: int, art := "text") -> float: return schrift(art).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x

## Eine Zeile. p ist die Grundlinie, aus = -1 linksbuendig, 0 mittig, 1 rechtsbuendig. rand = dunkle Kante
static func zeile(ci: CanvasItem, p: Vector2, s: String, gr: int, f := BEIN, art := "text", aus := -1, rand := 0) -> void:
	var t := schrift(art); if aus >= 0: p.x -= breite(s, gr, art) * (0.5 if aus == 0 else 1.0)
	if rand > 0: ci.draw_string_outline(t, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, rand, Color(NACHT, 0.92 * f.a))
	ci.draw_string(t, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, f)

# --- Textsatz mit farbigen Stichworten ---
const WORTFARBE := [["Riss", "risse"], ["Bruch", "risse"], ["Bruchs", "risse"], ["Stütze", "stuetzen"], ["splittern", "stuetzen"], ["Splittern", "stuetzen"], ["Staub", "staub"], ["verpufft", "staub"], ["Verpufft", "staub"], ["glüh", "glut"], ["weißglüh", "glut"], ["Weißglüh", "glut"], ["heiß", "glut"], ["Meiler", "meiler"], ["Rauch", "rauch"], ["Asche", "rauch"], ["erbrenn", "rauch"], ["verbrenn", "rauch"], ["Verbrenn", "rauch"], ["verbrannt", "rauch"], ["Soll", "mass"], ["Maß", "mass"], ["Punktlandung", "mass"], ["Zahl", "mass"], ["peil", "peilung"], ["Peil", "peilung"], ["offen", "peilung"], ["Festpunkt", "festpunkt"], ["markiert", "festpunkt"], ["Markiert", "festpunkt"], ["Vogel", "schwarm"], ["Vögel", "schwarm"], ["pickt", "schwarm"], ["Pick", "schwarm"], ["Lockruf", "lockruf"], ["Umsetzen", "lockruf"], ["Käfig", "kaefig"], ["Gefangene", "kaefig"]]
static func wortfarbe(w: String, sonst: Color) -> Color:
	for q: Array in WORTFARBE: if w.begins_with(q[0]): return ADER[q[1]]
	if w.begins_with("Deckung"): return BLAU
	if w.begins_with("Licht"): return GOLD
	return sonst
static func _betont(w: String, sonst: Color) -> bool: return (w.length() > 0 and (w[0].is_valid_int() or (w.length() > 1 and w[0] == "+" and w[1].is_valid_int()))) or wortfarbe(w, sonst) != sonst
static var _satz := {}
## Bricht den Text um. Gibt [[Breite, [[x, Wort, fett, live], ...]], ...] zurueck. live: 1 = [+7] im Text, -1 = [-7], sonst 0
static func setze(s: String, gr: int, b: float) -> Array:
	s = Mass.sprich(s, wer); var k := "%s|%d|%d" % [s, gr, roundi(b)]; if _satz.has(k): return _satz[k]
	var o := []; var z := []; var x := 0.0; var leer := breite(" ", gr)
	for absatz: String in s.replace(" %", "\u00a0%").split("\n"):
		for w: String in absatz.split(" ", false):
			var live := 0; var kl := w.find("["); if kl >= 0 and w.substr(kl + 1, 1) in ["+", "-"]: live = 1 if w[kl + 1] == "+" else -1; w = w.left(kl) + w.substr(kl + 2).replace("]", "")
			var fett := live != 0 or _betont(w, BEIN); var wb := breite(w, gr, "fett" if fett else "text")
			if not z.is_empty() and x + leer + wb > b: o.append([x, z]); z = []; x = 0.0
			if not z.is_empty(): x += leer
			z.append([x, w, fett, live]); x += wb
		o.append([x, z]); z = []; x = 0.0
	if _satz.size() > 900: _satz.clear()
	_satz[k] = o; return o
static func satzhoehe(s: String, gr: int, b: float) -> float: return setze(s, gr, b).size() * gr * 1.14
## Absatz ab der oberen Kante von r. mittig: Zeilen zentriert, hoch: zusaetzlich senkrecht in r zentriert. Gibt die Hoehe zurueck
static func satz(ci: CanvasItem, r: Rect2, s: String, gr: int, f := BEIN, mittig := false, hoch := false) -> float:
	var l := setze(s, gr, r.size.x); var zh := gr * 1.14; var y := r.position.y + (maxf((r.size.y - l.size() * zh) * 0.5, 0.0) if hoch else 0.0) + gr * 0.86
	for z: Array in l:
		var x: float = r.position.x + ((r.size.x - z[0]) * 0.5 if mittig else 0.0)
		for w: Array in z[1]:
			var wort: String = w[1]; var kern := wort.rstrip(".,:;"); var t := schrift("fett" if w[2] else "text"); ci.draw_string(t, Vector2(x + w[0], y), kern, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(BESSER if w[3] > 0 else SCHLECHTER if w[3] < 0 else wortfarbe(wort, f), f.a))
			if kern != wort: ci.draw_string(t, Vector2(x + w[0] + breite(kern, gr, "fett" if w[2] else "text"), y), wort.substr(kern.length()), HORIZONTAL_ALIGNMENT_LEFT, -1, gr, f)
		y += zh
	return l.size() * zh
## Erzaehlter Text: ohne hervorgehobene Stichworte
static func prosa(ci: CanvasItem, r: Rect2, s: String, gr: int, f := BEIN) -> float: var t := schrift("text"); ci.draw_multiline_string(t, Vector2(r.position.x, r.position.y + gr * 0.86), s, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, gr, -1, f); return t.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, gr).y

# --- Flaechen ---
## Tafel mit abgeschnittenen Ecken: dunkle Flaeche, duenne Messingkante, eine Farbfacette
static func tafel(ci: CanvasItem, r: Rect2, kante := Color("b98a3c"), grund := Color(0.055, 0.085, 0.11, 0.95), ecke := 9.0) -> void:
	var p := achteck(r, ecke); ci.draw_colored_polygon(achteck(r.grow(3), ecke + 1.5), Color(0, 0, 0, 0.45 * grund.a)); ci.draw_colored_polygon(p, grund)
	var q := PackedVector2Array([Vector2(r.position.x + ecke, r.position.y), Vector2(r.position.x + r.size.x * 0.62, r.position.y), Vector2(r.position.x + r.size.x * 0.30, r.position.y + minf(r.size.y, 90.0)), Vector2(r.position.x, r.position.y + minf(r.size.y - ecke, 90.0)), Vector2(r.position.x, r.position.y + ecke)]); ci.draw_colored_polygon(q, Color(0.45, 0.75, 0.85, 0.05))
	p.append(p[0]); ci.draw_polyline(p, kante, 1.5, true)
static func achteck(r: Rect2, e: float) -> PackedVector2Array:
	var a := r.position; var b := r.end; return PackedVector2Array([Vector2(a.x + e, a.y), Vector2(b.x - e, a.y), Vector2(b.x, a.y + e), Vector2(b.x, b.y - e), Vector2(b.x - e, b.y), Vector2(a.x + e, b.y), Vector2(a.x, b.y - e), Vector2(a.x, a.y + e)])
static func symbol(ci: CanvasItem, n: String, c: Vector2, gr: float, f := Color.WHITE) -> void: var t := bild(n); var g := t.get_size() * gr / maxf(t.get_width(), t.get_height()); ci.draw_texture_rect(t, Rect2(c - g * 0.5, g), false, f)

# --- Stichworte: erklaeren sich neben der gewaehlten Karte ---
const STICHWORT := {
	"risse": ["Risse", "Je 3 Risse geben deinem Schaden +1. Ein Bruch löst alle auf einmal aus."],
	"bruch": ["Bruch", "Verbraucht alle Risse des Ziels. Je mehr Risse, desto mehr Schaden. Wucht, Mürbe und Blendung ändern daran nichts."],
	"stuetze": ["Stütze", "Fängt Schaden ab, sobald deine Deckung weg ist. Splittert zu Beginn deines Zuges um 2. Platz ist für 4."],
	"staub": ["Staub", "Nicht spielbar und im Weg, bis du ihn verpuffen lässt."],
	"verpufft": ["Verpuffen", "Der Staub verschwindet aus dem Kampf und löst die Wirkung aus."],
	"deckung": ["Deckung", "Fängt Schaden ab. Verfällt zu Beginn deines Zuges."],
	"licht": ["Licht", "Damit spielst du Karten. Füllt sich jeden Zug wieder auf."],
	"schicht": ["Schicht", "Wirkt bis zum Ende des Kampfes."],
	"einmalig": ["Einmalig", "Danach für diesen Kampf verbraucht."],
	"behalten": ["Brusttasche", "Diese Karte bleibt am Zugende auf deiner Hand."],
	"wucht": ["Wucht", "So viel mehr Schaden macht jeder Angriff."],
	"muerbe": ["Mürbe", "Der nächste Treffer schadet um die Hälfte mehr. Jeder Treffer verbraucht 1."],
	"blendung": ["Blendung", "Der nächste Treffer macht nur halben Schaden. Jeder Treffer verbraucht 1."],
	"klamm": ["Klamm", "Im nächsten Zug so viele Karten weniger."],
	"dunkel": ["Dunkel", "Im nächsten Zug so viel Licht weniger."],
	"zehrung": ["Zehrung", "Kostet dich am Ende deines Zuges so viel Leben und lässt danach um ein Drittel nach."],
	"frost": ["Frost", "So viele Karten deiner nächsten Hand sind eingefroren und einen Zug lang nicht spielbar."],
	"rost": ["Rost", "So oft bekommst du nur die Hälfte an Deckung."],
	"schutt": ["Schutt", "Nicht spielbar. Liegt im Weg, bis der Kampf vorbei ist."],
	"echo": ["Echo", "Dein nächster Angriff wirkt zweimal."],
	"stein": ["Stein im Arm", "Je Stein machen deine Angriffe 1 Schaden mehr, und jede Heilung wirkt 10 % schwächer. Bei 5 ist der Arm voll und fängt nichts mehr. Im Nachtlager kannst du Stein abschlagen."],
	"nein": ["Der Berg sagt nein", "So viele Hiebe treffen den, der sie führt."],
	"starr": ["Starr", "Setzt so viele Züge aus und bleibt bei seinem Vorhaben."],
	"geist": ["Geistesgegenwart", "Bis zu deinem nächsten Zug macht jeder Hieb höchstens 1 Schaden."],
	"wucht_zug": ["Anlauf", "So viel mehr Schaden macht jeder Angriff in diesem Zug."],
	"morgen_licht": ["Vorarbeit", "So viel Licht mehr hast du im nächsten Zug."],
	"morgen_karten": ["Atempause", "So viele Karten mehr ziehst du im nächsten Zug."],
	"eis": ["Eingefroren", "In diesem Zug nicht spielbar. Taut am Zugende auf."],
	"frei": ["Geschenkt", "Kostet in diesem Kampf nichts."],
	"vorausschau": ["Vorausschau", "Sieh dir die nächsten Karten deines Ziehstapels an. Welche du willst, legst du ab."],
	"entdecke": ["Entdecken", "Such dir eine von mehreren zufälligen Karten aus. Sie kostet in diesem Kampf nichts."],
	"verbrauche": ["Verbrauchen", "Die Karte ist für diesen Kampf weg."],
	"fluch": ["Fluch", "Bleibt in deinem Deck, bis du ihn entfernen lässt. Beim Trödler, im Nachtlager oder am Schrein."],
	"glut": ["Glut", "Was am Zugende auf der Hand liegt, wird heißer: glimmt, glüht, weißglühend. Je Stufe +%d %% auf den Hauptwert." % roundi(Blatt.GLUT_JE * 100.0)],
	"weiss": ["Weißglühend", "Die heißeste Stufe. Bleibt die Karte danach noch einmal liegen, verbrennt sie."],
	"meiler": ["Meiler", "Eingelegte Karten kommen nach 2 Zügen weißglühend und umsonst zurück, dann verbrennen sie. Platz ist für 3."],
	"rauch": ["Rauch", "Nimmt jedem Hieb so viel Schaden. Nach dem Zug der Gegner zieht die Hälfte ab. Ab 8 siehst du ihre Absichten nicht."],
	"verbrennen": ["Verbrennen", "Die Karte wird zu Asche und gibt Rauch. Ist nichts mehr zu ziehen, kommt die Asche kalt zurück."],
	"alles": ["Alles Licht", "Kostet so viel Licht, wie du noch hast, und wirkt je Licht einmal."],
	"soll": ["Soll", "So viel darfst du in diesem Zug legen. Jede Karte zählt mit ihrer Zahl."],
	"landung": ["Punktlandung", "Geht dein Soll genau auf, wirkt die letzte Karte zweimal."],
	"peilung": ["Peilen", "Sieh dir so viele Karten oben auf dem Ziehstapel an und leg sie in die Reihenfolge, die du willst. Sie bleiben offen liegen."],
	"offen": ["Offen", "Liegt oben auf dem Ziehstapel, und du weißt, was es ist. Die Zahl der obersten offenen Karte zählt."],
	"fest": ["Festpunkt", "Triffst du einen Markierten, trifft jeder Markierte noch einmal %d %% davon je Festpunkt. Höchstens %d." % [Mass.FEST_P, Mass.FEST_MAX]],
	"abweichung": ["Abweichung", "Je 1 schwankt dein Soll um 1 stärker, dafür macht jede Punktlandung %d Schaden an alle. Im Nachtlager kannst du nachmessen." % Mass.ABW_SCHADEN],
	"brandmal": ["Brandmal", "Bleibt den ganzen Abstieg. Jedes kostet %d höchstes Leben, dafür glüht je Brandmal eine Karte deiner ersten Hand schon." % Glut.BRAND_LEBEN],
	"voegel": ["Vögel", "Auf einem Gegner pickt jeder am Zugende mit seiner Kraft. Auf Pirmin gibt er Deckung, auf einer Karte hält er sie fest und macht sie stärker, im Käfig wächst er."],
	"picken": ["Picken", "Schaden in Höhe seiner Kraft. Außerdem trifft jeder Hieb des Gegners je Vogel auf ihm um 1 schwächer."],
	"lockruf": ["Lockruf", "So viele Flüge bekommst du in diesem Zug dazu. Ein Flug setzt einen Vogel um."],
	"umsetzen": ["Umsetzen", "Ein Vogel wechselt den Platz, durch einen Flug oder durch eine Karte."],
	"kaefig": ["Käfig", "Vögel darin tun nichts, werden aber jeden Zug um 1 stärker. Holst du einen heraus, kommen alle mit."],
	"gefangene": ["Gefangene", "Wer kaum noch Leben hat, passt in den Käfig. Er bleibt den ganzen Abstieg, schlägt am Ende jedes Zuges zu und frisst je Kampf %d Leben." % Schwarm.FUTTER],
}
## Was fuer Hedwig anders heisst
const STICHWORT_MASS := {
	"dunkel": ["Dunkel", "Je 1 ist dein nächstes Soll um %d kleiner." % Mass.LICHT],
	"morgen_licht": ["Vorarbeit", "Je 1 ist dein nächstes Soll um %d größer." % Mass.LICHT],
	"alles": ["Füllt auf", "Zählt als alles, was am Soll noch fehlt, ist aber keine Punktlandung."],
	"behalten": ["Brusttasche", "Diese Karte bleibt am Zugende auf deiner Hand. So rechnest du schon für das nächste Soll."],
}
static func wort(n: String) -> Array: return STICHWORT_MASS[n] if wer == "hedwig" and STICHWORT_MASS.has(n) else STICHWORT[n]
static func stichworte(k: Dictionary) -> Array:
	var d := Blatt.daten(k.id); var t := Blatt.text(k); var o := []
	if d.art == "schicht": o.append("schicht")
	if d.art == "fluch": o.append("fluch")
	if k.has("eis"): o.append("eis")
	if Pirmin.KARTEN.has(k.id) or Pirmin.SCHICHTEN.has(k.id): for q: Array in [["Vogel", "voegel"], ["Vögel", "voegel"], ["fliegt", "voegel"], ["pick", "picken"], ["Pick", "picken"], ["Lockruf", "lockruf"], ["msetzen", "umsetzen"], ["mgesetzt", "umsetzen"], ["Flug", "umsetzen"], ["Käfig", "kaefig"], ["Gefangene", "gefangene"]]: if q[0] in t and not q[1] in o: o.append(q[1])
	if d.get("alles", false): o.append("alles")
	for q: Array in [["Bruch", "bruch"], ["Riss", "risse"], ["Stütze", "stuetze"], ["erpuff", "verpufft"], ["Staub", "staub"], ["Deckung", "deckung"], ["Licht", "licht"], ["Wucht", "wucht"], ["mürbe", "muerbe"], ["lende", "blendung"], ["Stein", "stein"], ["Einmalig", "einmalig"], ["orausschau", "vorausschau"], ["ntdecke", "entdecke"], ["erbrauche ", "verbrauche"], ["eißglüh", "weiss"], ["heiß", "glut"], ["glüh", "glut"], ["Stufe", "glut"], ["Meiler", "meiler"], ["Rauch", "rauch"], ["erbrenn", "verbrennen"], ["verbrannt", "verbrennen"], ["Soll", "soll"], ["Punktlandung", "landung"], ["gelegt", "soll"], ["Maß", "soll"], ["Peil", "peilung"], ["peil", "peilung"], ["offen", "offen"], ["Festpunkt", "fest"], ["arkiert", "fest"], ["Abweichung", "abweichung"], ["Brandmal", "brandmal"], ["Brusttasche", "behalten"]]: if q[0] in t and not q[1] in o: o.append("soll" if wer == "hedwig" and q[1] == "licht" else q[1])
	return o
