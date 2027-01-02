extends Kampfpruefer
## Pirmin: jede Karte mit Sollwerten von Hand aus den Kartentexten, dazu Fluege, Plaetze, Kaefig und Gefangene.

## Ausgangslage: Lotte (3) auf Gegner 0, Kasimir (2) auf Pirmin, Piep (1) und Der Dicke (2) im Kaefig, dazu ein Gefangener, der 4 schlaegt. 1 Flug frei,
## in diesem Zug schon 2-mal umgesetzt, im Kampf 5-mal. Hand: Stockhieb, Kragen hoch. 12 Stockhieb im Ziehstapel, 2 in der Ablage. 3 Licht, 50 von 72 Leben.
## Sollwerte: s0/s1 Schaden, ss beide zusammen, d Deckung, l Licht, n Hand, z Ziehstapel, as Ablage, raus, hp, fl Fluege, um Umsetzen in diesem Zug, kr Kraft aller Voegel, vz Zahl der Voegel,
## v0/v1/vp/vk Voegel auf Gegner 0, Gegner 1, Pirmin, im Kaefig, bl/mu Blendung und muerbe auf Gegner 0, fa Gefangene. null = haengt vom Wuerfel ab
const GRUND := {"s0": 0, "s1": 0, "ss": 0, "d": 0, "l": 2, "n": 2, "z": 12, "as": 3, "raus": 0, "hp": 50, "fl": 1, "um": 2, "kr": 8, "vz": 4, "v0": 1, "v1": 0, "vp": 1, "vk": 2, "bl": 0, "mu": 0, "fa": 1}
const S1 := [{"as": 2, "raus": 1}, {"as": 2, "raus": 1}]                        # Schicht fuer 1
const S2 := [{"l": 1, "as": 2, "raus": 1}, {"l": 2, "as": 2, "raus": 1}]        # Schicht fuer 2, geschaerft fuer 1
const KARTEN := {
	"stockhieb": [{"s0": 5}, {"s0": 8}], "kragen_hoch": [{"d": 5}, {"d": 8}], "pfiff": [{"fl": 3, "n": 3, "z": 11}, {"fl": 4, "n": 3, "z": 11}],
	"neuzugang": [{"kr": 10, "vz": 5, "vp": 2}, {"kr": 11, "vz": 5, "vp": 2}], "alle_auf_ihn": [{"l": 3, "d": 2, "um": 3, "v0": 2, "vp": 0}, {"l": 3, "d": 5, "um": 3, "v0": 2, "vp": 0}], "spitzer_schnabel": [{"s0": 7}, {"s0": 9}], "federkleid": [{"d": 6}, {"d": 8}], "hackordnung": [{"s0": 7}, {"s0": 10}],
	"futterneid": [{"d": 4, "kr": 10}, {"d": 5, "kr": 11}], "geflatter": [{"s0": 6, "s1": 6}, {"s0": 9, "s1": 9}], "kommt_noch_einer": [{"l": 1, "s0": 11, "kr": 10, "vz": 5, "vp": 2}, {"l": 1, "s0": 15, "kr": 10, "vz": 5, "vp": 2}], "brutzeit": S2, "aufgeplustert": S1, "scharfe_schnaebel": S2,
	"alle_mann": [{"s0": 7}, {"s0": 11}], "leckerbissen": [{"kr": 12, "as": 2, "raus": 1}, {"l": 3, "kr": 12, "as": 2, "raus": 1}], "es_wird_dunkel": [{"d": 5, "bl": 1}, {"d": 8, "bl": 1}], "kuekenschar": [{"l": 1, "kr": 12, "vz": 6, "vp": 3}, {"l": 1, "kr": 14, "vz": 6, "vp": 3}],
	"hegen": S2, "himmel_voll": [{"l": 0, "s0": 5, "s1": 5}, {"l": 1, "s0": 5, "s1": 5}], "leitvogel": S2,
	"hin_und_her": [{"s0": 4, "s1": 4}, {"s0": 6, "s1": 6}], "herpfeifen": [{"d": 6, "fl": 2}, {"d": 9, "fl": 2}], "zungenschnalzen": [{"l": 3, "fl": 3}, {"l": 3, "fl": 4}], "abflug": [{"s0": 9}, {"s0": 12}], "landeplatz": [{"d": 8}, {"d": 11}], "aufscheuchen": [{"s0": 7, "um": 3, "v0": 0, "vp": 2}, {"s0": 10, "um": 3, "v0": 0, "vp": 2}],
	"schnell_weg": [{"d": 5, "n": 3, "z": 11}, {"d": 8, "n": 3, "z": 11}], "federball": [{"s0": 6, "fl": 2}, {"s0": 8, "fl": 2}], "trillerpfeife": [{"as": 2, "raus": 1}, {"l": 3, "as": 2, "raus": 1}], "aufwind": S1, "sturzflug": S2, "zugvoegel": [{"n": 4, "z": 10}, {"n": 4, "z": 10}],
	"durcheinander": [{"s0": 3, "s1": 3, "v0": null, "v1": null, "vp": 0, "um": null}, {"s0": 6, "s1": 6, "v0": null, "v1": null, "vp": 0, "um": null}], "wachabloesung": [{"d": 4, "um": 4}, {"d": 8, "um": 4}], "fliegender_wechsel": [{"l": 3, "s0": 7}, {"l": 3, "s0": 10}], "dirigent": S2,
	"kunstflug": [{"l": 1, "s0": 13}, {"l": 1, "s0": 20}], "freier_himmel": [{"fl": 6, "n": 3, "z": 11, "as": 2, "raus": 1}, {"fl": 7, "n": 4, "z": 10, "as": 2, "raus": 1}],
	"tuer_auf": [{"l": 1, "s0": 6, "um": 4, "v0": 3, "vk": 0}, {"s0": 6, "um": 4, "v0": 3, "vk": 0}], "decke_drueber": [{"d": 6, "kr": 10}, {"d": 8, "kr": 12}], "napf_fuellen": [{"l": 3, "kr": 10}, {"l": 3, "kr": 12}], "gitterstab": [{"s0": 10}, {"s0": 13}], "hinter_gittern": [{"d": 9}, {"d": 12}],
	"nach_hause": [{"d": 4, "um": 4, "v0": 0, "vp": 0, "vk": 4}, {"d": 8, "um": 4, "v0": 0, "vp": 0, "vk": 4}], "kaefigstoss": [{"l": 1, "s0": 13, "kr": 10}, {"l": 1, "s0": 17, "kr": 10}], "freigang": [{"d": 8, "um": 4, "vk": 0, "vp": 3}, {"d": 12, "um": 4, "vk": 0, "vp": 3}], "eingewoehnt": S2, "goldener_kaefig": S1, "nachtgesang": S1,
	"losgelassen": [{"s0": null, "s1": null, "ss": 7, "um": 4, "vk": 0, "v0": null, "v1": null}, {"s0": null, "s1": null, "ss": 13, "um": 4, "vk": 0, "v0": null, "v1": null}], "mauser": [{"kr": 10, "as": 2, "raus": 1}, {"l": 3, "kr": 10, "as": 2, "raus": 1}], "gut_verschlossen": [{"d": 7}, {"d": 10}], "noch_nicht": [{"l": 3, "d": 2}, {"l": 3, "d": 6}],
	"ausbruch": [{"l": 0, "s0": 3, "s1": 3, "um": 4, "vk": 0, "v0": null, "v1": null}, {"l": 1, "s0": 3, "s1": 3, "um": 4, "vk": 0, "v0": null, "v1": null}], "langer_winter": S1, "festessen": [{"l": 1, "kr": 14, "as": 2, "raus": 1}, {"l": 1, "kr": 16, "as": 2, "raus": 1}],
	"formation": S1, "platzwechsel": [{"s0": 5, "fl": 3}, {"s0": 8, "fl": 3}], "neue_stimme": [{"kr": 9, "vz": 5, "vp": 2, "fl": 3}, {"kr": 10, "vz": 5, "vp": 2, "fl": 3}], "schwarmflug": [{"l": 1, "s0": 2, "um": 3, "v0": 2, "vp": 0}, {"s0": 2, "um": 3, "v0": 2, "vp": 0}],
	"nestlinge": [{"kr": 10, "vz": 6, "vk": 4}, {"kr": 12, "vz": 6, "vk": 4}], "alte_freunde": [{"s0": 6}, {"s0": 9}], "wieder_da": S1, "volles_haus": [{"l": 1, "kr": 16, "as": 2, "raus": 1}, {"kr": 16, "as": 2, "raus": 1}],
	"drehtuer": [{"d": 3, "um": 4, "vk": 0, "vp": 3, "fl": 4}, {"d": 7, "um": 4, "vk": 0, "vp": 3, "fl": 4}], "luftpost": [{"s0": 7, "kr": 10}, {"s0": 10, "kr": 10}], "rein_raus": S1, "grosse_pause": [{"d": 4, "kr": 12}, {"d": 8, "kr": 12}],
	"schwere_stange": [{"l": 1, "s0": 14}, {"l": 1, "s0": 19}], "lederhandschuh": [{"d": 7}, {"d": 10}], "feder_am_hut": [{"n": 4, "z": 10, "fl": 2}, {"n": 5, "z": 9, "fl": 2}], "von_oben": [{"l": 3, "bl": 1, "d": 2}, {"l": 3, "bl": 1, "d": 5}], "leimrute": [{"s0": 6, "mu": 2}, {"s0": 9, "mu": 2}], "hirsebrei": [{"hp": 56, "as": 2, "raus": 1}, {"hp": 59, "as": 2, "raus": 1}],
	"fuetterung": [{"d": 8}, {"d": 10}], "los_fass": [{"s0": 9}, {"s0": 13}], "koeder": [{"l": 3, "n": 3, "z": 11, "as": 2, "raus": 1}, {"l": 3, "n": 4, "z": 10, "as": 2, "raus": 1}], "gute_pflege": S1, "freilassen": [{"s0": 26, "s1": 26, "fa": 0, "as": 2, "raus": 1}, {"s0": 36, "s1": 36, "fa": 0, "as": 2, "raus": 1}],
}
const P := Schwarm.PIRMIN
const KF := Schwarm.KAEFIG
func _init() -> void: puppen(); _karten(); _fluege(); _zugende(); _kaefig(); _gefangene(); _schichten(); _relikte(); _schluss(); _traenke(); _geaeder(); _stand(); _ketten(); fertig("pirmin")

func c(id: String, nr := 1, plus := false) -> Dictionary: return Blatt.neu(id, nr, plus)
## Leere Lage mit diesen Voegeln: [[Kraft, Ort], ...]
func leer(l := [[3, P], [2, P], [1, P]], o := {}) -> Kampf:
	var k := kampf(o.merged({"held": "pirmin"})); k.wahl = []; k.h.licht = 3; k.h.deckung = 0; k.hand = []; k.ablage = []; k.raus = []; k.zieh = []; for i in 12: k.zieh.append(c("stockhieb", 100 + i))
	k.zaehl.umgesetzt = 0; k.zaehl.gepickt = 0; k.h.umgesetzt = 0; k.h.fluege = 1; k.voegel = []; for i in l.size(): k.voegel.append({"wer": i, "kraft": l[i][0], "ort": l[i][1], "karte": 0})
	k._zaehle_voegel(); return k
func voll(o := {}) -> Kampf:
	var k := leer([[3, 0], [2, P], [1, KF], [2, KF]], o); k.gefangen = [{"id": "puppe", "n": 4}]; k.h.umgesetzt = 2; k.zaehl.umgesetzt = 5; k.hand = [c("stockhieb", 201), c("kragen_hoch", 202)]; k.ablage = [c("stockhieb", 210), c("stockhieb", 211)]; return k
func schaden(k: Kampf, i := 0) -> int: return 200 - k.gegner[i].leben
func beide(k: Kampf) -> int: return schaden(k) + schaden(k, 1)
func kraft(k: Kampf) -> int: return k.voegel.reduce(func(s: int, v: Dictionary) -> int: return s + int(v.kraft), 0)
func miss(k: Kampf) -> Dictionary: return {"s0": schaden(k), "s1": schaden(k, 1), "ss": beide(k), "d": k.h.deckung, "l": k.h.licht, "n": k.hand.size(), "z": k.zieh.size(), "as": k.ablage.size(), "raus": k.raus.size(), "hp": k.h.leben, "fl": k.h.fluege, "um": k.h.umgesetzt, "kr": kraft(k), "vz": k.voegel.size(),
	"v0": k.zahl_auf(0), "v1": k.zahl_auf(1), "vp": k.zahl_auf(P), "vk": k.zahl_auf(KF), "bl": k.gegner[0].blendung, "mu": k.gegner[0].muerbe, "fa": k.gefangen.size()}

func _karten() -> void:
	gleich(ohne_l(Pirmin.KARTEN).size(), KARTEN.size(), "Zahl der Karten"); var je := {}
	for id: String in ohne_l(Pirmin.KARTEN):
		var d: Dictionary = Pirmin.KARTEN[id]; for a: String in d.ader: je[a + str(d.ader.size())] = je.get(a + str(d.ader.size()), 0) + 1
		if not KARTEN.has(id): ok(false, "Karte ohne Test: " + id); continue
		for p in 2:
			var k := voll(); ok(karte(k, id, p == 1), id + " laesst sich spielen"); var ist := miss(k); var soll: Dictionary = GRUND.merged(KARTEN[id][p], true)
			if not KARTEN[id][p].has("ss"): soll.ss = int(soll.s0) + int(soll.s1)
			for n: String in soll: if soll[n] == null: ist[n] = null
			gleich(ist, soll, id + ("+" if p else ""))
	gleich(je, {"schwarm1": 18, "lockruf1": 18, "kaefig1": 18, "schwarm2": 8, "lockruf2": 8, "kaefig2": 8}, "Karten je Ader")

func _fluege() -> void:
	var k := kampf({"held": "pirmin"}); gleich([k.voegel.size(), kraft(k), k.zahl_auf(P), k.h.fluege], [3, 3, 3, 1], "Er kommt mit dreien")
	ok(k.fliege(0, 1), "Erster Flug"); gleich([k.zahl_auf(1), k.h.fluege, k.h.umgesetzt, k.zaehl.umgesetzt, k.gegner[1].voegel], [1, 0, 1, 1, 1], "Auf dem Gegner"); ok(not k.fliege(1, 1), "Kein zweiter ohne Lockruf"); k.mehr_fluege(2); ok(not k.fliege(0, 1), "Wo er schon sitzt, fliegt er nicht hin"); ok(not k.fliege(7, 0), "Den gibt es nicht"); ok(k.fliege(0, P) and k.fliege(0, KF), "Zurueck und in den Kaefig")
	k = leer([[3, KF], [2, KF], [1, P]]); k.h.fluege = 3; ok(k.fliege(0, 0), "Kaefig auf"); gleich([k.zahl_auf(0), k.zahl_auf(KF), k.h.fluege, k.h.umgesetzt, k.zaehl.kaefig_auf], [2, 0, 2, 2, 1], "Einer geht nicht allein"); gleich(schaden(k), 0, "Von Hand geoeffnet pickt sofort keiner")
	k = leer([[3, KF], [1, P]]); k.hand = [c("stockhieb", 5), c("staub", 6)]; ok(not k.geht(0, Schwarm.KARTE, 5), "Aus dem Kaefig nicht auf eine Karte"); ok(not k.geht(1, Schwarm.KARTE, 6), "Nicht auf Staub"); ok(not k.geht(1, Schwarm.KARTE, 99), "Nicht auf eine Karte, die nicht da ist"); ok(k.fliege(1, Schwarm.KARTE, 5), "Auf eine Handkarte"); gleich(k.vogel_auf(5), 1, "sitzt darauf")
	ok(k.spiele(0, 1), "Die Karte wird gespielt"); gleich([k.zahl_auf(1), schaden(k, 1), k.h.umgesetzt], [1, 5, 2], "und der Vogel fliegt mit"); k = leer([[2, P]]); k.hand = [c("kragen_hoch", 5)]; k.fliege(0, Schwarm.KARTE, 5); k.spiele(0); gleich(k.zahl_auf(P), 1, "ohne Ziel zurueck zu Pirmin")
	k = leer([[3, 0], [2, 0]]); k.h.fluege = 1; k.schade(0, 999); gleich([k.zahl_auf(P), k.h.umgesetzt], [2, 0], "Faellt der Gegner, kommen sie heim, und das zaehlt nicht"); ok(not k.geht(0, 0), "Auf Tote setzt sich keiner")
	k = leer([[1, P], [1, P], [1, P], [1, P], [1, P], [1, P], [1, P]]); k.h.fluege = 9; for v in 7: k.fliege(v, KF)
	gleich([k.zahl_auf(KF), k.zahl_auf(P)], [6, 1], "Im Kaefig ist Platz fuer sechs"); k.neuer_vogel(2); k.neuer_vogel(2); gleich([k.voegel.size(), kraft(k)], [8, 10], "Mehr als acht werden es nie, dafuer waechst einer"); gleich(k.voegel.map(func(v: Dictionary) -> int: return v.wer), range(8), "Jeder hat seinen Namen")
	# Staerkste zuerst und Mehrfach-Flug (exakt 1 Flug je Vogel, Balance unveraendert)
	k = leer([[1, P], [4, P], [2, P], [5, KF]]); gleich(k.voegel_nach_staerke(true), [1, 2, 0, 3], "Draussen nach Staerke zuerst")
	k.h.fluege = 2; gleich(k.fliege_mehrere(0), 2, "Zwei Fluege schicken genau zwei Voegel"); gleich([k.zahl_auf(0), k.h.fluege, k.voegel[1].ort, k.voegel[2].ort, k.voegel[0].ort], [2, 0, 0, 0, P], "Die zwei staerksten fliegen")
	k = leer([[3, P], [2, P]]); k.h.fluege = 4; k.hand = [c("stockhieb", 5)]; gleich(k.fliege_mehrere(Schwarm.KARTE, 5), 1, "Auf eine Handkarte immer nur 1 Vogel"); gleich(k.h.fluege, 3, "Und nur 1 Flug verbraucht")

func _zugende() -> void:
	var k := leer([[3, 0], [2, P], [1, P], [2, KF]]); k._zugende(); gleich([schaden(k), k.h.deckung, k.voegel[3].kraft, k.zaehl.gepickt], [3, 3, 3, 1], "Picken, Deckung, Wachsen")
	k = leer([[3, 0]], {"gegner": ["schlaeger", "puppe"]}); var vor: int = k.h.leben; gleich(k.drohender_schaden(), 9, "Der Vogel nimmt dem Hieb 1"); k.beende_zug(); gleich(vor - k.h.leben, 9, "und so trifft er auch"); k = leer([[1, 0], [1, 0], [1, 0]], {"gegner": ["schlaeger", "puppe"]}); gleich(k.drohender_schaden(), 7, "Drei nehmen 3")
	k = leer([[3, P]]); k.hand = [c("stockhieb", 5), c("kragen_hoch", 6)]; k.fliege(0, Schwarm.KARTE, 5); k.beende_zug(); var q: Dictionary = k.hand.filter(func(x: Dictionary) -> bool: return x.nr == 5)[0]; gleich([k.hand.size(), Blatt.werte(q).s, k.vogel_auf(5)], [6, 5 + 6, 0], "Die Karte bleibt und wird staerker")
	k.beende_zug(); q = k.hand.filter(func(x: Dictionary) -> bool: return x.nr == 5)[0]; gleich(Blatt.werte(q).s, 5 + 12, "Zug fuer Zug"); k.spiele(k.hand.find(q), 0); gleich([schaden(k), k.zahl_auf(0)], [17, 1], "bis sie gespielt wird"); ok(k.ablage.all(func(x: Dictionary) -> bool: return not x.has("sang")), "Danach ist sie wieder wie vorher")
	k = leer([[3, P]]); k.hand = [c("zungenschnalzen", 5), c("zugvoegel", 6)]; k.h.fluege = 1; k.fliege(0, Schwarm.KARTE, 6); k._zugende(); gleich(Blatt.kosten(k.hand.filter(func(x: Dictionary) -> bool: return x.nr == 6)[0]) if not k.hand.is_empty() else -9, 0, "Ohne Zahl wird sie billiger")
	k = leer([[9, 0]]); k.gegner[0].leben = 5; k.gegner[1].leben = 0; k._zugende(); gleich(k.ausgang, "sieg", "Auch ein Schnabel gewinnt Kaempfe")

func _kaefig() -> void:
	var k := leer([[2, KF], [3, KF]]); k.h.licht = 2; karte(k, "tuer_auf", false, 1); gleich([schaden(k, 1), k.zahl_auf(1)], [10, 2], "Tuer auf: jeder zweimal"); k = leer([[2, KF]]); k.gegner[0].leben = 0; k.gegner[0].wieder = true; k.oeffne(0); gleich(k.zahl_auf(P), 1, "Ist das Ziel weg, kommen sie zu Pirmin")
	k = leer([[2, P]]); karte(k, "tuer_auf"); gleich([schaden(k), int(k.zaehl.get("kaefig_auf", 0))], [0, 0], "Ein leerer Kaefig geht nicht auf"); k = leer([[1, KF], [1, KF], [1, KF]]); karte(k, "gut_verschlossen"); gleich(k.h.deckung, 13, "Gut verschlossen mit dreien"); karte(k, "noch_nicht"); k.beende_zug(); gleich(k.h.licht, 4, "Noch nicht: morgen mehr Licht")
	k = leer([[2, P]]); karte(k, "luftpost"); gleich([schaden(k), k.h.fluege, kraft(k)], [7, 3, 2], "Luftpost mit leerem Kaefig"); k = leer([[2, 0], [3, P]]); karte(k, "hin_und_her", false, 1); gleich([k.zahl_auf(1), k.zahl_auf(0)], [1, 1], "Hin und her: der staerkste kommt mit")

func _gefangene() -> void:
	var k := leer([[2, P]], {"gegner": ["schlaeger", "puppe"]}); ok(not k.kann_fangen(0), "Ein gesunder laesst sich nicht fangen"); k.gegner[0].leben = 50; ok(k.kann_fangen(0), "Bei einem Viertel schon"); k.gegner[0].leben = 51; ok(not k.kann_fangen(0), "Eins darueber nicht"); karte(k, "koeder"); ok(k.kann_fangen(0), "mit Koeder ab der Haelfte")
	var tot: int = k.zaehl.tot; ok(k.fange(0), "Kaefig zu"); gleich([k.gefangen, k.lebt(0), k.zaehl.tot - tot, k.kaefig_platz()], [[{"id": "schlaeger", "n": 5}], false, 1, 5], "sitzt drin"); k.gegner[1].leben = 20; ok(not k.kann_fangen(1), "Nur einmal je Kampf"); k._zugende(); gleich(k.gegner[1].leben, 15, "und schlaegt zu")
	k = leer([[2, P]]); k.gefangen = [{"id": "puppe", "n": 4}, {"id": "puppe", "n": 7}]; karte(k, "gute_pflege"); k._zugende(); gleich(schaden(k), 17, "Gute Pflege: 4 und 7, jeder 3 haerter"); ok(k.lass_frei() and k.gefangen == [{"id": "puppe", "n": 7}], "Der schwaechste geht zuerst"); k.gefangen = []; karte(k, "freilassen"); gleich(schaden(k, 1), 0, "Ohne Gefangene passiert nichts")
	k = Kampf.beginne({"held": "pirmin", "leben": 40, "max": 60, "deck": [], "gegner": ["puppe"], "sohle": 1, "saat": 3, "gefangen": [{"id": "puppe", "n": 4}, {"id": "puppe", "n": 2}]}); gleich(k.h.leben, 40 - 2 * Schwarm.FUTTER, "Sie fressen mit")
	var l := Lauf.neu(5, {}, {"aspekt": "vogelwart"}); gleich([l.held(), l.deck.size(), l.leben], ["pirmin", 10, Pirmin.LEBEN], "Abstieg mit Pirmin"); l.gefangen = [{"id": "ratte", "n": 4}, {"id": "ratte", "n": 2}]; l.phase = "rast"; ok(l.kann_abschlagen(), "Am Fuellort laesst er einen frei"); l.schlage_ab(); gleich([l.gefangen.size(), l.gefangen[0].n, l.phase], [1, 4, "weg"], "den schwaechsten")
	gleich(Lauf.laden(l.sichern()).gefangen, l.gefangen, "Gefangene werden gespeichert"); for a: String in Helden.D.pirmin.aspekte: l = Lauf.neu(9, {}, {"aspekt": a}); gleich([l.held(), l.deck.size()], ["pirmin", 10], "Aspekt " + a)
	for id: String in Gegner.D: ok(Schwarm.zahm(id) >= 1 and Schwarm.zahm(id) < 30, "Hieb von %s: %d" % [id, Schwarm.zahm(id)])

func _lege(id: String, l := [[3, P], [2, P], [1, P]], plus := false) -> Kampf: var k := leer(l); ok(karte(k, id, plus), id); k.h.licht = 3; return k
func _schichten() -> void:
	var k := _lege("brutzeit"); k.zug = 2; k.beende_zug(); gleich([k.voegel.size(), kraft(k)], [4, 8], "Brutzeit"); k = _lege("aufgeplustert"); k._zugende(); gleich(k.h.deckung, 9, "Aufgeplustert"); k = _lege("scharfe_schnaebel", [[3, 0]]); k._zugende(); gleich(schaden(k), 4, "Scharfe Schnaebel"); k = _lege("hegen"); k.beende_zug(); gleich(kraft(k), 7, "Hegen und Pflegen")
	k = _lege("leitvogel", [[3, 0], [2, 0]]); k._zugende(); gleich(schaden(k), 8, "Leitvogel"); k = _lege("trillerpfeife"); k.beende_zug(); gleich(k.h.fluege, 2, "Trillerpfeife"); k = _lege("aufwind"); k.fliege(0, 0); gleich(k.h.deckung, 2, "Aufwind"); k = _lege("sturzflug"); k.fliege(0, 0); gleich(schaden(k), 3, "Sturzflug")
	k = _lege("dirigent"); k.h.fluege = 4; k.fliege(0, 0); k.fliege(0, 1); k.fliege(0, 0); gleich(k.h.licht, 3, "Dirigent wartet"); k.fliege(0, 1); gleich(k.h.licht, 4, "Dirigent"); k = _lege("eingewoehnt", [[2, KF]]); k._zugende(); gleich(kraft(k), 4, "Eingewoehnt"); k = _lege("goldener_kaefig", [[2, KF], [1, KF]]); k._zugende(); gleich(k.h.deckung, 4, "Goldener Kaefig")
	k = _lege("nachtgesang", [[2, KF], [1, KF]]); k._zugende(); gleich(beide(k), 4, "Nachtgesang"); k = _lege("langer_winter", [[2, KF], [1, KF]]); k.fliege(0, 0); gleich(kraft(k), 7, "Langer Winter"); k = _lege("formation"); k.h.fluege = 2; k.fliege(0, 0); gleich(schaden(k), 0, "Einer ist keine Formation"); k.fliege(1, 0); gleich(schaden(k), 3, "Formation")
	k = _lege("wieder_da", [[2, KF]]); k.fliege(0, 0); gleich([k.voegel.size(), kraft(k)], [2, 4], "Wieder da"); k = _lege("rein_raus"); k.h.fluege = 2; k.fliege(0, KF); gleich(schaden(k, 1), 3, "Rein"); k.fliege(0, P); gleich(schaden(k, 1), 6, "und raus")

func _mit(r: String, l := [[3, P], [2, P], [1, P]], o := {}) -> Kampf: return leer(l, {"relikte": [r]}.merged(o))
func _relikte() -> void:
	for a: String in ["schwarm", "lockruf", "kaefig"]: gleich(Relikte.D.keys().filter(func(id: String) -> bool: return Relikte.D[id].ader == a).size(), 8, "8 Relikte " + a)
	var am := func(r: String) -> Kampf: return kampf({"held": "pirmin", "relikte": [r]})
	var k: Kampf = am.call("nistkasten"); gleich([k.voegel.size(), kraft(k)], [4, 4], "Nistkasten"); gleich(kraft(am.call("hirsekolben")), 5, "Hirsekolben"); k = _mit("sepiaschale", [[3, 0]]); k._zugende(); gleich(schaden(k), 4, "Sepiaschale"); k = _mit("eierkarton"); k.zug = 2; k.beende_zug(); gleich([k.voegel.size(), kraft(k)], [4, 7], "Eierkarton")
	k = _mit("daunenkissen"); k._zugende(); gleich(k.h.deckung, 11, "Daunenkissen"); k = _mit("beringungszange"); k.neuer_vogel(1); gleich(k.h.deckung, 5, "Beringungszange"); k = _mit("vogelkralle"); k.schade(0, 999); gleich(kraft(k), 7, "Vogelkralle"); k = _mit("spiegelchen", [[1, 0]]); k.picke(0, 7); gleich(schaden(k, 1), 0, "Spiegelchen wartet"); k.picke(0); gleich(schaden(k, 1), 6, "Spiegelchen")
	gleich(am.call("blechpfeife").h.fluege, 3, "Blechpfeife"); k = _mit("lockfeder"); k.fliege(0, 0); gleich(k.h.deckung, 1, "Lockfeder"); k = _mit("windfahne"); k.zug = 2; k.beende_zug(); gleich(k.h.fluege, 4, "Windfahne"); k = _mit("gummiring"); k.h.fluege = 3; k.fliege(0, 0); k.fliege(1, 0); gleich(beide(k), 0, "Gummiring wartet"); k.fliege(2, 0); gleich(beide(k), 6, "Gummiring")
	k = _mit("landekreuz"); k.fliege(0, 1); gleich(schaden(k, 1), 2, "Landekreuz"); k = _mit("zugseil"); k.h.fluege = 6; for i in 6: k.fliege(0, i % 2)
	gleich(k.h.licht, 4, "Zugseil"); k = _mit("notenblatt"); k.h.fluege = 4; for i in 4: k.fliege(0, i % 2)
	gleich(k.hand.size(), 1, "Notenblatt"); k = _mit("wetterhahn", [[1, KF]]); k._zugende(); gleich(k.h.deckung, 4, "Wetterhahn"); k = _mit("wetterhahn", [[1, KF]]); k.h.fluege = 0; k._zugende(); gleich(k.h.deckung, 0, "Wetterhahn ohne Flug")
	k = am.call("samtdecke"); gleich([k.zahl_auf(KF), kraft(k), k.voegel[0].kraft], [1, 5, 3], "Samtdecke"); k = _mit("futternapf", [[1, KF]]); k.zug = 2; k.beende_zug(); gleich(kraft(k), 4, "Futternapf"); k = _mit("tuerglocke", [[1, KF]]); k.fliege(0, P); gleich([schaden(k), schaden(k, 1)], [5, 5], "Tuerglocke"); k = _mit("vorhaengeschloss"); k.fliege(0, KF); gleich(k.h.deckung, 3, "Vorhaengeschloss")
	k = _mit("zeitungspapier", [[1, KF], [1, KF], [1, KF]]); k._zugende(); gleich(k.h.deckung, 5, "Zeitungspapier"); k = _mit("schaukel", [[1, KF]]); k._zugende(); gleich(beide(k), 4, "Schaukel"); k = _mit("leiterchen", [[1, KF], [1, KF], [1, KF]]); k.fliege(0, 0); gleich([k.h.licht, k.hand.size()], [4, 1], "Leiterchen"); k = _mit("leiterchen", [[1, KF], [1, KF]]); k.fliege(0, 0); gleich(k.h.licht, 3, "Zwei sind zu wenig")
	k = _mit("zweiter_boden", [[1, KF]]); gleich(k.kaefig_platz(), 7, "Zweiter Boden"); k.zug = 2; k.beende_zug(); gleich(kraft(k), 3, "und waechst schneller")
	for r: String in Relikte.D: if Relikte.D[r].ader in Helden.D.pirmin.adern: ok(Patina.EINS.has(r) and Patina.ZWEI.has(r), "Patina fuer " + r)

func _schluss() -> void:
	var s := func(id: String, l := [[3, P], [2, P], [1, P]]) -> Kampf: return leer(l, {"schluss": id})
	var k := kampf({"held": "pirmin", "schluss": "schwarm"}); gleich([k.voegel.size(), kraft(k)], [4, 6], "Ein Nest mehr"); k = s.call("schwarm2", [[3, 0]]); k._zugende(); gleich(schaden(k), 4, "Harte Schnaebel"); gleich(kampf({"held": "pirmin", "schluss": "lockruf"}).h.fluege, 2, "Offener Himmel"); k = s.call("lockruf2"); k.fliege(0, 0); gleich(schaden(k), 3, "Im Vorbeiflug")
	k = s.call("kaefig", [[2, KF]]); k._zugende(); gleich(kraft(k), 4, "Gutes Futter"); k = s.call("kaefig2", [[2, KF], [1, KF]]); k.fliege(0, 0); gleich(schaden(k), 3, "Angelehnte Tuer")

func _trink(id: String) -> Kampf: var k := voll({"traenke": [id]}); ok(k.trinke(0, 0), id); return k
func _traenke() -> void:
	var k := _trink("vogelbeerschnaps"); gleich([k.voegel.size(), kraft(k)], [6, 12], "Vogelbeerschnaps"); gleich(kraft(_trink("eierlikoer")), 16, "Eierlikoer"); k = _trink("anisette"); gleich([schaden(k), schaden(k, 1)], [10, 4], "Anisette"); k = _trink("pfefferminz"); gleich([k.h.fluege, k.hand.size()], [5, 3], "Pfefferminzgeist"); gleich(schaden(_trink("federwasser")), 22, "Federwasser")
	k = _trink("luftikus"); gleich([schaden(k), k.zahl_auf(0)], [4, 2], "Luftikus"); gleich(kraft(_trink("lebertran")), 14, "Lebertran"); k = _trink("tueroeffner"); gleich([schaden(k), k.zahl_auf(0)], [9, 3], "Tueroeffner"); k = _trink("schlummertrunk"); gleich([k.zahl_auf(KF), k.h.deckung], [4, 10], "Schlummertrunk")

func _geaeder() -> void:
	var g := func(id: String) -> Dictionary: return {"quellen": [Geaeder.D[id]], "held": "pirmin"}
	var v := [[3, P], [2, P], [1, P]]
	for a: String in ["schwarm", "lockruf", "kaefig"]: for st in range(1, 5): ok(Geaeder.knoten(a, st).size() == (2 if st in [2, 4] else 1), "Knoten %s %d" % [a, st])
	gleich(kraft(kampf(g.call("schwarm_1"))), 4, "Gut gefuettert"); var k := leer(v, g.call("schwarm_2a")); k.neuer_vogel(1); gleich(k.h.deckung, 3, "Dichtes Gefieder"); k = leer(v, g.call("schwarm_2b")); k.neuer_vogel(1); gleich(beide(k), 4, "Hungrige Neue"); gleich(kampf(g.call("schwarm_4a")).voegel.size(), 4, "Noch ein Kueken"); k = leer(v, g.call("schwarm_4b")); k.schade(0, 999); gleich(kraft(k), 7, "Aasfresser")
	gleich(kampf(g.call("lockruf_1")).h.fluege, 2, "Erster Pfiff"); k = leer(v, g.call("lockruf_2a")); k.fliege(0, 0); gleich(k.h.deckung, 1, "Leise Landung"); k = leer(v, g.call("lockruf_2b")); k.fliege(0, 0); gleich(schaden(k), 1, "Harte Landung"); k = leer(v, g.call("lockruf_4a")); k.zug = 2; k.beende_zug(); gleich(k.h.fluege, 3, "Guter Wind"); k = leer([[1, KF]], g.call("lockruf_4b")); k._zugende(); gleich(k.h.deckung, 3, "Sitz")
	k = kampf(g.call("kaefig_1")); gleich([k.zahl_auf(KF), kraft(k), k.voegel[2].kraft], [1, 4, 1], "Schon zugedeckt"); k = leer(v, g.call("kaefig_2a")); k.fliege(0, KF); gleich(k.h.deckung, 2, "Dicke Staebe"); k = leer([[1, KF]], g.call("kaefig_2b")); k.fliege(0, P); gleich(schaden(k, 1), 3, "Quietschende Tuer")
	k = leer([[1, KF]], g.call("kaefig_4a")); k.zug = 2; k.beende_zug(); gleich(kraft(k), 3, "Volle Naepfe"); k = leer([[1, KF]], g.call("kaefig_4b")); k.fliege(0, P); gleich(k.hand.size(), 1, "Alle auf einmal")
	for q: Array in [["schwarm_3", "neuzugang"], ["lockruf_3", "pfiff"]]: ok(Pirmin.START.has(q[1]) and Geaeder.D[q[0]].scharf == [q[1]], "Geschaerfte Startkarte " + q[1])

func _stand() -> void:
	var k := voll(); k.hand[0]["sang"] = 4; k.voegel[1] = {"wer": 1, "kraft": 2, "ort": Schwarm.KARTE, "karte": 201}; var x := Kampf.laden(k.sichern()); gleich([x.voegel, x.gefangen, x.h.umgesetzt, x.gegner[0].voegel, x.vogel_auf(201)], [k.voegel, k.gefangen, 2, 1, 1], "Gespeichert und geladen")
	x = k.kopie(1); x.fliege(0, 1); x.fange(0); x._zugende(); gleich([k.zahl_auf(0), k.voegel[0].kraft, k.hand[0].sang, k.gefangen.size()], [1, 3, 4, 1], "Eine Kopie ruehrt das Original nicht an")
	# Angezeigter Schaden und angezeigte Deckung sind echt
	for id: String in Pirmin.KARTEN:
		k = voll(); k.h.wucht = 2; var kk := c(id, 5); kk["sang"] = 3; k.hand = [kk]; var w := Blatt.werte(kk).merged(k.live(kk, 0), true); var haupt := Blatt.haupt(kk); if not haupt in ["s", "d"] or not id in ["stockhieb", "kragen_hoch", "schwere_stange", "lederhandschuh", "kaefigstoss", "hin_und_her", "decke_drueber", "herpfeifen", "kommt_noch_einer", "leimrute", "fliegender_wechsel"]: continue
		k.spiele(0, 0); gleich(schaden(k) if haupt == "s" else k.h.deckung, w[haupt], "Anzeige " + id)

## Kein Zug wird endlos, auch nicht mit lauter Karten, die nachlegen, und genug Fluegen
func _ketten() -> void:
	var laengster := 0
	for s in 60:
		var z := RandomNumberGenerator.new(); z.seed = s; var alle := Pirmin.KARTEN.keys() + Fuer_alle.KARTEN.keys(); var deck := []; for i in 14: deck.append(c(alle[z.randi_range(0, alle.size() - 1)], i, true))
		for id: String in ["dirigent", "zugvoegel", "zungenschnalzen", "wachabloesung", "fliegender_wechsel", "feder_am_hut"]: deck.append(c(id, deck.size(), true))
		var k := kampf({"held": "pirmin", "deck": deck, "relikte": ["zugseil", "notenblatt", "leiterchen"], "schluss": "lockruf2", "gegner": ["puppe", "puppe"], "saat": s}); _antworte(k)
		for zug in 6:
			var n := 0
			while n < 200 and k.ausgang == "":
				k.gegner[0].leben = 200; k.gegner[1].leben = 200; var o := []; for i in k.hand.size(): if k.kann(i): o.append(i)
				var v := z.randi_range(0, k.voegel.size() - 1); if k.kann_fliegen() and z.randf() < 0.6: k.fliege(v, [0, 1, P, KF][z.randi_range(0, 3)]); n += 1; continue
				if o.is_empty(): break
				ok(k.spiele(o[z.randi_range(0, o.size() - 1)], 1), "gespielt"); _antworte(k); n += 1
			ok(n < 200, "Endloser Zug bei Saat %d" % s); laengster = maxi(laengster, n); k.beende_zug(); _antworte(k)
	print("laengster Zug: ", laengster)
func _antworte(k: Kampf) -> void: while not k.wahl.is_empty(): if not k.loese_wahl(range(k.wahl[0].max)): ok(false, "Antwort auf " + k.wahl[0].was); return
