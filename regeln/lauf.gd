class_name Lauf
extends RefCounted
## Ein ganzer Abstieg: Deck, Relikte, Lohn, Grubenplan, Beute und die Wahl zwischen Auffahren und Tiefer.
## phase sagt, welche Entscheidung ansteht: schlussstein, weg, kampf, beute, truhe, rast, handel, fund, auswahl, wende, herzstueck, verwerfung, segen, schrein, ende
## ausbau = was der dauerhafte Fortschritt mitgibt (siehe fortschritt.gd). Leer = alles freigeschaltet, nichts verstaerkt.

const KARTENRANG := {"kampf": [64, 30, 6], "brocken": [42, 44, 14], "waechter": [0, 0, 100]}   # haeufig, selten, kostbar
const LEGENDE := {"kampf": 0, "brocken": 15, "waechter": 100}      # Prozent, zu denen eine der Karten legendaer ist
static var ohne_legenden := false      # nur fuer Messungen (tests/messe.gd)
const LOHN := {"kampf": [12, 20], "brocken": [28, 38], "waechter": [60, 75]}
const ERZ := {"kampf": 2, "brocken": 7, "waechter": 18}
const TRANK := 35              # Prozent, zu denen nach einem Kampf ein Trank liegen bleibt. Steigt nach jedem Kampf ohne, faellt nach jedem mit
const TRANK_SCHRITT := 12
const NEU_AUSLEGEN := [40, 70, 100]      # so viel kostet es, wenn Krummholz seine Ware austauscht
const AUFWAERMEN := 3          # so viele Kaempfe weit reicht Odilies Schlafpulver
const FALLEN := 0.6           # so viel Erz bleibt, wenn sie unten faellt

var saat := 0
var z := RandomNumberGenerator.new()
var leben := 0
var leben_max := 0
var deck: Array = []
var relikte: Array[String] = []
var schluss := ""
var verwerfungen: Array[String] = []
var zone := "alter_mann"
var traenke: Array[String] = []      # am Guertel
var trank_glueck := TRANK
var lohn := 60
var erz := 0
var sohle := 1
var plan: Array[Dictionary] = []
var etage := -1                # -1 = noch vor dem ersten Knoten
var spalte := -1
var spur: Array[int] = []      # gewaehlte Spalten dieser Sohle, fuer die Zeichnung des Wegs
var phase := "weg"
var angebot := {}              # was gerade zur Wahl steht
var naechste_nr := 0
var kaempfe := 0
var entfernt := 0
var ausgang := ""              # "", "aufgefahren" oder "gefallen"
var ausbau := {}
var stat := {}                 # Zaehler fuer Faehrten und Schichtbuch. Namen auf _hoch merken den Hoechstwert, alle anderen zaehlen zusammen
var gespielt := {}             # Kartenkennung -> wie oft gespielt, fuer die Praegung
var reife := {}                # Relikt -> gewonnene Kaempfe, fuer die Patina
var merk := {}                 # was sich Funde ueber den Abstieg hinaus merken
var gesehen: Array[String] = []   # Funde dieses Abstiegs
var wuehlen := 0               # so oft darf sie auf dieser Sohle noch neue Karten aufdecken
var funke := false             # Letzter Funke schon verbraucht
var start := {}                # wie es losging: aspekt, tiefendruck, tag (Datum als Zahl, 0 = keiner), mods (Tagesregeln), segen, warm
var schluss_mehr: Array[String] = []      # weitere Schlusssteine neben dem ersten
var ohne_stein := false        # Schlussstein der ersten Sohle gegen ein Herzstueck getauscht
var warm := 0                  # so viele Kaempfe beginnen Gegner noch mit 1 Leben
var gestaehlt := false         # am Fuellort gestaehlt: 2 Wucht im naechsten Kampf
var gesaeubert := 0            # Sohle, auf der sie am Fuellort zuletzt eine Karte entfernt hat
var schutz := 0                # so viele Flueche wehrt der Talisman noch ab
var brocken_sohle := 0         # besiegte Brocken dieser Sohle
var gemeldet: Array[String] = []          # Erfolge, die waehrend dieses Abstiegs schon gezeigt wurden
var stein := 0                 # so viel Stein sitzt in ihrem Arm (siehe ader.gd)
var brand := 0                 # Brandmale (siehe glut.gd)
var abweichung := 0            # so oft hat sich der Berg geirrt (siehe mass.gd)
var gefangen: Array = []       # wen Pirmin im Kaefig hat (siehe schwarm.gd)
var letzter := ""              # Kennung des Gegners, der sie zuletzt besiegt hat
var temp_effekte: Array = []   # zeitlich begrenzte Boni aus Segen und Funden: {"noch": int, "sohle": bool, "dauer": bool, "quelle": Dictionary}

## start_ leer = Hauerin ohne Segen und Druck, so wie Tests und Messungen sie brauchen
static func neu(saat_: int, ausbau_ := {}, start_ := {}) -> Lauf:
	var l := Lauf.new(); l.saat = saat_; l.z.seed = saat_; l.ausbau = ausbau_; l.start = start_.duplicate(true); l.merk = ausbau_.get("merk", {}).duplicate()
	var a: Dictionary = Helden.ASPEKTE[l.aspekt()]; l.leben = a.leben; l.leben_max = a.leben
	var deck_: Array = a.deck.duplicate(); var scharf: Array = ausbau_.get("scharf", []).duplicate()
	for t: Array in ausbau_.get("tausch", []): if t[0] in deck_: deck_[deck_.find(t[0])] = t[1]
	for k: String in deck_: var id := k.trim_suffix("+"); l.nimm_karte(id, k != id or id in scharf); scharf.erase(id)
	var n := l.lauf_wert("max"); l.leben_max += n; l.leben += n; l.lohn += l.lauf_wert("start_lohn"); l.wuehlen = l.lauf_wert("wuehlen")
	for r: String in a.relikte: l.nimm_relikt(r)
	l.schaerfe_zufaellig(l.lauf_wert("start_scharf")); for i in l.lauf_wert("start_taub"): l.nimm_karte("taubes_gestein")
	for i in l.lauf_wert("start_fluch"): l.nimm_karte(l._fluch())
	for i in l.lauf_wert("start_relikt"): var r := l._relikt(); if r != "": l.nimm_relikt(r)
	for i in l.lauf_wert("start_stein"): l._noch_ein_stein()
	l.leben = maxi(l.leben * (100 + l.lauf_wert("start_leben_p")) / 100, 1); l._neuer_plan()
	if start_.get("segen", false): l.phase = "segen"; l.angebot = {"wahl": l._segen()}
	return l
func aspekt() -> String: return start.get("aspekt", "hauerin")
func held() -> String: return Helden.von(aspekt())
## Die Probeschicht: zwei kurze Sohlen, auf denen alle Gegner mit eigener Regel sicher vorkommen
const PROBE := {1: {4: ["leerer_kittel"], 5: ["grubenpferd"], 11: ["steiger"], 14: ["alter_mann"]}, 2: {4: ["haustuer"], 5: ["haustuer", "briefschwarm"], 11: ["karussell"], 14: ["buergermeister"]}}
const PROBE_AB := 3            # Etage, auf der sie einsteigt
const PROBE_PLAN := {4: "kampf", 5: "kampf", 9: "fuellort", 11: "brocken"}
func probe() -> bool: return start.get("probe", false)
func druck() -> int: return int(start.get("tiefendruck", 0))
## Ist ein Ausbau der Kaue da? Ohne Fortschritt (Tests, Tages-Abstieg) gilt alles als ausgebaut
func hat_kaue(id: String) -> bool: return ausbau.is_empty() or id in ausbau.get("kaue", [])
## Zufall fuer Dinge, die feststehen sollen, ohne den Hauptzufall zu verschieben
func _eigener(was: String) -> RandomNumberGenerator: var q := RandomNumberGenerator.new(); q.seed = hash([saat, sohle, was]); return q
func _neuer_plan() -> void:
	plan = Weg.neu(z, lauf_wert("brocken_mehr")); var q := _eigener("schrein"); if q.randi_range(1, 100) <= (95 if hat_kaue("schrein_sinn") else 60): Weg.schrein(plan, q)
	if probe():
		for e: int in PROBE_PLAN: for s: int in plan[e]: plan[e][s].art = PROBE_PLAN[e]; plan[e][s].dunkel = false
		etage = PROBE_AB; spalte = Weg.einstiege(plan)[0]; spur.assign([spalte]); for e in PROBE_AB: spalte = plan[e][spalte].nach[0]; spur.append(spalte)
	_entzuende()
func _entzuende() -> void: Weg.entzuende(plan, _eigener("feuer"), 99 if lauf_wert("alle_brennen") > 0 else 1 + lauf_wert("brenner") + (1 if hat_kaue("schrein_sinn") else 0))
## Was am Ende dieser Sohle wartet. Steht von Anfang an fest, mit Tiefendruck 20 sind es zwei
func waechter() -> Array:
	if probe() and PROBE.has(sohle): return [PROBE[sohle][Weg.ETAGEN]]
	var l := Zonen.gruppen(zone, "waechter").duplicate(); var q := _eigener("waechter"); var o := []
	for n in mini(2 if sohle >= 3 and lauf_wert("zwei_waechter") > 0 else 1, l.size()): var i := q.randi_range(0, l.size() - 1); o.append(l[i]); l.remove_at(i)
	return o
## Alles, was ausserhalb von Relikten, Geaeder und Verwerfungen noch gilt: Tagesregeln und Tiefendruck
func _regeln() -> Array: return start.get("mods", []).map(func(m: String) -> Dictionary: return Segen.TAG[m]) + Tiefe.DRUCK.slice(0, druck())

func zaehle(n: String, w := 1) -> void: stat[n] = maxi(stat.get(n, 0), w) if n.ends_with("_hoch") else int(stat.get(n, 0)) + w
## Flueche wehrt der Talisman ab, solange er kann
func nimm_karte(id: String, plus := false) -> void:
	if Blatt.fluch(id): zaehle("flueche"); if schutz > 0: schutz -= 1; zaehle("fluch_abgewehrt"); return
	var k := Blatt.neu(id, naechste_nr, plus); naechste_nr += 1; var p: int = ausbau.get("praegung", {}).get(id, 0); if p > 0: k["praeg"] = p
	deck.append(k)
func patina(r: String) -> Array: return ausbau.get("patina", {}).get(r, [0, -1])
func _mit(r: String) -> Dictionary: return Relikte.mit(r, patina(r), held())
func lauf_wert(n: String) -> int:
	var s := 0
	for r in relikte: s += int(_mit(r).get("lauf", {}).get(n, 0))
	for q: Dictionary in ausbau.get("quellen", []): s += int(q.get("lauf", {}).get(n, 0))
	for v in verwerfungen: s += int(Tiefe.verwerfung(v).get("lauf", {}).get(n, 0))
	for q: Dictionary in _regeln(): s += int(q.get("lauf", {}).get(n, 0))
	for e: Dictionary in temp_effekte: s += int(e.get("quelle", {}).get("lauf", {}).get(n, 0))
	return s
func nimm_relikt(id: String) -> void:
	relikte.append(id); var d: Dictionary = _mit(id).get("lauf", {}); var n: int = d.get("max", 0); leben_max = maxi(leben_max + n, 10); leben = clampi(leben + n, 1, leben_max); zaehle("relikte_hoch", relikte.size())
	lohn += int(d.get("lohn_jetzt", 0)); heile(d.get("heile_jetzt", 0)); schaerfe_zufaellig(d.get("schaerfe_jetzt", 0))
	for i in int(d.get("trank_jetzt", 0)): nimm_trank(zufallstrank())
	if d.has("trank_fest") and not nimm_trank(d.trank_fest): nimm_trank(d.trank_fest, 0)
	schutz += int(d.get("fluch_schutz", 0)); for i in int(d.get("schluss_jetzt", 0)): _noch_ein_stein()
	for i in int(d.get("fluch_jetzt", 0)): nimm_karte(_fluch())
	for i in int(d.get("relikte_jetzt", 0)): var r := _relikt(); if r != "": nimm_relikt(r)
func schaerfe_zufaellig(wie_oft: int) -> void:
	for n in wie_oft:
		var l := []; for i in deck.size(): if not deck[i].plus and not Blatt.hindernis(deck[i].id): l.append(i)
		if l.is_empty(): return
		deck[l[z.randi_range(0, l.size() - 1)]].plus = true

func _fluch() -> String: var l := Flueche.D.keys(); return l[z.randi_range(0, l.size() - 1)]
## Alle Schlusssteine, die sie traegt
func steine() -> Array: return ([schluss] if schluss != "" else []) + schluss_mehr
func _steine_frei() -> Array: return Relikte.SCHLUSSSTEINE.keys().filter(func(s: String) -> bool: return not s in steine() and Helden.passt(held(), Relikte.SCHLUSSSTEINE[s].ader))
func _noch_ein_stein() -> void: var l := _steine_frei(); if not l.is_empty(): schluss_mehr.append(l[z.randi_range(0, l.size() - 1)])

# --- Odilies Segen und der Schrein ---
## Vier Angebote: ohne Preis, fuer das Deck, fuer den Anfang, mit Preis. Mit Ausbau dazu ein Herzstueck. Wer zuletzt frueh gefallen ist, bekommt statt des ersten ihr Schlafpulver.
func _segen() -> Array:
	var q := _eigener("segen"); var o := []; var wer := held()
	for art: String in ["sicher", "deck", "taktik", "gier"]:
		var l := Segen.D.keys().filter(func(s: String) -> bool: return Segen.D[s].art == art and Segen.D[s].get("held", "") in ["", wer])
		o.append(Segen.D[l[q.randi_range(0, l.size() - 1)]].duplicate(true))
	if start.get("warm", false): o[0] = {"art": "warm", "name": "Odilies Schlafpulver", "text": "In den ersten %d Kämpfen beginnen alle Gegner mit 1 Leben." % AUFWAERMEN, "tun": [["warm", AUFWAERMEN]], "bild": "relikt/waermflasche"}
	if hat_kaue("odilie_plus"): var h: String = Relikte.HERZ.keys()[q.randi_range(0, Relikte.HERZ.size() - 1)]; o.append({"art": "herz", "name": Relikte.HERZ[h].name, "text": Relikte.HERZ[h].text + " Dafür gibt es auf der ersten Sohle keinen Schlussstein.", "tun": [["herz", h]], "bild": "relikt/" + h})
	return o
## Gibt zurueck, was sie bekommen hat, soweit es nicht im Angebot stand
func nimm_segen(i: int) -> String:
	assert(phase == "segen"); var tun: Array = angebot.wahl[i].tun; phase = "weg"; angebot = {}; zaehle("segen"); for t: Array in tun: _f(t)
	var s := _bekommen(); if phase == "weg": angebot = {}
	return s
func _bekommen() -> String:
	var s := ""
	for q: String in angebot.get("fund_relikte", []): s += "\n" + (Sprache.f("Du findest: %s.", Relikte.daten(q).name) if q != "" else Sprache.t("Aber die Kiste ist leer. 40 Lohn."))
	for t: String in angebot.get("fund_traenke", []): s += "\n" + Sprache.f("An deinem Gürtel hängt jetzt: %s.", Traenke.D[t].name)
	if angebot.has("fund_karte"): s += "\n" + Sprache.f("Du nimmst mit: %s.", Blatt.daten(angebot.fund_karte).name)
	if angebot.has("fund_fluch"): s += "\n" + (Sprache.f("Ein Fluch heftet sich an dich: %s.", Blatt.daten(angebot.fund_fluch).name) if angebot.fund_fluch != "" else Sprache.t("Dein Talisman wehrt den Fluch ab."))
	return s
## Der Schrein der Tiefe: verdoppeln, opfern oder fluch. "" = weitergehen. Was er nimmt und gibt, steht vorher da.
func _lade_schrein() -> void:
	var l := relikte.filter(func(r: String) -> bool: return not Relikte.herz(r)); var k := _aus_rang("k")
	angebot = {"opfer": "" if l.is_empty() else l[z.randi_range(0, l.size() - 1)], "fluch": _fluch(), "karte": k[z.randi_range(0, k.size() - 1)]}
func nimm_schrein(was: String) -> String:
	assert(phase == "schrein"); var a := angebot; phase = "weg"; angebot = {}
	match was:
		"verdoppeln": _f(["wahl", "verdoppeln"])
		"opfern": _f(["relikt"]); _f(["relikt"]); relikte.erase(a.opfer)      # erst danach weg, sonst kaeme es gleich zurueck
		"fluch": _f(["fluch", a.fluch]); nimm_karte(a.karte, true); angebot["fund_karte"] = a.karte
	if was != "": zaehle("schreine")
	var s := _bekommen(); if phase == "weg": angebot = {}
	return s

# --- Traenke ---
## Zuschlag in Prozent auf alles, was Traenke bewirken
func trank_mehr() -> int:
	var s := 0
	for r in relikte: s += int(_mit(r).get("mod", {}).get("trank_mehr", 0))
	for q: Dictionary in ausbau.get("quellen", []): s += int(q.get("mod", {}).get("trank_mehr", 0))
	return s
func guertel() -> int: return maxi(Traenke.PLAETZE + lauf_wert("guertel"), 1)
func zufallstrank() -> String:
	var ad := adern(); var l: Array = (ausbau.get("traenke", Traenke.D.keys()) as Array).filter(func(t: String) -> bool: var a: String = Traenke.D[t].get("ader", ""); return (a == "" or a in ad) and not Traenke.D[t].get("nur_relikt", false) and not (t == "lebenswasser" and t in traenke))
	return l[z.randi_range(0, l.size() - 1)]
## Haengt einen Trank an den Guertel. statt = Platz, dessen Trank dafuer weggegossen wird. false = kein Platz
func nimm_trank(id: String, statt := -1) -> bool:
	if statt >= 0 and statt < traenke.size(): traenke[statt] = id; zaehle("traenke_gefunden"); return true
	if traenke.size() >= guertel(): return false
	traenke.append(id); zaehle("traenke_gefunden"); return true
func giesse_weg(platz: int) -> void: traenke.remove_at(platz)
## Der Trank aus der Beute: einstecken, tauschen oder liegen lassen
func nimm_beutetrank(statt := -1) -> bool:
	if angebot.get("trank", "") == "" or not nimm_trank(angebot.trank, statt): return false
	angebot.trank = ""; return true
func heile(n: int) -> void: leben = mini(leben + (Ader.heilwert(n, stein) if n > 0 else n), leben_max)

# --- Weg ---
func moeglich() -> Array:
	if phase != "weg": return []
	if etage == Weg.ETAGEN - 1: return [0]                      # nach dem letzten Fuellort kommt der Waechter
	return Weg.einstiege(plan) if etage < 0 else plan[etage][spalte].nach
func knoten() -> Dictionary: return {"art": "waechter", "dunkel": false, "nach": []} if etage >= Weg.ETAGEN else plan[etage][spalte]
func gehe(s: int) -> void:
	assert(s in moeglich()); etage += 1; spalte = s; spur.append(s); var k := knoten(); angebot = {}
	zaehle("ort_" + zone); if k.dunkel: zaehle("dunkel"); lohn += lauf_wert("dunkel_lohn")
	if k.art in ["kampf", "brocken", "waechter"]: for i in lauf_wert("trank_vor_kampf"): nimm_trank(zufallstrank())
	match k.art:
		"kampf", "brocken": phase = "kampf"; angebot = {"gegner": _gruppe(k.art)}
		"waechter": phase = "kampf"; angebot = {"gegner": waechter()[0]}
		"truhe": var stein := sohle == 1 and not ohne_stein; phase = "schlussstein" if stein else "truhe"; angebot = {"wahl": _schlusswahl()} if stein else {"relikt": _relikt()}
		"schrein": phase = "schrein"; _lade_schrein()
		"fuellort": phase = "rast"
		"troedler": phase = "handel"; _lade_laden()
		"fund":
			var id := _fund(); phase = "fund"; angebot = {"id": id}; gesehen.append(id); zaehle("funde")
			lohn += lauf_wert("fund_lohn") + (15 if k.dunkel else 0); leben = clampi(leben + lauf_wert("fund_heil"), 1, leben_max)
## Je Ader ein Schlussstein, bei mehreren entscheidet das Los
func _schlusswahl() -> Array:
	var je := {}; var o := []; var alle: Array = (ausbau.get("schluss", Relikte.SCHLUSSSTEINE.keys()) as Array).filter(func(s: String) -> bool: return Helden.passt(held(), Relikte.SCHLUSSSTEINE[s].ader))
	for id: String in alle: var a: String = Relikte.SCHLUSSSTEINE[id].ader; if not je.has(a): je[a] = []
	for id: String in alle: je[Relikte.SCHLUSSSTEINE[id].ader].append(id)
	for a: String in je: o.append(je[a][z.randi_range(0, je[a].size() - 1)])
	return o
func _gruppe(art: String) -> Array:
	if probe() and PROBE.get(sohle, {}).has(etage): return PROBE[sohle][etage].duplicate()
	var l := Zonen.gruppen(zone, art if art != "kampf" else "leicht" if etage < 3 else "schwer")
	var alt: Array = get_meta("letzte", []); var g: Array = l[z.randi_range(0, l.size() - 1)]
	while g == alt: g = l[z.randi_range(0, l.size() - 1)]
	set_meta("letzte", g); return g
## Welche Art Kampf gerade ansteht: kampf, brocken oder waechter
func kampfart() -> String: return angebot.get("als", knoten().art)
func brennt() -> String:
	if angebot.get("extra", {}).has("brennt"): return str(angebot.extra.brennt)
	return knoten().get("brennt", "") if kampfart() == "brocken" and not angebot.has("aus_fund") else ""
func beginne_kampf(stumm := false) -> Kampf:
	var art := kampfart(); var q: Array = ausbau.get("quellen", []) + _regeln().filter(func(d: Dictionary) -> bool: return d.has("mod") or d.has("haken")); var zweiter: bool = angebot.get("zweiter", false)
	for e: Dictionary in temp_effekte: var qu: Dictionary = e.get("quelle", {}); if qu.has("mod") or qu.has("haken"): q.append(qu)
	if gestaehlt: q.append({"haken": [["kampfstart", [["wucht", 2]]]]})
	if art == "brocken" and lauf_wert("brocken_wucht") > 0: q.append({"mod": {"gegner_wucht": lauf_wert("brocken_wucht")}})
	if art == "waechter" and lauf_wert("waechter_panzer") > 0: q.append({"mod": {"waechter_panzer": lauf_wert("waechter_panzer")}})
	var lf := 1.0 + lauf_wert("leben_p") / 100.0; var sf := 1.0 + lauf_wert("schaden_p") / 100.0
	if art == "brocken": lf *= (1.0 + lauf_wert("brocken_p") / 100.0) * (1.0 - (lauf_wert("erster_brocken") / 100.0 if brocken_sohle == 0 else 0.0))
	elif art == "waechter": lf *= 1.0 + lauf_wert("waechter_p") / 100.0; sf *= 1.0 + lauf_wert("waechter_p") / 100.0
	return Kampf.beginne({"held": held(), "leben": leben, "max": leben_max, "deck": deck, "relikte": relikte, "schluss": schluss, "schluss_mehr": schluss_mehr, "verwerfungen": verwerfungen, "patina": ausbau.get("patina", {}), "quellen": q, "funke": funke, "stein": stein, "brand": brand, "abweichung": abweichung, "gefangen": gefangen, "gegner": angebot.gegner, "art": art, "traenke": traenke, "sohle": sohle, "saat": hash([saat, sohle, etage, spalte] + ([2] if zweiter else [])), "stumm": stumm,
		"brennt": brennt(), "leben_f": lf, "schaden_f": sf, "schwach": warm > 0, "haerte": haerte(art)})
## Nach welcher Zeile der Haertetabelle (tiefe.gd) gekaempft wird
func haerte(art: String) -> String: return "probe" if probe() else "leicht" if art == "kampf" and etage < 3 else art

# --- Nach dem Kampf ---
func beende_kampf(k: Kampf) -> void:
	kaempfe += 1; funke = funke or int(k.h.get("funke", 0)) > 0; zaehle("kaempfe"); zaehle("sohle_hoch", sohle)
	for q: String in k.zaehl: if not q.ends_with("_zug"): zaehle(q, k.zaehl[q])
	for id: String in k.verlauf: gespielt[id] = int(gespielt.get(id, 0)) + int(k.verlauf[id])
	var geschenkt := warm > 0; warm = maxi(warm - 1, 0); gestaehlt = false      # Kaempfe unter dem Schlafpulver zaehlen weder als unversehrt noch fuer die Patina
	var neu_temp := []
	for e: Dictionary in temp_effekte:
		var c := e.duplicate(true)
		if c.has("noch"): c.noch = int(c.noch) - 1
		if c.get("dauer", false) or c.get("sohle", false) or int(c.get("noch", 0)) > 0: neu_temp.append(c)
	temp_effekte = neu_temp
	if k.ausgang == "sieg" and k.zaehl.treffer_genommen == 0 and not geschenkt: zaehle("unversehrt")
	leben = k.h.leben; stein = int(k.h.stein); zaehle("stein_hoch", stein); leben_max = k.h.max; brand = int(k.h.brand); abweichung = int(k.h.abweichung); gefangen = k.gefangen.duplicate(true); deck = deck.filter(func(c: Dictionary) -> bool: return not c.nr in k.geopfert); traenke.assign(k.traenke)
	if k.ausgang == "tod": letzter = angebot.gegner[0]; _falle(); return
	var kn := knoten(); var art: String = angebot.get("als", kn.art); zaehle("sieg_" + art); if art != "kampf": zaehle("sieg_" + angebot.gegner[0])
	var feuer := brennt() != ""; if feuer: zaehle("sieg_brennend")
	if art == "brocken": brocken_sohle += 1
	if deck.any(func(c: Dictionary) -> bool: return Blatt.fluch(c.id)): zaehle("sieg_fluch")
	if not geschenkt: for r in relikte: reife[r] = int(reife.get(r, 0)) + 1
	heile(lauf_wert("heil_nach_kampf"))
	if art == "waechter": leben = leben_max      # nach jedem Waechter ganz geheilt, auch mit Stein im Arm
	if art == "waechter" and not angebot.get("zweiter", false) and waechter().size() > 1: angebot = {"gegner": waechter()[1], "zweiter": true}; return      # gleich weiter zum zweiten
	if art == "waechter" and sohle == 3: zaehle("druck_frei_hoch", mini(druck() + 1, Tiefe.DRUCK.size())); if druck() > 0: zaehle("tiefendruck_hoch", druck())
	var extra: Dictionary = angebot.get("extra", {})
	var fund_erz := roundi((roundi(ERZ[art] * (1.0 + 0.5 * (sohle - 1))) * (2 if feuer else 1) + (lauf_wert("erz_brocken") if art != "kampf" else 0)) * (1.0 + 0.05 * druck()) * (1.0 + lauf_wert("erz_p") / 100.0)) * (2 if extra.get("erz_doppel", false) else 1); erz += fund_erz
	var g: Array = LOHN[art]; var n := z.randi_range(g[0], g[1]) * maxi(100 + lauf_wert("lohn_p"), 0) / 100 + (lauf_wert("lohn_nach_kampf") if lauf_wert("lohn_p") > -500 else 0)
	if kn.dunkel: n = n * 3 / 2
	lohn = maxi(lohn + n + int(k.h.beute), 0)
	var wer: String = angebot.gegner[0]; var aus_fund: bool = angebot.has("aus_fund"); var karten := _mit_legende("waechter" if extra.get("legende_beute", false) else art, _karten(art, maxi(3 + lauf_wert("auswahl"), 1) + (1 if kn.dunkel else 0)))
	angebot = {"lohn": n, "erz": fund_erz, "als": art, "karten": karten}
	if art == "waechter": angebot["wer"] = wer
	if art == "brocken" or aus_fund:
		if int(extra.get("relikte", 1)) >= 2: var r0 := _relikt(); if r0 != "": nimm_relikt(r0)
		angebot["relikt"] = _relikt(); if angebot.relikt == "": angebot["ersatz"] = _schaerfe_eine(); erz += fund_erz; angebot.erz = fund_erz * 2      # nichts mehr uebrig: doppeltes Erz und eine geschaerfte Karte
	var chance := trank_glueck + lauf_wert("trank_p"); var hat := z.randi_range(1, 100) <= chance or feuer; trank_glueck += -TRANK_SCHRITT if hat else TRANK_SCHRITT; if hat: angebot["trank"] = zufallstrank()
	if feuer: var g_id := _schaerfe_eine(); if g_id != "": angebot["geschaerft"] = g_id
	phase = "beute"
## Schaerft eine zufaellige Karte und sagt welche. "" = keine mehr stumpf
func _schaerfe_eine() -> String:
	var vor := deck.map(func(c: Dictionary) -> bool: return c.plus); schaerfe_zufaellig(1)
	for i in deck.size(): if deck[i].plus != vor[i]: return deck[i].id
	return ""
## Freiwillig umkehren zaehlt wie fallen
func gib_auf() -> void: letzter = ""; _falle()
func _falle() -> void: zaehle("sohle_hoch", sohle); ausgang = "gefallen"; erz = int(erz * FALLEN); phase = "ende"
## Die erste Karte jedes Angebots passt meist zur staerksten Ader des Decks, die zweite ist meist eine Bruecke
## zwischen den beiden staerksten Adern. Der Rest ist frei gewuerfelt, davon ist etwa jede dritte Karte eine fuer alle Figuren.
## nur = "eigen": bloss Karten der Figur, "alle": bloss die fuer alle, "" = gemischt
func _karten(art: String, n: int, nur := "") -> Array:
	var o := []; var g: Array = KARTENRANG[art]; var ad := adern(); var versuche := 0; var teil := func(x: String) -> bool: return nur == "" or Blatt.fuer_alle(x) == (nur == "alle")
	n = mini(n, pool().filter(teil).size()); if nur == "alle": ad = []
	while o.size() < n:
		versuche += 1
		var w := z.randi_range(1, 100); var l := pool("h" if w <= g[0] else "s" if w <= g[0] + g[1] else "k").filter(teil); var alle := l
		if not ad.is_empty() and z.randf() < 0.6:
			if o.is_empty(): l = l.filter(func(x: String) -> bool: return ad[0] in Blatt.daten(x).ader)
			elif o.size() == 1: l = pool().filter(func(x: String) -> bool: var a: Array = Blatt.daten(x).ader; return a.size() == 2 and ad[0] in a and (ad.size() < 2 or ad[1] in a))
			elif nur == "": l = _mische_alle(l)
		elif not ad.is_empty() and nur == "": l = _mische_alle(l)
		if l.is_empty(): l = alle
		if l.is_empty() or versuche > 24: l = pool().filter(teil)      # anfangs sind manche Raenge noch fast leer
		var id: String = l[z.randi_range(0, l.size() - 1)]
		if not o.any(func(k: Dictionary) -> bool: return k.id == id): o.append({"id": id, "plus": z.randf() < minf(0.08 * (sohle - 1), 0.5) * (100 + lauf_wert("scharf_p")) / 100.0})
	return o
## Eine legendaere Karte an Stelle einer anderen: nach einem Waechter immer, nach einem Brocken manchmal, nie eine, die schon im Deck ist.
## Ob sie da ist, steht je Kampf fest. Neu aufdecken bringt hoechstens eine andere
func _mit_legende(art: String, l: Array) -> Array:
	var frei := Blatt.legenden(held()).filter(func(id: String) -> bool: return not deck.any(func(k: Dictionary) -> bool: return k.id == id))
	if ohne_legenden or frei.is_empty() or l.is_empty() or _eigener("legende%d" % etage).randi_range(1, 100) > int(LEGENDE[art]): return l
	var q := _eigener("welche%d_%d" % [etage, wuehlen]); var ad := adern().slice(0, 2); var gut := frei.filter(func(id: String) -> bool: return Blatt.daten(id).ader.is_empty() or Blatt.daten(id).ader[0] in ad)
	if not gut.is_empty() and q.randi_range(1, 100) <= 75: frei = gut      # meist passt sie zum Deck
	l[l.size() / 2] = {"id": frei[q.randi_range(0, frei.size() - 1)], "plus": false}; return l
## Die Karten fuer alle sind viele. Damit sie die eigenen nicht verdraengen, wuerfelt erst, aus welchem Topf die Karte kommt
func _mische_alle(l: Array) -> Array: var fuer := z.randi_range(1, 100) <= 32; return l.filter(func(x: String) -> bool: return Blatt.fuer_alle(x) == fuer)
## Adern des Decks, staerkste zuerst, der Schlussstein zaehlt wie drei Karten. Nur was mindestens zwei Karten hat.
func adern() -> Array:
	var n := {}
	for s: String in steine(): var a: String = Relikte.SCHLUSSSTEINE[s].ader; n[a] = n.get(a, 0) + 3
	for k: Dictionary in deck: for a: String in Blatt.daten(k.id).ader: n[a] = n.get(a, 0) + 1
	var l := n.keys().filter(func(a: String) -> bool: return n[a] > 1); l.sort_custom(func(a: String, b: String) -> bool: return n[a] > n[b] if n[a] != n[b] else a < b); return l
## Karten, die schon entdeckt sind
## Karten dieses Rangs. Eine neue Figur hat anfangs noch keine kostbaren freigeschaltet, dann gilt der naechstkleinere Rang
func _aus_rang(rang: String) -> Array[String]:
	var l := pool(rang); while l.is_empty() and rang != "h": rang = "s" if rang == "k" else "h"; l = pool(rang)
	return l
func pool(rang := "") -> Array[String]:
	var l := Blatt.pool(rang, held()); return l if not ausbau.has("karten") else l.filter(func(id: String) -> bool: return id in ausbau.karten)
func wuehle() -> void:
	assert(phase == "beute" and wuehlen > 0); wuehlen -= 1; var art: String = angebot.get("als", "kampf"); angebot.karten = _mit_legende(art, _karten(art, angebot.karten.size()))
func _relikt() -> String:
	var frei: Array = (ausbau.get("relikte", Relikte.D.keys()) as Array).filter(func(r: String) -> bool: return not r in relikte and Helden.passt(held(), Relikte.D[r].ader))
	return "" if frei.is_empty() else frei[z.randi_range(0, frei.size() - 1)]
## karte = Platz im Angebot, -1 verzichtet
func nimm_beute(karte: int) -> void:
	if angebot.get("relikt", "") != "": nimm_relikt(angebot.relikt)
	if karte >= 0: nimm_karte(angebot.karten[karte].id, angebot.karten[karte].plus)
	var wer: String = angebot.get("wer", ""); phase = "weg"; angebot = {}; if etage >= Weg.ETAGEN: phase = "wende"; angebot = {"wer": wer, "wahl": _herzen()}
func nimm_schlussstein(id: String) -> void: schluss = id; phase = "weg"; angebot = {}
func nimm_truhe() -> void:
	if angebot.relikt != "": nimm_relikt(angebot.relikt)
	phase = "weg"; angebot = {}

# --- Fuellort, Troedler, Fund ---
func rastwert() -> int: return leben_max * (45 if etage >= 0 and knoten().dunkel else 30) * maxi(100 + lauf_wert("rast_p"), 0) / 10000 + lauf_wert("rast_plus")
## Was davon wirklich ankommt, denn jeder Stein im Arm nimmt etwas weg
func rastheilung() -> int: return Ader.heilwert(rastwert(), stein)
func kann_rasten() -> bool: return lauf_wert("keine_rast") == 0
## Statt zu rasten nimmt sie die Spur der Eigenkraft ein Stueck zurueck: einen Stein aus dem Arm, ein Brandmal, eine Abweichung oder den schwaechsten Gefangenen
func kann_abschlagen() -> bool: return stein > 0 or brand > 0 or abweichung > 0 or not gefangen.is_empty()
func schlage_ab() -> void:
	assert(phase == "rast" and kann_abschlagen()); if stein > 0: stein -= 1
	elif abweichung > 0: abweichung -= 1
	elif not gefangen.is_empty(): gefangen.remove_at(Schwarm.schwacher_fang(gefangen))
	else: brand -= 1; leben_max += Glut.BRAND_LEBEN; leben += Glut.BRAND_LEBEN
	zaehle("abgeschlagen"); phase = "weg"
func geh_weiter() -> void: assert(phase == "rast"); phase = "weg"
func kann_saeubern() -> bool: return hat_kaue("fuellort_plus") and gesaeubert != sohle and not waehlbar("entfernen").is_empty()
func saeubere() -> void: assert(phase == "rast" and kann_saeubern()); gesaeubert = sohle; phase = "auswahl"; angebot = {"tun": "entfernen"}
func staehle() -> void: assert(phase == "rast" and hat_kaue("fuellort_plus")); gestaehlt = true; heile(5); phase = "weg"
func raste() -> void: assert(kann_rasten()); heile(rastwert()); phase = "weg"
func schaerfe(platz: int) -> void: deck[platz].plus = true; heile(lauf_wert("schaerf_heil")); phase = "weg"
func _preis(n: int) -> int: return n * maxi(100 + lauf_wert("preis_p") - (20 if etage >= 0 and knoten().dunkel else 0), 30) / 100
## Vierzehn Dinge: fuenf Karten der Figur, zwei fuer alle, drei Relikte, drei Traenke, eine Karte loswerden
func _lade_laden() -> void:
	var w := []
	for k: Dictionary in _karten("brocken", 5, "eigen") + _karten("brocken", 2, "alle"): var r: String = Blatt.daten(k.id).rang; w.append({"was": "karte", "id": k.id, "plus": k.plus, "preis": _preis({"h": 45, "s": 70, "k": 130}[r] + z.randi_range(-5, 5))})
	_ware(w, "relikt", 3, _relikt, 135, 160); _ware(w, "trank", 3, zufallstrank, 38, 52)
	var je := {}; for i in w.size(): w[i]["platz"] = i; w[i]["reihe"] = je.get(w[i].was, 0); je[w[i].was] = w[i].reihe + 1      # bleibt beim Kauf der anderen, damit die Auslage nicht verrutscht
	var l := w.filter(func(x: Dictionary) -> bool: return x.was == "karte"); var halb: Dictionary = l[_eigener("halb%d_%d" % [etage, angebot.get("neu", 0)]).randi_range(0, l.size() - 1)]; halb["halb"] = true; halb.preis = maxi(halb.preis / 2, 1)
	angebot = {"waren": w, "entfernen": angebot.get("entfernen", _preis(60 + 25 * entfernt)), "neu": angebot.get("neu", 0)}
## Zieht n verschiedene Dinge. Sind keine verschiedenen mehr da, bleibt die Reihe kuerzer
func _ware(w: Array, was: String, n: int, zieh: Callable, von: int, bis: int) -> void:
	var da := []; var versuche := 0
	while da.size() < n and versuche < 40: versuche += 1; var id: String = zieh.call(); if id != "" and not id in da: da.append(id); w.append({"was": was, "id": id, "plus": false, "preis": _preis(z.randi_range(von, bis))})
## Krummholz raeumt alles ein und legt anderes aus. Das kostet jedes Mal mehr. -1 = geht nicht (mehr)
func preis_neu() -> int: return NEU_AUSLEGEN[angebot.neu] if hat_kaue("laden_reroll") and angebot.get("neu", 99) < NEU_AUSLEGEN.size() else -1
func lege_neu_aus() -> bool:
	var p := preis_neu(); if p < 0 or p > lohn: return false
	lohn -= p; angebot.neu += 1; _lade_laden(); return true
func kaufe(n: int) -> bool:
	var w: Dictionary = angebot.waren[n]; if w.preis > lohn or (w.was == "trank" and traenke.size() >= guertel()): return false
	lohn -= w.preis; angebot.waren.remove_at(n)
	match w.was:
		"karte": nimm_karte(w.id, w.plus)
		"trank": nimm_trank(w.id)
		_: nimm_relikt(w.id)
	return true
func entferne(platz: int) -> bool:
	if angebot.get("entfernen", 9999) > lohn or not platz in waehlbar("entfernen"): return false
	lohn -= angebot.entfernen; deck.remove_at(platz); entfernt += 1; zaehle("entfernt"); angebot.entfernen = 9999; return true
func verlasse() -> void: phase = "weg"; angebot = {}

# --- Funde ---
## Funde gehoeren entweder zu einem Gebiet oder kommen ueberall vor, manche nur zu einer Figur.
## In einem neuen Gebiet zeigt sich zuerst eher dessen Eigenes; ungesehene Funde der eigenen Figur kommen haeufiger vor.
func _fund() -> String:
	var wer := held()
	var hier := (ausbau.get("funde", Funde.D.keys()) as Array).filter(func(f: String) -> bool: return Funde.D[f].get("zone", "") in ["", zone] and Funde.D[f].get("held", "") in ["", wer])
	var l := hier.filter(func(f: String) -> bool: return not f in gesehen)
	if l.is_empty(): for f: String in hier: gesehen.erase(f)
	if l.is_empty(): l = hier
	var helden := l.filter(func(f: String) -> bool: return Funde.D[f].get("held", "") == wer)
	if not helden.is_empty() and z.randf() < 0.38: l = helden
	else:
		var eigene := l.filter(func(f: String) -> bool: return Funde.D[f].get("zone", "") == zone)
		if not eigene.is_empty() and z.randf() < 0.5: l = eigene
	return l[z.randi_range(0, l.size() - 1)]
## Der Fund, wie er sich heute zeigt. Manche erinnern sich an fruehere Entscheidungen oder laufen ueber mehrere Schritte.
func fund() -> Dictionary:
	var d: Dictionary = Funde.D[angebot.id]
	if d.has("spaeter") and merk.has(d.spaeter.merk): d = d.spaeter
	if angebot.get("schritt", "") != "" and d.has("schritte") and d.schritte.has(angebot.schritt):
		var s: Dictionary = d.schritte[angebot.schritt]
		return {"name": s.get("name", d.name), "text": s.text, "wahl": s.wahl}
	return d
func fund_geht(i: int) -> bool:
	var b: Array = fund().wahl[i].get("braucht", []); if b.is_empty(): return true
	if b[0] == "fluch": return deck.any(func(k: Dictionary) -> bool: return Blatt.fluch(k.id))
	if b[0] == "eigenkraft": return kann_abschlagen()
	if b[0] == "leben": return leben > int(b[1])
	return (traenke.size() if b[0] == "traenke" else relikte.size() if b[0] == "relikte" else int(get(b[0]))) >= int(b[1])
## Fuehrt die Wahl aus und gibt zurueck, was geschieht. Danach steht phase auf weg, fund (naechster Schritt), auswahl, beute oder kampf.
func waehle_fund(i: int) -> String:
	assert(phase == "fund" and fund_geht(i)); var id: String = angebot.id; var w: Dictionary = fund().wahl[i]; phase = "weg"; angebot = {"glueck": true, "aus_fund": true}
	for t: Array in w.tun: _f(t)
	var gut: bool = angebot.get("glueck", true)
	var naechst: String = w.get("weiter", "") if gut else w.get("sonst_weiter", "")
	var s: String = Funde.folge(w.dann if gut else w.get("sonst", w.dann), held()); s = Sprache.t(s)
	s += _bekommen()
	if naechst != "" and phase == "weg": phase = "fund"; angebot = {"id": id, "schritt": naechst}
	elif phase == "weg": angebot = {}
	return s
func _f(t: Array) -> void:
	match t[0]:
		"lohn": lohn = maxi(lohn + int(t[1]), 0)
		"leben": leben = maxi(leben + int(t[1]), 1)
		"max": leben_max = maxi(leben_max + int(t[1]), 10); leben = clampi(leben + maxi(int(t[1]), 0), 1, leben_max)
		"heile": heile(t[1])
		"heile_p": heile(leben_max * int(t[1]) / 100)
		"erz": erz += int(t[1])
		"relikt":
			var r: String = t[1] if t.size() > 1 and not t[1] in relikte else _relikt(); angebot["fund_relikte"] = angebot.get("fund_relikte", []) + [r]
			if r != "": nimm_relikt(r)
			else: lohn += 40
		"karte": var id := Funde.karte(t[1], held()); nimm_karte(id); angebot["fund_karte"] = id
		"karte_rang": var l := _aus_rang(t[1]); var id: String = l[z.randi_range(0, l.size() - 1)]; nimm_karte(id); angebot["fund_karte"] = id
		"schaerfe": schaerfe_zufaellig(t[1])
		"trank":      # kein Platz am Guertel: Der Trank wird verkauft
			for n: int in t[1]:
				var id := zufallstrank()
				if nimm_trank(id): angebot["fund_traenke"] = angebot.get("fund_traenke", []) + [id]
				else: lohn += 25
		"trank_weg": if not traenke.is_empty(): traenke.remove_at(z.randi_range(0, traenke.size() - 1))
		"relikt_weg":
			var l := relikte.filter(func(q: String) -> bool: return not Relikte.herz(q)); if not l.is_empty(): relikte.erase(l[z.randi_range(0, l.size() - 1)])
		"karten": phase = "beute"; angebot.merge({"lohn": 0, "karten": _karten("brocken", t[1])}, true)
		"karten_rang":
			var l := _aus_rang(t[1]).duplicate(); var o := []
			while o.size() < int(t[2]) and not l.is_empty(): var id: String = l.pop_at(z.randi_range(0, l.size() - 1)); o.append({"id": id, "plus": z.randf() < minf(0.08 * (sohle - 1), 0.5) * (100 + lauf_wert("scharf_p")) / 100.0})
			phase = "beute"; angebot.merge({"lohn": 0, "karten": o}, true)
		"karte_legende":
			var frei := Blatt.legenden(held()).filter(func(id: String) -> bool: return not deck.any(func(k: Dictionary) -> bool: return k.id == id))
			if frei.is_empty(): frei = _aus_rang("k")
			var id: String = frei[z.randi_range(0, frei.size() - 1)]; nimm_karte(id); angebot["fund_karte"] = id
		"wuehlen": wuehlen += int(t[1])
		"temp":
			var art_t: String = t[3] if t.size() > 3 else ""
			if art_t == "sohle": temp_effekte.append({"sohle": true, "quelle": t[2].duplicate(true)})
			elif art_t == "dauer": temp_effekte.append({"dauer": true, "quelle": t[2].duplicate(true)})
			else: temp_effekte.append({"noch": int(t[1]), "quelle": t[2].duplicate(true)})
		"eigenkraft":
			var d_e := int(t[1])
			match held():
				"marthe": stein = clampi(stein + d_e, 0, Ader.STEIN_MAX)
				"jost":
					if d_e > 0: var neu_b := clampi(brand + d_e, 0, Glut.BRAND_MAX) - brand; brand += neu_b; leben_max = maxi(leben_max - neu_b * Glut.BRAND_LEBEN, 10); leben = mini(leben, leben_max)
					elif d_e < 0: var ab_b := mini(brand, -d_e); brand -= ab_b; leben_max += ab_b * Glut.BRAND_LEBEN; leben = mini(leben + ab_b * Glut.BRAND_LEBEN, leben_max)
				"hedwig": abweichung = clampi(abweichung + d_e, 0, Mass.ABW_MAX)
				"pirmin":
					if d_e < 0: for q_p in mini(-d_e, gefangen.size()): gefangen.remove_at(Schwarm.schwacher_fang(gefangen))
					elif d_e > 0 and not gefangen.is_empty(): var f_i := Schwarm.schwacher_fang(gefangen); gefangen[f_i] = gefangen[f_i].duplicate(); gefangen[f_i].n = int(gefangen[f_i].n) + d_e
		"verwandle_fluch":
			var fi := -1; for k_i in deck.size(): if Blatt.fluch(deck[k_i].id): fi = k_i; break
			if fi >= 0: deck.remove_at(fi); zaehle("entfernt")
			var l := _aus_rang("k"); var id: String = l[z.randi_range(0, l.size() - 1)]; nimm_karte(id, true); angebot["fund_karte"] = id
		"schaerfe_grund": for k_c: Dictionary in deck: if Blatt.daten(k_c.id).rang == "g": k_c.plus = true
		"heile_voll": leben = leben_max
		"trank_tausch": for p_i in traenke.size(): traenke[p_i] = zufallstrank()
		"wahl": if not waehlbar(t[1]).is_empty(): phase = "auswahl"; angebot["tun"] = t[1]; angebot["noch"] = int(t[2]) if t.size() > 2 else 1
		"fluch": var id: String = t[1] if t.size() > 1 else _fluch(); var vor := deck.size(); nimm_karte(id); angebot["fund_fluch"] = id if deck.size() > vor else ""
		"herz": nimm_relikt(t[1]); ohne_stein = true
		"warm": warm = int(t[1])
		"kampf": phase = "kampf"; angebot.merge({"gegner": t[1], "als": "brocken" if Zonen.gross(t[1][0]) else "kampf"}, true)
		"kampf_extra": phase = "kampf"; angebot.merge({"gegner": t[1], "als": "brocken" if Zonen.gross(t[1][0]) else "kampf", "extra": t[2].duplicate(true)}, true)
		"glueck":
			var gut := z.randi_range(1, 100) <= int(t[1]); angebot["glueck"] = gut
			for u: Array in (t[2] if gut else t[3]): _f(u)
		"merke": merk[t[1]] = true
		"vergiss": merk.erase(t[1])
		_: push_error("Unbekannter Fund " + str(t[0]))
## Plaetze im Deck, die fuer eine Auswahl infrage kommen
func waehlbar(tun: String) -> Array:
	var o := []
	for i in deck.size():
		var fluch := Blatt.hindernis(deck[i].id)
		if tun == "schaerfen" and (deck[i].plus or fluch) or tun == "verdoppeln" and (fluch or Blatt.legendaer(deck[i].id)): continue
		if tun in ["entfernen", "tauschen"] and deck.size() <= 5 and not fluch: continue      # Flueche darf man immer loswerden
		o.append(i)
	return o
func waehle_karte(platz: int) -> void:
	assert(phase == "auswahl"); var k: Dictionary = deck[platz]
	match angebot.tun:
		"schaerfen": k.plus = true
		"entfernen": deck.remove_at(platz); zaehle("entfernt")
		"verdoppeln": nimm_karte(k.id, k.plus)
		"tauschen": deck.remove_at(platz); var l := _aus_rang("s"); nimm_karte(l[z.randi_range(0, l.size() - 1)])
	if int(angebot.get("noch", 1)) > 1 and not waehlbar(angebot.tun).is_empty(): angebot.noch -= 1; return
	phase = "weg"; angebot = {}

# --- Auffahren oder tiefer ---
## So viel Erz bringt die naechste Sohle ungefaehr: sechs Kaempfe, ein Brocken, der Waechter
func erz_erwartung() -> int: return roundi((ERZ.kampf * 6 + ERZ.brocken + ERZ.waechter) * (1.0 + 0.5 * sohle) * (1.0 + 0.05 * druck()) * (1.0 + lauf_wert("erz_p") / 100.0))
## [Gebiet, Waechter] der naechsten Sohle, solange die Reihenfolge der Gebiete noch feststeht. Sonst leer
func ausblick() -> Array:
	if sohle >= Zonen.LISTE.size(): return []
	var alt := [sohle, zone]; sohle += 1; zone = Zonen.LISTE[sohle - 1]; var o := [zone, waechter()]; sohle = alt[0]; zone = alt[1]; return o
func fahre_auf() -> void: assert(phase == "wende"); zaehle("aufgefahren"); ausgang = "aufgefahren"; phase = "ende"
## Die drei Herzstuecke, die nach dem Waechter zur Wahl stehen, noch bevor man sich entscheidet. Eigener Zufall, damit Ansehen nichts verschiebt
func _herzen() -> Array:
	if probe() and sohle >= 2: return []
	var h: Array = Relikte.HERZ.keys().filter(func(q: String) -> bool: return not q in relikte)
	if sohle >= 4 or h.size() < 3: h.append_array(Relikte.TIEFEN_HERZ.keys().filter(func(q: String) -> bool: return (q != "herz_zweiter_stein" or not _steine_frei().is_empty()) and (q != "herz_tiefengier" or leben_max > 30)))
	var q := _eigener("herz"); var o := []; while o.size() < 3 and not h.is_empty(): o.append(h.pop_at(q.randi_range(0, h.size() - 1)))
	return o
## herz = welches Herzstueck mitkommt, "" = keines
func tiefer(herz := "") -> void:
	assert(phase == "wende" and (herz == "" or herz in angebot.wahl)); sohle += 1; zone = Zonen.naechste(sohle, zone, z); etage = -1; spalte = -1; spur.clear(); brocken_sohle = 0; temp_effekte = temp_effekte.filter(func(e: Dictionary) -> bool: return not e.get("sohle", false)); _neuer_plan(); heile((leben_max - leben) / 2); wuehlen = lauf_wert("wuehlen"); zaehle("sohle_hoch", sohle)
	if herz != "": nimm_relikt(herz); zaehle("herzen")
	_verwerfe()
## Nur noch fuer Spielstaende bis 0.8, in denen die Herzstuecke erst nach dem Tiefergehen kamen. "" = keines nehmen
func nimm_herzstueck(id: String) -> void:
	assert(phase == "herzstueck"); if id != "": nimm_relikt(id); zaehle("herzen")
	_verwerfe()
func _verwerfe() -> void:
	var frei: Array = Tiefe.VERWERFUNGEN.keys().filter(func(v: String) -> bool: return not v in verwerfungen); var o := []
	if frei.size() < 2: frei = Tiefe.ENDLOS.keys()
	while o.size() < mini(2, frei.size()): var v: String = frei[z.randi_range(0, frei.size() - 1)]; if not v in o: o.append(v)
	angebot = {"wahl": o}; phase = "verwerfung"
func nimm_verwerfung(id: String) -> void: verwerfungen.append(id); phase = "weg"; angebot = {}; _entzuende()

# --- Speichern ---
const FELDER := ["saat", "leben", "leben_max", "deck", "relikte", "schluss", "verwerfungen", "zone", "traenke", "trank_glueck", "lohn", "erz", "sohle", "plan", "etage", "spalte", "spur", "phase", "angebot", "naechste_nr", "kaempfe", "entfernt", "ausgang", "ausbau", "stat", "gespielt", "reife", "merk", "gesehen", "wuehlen", "funke", "letzter", "start", "schluss_mehr", "ohne_stein", "stein", "brand", "abweichung", "gefangen", "warm", "gestaehlt", "gesaeubert", "schutz", "brocken_sohle", "gemeldet", "temp_effekte"]
func sichern() -> Dictionary:
	var d := {"stand": z.state, "letzte": get_meta("letzte", [])}
	for f: String in FELDER: var v: Variant = get(f); d[f] = v.duplicate(true) if v is Array or v is Dictionary else v
	return d
## Aeltere Staende kennen manches noch nicht und anderes nicht mehr: Fehlendes behaelt seinen Anfangswert, Unbekanntes faellt heraus.
static func laden(d: Dictionary) -> Lauf:
	var l := Lauf.new()
	for f: String in FELDER:
		if not d.has(f): continue
		if l.get(f) is Array and f != "deck": (l.get(f) as Array).assign(d[f].duplicate(true))
		else: l.set(f, d[f].duplicate(true) if d[f] is Array or d[f] is Dictionary else d[f])
	l.verwerfungen.assign(l.verwerfungen.filter(func(v: String) -> bool: return Tiefe.gibt_es(v))); l.relikte.assign(l.relikte.filter(func(r: String) -> bool: return Relikte.gibt_es(r)))
	if l.phase == "handel" and l.angebot.has("waren"):      # Waren aus einer Fassung vor 0.2 kennen ihren Platz in der Reihe noch nicht
		var reihen := {}
		for q: Dictionary in l.angebot.waren: var nr: int = reihen.get(q.was, 0); reihen[q.was] = nr + 1; if not q.has("reihe"): q["reihe"] = nr
	if l.phase == "verwerfung":
		l.angebot.wahl = (l.angebot.wahl as Array).filter(func(v: String) -> bool: return Tiefe.gibt_es(v)); if l.angebot.wahl.is_empty(): l.angebot.wahl = ["harter_berg", "alte_rechnung"].filter(func(v: String) -> bool: return not v in l.verwerfungen)
		if l.angebot.wahl.is_empty(): l.phase = "weg"
	if l.phase == "wende" and not l.angebot.has("wahl"): l.angebot = {"wer": "", "wahl": l._herzen()}      # bis 0.8 kamen die Herzstuecke erst danach
	l.z.seed = l.saat; l.z.state = d.stand; l.set_meta("letzte", d.letzte); return l
