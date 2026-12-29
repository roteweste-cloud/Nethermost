extends Kampfpruefer
## Alle Gebiete, jede Aktion jedes Gegners, alle Zustaende. Dazu die Regel: Gegner haben nichts, was nur eine einzelne Figur trifft.

## Was Gegner duerfen. Steht hier etwas Neues, muss es jede Figur treffen koennen (keine Aktion gegen Risse, Stuetzen oder Staub).
const ERLAUBT := ["hieb", "saugt", "platzt", "laedt", "panzer", "panzer_alle", "wucht", "wucht_alle", "heilen", "heilen_alle", "schutt", "zehrung", "muerbe", "blendung", "klamm", "dunkel", "frost", "rost", "ruf", "nimmt", "flieht", "stiehlt", "anprobe", "befehl"]
const EIGEN := ["klopfen", "gehoer", "dreht", "stempelt", "dornen", "schuppen", "kruste", "waechst", "trauer", "nebel", "hoechstens", "kehrt_wieder"]
func _init() -> void: puppen(); _gebiete(); _haerte(); _aktionen(); _besondere(); _zustaende(); fertig("gegner")

func _gebiete() -> void:
	var n := 0; var genutzt := {}
	for q: String in Zonen.LISTE:
		gleich([Zonen.gruppen(q, "brocken").size(), Zonen.gruppen(q, "waechter").size()], [3, 3], "Brocken und Waechter: " + q); ok(Zonen.gruppen(q, "leicht").size() >= 7 and Zonen.gruppen(q, "schwer").size() >= 12, "genug Gruppen: " + q)
		for art in ["leicht", "schwer", "brocken", "waechter"]: for g: Array in Zonen.gruppen(q, art): for id: String in g: ok(Gegner.D.has(id) and Zonen.von(id) == q, "%s gehoert zu %s" % [id, q]); genutzt[id] = true
	var alle := Zonen.alle_gegner(); n = alle.size(); gleich(n, 70, "Zahl der Gegner")
	for id: String in alle: for z: String in alle[id].zuege: for t: Array in alle[id].zuege[z].tun: if t[0] == "ruf": genutzt[t[1]] = true
	for id: String in alle: ok(genutzt.has(id), id + " kommt vor")
	var w := RandomNumberGenerator.new(); w.seed = 3; var jetzt := "alter_mann"
	for s in range(2, 60): var neu := Zonen.naechste(s, jetzt, w); ok(neu != jetzt and (s > 4 or neu == Zonen.LISTE[s - 1]), "Gebiet auf Sohle %d" % s); jetzt = neu

## Haerte je Kampfart: Brocken sind viel mehr als ein normaler Kampf, und jeder hat unter der Haelfte einen Zug, den er vorher nie macht
func _haerte() -> void:
	for i in 2: ok(Tiefe.ART.leicht[i] <= Tiefe.ART.kampf[i] and Tiefe.ART.kampf[i] * 1.1 < Tiefe.ART.brocken[i] and Tiefe.ART.probe[i] <= Tiefe.ART.leicht[i], "Reihenfolge der Haerte %d" % i)
	for q: String in Zonen.LISTE: for g: Array in Zonen.gruppen(q, "brocken"):
		var d: Dictionary = Gegner.D[g[0]]; ok(d.has("wut") and d.wut.any(func(z: String) -> bool: return not z in d.get("folge", []) + d.get("wahl", {}).keys()), "%s hat eine Wutphase mit eigenem Zug" % g[0])
		var k := lage({"gegner": g, "haerte": "brocken", "saat": 5}); var n := lage({"gegner": g, "saat": 5}); gleich([k.gegner[0].max, k.hieb(k.gegner[0], 20)], [roundi(n.gegner[0].max * Tiefe.art_leben("brocken")), roundi(20 * Tiefe.art_schaden("brocken"))], g[0] + " ist haerter")
		k.gegner[0].leben = k.gegner[0].max / 2; k.h.leben = 1000; k.beende_zug(); gleich([k.gegner[0].wut, k.gegner[0].absicht], [true, d.wut[0]], g[0] + " wird wuetend")
	var l := Lauf.neu(4, {}); l.etage = 2; gleich([l.haerte("kampf"), l.haerte("brocken"), l.haerte("waechter")], ["leicht", "brocken", "waechter"], "Anfang der Sohle"); l.etage = 3; gleich(l.haerte("kampf"), "kampf", "Danach wird es ernst")
	gleich(Lauf.neu(4, {}, {"probe": true}).haerte("waechter"), "probe", "Die Probeschicht ist milder")

## Jede Aktion einzeln, der Schaden muss zur gezeigten Absicht passen
func _aktionen() -> void:
	for id: String in Zonen.alle_gegner():
		var d: Dictionary = Gegner.D[id]; var folge: Array = d.get("folge", []) + d.get("wut", []) + (d.wahl.keys() if d.has("wahl") else []); if d.has("start"): folge.append(d.start)
		for q: String in d.get("eigen", {}): ok(q in EIGEN, "%s: Eigenheit %s" % [id, q])
		for t: Array in d.get("tod", []) + (d.takt[1] if d.has("takt") else []): ok(t[0] in ERLAUBT, "%s: %s" % [id, t[0]])
		for a: String in d.zuege: ok(a in folge, "%s nutzt %s" % [id, a])
		for a: String in folge:
			ok(d.zuege.has(a), "%s kennt %s" % [id, a]); for t: Array in d.zuege[a].tun: ok(t[0] in ERLAUBT, "%s: %s" % [id, t[0]])
			for wie: Dictionary in [{}, {"haerte": "brocken", "sohle": 3}, {"haerte": "waechter", "sohle": 2}]:      # so gross die Zahlen auch werden, angezeigt ist, was kommt
				var o := {"gegner": [id]}; o.merge(wie); var k := lage(o); k.stuetzen.clear(); k.gegner[0].absicht = a; var droht := 0
				for x: Array in k.absicht(0).hiebe: droht += x[0] * x[1]
				gleich(k.drohender_schaden(), droht, id + " Drohung"); k.h.leben = 1000; k.h.max = 1000; var verlust := k.drohender_verlust(); k.ereignisse.clear(); k.beende_zug()
				var hiebe := 0; for x: Dictionary in k.ereignisse: if x.art == "hieb": hiebe += x.schaden
				gleich(hiebe, droht, "%s/%s trifft wie angezeigt %s" % [id, a, wie]); gleich(verlust, 1000 - k.h.leben, "%s/%s Verlustanzeige %s" % [id, a, wie]); ok(not k.ereignisse.is_empty(), id)

func _besondere() -> void:
	var k := lage({"gegner": ["russkind", "puppe"]}); k.gegner[0].absicht = "greifen"; k.beende_zug(); k.gegner[0].absicht = "weg"; k.beende_zug(); gleich([k.h.beute, k.lebt(0)], [-12, false], "Russkind flieht mit Lohn")
	k = lage({"gegner": ["russkind"]}); k.gegner[0].absicht = "greifen"; k.beende_zug(); k.schade(0, 99); gleich([k.h.beute, k.ausgang], [0, "sieg"], "Erschlagenes Russkind gibt den Lohn zurueck")
	k = lage({"gegner": ["mottenlampe"]}); k.beende_zug(); gleich(k.gegner.size(), 2, "Mutterlampe ruft"); k = lage({"gegner": ["alter_mann"]}); k.schade(0, 70); k.beende_zug(); gleich([k.gegner[0].wut, k.gegner[0].absicht], [true, "erinnern"], "Wut unter der Haelfte")
	k = lage({"sohle": 2, "gegner": ["foerdermaschine"]}); gleich(k.gegner[0].leben, roundi(154 * Tiefe.leben(2)), "Leben auf Sohle 2"); gleich(k.hieb(k.gegner[0], 20), roundi(20 * Tiefe.schaden(2)), "Schaden auf Sohle 2")
	# Eigenheiten
	k = lage({"gegner": ["leerer_kittel"]}); var voll: int = k.gegner[0].max; k.schade(0, 99); gleich([k.gegner[0].leben, k.ausgang], [voll * 40 / 100, ""], "Kittel steht wieder auf"); k.schade(0, 99); gleich(k.ausgang, "sieg", "aber nur einmal")
	k = lage({"gegner": ["igel"]}); k.stuetzen.clear(); karte(k, "hauen"); gleich(k.h.leben, 47, "Dornen je Treffer"); karte(k, "schlagwetter"); gleich(k.h.leben, 47, "Dornen nur bei Treffern, nicht bei Druckwellen")
	k = lage({"gegner": ["steiger"]}); var vor: int = k.gegner[0].leben; k.schade(0, 10); k.schade(0, 1); gleich(vor - k.gegner[0].leben, 9, "Schuppen nehmen 2 weg, mindestens 1 bleibt")
	k = lage({"gegner": ["sinterkriecher"]}); gleich(k.gegner[0].deckung, 4, "Kruste zu Beginn"); k.gegner[0].absicht = "stich"; k.beende_zug(); gleich(k.gegner[0].deckung, 4, "Kruste waechst nach, haeuft sich aber nicht an")
	k = lage({"gegner": ["karussell"]}); k.beende_zug(); gleich(k.gegner[0].wucht, 2, "Karussell wird schneller"); k = lage({"gegner": ["dachkatze", "dachkatze"]}); k.schade(0, 99); gleich(k.gegner[1].wucht, 2, "Katzen trauern")
	k = lage({"gegner": ["wolkenschaf", "puppe"]}); vor = k.gegner[0].leben; k.schade(0, 9); gleich(vor - k.gegner[0].leben, 5, "Nebel halbiert"); k.gegner[1].leben = 0; k.schade(0, 9); gleich(vor - k.gegner[0].leben, 14, "Allein hilft der Nebel nicht")
	k = lage({"gegner": ["hauskrabbe"]}); vor = k.gegner[0].leben; k.gegner[0].leben = 60; vor = 60; k.schade(0, 39); k.schade(0, 5); gleich(vor - k.gegner[0].leben, 36, "Hoechstens 36 je Zug"); k.beende_zug(); k.gegner[0].deckung = 0; k.schade(0, 5); gleich(vor - k.gegner[0].leben, 41, "im naechsten Zug wieder")
	_stars()
	# Sterben, Takt, Diebe, Platzen
	k = lage({"gegner": ["gasmann", "puppe"]}); k.stuetzen.clear(); k.schade(0, 99); gleich(k.h.leben, 44, "Gasmann platzt"); k = lage({"gegner": ["sporenpilz"]}); k.schade(0, 99); gleich(k.ausgang, "sieg", "Sieg trotz Sporen")
	k = lage({"gegner": ["uhrmann"]}); k.stuetzen.clear(); for i in 5: karte(k, "wegducken")
	gleich([k.h.leben, k.h.deckung], [50, 20], "Fuenf Karten sind frei"); karte(k, "wegducken"); gleich([k.h.leben, k.h.deckung, k.gegner[0].takt], [50, 19, 0], "Die sechste Karte schlaegt die Stunde")
	k = lage({"gegner": ["kraehe"]}); k.ablage = [Blatt.neu("keil", 88)]; k.zieh = [Blatt.neu("ducken", 1)]; k.gegner[0].absicht = "stehlen"; k._gegnerzug(); gleich([k.gegner[0].karten.size(), k.gegner[0].karten[0].nr], [1, 88], "Kraehe schnappt aus der Ablage"); k.schade(0, 99); ok(k.ablage.any(func(c: Dictionary) -> bool: return c.nr == 88), "und gibt es zurueck")
	k = lage({"gegner": ["fallstern", "puppe"]}); k.stuetzen.clear(); k.gegner[0].absicht = "einschlag"; k.beende_zug(); gleich([k.h.leben, k.lebt(0), k.ausgang], [32, false, ""], "Fallstern zerspringt"); k = lage({"gegner": ["fallstern"]}); k.stuetzen.clear(); k.gegner[0].absicht = "einschlag"; k.beende_zug(); gleich(k.ausgang, "sieg", "der letzte beendet den Kampf")
	k = lage({"gegner": ["matrose"]}); k.stuetzen.clear(); k.gegner[0].leben = 10; k.gegner[0].absicht = "wuergen"; k.beende_zug(); gleich([k.h.leben, k.gegner[0].leben], [41, 19], "Matrose saugt"); k = lage({"gegner": ["matrose"]}); k.h.deckung = 99; k.gegner[0].leben = 10; k.gegner[0].absicht = "wuergen"; k.beende_zug(); gleich(k.gegner[0].leben, 10, "Deckung verhindert das Saugen")

## Die Regeln, die nur je einer hat
func _stars() -> void:
	# Haustuer: zu laesst sie 4 je Treffer durch, das dritte Klopfen oeffnet sie bis zum Zugende
	var k := lage({"gegner": ["haustuer", "puppe"]}); k.gegner[0].leben = 100; k.gegner[0].max = 100; k.schade(0, 30); k.schade(0, 3); gleich([100 - k.gegner[0].leben, k.gegner[0].klopf, k.gegner[0].offen], [7, 2, false], "Zweimal geklopft"); k.schade(0, 10); gleich([100 - k.gegner[0].leben, k.gegner[0].offen], [27, true], "Beim dritten Mal offen, doppelter Schaden"); k.beende_zug(); gleich([k.gegner[0].klopf, k.gegner[0].offen], [0, false], "Sie faellt wieder zu")
	k = lage({"gegner": ["haustuer", "puppe"]}); k.schade(0, 9); k.beende_zug(); gleich(k.gegner[0].klopf, 1, "Klopfen zaehlt ueber den Zug hinaus")
	# Kittel: traegt die letzte Karte
	k = lage({"gegner": ["leerer_kittel", "puppe"]}); k.stuetzen.clear(); k.gegner[0].absicht = "aermel"; gleich(k.absicht(0), {"hiebe": [], "sonst": ["panzer"]}, "Ohne Karte nur Panzer"); karte(k, "hauen", false, 1); gleich(k.absicht(0).hiebe, [[7, 1, "hieb"]], "Hauen passt"); karte(k, "eine_karte", false, 1); k.h.licht = 3; karte(k, "eine_karte", false, 1); gleich(k.absicht(0).hiebe[0][0], 14, "hoechstens 14"); karte(k, "wegducken"); gleich(k.absicht(0).sonst, ["panzer"], "Handgriff wird Panzer"); k.beende_zug(); gleich([k.h.leben, k.gegner[0].deckung], [50, 8], "und so geschieht es")
	# Grubenpferd: hoert jede Karte
	k = lage({"gegner": ["grubenpferd"]}); k.stuetzen.clear(); k.gegner[0].absicht = "durchgehen"; gleich(k.absicht(0).hiebe[0][0], 14, "Stille"); karte(k, "steinwurf"); karte(k, "steinwurf"); gleich([k.absicht(0).hiebe[0][0], k.drohender_verlust()], [18, 18], "Zwei Karten, vier Schaden mehr"); k.beende_zug(); gleich(k.h.leben, 32, "Durchgehen")
	# Steiger: zeigt auf eine Karte
	for folgt in [true, false]:
		k = kampf({"gegner": ["steiger"], "deck": [Blatt.neu("ducken", 1), Blatt.neu("hauen", 2), Blatt.neu("steinwurf", 3)]}); var n := -1; for i in k.hand.size(): if k.hand[i].has("befehl"): n = i
		ok(n >= 0 and not k.gegner[0].gehorcht and k.absicht(0).hiebe == [[8, 3, "hieb"]], "Er zeigt auf eine Karte"); if folgt: k.spiele(n, 0); gleich(k.absicht(0).hiebe, [[8, 1, "hieb"]], "Gehorcht")
		k.h.deckung = 0; k.beende_zug(); gleich([k.h.leben, (k.hand + k.zieh + k.ablage).filter(func(c: Dictionary) -> bool: return c.has("befehl")).size()], [42 if folgt else 26, 1], "Steiger " + str(folgt))
	k = lage({"gegner": ["steiger"]}); k.gegner[0].gehorcht = false; k.zieh = []; k.ablage = []; k.hand = []; k._zeige_auf_karten(); ok(k.gegner[0].gehorcht, "Ohne Karte kein Befehl")
	# Karussell: jede Karte dreht
	k = lage({"gegner": ["karussell"]}); var folge := []; for i in 4: folge.append(k.gegner[0].absicht); karte(k, "wegducken")
	gleich([folge, k.gegner[0].absicht], [["drehen", "schneller", "abwurf", "leer"], "drehen"], "Vier Pferde"); k = lage({"gegner": ["karussell"]}); for i in 3: karte(k, "wegducken")
	gleich([k.drohender_schaden(), k.absicht(0)], [0, {"hiebe": [], "sonst": ["wucht"]}], "Ein Pferd ist leer"); k.beende_zug(); gleich([k.h.leben, k.gegner[0].wucht], [50, 6], "Es dreht sich weiter und holt Schwung")
	# Buergermeister: stempelt je Zug eine Karte
	k = kampf({"gegner": ["buergermeister"], "deck": [Blatt.neu("ducken", 1), Blatt.neu("ducken", 2)]}); var n := -1; for i in k.hand.size(): if k.hand[i].has("stempel"): n = i
	ok(n >= 0, "Eine Karte ist ungueltig"); k.spiele(1 - n); gleich(k.h.leben, 50, "Die andere kostet nichts"); k.spiele(0); gleich([k.h.leben, k.ablage.any(func(c: Dictionary) -> bool: return c.has("stempel"))], [46, false], "Ungueltig gespielt")
func _zustaende() -> void:
	var k := lage(); k.h.zehrung = 6; k.beende_zug(); gleich([k.h.leben, k.h.zehrung], [44, 4], "Zehrung"); k.beende_zug(); k.beende_zug(); k.beende_zug(); gleich([k.h.leben, k.h.zehrung], [37, 0], "Zehrung laeuft aus: 6, 4, 2, 1")
	k = lage(); k.h.rost = 1; k.decke(9); k.decke(9); gleich(k.h.deckung, 14, "Rost halbiert einmal"); k = lage(); k.h.frost = 2; k.beende_zug(); var eis := k.hand.filter(func(c: Dictionary) -> bool: return c.has("eis")).size(); gleich([eis, k.h.frost], [2, 0], "Frost"); k.beende_zug(); ok(not (k.hand + k.ablage).any(func(c: Dictionary) -> bool: return c.has("eis")), "Eis taut")
	k = lage(); k.schutt_ablage(2); gleich(k.ablage.count(Ader.SCHUTT), 2, "Schutt"); k.hand.append(Ader.SCHUTT); ok(not k.kann(k.hand.size() - 1), "Schutt ist nicht spielbar")
	k = lage({"gegner": ["schlaeger", "puppe"]}); k._auf(0, "starr", 1); gleich([k.drohender_schaden(), k.absicht(0).sonst], [0, ["starr"]], "Starr droht nicht"); k.beende_zug(); gleich([k.h.leben, k.gegner[0].starr, k.gegner[0].absicht], [50, 0, "hieb"], "Aussetzen, danach dasselbe Vorhaben")
	k = lage({"gegner": ["schlaeger"]}); k.stuetzen.clear(); k.gegner[0].blendung = 1; k.beende_zug(); k.beende_zug(); gleich(k.h.leben, 50 - 5 - 10, "Geblendete schlagen einmal halb");
	for b in 5: k = lage({"gegner": ["foerdermaschine"]}); k.stuetzen.clear(); k.h.deckung = 0; k.gegner[0].absicht = "kolben"; k.gegner[0].blendung = b; var droht := k.drohender_schaden(); gleich(k.absicht(0).hiebe.size(), 1 if b == 0 or b >= 3 else 2, "Halbe und ganze Hiebe getrennt gezeigt, Blendung %d" % b); k.beende_zug(); gleich(50 - k.h.leben, droht, "Gezeigt wie getroffen, Blendung %d" % b)
	k = lage(); k.gegner[0].muerbe = 1; karte(k, "hauen"); karte(k, "hauen"); gleich(200 - k.gegner[0].leben, 25, "Muerbe Gegner nehmen einmal die Haelfte mehr")
