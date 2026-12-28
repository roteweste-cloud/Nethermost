extends Kampfpruefer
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
	"verdaemmen": [{"hs": 0, "st": [25, 22, 23], "s0": 21, "s1": 18}, {"hs": 0, "st": [34, 31, 32], "s0": 30, "s1": 27}], "kohlenstoss": [{"raus": 1, "l": 3}, {"raus": 1, "l": 3}], "bohrmehl": [{"raus": 1}, {"raus": 1, "l": 3}],
	"sprengloch": [{"s0": 81, "r0": 0, "hs": 0}, {"s0": 108, "r0": 0, "hs": 0}],
	"lampe": [{"l": 5, "raus": 1}, {"l": 6, "raus": 1}], "schichtwechsel": [{"hs": 0, "as": 5, "hk": 5}, {"hs": 0, "as": 5, "hk": 7}], "henkelmann": [{"hp": 57, "raus": 1}, {"hp": 60, "raus": 1}],
	"spaltkeil": [{"s0": 13, "r0": 14, "l": 1}, {"s0": 16, "r0": 16, "l": 1}], "horchen": [{"r0": 11, "hk": 1, "l": 3}, {"r0": 13, "hk": 1, "l": 3}], "feine_spalten": [{"s0": 7, "s1": 4, "r0": 11, "r1": 2}, {"s0": 9, "s1": 6, "r0": 12, "r1": 3}],
	"teilbruch": [{"s0": 25, "r0": 4}, {"s0": 35, "r0": 4}], "ausbreiten": [{"r0": 13, "r1": 13}, {"r0": 16, "r1": 16}], "nachbeben": [{"raus": 1}, {"raus": 1, "l": 3}], "ins_mark": [{"s0": 18, "l": 1}, {"s0": 27, "l": 1}],
	"schwerer_stempel": [{"st": [7, 4, 5, 16], "l": 1}, {"st": [7, 4, 5, 21], "l": 1}], "balkenwurf": [{"s0": 15}, {"s0": 19}], "umsetzen": [{"d": 6, "st": [7, 5], "hk": 1, "l": 3}, {"d": 10, "st": [7, 5], "hk": 1, "l": 3}],
	"flechtwerk": [{"st": [13, 10, 11]}, {"st": [16, 13, 14]}], "junge_triebe": [{"raus": 1}, {"raus": 1}], "ramme": [{"s0": 18, "l": 1}, {"s0": 21, "l": 1}], "bollwerk": [{"st": [14, 8, 10], "raus": 1, "l": 1}, {"st": [14, 8, 10], "raus": 1}],
	"kleine_flamme": [{"s0": 22, "hs": 2}, {"s0": 27, "hs": 2}], "kohlensack": [{"d": 10, "as": 3}, {"d": 13, "as": 3}], "schwarze_faust": [{"s0": 34, "l": 1}, {"s0": 43, "l": 1}], "tief_einatmen": [{"hs": 5, "as": 0, "hk": 1, "l": 3}, {"hs": 5, "as": 0, "hk": 2, "l": 3}],
	"russwolke": [{"hs": 4}, {"hs": 4}], "staubteufel": [{"raus": 1}, {"raus": 1}], "grubenbrand": [{"raus": 1, "l": 1}, {"raus": 1, "l": 1}],
	"felsanker": [{"st": [7, 4, 5, 9]}, {"st": [7, 4, 5, 9]}], "kerbschlag": [{"s0": 10, "r0": 15}, {"s0": 12, "r0": 18}], "russbalken": [{"st": [7, 4, 5, 18]}, {"st": [7, 4, 5, 23]}], "sprengkammer": [{"s0": 31, "s1": 28, "st": [4, 5], "hs": 0, "l": 1}, {"s0": 31, "s1": 28, "st": [4, 5], "hs": 0}],
	"glutader": [{"raus": 1}, {"raus": 1}], "zuendriss": [{"s0": 10, "r0": 18}, {"s0": 12, "r0": 21}], "felsfaust": [{"s0": 18, "l": 1}, {"s0": 23, "l": 1}], "roter_schal": [{"d": 9}, {"d": 13}], "drei_kurz": [{"s0": 38, "l": 1}, {"s0": 46, "l": 1}],
	# --- fuer alle ---
	"steinwurf": [{"s0": 7, "l": 3}, {"s0": 10, "l": 3}], "rundschlag": [{"s0": 10, "s1": 7}, {"s0": 13, "s1": 10}], "ausholen": [{"s0": 20, "l": 1}, {"s0": 26, "l": 1}], "schienbein": [{"s0": 8}, {"s0": 10}], "sand": [{"d": 5}, {"d": 7}], "wegducken": [{"d": 4, "l": 3}, {"d": 6, "l": 3}],
	"schulterpolster": [{"d": 15, "l": 1}, {"d": 20, "l": 1}], "wachsam": [{"d": 5}, {"d": 7}], "griff_tasche": [{"hk": 2}, {"hk": 3}], "vorarbeit": [{"d": 6}, {"d": 9}], "atempause": [{"d": 6}, {"d": 9}], "doppelhieb": [{"s0": 14}, {"s0": 18}], "ausnutzen": [{"s0": 10}, {"s0": 13}],
	"hinterhalt": [{"s0": 17}, {"s0": 21}], "brotzeit": [{"hp": 54, "hk": 1, "raus": 1}, {"hp": 56, "hk": 1, "raus": 1}], "knauf": [{"s0": 9, "hk": 1}, {"s0": 12, "hk": 1}], "kaltes_wasser": [{"d": 5, "raus": 1, "l": 3}, {"d": 9, "raus": 1, "l": 3}],
	"echo": [{}, {"l": 3}], "kalte_wut": [{"raus": 1}, {"raus": 1}], "anlauf": [{"l": 3}, {"l": 3}], "alles_geben": [{"s0": 36, "l": 0}, {"s0": 45, "l": 0}], "einigeln": [{"d": 24, "l": 0}, {"d": 33, "l": 0}], "schlussakkord": [{"s0": 8}, {"s0": 9}], "lehrgeld": [{"s0": 14, "raus": 1}, {"s0": 18, "raus": 1}],
	"aderlass": [{"hp": 47, "l": 4, "hk": 1}, {"hp": 47, "l": 4, "hk": 2}], "zwilling": [{"raus": 1}, {"raus": 1, "l": 3}], "losglueck": [{"raus": 1, "hk": 2}, {"raus": 1, "hk": 3}], "feinschliff": [{"raus": 1}, {"raus": 1, "l": 3}], "erinnern": [{}, {}], "kopfnuss": [{"s0": 12, "raus": 1, "l": 1}, {"s0": 18, "raus": 1, "l": 1}],
	"kettenhemd": [{"raus": 1}, {"raus": 1}], "ruecklage": [{"raus": 1}, {"raus": 1, "l": 3}], "gegenwehr": [{"raus": 1}, {"raus": 1}], "vorrat": [{"raus": 1, "l": 3}, {"raus": 1, "l": 3}], "festung": [{"raus": 1, "l": 1}, {"raus": 1, "l": 1}],
	"geistesgegenwart": [{"raus": 1, "l": 1}, {"raus": 1}], "tiefe_luft": [{"raus": 1, "l": 1}, {"raus": 1}], "grubenlicht": [{"raus": 1, "l": 0}, {"raus": 1, "l": 1}], "zorn": [{"raus": 1, "l": 1}, {"raus": 1, "l": 1}], "eine_karte": [{"s0": 37, "l": 0}, {"s0": 48, "l": 0}],
}
func _init() -> void:
	puppen(); _karten(); _schichten(); _relikte(); _schluss(); _grenzen(); _texte(); fertig("regeln")

func _karten() -> void:
	gleich([Marthe.KARTEN.size(), Fuer_alle.KARTEN.size()], [75, 40], "Zahl der Karten"); var alle: Dictionary = Marthe.KARTEN.merged(Fuer_alle.KARTEN)
	for id: String in alle:
		ok(KARTEN.has(id), "Karte ohne Test: " + id)
		for p in 2:
			var k := lage(); ok(karte(k, id, p == 1), id + " laesst sich spielen")
			gleich(mess(k), GRUND.merged(KARTEN[id][p], true), id + ("+" if p else ""))
	var k := lage(); k.gegner[0].risse = 15; karte(k, "bergschlag"); gleich([200 - k.gegner[0].leben, 200 - k.gegner[1].leben], [75, 75], "Bergschlag ab 15 Rissen")
	k = lage(); k.stuetzen.assign([5, 5]); karte(k, "gewoelbe"); gleich(k.h.deckung, 6, "Gewoelbe mit 2 Stuetzen")
	k = lage(); k.gegner[0].risse = 7; karte(k, "nachsetzen"); gleich(200 - k.gegner[0].leben, 10, "Nachsetzen unter 8 Rissen")
	k = lage(); k.stuetzen.clear(); karte(k, "verdaemmen"); gleich(k.stuetzen, [18], "Verdaemmen ohne Stuetze")
	k = lage(); k.zieh.append(Ader.STAUB); karte(k, "wetterzug"); gleich([Ader.staub_in(k.hand), k.hand.size()], [4, 6], "Wetterzug zieht fuer Staub nach")
	k = lage(); k.stuetzen.clear(); karte(k, "rauben"); gleich(k.gegner[0].leben, 200, "Rauben ohne Stuetze")
	k = lage({"relikte": ["diele"], "gegner": ["gasmann", "puppe"]}); k.gegner[0].leben = 5; karte(k, "einsturz"); gleich([k.stuetzen, k.h.leben], [[], 50], "Gegner platzt mitten im Einsturz")
	k = lage(); k.stuetzen.clear(); for id in ["balkenwurf", "umsetzen", "flechtwerk", "ramme", "sprengkammer", "bollwerk"]: k.h.licht = 3; ok(karte(k, id), id + " ohne Stuetze")
	gleich([k.stuetzen, 200 - k.gegner[0].leben], [[], 8], "ohne Stuetzen trifft nur der Balkenwurf")
	k = lage(); k.h.wucht = 2; karte(k, "felsfaust"); gleich(200 - k.gegner[0].leben, 24, "Felsfaust: 15 + 3 Risse + dreimal 2 Wucht")
	k = lage(); k.gegner[0].risse = 30; karte(k, "felsanker"); gleich(k.stuetzen, [7, 4, 5, 13], "Felsanker hoechstens 13")
	k = lage(); k.hand.clear(); karte(k, "kleine_flamme"); gleich(200 - k.gegner[0].leben, 10, "Kleine Flamme ohne Staub")
	k = lage(); karte(k, "steinwurf"); karte(k, "schlussakkord"); gleich(200 - k.gegner[0].leben, 7 + 11, "Schlussakkord als zweite Karte"); k = lage(); karte(k, "steinwurf"); karte(k, "hinterhalt"); gleich(200 - k.gegner[0].leben, 17, "Hinterhalt als zweite Karte")
	k = lage(); k.gegner[0].blendung = 1; karte(k, "ausnutzen"); gleich([k.h.licht, k.hand.size()], [3, 4], "Luecke genutzt"); k = lage({"gegner": ["schlaeger"]}); karte(k, "wachsam"); gleich(k.h.deckung, 10, "Ein Auge offen gegen Angreifer")
	k = lage(); k.gegner[0].leben = 5; karte(k, "lehrgeld"); gleich(k.h.beute, 15, "Lehrgeld"); k = lage(); k.h.leben = 2; karte(k, "aderlass"); gleich(k.h.leben, 1, "Aderlass toetet nie")
	k = lage(); karte(k, "hauen"); karte(k, "zwilling"); var kopie: Dictionary = k.hand[-1]; gleich([kopie.id, Blatt.kosten(kopie)], ["hauen", 0], "Zwilling"); ok(k.spiele(k.hand.size() - 1, 0) and k.h.licht == 1, "Zwilling kostet nichts")
	k = lage(); k.ablage = [Blatt.neu("hauen", 50), Blatt.neu("keil", 51), Ader.STAUB]; karte(k, "erinnern"); gleich([k.hand[-1].id, k.ablage.size()], ["keil", 3], "Sich erinnern ueberspringt Staub")
	k = lage(); k.hand.append(Blatt.neu("hauen", 60)); karte(k, "feinschliff"); ok(k.hand[-1].plus, "Feinschliff"); k = lage(); karte(k, "echo"); karte(k, "durchbruch"); gleich([200 - k.gegner[0].leben, k.h.echo], [45, 0], "Echo: Der zweite Bruch findet nichts mehr")
	k = lage(); karte(k, "echo"); karte(k, "hauen"); karte(k, "hauen"); gleich(200 - k.gegner[0].leben, 30, "Echo gilt einmal")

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
	k = lage(); karte(k, "nachbeben"); k.beende_zug(); gleich(200 - k.gegner[0].leben, 4, "Nachbeben: halbe Risse")
	k = lage(); karte(k, "junge_triebe"); k.beende_zug(); gleich(k.stuetzen, [5, 6, 3], "Junge Triebe, dann splittern")
	k = lage(); karte(k, "staubteufel"); k.beende_zug(); gleich(200 - k.gegner[1].leben, 9, "Staubteufel mit 3 Staub")
	k = lage(); karte(k, "grubenbrand"); k.h.licht = 3; karte(k, "auskehren"); gleich([200 - k.gegner[1].leben, Ader.staub_in(k.ablage)], [9, 3], "Grubenbrand")
	k = lage(); karte(k, "glutader"); karte(k, "auskehren"); gleich([k.gegner[0].risse, k.gegner[1].risse], [13, 4], "Glutader")
	k = lage(); karte(k, "kettenhemd"); k.beende_zug(); ok(k.ereignisse.any(func(x: Dictionary) -> bool: return x.art == "deckung" and x.n == 3), "Kettenhemd"); k = lage(); karte(k, "ruecklage"); k.beende_zug(); gleich(k.h.licht, 4, "Ruecklage"); k = lage(); karte(k, "ruecklage"); k.h.licht = 0; k.beende_zug(); gleich(k.h.licht, 3, "Ruecklage ohne Rest")
	k = lage({"gegner": ["schlaeger"]}); karte(k, "gegenwehr"); k.beende_zug(); gleich(200 - k.gegner[0].leben, 3, "Gegenwehr"); k = lage(); karte(k, "vorrat"); gleich(k.taschen(), 2, "Tiefe Taschen")
	k = lage(); karte(k, "festung"); k.h.deckung = 20; k.beende_zug(); gleich(k.h.deckung, 14, "Harnisch behaelt 14"); k = lage({"gegner": ["schlaeger"]}); k.stuetzen.clear(); karte(k, "geistesgegenwart"); k.beende_zug(); gleich([k.h.leben, k.h.geist], [49, 0], "Geistesgegenwart")
	k = lage(); karte(k, "tiefe_luft"); k.gespielt = 30; k.h.licht = 3; karte(k, "ducken"); gleich(k.h.leben, 50, "Tiefe Luft"); k.beende_zug(); gleich(k.hand.size(), 6, "Tiefe Luft zieht"); k = lage(); karte(k, "grubenlicht"); k.beende_zug(); gleich(k.h.licht, 4, "Ewiges Licht"); k = lage(); karte(k, "zorn"); k.beende_zug(); k.beende_zug(); gleich(k.h.wucht, 2, "Zorn")
	k = lage(); karte(k, "vorarbeit"); k.beende_zug(); gleich(k.h.licht, 4, "Vorarbeit"); k = lage(); karte(k, "atempause"); k.beende_zug(); gleich(k.hand.size(), 7, "Atempause"); k.beende_zug(); gleich([k.hand.size(), k.h.licht], [5, 3], "nur einen Zug lang")
	k = lage(); karte(k, "anlauf"); karte(k, "hauen", false, 1); gleich(200 - k.gegner[1].leben, 10, "Anlauf"); k.beende_zug(); gleich(k.h.wucht_zug, 0, "Anlauf vergeht"); k = lage(); k.hand.append(Blatt.neu("roter_schal", 77)); k.beende_zug(); ok(k.hand.any(func(c: Dictionary) -> bool: return c.nr == 77), "Roter Schal bleibt")

func _relikte() -> void:
	gleich([Relikte.D.size(), Relikte.HERZ.size(), Relikte.SCHLUSSSTEINE.size()], [72, 12, 6], "Zahl der Relikte"); var je := {}
	for r: String in Relikte.D: je[Relikte.D[r].ader] = je.get(Relikte.D[r].ader, 0) + 1; ok(Relikte.D[r].has("haken") or Relikte.D[r].has("mod") or Relikte.D[r].has("lauf"), r + " tut etwas")
	gleich([je.risse, je.stuetzen, je.staub, je[""]], [8, 8, 8, 48], "Relikte je Ader")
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
	k = lage({"schluss": "risse2"}); karte(k, "hauen"); karte(k, "hauen"); gleich(k.gegner[0].risse, 13, "Feines Gehoer nur beim ersten Angriff"); k = lage({"schluss": "stuetzen2", "gegner": ["schlaeger"]}); k.beende_zug(); gleich(200 - k.gegner[0].leben, 10, "Lebendes Holz")
	k = lage({"schluss": "staub2"}); k.zieh.append(Ader.STAUB); k.ziehe(1); gleich(k.hand.size(), 5, "Tiefer Atem")
	var pr := {"harter_berg": func(x: Kampf) -> bool: return x.gegner[0].deckung == 8, "wilder_berg": func(x: Kampf) -> bool: return x.gegner[1].wucht == 1, "matte_wetter": func(x: Kampf) -> bool: return x.m("duenne_luft") == 8, "unruhiger_berg": func(x: Kampf) -> bool: return x.m("unruhe") == 7,
		"loser_schutt": func(x: Kampf) -> bool: return (x.hand + x.zieh).count(Ader.SCHUTT) == 2, "giftige_wetter": func(x: Kampf) -> bool: x.beende_zug(); return x.h.leben == 47 and x.h.zehrung == 2, "kalte_sohle": func(x: Kampf) -> bool: return x.h.frost == 0, "rostige_nieten": func(x: Kampf) -> bool: x.decke(10); return x.h.deckung == 5 and x.h.rost == 1,
		"enge_taschen": func(x: Kampf) -> bool: return x.taschen() == 0, "schwere_brocken": func(x: Kampf) -> bool: return x.m("brocken_leben") == 25}
	for v: String in Tiefe.VERWERFUNGEN: ok(pr[v].call(kampf({"verwerfungen": [v]})) if pr.has(v) else Tiefe.VERWERFUNGEN[v].has("lauf"), "Verwerfung " + v)
	gleich(kampf({"verwerfungen": ["schwere_brocken"], "art": "brocken"}).gegner[0].leben, 250, "Schwere Brocken")

func _grenzen() -> void:
	var k := lage(); k.gespielt = 14; k.hand = []; karte(k, "ducken"); gleich(k.h.leben, 49, "Duenne Luft ab der 15. Karte"); k = lage(); k.gespielt = 13; karte(k, "ducken"); gleich(k.h.leben, 50, "14. Karte frei")
	k = lage(); k.zug = 11; gleich(k.unruhe(), 1.0, "Zug 11 ruhig"); k.zug = 12; gleich(k.unruhe(), 1.25, "Zug 12 unruhig"); k.zug = 14; gleich(snappedf(k.unruhe(), 0.001), 1.953, "Zug 14")
	k = lage(); k.h.muerbe = 1; k.stuetzen.clear(); k.getroffen(0, 10); k.getroffen(0, 10); gleich(k.h.leben, 25, "Muerbe gilt einmal"); k = lage(); k.h.blendung = 1; karte(k, "hauen"); gleich(200 - k.gegner[0].leben, 5, "Blendung halbiert")
	k = lage(); k.h.leben = 3; k.stuetzen.clear(); k.getroffen(0, 9); gleich([k.h.leben, k.ausgang, karte(k, "hauen")], [0, "tod", false], "Tod beendet den Kampf")
	k = lage(); for g: Dictionary in k.gegner: g.leben = 5
	karte(k, "schlagwetter"); gleich([k.ausgang, k.lebende().size()], ["sieg", 0], "Sieg"); k = lage(); k.h.licht = 0; gleich(karte(k, "hauen"), false, "Ohne Licht nichts"); gleich(k.spiele(0), false, "Staub ist nicht spielbar")
	k = lage(); k.gegner[0].leben = 0; gleich(karte(k, "hauen"), false, "Tote sind kein Ziel"); k = lage(); for i in 9: k.ziehe(1)
	gleich(k.hand.size(), 10, "Handlimit"); k = lage(); k.hand.append(Blatt.neu("hauen", 5)); k.beende_zug([5]); gleich(k.hand.size(), 6, "Brusttasche"); k = lage(); k.h.klamm = 2; k.h.dunkel = 1; k.beende_zug(); gleich([k.hand.size(), k.h.licht], [3, 2], "Klamm und Dunkel")
	gleich([snappedf(Tiefe.leben(10), 0.1), snappedf(Tiefe.schaden(10), 0.1)], [23.2, 7.2], "Sohle 10")

func _texte() -> void:
	var alle: Dictionary = Marthe.KARTEN.merged(Fuer_alle.KARTEN)
	for id: String in alle:
		for p in [false, true]: var t := Blatt.text(Blatt.neu(id, 0, p)); ok(not "{" in t and t.length() > 5, "Text " + id); ok(t.length() < 125, "Text zu lang: " + id)
		var d: Dictionary = alle[id]; ok(d.art in ["angriff", "handgriff", "schicht"] and d.ziel in ["einer", "alle", "selbst"], id + " Art und Ziel"); ok(not d.plus.is_empty(), id + " laesst sich schaerfen")
