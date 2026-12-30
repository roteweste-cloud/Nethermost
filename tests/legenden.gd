extends Kampfpruefer
## Erst in _initialize anfangen, vorher gibt es Klang noch nicht. Die 16 legendaeren Karten: jede mit Sollwerten von Hand aus ihrem Text, dazu wo es sie gibt und wo nicht
func _initialize() -> void: puppen(); _marthe(); _jost(); _hedwig(); _pirmin(); _fundort(); fertig("legenden")
func heiss(nr: int, g := 0) -> Dictionary: return Blatt.neu("stochern", nr).merged({"glut": g} if g > 0 else {})
func leer(wer: String) -> Kampf:
	var k := kampf({"held": wer}); k.wahl = []; k.zug_offen = false; k.h.licht = 3; k.h.deckung = 0; k.hand = []; k.ablage = []; k.raus = []; k.zieh = []; k.h.offene = 0; for i in 12: k.zieh.append(Blatt.neu("ducken", 100 + i))
	return k
func weg(k: Kampf) -> Array: return [200 - k.gegner[0].leben, 200 - k.gegner[1].leben]
func antworte(k: Kampf) -> void: while not k.wahl.is_empty() and k.wahl[0].get("offen", false): if not k.loese_wahl(range(k.wahl[0].max)): ok(false, "Antwort"); return

func _marthe() -> void:
	var k := lage(); karte(k, "berg_bricht"); gleich([weg(k), k.gegner[0].risse, k.raus.size()], [[75, 30], 0, 1], "Der Berg bricht"); k = lage(); karte(k, "berg_bricht", true); gleich(weg(k), [95, 50], "Der Berg bricht+")
	for p in 2: k = lage(); karte(k, "kathedrale", p == 1); k.beende_zug(); gleich(k.stuetzen, [[8, 5, 6], [9, 6, 7]][p], "Kathedrale"); k.beende_zug(); gleich(k.stuetzen, [[9, 6, 7], [11, 8, 9]][p], "Kathedrale im naechsten Zug")
	k = lage(); k.gegner[0].risse = 0; karte(k, "grosser_atem"); gleich(weg(k), [0, 0], "Großer Atem wirkt erst im naechsten Zug"); k.beende_zug(); gleich([weg(k), Ader.staub_in(k.hand)], [[6, 6], 0], "Großer Atem"); k.beende_zug(); ok(weg(k)[1] >= 12, "in jedem Zug")
	k = lage(); k.h.stein = 2; k.h.arm_weg = 1; ok(not k.kann_arm(), "Arm ist weg"); karte(k, "felsherz"); gleich([k.h.deckung, k.kann_arm()], [20, true], "Herz aus Fels")
func _jost() -> void:
	var k := leer("jost"); k.hand = [heiss(1, 1), heiss(2), heiss(3, 3)]; k.h.rauch = 0; karte(k, "alles_ins_feuer"); gleich([weg(k), k.hand.size(), k.h.rauch, k.raus.size()], [[21, 21], 0, 3, 4], "Alles ins Feuer")
	k = leer("jost"); karte(k, "alles_ins_feuer", true); gleich(weg(k), [0, 0], "mit leerer Hand nichts")
	k = leer("jost"); k.hand = [heiss(1, 3), heiss(2, 3)]; karte(k, "ewiges_feuer"); k.beende_zug(); var da := k.hand.filter(func(c: Dictionary) -> bool: return c.id == "stochern"); gleich([da.size(), Glut.stufe(da[0]) if not da.is_empty() else -1, k.zaehl.verbrannt], [1, 0, 2], "Das ewige Feuer holt nur die erste zurueck")
	k = leer("jost"); k.schichten["ewiges_feuer"] = 1; k.haenge_an("verbrannt", [["ewiges_feuer", "x"]], "ewiges_feuer"); var ein := Blatt.neu("weissglut", 9); k.verbrenne(ein, true); gleich([k.hand.size(), k.raus.size()], [0, 1], "Einmaliges bleibt weg")
	k = leer("jost"); k.meiler = [{"karte": heiss(5), "zuege": 2}]; karte(k, "koehlerfest"); gleich([k.hand.size(), Glut.stufe(k.hand[0]), k.meiler.size(), k.zieh.size()], [1, 3, 3, 9], "Köhlerfest")
	k = leer("jost"); k.h.brand = 2; k.h.feuer_weg = 1; k.hand = [heiss(1)]; ok(not k.kann_feuer(0), "Feuer ist weg"); karte(k, "blosse_haende"); gleich([weg(k), k.kann_feuer(0)], [[18, 18], true], "Mit bloßen Händen")
func _hedwig() -> void:
	var k := leer("hedwig"); k.h.soll = 14; k.h.licht = 12; karte(k, "nullpunkt"); gleich([k.h.licht, k.h.soll], [4, 14], "Nullpunkt liegt"); k.hand = [Blatt.neu("lotschlag", 2), Blatt.neu("lotschlag", 3)]; k.spiele(0, 0); gleich([k.h.landungen, k.h.licht, k.h.soll], [1, 6, 20], "Nach der Landung geht es weiter")
	k.h.licht = 4; k.spiele(0, 0); gleich([k.h.landungen, k.h.licht], [2, 0], "aber nur einmal je Zug"); k.beende_zug(); antworte(k); gleich(k.h.nullpunkt, 0, "naechster Zug, neuer Nullpunkt")
	k = leer("hedwig"); k.h.soll = 14; k.h.licht = 12; karte(k, "grosses_lot"); gleich([weg(k), k.gegner[0].fest, k.gegner[1].fest], [[34, 6], 1, 1], "Das große Lot"); k = leer("hedwig"); k.h.soll = 40; k.h.licht = 38; karte(k, "grosses_lot"); gleich(weg(k), [72, 12], "hoechstens 60")
	k = leer("hedwig"); k.h.soll = 14; k.h.licht = 12; karte(k, "berg_im_kopf"); antworte(k); gleich([k.offen(), k.hand.size(), k.zieh.size()], [6, 1, 11], "Der Berg im Kopf")
	k = leer("hedwig"); k.h.soll = 14; k.h.licht = 12; k.h.irrt_weg = 1; karte(k, "recht_behalten"); gleich([k.h.deckung, k.hand.size(), k.h.irrt_weg, k.kann_irren()], [8, 1, 0, true], "Recht behalten")
func _pirmin() -> void:
	var vogel := func(kraft: int, ort: int, wer: int) -> Dictionary: return {"wer": wer, "kraft": kraft, "ort": ort, "karte": 0}
	var k := leer("pirmin"); k.voegel = range(8).map(func(i: int) -> Dictionary: return vogel.call(1, Schwarm.PIRMIN, i)); karte(k, "neunter_vogel"); gleich([k.voegel.size(), k.voegel[-1].wer, k.voegel[-1].kraft, weg(k)], [9, 8, 5, [5, 5]], "Der neunte passt immer dazu"); k.h.licht = 3; karte(k, "neunter_vogel"); gleich([k.voegel.size(), k.voegel[-1].kraft], [9, 10], "Ein zehnter kommt nicht")
	ok(Schwarm.NAMEN.size() == 9 and ["ab", "auf", "sitz"].all(func(q: String) -> bool: return ResourceLoader.exists("res://kunst/vogel/8_%s.png" % q)), "Name und Bilder des Neunten")
	k = leer("pirmin"); k.voegel = [vogel.call(3, Schwarm.PIRMIN, 0), vogel.call(2, Schwarm.PIRMIN, 1), vogel.call(4, Schwarm.KAEFIG, 2)]; karte(k, "ueberall"); k._zugende(); gleich([weg(k)[0] + weg(k)[1], k.h.deckung], [5, 5], "Überall zugleich")
	k = leer("pirmin"); k.voegel = [vogel.call(3, Schwarm.KAEFIG, 0), vogel.call(20, Schwarm.KAEFIG, 1), vogel.call(4, Schwarm.PIRMIN, 2)]; karte(k, "freiheit"); gleich([weg(k), k.voegel[0].kraft, k.voegel[1].kraft, k.zahl_auf(0)], [[32, 0], 6, 26, 2], "Freiheit")
	k = leer("pirmin"); k.gefangen = [{"id": "puppe", "n": 4}]; k.h.zu_weg = 1; k.gegner[0].leben = 75; ok(not k.kann_fangen(0), "schon einer gefangen"); karte(k, "platz_fuer_alle"); gleich([k.h.deckung, k.kann_fangen(0)], [12, true], "Platz für alle")
func _fundort() -> void:
	for h: String in Helden.D:
		var l := Blatt.legenden(h); gleich(l.size(), 4, "Vier legendaere: " + h)
		for id: String in l:
			var d: Dictionary = Blatt.daten(id); ok(not id in Blatt.pool("", "") and Blatt.schafft(id), id + " steht in keinem Vorrat"); ok(Bot.WERT.has(id) and (d.art != "schicht" or Bot.SCHICHTWERT.has(id)), "Der Bot kennt " + id)
			for q in ["", "_ort", "_frei"]: ok(Stil.bild("karte/" + id + q) != null, "Bild %s%s" % [id, q])
			var feld: Rect2 = (load("res://ansicht/karte.gd") as GDScript).get_script_constant_map().TEXTFELD_L      # erst hier laden: vorher kennt der Test Klang noch nicht
			for p: bool in [false, true]: ok(Stil.satzhoehe(Blatt.text({"id": id, "plus": p}), 12, feld.size.x) <= feld.size.y, "%s passt auf die Karte: %d Zeilen" % [id, Stil.setze(Blatt.text({"id": id, "plus": p}), 12, feld.size.x).size()]); ok(Stil.breite(Blatt.name({"id": id, "plus": p}), 12, "titel") <= 108.0, "Name passt: " + id)
		var brocken := 0
		for s in 400:
			var r := Lauf.neu(s, {}, {"aspekt": Helden.D[h].aspekte[0]}); r.etage = s % 12; var w := r._mit_legende("waechter", r._karten("waechter", 3)).map(func(k: Dictionary) -> String: return Blatt.daten(k.id).rang); w.sort(); if w != ["k", "k", "l"]: ok(false, "Waechter: " + str(w))
			brocken += r._mit_legende("brocken", r._karten("brocken", 3)).filter(func(k: Dictionary) -> bool: return Blatt.legendaer(k.id)).size(); if r._mit_legende("kampf", r._karten("kampf", 3)).any(func(k: Dictionary) -> bool: return Blatt.legendaer(k.id)): ok(false, "Nach einem Kampf keine")
		ok(brocken >= 40 and brocken <= 80, "%s: nach %d von 400 Brocken" % [h, brocken])
	var l := Lauf.neu(3); for id in Blatt.legenden("marthe").slice(0, 3): l.nimm_karte(id)
	for s in 20: l.wuehlen = s; l.etage = 14; var f := l._mit_legende("waechter", l._karten("waechter", 3)).filter(func(k: Dictionary) -> bool: return Blatt.legendaer(k.id)); gleich(f.map(func(k: Dictionary) -> String: return k.id), ["felsherz"], "Nie eine, die schon im Deck ist")
	l.nimm_karte("felsherz"); ok(not l._mit_legende("waechter", l._karten("waechter", 3)).any(func(k: Dictionary) -> bool: return Blatt.legendaer(k.id)), "Alle vier gefunden"); gleich(l.waehlbar("verdoppeln").size(), l.deck.size() - 4, "Nicht zu verdoppeln")
	var f := Fortschritt.new(); f.gespielt["felsherz"] = 99; gleich([f.praegstufe("felsherz"), f.kennt_karte("felsherz"), f.kennt_karte("berg_bricht")], [0, true, false], "Keine Praegung, aber in der Sammlung")
