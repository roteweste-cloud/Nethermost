extends Kampfpruefer
## Hedwig: jede Karte mit Sollwerten von Hand aus den Kartentexten, dazu Punktlandung, Peilung, Festpunkte und Der Berg irrt sich.

## Ausgangslage: Soll 14, davon 2 gelegt. Gegner 0 hat 2 Festpunkte (jeder Treffer noch einmal zu 40 %). Oben auf dem Ziehstapel liegen Satte Sechs und
## Abstand offen, darunter 12 Lotschlag. Hand: Lotschlag, Abstand. Ablage: 2 Lotschlag. 3 Punktlandungen bisher. Das naechste Soll ist 11, 50 von 72 Leben.
## Sollwerte: s0/s1 Schaden, d Deckung, l was bis zum Soll fehlt, so Soll, f0/f1 Festpunkte, o offene Karten, n Hand, z Ziehstapel, as Ablage, raus, hp, ab Abweichung, si sichere Landungen
const GRUND := {"s0": 0, "s1": 0, "d": 0, "l": 12, "so": 14, "f0": 2, "f1": 0, "o": 2, "n": 2, "z": 14, "as": 3, "raus": 0, "hp": 50, "ab": 0, "si": 0}
const WEG := {"as": 2, "raus": 1}      # Schicht oder verbraucht
const ZIEHT := {"n": 3, "z": 13, "o": 1}
const KARTEN := {
	"lotschlag": [{"s0": 7, "l": 8}, {"s0": 11, "l": 8}], "abstand": [{"d": 4, "l": 9}, {"d": 6, "l": 9}], "nachrechnen": [{"n": 3, "z": 13, "l": 10}, {"n": 3, "z": 13, "o": 4, "l": 10}],
	"krumme_sieben": [{"s0": 14, "l": 5}, {"s0": 20, "l": 5}], "passstueck": [{"d": 8, "l": 8}, {"d": 10, "l": 7}], "eins_dazu": [{"s0": 4, "l": 11}, {"s0": 7, "l": 11}], "zwei_finger": [{"d": 4, "l": 10}, {"d": 6, "l": 10}], "massband": [{"s0": 7, "l": 9}, {"s0": 10, "l": 9}],
	"satte_sechs": [{"s0": 15, "l": 6}, {"s0": 21, "l": 6}], "achtkant": [{"d": 14, "l": 4}, {"d": 19, "l": 4}], "nachmessen": [{"d": 3, "so": 16}, {"d": 5, "so": 16}], "abrunden": [{"d": 4, "l": 11, "so": 13}, {"d": 7, "l": 11, "so": 13}], "aufrunden": [{"l": 15, "so": 17}, {"l": 17, "so": 19}],
	"gegenprobe": [{"s0": 8, "l": 8}, {"s0": 13, "l": 8}], "rest_verwerten": [{"l": 9, "as": 2, "raus": 1}, {"l": 9, "as": 2, "raus": 1}], "runde_sache": [{"l": 8, "as": 2, "raus": 1}, {"l": 8, "as": 2, "raus": 1}], "lotrecht": [{"l": 7, "as": 2, "raus": 1}, {"l": 7, "as": 2, "raus": 1}],
	"quersumme": [{"s0": 10, "l": 7}, {"s0": 15, "l": 7}], "goldener_schnitt": [{"l": 4, "as": 2, "raus": 1}, {"l": 6, "as": 2, "raus": 1}], "feinmass": [{"l": 7, "as": 2, "raus": 1}, {"l": 9, "as": 2, "raus": 1}], "schlussrechnung": [{"s0": 24, "s1": 17, "l": 3}, {"s0": 32, "s1": 23, "l": 3}],
	"kimme_korn": [{"s0": 8, "l": 8}, {"s0": 13, "l": 8}], "augenmass": [{"d": 5, "l": 9, "o": 3}, {"d": 7, "l": 9, "o": 4}], "feldstecher": [{"d": 1, "l": 11, "o": 5}, {"d": 3, "l": 11, "o": 6}], "abgreifen": [{"l": 9, "n": 4, "z": 12, "o": 0}, {"l": 9, "n": 5, "z": 11, "o": 0}],
	"vorausberechnet": [{"s0": 17, "l": 7}, {"s0": 27, "l": 7}], "lot_haengt": [{"d": 11, "l": 8}, {"d": 14, "l": 8}], "vormerken": [{"d": 1, "l": 10, "n": 3, "z": 13, "o": 1}, {"d": 4, "l": 10, "n": 3, "z": 13, "o": 1}], "kreuzblick": [{"s0": 21, "l": 7}, {"s0": 24, "l": 7}],
	"nummer_sicher": [{"d": 7, "l": 8, "n": 3, "z": 13, "o": 1}, {"d": 10, "l": 8, "n": 3, "z": 13, "o": 1}], "vorgriff": [{"l": 8, "n": 3, "z": 13, "o": 1}, {"l": 9, "n": 3, "z": 13, "o": 1}], "wiedervorlage": [{"d": 5, "l": 10, "n": 1, "z": 15, "o": 3}, {"d": 8, "l": 10, "n": 1, "z": 15, "o": 3}],
	"nachtpeilung": [{"d": 4, "l": 9, "as": 2, "z": 15, "o": 3}, {"d": 4, "l": 9, "as": 1, "z": 16, "o": 4}], "fluchtlinie": [{"s0": 11, "s1": 8, "l": 6}, {"s0": 15, "s1": 11, "l": 6}], "karte_lesen": [{"l": 9, "as": 2, "raus": 1}, {"l": 9, "as": 2, "raus": 1}], "klare_sicht": [{"l": 8, "as": 2, "raus": 1}, {"l": 8, "as": 2, "raus": 1}],
	"ich_weiss": [{"l": 6, "as": 2, "raus": 1}, {"l": 8, "as": 2, "raus": 1}], "plan_des_berges": [{"l": 7, "as": 2, "raus": 1, "n": 4, "z": 12, "o": 1}, {"l": 7, "as": 2, "raus": 1, "n": 5, "z": 11, "o": 1}], "dreimal_gemessen": [{"s0": 33, "l": 5}, {"s0": 42, "l": 5}],
	"pflock": [{"s0": 6, "l": 9, "f0": 3}, {"s0": 10, "l": 9, "f0": 3}], "abstecken": [{"d": 3, "l": 8, "f0": 3, "f1": 1}, {"d": 6, "l": 8, "f0": 3, "f1": 1}], "zwei_naegel": [{"l": 9, "f0": 4}, {"l": 9, "f0": 5}], "hier_nach_dort": [{"s0": 14, "l": 7}, {"s0": 18, "l": 7}], "schnurschlag": [{"s0": 8, "l": 8}, {"s0": 14, "l": 8}],
	"toter_winkel": [{"d": 7, "l": 8}, {"d": 10, "l": 8}], "ankerpunkt": [{"d": 4, "l": 9, "f0": 3}, {"d": 7, "l": 9, "f0": 3}], "geblendet": [{"l": 8, "f0": 3}, {"l": 8, "f0": 3}], "dreiecksnetz": [{"s0": 6, "l": 7}, {"s0": 8, "l": 7}], "umstecken": [{"d": 3, "l": 10}, {"d": 7, "l": 10}], "nachziehen": [{"l": 8, "f0": 4}, {"l": 10, "f0": 4}],
	"rueckblick": [{"s0": 14, "l": 7}, {"s0": 18, "l": 7}], "eckpunkt": [{"s0": 13, "l": 6, "f0": 4}, {"s0": 20, "l": 6, "f0": 4}], "stehende_messung": [{"l": 8, "as": 2, "raus": 1}, {"l": 10, "as": 2, "raus": 1}], "kettenglieder": [{"l": 8, "as": 2, "raus": 1}, {"l": 8, "as": 2, "raus": 1}], "alles_haengt": [{"l": 5, "as": 2, "raus": 1}, {"l": 5, "as": 2, "raus": 1}],
	"schlusspunkt": [{"s0": 12, "s1": 12, "l": 6, "f0": 0}, {"s0": 16, "s1": 16, "l": 6, "f0": 0}], "sechster_punkt": [{"l": 7, "f0": 3, "f1": 1, "as": 2, "raus": 1}, {"l": 7, "f0": 4, "f1": 2, "as": 2, "raus": 1}],
	"kopfrechnen": [{"l": 10, "o": 3}, {"l": 10, "o": 5}], "vorschuss": [{"d": 2, "l": 15, "so": 20, "n": 3, "z": 13, "o": 1}, {"d": 5, "l": 15, "so": 20, "n": 3, "z": 13, "o": 1}], "punktgenau": [{"l": 8, "as": 2, "raus": 1}, {"l": 10, "as": 2, "raus": 1}], "genau_hingesehen": [{"s0": 11, "l": 7}, {"s0": 17, "l": 7}],
	"treffpunkt": [{"s0": 11, "l": 7}, {"s0": 15, "l": 7}], "winkelmass": [{"d": 4, "l": 11, "so": 16}, {"d": 7, "l": 11, "so": 16}], "grenzstein": [{"l": 6, "as": 2, "raus": 1}, {"l": 8, "as": 2, "raus": 1}], "abrechnung": [{"s0": 12, "l": 4}, {"s0": 17, "l": 4}],
	"visier": [{"s0": 10, "l": 8, "f0": 3}, {"s0": 13, "l": 8, "f0": 4}], "vorhergesehen": [{"l": 8, "as": 2, "raus": 1}, {"l": 10, "as": 2, "raus": 1}], "sichtlinie": [{"d": 3, "l": 9, "f0": 3}, {"d": 5, "l": 9, "f0": 3, "o": 4}], "durchblick": [{"s0": 10, "l": 6}, {"s0": 14, "l": 6}],
	"volle_neun": [{"s0": 27, "l": 3}, {"s0": 35, "l": 3}], "stahllineal": [{"s0": 10, "l": 7}, {"s0": 14, "l": 7}], "klapptisch": [{"d": 9, "l": 7}, {"d": 12, "l": 7}], "radieren": [{"l": 11, "raus": 1, "z": 13, "o": 1}, {"l": 11, "raus": 1, "n": 3, "z": 12, "o": 0}],
	"vorgezogen": [{"l": 9, "so": 11}, {"l": 9, "so": 11, "n": 3, "z": 13, "o": 1}], "kalter_tee": [{"l": 8, "hp": 56, "as": 2, "raus": 1}, {"l": 8, "hp": 59, "as": 2, "raus": 1}], "rechthaberei": [{"l": 7, "as": 2, "raus": 1}, {"l": 7, "as": 2, "raus": 1}],
	"schiefes_lot": [{"s0": 10, "l": 8}, {"s0": 13, "l": 8}], "haengt_schief": [{"d": 5, "l": 9}, {"d": 6, "l": 9}], "berg_luegt": [{"l": 20, "so": 22, "n": 4, "z": 12, "o": 0, "ab": 1, "as": 2, "raus": 1}, {"l": 24, "so": 26, "n": 4, "z": 12, "o": 0, "ab": 1, "as": 2, "raus": 1}], "libelle": [{"d": 4, "l": 9, "si": 1}, {"d": 7, "l": 9, "si": 1}],
}
func _init() -> void: puppen(); _karten(); _landung(); _peilung(); _festpunkte(); _schichten(); _irrtum(); _licht(); _relikte(); _schluss(); _traenke(); _geaeder(); _stand(); _ketten(); fertig("hedwig")

func c(id: String, nr := 1, plus := false) -> Dictionary: return Blatt.neu(id, nr, plus)
## Leere Lage: nur Soll und Ziehstapel
func leer(rest := 12, o := {}) -> Kampf:
	var k := kampf(o.merged({"held": "hedwig"})); k.wahl = []; k.zug_offen = false; k.h.soll = 14; k.h.licht = rest; k.h.deckung = 0; k.hand = []; k.ablage = []; k.raus = []; k.h.offene = 0; k.zieh = []; for i in 12: k.zieh.append(c("lotschlag", 100 + i))
	return k
func voll(o := {}) -> Kampf:
	var k := leer(12, o); k.zieh.append_array([c("abstand", 120), c("satte_sechs", 121)]); k.h.offene = 2; k.hand = [c("lotschlag", 201), c("abstand", 202)]; k.ablage = [c("lotschlag", 210), c("lotschlag", 211)]; k.gegner[0].fest = 2; k.h.landungen = 3; k.h.soll_dann = 11; return k
func antworte(k: Kampf) -> void: while not k.wahl.is_empty() and k.wahl[0].get("offen", false): if not k.loese_wahl(range(k.wahl[0].max)): ok(false, "Antwort auf " + k.wahl[0].was); return
func schaden(k: Kampf, i := 0) -> int: return 200 - k.gegner[i].leben
func miss(k: Kampf) -> Dictionary: return {"s0": schaden(k), "s1": schaden(k, 1), "d": k.h.deckung, "l": k.h.licht, "so": k.h.soll, "f0": k.gegner[0].fest, "f1": k.gegner[1].fest, "o": k.h.offene, "n": k.hand.size(), "z": k.zieh.size(), "as": k.ablage.size(), "raus": k.raus.size(), "hp": k.h.leben, "ab": k.h.abweichung, "si": k.h.sicher}
## Eine Karte als Punktlandung
func lande(id: String, o := {}, plus := false) -> Kampf: var k := leer(Blatt.kosten(c(id, 1, plus)), o); k.hand = [c(id, 1, plus)]; ok(k.spiele(0, 0), id + " landet"); return k

func _karten() -> void:
	gleich(ohne_l(Hedwig.KARTEN).size(), KARTEN.size(), "Zahl der Karten"); var je := {}
	for id: String in ohne_l(Hedwig.KARTEN):
		var d: Dictionary = Hedwig.KARTEN[id]; for a: String in d.ader: je[a + str(d.ader.size())] = je.get(a + str(d.ader.size()), 0) + 1
		if not KARTEN.has(id): ok(false, "Karte ohne Test: " + id); continue
		for p in 2:
			var k := voll(); ok(karte(k, id, p == 1), id + " laesst sich spielen"); antworte(k); gleich(miss(k), GRUND.merged(KARTEN[id][p], true), id + ("+" if p else ""))
	gleich(je, {"mass1": 18, "peilung1": 18, "festpunkt1": 18, "mass2": 8, "peilung2": 8, "festpunkt2": 8}, "Karten je Ader")

func _landung() -> void:
	var k := lande("lotschlag"); gleich([schaden(k), k.h.licht, k.h.landungen, k.zaehl.landungen], [10, 0, 1, 1], "Punktlandung wirkt zweimal")
	k = leer(5); k.hand = [c("lotschlag")]; k.spiele(0, 0); gleich([schaden(k), k.h.landungen], [5, 0], "Eins daneben ist keine")
	k = lande("krumme_sieben"); gleich([schaden(k), schaden(k, 1)], [20, 20], "Krumme Sieben landet auf allen"); k = lande("massband"); gleich([schaden(k), k.hand.size()], [10, 2], "Massband zieht zweimal")
	k = lande("gegenprobe"); gleich([schaden(k), k.h.licht, k.h.soll], [12, 6, 20], "Gegenprobe schafft neues Mass"); k = lande("nachmessen"); gleich([k.h.deckung, k.h.licht], [6, 4], "Nachmessen als Landung")
	k = leer(3); k.hand = [c("passstueck")]; k.spiele(0); gleich([k.h.deckung, k.h.licht], [12, 0], "Passstueck nimmt den Rest und landet"); k = leer(0); k.hand = [c("passstueck"), c("abrunden", 2)]; gleich([k.kann(0), k.kann(1)], [false, true], "Ohne Rest geht nur, was nichts zaehlt")
	k.spiele(1); gleich([k.h.deckung, k.h.landungen, k.h.soll], [4, 0, 14], "Umsonst landet nie, und unter Null geht das Soll nicht"); k = lande("kopfrechnen"); antworte(k); gleich([k.hand.size(), k.h.offene], [2, 6], "Kopfrechnen: zweimal gepeilt ist einmal weiter")
	k = lande("treffpunkt"); gleich([k.gegner[0].fest, k.gegner[1].fest, schaden(k), schaden(k, 1)], [2, 2, 8 + 2 + 8 + 3, 2 + 3], "Treffpunkt: 8 (+2, +2), 8 (+3, +3)")
	k = lande("genau_hingesehen"); gleich([schaden(k), k.hand.size(), k.kosten(k.hand[0]), k.kosten(k.hand[1])], [16, 2, 0, 0], "Genau hingesehen verschenkt zwei"); k.spiele(0, 0); ok(not k.ablage[-1].has("geschenkt"), "gespielt kostet sie wieder"); k.beende_zug(); ok(k.ablage.all(func(q: Dictionary) -> bool: return not q.has("geschenkt")), "Geschenkt gilt nur in diesem Zug")
	k = leer(9); k.hand = [c("libelle"), c("lotschlag", 2), c("abstand", 3)]; k.spiele(0); k.spiele(0, 0); gleich([schaden(k), k.h.licht, k.h.sicher], [10, 2, 0], "Libelle: die naechste landet, der Rest bleibt")
	k = leer(4); k.gegner[0].leben = 5; k.hand = [c("lotschlag")]; k.spiele(0, 0); gleich([k.gegner[0].leben, schaden(k, 1)], [0, 5], "Das zweite Mal trifft den naechsten"); k = lande("alles_haengt"); gleich(k.schichten.alles_haengt, 20, "Schicht als Landung doppelt")
	k = leer(8); k.hand = [c("alles_geben")]; k.spiele(0, 0); gleich([schaden(k), k.h.licht, k.h.landungen], [18, 0, 0], "Alles geben: je 4 Mass einmal, keine Landung"); ok(leer(4).wuerde_landen(4) and not leer(5).wuerde_landen(4), "Vorhersage der Landung")
	for s in 40: k = Kampf.beginne({"held": "hedwig", "leben": 60, "max": 60, "deck": [], "gegner": ["puppe"], "sohle": 1, "saat": s}); ok(k.h.soll >= 10 and k.h.soll <= 14 and k.h.licht == k.h.soll and k.h.soll_dann >= 10 and k.h.soll_dann <= 14, "Soll zwischen 10 und 14"); var dann := k.naechstes_soll(); k.beende_zug(); gleich([k.h.soll, k.h.licht], [dann, dann], "Das angesagte Soll kommt")

func _peilung() -> void:
	var k := voll(); karte(k, "augenmass"); gleich([k.wahl[0].was, k.wahl[0].min, k.wahl[0].max, k.wahl[0].karten.map(func(q: Dictionary) -> String: return q.id)], ["peilung", 0, 3, ["satte_sechs", "abstand", "lotschlag"]], "Peilung zeigt die obersten")
	ok(k.loese_wahl([1, 2]), "Reihenfolge waehlen"); gleich([k.zieh[-1].id, k.zieh[-2].id, k.zieh[-3].id, k.zieh.size(), k.h.offene], ["abstand", "lotschlag", "satte_sechs", 14, 3], "Zuerst Gewaehltes liegt oben, der Rest darunter"); gleich(k.obere_zahl(), 3, "Zahl der obersten")
	var x := k.kopie(3); gleich([x.h.offene, x.zieh[-1].id], [3, "abstand"], "Kopie kennt, was offen liegt"); x = k.probe(0, 0); gleich(x.zieh[-1].id, "abstand", "Vorschau zeigt nur Offenes"); x.ziehe(3); gleich([x.h.offene, x.zieh[-1].id], [0, "verdeckt"], "Darunter ist nichts bekannt")
	k = leer(); k.zieh = [c("lotschlag", 5)]; k.h.offene = 1; k.ablage = [c("abstand", 6), c("abstand", 7)]; k.ziehe(2); gleich([k.hand.size(), k.h.offene], [2, 0], "Gemischtes ist verdeckt"); k = voll(); k.hand = [c("vorschuss")]; k.h.offene = 0; k.spiele(0); gleich([k.hand.size(), k.h.soll], [0, 14], "Vorschuss ohne offene Karte")
	k = voll(); k.hand = [c("ich_weiss"), c("lotschlag", 2)]; k.h.licht = 13; k.spiele(0); ok(k.kann_oben() and k.spiele_oben(0), "Vom Stapel gespielt"); gleich([schaden(k), k.h.licht, k.zieh.size(), k.h.offene, k.offen(), k.hand.size()], [15, 1, 13, 1, 1, 1], "Ich weiss, was kommt"); ok(not k.kann_oben(), "Zu grosse Zahl geht nicht")

func _festpunkte() -> void:
	var k := leer(); k.gegner[0].fest = 5; k.gegner[1].fest = 2; k.treffe(0, 10); gleich([schaden(k), schaden(k, 1)], [20, 4], "Treffer hallt auf allen Markierten nach"); k.treffe(1, 10); gleich([schaden(k), schaden(k, 1)], [30, 18], "auch vom schwaecher Markierten")
	k.schade(0, 10); gleich([schaden(k), schaden(k, 1)], [40, 18], "Nur Treffer von Karten hallen nach"); k.festpunkt(1, 9); gleich(k.gegner[1].fest, 5, "Hoechstens fuenf"); k = leer(); k.treffe(0, 10); gleich([schaden(k), schaden(k, 1)], [10, 0], "Ohne Festpunkt kein Nachhall")
	k = leer(); k.gegner[0].fest = 1; k.gegner[1].fest = 1; k.gegner[0].leben = 4; k.treffe(0, 10); gleich(schaden(k, 1), 2, "Auch der letzte Treffer hallt nach"); k = leer(); k.gegner[1].fest = 3; k.hand = [c("umstecken")]; k.spiele(0, 0); gleich(k.gegner[0].fest, 3, "Umstecken")

func _schichten() -> void:
	var mit := func(id: String, hand: Array, rest := 12) -> Kampf: var k := leer(); karte(k, id); k.hand = hand; k.h.licht = rest; return k
	var lot := [c("lotschlag", 1), c("lotschlag", 2)]
	var k: Kampf = mit.call("rest_verwerten", []); k.h.licht = 3; k._zugende(); gleich(k.h.deckung, 6, "Reste verwerten"); k = mit.call("runde_sache", lot.duplicate(), 4); k.spiele(0, 0); gleich(k.h.deckung, 4, "Runde Sache"); k = mit.call("lotrecht", lot.duplicate(), 4); k.spiele(0, 0); gleich([schaden(k), schaden(k, 1)], [15, 5], "Lotrecht")
	k = mit.call("goldener_schnitt", lot.duplicate(), 4); k.spiele(0, 0); gleich(schaden(k), 15, "Goldener Schnitt"); k = mit.call("feinmass", lot.duplicate(), 5); k.spiele(0, 0); gleich([schaden(k), k.h.licht], [10, 0], "Ungefaehr genau"); k = mit.call("feinmass", lot.duplicate(), 6); k.spiele(0, 0); gleich([schaden(k), k.h.licht], [5, 2], "Zwei daneben ist zu viel")
	k = mit.call("karte_lesen", []); k.beende_zug(); gleich([k.wahl[0].was, k.wahl[0].max, k.hand.size()], ["peilung", 3, 0], "Karten lesen fragt vor dem Ziehen"); antworte(k); gleich([k.hand.size(), k.h.offene], [5, 0], "danach zieht sie"); k = mit.call("klare_sicht", []); k.h.offene = 3; k.ziehe(5); gleich([k.h.deckung, schaden(k, 1)], [3, 3], "Klare Sicht")
	k = mit.call("stehende_messung", []); k.gegner[0].fest = 1; k.beende_zug(); gleich([k.gegner[0].fest, k.gegner[1].fest], [1, 1], "Stehende Messung"); k = mit.call("kettenglieder", [c("abstecken")]); k.spiele(0); gleich(k.h.deckung, 9, "Kettenglieder: 3 und zweimal 3"); k = mit.call("alles_haengt", []); k.gegner[0].fest = 2; k.treffe(0, 10); gleich(schaden(k), 16, "Alles haengt zusammen")
	k = mit.call("sechster_punkt", []); k.festpunkt(0, 9); gleich(k.gegner[0].fest, 8, "Der sechste Punkt"); k = mit.call("punktgenau", lot.duplicate(), 4); k.spiele(0, 0); k.beende_zug(); gleich(k.hand.size(), 6, "Punktgenau"); k = mit.call("grenzstein", lot.duplicate(), 4); k.spiele(0, 0); gleich([k.gegner[0].fest, k.gegner[1].fest], [1, 1], "Grenzstein")
	k = mit.call("vorhergesehen", [c("feldstecher")]); k.spiele(0); antworte(k); gleich(k.gegner[0].fest + k.gegner[1].fest, 1, "Vorhergesehen"); k = mit.call("rechthaberei", []); k.h.soll_dann = 12; k.beende_zug(); gleich([k.h.soll, k.h.licht], [14, 14], "Rechthaberei")

func _irrtum() -> void:
	var k := leer(9); k.hand = [c("lotschlag"), c("lotschlag", 2)]; ok(not k.kann_irren(), "Ohne Karte kein Irrtum"); k.spiele(0, 1); ok(k.kann_irren() and k.irre(), "Der Berg irrt sich"); gleich([schaden(k), schaden(k, 1), k.h.soll, k.h.licht, k.h.abweichung, k.h.landungen], [2, 12, 9, 0, 1, 1], "Die letzte Karte wirkt noch einmal, 2 an alle")
	ok(not k.irre(), "Nur einmal je Kampf"); k.h.soll_dann = 0; var kleinste := 99; var groesste := 0; k.h.abweichung = 5; for i in 300: var n := k._wuerfle_soll(); kleinste = mini(kleinste, n); groesste = maxi(groesste, n)
	gleich([kleinste, groesste], [5, 19], "Soll schwankt um 5 mehr"); k = leer(9); k.h.abweichung = 5; k.hand = [c("lotschlag")]; k.spiele(0, 0); ok(not k.kann_irren(), "Nach fuenf ist Schluss"); k = leer(9, {"schluss": ""}); k.h.abweichung = 2; k.hand = [c("schiefes_lot")]; k.spiele(0, 0); gleich(schaden(k), 13, "Schiefes Lot"); karte(k, "haengt_schief"); gleich(k.h.deckung, 9, "Haengt schief")
	k = kampf(); karte(k, "hauen"); ok(not k.kann_irren(), "Nur Hedwig"); k = leer(9); k.hand = [c("augenmass")]; k.spiele(0); antworte(k); k.irre(); gleich([k.wahl[0].was, k.h.deckung], ["peilung", 10], "Auch eine Peilung wirkt noch einmal"); k = leer(9); k.gegner[0].leben = 5; k.hand = [c("lotschlag")]; k.spiele(0, 0); k.irre(); gleich(schaden(k, 1), 7, "Ist das Ziel gefallen, trifft es den naechsten")
	var l := Lauf.neu(5, {}, {"aspekt": "markscheiderin"}); gleich([l.held(), l.deck.size(), l.leben], ["hedwig", 10, 60], "Abstieg mit Hedwig"); l.abweichung = 2; l.phase = "rast"; ok(l.kann_abschlagen(), "Am Fuellort neu einmessen"); l.schlage_ab(); gleich(l.abweichung, 1, "Eine Abweichung weniger"); gleich(Lauf.laden(l.sichern()).abweichung, 1, "Abweichung gespeichert")

func _licht() -> void:
	var k := leer(); karte(k, "aderlass"); gleich([k.h.soll, k.h.licht], [18, 16], "1 Licht sind 4 Mass"); k = leer(); karte(k, "ausholen"); gleich([schaden(k), k.h.licht], [17, 4], "2 Kosten sind die Zahl 8"); k = leer(); karte(k, "vorarbeit"); k.h.soll_dann = 11; k.beende_zug(); gleich(k.h.soll, 15, "Vorarbeit"); k = leer(); k.h.dunkel = 1; k.h.soll_dann = 11; gleich(k.naechstes_soll(), 7, "Dunkel nimmt 4"); k.beende_zug(); gleich(k.h.soll, 7, "wie angesagt")
	k = leer(8, {"relikte": ["oelkanne"]}); k.hand = [c("abrunden"), c("ausholen", 2)]; k.spiele(0); gleich(k.h.deckung, 7, "Was 0 zaehlt, kostet nichts"); k = kampf({"held": "hedwig", "relikte": ["zweitlampe"]}); ok(k.h.soll >= 14, "Zweite Lampe"); k = kampf({"held": "hedwig", "relikte": ["schwarze_kohle"]}); k.hand = [c("schachtschuld")]; gleich(k.kosten(k.hand[0]), 4, "Fluch fuer 4")
	k = leer(13); karte(k, "grubenlicht"); k.h.soll_dann = 10; k.beende_zug(); gleich(k.h.soll, 14, "Ewiges Licht"); k = kampf({"held": "hedwig", "relikte": ["herz_urlicht"]}); ok(k.h.soll >= 14, "Urlicht")
	for q: Array in [["Verliere 3 Leben. 1 Licht, ziehe 1.", "Verliere 3 Leben. Soll +4, ziehe 1."], ["Verbraucht alles Licht: je Licht 9 Schaden.", "Füllt das Soll auf: je 4 Maß 9 Schaden."], ["Bleibt am Zugende Licht übrig, hast du im nächsten Zug 1 Licht mehr.", "Bleibt am Zugende Maß übrig, im nächsten Zug Soll +4."], ["6 Deckung. Im nächsten Zug 1 Licht mehr.", "6 Deckung. Im nächsten Zug Soll +4."], ["In jedem Zug 1 Licht mehr. Alle", "In jedem Zug Soll +4. Alle"], ["Fällt ein Gegner: 1 Licht, ziehe 1 Karte.", "Fällt ein Gegner: Soll +4, ziehe 1 Karte."], ["Flüche lassen sich für 1 Licht spielen: 8", "Flüche lassen sich mit der Zahl 4 spielen: 8"], ["Zu Beginn: [+2] Licht.", "Zu Beginn: Soll +[+8]."]]: gleich(Mass.sprich(q[0], "hedwig"), q[1], "Text"); gleich(Mass.sprich(q[0], "marthe"), q[0], "Nur bei Hedwig")
	var texte := []; for id: String in Fuer_alle.KARTEN: texte.append(Blatt.text(c(id)))
	for id: String in Relikte.D: if Helden.passt("hedwig", Relikte.D[id].ader): texte.append(Relikte.D[id].text); texte.append(Patina.EINS[id].text)
	for id: String in Traenke.D: if Helden.passt("hedwig", Traenke.D[id].get("ader", "")): texte.append(Traenke.text(id))
	for t: String in texte: ok(not "Licht" in Mass.sprich(t, "hedwig"), "Noch Licht im Text: " + Mass.sprich(t, "hedwig"))

func _mit(o: Dictionary, rest := 12) -> Kampf: return leer(rest, o)
func _landet_mit(o: Dictionary) -> Kampf: var k := _mit(o, 4); k.hand = [c("lotschlag")]; k.spiele(0, 0); return k
func _relikte() -> void:
	var r := func(id: String) -> Dictionary: return {"relikte": [id]}
	for a: String in ["mass", "peilung", "festpunkt"]: gleich(Relikte.D.keys().filter(func(id: String) -> bool: return Relikte.D[id].ader == a).size(), 8, "8 Relikte " + a)
	var k := _landet_mit(r.call("rechenschieber")); gleich(k.h.deckung, 4, "Rechenschieber"); k = _landet_mit(r.call("stechzirkel")); gleich(k.hand.size(), 2, "Stechzirkel"); k.h.licht = 3; karte(k, "abstand"); gleich(k.hand.size(), 2, "nur einmal")
	k = _mit(r.call("abakus")); for i in 3: k.h.licht = 1; karte(k, "eins_dazu")
	k.h.soll_dann = 10; k.beende_zug(); gleich([k.h.soll, k.hand.size()], [14, 6], "Abakus"); k = _landet_mit(r.call("briefwaage")); gleich(schaden(k) + schaden(k, 1), 16, "Briefwaage"); k = _mit(r.call("schieblehre")); k.h.soll_dann = 10; k.beende_zug(); gleich(k.h.soll, 11, "Schieblehre")
	k = _mit(r.call("zaehlsteine"), 2); k._zugende(); gleich(k.h.deckung, 6, "Zaehlsteine"); k = _mit(r.call("zaehlsteine"), 3); k._zugende(); gleich(k.h.deckung, 0, "Drei sind zu viel"); k = _mit(r.call("karoheft")); k.zug = 2; k.h.soll_dann = 10; k.beende_zug(); gleich(k.h.soll, 15, "Kariertes Heft"); gleich(kampf({"held": "hedwig", "relikte": ["radiergummi"]}).h.sicher, 1, "Radiergummi")
	k = kampf({"held": "hedwig", "relikte": ["senkblei"], "deck": range(12).map(func(i: int) -> Dictionary: return c("lotschlag", i))}); gleich([k.wahl[0].was, k.wahl[0].max, k.hand.size()], ["peilung", 5, 0], "Senkblei"); antworte(k); gleich(k.hand.size(), 5, "danach die Hand")
	k = _mit(r.call("leselupe")); k.h.offene = 2; k.ziehe(3); gleich(k.h.deckung, 2, "Leselupe"); k = _mit(r.call("stativ")); k.beende_zug(); gleich(k.wahl[0].max, 2, "Dreibein"); k = _mit(r.call("blaue_kreide")); karte(k, "feldstecher"); antworte(k); gleich(schaden(k) + schaden(k, 1), 4, "Blaue Kreide"); k = _mit(r.call("brillenetui")); karte(k, "feldstecher"); antworte(k); gleich(k.h.deckung, 4, "Brillenetui")
	k = _mit(r.call("kartenrolle")); karte(k, "feldstecher"); antworte(k); gleich([k.hand.size(), k.h.offene], [1, 4], "Kartenrolle"); k = _mit(r.call("windrose")); k.zug = 2; k.beende_zug(); antworte(k); gleich(k.hand.size(), 6, "Windrose"); k = _mit(r.call("leuchtziffern")); k.h.offene = 1; k._zugende(); gleich(k.h.deckung, 4, "Leuchtziffern")
	k = kampf({"held": "hedwig", "relikte": ["hammerstiel"]}); gleich([k.gegner[0].fest, k.gegner[1].fest], [1, 1], "Hammer"); k = _mit(r.call("schnurrolle")); k.festpunkt(0, 2); gleich(k.h.deckung, 3, "Schnurrolle"); k = _mit(r.call("eisenstifte")); k.festpunkt(0, 9); gleich(k.gegner[0].fest, 7, "Eisenstifte"); k = _mit(r.call("spannschloss")); k.gegner[0].fest = 2; k.treffe(0, 10); gleich(schaden(k), 15, "Spannschloss")
	k = _mit(r.call("fluchtstab")); karte(k, "lotschlag"); karte(k, "lotschlag"); gleich(k.gegner[0].fest, 1, "Rotweisser Stab"); k = _mit(r.call("grenzbuch")); k.gegner[1].fest = 1; k._zugende(); gleich([schaden(k), schaden(k, 1)], [0, 4], "Grenzbuch"); k = _mit(r.call("glockendraht")); k.festpunkt(1, 1); gleich(schaden(k, 1), 4, "Glockendraht"); k = _mit(r.call("messmarke")); k.schade(0, 999); gleich(k.gegner[1].fest, 2, "Messingmarke")

func _schluss() -> void:
	var s := func(id: String) -> Dictionary: return {"schluss": id}
	var k := _mit(s.call("mass"), 5); k.hand = [c("lotschlag")]; k.spiele(0, 0); gleich([schaden(k), k.h.licht], [10, 0], "Gute Toleranz"); k = _landet_mit(s.call("mass2")); k.h.soll_dann = 10; k.beende_zug(); gleich([k.h.soll, k.hand.size()], [12, 6], "Doppelte Buchfuehrung"); k = _mit(s.call("peilung")); k.beende_zug(); gleich(k.wahl[0].max, 5, "Zweites Gesicht")
	k = _mit(s.call("peilung2")); k.h.offene = 2; k.ziehe(3); gleich([k.h.deckung, schaden(k)], [2, 2], "Offenes Buch"); k = _mit(s.call("festpunkt")); k.gegner[0].fest = 2; k.treffe(0, 10); gleich(schaden(k), 16, "Straffe Schnur"); k = kampf({"held": "hedwig", "schluss": "festpunkt2"}); gleich(k.gegner[1].fest, 2, "Erster Blick")

func _trink(id: String, vor := func(_k: Kampf) -> void: pass) -> Kampf: var k := voll({"traenke": [id]}); vor.call(k); ok(k.trinke(0, 0), id); return k
func _traenke() -> void:
	var k := _trink("blaue_tinte"); gleich([k.h.soll, k.h.licht], [22, 20], "Blaue Tinte"); gleich(_trink("ruhige_hand").h.sicher, 2, "Zitterfrei"); k = _trink("eichwasser"); gleich([schaden(k), schaden(k, 1)], [17, 17], "Eichwasser: 8 und dreimal 3"); k = _trink("augentropfen"); gleich([k.hand.size(), k.wahl[0].max], [4, 7], "Augentropfen")
	k = _trink("klarer"); k.loese_wahl([]); gleich([k.wahl[0].was, k.wahl[0].karten.size()], ["vormerken", 5], "Ein Klarer"); antworte(k); gleich([k.hand.size(), k.h.offene, k.zieh.size()], [4, 3, 12], "zwei davon auf die Hand"); k = _trink("spiritus"); gleich(schaden(k, 1), 13, "Spiritus"); gleich(_trink("signalfarbe").gegner[0].fest, 5, "Signalfarbe"); gleich(_trink("kettenfett").gegner[1].fest, 2, "Kettenfett"); gleich(schaden(_trink("lotoel")), 10, "Lotoel")

func _geaeder() -> void:
	var g := func(id: String) -> Dictionary: return {"quellen": [Geaeder.D[id]], "held": "hedwig"}
	for a: String in ["mass", "peilung", "festpunkt"]: for st in range(1, 5): ok(Geaeder.knoten(a, st).size() == (2 if st in [2, 4] else 1), "Knoten %s %d" % [a, st])
	ok(kampf(g.call("mass_1")).h.soll >= 13, "Gute Schule"); var k := _landet_mit(g.call("mass_2a")); gleich(k.h.deckung, 2, "Sauberer Strich"); k = _landet_mit(g.call("mass_2b")); gleich(schaden(k) + schaden(k, 1), 13, "Auf den Punkt"); k = _mit(g.call("mass_4a")); k.h.soll_dann = 10; k.beende_zug(); gleich(k.h.soll, 11, "Grosszuegig"); gleich(kampf(g.call("mass_4b")).h.sicher, 1, "Aus dem Stand")
	k = kampf(g.call("peilung_1").merged({"deck": range(12).map(func(i: int) -> Dictionary: return c("lotschlag", i))})); gleich(k.wahl[0].max, 4, "Erster Ueberblick"); k = _mit(g.call("peilung_2a")); karte(k, "feldstecher"); antworte(k); gleich(k.h.deckung, 3, "Aus sicherer Ferne"); k = _mit(g.call("peilung_2b")); karte(k, "feldstecher"); antworte(k); gleich(schaden(k) + schaden(k, 1), 3, "Angepeilt")
	k = _mit(g.call("peilung_4a")); k.beende_zug(); gleich(k.wahl[0].max, 1, "Fester Blick"); k = _mit(g.call("peilung_4b")); k.h.offene = 2; k.ziehe(2); gleich(k.h.deckung, 2, "Nichts Neues"); k = _mit(g.call("festpunkt_1")); karte(k, "lotschlag"); karte(k, "lotschlag"); gleich(k.gegner[0].fest, 1, "Erster Nagel"); k = _mit(g.call("festpunkt_2a")); k.festpunkt(0, 1); gleich(k.h.deckung, 2, "Gut verankert")
	k = _mit(g.call("festpunkt_2b")); k.festpunkt(0, 1); gleich(schaden(k), 2, "Tief eingeschlagen"); k = kampf(g.call("festpunkt_4a")); gleich(k.gegner[0].fest + k.gegner[1].fest, 2, "Schon vermessen"); k = _mit(g.call("festpunkt_4b")); k.festpunkt(0, 9); gleich(k.gegner[0].fest, 7, "Lange Naegel")
	# Hover-Hilfe: direkte Partner, 3er-Kombi, Passstueck, Feinmass und Abrunden
	k = leer(11); k.hand = [c("lotschlag", 1), c("krumme_sieben", 2), c("abstand", 3), c("lotschlag", 4)]
	var h1 := Mass.kombis(k, 0); gleich([h1.rest, h1.landet, h1.direkt.keys(), h1.kombi.keys()], [7, false, [2], [3, 4]], "Hover 4 bei Soll 11: 7 direkt, 3+4 als Kombi")
	k = leer(8); k.hand = [c("lotschlag", 1), c("passstueck", 2)]
	var h2 := Mass.kombis(k, 0); gleich([h2.rest, h2.direkt.keys()], [4, [2]], "Passstueck (bis 4) passt direkt auf Rest 4")
	k = leer(8); k.schichten["feinmass"] = 1; k.hand = [c("lotschlag", 1), c("abstand", 2)]
	var h3 := Mass.kombis(k, 0); gleich([h3.rest, h3.direkt.keys()], [4, [2]], "Mit Feinmass passt 3 auf Rest 4")
	k = leer(8); k.hand = [c("abrunden", 1), c("lotschlag", 2), c("krumme_sieben", 3)]
	var h4 := Mass.kombis(k, 0); gleich([h4.rest, h4.direkt.keys()], [7, [3]], "Abrunden senkt Rest-Soll um 1 auf 7")
	var f := Fortschritt.new(); f.held = "hedwig"; for q: Array in [["mass_3", "krumme_sieben"], ["peilung_3", "nachrechnen"]]: ok(Hedwig.START.has(q[1]) and Geaeder.D[q[0]].scharf == [q[1]], "Geschaerfte Startkarte " + q[1])

func _stand() -> void:
	var k := voll(); karte(k, "feldstecher"); var d := k.sichern(); var x := Kampf.laden(d); gleich([x.wahl[0].was, x.h.offene, x.h.soll, x.gegner[0].fest], ["peilung", 2, 14, 2], "Mitten in der Peilung gespeichert"); ok(x.loese_wahl([2, 0]), "und weiter")
	k = leer(9); k.hand = [c("lotschlag")]; k.spiele(0, 0); x = Kampf.laden(k.sichern()); ok(x.irre(), "Irrtum nach dem Laden"); gleich(schaden(x), 12, "mit der richtigen Karte")
	# Angezeigter Schaden ist echter Schaden
	for id: String in Hedwig.KARTEN:
		k = voll(); k.h.wucht = 2; k.gegner[0].fest = 0; var kk := c(id, 5); k.hand = [kk]; var w := Blatt.werte(kk).merged(k.live(kk, 0), true); if not w.has("s") or not id in ["lotschlag", "eins_dazu", "krumme_sieben", "satte_sechs", "volle_neun", "massband", "kimme_korn", "pflock", "gegenprobe", "stahllineal", "genau_hingesehen", "treffpunkt", "hier_nach_dort", "schiefes_lot"]: continue
		k.spiele(0, 0); gleich(schaden(k), w.s, "Anzeige " + id)

## Kein Zug wird endlos, auch nicht mit lauter Karten, die nachlegen
func _ketten() -> void:
	var laengster := 0
	for s in 60:
		var z := RandomNumberGenerator.new(); z.seed = s; var alle := Hedwig.KARTEN.keys() + Fuer_alle.KARTEN.keys(); var deck := []; for i in 14: deck.append(c(alle[z.randi_range(0, alle.size() - 1)], i, true))
		for id: String in ["ich_weiss", "vorschuss", "gegenprobe", "nachmessen", "aufrunden", "abgreifen"]: deck.append(c(id, deck.size(), true))
		var k := kampf({"held": "hedwig", "deck": deck, "relikte": ["stechzirkel", "kartenrolle", "windrose"], "schluss": "mass", "gegner": ["puppe", "puppe"], "saat": s}); antworte(k)
		for zug in 6:
			var n := 0
			while n < 200 and k.ausgang == "":
				k.h.licht = maxi(k.h.licht, 9); k.gegner[1].leben = 200; k.gegner[0].leben = 200; var o := []; for i in k.hand.size(): if k.kann(i): o.append(i)
				if k.kann_oben() and z.randf() < 0.4: ok(k.spiele_oben(1), "vom Stapel")
				elif o.is_empty(): break
				else: ok(k.spiele(o[z.randi_range(0, o.size() - 1)], 1), "gespielt")
				antworte(k); n += 1
			ok(n < 200, "Endloser Zug bei Saat %d" % s); laengster = maxi(laengster, n); k.beende_zug(); antworte(k)
	print("laengster Zug: ", laengster)
