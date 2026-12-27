extends Pruefer
## Jede Karte, jede Schicht, jedes Relikt, jeder Schlussstein, jede Gegneraktion. Sollwerte von Hand aus den Kartentexten gerechnet.

## Ausgangslage: Gegner 0 hat 9 Risse, Stuetzen 7/4/5, 3 Staub auf der Hand, 2 Staub in der Ablage, 3 Licht, 50 von 72 Leben.
## Sollwerte: s0/s1 Schaden, r0/r1 Risse, st Stuetzen, d Deckung, l Licht, hs/as Staub auf Hand/Ablage, hk andere Handkarten, raus, hp
const GRUND := {"s0": 0, "s1": 0, "r0": 9, "r1": 0, "st": [7, 4, 5], "d": 0, "l": 2, "hs": 3, "as": 2, "hk": 0, "raus": 0, "hp": 50}
const KARTEN := {
	"hauen": [{"s0": 10}, {"s0": 13}], "ducken": [{"d": 6}, {"d": 9}], "durchatmen": [{"d": 4, "hk": 1}, {"d": 7, "hk": 1}],
	"anreissen": [{"s0": 8, "r0": 12}, {"s0": 10, "r0": 13}], "haarriss": [{"s0": 5, "r0": 11, "l": 3}, {"s0": 6, "r0": 12, "l": 3}],
	"durchbruch": [{"s0": 45, "r0": 0, "l": 1}, {"s0": 54, "r0": 0, "l": 1}], "kurze_schlaege": [{"s0": 18}, {"s0": 24}],
	"abklopfen": [{"d": 6, "r0": 11, "r1": 2}, {"d": 8, "r0": 12, "r1": 3}], "keil": [{"r0": 18, "raus": 1}, {"r0": 18, "raus": 1, "l": 3}],
	"nachsetzen": [{"s0": 19}, {"s0": 25}], "klueftung": [{"raus": 1}, {"raus": 1}], "absplittern": [{"s0": 27, "r0": 0, "d": 9}, {"s0": 36, "r0": 0, "d": 9}],
	"sollbruch": [{"raus": 1, "l": 1}, {"raus": 1}], "bergschlag": [{"s0": 45, "r0": 0, "l": 0}, {"s0": 63, "r0": 0, "l": 0}],
	"strebe": [{"st": [7, 4, 5, 7]}, {"st": [7, 4, 5, 10]}], "nachkeilen": [{"st": [11, 8, 9]}, {"st": [13, 10, 11]}],
	"rauben": [{"s0": 24, "s1": 21, "st": [4, 5]}, {"s0": 33, "s1": 30, "st": [4, 5]}], "schulterstoss": [{"s0": 22}, {"s0": 29}],
	"verzug": [{"d": 4, "st": [7, 4, 5, 4]}, {"d": 5, "st": [7, 4, 5, 6]}], "tuerstock": [{"st": [7, 11, 5, 7], "l": 1}, {"st": [7, 14, 5, 10], "l": 1}],
	"gewoelbe": [{"d": 14}, {"d": 19}], "zimmerung": [{"raus": 1}, {"raus": 1, "l": 3}], "einsturz": [{"s0": 35, "s1": 32, "st": [], "l": 1}, {"s0": 35, "s1": 32, "st": []}],
	"grundpfeiler": [{"raus": 1, "l": 1}, {"raus": 1, "l": 1}], "widerlager": [{"raus": 1, "l": 1}, {"raus": 1, "l": 1}],
	"schraemen": [{"s0": 16, "as": 4}, {"s0": 20, "as": 4}], "wetterzug": [{"hk": 2}, {"hk": 3}], "schlagwetter": [{"s0": 30, "s1": 27, "hs": 0, "l": 1}, {"s0": 39, "s1": 36, "hs": 0, "l": 1}],
	"aufwirbeln": [{"hs": 5, "hk": 1, "l": 3}, {"hs": 5, "hk": 2, "l": 3}], "grober_hieb": [{"s0": 27, "as": 5, "l": 1}, {"s0": 34, "as": 5, "l": 1}],
	"staubtuch": [{"d": 15}, {"d": 22}], "funkenschlag": [{"s0": 36}, {"s0": 44}], "auskehren": [{"hs": 0, "hk": 3}, {"hs": 0, "hk": 3, "l": 3}],
	"russlunge": [{"raus": 1}, {"raus": 1}], "kettenzuendung": [{"s0": 53, "s1": 50, "hs": 0, "as": 0, "l": 0}, {"s0": 53, "s1": 50, "hs": 0, "as": 0, "l": 1}],
	"zweiter_atem": [{"raus": 1, "l": 1}, {"raus": 1}], "gebirgsdruck": [{"raus": 1}, {"raus": 1}], "setzriss": [{"st": [7, 4, 5, 3], "r0": 17, "r1": 8}, {"st": [7, 4, 5, 5], "r0": 21, "r1": 12}],
	"verdaemmen": [{"hs": 0, "st": [22, 19, 20], "s0": 18, "s1": 15}, {"hs": 0, "st": [28, 25, 26], "s0": 24, "s1": 21}], "kohlenstoss": [{"raus": 1, "l": 3}, {"raus": 1, "l": 3}], "bohrmehl": [{"raus": 1}, {"raus": 1, "l": 3}],
	"sprengloch": [{"s0": 81, "r0": 0, "hs": 0}, {"s0": 108, "r0": 0, "hs": 0}],
	"lampe": [{"l": 5, "raus": 1}, {"l": 6, "raus": 1}], "schichtwechsel": [{"hs": 0, "as": 5, "hk": 5}, {"hs": 0, "as": 5, "hk": 7}], "henkelmann": [{"hp": 57, "raus": 1}, {"hp": 60, "raus": 1}],
}
func kampf(o := {}) -> Kampf:
	return Kampf.beginne({"leben": 50, "max": 72, "deck": o.get("deck", []), "relikte": o.get("relikte", []), "schluss": o.get("schluss", ""), "verwerfungen": o.get("verwerfungen", []), "gegner": o.get("gegner", ["puppe", "puppe"]), "sohle": o.get("sohle", 1), "saat": 7})
func lage(o := {}) -> Kampf:
	var k := kampf(o); k.gegner[0].risse = 9; k.stuetzen.assign([7, 4, 5]); k.h.licht = 3; k.h.deckung = 0
	k.hand = [Ader.STAUB, Ader.STAUB, Ader.STAUB]; k.ablage = [Ader.STAUB, Ader.STAUB]; k.zieh = []; k.raus = []
	for i in 12: k.zieh.append(Blatt.neu("ducken", 100 + i))
	return k
func karte(k: Kampf, id: String, plus := false, ziel := 0) -> bool:
	k.hand.append(Blatt.neu(id, 1, plus)); return k.spiele(k.hand.size() - 1, ziel)
func mess(k: Kampf) -> Dictionary:
	var hs := Ader.staub_in(k.hand)
	return {"s0": 200 - k.gegner[0].leben, "s1": 200 - k.gegner[1].leben, "r0": k.gegner[0].risse, "r1": k.gegner[1].risse, "st": k.stuetzen, "d": k.h.deckung, "l": k.h.licht, "hs": hs, "as": Ader.staub_in(k.ablage), "hk": k.hand.size() - hs, "raus": k.raus.size(), "hp": k.h.leben}

func _init() -> void:
	Gegner.D = AlterMann.GEGNER.merged({"puppe": {"name": "Puppe", "leben": [200, 200], "zuege": {"nix": {"tun": []}}, "folge": ["nix"]}})
	_karten(); _schichten(); _relikte(); _schluss(); _gegner(); _grenzen(); _texte(); fertig("regeln")

func _karten() -> void:
	gleich(Marthe.KARTEN.size(), 45, "Zahl der Karten")
	for id: String in Marthe.KARTEN:
		ok(KARTEN.has(id), "Karte ohne Test: " + id)
		for p in 2:
			var k := lage(); ok(karte(k, id, p == 1), id + " laesst sich spielen")
			gleich(mess(k), GRUND.merged(KARTEN[id][p], true), id + ("+" if p else ""))
	var k := lage(); k.gegner[0].risse = 15; karte(k, "bergschlag"); gleich([200 - k.gegner[0].leben, 200 - k.gegner[1].leben], [75, 75], "Bergschlag ab 15 Rissen")
	k = lage(); k.stuetzen.assign([5, 5]); karte(k, "gewoelbe"); gleich(k.h.deckung, 6, "Gewoelbe mit 2 Stuetzen")
	k = lage(); k.gegner[0].risse = 7; karte(k, "nachsetzen"); gleich(200 - k.gegner[0].leben, 10, "Nachsetzen unter 8 Rissen")
	k = lage(); k.stuetzen.clear(); karte(k, "verdaemmen"); gleich(k.stuetzen, [15], "Verdaemmen ohne Stuetze")
	k = lage(); k.zieh.append(Ader.STAUB); karte(k, "wetterzug"); gleich([Ader.staub_in(k.hand), k.hand.size()], [4, 6], "Wetterzug zieht fuer Staub nach")
	k = lage(); k.stuetzen.clear(); karte(k, "rauben"); gleich(k.gegner[0].leben, 200, "Rauben ohne Stuetze")

func _schichten() -> void:
	var k := lage(); karte(k, "klueftung"); k.beende_zug(); gleich([k.gegner[0].risse, k.gegner[1].risse], [12, 3], "Klueftung")
	k = lage(); karte(k, "klueftung"); karte(k, "klueftung"); k.beende_zug(); gleich(k.gegner[1].risse, 6, "Klueftung zweimal")
	k = lage(); karte(k, "sollbruch"); k.h.licht = 3; karte(k, "durchbruch"); gleich([k.h.licht, k.hand.size()], [2, 4], "Sollbruchstelle")
	k = lage(); karte(k, "zimmerung"); k.beende_zug(); gleich(k.stuetzen, [6, 3, 4], "Zimmerung")
	k = lage(); k.beende_zug(); gleich(k.stuetzen, [5, 2, 3], "Splittern")
	k = lage(); k.beende_zug(); k.beende_zug(); gleich(k.stuetzen, [3, 1], "Splittern bis zum Ende")
	k = lage(); karte(k, "grundpfeiler"); k.beende_zug(); gleich(k.stuetzen, [5, 2, 3, 4], "Grundpfeiler")
	k = lage(); karte(k, "widerlager"); k.beende_zug(); gleich(200 - k.gegner[1].leben, 9, "Widerlager")
	k = lage(); karte(k, "russlunge"); k.zieh.append(Ader.STAUB); k.zieh.append(Ader.STAUB); k.beende_zug(); gleich(200 - k.gegner[1].leben, 6, "Russige Lunge")
	k = lage(); karte(k, "zweiter_atem"); k.beende_zug(); gleich([k.h.licht, Ader.staub_in(k.hand)], [4, 1], "Zweiter Atem")
	k = lage(); karte(k, "gebirgsdruck"); k.getroffen(1, 3); gleich([k.gegner[1].risse, k.stuetzen], [3, [4, 4, 5]], "Gebirgsdruck")
	k = lage(); karte(k, "kohlenstoss"); k.getroffen(1, 7); gleich([k.hand.size(), Ader.staub_in(k.hand), k.stuetzen], [5, 4, [4, 5]], "Kohlenstoss")
	k = lage(); karte(k, "bohrmehl"); karte(k, "durchbruch"); gleich([Ader.staub_in(k.hand), k.h.deckung], [6, 9], "Bohrmehl bei 9 Rissen")

func _relikte() -> void:
	gleich(Relikte.D.size(), 24, "Zahl der Relikte"); var je := {}
	for r: String in Relikte.D: je[Relikte.D[r].ader] = je.get(Relikte.D[r].ader, 0) + 1; ok(Relikte.D[r].has("haken") or Relikte.D[r].has("mod") or Relikte.D[r].has("lauf"), r + " tut etwas")
	gleich([je.risse, je.stuetzen, je.staub, je[""]], [4, 4, 4, 12], "Relikte je Ader")
	var deck := []; for i in 12: deck.append(Blatt.neu("ducken", i))
	var k := kampf({"relikte": ["meissel"]}); gleich(k.gegner[1].risse, 3, "Meissel")
	k = lage({"relikte": ["stimmgabel"]}); karte(k, "durchbruch"); gleich(k.h.deckung, 6, "Stimmgabel")
	k = lage({"relikte": ["lupe"]}); karte(k, "hauen"); gleich(200 - k.gegner[0].leben, 11, "Lupe")
	k = lage({"relikte": ["bernstein"]}); k.gegner[0].leben = 1; karte(k, "hauen"); gleich(k.gegner[1].risse, 9, "Bernstein")
	k = kampf({"relikte": ["fichte"]}); gleich(k.stuetzen, [7], "Fichte")
	k = lage({"relikte": ["eisenschuh"]}); karte(k, "strebe"); gleich(k.stuetzen, [7, 4, 5, 9], "Eiserner Schuh")
	k = lage({"relikte": ["zollstock"]}); k.h.licht = 9; for i in 4: karte(k, "strebe")
	gleich(k.stuetzen, [7, 11, 5, 7, 7, 7], "Zollstock")
	k = lage({"relikte": ["diele"]}); karte(k, "einsturz"); gleich(200 - k.gegner[1].leben, 47, "Knarrende Diele")
	k = lage({"relikte": ["halstuch"]}); k.zieh.append(Ader.STAUB); k.zieh.append(Ader.STAUB); k.beende_zug(); gleich([k.hand.size(), Ader.staub_in(k.hand)], [6, 2], "Nasses Halstuch")
	k = lage({"relikte": ["feuerstein"]}); karte(k, "schlagwetter"); gleich(200 - k.gegner[1].leben, 48, "Feuerstein")
	k = lage({"relikte": ["kanarienfeder"]}); k.zieh.append(Ader.STAUB); k.zieh.append(Ader.STAUB); k.beende_zug(); gleich(k.h.licht, 4, "Kanarienfeder")
	k = kampf({"relikte": ["schaufel"], "deck": deck}); gleich([k.h.wucht, Ader.staub_in(k.hand) + Ader.staub_in(k.zieh)], [1, 2], "Kohlenschaufel")
	k = kampf({"relikte": ["zweitlampe", "sohlen"]}); gleich([k.h.licht, k.h.deckung], [4, 9], "Zweite Lampe und Dicke Sohlen"); k.beende_zug(); gleich([k.h.licht, k.h.deckung], [3, 0], "nur im ersten Zug")
	k = kampf({"relikte": ["pfeife"], "deck": deck}); gleich(k.hand.size(), 7, "Grubenpfeife"); k.beende_zug(); gleich(k.hand.size(), 5, "Grubenpfeife nur anfangs")
	k = lage({"relikte": ["schleifstein"]}); k.h.licht = 9; for i in 5: karte(k, "hauen", false, 1)
	gleich(200 - k.gegner[1].leben, 45, "Schleifstein")
	k = lage({"relikte": ["filzhut"]}); k.stuetzen.clear(); k.getroffen(0, 20); k.getroffen(0, 20); gleich(k.h.leben, 25, "Verbeulter Filzhut")
	k = kampf({"relikte": ["taschenuhr"]}); k.beende_zug(); gleich(k.h.licht, 3, "Taschenuhr Zug 2"); k.beende_zug(); gleich(k.h.licht, 4, "Taschenuhr Zug 3")
	k = lage({"relikte": ["oelkanne"]}); karte(k, "haarriss"); gleich(k.h.deckung, 3, "Oelkaennchen")
	k = kampf({"relikte": ["handschuh"], "deck": deck}); k.beende_zug([k.hand[0].nr, k.hand[1].nr, k.hand[2].nr]); gleich(k.hand.size(), 7, "Fremder Handschuh")
	var l := Lauf.neu(3); l.nimm_relikt("hering"); gleich([l.leben, l.leben_max], [82, 82], "Salzhering")
	l.nimm_relikt("korb"); l.nimm_relikt("lohnbeutel"); l.nimm_relikt("knochenwuerfel"); gleich([l.lauf_wert("heil_nach_kampf"), l.lauf_wert("lohn_p"), l.lauf_wert("auswahl")], [4, 25, 1], "Henkelkorb, Lohnbeutel, Knochenwuerfel")

func _schluss() -> void:
	var k := lage({"schluss": "risse"}); karte(k, "durchbruch"); gleich([200 - k.gegner[0].leben, k.gegner[0].risse], [45, 4], "Alter Bruch")
	k = lage({"schluss": "stuetzen"}); karte(k, "verzug"); k.beende_zug(); gleich([k.h.deckung, k.stuetzen], [0, [7, 4, 5, 4]], "Kernholz")
	k = lage({"schluss": "staub"}); k.beende_zug(); gleich(Ader.staub_in(k.hand), 3, "Schwarze Schicht")
	var pr := {"harter_berg": func(x: Kampf) -> bool: return x.gegner[0].deckung == 8, "matte_wetter": func(x: Kampf) -> bool: return x.m("duenne_luft") == 8, "unruhiger_berg": func(x: Kampf) -> bool: return x.m("unruhe") == 7,
		"staubige_strecke": func(x: Kampf) -> bool: return Ader.staub_in(x.hand) + Ader.staub_in(x.zieh) == 2, "sinterwasser": func(x: Kampf) -> bool: x.gegner[0].risse = 5; x.beende_zug(); return x.gegner[0].risse == 4,
		"nasses_holz": func(x: Kampf) -> bool: x.stuetzen.assign([9]); x.beende_zug(); return x.stuetzen == [6]}
	for v: String in Tiefe.VERWERFUNGEN: ok(pr[v].call(kampf({"verwerfungen": [v]})) if pr.has(v) else Tiefe.VERWERFUNGEN[v].has("lauf"), "Verwerfung " + v)

## Jede Aktion jedes Gegners einzeln, der Schaden muss zur gezeigten Absicht passen
func _gegner() -> void:
	gleich([AlterMann.GEGNER.size(), AlterMann.BROCKEN.size(), AlterMann.WAECHTER.size()], [14, 3, 2], "Zahl der Gegner"); var prueft := {}
	for id: String in AlterMann.GEGNER:
		var d: Dictionary = AlterMann.GEGNER[id]; prueft[d.get("prueft", "")] = prueft.get(d.get("prueft", ""), 0) + 1
		var folge: Array = d.get("folge", []) + d.get("wut", []) + (d.wahl.keys() if d.has("wahl") else []); if d.has("start"): folge.append(d.start)
		for a: String in d.zuege: ok(a in folge, "%s nutzt %s" % [id, a])
		for a: String in folge:
			ok(d.zuege.has(a), "%s kennt %s" % [id, a]); var k := lage({"gegner": [id]}); k.stuetzen.clear(); k.gegner[0].absicht = a; var droht := 0
			for x: Array in k.absicht(0).hiebe: droht += x[0] * x[1]
			gleich(k.drohender_schaden(), droht, id + " Drohung"); k.h.leben = 1000; k.h.max = 1000; var vor: int = k.gegner[0].leben; k.ereignisse.clear(); k.beende_zug()
			var hiebe := 0; for x: Dictionary in k.ereignisse: if x.art == "hieb": hiebe += x.schaden
			gleich(hiebe, droht, "%s/%s trifft wie angezeigt" % [id, a]); ok(not k.ereignisse.is_empty() and vor > 0, id)
	for a in ["risse", "stuetzen", "staub"]: ok(prueft.get(a, 0) >= 2, "zwei Gegner pruefen " + a)
	for g: Array in AlterMann.LEICHT + AlterMann.SCHWER + AlterMann.BROCKEN + AlterMann.WAECHTER: for id: String in g: ok(AlterMann.GEGNER.has(id), "Gruppe kennt " + id)
	var k := lage({"gegner": ["stuetzennager"]}); k.stuetzen.assign([20]); k.gegner[0].absicht = "nagen"; k.beende_zug(); gleich(k.stuetzen, [4], "Nagen doppelt gegen Stuetzen (20-14-2)")
	k = lage({"gegner": ["stuetzennager"]}); k.stuetzen.assign([6]); k.getroffen(0, 8, true); gleich([k.stuetzen, k.h.leben], [[], 45], "Nagen frisst durch: 8-3")
	k = lage({"gegner": ["sinterkriecher"]}); k.gegner[0].absicht = "kruste"; k.beende_zug(); gleich(k.gegner[0].risse, 4, "Kitten 3 und 2")
	k = lage({"gegner": ["balgtier"]}); k.gegner[0].absicht = "saugen"; k.beende_zug(); gleich([k.gegner[0].wucht, k.h.leben], [5, 50 - 0], "Balgtier frisst 5 Staub, Stuetzen halten 11")
	k = lage({"gegner": ["russkind", "puppe"]}); k.gegner[0].absicht = "greifen"; k.beende_zug(); k.gegner[0].absicht = "weg"; k.beende_zug(); gleich([k.h.beute, k.lebt(0)], [-12, false], "Russkind flieht mit Lohn")
	k = lage({"gegner": ["russkind"]}); k.gegner[0].absicht = "greifen"; k.beende_zug(); k.schade(0, 99); gleich([k.h.beute, k.ausgang], [0, "sieg"], "Erschlagenes Russkind gibt den Lohn zurueck")
	k = lage({"gegner": ["mottenlampe"]}); k.beende_zug(); gleich(k.gegner.size(), 2, "Mutterlampe ruft")
	k = lage({"gegner": ["alter_mann"]}); k.schade(0, 70); k.beende_zug(); gleich([k.gegner[0].wut, k.gegner[0].absicht], [true, "erinnern"], "Wut unter der Haelfte")
	k = lage({"sohle": 2, "gegner": ["foerdermaschine"]}); gleich(k.gegner[0].leben, roundi(154 * 1.5), "Leben auf Sohle 2"); gleich(k.hieb(k.gegner[0], 20), 24, "Schaden auf Sohle 2")
	gleich([snappedf(Tiefe.leben(10), 0.1), snappedf(Tiefe.schaden(10), 0.1)], [23.2, 7.2], "Sohle 10")

func _grenzen() -> void:
	var k := lage(); k.gespielt = 14; k.hand = []; karte(k, "ducken"); gleich(k.h.leben, 49, "Duenne Luft ab der 15. Karte"); k = lage(); k.gespielt = 13; karte(k, "ducken"); gleich(k.h.leben, 50, "14. Karte frei")
	k = lage(); k.zug = 11; gleich(k.unruhe(), 1.0, "Zug 11 ruhig"); k.zug = 12; gleich(k.unruhe(), 1.25, "Zug 12 unruhig"); k.zug = 14; gleich(snappedf(k.unruhe(), 0.001), 1.953, "Zug 14")
	k = lage(); k.h.muerbe = 1; k.stuetzen.clear(); k.getroffen(0, 10); k.getroffen(0, 10); gleich(k.h.leben, 25, "Muerbe gilt einmal"); k = lage(); k.h.blendung = 1; karte(k, "hauen"); gleich(200 - k.gegner[0].leben, 5, "Blendung halbiert")
	k = lage(); k.h.leben = 3; k.stuetzen.clear(); k.getroffen(0, 9); gleich([k.h.leben, k.ausgang, karte(k, "hauen")], [0, "tod", false], "Tod beendet den Kampf")
	k = lage(); for g: Dictionary in k.gegner: g.leben = 5
	karte(k, "schlagwetter"); gleich([k.ausgang, k.lebende().size()], ["sieg", 0], "Sieg"); k = lage(); k.h.licht = 0; gleich(karte(k, "hauen"), false, "Ohne Licht nichts"); gleich(k.spiele(0), false, "Staub ist nicht spielbar")
	k = lage(); k.gegner[0].leben = 0; gleich(karte(k, "hauen"), false, "Tote sind kein Ziel"); k = lage(); for i in 9: k.ziehe(1)
	gleich(k.hand.size(), 10, "Handlimit"); k = lage(); k.hand.append(Blatt.neu("hauen", 5)); k.beende_zug([5]); gleich(k.hand.size(), 6, "Brusttasche"); k = lage(); k.h.klamm = 2; k.h.dunkel = 1; k.beende_zug(); gleich([k.hand.size(), k.h.licht], [3, 2], "Klamm und Dunkel")

func _texte() -> void:
	for id: String in Marthe.KARTEN:
		for p in [false, true]: var t := Blatt.text(Blatt.neu(id, 0, p)); ok(not "{" in t and t.length() > 5, "Text " + id); ok(t.length() < 125, "Text zu lang: " + id)
		var d: Dictionary = Marthe.KARTEN[id]; ok(d.art in ["angriff", "handgriff", "schicht"] and d.ziel in ["einer", "alle", "selbst"], id + " Art und Ziel"); ok(not d.plus.is_empty(), id + " laesst sich schaerfen")
