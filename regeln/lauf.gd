class_name Lauf
extends RefCounted
## Ein ganzer Abstieg: Deck, Relikte, Lohn, Grubenplan, Beute und die Wahl zwischen Auffahren und Tiefer.
## phase sagt, welche Entscheidung ansteht: schlussstein, weg, kampf, beute, truhe, rast, handel, fund, auswahl, wende, verwerfung, ende
## ausbau = was der dauerhafte Fortschritt mitgibt (siehe fortschritt.gd). Leer = alles freigeschaltet, nichts verstaerkt.

const KARTENRANG := {"kampf": [64, 30, 6], "brocken": [42, 44, 14], "waechter": [0, 0, 100]}   # haeufig, selten, kostbar
const LOHN := {"kampf": [12, 20], "brocken": [28, 38], "waechter": [60, 75]}
const ERZ := {"kampf": 2, "brocken": 7, "waechter": 18}
const FALLEN := 0.6           # so viel Erz bleibt, wenn sie unten faellt

var saat := 0
var z := RandomNumberGenerator.new()
var leben := Marthe.LEBEN
var leben_max := Marthe.LEBEN
var deck: Array = []
var relikte: Array[String] = []
var schluss := ""
var verwerfungen: Array[String] = []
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
var letzter := ""              # Kennung des Gegners, der sie zuletzt besiegt hat

static func neu(saat_: int, ausbau_ := {}) -> Lauf:
	var l := Lauf.new(); l.saat = saat_; l.z.seed = saat_; l.ausbau = ausbau_; l.merk = ausbau_.get("merk", {}).duplicate()
	var start: Array = Marthe.START.duplicate(); var scharf: Array = ausbau_.get("scharf", []).duplicate()
	for t: Array in ausbau_.get("tausch", []): start[start.find(t[0])] = t[1]
	for id: String in start: l.nimm_karte(id, id in scharf); scharf.erase(id)
	var n := l.lauf_wert("max"); l.leben_max += n; l.leben += n; l.lohn += l.lauf_wert("start_lohn"); l.wuehlen = l.lauf_wert("wuehlen")
	l.plan = Weg.neu(l.z); return l

func zaehle(n: String, w := 1) -> void: stat[n] = maxi(stat.get(n, 0), w) if n.ends_with("_hoch") else int(stat.get(n, 0)) + w
func nimm_karte(id: String, plus := false) -> void:
	var k := Blatt.neu(id, naechste_nr, plus); naechste_nr += 1; var p: int = ausbau.get("praegung", {}).get(id, 0); if p > 0: k["praeg"] = p
	deck.append(k)
func patina(r: String) -> Array: return ausbau.get("patina", {}).get(r, [0, -1])
func lauf_wert(n: String) -> int:
	var s := 0
	for r in relikte: s += int(Relikte.mit(r, patina(r)).get("lauf", {}).get(n, 0))
	for q: Dictionary in ausbau.get("quellen", []): s += int(q.get("lauf", {}).get(n, 0))
	for v in verwerfungen: s += int(Tiefe.VERWERFUNGEN[v].get("lauf", {}).get(n, 0))
	return s
func nimm_relikt(id: String) -> void:
	relikte.append(id); var n: int = Relikte.mit(id, patina(id)).get("lauf", {}).get("max", 0); leben_max += n; leben += n; zaehle("relikte_hoch", relikte.size())
func heile(n: int) -> void: leben = mini(leben + n, leben_max)

# --- Weg ---
func moeglich() -> Array:
	if phase != "weg": return []
	if etage == Weg.ETAGEN - 1: return [0]                      # nach dem letzten Fuellort kommt der Waechter
	return Weg.einstiege(plan) if etage < 0 else plan[etage][spalte].nach
func knoten() -> Dictionary: return {"art": "waechter", "dunkel": false, "nach": []} if etage >= Weg.ETAGEN else plan[etage][spalte]
func gehe(s: int) -> void:
	assert(s in moeglich()); etage += 1; spalte = s; spur.append(s); var k := knoten(); angebot = {}
	if k.dunkel: zaehle("dunkel")
	match k.art:
		"kampf", "brocken", "waechter": phase = "kampf"; angebot = {"gegner": _gruppe(k.art)}
		"truhe": phase = "schlussstein" if sohle == 1 else "truhe"; angebot = {"wahl": ausbau.get("schluss", Relikte.SCHLUSSSTEINE.keys())} if sohle == 1 else {"relikt": _relikt()}
		"fuellort": phase = "rast"
		"troedler": phase = "handel"; _lade_laden()
		"fund":
			var id := _fund(); phase = "fund"; angebot = {"id": id}; gesehen.append(id); zaehle("funde")
			if k.dunkel: lohn += 15
func _gruppe(art: String) -> Array:
	var l: Array = AlterMann.BROCKEN if art == "brocken" else AlterMann.WAECHTER if art == "waechter" else AlterMann.LEICHT if etage < 3 else AlterMann.SCHWER
	var alt: Array = get_meta("letzte", []); var g: Array = l[z.randi_range(0, l.size() - 1)]
	while g == alt: g = l[z.randi_range(0, l.size() - 1)]
	set_meta("letzte", g); return g
func beginne_kampf(stumm := false) -> Kampf:
	return Kampf.beginne({"leben": leben, "max": leben_max, "deck": deck, "relikte": relikte, "schluss": schluss, "verwerfungen": verwerfungen, "patina": ausbau.get("patina", {}), "quellen": ausbau.get("quellen", []), "funke": funke, "gegner": angebot.gegner, "sohle": sohle, "saat": hash([saat, sohle, etage, spalte]), "stumm": stumm})

# --- Nach dem Kampf ---
func beende_kampf(k: Kampf) -> void:
	kaempfe += 1; funke = funke or int(k.h.get("funke", 0)) > 0; zaehle("kaempfe"); zaehle("sohle_hoch", sohle)
	for q: String in k.zaehl: zaehle(q, k.zaehl[q])
	for id: String in k.verlauf: gespielt[id] = int(gespielt.get(id, 0)) + int(k.verlauf[id])
	if k.ausgang == "sieg" and k.zaehl.treffer_genommen == 0: zaehle("unversehrt")
	leben = k.h.leben
	if k.ausgang == "tod": letzter = angebot.gegner[0]; _falle(); return
	var kn := knoten(); var art: String = angebot.get("als", kn.art); zaehle("sieg_" + art)
	for r in relikte: reife[r] = int(reife.get(r, 0)) + 1
	heile(lauf_wert("heil_nach_kampf")); var fund_erz := roundi(ERZ[art] * (1.0 + 0.5 * (sohle - 1))) + (lauf_wert("erz_brocken") if art != "kampf" else 0); erz += fund_erz
	var g: Array = LOHN[art]; var n := z.randi_range(g[0], g[1]) * (100 + lauf_wert("lohn_p")) / 100 + lauf_wert("lohn_nach_kampf")
	if kn.dunkel: n = n * 3 / 2
	lohn = maxi(lohn + n + int(k.h.beute), 0)
	var aus_fund: bool = angebot.has("aus_fund"); angebot = {"lohn": n, "erz": fund_erz, "als": art, "karten": _karten(art, 3 + lauf_wert("auswahl") + (1 if kn.dunkel else 0))}
	if art == "brocken" or aus_fund: angebot["relikt"] = _relikt()
	phase = "beute"
## Freiwillig umkehren zaehlt wie fallen
func gib_auf() -> void: letzter = ""; _falle()
func _falle() -> void: zaehle("sohle_hoch", sohle); ausgang = "gefallen"; erz = int(erz * FALLEN); phase = "ende"
## Die erste Karte jedes Angebots passt meist zur staerksten Ader des Decks, die zweite ist meist eine Bruecke
## zwischen den beiden staerksten Adern. Der Rest ist frei gewuerfelt.
func _karten(art: String, n: int) -> Array:
	var o := []; var g: Array = KARTENRANG[art]; var ad := adern(); var versuche := 0; n = mini(n, pool().size())
	while o.size() < n:
		versuche += 1
		var w := z.randi_range(1, 100); var l := pool("h" if w <= g[0] else "s" if w <= g[0] + g[1] else "k"); var alle := l
		if not ad.is_empty() and z.randf() < 0.6:
			if o.is_empty(): l = l.filter(func(x: String) -> bool: return ad[0] in Blatt.daten(x).ader)
			elif o.size() == 1: l = pool().filter(func(x: String) -> bool: var a: Array = Blatt.daten(x).ader; return a.size() == 2 and ad[0] in a and (ad.size() < 2 or ad[1] in a))
		if l.is_empty(): l = alle
		if l.is_empty() or versuche > 24: l = pool()      # anfangs sind manche Raenge noch fast leer
		var id: String = l[z.randi_range(0, l.size() - 1)]
		if not o.any(func(k: Dictionary) -> bool: return k.id == id): o.append({"id": id, "plus": z.randf() < minf(0.08 * (sohle - 1), 0.5)})
	return o
## Adern des Decks, staerkste zuerst, der Schlussstein zaehlt wie drei Karten. Nur was mindestens zwei Karten hat.
func adern() -> Array:
	var n := {}
	if schluss != "": n[schluss] = 3
	for k: Dictionary in deck: for a: String in Blatt.daten(k.id).ader: n[a] = n.get(a, 0) + 1
	var l := n.keys().filter(func(a: String) -> bool: return n[a] > 1); l.sort_custom(func(a: String, b: String) -> bool: return n[a] > n[b] if n[a] != n[b] else a < b); return l
## Karten, die schon entdeckt sind
func pool(rang := "") -> Array[String]:
	var l := Blatt.pool(rang); return l if not ausbau.has("karten") else l.filter(func(id: String) -> bool: return id in ausbau.karten)
func wuehle() -> void:
	assert(phase == "beute" and wuehlen > 0); wuehlen -= 1; angebot.karten = _karten(angebot.get("als", "kampf"), angebot.karten.size())
func _relikt() -> String:
	var frei: Array = (ausbau.get("relikte", Relikte.D.keys()) as Array).filter(func(r: String) -> bool: return not r in relikte)
	return "" if frei.is_empty() else frei[z.randi_range(0, frei.size() - 1)]
## karte = Platz im Angebot, -1 verzichtet
func nimm_beute(karte: int) -> void:
	if angebot.get("relikt", "") != "": nimm_relikt(angebot.relikt)
	if karte >= 0: nimm_karte(angebot.karten[karte].id, angebot.karten[karte].plus)
	phase = "wende" if knoten().art == "waechter" else "weg"; angebot = {}
func nimm_schlussstein(id: String) -> void: schluss = id; phase = "weg"; angebot = {}
func nimm_truhe() -> void:
	if angebot.relikt != "": nimm_relikt(angebot.relikt)
	phase = "weg"; angebot = {}

# --- Fuellort, Troedler, Fund ---
func rastwert() -> int: return leben_max * (45 if etage >= 0 and knoten().dunkel else 30) * (100 + lauf_wert("rast_p")) / 10000
func raste() -> void: heile(rastwert()); phase = "weg"
func schaerfe(platz: int) -> void: deck[platz].plus = true; heile(lauf_wert("schaerf_heil")); phase = "weg"
func _preis(n: int) -> int: return n * (100 + lauf_wert("preis_p") - (20 if etage >= 0 and knoten().dunkel else 0)) / 100
func _lade_laden() -> void:
	var w := []
	for k: Dictionary in _karten("brocken", 5): var r: String = Blatt.daten(k.id).rang; w.append({"was": "karte", "id": k.id, "plus": k.plus, "preis": _preis({"h": 45, "s": 70, "k": 130}[r] + z.randi_range(-5, 5))})
	for i in 2: var r := _relikt(); if r != "" and not w.any(func(x: Dictionary) -> bool: return x.id == r): w.append({"was": "relikt", "id": r, "plus": false, "preis": _preis(z.randi_range(135, 160))})
	for i in w.size(): w[i]["platz"] = i      # bleibt beim Kauf der anderen, damit die Auslage nicht verrutscht
	angebot = {"waren": w, "entfernen": _preis(60 + 25 * entfernt)}
func kaufe(n: int) -> bool:
	var w: Dictionary = angebot.waren[n]; if w.preis > lohn: return false
	lohn -= w.preis; angebot.waren.remove_at(n)
	if w.was == "karte": nimm_karte(w.id, w.plus)
	else: nimm_relikt(w.id)
	return true
func entferne(platz: int) -> bool:
	if angebot.get("entfernen", 9999) > lohn or deck.size() <= 5: return false
	lohn -= angebot.entfernen; deck.remove_at(platz); entfernt += 1; zaehle("entfernt"); angebot.entfernen = 9999; return true
func verlasse() -> void: phase = "weg"; angebot = {}

# --- Funde ---
func _fund() -> String:
	var l: Array = (ausbau.get("funde", Funde.D.keys()) as Array).filter(func(f: String) -> bool: return not f in gesehen)
	if l.is_empty(): gesehen.clear(); l = ausbau.get("funde", Funde.D.keys())
	return l[z.randi_range(0, l.size() - 1)]
## Der Fund, wie er sich heute zeigt. Manche erinnern sich an fruehere Entscheidungen.
func fund() -> Dictionary:
	var d: Dictionary = Funde.D[angebot.id]; return d.spaeter if d.has("spaeter") and merk.has(d.spaeter.merk) else d
func fund_geht(i: int) -> bool: var b: Array = fund().wahl[i].get("braucht", []); return b.is_empty() or int(get(b[0])) >= int(b[1])
## Fuehrt die Wahl aus und gibt zurueck, was geschieht. Danach steht phase auf weg, auswahl, beute oder kampf.
func waehle_fund(i: int) -> String:
	assert(phase == "fund" and fund_geht(i)); var w: Dictionary = fund().wahl[i]; phase = "weg"; angebot = {"glueck": true, "aus_fund": true}
	for t: Array in w.tun: _f(t)
	var s: String = w.dann if angebot.get("glueck", true) else w.get("sonst", w.dann)
	if angebot.has("fund_relikt"): s += "\n" + ("Du findest: %s." % Relikte.D[angebot.fund_relikt].name if angebot.fund_relikt != "" else "Aber die Kiste ist leer. 40 Lohn.")
	if angebot.has("fund_karte"): s += "\nDu nimmst mit: %s." % Blatt.daten(angebot.fund_karte).name
	if phase == "weg": angebot = {}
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
			var r: String = t[1] if t.size() > 1 and not t[1] in relikte else _relikt(); angebot["fund_relikt"] = r
			if r != "": nimm_relikt(r)
			else: lohn += 40
		"karte": nimm_karte(t[1]); angebot["fund_karte"] = t[1]
		"karte_rang": var l := pool(t[1]); var id: String = l[z.randi_range(0, l.size() - 1)]; nimm_karte(id); angebot["fund_karte"] = id
		"schaerfe":
			for n: int in t[1]:
				var l := []; for i in deck.size(): if not deck[i].plus: l.append(i)
				if not l.is_empty(): deck[l[z.randi_range(0, l.size() - 1)]].plus = true
		"karten": phase = "beute"; angebot.merge({"lohn": 0, "karten": _karten("brocken", t[1])}, true)
		"wahl": if not waehlbar(t[1]).is_empty(): phase = "auswahl"; angebot["tun"] = t[1]
		"kampf": phase = "kampf"; angebot.merge({"gegner": t[1], "als": "brocken" if t[1][0] in ["steiger", "foerdermann", "mottenlampe"] else "kampf"}, true)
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
		if tun == "schaerfen" and deck[i].plus: continue
		if tun in ["entfernen", "tauschen"] and deck.size() <= 5: continue
		o.append(i)
	return o
func waehle_karte(platz: int) -> void:
	assert(phase == "auswahl"); var k: Dictionary = deck[platz]
	match angebot.tun:
		"schaerfen": k.plus = true
		"entfernen": deck.remove_at(platz); zaehle("entfernt")
		"verdoppeln": nimm_karte(k.id, k.plus)
		"tauschen": deck.remove_at(platz); var l := pool("s"); nimm_karte(l[z.randi_range(0, l.size() - 1)])
	phase = "weg"; angebot = {}

# --- Auffahren oder tiefer ---
func fahre_auf() -> void: assert(phase == "wende"); zaehle("aufgefahren"); ausgang = "aufgefahren"; phase = "ende"
func tiefer() -> void:
	assert(phase == "wende"); sohle += 1; etage = -1; spalte = -1; spur.clear(); plan = Weg.neu(z); heile((leben_max - leben) / 2); wuehlen = lauf_wert("wuehlen"); zaehle("sohle_hoch", sohle)
	var frei: Array = Tiefe.VERWERFUNGEN.keys().filter(func(v: String) -> bool: return not v in verwerfungen); var o := []
	while o.size() < mini(2, frei.size()): var v: String = frei[z.randi_range(0, frei.size() - 1)]; if not v in o: o.append(v)
	angebot = {"wahl": o}; phase = "verwerfung" if not o.is_empty() else "weg"
func nimm_verwerfung(id: String) -> void: verwerfungen.append(id); phase = "weg"; angebot = {}

# --- Speichern ---
const FELDER := ["saat", "leben", "leben_max", "deck", "relikte", "schluss", "verwerfungen", "lohn", "erz", "sohle", "plan", "etage", "spalte", "spur", "phase", "angebot", "naechste_nr", "kaempfe", "entfernt", "ausgang", "ausbau", "stat", "gespielt", "reife", "merk", "gesehen", "wuehlen", "funke", "letzter"]
func sichern() -> Dictionary:
	var d := {"stand": z.state, "letzte": get_meta("letzte", [])}
	for f: String in FELDER: var v: Variant = get(f); d[f] = v.duplicate(true) if v is Array or v is Dictionary else v
	return d
static func laden(d: Dictionary) -> Lauf:
	var l := Lauf.new()
	for f: String in FELDER:
		if f in ["relikte", "verwerfungen", "plan", "gesehen", "spur"]: (l.get(f) as Array).assign(d[f].duplicate(true))
		else: l.set(f, d[f].duplicate(true) if d[f] is Array or d[f] is Dictionary else d[f])
	l.z.seed = l.saat; l.z.state = d.stand; l.set_meta("letzte", d.letzte); return l
