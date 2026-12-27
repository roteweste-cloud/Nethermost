class_name Lauf
extends RefCounted
## Ein ganzer Abstieg: Deck, Relikte, Lohn, Grubenplan, Beute und die Wahl zwischen Auffahren und Tiefer.
## phase sagt, welche Entscheidung ansteht: schlussstein, weg, kampf, beute, truhe, rast, handel, fund, wende, verwerfung, ende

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
var phase := "weg"
var angebot := {}              # was gerade zur Wahl steht
var naechste_nr := 0
var kaempfe := 0
var entfernt := 0
var ausgang := ""              # "", "aufgefahren" oder "gefallen"

static func neu(saat_: int) -> Lauf:
	var l := Lauf.new(); l.saat = saat_; l.z.seed = saat_
	for id: String in Marthe.START: l.nimm_karte(id)
	l.plan = Weg.neu(l.z); return l

func nimm_karte(id: String, plus := false) -> void: deck.append(Blatt.neu(id, naechste_nr, plus)); naechste_nr += 1
func lauf_wert(n: String) -> int:
	var s := 0
	for r in relikte: s += int(Relikte.D[r].get("lauf", {}).get(n, 0))
	for v in verwerfungen: s += int(Tiefe.VERWERFUNGEN[v].get("lauf", {}).get(n, 0))
	return s
func nimm_relikt(id: String) -> void:
	relikte.append(id); var n: int = Relikte.D[id].get("lauf", {}).get("max", 0); leben_max += n; leben += n
func heile(n: int) -> void: leben = mini(leben + n, leben_max)

# --- Weg ---
func moeglich() -> Array:
	if phase != "weg": return []
	if etage == Weg.ETAGEN - 1: return [0]                      # nach dem letzten Fuellort kommt der Waechter
	return Weg.einstiege(plan) if etage < 0 else plan[etage][spalte].nach
func knoten() -> Dictionary: return {"art": "waechter", "dunkel": false, "nach": []} if etage >= Weg.ETAGEN else plan[etage][spalte]
func gehe(s: int) -> void:
	assert(s in moeglich()); etage += 1; spalte = s; var k := knoten(); angebot = {}
	match k.art:
		"kampf", "brocken", "waechter": phase = "kampf"; angebot = {"gegner": _gruppe(k.art)}
		"truhe": phase = "schlussstein" if sohle == 1 else "truhe"; angebot = {"wahl": Relikte.SCHLUSSSTEINE.keys()} if sohle == 1 else {"relikt": _relikt()}
		"fuellort": phase = "rast"
		"troedler": phase = "handel"; _lade_laden()
		"fund": phase = "fund"
func _gruppe(art: String) -> Array:
	var l: Array = AlterMann.BROCKEN if art == "brocken" else AlterMann.WAECHTER if art == "waechter" else AlterMann.LEICHT if etage < 3 else AlterMann.SCHWER
	var alt: Array = get_meta("letzte", []); var g: Array = l[z.randi_range(0, l.size() - 1)]
	while g == alt: g = l[z.randi_range(0, l.size() - 1)]
	set_meta("letzte", g); return g
func beginne_kampf(stumm := false) -> Kampf:
	return Kampf.beginne({"leben": leben, "max": leben_max, "deck": deck, "relikte": relikte, "schluss": schluss, "verwerfungen": verwerfungen, "gegner": angebot.gegner, "sohle": sohle, "saat": hash([saat, sohle, etage, spalte]), "stumm": stumm})

# --- Nach dem Kampf ---
func beende_kampf(k: Kampf) -> void:
	kaempfe += 1; leben = k.h.leben
	if k.ausgang == "tod": _falle(); return
	var kn := knoten(); heile(lauf_wert("heil_nach_kampf")); erz += roundi(ERZ[kn.art] * (1.0 + 0.5 * (sohle - 1)))
	var g: Array = LOHN[kn.art]; var n := z.randi_range(g[0], g[1]) * (100 + lauf_wert("lohn_p")) / 100
	if kn.dunkel: n = n * 3 / 2
	lohn = maxi(lohn + n + int(k.h.beute), 0)
	angebot = {"lohn": n, "karten": _karten(kn.art, 3 + lauf_wert("auswahl") + (1 if kn.dunkel else 0))}
	if kn.art == "brocken": angebot["relikt"] = _relikt()
	phase = "beute"
func _falle() -> void: ausgang = "gefallen"; erz = int(erz * FALLEN); phase = "ende"
## Die erste Karte jedes Angebots passt meist zur staerksten Ader des Decks, die zweite ist meist eine Bruecke
## zwischen den beiden staerksten Adern. Der Rest ist frei gewuerfelt.
func _karten(art: String, n: int) -> Array:
	var o := []; var g: Array = KARTENRANG[art]; var ad := adern()
	while o.size() < n:
		var w := z.randi_range(1, 100); var l := Blatt.pool("h" if w <= g[0] else "s" if w <= g[0] + g[1] else "k")
		if not ad.is_empty() and z.randf() < 0.6:
			if o.is_empty(): l = l.filter(func(x: String) -> bool: return ad[0] in Blatt.daten(x).ader)
			elif o.size() == 1: l = Blatt.pool().filter(func(x: String) -> bool: var a: Array = Blatt.daten(x).ader; return a.size() == 2 and ad[0] in a and (ad.size() < 2 or ad[1] in a))
		var id: String = l[z.randi_range(0, l.size() - 1)]
		if not o.any(func(k: Dictionary) -> bool: return k.id == id): o.append({"id": id, "plus": z.randf() < minf(0.08 * (sohle - 1), 0.5)})
	return o
## Adern des Decks, staerkste zuerst, der Schlussstein zaehlt wie drei Karten. Nur was mindestens zwei Karten hat.
func adern() -> Array:
	var n := {}
	if schluss != "": n[schluss] = 3
	for k: Dictionary in deck: for a: String in Blatt.daten(k.id).ader: n[a] = n.get(a, 0) + 1
	var l := n.keys().filter(func(a: String) -> bool: return n[a] > 1); l.sort_custom(func(a: String, b: String) -> bool: return n[a] > n[b] if n[a] != n[b] else a < b); return l
func _relikt() -> String:
	var frei: Array = Relikte.D.keys().filter(func(r: String) -> bool: return not r in relikte)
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
func rastwert() -> int: return leben_max * 30 * (100 + lauf_wert("rast_p")) / 10000
func raste() -> void: heile(rastwert()); phase = "weg"
func schaerfe(platz: int) -> void: deck[platz].plus = true; phase = "weg"
func _preis(n: int) -> int: return n * (100 + lauf_wert("preis_p")) / 100
func _lade_laden() -> void:
	var w := []
	for k: Dictionary in _karten("brocken", 5): var r: String = Blatt.daten(k.id).rang; w.append({"was": "karte", "id": k.id, "plus": k.plus, "preis": _preis({"h": 45, "s": 70, "k": 130}[r] + z.randi_range(-5, 5))})
	for i in 2: var r := _relikt(); if r != "" and not w.any(func(x: Dictionary) -> bool: return x.id == r): w.append({"was": "relikt", "id": r, "plus": false, "preis": _preis(z.randi_range(135, 160))})
	angebot = {"waren": w, "entfernen": _preis(60 + 25 * entfernt)}
func kaufe(n: int) -> bool:
	var w: Dictionary = angebot.waren[n]; if w.preis > lohn: return false
	lohn -= w.preis; angebot.waren.remove_at(n)
	if w.was == "karte": nimm_karte(w.id, w.plus)
	else: nimm_relikt(w.id)
	return true
func entferne(platz: int) -> bool:
	if angebot.get("entfernen", 9999) > lohn or deck.size() <= 5: return false
	lohn -= angebot.entfernen; deck.remove_at(platz); entfernt += 1; angebot.entfernen = 9999; return true
func verlasse() -> void: phase = "weg"; angebot = {}

# --- Auffahren oder tiefer ---
func fahre_auf() -> void: assert(phase == "wende"); ausgang = "aufgefahren"; phase = "ende"
func tiefer() -> void:
	assert(phase == "wende"); sohle += 1; etage = -1; spalte = -1; plan = Weg.neu(z); heile((leben_max - leben) / 2)
	var frei: Array = Tiefe.VERWERFUNGEN.keys().filter(func(v: String) -> bool: return not v in verwerfungen); var o := []
	while o.size() < mini(2, frei.size()): var v: String = frei[z.randi_range(0, frei.size() - 1)]; if not v in o: o.append(v)
	angebot = {"wahl": o}; phase = "verwerfung" if not o.is_empty() else "weg"
func nimm_verwerfung(id: String) -> void: verwerfungen.append(id); phase = "weg"; angebot = {}

# --- Speichern ---
const FELDER := ["saat", "leben", "leben_max", "deck", "relikte", "schluss", "verwerfungen", "lohn", "erz", "sohle", "plan", "etage", "spalte", "phase", "angebot", "naechste_nr", "kaempfe", "entfernt", "ausgang"]
func sichern() -> Dictionary:
	var d := {"stand": z.state, "letzte": get_meta("letzte", [])}
	for f: String in FELDER: var v: Variant = get(f); d[f] = v.duplicate(true) if v is Array or v is Dictionary else v
	return d
static func laden(d: Dictionary) -> Lauf:
	var l := Lauf.new()
	for f: String in FELDER:
		if f in ["relikte", "verwerfungen", "plan"]: (l.get(f) as Array).assign(d[f].duplicate(true))
		else: l.set(f, d[f].duplicate(true) if d[f] is Array or d[f] is Dictionary else d[f])
	l.z.seed = l.saat; l.z.state = d.stand; l.set_meta("letzte", d.letzte); return l
