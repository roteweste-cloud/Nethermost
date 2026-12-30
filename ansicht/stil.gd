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
## Kyrillisch und Chinesisch brauchen eigene Schriften, auch im Schichtbuch: jede Hand bleibt eine andere. [Datei, Strichstaerke, Neigung, Groesse gegenueber der deutschen Hand, weitere Achsen]
const FREMDSCHRIFT := {
	"ru": {"titel": ["Alegreya", 820], "hand_reuss": ["MarckScript", 400], "hand_amt": ["BadScript", 400, 0.0, 0.92], "hand_lot": ["Neucha", 400, 0.10, 1.06], "hand_hedwig": ["Caveat", 460, -0.06, 1.08], "hand_voss": ["BadScript", 400, 0.22, 0.78], "hand_hauer": ["ShantellSans", 640, 0.0, 0.84, {"BNCE": 18, "INFM": 60}],
		"hand_kind": ["Pangolin", 400, -0.05, 1.0], "hand_kratzer": ["AmaticSC", 700, 0.06, 1.08], "hand_fluechtig": ["MarckScript", 400, 0.24, 0.74], "hand_eigen": ["Caveat", 620], "hand_wahn": ["ShantellSans", 420, -0.10, 0.98, {"BNCE": 60, "INFM": 100}], "hand_arzt": ["Caveat", 400, 0.30, 0.86]},
	"zh": {"titel": ["NotoSerifSC", 900], "hand_reuss": ["ZhiMangXing", 400], "hand_amt": ["LongCang", 400, 0.0, 0.98], "hand_lot": ["LongCang", 400, 0.16, 1.02], "hand_hedwig": ["MaShanZheng", 400, 0.10, 0.90], "hand_voss": ["LiuJianMaoCao", 400, -0.06, 0.82], "hand_hauer": ["MaShanZheng", 400, -0.05, 0.92],
		"hand_kind": ["LongCang", 400, -0.12, 1.12], "hand_kratzer": ["ZhiMangXing", 400, -0.14, 0.86], "hand_fluechtig": ["LiuJianMaoCao", 400, 0.18, 0.76], "hand_eigen": ["ZhiMangXing", 400, 0.10, 0.98], "hand_wahn": ["LiuJianMaoCao", 400, -0.20, 1.16], "hand_arzt": ["ZhiMangXing", 400, 0.26, 0.78]}}
## Wie gross eine Hand in dieser Sprache geschrieben wird
static func handmass(art: String) -> float: var q: Array = FREMDSCHRIFT.get(Sprache.jetzt, {}).get(art, []); return q[3] if q.size() > 3 else 1.0
static func _schnitt(q: Array) -> FontVariation:
	var v := FontVariation.new(); var ts := TextServerManager.get_primary_interface(); var achsen := {ts.name_to_tag("wght"): q[1]}; if q.size() > 4: for a: String in q[4]: achsen[ts.name_to_tag(a)] = q[4][a]
	v.base_font = load("res://kunst/schrift/%s.ttf" % q[0]); v.variation_opentype = achsen; v.opentype_features = {ts.name_to_tag("lnum"): 1}; if q.size() > 2 and q[2] != 0.0: v.variation_transform = Transform2D(Vector2(1, q[2]), Vector2(0, 1), Vector2.ZERO)
	return v
## art: text, fett, kursiv, zahl (sehr fett) oder titel
static func schrift(art := "text") -> Font:
	if not _schriften.has(art):
		var q: Array = {"text": ["Alegreya", 540], "fett": ["Alegreya", 760], "zahl": ["Alegreya", 900], "kursiv": ["Alegreya-Kursiv", 520], "titel": ["GrenzeGotisch", 560],
			"hand_reuss": ["LaBelleAurore", 400], "hand_amt": ["CedarvilleCursive", 400], "hand_lot": ["NothingYouCouldDo", 400], "hand_hedwig": ["OvertheRainbow", 400], "hand_voss": ["Zeyada", 400], "hand_hauer": ["CoveredByYourGrace", 400],
			"hand_kind": ["GochiHand", 400], "hand_kratzer": ["JustMeAgainDownHere", 400], "hand_fluechtig": ["ReenieBeanie", 400], "hand_eigen": ["Caveat", 620], "hand_wahn": ["BethEllen", 400], "hand_arzt": ["SquarePeg", 400]}[art]
		var v := _schnitt(FREMDSCHRIFT.get(Sprache.jetzt, {}).get(art, q)); v.fallbacks = [_schnitt(["Alegreya", {"fett": 760, "zahl": 900}.get(art, 540)]), _schnitt(["NotoSerifSC", {"fett": 800, "zahl": 900}.get(art, 480), 0.14 if art == "kursiv" else 0.0])]; if art == "titel" and Sprache.jetzt == "zh": v.baseline_offset = 0.06      # chinesische Zeichen stehen hoeher ueber der Grundlinie
		_schriften[art] = v
	return _schriften[art]
static func breite(s: String, gr: int, art := "text") -> float: return _breit(Sprache.t(s), gr, art)
static func _breit(s: String, gr: int, art := "text") -> float: return schrift(art).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x

## Die groesste Schrift bis gr, mit der es noch in die Breite passt
static func passend(s: String, gr: int, b: float, art := "text") -> int:
	while gr > 10 and breite(s, gr, art) > b: gr -= 1
	return gr
## Nach einem Sprachwechsel neu setzen
static func vergiss() -> void: _schriften.clear(); _satz.clear(); Tinte.vergiss()

## Eine Zeile. p ist die Grundlinie, aus = -1 linksbuendig, 0 mittig, 1 rechtsbuendig. rand = dunkle Kante
static func zeile(ci: CanvasItem, p: Vector2, s: String, gr: int, f := BEIN, art := "text", aus := -1, rand := 0) -> void:
	s = Sprache.t(s); var t := schrift(art); if aus >= 0: p.x -= _breit(s, gr, art) * (0.5 if aus == 0 else 1.0)
	if rand > 0: ci.draw_string_outline(t, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, rand, Color(NACHT, 0.92 * f.a))
	ci.draw_string(t, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, f)

# --- Textsatz mit farbigen Stichworten ---
const WORTFARBE := [["Riss", "risse"], ["Bruch", "risse"], ["Bruchs", "risse"], ["Stütze", "stuetzen"], ["splittern", "stuetzen"], ["Splittern", "stuetzen"], ["Staub", "staub"], ["verpufft", "staub"], ["Verpufft", "staub"], ["glüh", "glut"], ["weißglüh", "glut"], ["Weißglüh", "glut"], ["heiß", "glut"], ["Meiler", "meiler"], ["Rauch", "rauch"], ["Asche", "rauch"], ["erbrenn", "rauch"], ["verbrenn", "rauch"], ["Verbrenn", "rauch"], ["verbrannt", "rauch"], ["Soll", "mass"], ["Maß", "mass"], ["Punktlandung", "mass"], ["Zahl", "mass"], ["peil", "peilung"], ["Peil", "peilung"], ["offen", "peilung"], ["Festpunkt", "festpunkt"], ["markiert", "festpunkt"], ["Markiert", "festpunkt"], ["Vogel", "schwarm"], ["Vögel", "schwarm"], ["pickt", "schwarm"], ["Pick", "schwarm"], ["Lockruf", "lockruf"], ["Umsetzen", "lockruf"], ["Käfig", "kaefig"], ["Gefangene", "kaefig"]]
## Dieselben Stichworte in den anderen Sprachen, wieder nach Wortanfang. Deckung und Licht haben eigene Farben
const WORTFARBEN := {
	"en": [["Crack", "risse"], ["Shatter", "risse"], ["Prop", "stuetzen"], ["splinter", "stuetzen"], ["Splinter", "stuetzen"], ["Dust", "staub"], ["ignite", "staub"], ["Ignite", "staub"], ["glow", "glut"], ["smolder", "glut"], ["white-hot", "glut"], ["White-hot", "glut"], ["hot", "glut"], ["heat", "glut"], ["Heat", "glut"], ["Kiln", "meiler"], ["Smoke", "rauch"], ["ash", "rauch"], ["burn", "rauch"], ["Burn", "rauch"], ["Quota", "mass"], ["Spot\u00a0On", "mass"], ["point", "mass"], ["Sight", "peilung"], ["reveal", "peilung"], ["Marker", "festpunkt"], ["marked", "festpunkt"], ["Birdcall", "lockruf"], ["bird", "schwarm"], ["Bird", "schwarm"], ["peck", "schwarm"], ["Peck", "schwarm"], ["move", "lockruf"], ["cage", "kaefig"], ["Captive", "kaefig"], ["Block", "deckung"], ["Light", "licht"]],
	"zh": [["裂痕", "risse"], ["崩裂", "risse"], ["支柱", "stuetzen"], ["剥落", "stuetzen"], ["粉尘", "staub"], ["引燃", "staub"], ["白热", "glut"], ["烧红", "glut"], ["微燃", "glut"], ["更烫", "glut"], ["变烫", "glut"], ["火候", "glut"], ["炭窑", "meiler"], ["烟", "rauch"], ["灰烬", "rauch"], ["烧掉", "rauch"], ["烧毁", "rauch"], ["定额", "mass"], ["度量", "mass"], ["分毫不差", "mass"], ["数字", "mass"], ["观测", "peilung"], ["明牌", "peilung"], ["标桩", "festpunkt"], ["标记", "festpunkt"], ["鸟哨", "lockruf"], ["移动", "lockruf"], ["鸟笼", "kaefig"], ["俘虏", "kaefig"], ["鸟群", "schwarm"], ["鸟", "schwarm"], ["啄", "schwarm"], ["格挡", "deckung"], ["灯火", "licht"], ["升温", "glut"], ["热", "glut"], ["窑", "meiler"], ["笼中", "kaefig"]],
	"ru": [["Трещин", "risse"], ["Разлом", "risse"], ["Подпор", "stuetzen"], ["расщепл", "stuetzen"], ["Расщепл", "stuetzen"], ["Пыл", "staub"], ["вспых", "staub"], ["Вспых", "staub"], ["подож", "staub"], ["Подож", "staub"], ["поджиг", "staub"], ["Поджиг", "staub"], ["раскал", "glut"], ["Раскал", "glut"], ["добела", "glut"], ["тлеет", "glut"], ["горяч", "glut"], ["нагре", "glut"], ["Печ", "meiler"], ["Дым", "rauch"], ["пеп", "rauch"], ["сгор", "rauch"], ["Сгор", "rauch"], ["сжига", "rauch"], ["сожг", "rauch"], ["Сожг", "rauch"], ["сожж", "rauch"], ["Норм", "mass"], ["Мер", "mass"], ["Точь", "mass"], ["числ", "mass"], ["Замер", "peilung"], ["открыт", "peilung"], ["Открыт", "peilung"], ["Вех", "festpunkt"], ["помечен", "festpunkt"], ["Манок", "lockruf"], ["Манк", "lockruf"], ["перел", "lockruf"], ["пересад", "lockruf"], ["Пересад", "lockruf"], ["Стая", "schwarm"], ["Стаи", "schwarm"], ["Стаю", "schwarm"], ["птиц", "schwarm"], ["Птиц", "schwarm"], ["клю", "schwarm"], ["Клю", "schwarm"], ["клетк", "kaefig"], ["Клетк", "kaefig"], ["Пленник", "kaefig"], ["Блок", "deckung"], ["Свет", "licht"], ["Добела", "glut"], ["жар", "glut"], ["Жар", "glut"], ["Нагре", "glut"], ["единиц", "mass"], ["клев", "schwarm"]],
	"es": [["Grieta", "risse"], ["Fractura", "risse"], ["Puntal", "stuetzen"], ["astill", "stuetzen"], ["Astill", "stuetzen"], ["Polvo", "staub"], ["inflam", "staub"], ["Inflam", "staub"], ["rojo", "glut"], ["incandescente", "glut"], ["tibia", "glut"], ["calient", "glut"], ["Calient", "glut"], ["arde", "glut"], ["Carbonera", "meiler"], ["Humo", "rauch"], ["ceniza", "rauch"], ["quem", "rauch"], ["Quem", "rauch"], ["Cuota", "mass"], ["Medida", "mass"], ["En\u00a0el", "mass"], ["número", "mass"], ["puntos", "mass"], ["Otea", "peilung"], ["descubiert", "peilung"], ["Descubiert", "peilung"], ["Hito", "festpunkt"], ["marcad", "festpunkt"], ["Marcad", "festpunkt"], ["Reclamo", "lockruf"], ["mueve", "lockruf"], ["Mueve", "lockruf"], ["mover", "lockruf"], ["pájaro", "schwarm"], ["Pájaro", "schwarm"], ["picote", "schwarm"], ["Picote", "schwarm"], ["Bandada", "schwarm"], ["jaula", "kaefig"], ["Jaula", "kaefig"], ["Cautiv", "kaefig"], ["Bloqueo", "deckung"], ["Luz", "licht"], ["Incandescente", "glut"], ["grado", "glut"], ["calor", "glut"], ["picotazo", "schwarm"], ["punto", "mass"], ["mov", "lockruf"], ["muev", "lockruf"]],
	"pt": [["Rachadura", "risse"], ["Ruptura", "risse"], ["Escora", "stuetzen"], ["lasc", "stuetzen"], ["Lasc", "stuetzen"], ["Pó", "staub"], ["inflam", "staub"], ["Inflam", "staub"], ["brasa", "glut"], ["incandescente", "glut"], ["morna", "glut"], ["quente", "glut"], ["Quente", "glut"], ["esquent", "glut"], ["Esquent", "glut"], ["Forno", "meiler"], ["Fumaça", "rauch"], ["cinzas", "rauch"], ["queim", "rauch"], ["Queim", "rauch"], ["Cota", "mass"], ["Medida", "mass"], ["Na\u00a0mosca", "mass"], ["número", "mass"], ["ponto", "mass"], ["Mirar", "peilung"], ["Mire", "peilung"], ["mirar", "peilung"], ["revelad", "peilung"], ["Marco", "festpunkt"], ["marcad", "festpunkt"], ["Marcad", "festpunkt"], ["Chamado", "lockruf"], ["mova", "lockruf"], ["Mova", "lockruf"], ["mover", "lockruf"], ["pássaro", "schwarm"], ["Pássaro", "schwarm"], ["bica", "schwarm"], ["Bica", "schwarm"], ["bique", "schwarm"], ["Bando", "schwarm"], ["gaiola", "kaefig"], ["Gaiola", "kaefig"], ["Cativ", "kaefig"], ["Bloqueio", "deckung"], ["Luz", "licht"], ["Incandescente", "glut"], ["grau", "glut"], ["calor", "glut"], ["mov", "lockruf"]],
}
static func wortfarbe(w: String, sonst: Color) -> Color:
	if Sprache.fremd():
		for q: Array in WORTFARBEN[Sprache.jetzt]: if w.begins_with(q[0]): return BLAU if q[1] == "deckung" else GOLD if q[1] == "licht" else ADER[q[1]]
		return sonst
	for q: Array in WORTFARBE: if w.begins_with(q[0]): return ADER[q[1]]
	if w.begins_with("Deckung"): return BLAU
	if w.begins_with("Licht"): return GOLD
	return sonst
static func _betont(w: String, sonst: Color) -> bool: return (w.length() > 0 and (w[0].is_valid_int() or (w.length() > 1 and w[0] == "+" and w[1].is_valid_int()))) or wortfarbe(w, sonst) != sonst
static var _satz := {}
## Bricht den Text um. Gibt [[Breite, [[x, Wort, fett, live], ...]], ...] zurueck. live: 1 = [+7] im Text, -1 = [-7], sonst 0
static func setze(s: String, gr: int, b: float) -> Array:
	s = Sprache.t(s) if Sprache.fremd() else Mass.sprich(s, wer); var k := "%s|%d|%d" % [s, gr, roundi(b)]; if _satz.has(k): return _satz[k]
	var o := []; var z := []; var x := 0.0; var leer := _breit(" ", gr); var ganz: Array = WORTFARBEN.zh.map(func(q: Array) -> String: return q[0]) if Sprache.jetzt == "zh" else []
	for absatz: String in s.replace(" %", "\u00a0%").split("\n"):
		for st: Array in Sprache.stuecke(absatz, ganz):
			var w: String = st[0]; var luecke: float = leer if st[1] else 0.0; var live := 0; var kl := w.find("["); if kl >= 0 and w.substr(kl + 1, 1) in ["+", "-"]: live = 1 if w[kl + 1] == "+" else -1; w = w.left(kl) + w.substr(kl + 2).replace("]", "")
			var fett := live != 0 or _betont(w, BEIN); var wb := _breit(w, gr, "fett" if fett else "text")
			if not z.is_empty() and x + luecke + wb > b: o.append([x, z]); z = []; x = 0.0
			if not z.is_empty(): x += luecke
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
			var wort: String = w[1]; var kern := wort.rstrip(".,:;，。：；、"); var t := schrift("fett" if w[2] else "text"); ci.draw_string(t, Vector2(x + w[0], y), kern, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(BESSER if w[3] > 0 else SCHLECHTER if w[3] < 0 else wortfarbe(wort, f), f.a))
			if kern != wort: ci.draw_string(t, Vector2(x + w[0] + _breit(kern, gr, "fett" if w[2] else "text"), y), wort.substr(kern.length()), HORIZONTAL_ALIGNMENT_LEFT, -1, gr, f)
		y += zh
	return l.size() * zh
## Erzaehlter Text: ohne hervorgehobene Stichworte
static func prosa(ci: CanvasItem, r: Rect2, s: String, gr: int, f := BEIN) -> float: s = Sprache.umbruch(Sprache.t(s)); var t := schrift("text"); ci.draw_multiline_string(t, Vector2(r.position.x, r.position.y + gr * 0.86), s, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, gr, -1, f); return t.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, gr).y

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
	"umsetzen": ["Umsetzen‖Vogel", "Ein Vogel wechselt den Platz, durch einen Flug oder durch eine Karte."],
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
	var d := Blatt.daten(k.id); var t := Blatt.urtext(k); var o := []
	if d.art == "schicht": o.append("schicht")
	if d.art == "fluch": o.append("fluch")
	if k.has("eis"): o.append("eis")
	if Pirmin.KARTEN.has(k.id) or Pirmin.SCHICHTEN.has(k.id): for q: Array in [["Vogel", "voegel"], ["Vögel", "voegel"], ["fliegt", "voegel"], ["pick", "picken"], ["Pick", "picken"], ["Lockruf", "lockruf"], ["msetzen", "umsetzen"], ["mgesetzt", "umsetzen"], ["Flug", "umsetzen"], ["Käfig", "kaefig"], ["Gefangene", "gefangene"]]: if q[0] in t and not q[1] in o: o.append(q[1])
	if d.get("alles", false): o.append("alles")
	for q: Array in [["Bruch", "bruch"], ["Riss", "risse"], ["Stütze", "stuetze"], ["erpuff", "verpufft"], ["Staub", "staub"], ["Deckung", "deckung"], ["Licht", "licht"], ["Wucht", "wucht"], ["mürbe", "muerbe"], ["lende", "blendung"], ["Stein", "stein"], ["Einmalig", "einmalig"], ["orausschau", "vorausschau"], ["ntdecke", "entdecke"], ["erbrauche ", "verbrauche"], ["eißglüh", "weiss"], ["heiß", "glut"], ["glüh", "glut"], ["Stufe", "glut"], ["Meiler", "meiler"], ["Rauch", "rauch"], ["erbrenn", "verbrennen"], ["verbrannt", "verbrennen"], ["Soll", "soll"], ["Punktlandung", "landung"], ["gelegt", "soll"], ["Maß", "soll"], ["Peil", "peilung"], ["peil", "peilung"], ["offen", "offen"], ["Festpunkt", "fest"], ["arkiert", "fest"], ["Abweichung", "abweichung"], ["Brandmal", "brandmal"], ["Brusttasche", "behalten"]]: if q[0] in t and not q[1] in o: o.append("soll" if wer == "hedwig" and q[1] == "licht" else q[1])
	return o
