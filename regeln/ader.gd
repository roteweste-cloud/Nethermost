class_name Ader
extends RefCounted
## Zustand eines Kampfes und die Grundbausteine: Schaden, Ziehen und Marthes drei Adern (Risse, Stuetzen, Staub).
## Kennt keine Szenen. Alles, was die Anzeige wissen muss, landet als Ereignis in `ereignisse`.
## Aufbau: ader.gd (Bausteine) <- glut.gd (Josts Regeln) <- mass.gd (Hedwigs Regeln) <- schwarm.gd (Pirmins Regeln) <- wirkung.gd, lotwerk.gd und vogelwerk.gd (was Karten und Relikte ausloesen) <- kampf.gd (Ablauf der Zuege)

var held := "marthe"         # wer kaempft (siehe helden.gd)
const HAND_MAX := 10
const KLOPFEN := 3           # so oft muss man an die Haustuer klopfen
const RISSE_JE := 3          # so viele Risse geben allem Schaden der Heldin +1, nur dem Bruch selbst nicht
const STUETZEN_MAX := 4
const SPLITTERN := 2
const STEIN_MAX := 5          # so viel Stein traegt der Arm, dann faengt er nichts mehr
const STEIN_HEIL := 10       # Prozent, um die jeder Stein jede Heilung schmaelert
const STAUB := {"id": "staub", "plus": false, "nr": -1}
const SCHUTT := {"id": "schutt", "plus": false, "nr": -1}      # legen Gegner ins Deck, trifft jede Figur gleich

## Alles flach, damit eine Kopie fuer die Vorausschau der Bots billig bleibt
var h := {"leben": 72, "max": 72, "deckung": 0, "licht": 3, "lichtmax": 3, "wucht": 0, "blendung": 0, "muerbe": 0, "klamm": 0, "dunkel": 0, "beute": 0,
	"zehrung": 0, "frost": 0, "rost": 0, "echo": 0, "wucht_zug": 0, "morgen_licht": 0, "morgen_karten": 0, "geist": 0,
	"stein": 0, "arm": -1, "arm_weg": 0, "nein": 0,
	"rauch": 0, "brand": 0, "feuer_weg": 0, "eisen": 0,
	"soll": 0, "soll_dann": 0, "morgen_soll": 0, "sicher": 0, "landungen": 0, "offene": 0, "abweichung": 0, "irrt_weg": 0, "wieder": -2, "wieder_zahl": 0,
	"fluege": 0, "umgesetzt": 0, "zu_weg": 0, "koeder": 0, "ewig": 0, "nullpunkt": 0}      # Felsarm: Stein darin, Gegner, dessen naechsten Hieb er faengt (-1 = keiner), in diesem Kampf schon benutzt. nein = so viele Hiebe treffen den, der sie fuehrt. Jost: Rauch, Brandmale, Ins Feuer schon benutzt, Zwei Eisen in diesem Zug schon benutzt. Hedwig: siehe mass.gd, wieder = Ziel der letzten Karte dieses Zuges (-2 = noch keine). Pirmin: Fluege, die er noch hat, in diesem Zug umgesetzt, Kaefig zu schon benutzt, Koeder = Fanggrenze in Prozent. ewig und nullpunkt = so oft hat die legendaere Schicht in diesem Zug schon gewirkt
var stuetzen: Array[int] = []            # Staerke je Stuetze, vorn steht Platz 0
var gegner: Array[Dictionary] = []
var zieh: Array = []                     # oberste Karte liegt am Ende
var hand: Array = []
var ablage: Array = []
var raus: Array = []                     # fuer diesen Kampf verbraucht
var traenke: Array = []                  # Kennungen am Guertel
var letzte := {}                         # zuletzt gespielte Karte
var schichten := {}                      # Kennung -> Staerke
var haken := {}                          # Ausloeser -> Liste aus [Wirkungen, Schicht oder "", Relikt oder ""]
var mod := {}                            # Dauerwerte aus Relikten, Schlussstein und Verwerfungen
var zaehl := {"angriffe": 0, "treffer_genommen": 0, "staub_zug": 0, "brueche": 0, "tot": 0, "stuetzen": 0, "staub_kampf": 0, "verpufft": 0, "staub_hoch": 0, "schlag_hoch": 0, "karten_hoch": 0, "risse_hoch": 0, "stuetzen_hoch": 0, "schichten_hoch": 0,
	"karten": 0, "handgriffe": 0, "angriffe_zug": 0, "traenke": 0, "verbraucht": 0, "aussortiert": 0}
var frische_nr := 100000                 # Nummern fuer Karten, die erst im Kampf entstehen
var zug := 0
var gespielt := 0                        # Karten in diesem Zug
var ruht: Array = []                     # Nummern der in diesem Zug gespielten Karten. Sie kommen erst nach dem Zug wieder in den Ziehstapel
var zug_schaden := 0                     # Schaden an Gegnern seit Zugbeginn
var wahl: Array = []                     # Auswahlen, die auf eine Antwort warten, die vorderste ist offen (siehe kampf.gd)
var verlauf := {}                        # Kennung -> wie oft in diesem Kampf gespielt
var f_leben := 1.0
var f_schaden := 1.0
var ausgang := ""                        # "", "sieg" oder "tod"
var stumm := false
var ereignisse: Array = []
var z := RandomNumberGenerator.new()

func e(art: String, d := {}) -> void:
	if not stumm: d["art"] = art; d["bild"] = schnappschuss(); ereignisse.append(d)
## Alles Sichtbare in diesem Augenblick. Die Anzeige spielt die Ereignisse nacheinander ab und stimmt so nach jedem einzelnen.
func schnappschuss() -> Dictionary:
	return {"h": h.duplicate(), "stuetzen": stuetzen.duplicate(), "gegner": gegner.duplicate(true), "hand": hand.duplicate(), "zieh": zieh.size(), "ablage": ablage.size(), "raus": raus.size(), "traenke": traenke.duplicate(), "schichten": schichten.duplicate(), "zug": zug, "gespielt": gespielt, "zug_schaden": zug_schaden, "letzte": letzte}
func m(n: String, sonst: Variant = 0) -> Variant: return mod.get(n, sonst)
## Eigenheit eines Gegners, die immer gilt (siehe gegner.gd)
func eigen(i: int, n: String) -> int: return int(Gegner.D[gegner[i].id].get("eigen", {}).get(n, 0))
func lebt(i: int) -> bool: return i >= 0 and i < gegner.size() and gegner[i].leben > 0
func lebende() -> Array[int]:
	var o: Array[int] = []
	for i in gegner.size(): if gegner[i].leben > 0: o.append(i)
	return o
func zufallsziel() -> int: var l := lebende(); return -1 if l.is_empty() else l[z.randi_range(0, l.size() - 1)]

## Ruft alles auf, was auf einen Ausloeser wartet. ziel = betroffener Gegner, menge = Zahl zum Ereignis
func loese(bei: String, ziel := -1, menge := 0) -> void:
	if ausgang != "" or not haken.has(bei): return
	for q: Array in haken[bei]:
		var w := {"x": schichten.get(q[1], 0) if q[1] != "" else 0, "menge": menge}; var vor := ereignisse.size()
		for t: Array in q[0]: call("w_" + t[0], t, w, ziel)
		# Hat sich dadurch etwas getan, zeigt die Anzeige zuerst, wer es war
		var von: String = q[1] if q[1] != "" else q[2] if q.size() > 2 else ""
		if von != "" and ereignisse.size() > vor: ereignisse.insert(vor, {"art": "ausgeloest", "von": von, "schicht": q[1] != "", "bild": ereignisse[vor].bild})
func haenge_an(bei: String, tun: Array, schicht := "", von := "") -> void:
	var l: Array = haken.get(bei, []).duplicate(); l.append([tun, schicht, von]); haken = haken.duplicate(); haken[bei] = l

# --- Schaden an Gegnern ---
## So viel macht ein Treffer durch eine Angriffskarte gerade, vor der Deckung des Ziels. Risse und Wucht zaehlen mit. Ohne Ziel (-1) zaehlt nur, was an der Heldin liegt.
func trefferwert(i: int, n: int) -> int:
	n += h.wucht + h.wucht_zug + h.stein + (riss_plus(i) if lebt(i) else 0)
	if h.blendung > 0: n = n / 2
	return n * 3 / 2 if lebt(i) and gegner[i].muerbe > 0 else n
## durch = Deckung des Ziels zaehlt nicht
func treffe(i: int, n: int, durch := false) -> int:
	if not lebt(i) or ausgang != "": return 0
	var g := gegner[i]; n = trefferwert(i, n)
	if h.blendung > 0: h.blendung -= 1
	if g.muerbe > 0: g.muerbe -= 1
	var war_fest: bool = g.fest > 0; var weg := schade(i, n, durch); if war_fest: _nachhall(true, n)
	var d := eigen(i, "dornen"); if d > 0 and ausgang == "": e("dornen", {"ziel": i}); getroffen(i, roundi(d * f_schaden))
	return weg
## Hedwigs Festpunkte geben Treffer weiter (siehe mass.gd)
func _nachhall(_war_fest: bool, _n: int) -> void: pass
## Schaden ohne Zuschlaege, Deckung hilft trotzdem
func schade(i: int, n: int, durch := false) -> int:
	if not lebt(i) or n <= 0: return 0
	var g := gegner[i]; var hart := eigen(i, "schuppen"); if hart > 0: n = maxi(n - roundi(hart * f_schaden), 1)
	if eigen(i, "nebel") > 0 and lebende().size() > 1: n = ceili(n / 2.0)
	if eigen(i, "klopfen") > 0:      # die Haustuer: Jeder Treffer klopft, beim dritten geht sie bis zum Zugende auf
		if not g.offen: g.klopf += 1; if g.klopf >= KLOPFEN: g.offen = true; e("tuer_auf", {"ziel": i})
		n = n * 2 if g.offen else mini(n, roundi(eigen(i, "klopfen") * f_leben))
	var ab := 0 if durch else mini(g.deckung, n); g.deckung -= ab; n -= ab; var weg := mini(n, g.leben); var grenze := eigen(i, "hoechstens")
	if grenze > 0: weg = mini(weg, maxi(roundi(grenze * f_leben) - int(g.heute), 0)); g.heute += weg
	g.leben -= weg; zug_schaden += weg; zaehl.schlag_hoch = maxi(zaehl.schlag_hoch, weg)
	e("treffer", {"ziel": i, "schaden": weg, "geblockt": ab})
	if g.leben <= 0: _stirbt(i)
	return weg
func riss_plus(i: int) -> int: return int(gegner[i].risse) / int(m("risse_je", RISSE_JE))
func schade_alle(n: int) -> void:
	if n > 0: for i in lebende(): schade(i, n + riss_plus(i))
## Pirmins Voegel verlassen, wer faellt (siehe schwarm.gd)
func _voegel_heim(_i: int) -> void: pass
## friedlich = eingefangen, da platzt nichts mehr
func _stirbt(i: int, friedlich := false) -> void:
	var g := gegner[i]; var wieder := eigen(i, "kehrt_wieder")
	if wieder > 0 and not g.wieder: g.wieder = true; g.leben = maxi(g.max * wieder / 100, 1); e("kehrt_wieder", {"ziel": i}); return
	if h.arm == i: h.arm = -1
	_voegel_heim(i); zaehl.tot += 1; e("tot", {"ziel": i}); if not g.karten.is_empty(): ablage.append_array(g.karten); g.karten = []; e("karten_zurueck")
	if m("risse_erben", false) and g.risse > 0:
		var n := zufallsziel(); if n >= 0: risse(n, g.risse)
	for t: Array in Gegner.D[g.id].get("tod", []) if not friedlich else []: if ausgang == "": _handle(i, g, t)
	if ausgang != "": return
	for k in lebende(): var tr := eigen(k, "trauer"); if tr > 0: gegner[k].wucht += tr; e("staerker", {"ziel": k, "n": tr})
	if lebende().is_empty(): ausgang = "sieg"; e("sieg")
	else: loese("gegner_tot", i)
## Was Gegner i jetzt taete, fertig aufgeloest
func tun_von(i: int) -> Array: return Gegner.zug(gegner[i]).tun
func _handle(_i: int, _g: Dictionary, _t: Array) -> void: pass      # was Gegner tun, steht in kampf.gd

# --- Risse ---
func risse(i: int, n: int) -> void:
	if lebt(i) and n > 0: gegner[i].risse += n; zaehl.risse_hoch = maxi(zaehl.risse_hoch, gegner[i].risse); e("risse", {"ziel": i, "n": n})
func risse_alle(n: int) -> void: for i in lebende(): risse(i, n)
## Loest alle Risse eines Gegners auf einmal aus und gibt ihre Zahl zurueck. teil = nur dieser Anteil in Prozent
func bruch(i: int, je: int, teil := 100) -> int:
	if not lebt(i): return 0
	var g := gegner[i]; var n: int = ceili(g.risse * teil / 100.0)
	if n <= 0: return 0
	g.risse -= n; if m("bruch_halb", false): g.risse += n / 2
	zaehl.brueche += 1; e("bruch", {"ziel": i, "n": n}); schade(i, (je + int(m("bruch_je"))) * n); loese("bruch", i, n); return n

# --- Deckung und Stuetzen ---
func deckwert(n: int) -> int: return ceili(n / 2.0) if h.rost > 0 else n
func decke(n: int) -> void:
	if n <= 0: return
	n = deckwert(n); if h.rost > 0: h.rost -= 1
	h.deckung += n; e("deckung", {"n": n})
func stuetze(n: int) -> void:
	n += int(m("stuetze_plus")) + (int(m("erste_stuetze")) if zaehl.stuetzen == 0 else 0); zaehl.stuetzen += 1
	if stuetzen.size() >= int(m("stuetzen_max", STUETZEN_MAX)) + int(m("stuetzen_mehr")):   # kein Platz mehr: die schwaechste wird verstaerkt
		var k := schwaechste(); stuetzen[k] += n; e("stuetze_staerker", {"platz": k, "n": n}); return
	stuetzen.append(n); zaehl.stuetzen_hoch = maxi(zaehl.stuetzen_hoch, stuetzen.size()); e("stuetze", {"platz": stuetzen.size() - 1, "n": n})
func schwaechste() -> int:
	var k := 0
	for i in stuetzen.size(): if stuetzen[i] < stuetzen[k]: k = i
	return k
func staerkste() -> int:
	var k := 0
	for i in stuetzen.size(): if stuetzen[i] > stuetzen[k]: k = i
	return k
func staerke_stuetzen(n: int) -> void:
	for i in stuetzen.size(): stuetzen[i] += n
	if not stuetzen.is_empty(): e("stuetzen_staerker", {"n": n})
func summe_stuetzen() -> int:
	var s := 0
	for n in stuetzen: s += n
	return s
func entferne_stuetze(k: int, wie: String) -> void:
	stuetzen.remove_at(k); e("stuetze_weg", {"platz": k, "wie": wie}); loese("stuetze_weg")
func splittere() -> void:
	var n := maxi(SPLITTERN + int(m("splittern")) - int(schichten.get("zimmerung", 0)), 0)
	if n == 0 or m("splittert_nie", false) or schichten.has("kathedrale") or zug < int(m("splittern_ab")): return
	for k in stuetzen.size(): stuetzen[k] = maxi(stuetzen[k] - n, 0)
	while stuetzen.rfind(0) >= 0: entferne_stuetze(stuetzen.rfind(0), "gesplittert")
	e("splittern", {"n": n})

# --- Staub und Karten ---
func staub_hand(n: int) -> void:
	for i in n: (hand if hand.size() < HAND_MAX else ablage).append(STAUB)
	if n > 0: e("staub", {"n": n, "ort": "hand"})
func staub_ablage(n: int) -> void:
	for i in n: ablage.append(STAUB)
	if n > 0: e("staub", {"n": n, "ort": "ablage"})
static func staub_in(l: Array) -> int:
	var n := 0
	for k: Dictionary in l: if k.id == "staub": n += 1
	return n
static func ohne_staub(l: Array) -> Array: return l.filter(func(k: Dictionary) -> bool: return k.id != "staub")
func schutt_ablage(n: int) -> void:
	for i in n: ablage.append(SCHUTT)
	if n > 0: e("schutt", {"n": n})
## Entfernt Staub von der Hand und meldet, wie viel es war. hoechstens = -1: allen
func verpuffe(hoechstens := -1) -> int:
	var n := staub_in(hand); if n == 0: return 0
	if hoechstens < 0 or hoechstens >= n: hand = ohne_staub(hand)
	else: n = hoechstens; hand = hand.duplicate(); for k in n: hand.remove_at(hand.rfind(STAUB))
	e("verpufft", {"n": n}); n += int(m("staub_plus")); zaehl.verpufft += n; zaehl.staub_hoch = maxi(zaehl.staub_hoch, n); loese("verpufft", -1, n); return n
func mische(l: Array) -> void:
	for i in range(l.size() - 1, 0, -1): var j := z.randi_range(0, i); var t: Variant = l[i]; l[i] = l[j]; l[j] = t
## Jost kehrt die Asche zusammen, wenn sonst nichts mehr zu ziehen ist (siehe glut.gd)
func _kehre_asche() -> void: pass
func ziehe(n: int) -> int:
	var staub := 0
	for i in n:
		if hand.size() >= HAND_MAX: break
		if zieh.is_empty():
			var frei := ablage.filter(func(q: Dictionary) -> bool: return not q.nr in ruht); if not frei.is_empty(): ablage = ablage.filter(func(q: Dictionary) -> bool: return q.nr in ruht); zieh = frei; mische(zieh); e("gemischt"); loese("gemischt")
			else: _kehre_asche()
			if zieh.is_empty(): break
		var k: Dictionary = zieh.pop_back(); var lag_offen: bool = h.offene > 0; if lag_offen: h.offene -= 1
		if k.id == "schutt" and m("schutt_weg", false): e("schutt_weg"); ziehe(1); continue
		hand.append(k); e("gezogen", {"karte": k}); if lag_offen: loese("offen_gezogen")
		if k.id == "staub": staub += 1; zaehl.staub_zug += 1; zaehl.staub_kampf += 1; loese("staub_gezogen", -1, zaehl.staub_zug)
		elif k.id == "schutt" or Flueche.D.has(k.id):
			for t: Array in Flueche.D.get(k.id, {}).get("beim_ziehen", []): call("w_" + t[0], t, {}, -1)
			loese("last_gezogen")
		if ausgang != "": break
	return staub

# --- Schaden an der Heldin ---
func verliere(n: int) -> void:
	if n <= 0: return
	h.leben = maxi(h.leben - n, 0); e("leben", {"n": -n})
	if h.leben == 0 and "lebenswasser" in traenke: traenke.erase("lebenswasser"); zaehl.traenke += 1; h.leben = maxi(h.max * 3 / 10, 1); e("funke", {"n": h.leben})
	if h.leben == 0 and m("funke") > 0 and int(h.get("funke", 0)) == 0: h.leben = int(m("funke")); h["funke"] = 1; e("funke", {"n": h.leben})
	if h.leben == 0 and ausgang == "": ausgang = "tod"; e("tod")
## Was von einer Heilung uebrig bleibt, wenn so viel Stein im Arm sitzt
static func heilwert(n: int, stein: int) -> int: return n - n * stein * STEIN_HEIL / 100
func heile(n: int) -> void: var v: int = mini(heilwert(n, h.stein), h.max - h.leben); if v > 0: h.leben += v; e("leben", {"n": v})
## Ein Treffer durch Gegner i: erst Deckung, dann die Stuetzen von vorn, dann das Leben
func getroffen(i: int, n: int) -> void:
	if ausgang != "": return
	if h.muerbe > 0: h.muerbe -= 1; n = n * 3 / 2
	if h.geist > 0: n = mini(n, 1)
	var ab: int = mini(h.deckung, n); h.deckung -= ab; n -= ab; var getroffene := false; var gehalten := n
	if ab > 0: e("geblockt", {"n": ab})
	while n > 0 and not stuetzen.is_empty():
		getroffene = true
		if stuetzen[0] > n: stuetzen[0] -= n; e("stuetze_getroffen", {"n": n}); n = 0
		else: n -= stuetzen[0]; entferne_stuetze(0, "zerbrochen")
	if getroffene:
		loese("stuetze_getroffen", i); if m("stuetze_schlaegt", false): schade(i, gehalten - n)
	if n > 0:
		if zaehl.treffer_genommen == 0 and m("erster_treffer", 0) > 0: n = mini(n, m("erster_treffer"))
		zaehl.treffer_genommen += 1; verliere(n); loese("verletzt", i, n)
