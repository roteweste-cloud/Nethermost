extends Kampfpruefer
## Alle neuen Relikte, Herzstuecke und Traenke, jedes einmal nachgerechnet
func _init() -> void: puppen(); _risse(); _allgemein(); _herzen(); _traenke(); _im_lauf(); fertig("vorrat")
func zuege(k: Kampf, n: int) -> void: for i in n: k.beende_zug()

func _risse() -> void:
	var k := lage({"relikte": ["echolot"]}); karte(k, "durchbruch"); gleich([k.gegner[0].risse, k.gegner[1].risse], [2, 2], "Echolot"); k = lage({"relikte": ["diamantspitze"]}); karte(k, "durchbruch"); gleich(200 - k.gegner[0].leben, 54, "Diamantspitze")
	k = kampf({"relikte": ["wuenschelrute"]}); zuege(k, 2); gleich([k.zug, k.gegner[1].risse], [3, 5], "Wuenschelrute"); k = lage({"relikte": ["kittmesser"]}); karte(k, "durchbruch"); gleich(k.h.licht, 2, "Kittmesser ab 9 Rissen"); k = lage({"relikte": ["kittmesser"]}); k.gegner[0].risse = 8; karte(k, "durchbruch"); gleich(k.h.licht, 1, "Kittmesser unter 9")
	k = lage({"relikte": ["wasserwaage"], "gegner": ["schlaeger"], "schluss": "stuetzen"}); k.beende_zug(); gleich(k.stuetzen, [2, 4, 5], "Wasserwaage faengt 5 von 10 ab"); k = lage({"relikte": ["harztopf"], "schluss": "stuetzen"}); zuege(k, 2); gleich(k.stuetzen, [12, 9, 10], "Harztopf im dritten Zug")
	k = lage({"relikte": ["bleistift"], "schluss": "stuetzen"}); k.beende_zug(); gleich(k.stuetzen, [7, 6, 5], "Zimmermannsbleistift"); k = lage({"relikte": ["nagelbrett"], "gegner": ["schlaeger"]}); k.beende_zug(); gleich(200 - k.gegner[0].leben, 5, "Nagelbrett")
	k = lage({"relikte": ["blasrohr"], "gegner": ["puppe"]}); k.zieh.append(Ader.STAUB); k.ziehe(1); gleich(200 - k.gegner[0].leben, 3, "Blasrohr"); k = lage({"relikte": ["russbrille"]}); k.verpuffe(); gleich(k.hand.size(), 2, "Russbrille"); k = lage({"relikte": ["goldsieb"]}); k.verpuffe(); gleich(k.h.deckung, 6, "Goldsieb")
	k = kampf({"relikte": ["zunderdose"]}); zuege(k, 2); gleich([Ader.staub_in(k.hand), k.h.licht], [2, 4], "Zunderdose")
func _allgemein() -> void:
	var deck := []; for i in 20: deck.append(Blatt.neu("ducken", i))
	gleich([kampf({"relikte": ["grubenfahne"]}).h.wucht, kampf({"relikte": ["grubenfahne"], "art": "brocken"}).h.wucht], [0, 2], "Grubenfahne"); var k := kampf({"relikte": ["hufeisen", "spiegel"]}); gleich([k.gegner[0].muerbe, k.gegner[1].blendung], [2, 1], "Hufeisen und Spiegel")
	k = kampf({"relikte": ["wecker"], "deck": deck}); k.beende_zug(); gleich([k.h.licht, k.hand.size()], [4, 6], "Wecker im zweiten Zug"); k.beende_zug(); gleich([k.h.licht, k.hand.size()], [3, 5], "danach nicht mehr"); k = kampf({"relikte": ["sanduhr"]}); zuege(k, 3); gleich(k.h.wucht, 0, "Sanduhr noch nicht"); k.beende_zug(); gleich(k.h.wucht, 3, "Sanduhr")
	k = lage({"relikte": ["taschenmesser"]}); karte(k, "hauen", false, 1); karte(k, "hauen", false, 1); gleich(200 - k.gegner[1].leben, 17, "Taschenmesser"); k = lage({"relikte": ["spieluhr"]}); for i in 9: k.h.licht = 1; karte(k, "ducken")
	gleich(k.h.licht, 1, "Spieluhr bei der neunten Karte"); k = lage({"relikte": ["schnuersenkel"]}); for i in 6: k.h.licht = 1; karte(k, "ducken")
	gleich(k.hand.size(), 4, "Schnuersenkel bei der fuenften Karte"); k = lage({"relikte": ["fingerhut"]}); for i in 4: k.h.licht = 1; karte(k, "ducken")
	gleich(k.h.deckung, 30, "Fingerhut"); k = lage({"relikte": ["glocke"]}); for i in 9: k.h.licht = 1; karte(k, "hauen", false, 1)
	gleich(200 - k.gegner[1].leben, 70, "Glocke: Der neunte Angriff zaehlt doppelt"); k = lage({"relikte": ["kohlestift"]}); karte(k, "ausholen"); karte(k, "ducken"); gleich(k.h.deckung, 10, "Kohlestift"); k = lage({"relikte": ["notizbuch"]}); karte(k, "zimmerung"); gleich(k.hand.size(), 4, "Notizbuch")
	k = lage({"relikte": ["zigarrenkiste"]}); karte(k, "lampe"); karte(k, "zimmerung"); gleich(k.h.deckung, 5, "Zigarrenkiste, nicht bei Schichten"); k = lage({"relikte": ["kartenspiel"]}); k.zieh = []; k.ziehe(1); gleich(k.h.deckung, 6, "Speckiges Kartenspiel")
	k = lage({"relikte": ["schutzbrief"], "gegner": ["schlaeger", "schlaeger"]}); k.stuetzen.clear(); k.beende_zug(); gleich(k.h.leben, 50 - 10 - 6, "Schutzbrief"); k = lage({"relikte": ["stacheldraht"], "gegner": ["schlaeger"]}); k.beende_zug(); gleich(200 - k.gegner[0].leben, 2, "Stacheldraht")
	k = lage({"relikte": ["stoffpuppe"]}); k.schade(0, 999); gleich([k.h.licht, k.hand.size()], [4, 4], "Stoffpuppe"); k = lage({"relikte": ["steppdecke"]}); k.h.leben = 36; k.beende_zug(); gleich(k.h.deckung, 5, "Steppdecke bei halbem Leben"); k = lage({"relikte": ["steppdecke"]}); k.beende_zug(); gleich(k.h.deckung, 0, "Steppdecke darueber")
	k = lage({"relikte": ["murmel"]}); k.hand = []; k.beende_zug(); gleich(k.hand.size(), 6, "Glasmurmel"); k = lage({"relikte": ["laternenglas"], "gegner": ["schlaeger"]}); k.stuetzen.clear(); k.beende_zug(); gleich(k.h.leben, 45, "Laternenglas")
	k = lage({"relikte": ["waermflasche"]}); k.h.klamm = 2; k.h.frost = 2; k.beende_zug(); gleich([k.hand.size(), k.hand.any(func(c: Dictionary) -> bool: return c.has("eis"))], [5, false], "Waermflasche"); k = lage({"relikte": ["besen"]}); k.zieh.append(Ader.SCHUTT); k.ziehe(1); gleich([k.hand.size(), k.hand.has(Ader.SCHUTT)], [4, false], "Besen")
	gleich(kampf({"relikte": ["steckbrief"], "art": "brocken"}).gegner[0].leben, 168, "Steckbrief")
func _herzen() -> void:
	gleich([kampf({"relikte": ["herz_maschine"]}).h.licht, kampf({"relikte": ["herz_maschine"]}).gegner[0].wucht], [4, 1], "Maschinenherz"); ok(kampf({"relikte": ["herz_blind"]}).m("blind", false), "Blindes Herz")
	var deck := []; for i in 20: deck.append(Blatt.neu("ducken", i))
	var k := kampf({"relikte": ["herz_flink"], "deck": deck}); gleich(k.hand.size(), 7, "Flatterndes Herz"); k = kampf({"relikte": ["herz_wut"]}); gleich([k.h.wucht, k.h.muerbe], [3, 2], "Kochendes Herz"); k = kampf({"relikte": ["herz_feuer"]}); gleich([200 - k.gegner[1].leben, k.h.zehrung], [6, 4], "Brennendes Herz")
	k = kampf({"relikte": ["herz_glatt"]}); gleich((k.hand + k.zieh).count(Ader.SCHUTT), 3, "Geschliffenes Herz")
func _trink(id: String, o := {}) -> Kampf: var k := lage(o.merged({"traenke": [id]})); ok(k.trinke(0, 0), id + " laesst sich trinken"); gleich([k.traenke.size(), k.h.licht >= 3], [0, true], id + " kostet kein Licht"); return k
func _traenke() -> void:
	var soll := {"feuerwasser": {"s0": 16, "s1": 13}, "schlagpatrone": {"s0": 24}, "eisenbier": {"d": 15}, "kraeuterbitter": {"hp": 64}, "lampenoel": {"l": 5}, "kaffee": {"hk": 3}, "kraftbruehe": {}, "pressluft": {}, "zielwasser": {}, "nebel": {}, "quecksilber": {}, "stilles_wasser": {"d": 8}, "steinsalz": {"hp": 54},
		"flaschenpost": {"hk": 2}, "schlafmohn": {}, "bernsteintropfen": {}, "goldrausch": {}, "erinnerungstropfen": {}, "scheidewasser": {"r0": 18}, "rissige_flasche": {"r0": 14, "r1": 5}, "koenigswasser": {"s0": 27}, "baumharz": {"st": [13, 10, 11]}, "fichtennadelsud": {"st": [7, 12, 5, 8]}, "leim": {"st": [10, 7, 8]},
		"kohlenwasser": {"hs": 6, "l": 4}, "zuendpulver": {"s0": 30, "s1": 27, "hs": 0}, "blasebalg": {"hs": 5, "as": 0}}
	gleich(Traenke.D.size(), 56, "Zahl der Traenke")
	for id: String in Traenke.D:
		ok(not "{" in Traenke.text(id) and Traenke.text(id).length() < 125, "Text " + id)
		if Traenke.D[id].get("von_selbst", false) or Traenke.D[id].get("ader", "") in Helden.D.jost.adern + Helden.D.hedwig.adern + Helden.D.pirmin.adern: continue      # Die pruefen jost.gd, hedwig.gd und pirmin.gd
		if id == "streichholz": var s := lage({"traenke": [id]}); s.trinke(0); gleich(s.ausgang, "sieg", "Streichholz"); continue
		ok(soll.has(id), "Trank ohne Test: " + id); gleich(mess(_trink(id)), GRUND_TRANK.merged(soll[id], true), id)
	gleich(_trink("kraftbruehe").h.wucht, 2, "Kraftbruehe"); gleich(_trink("pressluft").h.wucht_zug, 5, "Pressluft"); gleich(_trink("zielwasser").h.echo, 1, "Zielwasser"); gleich(_trink("nebel").gegner[1].blendung, 2, "Nebel"); gleich(_trink("quecksilber").gegner[1].muerbe, 3, "Quecksilber")
	gleich(_trink("schlafmohn").gegner[0].starr, 1, "Schlafmohn"); gleich(_trink("goldrausch").h.beute, 45, "Goldrausch"); gleich(_trink("steinsalz").h.max, 76, "Steinsalz"); ok(_trink("leim").m("splittert_nie", false), "Leim");
	var k := lage({"traenke": ["stilles_wasser"]}); k.h.zehrung = 5; k.h.rost = 0; k.h.muerbe = 2; k.trinke(0); gleich([k.h.zehrung, k.h.muerbe], [0, 0], "Stilles Wasser reinigt"); k = lage({"traenke": ["baumharz"]}); k.stuetzen.clear(); k.trinke(0); gleich(k.stuetzen, [12], "Baumharz ohne Stuetze")
	k = lage({"traenke": ["lebenswasser"]}); ok(not k.kann_trinken(0), "Lebenswasser trinkt man nicht"); k.verliere(99); gleich([k.h.leben, k.ausgang, k.traenke.size()], [21, "", 0], "Lebenswasser"); k.verliere(99); gleich(k.ausgang, "tod", "nur einmal")
	gleich([Traenke.werte("feuerwasser", 3).s, Traenke.werte("lampenoel", 3).n, Traenke.werte("feuerwasser", 1, 50).s], [22, 2, 20], "Traenke wachsen mit der Sohle"); k = lage({"traenke": ["eisenbier"], "relikte": ["messbecher", "korkenzieher", "feldflasche"]}); k.trinke(0); gleich([k.h.deckung, k.h.leben, k.hand.size()], [23 + 5, 54, 4], "Messbecher, Korkenzieher, Feldflasche")
	k = lage({"traenke": ["schlagpatrone"]}); k.gegner[0].leben = 0; ok(not k.trinke(0, 0) and k.traenke.size() == 1, "Kein Ziel, kein Schluck")
const GRUND_TRANK := {"s0": 0, "s1": 0, "r0": 9, "r1": 0, "st": [7, 4, 5], "d": 0, "l": 3, "hs": 3, "as": 2, "hk": 0, "raus": 0, "hp": 50}
func _im_lauf() -> void:
	var l := Lauf.neu(3); gleich(l.guertel(), 3, "Drei Plaetze"); for t in ["kaffee", "nebel", "kaffee"]: ok(l.nimm_trank(t), "Platz")
	ok(not l.nimm_trank("nebel"), "voll"); ok(l.nimm_trank("eisenbier", 0) and l.traenke[0] == "eisenbier", "tauschen"); l.nimm_relikt("guertel"); gleich([l.guertel(), l.traenke.size()], [5, 4], "Breiter Guertel"); l.giesse_weg(0); gleich(l.traenke.size(), 3, "weggegossen")
	l.phase = "beute"; l.angebot = {"trank": "nebel"}; ok(l.nimm_beutetrank() and not l.nimm_beutetrank(), "Trank aus der Beute"); l = Lauf.neu(3); l.nimm_relikt("blechschwein"); gleich(l.lohn, 190, "Blechschwein"); l.nimm_relikt("feile"); gleich(l.deck.filter(func(c: Dictionary) -> bool: return c.plus).size(), 3, "Feile"); l.leben = 20; l.nimm_relikt("schwarzbrot"); gleich([l.leben, l.leben_max], [46, 82], "Schwarzbrot")
	l.nimm_relikt("herz_hohl"); gleich([l.leben_max >= 64, l.relikte.size()], [true, 7], "Hohles Herz"); l = Lauf.neu(3); l.nimm_relikt("herz_ruhlos"); ok(not l.kann_rasten(), "Ruheloses Herz"); l.nimm_relikt("herz_stein"); gleich([l.leben_max, l.lauf_wert("rast_p")], [106, -50], "Steinernes Herz"); l.nimm_relikt("herz_glatt"); ok(l.deck.all(func(c: Dictionary) -> bool: return c.plus), "alles geschaerft")
	var n := 0
	for s in 300: var q := Lauf.neu(s); q.phase = "weg"; q.gehe(q.moeglich()[0]); if q.phase == "kampf": var k := q.beginne_kampf(true); k.ausgang = "sieg"; q.beende_kampf(k); n += 1 if q.angebot.has("trank") else 0
	print("   Traenke nach 300 ersten Kaempfen: ", n); ok(n > 60 and n < 150, "Traenke nicht zu selten und nicht zu oft")
