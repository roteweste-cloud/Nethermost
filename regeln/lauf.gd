class_name Lauf
extends RefCounted
## Ein ganzer Abstieg: Deck, Relikte, Lohn, Grubenplan, Beute und die Wahl zwischen Auffahren und Tiefer.
## phase sagt, welche Entscheidung ansteht: schlussstein, weg, kampf, beute, truhe, rast, handel, fund, auswahl, wende, herzstueck, verwerfung, ende
## ausbau = was der dauerhafte Fortschritt mitgibt (siehe fortschritt.gd). Leer = alles freigeschaltet, nichts verstaerkt.

const KARTENRANG := {"kampf": [64, 30, 6], "brocken": [42, 44, 14], "waechter": [0, 0, 100]}   # haeufig, selten, kostbar
const LOHN := {"kampf": [12, 20], "brocken": [28, 38], "waechter": [60, 75]}
const ERZ := {"kampf": 2, "brocken": 7, "waechter": 18}
const TRANK := 35              # Prozent, zu denen nach einem Kampf ein Trank liegen bleibt. Steigt nach jedem Kampf ohne, faellt nach jedem mit
const TRANK_SCHRITT := 12
const FALLEN := 0.6           # so viel Erz bleibt, wenn sie unten faellt

var saat := 0
var z := RandomNumberGenerator.new()
var leben := Marthe.LEBEN
var leben_max := Marthe.LEBEN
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
func _mit(r: String) -> Dictionary: return Relikte.mit(r, patina(r))
func lauf_wert(n: String) -> int:
	var s := 0
	for r in relikte: s += int(_mit(r).get("lauf", {}).get(n, 0))
	for q: Dictionary in ausbau.get("quellen", []): s += int(q.get("lauf", {}).get(n, 0))
	for v in verwerfungen: s += int(Tiefe.VERWERFUNGEN[v].get("lauf", {}).get(n, 0))
	return s
func nimm_relikt(id: String) -> void:
	relikte.append(id); var d: Dictionary = _mit(id).get("lauf", {}); var n: int = d.get("max", 0); leben_max += n; leben = clampi(leben + n, 1, leben_max); zaehle("relikte_hoch", relikte.size())
	lohn += int(d.get("lohn_jetzt", 0)); heile(d.get("heile_jetzt", 0)); _schaerfe_zufaellig(d.get("schaerfe_jetzt", 0))
	for i in int(d.get("trank_jetzt", 0)): nimm_trank(zufallstrank())
	for i in int(d.get("relikte_jetzt", 0)): var r := _relikt(); if r != "": nimm_relikt(r)
func _schaerfe_zufaellig(wie_oft: int) -> void:
	for n in wie_oft:
		var l := []; for i in deck.size(): if not deck[i].plus: l.append(i)
		if l.is_empty(): return
		deck[l[z.randi_range(0, l.size() - 1)]].plus = true

# --- Traenke ---
## Zuschlag in Prozent auf alles, was Traenke bewirken
func trank_mehr() -> int:
	var s := 0
	for r in relikte: s += int(_mit(r).get("mod", {}).get("trank_mehr", 0))
	for q: Dictionary in ausbau.get("quellen", []): s += int(q.get("mod", {}).get("trank_mehr", 0))
	return s
func guertel() -> int: return maxi(Traenke.PLAETZE + lauf_wert("guertel"), 1)
func zufallstrank() -> String:
	var ad := adern(); var l: Array = (ausbau.get("traenke", Traenke.D.keys()) as Array).filter(func(t: String) -> bool: var a: String = Traenke.D[t].get("ader", ""); return (a == "" or a in ad) and not (t == "lebenswasser" and t in traenke))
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
func heile(n: int) -> void: leben = mini(leben + n, leben_max)

# --- Weg ---
func moeglich() -> Array:
	if phase != "weg": return []
	if etage == Weg.ETAGEN - 1: return [0]                      # nach dem letzten Fuellort kommt der Waechter
	return Weg.einstiege(plan) if etage < 0 else plan[etage][spalte].nach
func knoten() -> Dictionary: return {"art": "waechter", "dunkel": false, "nach": []} if etage >= Weg.ETAGEN else plan[etage][spalte]
func gehe(s: int) -> void:
	assert(s in moeglich()); etage += 1; spalte = s; spur.append(s); var k := knoten(); angebot = {}
	zaehle("ort_" + zone); if k.dunkel: zaehle("dunkel"); lohn += lauf_wert("dunkel_lohn")
	match k.art:
		"kampf", "brocken", "waechter": phase = "kampf"; angebot = {"gegner": _gruppe(k.art)}
		"truhe": phase = "schlussstein" if sohle == 1 else "truhe"; angebot = {"wahl": _schlusswahl()} if sohle == 1 else {"relikt": _relikt()}
		"fuellort": phase = "rast"
		"troedler": phase = "handel"; _lade_laden()
		"fund":
			var id := _fund(); phase = "fund"; angebot = {"id": id}; gesehen.append(id); zaehle("funde")
			lohn += lauf_wert("fund_lohn") + (15 if k.dunkel else 0); heile(lauf_wert("fund_heil"))
## Je Ader ein Schlussstein, bei mehreren entscheidet das Los
func _schlusswahl() -> Array:
	var je := {}; var o := []
	for id: String in ausbau.get("schluss", Relikte.SCHLUSSSTEINE.keys()): var a: String = Relikte.SCHLUSSSTEINE[id].ader; if not je.has(a): je[a] = []
	for id: String in ausbau.get("schluss", Relikte.SCHLUSSSTEINE.keys()): je[Relikte.SCHLUSSSTEINE[id].ader].append(id)
	for a: String in je: o.append(je[a][z.randi_range(0, je[a].size() - 1)])
	return o
func _gruppe(art: String) -> Array:
	var l := Zonen.gruppen(zone, art if art != "kampf" else "leicht" if etage < 3 else "schwer")
	var alt: Array = get_meta("letzte", []); var g: Array = l[z.randi_range(0, l.size() - 1)]
	while g == alt: g = l[z.randi_range(0, l.size() - 1)]
	set_meta("letzte", g); return g
## Welche Art Kampf gerade ansteht: kampf, brocken oder waechter
func kampfart() -> String: return angebot.get("als", knoten().art)
func beginne_kampf(stumm := false) -> Kampf:
	return Kampf.beginne({"leben": leben, "max": leben_max, "deck": deck, "relikte": relikte, "schluss": schluss, "verwerfungen": verwerfungen, "patina": ausbau.get("patina", {}), "quellen": ausbau.get("quellen", []), "funke": funke, "gegner": angebot.gegner, "art": kampfart(), "traenke": traenke, "sohle": sohle, "saat": hash([saat, sohle, etage, spalte]), "stumm": stumm})

# --- Nach dem Kampf ---
func beende_kampf(k: Kampf) -> void:
	kaempfe += 1; funke = funke or int(k.h.get("funke", 0)) > 0; zaehle("kaempfe"); zaehle("sohle_hoch", sohle)
	for q: String in k.zaehl: if not q.ends_with("_zug"): zaehle(q, k.zaehl[q])
	for id: String in k.verlauf: gespielt[id] = int(gespielt.get(id, 0)) + int(k.verlauf[id])
	if k.ausgang == "sieg" and k.zaehl.treffer_genommen == 0: zaehle("unversehrt")
	leben = k.h.leben; leben_max = k.h.max; traenke.assign(k.traenke)
	if k.ausgang == "tod": letzter = angebot.gegner[0]; _falle(); return
	var kn := knoten(); var art: String = angebot.get("als", kn.art); zaehle("sieg_" + art); if art != "kampf": zaehle("sieg_" + angebot.gegner[0])
	for r in relikte: reife[r] = int(reife.get(r, 0)) + 1
	heile(lauf_wert("heil_nach_kampf")); var fund_erz := roundi(ERZ[art] * (1.0 + 0.5 * (sohle - 1))) + (lauf_wert("erz_brocken") if art != "kampf" else 0); erz += fund_erz
	var g: Array = LOHN[art]; var n := z.randi_range(g[0], g[1]) * maxi(100 + lauf_wert("lohn_p"), 0) / 100 + (lauf_wert("lohn_nach_kampf") if lauf_wert("lohn_p") > -500 else 0)
	if kn.dunkel: n = n * 3 / 2
	lohn = maxi(lohn + n + int(k.h.beute), 0)
	var aus_fund: bool = angebot.has("aus_fund"); angebot = {"lohn": n, "erz": fund_erz, "als": art, "karten": _karten(art, maxi(3 + lauf_wert("auswahl"), 1) + (1 if kn.dunkel else 0))}
	if art == "brocken" or aus_fund: angebot["relikt"] = _relikt()
	var chance := trank_glueck + lauf_wert("trank_p"); var hat := z.randi_range(1, 100) <= chance; trank_glueck += -TRANK_SCHRITT if hat else TRANK_SCHRITT; if hat: angebot["trank"] = zufallstrank()
	phase = "beute"
## Freiwillig umkehren zaehlt wie fallen
func gib_auf() -> void: letzter = ""; _falle()
func _falle() -> void: zaehle("sohle_hoch", sohle); ausgang = "gefallen"; erz = int(erz * FALLEN); phase = "ende"
## Die erste Karte jedes Angebots passt meist zur staerksten Ader des Decks, die zweite ist meist eine Bruecke
## zwischen den beiden staerksten Adern. Der Rest ist frei gewuerfelt, davon ist etwa jede dritte Karte eine fuer alle Figuren.
func _karten(art: String, n: int) -> Array:
	var o := []; var g: Array = KARTENRANG[art]; var ad := adern(); var versuche := 0; n = mini(n, pool().size())
	while o.size() < n:
		versuche += 1
		var w := z.randi_range(1, 100); var l := pool("h" if w <= g[0] else "s" if w <= g[0] + g[1] else "k"); var alle := l
		if not ad.is_empty() and z.randf() < 0.6:
			if o.is_empty(): l = l.filter(func(x: String) -> bool: return ad[0] in Blatt.daten(x).ader)
			elif o.size() == 1: l = pool().filter(func(x: String) -> bool: var a: Array = Blatt.daten(x).ader; return a.size() == 2 and ad[0] in a and (ad.size() < 2 or ad[1] in a))
			else: l = _mische_alle(l)
		elif not ad.is_empty(): l = _mische_alle(l)
		if l.is_empty(): l = alle
		if l.is_empty() or versuche > 24: l = pool()      # anfangs sind manche Raenge noch fast leer
		var id: String = l[z.randi_range(0, l.size() - 1)]
		if not o.any(func(k: Dictionary) -> bool: return k.id == id): o.append({"id": id, "plus": z.randf() < minf(0.08 * (sohle - 1), 0.5)})
	return o
## Die Karten fuer alle sind viele. Damit sie die eigenen nicht verdraengen, wuerfelt erst, aus welchem Topf die Karte kommt
func _mische_alle(l: Array) -> Array: var fuer := z.randi_range(1, 100) <= 32; return l.filter(func(x: String) -> bool: return Blatt.fuer_alle(x) == fuer)
## Adern des Decks, staerkste zuerst, der Schlussstein zaehlt wie drei Karten. Nur was mindestens zwei Karten hat.
func adern() -> Array:
	var n := {}
	if schluss != "": n[Relikte.SCHLUSSSTEINE[schluss].ader] = 3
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
func rastwert() -> int: return leben_max * (45 if etage >= 0 and knoten().dunkel else 30) * maxi(100 + lauf_wert("rast_p"), 0) / 10000 + lauf_wert("rast_plus")
func kann_rasten() -> bool: return lauf_wert("keine_rast") == 0
func geh_weiter() -> void: assert(phase == "rast"); phase = "weg"
func raste() -> void: assert(kann_rasten()); heile(rastwert()); phase = "weg"
func schaerfe(platz: int) -> void: deck[platz].plus = true; heile(lauf_wert("schaerf_heil")); phase = "weg"
func _preis(n: int) -> int: return n * maxi(100 + lauf_wert("preis_p") - (20 if etage >= 0 and knoten().dunkel else 0), 30) / 100
func _lade_laden() -> void:
	var w := []
	for k: Dictionary in _karten("brocken", 5): var r: String = Blatt.daten(k.id).rang; w.append({"was": "karte", "id": k.id, "plus": k.plus, "preis": _preis({"h": 45, "s": 70, "k": 130}[r] + z.randi_range(-5, 5))})
	for i in 2: var r := _relikt(); if r != "" and not w.any(func(x: Dictionary) -> bool: return x.id == r): w.append({"was": "relikt", "id": r, "plus": false, "preis": _preis(z.randi_range(135, 160))})
	for i in 3: var t := zufallstrank(); if not w.any(func(x: Dictionary) -> bool: return x.id == t): w.append({"was": "trank", "id": t, "plus": false, "preis": _preis(z.randi_range(38, 52))})
	var je := {}; for i in w.size(): w[i]["platz"] = i; w[i]["reihe"] = je.get(w[i].was, 0); je[w[i].was] = w[i].reihe + 1      # bleibt beim Kauf der anderen, damit die Auslage nicht verrutscht
	angebot = {"waren": w, "entfernen": _preis(60 + 25 * entfernt)}
func kaufe(n: int) -> bool:
	var w: Dictionary = angebot.waren[n]; if w.preis > lohn or (w.was == "trank" and traenke.size() >= guertel()): return false
	lohn -= w.preis; angebot.waren.remove_at(n)
	match w.was:
		"karte": nimm_karte(w.id, w.plus)
		"trank": nimm_trank(w.id)
		_: nimm_relikt(w.id)
	return true
func entferne(platz: int) -> bool:
	if angebot.get("entfernen", 9999) > lohn or deck.size() <= 5: return false
	lohn -= angebot.entfernen; deck.remove_at(platz); entfernt += 1; zaehle("entfernt"); angebot.entfernen = 9999; return true
func verlasse() -> void: phase = "weg"; angebot = {}

# --- Funde ---
## Funde gehoeren entweder zu einem Gebiet oder kommen ueberall vor. In einem neuen Gebiet zeigt sich zuerst eher dessen Eigenes
func _fund() -> String:
	var hier := (ausbau.get("funde", Funde.D.keys()) as Array).filter(func(f: String) -> bool: return Funde.D[f].get("zone", "") in ["", zone])
	var l := hier.filter(func(f: String) -> bool: return not f in gesehen)
	if l.is_empty(): for f: String in hier: gesehen.erase(f)
	if l.is_empty(): l = hier
	var eigene := l.filter(func(f: String) -> bool: return Funde.D[f].get("zone", "") == zone); if not eigene.is_empty() and z.randf() < 0.5: l = eigene
	return l[z.randi_range(0, l.size() - 1)]
## Der Fund, wie er sich heute zeigt. Manche erinnern sich an fruehere Entscheidungen.
func fund() -> Dictionary:
	var d: Dictionary = Funde.D[angebot.id]; return d.spaeter if d.has("spaeter") and merk.has(d.spaeter.merk) else d
func fund_geht(i: int) -> bool:
	var b: Array = fund().wahl[i].get("braucht", []); if b.is_empty(): return true
	return (traenke.size() if b[0] == "traenke" else relikte.size() if b[0] == "relikte" else int(get(b[0]))) >= int(b[1])
## Fuehrt die Wahl aus und gibt zurueck, was geschieht. Danach steht phase auf weg, auswahl, beute oder kampf.
func waehle_fund(i: int) -> String:
	assert(phase == "fund" and fund_geht(i)); var w: Dictionary = fund().wahl[i]; phase = "weg"; angebot = {"glueck": true, "aus_fund": true}
	for t: Array in w.tun: _f(t)
	var s: String = w.dann if angebot.get("glueck", true) else w.get("sonst", w.dann)
	for q: String in angebot.get("fund_relikte", []): s += "\n" + ("Du findest: %s." % Relikte.daten(q).name if q != "" else "Aber die Kiste ist leer. 40 Lohn.")
	for t: String in angebot.get("fund_traenke", []): s += "\nAn deinem Gürtel hängt jetzt: %s." % Traenke.D[t].name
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
			var r: String = t[1] if t.size() > 1 and not t[1] in relikte else _relikt(); angebot["fund_relikte"] = angebot.get("fund_relikte", []) + [r]
			if r != "": nimm_relikt(r)
			else: lohn += 40
		"karte": nimm_karte(t[1]); angebot["fund_karte"] = t[1]
		"karte_rang": var l := pool(t[1]); var id: String = l[z.randi_range(0, l.size() - 1)]; nimm_karte(id); angebot["fund_karte"] = id
		"schaerfe": _schaerfe_zufaellig(t[1])
		"trank":      # kein Platz am Guertel: Der Trank wird verkauft
			for n: int in t[1]:
				var id := zufallstrank()
				if nimm_trank(id): angebot["fund_traenke"] = angebot.get("fund_traenke", []) + [id]
				else: lohn += 25
		"trank_weg": if not traenke.is_empty(): traenke.remove_at(z.randi_range(0, traenke.size() - 1))
		"relikt_weg":
			var l := relikte.filter(func(q: String) -> bool: return not Relikte.HERZ.has(q)); if not l.is_empty(): relikte.erase(l[z.randi_range(0, l.size() - 1)])
		"karten": phase = "beute"; angebot.merge({"lohn": 0, "karten": _karten("brocken", t[1])}, true)
		"wahl": if not waehlbar(t[1]).is_empty(): phase = "auswahl"; angebot["tun"] = t[1]
		"kampf": phase = "kampf"; angebot.merge({"gegner": t[1], "als": "brocken" if Zonen.gross(t[1][0]) else "kampf"}, true)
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
	assert(phase == "wende"); sohle += 1; zone = Zonen.naechste(sohle, zone, z); etage = -1; spalte = -1; spur.clear(); plan = Weg.neu(z); heile((leben_max - leben) / 2); wuehlen = lauf_wert("wuehlen"); zaehle("sohle_hoch", sohle)
	var h: Array = Relikte.HERZ.keys().filter(func(q: String) -> bool: return not q in relikte); _mische(h)
	if h.is_empty(): _verwerfe()
	else: angebot = {"wahl": h.slice(0, 3)}; phase = "herzstueck"
func _mische(l: Array) -> void: for i in range(l.size() - 1, 0, -1): var j := z.randi_range(0, i); var t: Variant = l[i]; l[i] = l[j]; l[j] = t
## "" = keines nehmen
func nimm_herzstueck(id: String) -> void:
	assert(phase == "herzstueck"); if id != "": nimm_relikt(id); zaehle("herzen")
	_verwerfe()
func _verwerfe() -> void:
	var frei: Array = Tiefe.VERWERFUNGEN.keys().filter(func(v: String) -> bool: return not v in verwerfungen); var o := []
	while o.size() < mini(2, frei.size()): var v: String = frei[z.randi_range(0, frei.size() - 1)]; if not v in o: o.append(v)
	angebot = {"wahl": o}; phase = "verwerfung" if not o.is_empty() else "weg"
func nimm_verwerfung(id: String) -> void: verwerfungen.append(id); phase = "weg"; angebot = {}

# --- Speichern ---
const FELDER := ["saat", "leben", "leben_max", "deck", "relikte", "schluss", "verwerfungen", "zone", "traenke", "trank_glueck", "lohn", "erz", "sohle", "plan", "etage", "spalte", "spur", "phase", "angebot", "naechste_nr", "kaempfe", "entfernt", "ausgang", "ausbau", "stat", "gespielt", "reife", "merk", "gesehen", "wuehlen", "funke", "letzter"]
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
	l.verwerfungen.assign(l.verwerfungen.filter(func(v: String) -> bool: return Tiefe.VERWERFUNGEN.has(v))); l.relikte.assign(l.relikte.filter(func(r: String) -> bool: return Relikte.gibt_es(r)))
	if l.phase == "handel" and l.angebot.has("waren"):      # Waren aus einer Fassung vor 0.2 kennen ihren Platz in der Reihe noch nicht
		var reihen := {}
		for q: Dictionary in l.angebot.waren: var nr: int = reihen.get(q.was, 0); reihen[q.was] = nr + 1; if not q.has("reihe"): q["reihe"] = nr
	if l.phase == "verwerfung":
		l.angebot.wahl = (l.angebot.wahl as Array).filter(func(v: String) -> bool: return Tiefe.VERWERFUNGEN.has(v)); if l.angebot.wahl.is_empty(): l.angebot.wahl = ["harter_berg", "alte_rechnung"].filter(func(v: String) -> bool: return not v in l.verwerfungen)
		if l.angebot.wahl.is_empty(): l.phase = "weg"
	l.z.seed = l.saat; l.z.state = d.stand; l.set_meta("letzte", d.letzte); return l
