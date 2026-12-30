extends Kampfpruefer
## Jost: jede Karte mit Sollwerten von Hand aus den Kartentexten, dazu Glut, Meiler, Rauch und Ins Feuer.

## Ausgangslage: Hand Stochern (glimmt), Mantel zu (kalt), Stochern (weissgluehend). Eine Karte im Meiler, 4 Rauch, 2 verbrannte Karten (eine davon liegt in raus),
## 2 Karten in der Ablage, 3 Licht, 50 von 72 Leben. Gefragt wird immer nach den ersten Karten, die gehen.
## Sollwerte: s0/s1 Schaden, d Deckung, l Licht, q Rauch, m Karten im Meiler, g Glut der Handkarten, as Ablage, raus, hp, b Brandmale
const GRUND := {"s0": 0, "s1": 0, "d": 0, "l": 2, "q": 4, "m": 1, "g": [1, 0, 3], "as": 3, "raus": 1, "hp": 50, "b": 0}
const WEG := {"as": 2, "raus": 2}      # Schicht oder verbraucht
const KARTEN := {
	"stochern": [{"s0": 6}, {"s0": 9}], "mantel_zu": [{"d": 6}, {"d": 9}], "abwarten": [{"d": 3, "g": [1, 0, 3, 0]}, {"d": 6, "g": [1, 0, 3, 0]}],
	"schuerhaken": [{"s0": 7}, {"s0": 10}], "anfachen": [{"l": 3, "g": [2, 0, 3]}, {"l": 3, "g": [3, 0, 3]}], "heisses_eisen": [{"s0": 13, "l": 1}, {"s0": 17, "l": 1}], "schmieden": [{"s0": 7, "g": [2, 0, 3]}, {"s0": 10, "g": [2, 0, 3]}],
	"gluehender_nagel": [{"s0": 9}, {"s0": 12}], "ofentuer": [{"d": 11}, {"d": 14}], "zange": [{"d": 4, "l": 3}, {"d": 7, "l": 3}], "nachlegen": [{"g": [1, 0, 3, 1, 1]}, {"g": [1, 0, 3, 1, 1, 1]}], "abschrecken": [{"d": 4, "l": 3, "g": [0, 0, 3]}, {"d": 6, "l": 3, "g": [0, 0, 3]}],
	"blasebalg_treten": [{"g": [2, 1, 3]}, {"g": [2, 1, 3], "l": 3}], "funkenregen": [{"s0": 8, "s1": 8}, {"s0": 11, "s1": 11}], "amboss": [{"s0": 12, "l": 1}, {"s0": 16, "l": 1}], "durchgebrannt": [WEG, WEG], "nicht_anfassen": [WEG, WEG], "geduld": [WEG, {"l": 3, "as": 2, "raus": 2}],
	"feuerprobe": [{"s0": 18, "l": 0}, {"s0": 24, "l": 0}], "weissglut": [{"g": [3, 3, 3], "l": 1, "as": 2, "raus": 2}, {"g": [3, 3, 3], "as": 2, "raus": 2}], "zwei_feuer": [{"l": 1, "as": 2, "raus": 2}, WEG], "handwaerme": [{"d": 6, "g": [1, 1, 3]}, {"d": 9, "g": [1, 1, 3]}],
	"einschichten": [{"d": 5, "l": 3, "m": 2, "g": [0, 3]}, {"d": 8, "l": 3, "m": 2, "g": [0, 3]}], "holzstoss": [{"d": 7, "m": 3, "g": [3]}, {"d": 10, "m": 3, "g": [3]}], "erdmantel": [{"d": 8}, {"d": 11}], "meilerstoss": [{"s0": 9}, {"s0": 12}],
	"kienholz": [{"s0": 6, "m": 2, "as": 2}, {"s0": 9, "m": 2, "as": 2}], "nachtwache": [{"d": 6, "m": 2}, {"d": 9, "m": 2}], "stammholz": [{"s0": 24, "l": 0}, {"s0": 31, "l": 0}], "dicke_rinde": [{"d": 22, "l": 0}, {"d": 29, "l": 0}], "luftloch": [{"d": 5}, {"d": 8}],
	"aufbrechen": [{"m": 0, "g": [1, 0, 3, 3]}, {"m": 0, "g": [1, 0, 3, 3], "l": 3}], "umstossen": [{"s0": 9, "s1": 9, "m": 0, "as": 4}, {"s0": 13, "s1": 13, "m": 0, "as": 4}], "holz_vor_huette": [{"m": 3, "as": 1}, {"m": 3, "as": 1}], "langer_brand": [{"m": 2, "g": [0, 3]}, {"m": 2, "g": [0, 3], "l": 3}],
	"grasnarbe": [WEG, WEG], "breiter_grund": [WEG, WEG], "holzkohle": [{"l": 1, "as": 2, "raus": 2}, WEG], "koehlerhuette": [{"l": 1, "as": 2, "raus": 2}, WEG], "meisterstueck": [{"m": 3, "as": 2, "raus": 2}, {"m": 3, "as": 2, "raus": 2, "l": 3}],
	"nasses_laub": [{"d": 4, "q": 6}, {"d": 6, "q": 7}], "husten": [{"s0": 8, "s1": 8, "q": 0}, {"s0": 12, "s1": 12, "q": 0}], "pfeife_stopfen": [{"l": 3, "q": 5, "g": [1, 0, 3, 0]}, {"l": 3, "q": 7, "g": [1, 0, 3, 0]}], "aus_dem_qualm": [{"s0": 10}, {"s0": 15}],
	"verheizen": [{"l": 3, "q": 5, "raus": 2, "g": [0, 3, 0]}, {"l": 3, "q": 5, "raus": 2, "g": [0, 3, 0, 0]}], "rauchwand": [{"d": 7, "q": 8, "l": 1}, {"d": 9, "q": 10, "l": 1}], "rauchfahne": [{"q": 6}, {"q": 6}], "brandschlag": [{"s0": 7, "q": 5, "raus": 2, "g": [0, 3]}, {"s0": 10, "q": 5, "raus": 2, "g": [0, 3]}],
	"was_ich_nicht_sehe": [{"s0": 8}, {"s0": 11}], "aschehaufen": [{"s0": 9}, {"s0": 12}], "raeuchern": [{"q": 6}, {"q": 6}], "verdichten": [{"q": 8, "as": 2, "raus": 2}, {"q": 8, "as": 2, "raus": 2, "l": 3}], "frische_luft": [{"q": 0, "l": 4}, {"q": 0, "l": 4}], "stickluft": [{"s0": 12, "l": 1}, {"s0": 16, "l": 1}],
	"dicke_luft": [WEG, WEG], "asche_im_bart": [WEG, WEG], "schwefel": [{"l": 0, "as": 2, "raus": 2}, {"l": 1, "as": 2, "raus": 2}], "aus_der_asche": [{"g": [1, 0, 3, 3], "as": 2}, {"g": [1, 0, 3, 3], "as": 2}],
	"glutnest": [WEG, {"l": 3, "as": 2, "raus": 2}], "offener_meiler": [{"s0": 12}, {"s0": 16}], "heiss_einlegen": [{"d": 5, "l": 3, "m": 2, "g": [0, 3]}, {"d": 7, "l": 3, "m": 2, "g": [0, 3]}], "kohlenbrenner": [{"s0": 8}, {"s0": 11}],
	"feuerschlucker": [{"s0": 12, "q": 5, "raus": 2, "g": [0, 3]}, {"s0": 16, "q": 5, "raus": 2, "g": [0, 3]}], "ueberhitzt": [{"l": 4, "q": 6, "raus": 2, "g": [1, 0]}, {"l": 4, "q": 8, "raus": 2, "g": [1, 0]}], "funken_im_qualm": [WEG, WEG], "brandgeruch": [{"s0": 7}, {"s0": 9}], "schwelbrand": [WEG, {"l": 3, "as": 2, "raus": 2}],
	"rauchfang": [{"q": 6, "m": 2, "g": [0, 3, 0]}, {"q": 7, "m": 2, "g": [0, 3, 0]}], "zugedeckt": [{"d": 5, "q": 5}, {"d": 8, "q": 5}], "meilerbrand": [{"s0": 9, "s1": 9, "l": 1, "m": 0, "q": 5, "raus": 2}, {"s0": 13, "s1": 13, "l": 1, "m": 0, "q": 5, "raus": 2}],
	"kienspan": [{"l": 5, "as": 2, "raus": 2}, {"l": 6, "as": 2, "raus": 2}], "weg_da": [{"s0": 12, "l": 1}, {"s0": 16, "l": 1}], "zweiter_mantel": [{"d": 10}, {"d": 14}], "suppe": [{"hp": 57, "as": 2, "raus": 2}, {"hp": 60, "as": 2, "raus": 2}], "haken_ruck": [{"s0": 22, "l": 1}, {"s0": 28, "l": 1}],
	"hand_ins_feuer": [{"hp": 47, "l": 3, "g": [2, 1, 3]}, {"hp": 49, "l": 3, "g": [2, 1, 3]}], "brandnarbe": [{"s0": 7}, {"s0": 12}], "noch_ein_scheit": [{"l": 3, "b": 1, "g": [1, 0, 3, 0, 0], "as": 2, "raus": 2}, {"l": 3, "b": 1, "g": [1, 0, 3, 0, 0, 0, 0], "as": 2, "raus": 2}],
	"zu_asche": [WEG, WEG], "kohlen_holen": [{"d": 5, "g": [1, 0, 3, 0], "as": 2}, {"d": 8, "g": [1, 0, 3, 0], "as": 2}],
}
func _init() -> void: puppen(); _karten(); _glut(); _meiler(); _rauch(); _schichten(); _feuer(); _relikte(); _schluss(); _traenke(); _geaeder(); _funde(); _stand(); _ketten(); fertig("jost")

func heiss(id: String, nr: int, g := 0) -> Dictionary:
	var k := Blatt.neu(id, nr); if g > 0: k["glut"] = g
	return k
## Leere Lage: nur Licht und Ziehstapel
func leer(o := {}) -> Kampf:
	var k := kampf(o.merged({"held": "jost"})); k.h.licht = 3; k.h.deckung = 0; k.hand = []; k.ablage = []; k.raus = []; k.zieh = []; for i in 12: k.zieh.append(Blatt.neu("ducken", 100 + i))
	return k
func voll(o := {}) -> Kampf:
	var k := leer(o); k.hand = [heiss("stochern", 201, 1), heiss("mantel_zu", 202), heiss("stochern", 203, 3)]; k.ablage = [heiss("stochern", 210), heiss("stochern", 211)]; k.meiler = [{"karte": heiss("stammholz", 212), "zuege": 2}]; k.h.rauch = 4; k.zaehl["verbrannt"] = 2
	var a := heiss("stochern", 220); a["asche"] = true; k.raus = [a]; return k
func antworte(k: Kampf) -> void: while not k.wahl.is_empty() and k.wahl[0].get("offen", false): if not k.loese_wahl(range(k.wahl[0].max)): ok(false, "Antwort auf " + k.wahl[0].was); return
func glut(k: Kampf) -> Array: return k.hand.map(func(c: Dictionary) -> int: return Glut.stufe(c))
func schaden(k: Kampf, i := 0) -> int: return 200 - k.gegner[i].leben
func miss(k: Kampf) -> Dictionary: return {"s0": schaden(k), "s1": schaden(k, 1), "d": k.h.deckung, "l": k.h.licht, "q": k.h.rauch, "m": k.meiler.size(), "g": glut(k), "as": k.ablage.size(), "raus": k.raus.size(), "hp": k.h.leben, "b": k.h.brand}

func _karten() -> void:
	gleich(ohne_l(Jost.KARTEN).size(), KARTEN.size(), "Zahl der Karten"); var je := {}
	for id: String in ohne_l(Jost.KARTEN):
		var d: Dictionary = Jost.KARTEN[id]; for a: String in d.ader: je[a + str(d.ader.size())] = je.get(a + str(d.ader.size()), 0) + 1
		if not KARTEN.has(id): ok(false, "Karte ohne Test: " + id); continue
		for p in 2:
			var k := voll(); ok(karte(k, id, p == 1), id + " laesst sich spielen"); antworte(k); var ist := miss(k); if id == "kohlenbrenner": gleich(ist.g.reduce(func(a: int, b: int) -> int: return a + b, 0), 5, "Kohlenbrenner macht eine Karte heisser"); ist.g = GRUND.g
			gleich(ist, GRUND.merged(KARTEN[id][p], true), id + ("+" if p else ""))
	gleich(je, {"glut1": 18, "meiler1": 18, "rauch1": 18, "glut2": 8, "meiler2": 8, "rauch2": 8}, "Karten je Ader")
	# weissgluehend gespielt
	var k := voll(); k.hand = [heiss("schuerhaken", 1, 3)]; k.spiele(0, 0); gleich([schaden(k), schaden(k, 1)], [14, 14], "Schuerhaken weissgluehend: 7 + 90 %, an alle")
	k = voll(); k.hand = [heiss("amboss", 1, 3)]; k.spiele(0, 0); gleich(schaden(k), 46, "Amboss weissgluehend zweimal 23"); k = voll(); k.hand = [heiss("feuerprobe", 1, 2)]; k.spiele(0, 0); gleich([schaden(k), k.h.licht], [29, 2], "Feuerprobe glueht")
	k = voll(); k.hand = [heiss("brandgeruch", 1, 2)]; k.spiele(0, 0); gleich([schaden(k), k.h.rauch], [12, 6], "Brandgeruch"); k = voll(); k.h.rauch = 8; karte(k, "was_ich_nicht_sehe"); gleich(schaden(k), 16, "Ab 8 Rauch doppelt")
	k = voll(); k.gegner[0].leben = 16; karte(k, "zu_asche"); gleich([k.lebt(0), k.h.rauch], [false, 8], "Zu Asche"); k = voll(); k.h.brand = 3; karte(k, "brandnarbe"); gleich(schaden(k), 16, "Brandnarbe mit drei Brandmalen")
	k = voll(); k.meiler = []; for id in ["umstossen", "aufbrechen", "luftloch", "meilerbrand"]: k.h.licht = 3; ok(karte(k, id), id + " ohne Meiler")
	gleich([schaden(k), k.meiler.size()], [0, 0], "Leerer Meiler tut nichts"); k = leer(); for id in ["anfachen", "zange", "abschrecken", "einschichten", "langer_brand", "verheizen", "meisterstueck", "feuerschlucker", "aus_der_asche"]: k.h.licht = 3; k.hand = []; ok(karte(k, id) and (k.wahl.is_empty()), id + " mit leerer Hand fragt nichts")
	k = voll(); k.meiler = [1, 2, 3].map(func(n: int) -> Dictionary: return {"karte": heiss("stochern", 300 + n), "zuege": 2}); karte(k, "einschichten"); gleich([k.wahl.size(), k.meiler.size()], [0, 3], "Voller Meiler nimmt nichts")

func _glut() -> void:
	var k := leer(); k.hand = [heiss("stochern", 1), heiss("heisses_eisen", 2), heiss("zweiter_mantel", 3), Blatt.neu("schutt", 4)]; gleich([1, 2, 3].map(func(g: int) -> int: return Blatt.werte(heiss("stochern", 1, g)).s), [8, 10, 12], "Je Stufe 30 Prozent, aufgerundet")
	k.beende_zug(); gleich([k.hand.size(), glut(k).slice(0, 4)], [7, [1, 2, 0, 1]], "Hand bleibt, 3 neue, alles wird heisser"); k.beende_zug(); gleich(glut(k).slice(0, 4), [2, 3, 0, 2], "zweiter Zug"); k.beende_zug()
	ok(not k.hand.any(func(c: Dictionary) -> bool: return c.nr == 2) and k.raus.any(func(c: Dictionary) -> bool: return c.nr == 2 and c.has("asche") and not c.has("glut")), "Heisses Eisen verbrennt"); k.beende_zug(); ok(not k.hand.any(func(c: Dictionary) -> bool: return c.nr in [1, 4]), "Stochern und Schutt sind verbrannt")
	k = leer(); k.hand = [heiss("stochern", 1, 3), heiss("stochern", 2, 3)]; k.h.rauch = 0; k.beende_zug([2]); gleich([k.hand.any(func(c: Dictionary) -> bool: return c.nr == 2 and c.glut == 3), k.hand.any(func(c: Dictionary) -> bool: return c.nr == 1), k.zaehl.verbrannt], [true, false, 1], "Brusttasche nimmt eine aus dem Feuer")
	k = leer(); k.hand = [heiss("stochern", 1, 3)]; karte(k, "zange"); antworte(k); k.beende_zug(); ok(k.hand.any(func(c: Dictionary) -> bool: return c.nr == 1 and c.glut == 3 and not c.has("halt")), "Zange haelt einen Zug"); k.beende_zug(); ok(not k.hand.any(func(c: Dictionary) -> bool: return c.nr == 1), "aber nur einen")
	k = leer(); k.hand = [heiss("stochern", 1, 2)]; k.spiele(0, 0); gleich([schaden(k), k.ablage[0].has("glut")], [10, false], "Gespielt ist sie wieder kalt")
	k = leer(); gleich([Blatt.kosten(heiss("weissglut", 1, 1)), Blatt.kosten(heiss("weissglut", 1, 3)), Blatt.kosten(heiss("stammholz", 1, 3)), Blatt.kosten(heiss("feuerprobe", 1, 3))], [1, 0, 3, 0], "Ohne Hauptwert macht Glut billiger")
	k = kampf({"held": "jost", "deck": range(12).map(func(i: int) -> Dictionary: return Blatt.neu("stochern", i))}); gleich(k.hand.size(), 5, "Fuenf Karten im ersten Zug"); k.beende_zug(); gleich(k.hand.size(), 8, "danach drei")
	k = kampf({"held": "jost", "deck": range(16).map(func(i: int) -> Dictionary: return Blatt.neu("stochern", i))}); for i in 3: k.beende_zug()
	ok(k.hand.size() <= Ader.HAND_MAX, "Hoechstens zehn Karten")

	# Asche: Ist nichts mehr zu ziehen, kommt alles Verbrannte kalt zurueck, aber nie im selben Zug
	k = leer(); k.zieh = []; k.hand = [heiss("stochern", 1, 3), Ader.SCHUTT.merged({"glut": 3})]; k.beende_zug(); gleich([k.hand.map(func(c: Dictionary) -> int: return c.nr), glut(k), k.raus.size()], [[1], [0], 1], "Asche kommt zurueck, Schutt nicht")
	k = leer(); k.zieh = []; k.hand = [heiss("stochern", 1, 3)]; karte(k, "verheizen", true); antworte(k); gleich(k.hand.size(), 0, "Nicht im selben Zug")
func _meiler() -> void:
	var k := leer(); k.hand = [heiss("stammholz", 1, 1)]; karte(k, "einschichten"); antworte(k); gleich([k.meiler[0].zuege, k.meiler[0].karte.has("glut")], [2, false], "Eingelegt wird kalt"); k.beende_zug(); gleich([k.meiler.size(), k.meiler[0].zuege], [1, 1], "noch ein Zug")
	k.beende_zug(); var i := k.hand.find_custom(func(c: Dictionary) -> bool: return c.nr == 1); gleich([k.meiler.size(), Glut.stufe(k.hand[i]), Blatt.kosten(k.hand[i])], [0, 3, 0], "Weissgluehend und kostenlos"); k.spiele(i, 0); gleich([schaden(k), k.h.licht, k.raus.size()], [46, 3, 1], "24 + 90 %, danach verbrannt"); gleich([k.h.rauch, k.raus[0].has("asche"), k.raus[0].has("frei")], [1, true, false], "gibt Rauch und wird Asche")
	k = leer(); k.hand = [heiss("stochern", 1)]; karte(k, "langer_brand"); antworte(k); for t in 3: k.beende_zug()
	i = k.hand.find_custom(func(c: Dictionary) -> bool: return c.nr == 1); ok(i >= 0, "Langer Brand braucht drei Zuege"); k.spiele(i, 0); gleich(schaden(k), 24, "und wirkt zweimal")
	k = leer(); k.meiler = [{"karte": heiss("stochern", 1), "zuege": 1}]; for n in 10: k.hand.append(heiss("zweiter_mantel", 20 + n))
	k.beende_zug(); gleich([k.meiler.size(), k.hand.size()], [1, 10], "Volle Hand: Der Meiler wartet"); k.hand.pop_back(); k.beende_zug(); gleich([k.meiler.size(), k.hand.size()], [0, 10], "dann kommt sie")
	k = leer(); k.meiler = [{"karte": heiss("kienholz", 1), "zuege": 1}]; k.beende_zug(); i = k.hand.find_custom(func(c: Dictionary) -> bool: return c.nr == 1); k.spiele(i, 0); gleich([k.meiler.size(), k.raus.size()], [0, 1], "Kienholz dreht sich nicht endlos")
	k = leer(); karte(k, "breiter_grund"); gleich(k.meiler_platz(), 4, "Breiter Grund")

func _rauch() -> void:
	var k := leer({"gegner": ["schlaeger", "puppe"]}); k.h.rauch = 4; gleich([k.drohender_schaden(), k.drohender_verlust()], [6, 6], "Rauch nimmt jedem Hieb 1"); k.beende_zug(); gleich([k.h.leben, k.h.rauch], [44, 2], "wie angezeigt, danach halb"); k.h.rauch = 30; k.beende_zug(); gleich(k.h.leben, 44, "nie unter null")
	k = leer(); k.h.rauch = 7; ok(not k.blind(), "7 Rauch"); k.h.rauch = 8; ok(k.blind(), "Ab 8 sieht man nichts"); k = leer({"gegner": ["schlaeger", "puppe"]}); k.hand = [heiss("stochern", 1, 3)]; gleich(k.drohender_verlust(), 9, "Was verbrennt, qualmt schon mit"); k.beende_zug(); gleich([k.h.leben, k.h.rauch], [41, 0], "ein Rauch vom Verbrannten")

func _schichten() -> void:
	var mit := func(id: String, hand: Array, o := {}) -> Kampf: var k := leer(o); karte(k, id); k.hand = hand; k.h.licht = 3; return k
	var k: Kampf = mit.call("durchgebrannt", [heiss("stochern", 1, 3)]); k.beende_zug(); gleich([schaden(k), schaden(k, 1)], [6, 6], "Durchgebrannt"); k = mit.call("asche_im_bart", [heiss("stochern", 1, 3)], {"gegner": ["schlaeger", "puppe"]}); k.beende_zug(); gleich(k.h.leben, 45, "Asche im Bart: 4 Deckung und 1 Rauch")
	k = mit.call("nicht_anfassen", [heiss("stochern", 1, 3), heiss("stochern", 2, 3), heiss("stochern", 3, 1)]); k.beende_zug(); gleich(schaden(k, 1), 6, "Nicht anfassen"); k = mit.call("geduld", []); k.beende_zug(); gleich(k.h.licht, 4, "Geduld"); k = mit.call("geduld", []); for n in 2: karte(k, "stochern")
	k.beende_zug(); gleich(k.h.licht, 3, "Keine Geduld mit drei Karten"); k = mit.call("zwei_feuer", [heiss("stochern", 1, 3), heiss("stochern", 2, 3)]); k.spiele(0, 0); gleich(schaden(k), 24, "Zwei Eisen"); k.spiele(0, 0); gleich(schaden(k), 36, "nur die erste je Zug")
	k = mit.call("grasnarbe", [], {"gegner": ["schlaeger", "puppe"]}); k.meiler = [{"karte": heiss("stochern", 1), "zuege": 2}, {"karte": heiss("stochern", 2), "zuege": 2}]; k.beende_zug(); gleich(k.h.leben, 44, "Grasnarbe"); k = mit.call("holzkohle", []); k.meiler = [{"karte": heiss("stochern", 1), "zuege": 1}]; k.beende_zug(); gleich(k.hand.size(), 5, "Gute Kohle")
	k = mit.call("koehlerhuette", []); k.beende_zug(); gleich(k.meiler.size(), 1, "Koehlerhuette"); k = mit.call("dicke_luft", []); k.beende_zug(); gleich(k.h.rauch, 2, "Dicke Luft"); k = mit.call("schwefel", []); k.h.rauch = 5; k.beende_zug(); gleich(schaden(k, 1), 5, "Schwefel")
	k = mit.call("glutnest", [heiss("mantel_zu", 5)]); k.meiler = [{"karte": heiss("stochern", 1), "zuege": 1}]; k.beende_zug(); gleich(glut(k).slice(0, 2), [2, 3], "Glutnest"); k = mit.call("funken_im_qualm", [heiss("mantel_zu", 5), heiss("stochern", 1, 3)]); k.beende_zug(); gleich(glut(k)[0], 3, "Funken im Qualm")
	k = mit.call("schwelbrand", []); k.meiler = [{"karte": heiss("stochern", 1), "zuege": 2}, {"karte": heiss("stochern", 2), "zuege": 2}]; k.beende_zug(); gleich(k.h.rauch, 1, "Schwelbrand, danach halb")

func _feuer() -> void:
	var k := leer(); k.hand = [heiss("stochern", 1), heiss("stochern", 2)]; k.h.licht = 0; ok(k.kann_feuer(0) and k.ins_feuer(0, 0), "Ins Feuer ohne Licht"); gleich([schaden(k), k.h.brand, k.h.max, k.geopfert, k.ablage.size() + k.raus.size()], [24, 1, 69, [1], 0], "Zweimal weissgluehend, dann weg"); ok(not k.kann_feuer(0) and not k.ins_feuer(0, 0), "Einmal je Kampf")
	k = leer(); k.hand = [Blatt.neu("schutt", 1), heiss("stochern", 100001)]; gleich([k.kann_feuer(0), k.kann_feuer(1), k.kann_feuer(2)], [false, false, false], "Schutt und Kopien nicht"); k = leer({"brand": 5}); k.hand = [heiss("stochern", 1)]; ok(not k.kann_feuer(0), "Fuenf Brandmale sind genug")
	k = kampf({"held": "marthe"}); k.hand = [heiss("hauen", 1)]; ok(not k.kann_feuer(0), "Marthe kann das nicht"); ok(not leer().kann_arm(), "Jost hat keinen Felsarm")
	k = kampf({"held": "jost", "brand": 3, "deck": range(12).map(func(i: int) -> Dictionary: return Blatt.neu("stochern", i))}); var g := glut(k); g.sort(); gleich(g, [0, 0, 2, 2, 2], "Drei Brandmale, drei gluehende Karten")
	var l := Lauf.neu(3, {}, {"aspekt": "koehler"}); gleich([l.held(), l.deck.size(), l.leben_max], ["jost", 10, Jost.LEBEN], "Jost im Abstieg")
	while l.phase != "kampf":
		if l.phase == "weg": l.gehe(l.moeglich()[0])
		else: l.phase = "weg"
	k = l.beginne_kampf(true); ok(k.held == "jost", "Der Kampf kennt ihn"); var ziel := k.hand.find_custom(func(c: Dictionary) -> bool: return Blatt.daten(c.id).ziel == "selbst"); var nr: int = k.hand[ziel].nr; ok(k.ins_feuer(ziel), "Ins Feuer im Abstieg"); antworte(k); k.ausgang = "sieg"; l.beende_kampf(k)
	gleich([l.deck.size(), l.deck.any(func(c: Dictionary) -> bool: return c.nr == nr), l.brand, l.leben_max], [9, false, 1, Jost.LEBEN - 3], "Aus dem Deck, ein Brandmal"); l.phase = "rast"; ok(l.kann_abschlagen(), "Fuellort"); l.schlage_ab(); gleich([l.brand, l.leben_max, l.deck.size()], [0, Jost.LEBEN, 9], "Brandmal weg, Karte bleibt weg")
	for s in 40: for c: String in l.pool(): ok(Blatt.held(c) in ["", "jost"], c + " findet Jost nicht")

## Leere Lage mit einem Relikt und einer Hand, danach Zugende
func _mit(o: Dictionary, hand: Array, meiler := []) -> Kampf:
	var k := leer(o); k.hand = hand; k.h.rauch = 0; k.meiler = meiler; return k
func w(nr: int, g := 3) -> Dictionary: return heiss("stochern", nr, g)
func m(nr: int, zuege := 2) -> Dictionary: return {"karte": heiss("stochern", nr), "zuege": zuege}
func _relikte() -> void:
	var r := func(id: String) -> Dictionary: return {"relikte": [id]}
	var deck := range(12).map(func(i: int) -> Dictionary: return Blatt.neu("mantel_zu", i))
	var k := _mit(r.call("topflappen"), []); k.beende_zug(); gleich(glut(k), [1, 0, 0], "Topflappen"); k = _mit(r.call("wetzstahl"), [w(1)]); k.spiele(0, 0); gleich(k.h.deckung, 4, "Wetzstahl"); k = _mit(r.call("schmiedehammer"), [w(1), heiss("mantel_zu", 2, 3)]); k.spiele(0, 0); k.spiele(0); gleich(schaden(k), 18, "Schmiedehammer")
	k = _mit(r.call("zunderschachtel"), [w(1)]); k.spiele(0, 0); gleich([schaden(k), schaden(k, 1)], [15, 3], "Zunderschachtel"); k = _mit(r.call("wachskerze"), [w(1), w(2), w(3)]); for n in 3: k.spiele(0, 0)
	gleich(k.h.licht, 1, "Schiefe Kerze"); k = _mit({"relikte": ["ofenkachel"], "gegner": ["schlaeger", "puppe"]}, [w(1, 1), w(2, 1), w(3, 1)]); gleich(k.drohender_verlust(), 5, "Ofenkachel droht richtig"); k.beende_zug(); gleich(k.h.leben, 45, "Ofenkachel")
	k = kampf({"held": "jost", "deck": deck, "relikte": ["kupferkessel"]}); gleich(glut(k), [1, 1, 1, 1, 1], "Kupferkessel"); k = kampf({"held": "jost", "deck": deck, "relikte": ["glutschale"]}); k.beende_zug(); k.beende_zug(); gleich(glut(k), [3, 3, 3, 3, 3, 2, 2, 2, 1, 1], "Glutschale im dritten Zug") if k.hand.size() == 10 else ok(k.hand.size() >= 8, "Glutschale")
	k = kampf({"held": "jost", "deck": deck, "relikte": ["spaten"]}); gleich([k.meiler.size(), k.hand.size()], [1, 5], "Spaten"); gleich(kampf({"held": "jost", "relikte": ["holzkiepe"]}).meiler_platz(), 4, "Holzkiepe"); k = _mit(r.call("moospolster"), [w(1)]); karte(k, "einschichten"); antworte(k); gleich(k.h.deckung, 8, "Moospolster")
	k = _mit(r.call("koehlerglocke"), [], [m(1, 1)]); k.beende_zug(); gleich(schaden(k, 1), 5, "Koehlerglocke"); k = _mit(r.call("kohlenkorb"), [], [m(1, 1)]); k.beende_zug(); gleich(k.h.deckung, 4, "Kohlenkorb"); k = _mit(r.call("kiefernzapfen"), [], [m(1, 1), m(2, 1), m(3, 1)]); k.beende_zug(); gleich(k.h.licht, 4, "Kiefernzapfen")
	k = _mit(r.call("windrad"), []); k.beende_zug(); k.meiler = [m(1, 2)]; k.beende_zug(); gleich(k.meiler.size(), 0, "Windrad im dritten Zug"); k = _mit({"relikte": ["strohballen"], "gegner": ["schlaeger", "puppe"]}, [], [m(1), m(2), m(3)]); k.beende_zug(); gleich(k.h.leben, 45, "Strohballen")
	gleich(kampf({"held": "jost", "relikte": ["raeucheraal"]}).h.rauch, 5, "Raeucheraal"); k = _mit({"relikte": ["nasser_lappen"], "gegner": ["schlaeger", "puppe"]}, []); k.h.rauch = 4; k.beende_zug(); gleich(k.h.leben, 48, "Nasser Lappen"); k = _mit(r.call("russkruste"), [w(1)]); karte(k, "verheizen"); antworte(k); gleich(k.h.rauch, 2, "Russkruste")
	k = _mit(r.call("kaminbesen"), []); k.h.rauch = 4; karte(k, "husten"); gleich(k.hand.size(), 2, "Kaminbesen"); k = _mit(r.call("schnupftabak"), []); k.h.rauch = 8; k.beende_zug(); gleich(k.h.licht, 4, "Schnupftabak"); k = _mit(r.call("fliegengitter"), []); k.h.rauch = 20; ok(not k.blind(), "Fliegengitter")
	k = _mit(r.call("aschekasten"), [w(1), w(2)]); k.beende_zug(); gleich(k.hand.size(), 4, "Aschekasten"); k = _mit(r.call("zunderschwamm"), [w(1)]); k.beende_zug(); gleich(schaden(k, 1), 4, "Zunderschwamm")
func _schluss() -> void:
	var s := func(id: String) -> Dictionary: return {"schluss": id}
	var k := _mit(s.call("glut"), [w(1)]); k.beende_zug(); ok(k.hand.any(func(c: Dictionary) -> bool: return c.nr == 1), "Ruhige Hand haelt"); k.beende_zug(); ok(not k.hand.any(func(c: Dictionary) -> bool: return c.nr == 1), "aber nur einen Zug")
	k = _mit(s.call("meiler"), [], [m(1, 1)]); k.beende_zug(); k.spiele(0, 0); gleich([k.ablage.size(), k.raus.size()], [1, 0], "Zwei Ernten: erst Ablage"); k.hand = [k.ablage.pop_back()]; k.h.licht = 3; k.spiele(0, 0); gleich([k.ablage.size(), k.raus.size()], [0, 1], "dann verbrannt")
	k = _mit(s.call("rauch"), []); k.h.rauch = 8; k.beende_zug(); gleich(k.h.rauch, 6, "Stehende Luft"); k = _mit(s.call("glut2"), []); k.beende_zug(); gleich(glut(k), [1, 1, 1], "Offenes Feuer"); k = _mit(s.call("meiler2"), [w(1)]); karte(k, "einschichten"); antworte(k); k.beende_zug(); gleich(k.meiler.size(), 0, "Schneller Brand")
	k = _mit(s.call("rauch2"), [w(1)]); karte(k, "nasses_laub"); k.beende_zug(); gleich(schaden(k, 1), 6, "Beissender Qualm")
	for h: String in Helden.D: for n in 30: var l := Lauf.neu(n, {}, {"aspekt": Helden.D[h].aspekte[0]}); for x: String in l._schlusswahl(): ok(Relikte.SCHLUSSSTEINE[x].ader in Helden.D[h].adern, "Schlussstein %s bei %s" % [x, h])
func _traenke() -> void:
	var t := func(id: String, hand: Array, meiler := []) -> Kampf: var k := _mit({"traenke": [id]}, hand, meiler); k.h.rauch = 4; ok(k.trinke(0, 0), id); antworte(k); return k
	gleich(glut(t.call("gluehwein", [w(1, 0), w(2, 2)])), [2, 3], "Gluehwein"); gleich(t.call("loeschwasser", [w(1), w(2, 1)]).h.deckung, 20, "Loeschwasser"); gleich(schaden(t.call("funkenwasser", [w(1), w(2, 1), w(3, 0)]), 1), 10, "Funkenwasser")
	var k: Kampf = t.call("birkenpech", [], [m(1), m(2)]); gleich([k.hand.size(), k.h.deckung], [2, 8], "Birkenpech"); gleich(t.call("terpentin", []).meiler.size(), 3, "Terpentin"); gleich(schaden(t.call("holzessig", [], [m(1)])), 21, "Holzessig"); gleich(t.call("raeucherschnaps", []).h.rauch, 12, "Raeucherschnaps"); gleich(schaden(t.call("hustensaft", []), 1), 20, "Hustensaft")
	k = _mit({"traenke": ["aschenlauge"]}, [w(1), w(2)]); k.beende_zug(); var n := k.hand.size(); k.trinke(0); antworte(k); gleich([k.hand.size(), Glut.stufe(k.hand[-1])], [n + 2, 3], "Aschenlauge")
func _geaeder() -> void:
	var deck := range(12).map(func(i: int) -> Dictionary: return Blatt.neu("mantel_zu", i)); var g := func(id: String, o := {}) -> Dictionary: return {"held": "jost", "quellen": [Geaeder.D[id]], "deck": deck}.merged(o, true)
	gleich(glut(kampf(g.call("glut_1"))), [2, 0, 0, 0, 0], "Warme Stube"); gleich(glut(kampf(g.call("glut_4b"))), [1, 1, 1, 1, 1], "Angeheizt"); gleich(kampf(g.call("glut_4a")).taschen(), 2, "Zweite Zange"); var k := kampf(g.call("glut_2a")); k.hand = [w(1)]; k.spiele(0, 0); gleich(k.h.deckung, 2, "Hitzeschild")
	k = kampf(g.call("glut_2b")); k.hand = [w(1)]; k.spiele(0, 0); gleich(schaden(k) + schaden(k, 1), 15, "Funkenschlag"); k = kampf(g.call("meiler_1")); karte(k, "einschichten"); antworte(k); gleich(k.h.deckung, 7, "Trockene Scheite"); k = kampf(g.call("meiler_2a")); k.meiler = [m(1, 1)]; k.beende_zug(); gleich(k.h.deckung, 3, "Guter Zug")
	k = kampf(g.call("meiler_2b")); k.meiler = [m(1, 1)]; k.beende_zug(); gleich(schaden(k) + schaden(k, 1), 4, "Fliegende Spaene"); gleich([kampf(g.call("meiler_4a")).meiler_platz(), kampf(g.call("meiler_4b")).meiler.size(), kampf(g.call("rauch_1")).h.rauch], [4, 1, 3], "Meiler und Kalter Rauch")
	k = kampf(g.call("rauch_2a", {"gegner": ["schlaeger"]})); k.hand = [w(1)]; k.beende_zug(); gleich(k.h.leben, 44, "Russschicht"); k = kampf(g.call("rauch_2b")); k.hand = [w(1)]; k.beende_zug(); gleich(schaden(k, 1), 2, "Brennholz"); k = kampf(g.call("rauch_4a")); karte(k, "nasses_laub"); gleich(k.h.rauch, 3, "Zaeher Qualm")
	k = kampf(g.call("rauch_4b")); k.hand = [w(1)]; k.beende_zug(); gleich([k.h.licht, k.hand.size()], [4, 4], "Alte Asche")
func _funde() -> void:
	for id: String in Funde.ERSATZ.jost: ok(Blatt.held(id) == "marthe" and Blatt.held(Funde.karte(id, "jost")) == "jost", "Fund fuer Jost: " + id)
	for id: String in Funde.D: for d: Dictionary in [Funde.D[id]] + ([Funde.D[id].spaeter] if Funde.D[id].has("spaeter") else []): for x: Dictionary in d.wahl: for t: Array in x.tun: if t[0] == "karte": ok(Blatt.held(Funde.karte(t[1], "jost")) in ["", "jost"], "Fund %s schenkt Jost %s" % [id, t[1]]); ok("„%s“" % Blatt.D[Funde.karte(t[1], "jost")].name in Funde.folge(x.folge, "jost"), "Fund %s nennt die Karte" % id)
## Kein Zug darf endlos sein, auch nicht mit Meiler, Asche und Licht im Ueberfluss
func _ketten() -> void:
	var gut := ["abwarten", "pfeife_stopfen", "verheizen", "aus_der_asche", "rauchfang", "noch_ein_scheit", "kohlen_holen", "einschichten", "aufbrechen", "umstossen", "holz_vor_huette", "meisterstueck", "ueberhitzt", "holzkohle", "nachlegen", "nachtwache", "meilerbrand", "heiss_einlegen", "kienholz", "horchen", "erinnern", "losglueck", "griff_tasche", "kienspan"]
	for id: String in gut: ok(Blatt.D.has(id), "Karte gibt es: " + id)
	var w := RandomNumberGenerator.new(); w.seed = 7; var hoch := 0; var b := Bot.new(); b.art = "zufall"
	for s in 1500:
		var deck := []; for i in w.randi_range(5, 8): deck.append(Blatt.neu(gut[w.randi_range(0, gut.size() - 1)], i, w.randf() < 0.5))
		var k := Kampf.beginne({"held": "jost", "leben": 70, "max": 72, "deck": deck, "relikte": ["schnuersenkel", "oelkanne", "herz_bergecho", "korkenzieher"], "schluss": ["glut", "meiler", "rauch"][s % 3], "gegner": ["puppe", "puppe"], "sohle": 1, "saat": s, "stumm": true}); b.w.seed = s; b.antworte(k)
		for zug in 3:
			var n := 0
			while n < 400 and k.ausgang == "":
				k.h.licht = 9; k.h.leben = 70; var o := []; for i in k.hand.size(): if k.kann(i): o.append(i)
				if o.is_empty(): break
				ok(k.spiele(o[w.randi_range(0, o.size() - 1)], 0 if k.lebt(0) else 1), "Karte laesst sich spielen"); b.antworte(k); n += 1
			hoch = maxi(hoch, n); if n >= 400: ok(false, "Endloser Zug mit " + str(deck.map(func(c: Dictionary) -> String: return c.id + ("+" if c.plus else "")))); return
			if k.ausgang != "": break
			k.h.leben = 70; k.beende_zug(); b.antworte(k)
	ok(hoch < 400, "Alle Zuege enden"); print("   laengster Zug: %d Karten" % hoch)
func _stand() -> void:
	var k := voll(); karte(k, "einschichten"); var z := Kampf.laden(k.sichern()); gleich([z.held, z.meiler, z.h.rauch, z.wahl.size(), glut(z)], ["jost", k.meiler, 4, 1, glut(k)], "Stand mitten in der Auswahl"); antworte(z); gleich(z.meiler.size(), 2, "geht nach dem Laden weiter")
	var a := voll(); var b := a.kopie(5); b.spiele(0, 0); b.beende_zug(); gleich([glut(a), a.meiler[0].zuege, a.h.rauch], [[1, 0, 3], 2, 4], "Kopie laesst das Vorbild in Ruhe")
