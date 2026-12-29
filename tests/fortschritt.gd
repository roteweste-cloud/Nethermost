extends Pruefer
## Geaeder, Patina, Praegung, Faehrten, Schichtbuch, Gespraeche und ihr Zusammenspiel mit dem Lauf
func _init() -> void: _daten(); _geaeder(); _patina(); _praegung(); _faehrten(); _abholen(); _woerter(); _wirkungen(); _kreislauf(); _raenge(); _kaue(); _live(); fertig("fortschritt")
func _daten() -> void:
	var f := Fortschritt.new(); f.faehrten.assign(Faehrten.D.keys())
	for was: Array in [["karten", Blatt.pool("", "")], ["relikte", Relikte.D.keys()], ["traenke", Traenke.D.keys().filter(func(t: String) -> bool: return not Traenke.D[t].get("nur_relikt", false))], ["funde", Funde.D.keys()], ["schluss", Relikte.SCHLUSSSTEINE.keys()], ["aspekte", Helden.ASPEKTE.keys()]]:
		var l: Array = Faehrten.ANFANG[was[0]].duplicate(); for q: Dictionary in Faehrten.D.values(): l.append_array(q.gibt.get(was[0], []))
		for h: String in Raenge.D: f.rang_je[h] = Raenge.zahl(h); for r in Raenge.zahl(h): l.append_array(Raenge.paket(h, r + 1).get(was[0], []))
		if was[0] != "aspekte": gleich(f.frei(was[0]).size(), l.size(), "frei kennt alles: " + was[0])
		var alle: Array = was[1].duplicate(); l.sort(); alle.sort()
		if was[0] == "aspekte":      # Figuren und Aspekte duerfen zwei Wege haben, sonst kommt jedes Ding genau einmal
			for id: String in l: ok(l.count(id) <= 2, "%s hat hoechstens zwei Wege" % id)
			l = f.frei("aspekte"); l.sort()
		gleich(l, alle, "Anfang, Faehrten und Raenge geben jedes Ding genau einmal: " + was[0])
	gleich(f.plaetze(), 4, "Am Ende 4 Plaetze"); gleich(Geaeder.D.size(), 79, "79 Knoten"); gleich(Schichtbuch.D.size(), 60, "60 Seiten")
	for r: String in Relikte.D: ok(Patina.EINS.has(r) and Patina.ZWEI[r].size() == 2 and Patina.EIGEN.has(Patina.ZWEI[r][0]) and Patina.EIGEN.has(Patina.ZWEI[r][1]), "Patina fuer " + r)
	for id: String in Gespraeche.D: for z: String in Gespraeche.D[id].zeilen: ok(z.begins_with("O: ") or z.begins_with({"marthe": "M: ", "jost": "J: ", "hedwig": "H: ", "pirmin": "P: "}[Gespraeche.D[id].get("held", "marthe")]), "Sprecher in " + id)
	var zaehler := {"runs": 1, "erz": 1, "geaeder": 1, "weiss_gespielt": 1, "meiler_fertig": 1, "meiler_hoch": 1, "verbrannt": 1, "rauch_hoch": 1, "landungen": 1, "landung_hoch": 1, "gepeilt": 1, "festpunkte": 1, "fest_hoch": 1, "gepickt": 1, "umgesetzt": 1, "umgesetzt_hoch": 1, "kaefig_auf": 1, "voegel_hoch": 1, "kraft_hoch": 1, "gefangen_tier": 1}; for h: String in Helden.D: zaehler["runs_" + h] = 1; zaehler["sohle_%s_hoch" % h] = 1
	for n: String in Ader.new().zaehl: zaehler[n] = 1
	for n: String in ["kaempfe", "sohle_hoch", "sieg_kampf", "sieg_brocken", "sieg_waechter", "aufgefahren", "funde", "dunkel", "entfernt", "unversehrt", "relikte_hoch", "traenke_gefunden", "herzen", "sieg_brennend", "sieg_fluch", "tiefendruck_hoch"]: zaehler[n] = 1
	for q: String in Zonen.LISTE: zaehler["ort_" + q] = 1; for g: Array in Zonen.gruppen(q, "brocken") + Zonen.gruppen(q, "waechter"): zaehler["sieg_" + g[0]] = 1
	for id: String in Funde.D: for d: Dictionary in [Funde.D[id]] + ([Funde.D[id].spaeter] if Funde.D[id].has("spaeter") else []): for x: Dictionary in d.wahl: for t: Array in x.tun: if t[0] == "merke": zaehler["merk_" + t[1]] = 1; zaehler["merk"] = zaehler.get("merk", []) + [t[1]]
	for id: String in Gespraeche.D: var g: Dictionary = Gespraeche.D[id].wenn; ok((not g.has("merk") or g.merk in zaehler.merk) and (not g.has("wert") or zaehler.has(g.wert[0])) and (not g.has("gegner") or Zonen.gross(g.gegner) or Gegner.D.has(g.gegner)), "Gespraech %s kann vorkommen" % id)
	for q: Dictionary in Faehrten.D.values() + Schichtbuch.D.values(): ok(zaehler.has(q.was), "Zaehler " + q.was)
## Erfahrung, Raenge, Kisten und aeltere Spielstaende
func _raenge() -> void:
	for h: String in Raenge.D:
		gleich(Raenge.zahl(h), 20, "20 Raenge fuer " + h)
		for r in range(1, 21): var p := Raenge.paket(h, r); var n: int = p.karten.size() + p.relikte.size() + p.traenke.size(); ok(n in [3, 4] or (h == "marthe" and r == 1), "Paket %s %d hat %d" % [h, r, n]); ok(p.karten.size() > 0, "Jedes Paket hat eine Karte"); for id: String in p.relikte: ok(Helden.passt(h, Relikte.D[id].ader), "%s gehoert zu %s" % [id, h])
		for r in range(1, 21): for id: String in Raenge.paket(h, r).karten: ok(id in Blatt.pool("", h), "%s passt zu %s" % [id, h])
	gleich([Raenge.wo("karten", "drei_kurz"), Raenge.wo("relikte", "abakus"), Raenge.wo("karten", "hauen")], [["marthe", 20], ["hedwig", 20], []], "Wo ein Ding liegt")
	for h: String in Helden.D:      # auch wer gleich faellt, hat nach der ersten Schicht einen Rang
		var g := Fortschritt.new(); if h != "marthe": g.gesamt["runs"] = 3; g.faehrten.append("erste_fahrt"); g.rang_je["marthe"] = 2
		var l := Lauf.neu(3, g.ausbau(), {"aspekt": Helden.D[h].aspekte[0]}); l._falle(); var neu := g.verbuche(l); ok(g.rang(h) == 1, "%s hat Rang 1" % h); gleich([g.wartend[0].held, g.wartend[0].rang, neu.vor], [h, 1, [0, 0]], "Die Kiste wartet"); ok(Raenge.paket(h, 1).karten[0] in g.frei("karten"), "Paket ist offen")
	var f := Fortschritt.new(); f.gib_ep(Raenge.kosten(1) - 1); gleich([f.rang(), f.bis_rang()], [0, 1], "Einer fehlt"); f.gib_ep(1 + Raenge.kosten(2) + 7); gleich([f.rang(), f.ep(), f.wartend.size()], [2, 7, 2], "Zwei Raenge auf einmal"); f.gib_ep(99999); ok(f.rang() > 20 and f.erz > 0 and f.wartend[-1].erz == Raenge.ERZ_DANACH, "Danach Erz")
	var h_ := Fortschritt.laden(f.sichern()); gleich([h_.rang_je, h_.ep_je, h_.wartend, h_.erz], [f.rang_je, f.ep_je, f.wartend, f.erz], "Gespeichert")
	# Vor 0.8: nichts geht verloren
	for voll: Array in [[], ["erste_fahrt"], ["erste_fahrt", "zweite_sohle", "erster_waechter", "jost_erste", "weiss_40", "gurgeln"], Faehrten.D.keys()]:
		var alt := Fortschritt.new(); alt.faehrten.assign(voll); var d := alt.sichern(); for n in ["ep_je", "rang_je", "entdeckt", "wartend"]: d.erase(n)
		var neu := Fortschritt.laden(d); for was: String in Raenge.TEILE:
			var da := neu.frei(was); for q: String in voll: for id: String in Faehrten.ALT.get(q, {}).get(was, []): ok(id in da, "%s bleibt offen" % id)
		gleich(neu.rang("marthe"), 0 if voll.is_empty() else 1 if voll.size() == 1 else neu.rang("marthe"), "Rang aus altem Stand"); if voll.size() > 50: for h: String in Raenge.D: gleich(neu.rang(h), 20, "Alles offen: " + h)
		var vor := neu.erz; neu.gib_ep(Raenge.kosten(neu.rang() + 1)); var k: Dictionary = neu.wartend[-1]; ok(neu.erz >= vor and k.karten.all(func(id: String) -> bool: return not id in Faehrten.ANFANG.karten), "Kiste zeigt nur Neues")
	f = Fortschritt.new(); f.gesamt["sieg_waechter"] = 1; f.pruefe(); ok({"figur": "jost"} in f.wartend, "Neue Figur wartet"); f.pruefe(); gleich(f.wartend.filter(func(q: Dictionary) -> bool: return q.has("figur")).size(), 1, "nur einmal")
	var pr := Lauf.neu(3, {}, {"probe": true}); pr._falle(); gleich(Fortschritt.new()._ep_zeilen(pr).filter(func(q: Array) -> bool: return q[0].begins_with("Erste")).map(func(q: Array) -> int: return q[2]), [Raenge.EP.erste / 2], "Probeschicht zaehlt halb")
func _geaeder() -> void:
	var f := Fortschritt.new(); f.erz = 9000; ok(not f.kaufe("risse_1"), "Erst die Mitte"); ok(f.kaufe("mitte"), "Mitte"); gleich([f.glut_max(), f.aktiver("mitte")], [0, true], "Die Mitte wirkt immer"); ok(f.kaufe("risse_1"), "Kauf"); gleich(f.erz, 9000 - Geaeder.PREIS[0] - Geaeder.PREIS[1], "Preis"); ok(not f.kaufe("risse_1"), "Nicht doppelt"); ok(not f.kaufe("risse_3"), "Nicht ueberspringen")
	gleich([f.glut_max(), f.glut], [1, ["risse_1"]], "Die erste Ader gluet gleich"); ok(f.kaufe("risse_2b") and f.hat("risse_2a"), "Gabel als Ganzes"); ok(not f.aktiver("risse_2b"), "Kein Platz mehr"); ok(not f.schuere("risse_2b"), "auch nicht von Hand"); ok(f.schuere("risse_1") and f.schuere("risse_2b") and f.aktiver("risse_2b"), "umgeschuert")
	ok(f.schuere("risse_2a") and f.aktiver("risse_2a") and not f.aktiver("risse_2b"), "Gabel getauscht"); gleich(f.glut.size(), 1, "immer noch eine"); ok(not f.kaufe("staub_1"), "Staub erst nach dem ersten Abstieg"); f.faehrten.append("erste_fahrt"); ok(f.kaufe("staub_1"), "Staub offen")
	for id: String in Geaeder.D: if Geaeder.passt("marthe", id): f.kaufe(id)
	gleich([f.gekauft.size(), f.glut_max(), f.glut.size()], [17, 3, 3], "Voll ausgebaut"); var alle := 0
	for n: int in Geaeder.PREIS: alle += Geaeder.PREIS[n] * (1 if n == 0 else 4)
	gleich(f.erz, 9000 - alle, "Gesamtpreis %d" % alle)
	for ast: String in Geaeder.ASTNAME: for st in [1, 2, 3, 4]: gleich(Geaeder.knoten(ast, st).size(), 2 if st in [2, 4] else 1, "Ast %s Stufe %d" % [ast, st])
	# Jost: eigene Glut, gemeinsame Lampe
	f.held = "jost"; gleich([f.glut, f.glut_max(), f.eigene_adern()], [[], 1, 5], "Jost faengt eigene Glut an"); ok(f.schuere("lampe_1"), "Lampe auch fuer ihn"); f.erz = 9999; for id: String in Geaeder.D: f.kaufe(id)
	gleich([f.glut_max(), f.eigene_adern(), f.gekauft.size()], [3, 17, f.eigene_adern() + 36], "Josts Aeste"); f.glut.assign(["glut_1", "rauch_3", "lampe_1"]); var l := Lauf.neu(4, f.ausbau(), {"aspekt": "koehler"}); gleich([l.deck.filter(func(c: Dictionary) -> bool: return c.id == "nasses_laub").size(), l.leben_max], [1, Jost.LEBEN + 6], "Feuchtes Erbe")
	f.held = "marthe"; gleich(f.glut.size(), 3, "Marthes Glut ist noch da"); var alt := f.sichern(); for n in ["glut_je", "aktiv_je", "held"]: alt.erase(n)
	alt["glut"] = ["risse_1"]; alt["aktiv"] = ["keil"]; var g := Fortschritt.laden(alt); gleich([g.held, g.glut, g.aktiv], ["marthe", ["risse_1"], ["keil"]], "Stand aus 0.4 gehoert Marthe")
func _kampf(q: Array, deck: Array, o := {}) -> Kampf:
	var d := []; for i in deck.size(): d.append(deck[i] if deck[i] is Dictionary else Blatt.neu(deck[i], i))
	return Kampf.beginne({"leben": 60, "max": 72, "deck": d, "gegner": ["sinterkriecher"], "sohle": 1, "saat": 5, "quellen": q}.merged(o, true))
func _g(id: String) -> Array: return [Geaeder.D[id]]
func _wirkungen() -> void:
	var fuenf := ["anreissen", "anreissen", "strebe", "durchbruch", "hauen"]
	var i := func(k: Kampf, id: String) -> int: return k.hand.find_custom(func(c: Dictionary) -> bool: return c.id == id)
	var k := _kampf(_g("risse_1"), fuenf); k.spiele(i.call(k, "anreissen"), 0); gleich(k.gegner[0].risse, 6, "Gutes Gehoer"); k.spiele(i.call(k, "anreissen"), 0); gleich(k.gegner[0].risse, 9, "nur beim ersten")
	k = _kampf(_g("risse_2a"), fuenf); k.risse(0, 4); k.bruch(0, 1); gleich(k.h.deckung, 3, "Splitterfang")
	k = _kampf(_g("risse_2b"), fuenf + ["ducken", "ducken"]); k.risse(0, 6); k.bruch(0, 1); gleich(k.hand.size(), 6, "Nachhall"); k.risse(0, 5); k.bruch(0, 1); gleich(k.hand.size(), 6, "Nachhall erst ab 6")
	gleich(_kampf(_g("risse_4a"), fuenf).gegner[0].risse, 2, "Haarfeine Spur"); k = _kampf(_g("risse_4b"), fuenf, {"gegner": ["tropfling", "sinterkriecher"]}); gleich([k.gegner[0].risse, k.gegner[1].risse], [0, 4], "Alte Narbe")
	k = _kampf(_g("stuetzen_1"), fuenf); k.stuetze(7); k.stuetze(7); gleich(k.stuetzen, [11, 7], "Trockenes Holz")
	k = _kampf(_g("stuetzen_2a"), fuenf); k.stuetze(7); k.entferne_stuetze(0, "geraubt"); gleich(k.h.deckung, 2, "Querholz")
	k = _kampf(_g("stuetzen_2b"), fuenf); k.gegner[0].deckung = 0; k.stuetze(7); var l: int = k.gegner[0].leben; k.entferne_stuetze(0, "geraubt"); gleich(k.gegner[0].leben, l - 2, "Scharfe Spaene")
	k = _kampf(_g("stuetzen_4a"), fuenf); gleich(k.stuetzen, [4], "Fuenfter Platz beginnt mit einer Stuetze"); for n in 6: k.stuetze(5)
	gleich(k.stuetzen.size(), 5, "Fuenfter Platz")
	k = _kampf(_g("stuetzen_4b"), fuenf, {"gegner": ["tropfling"]}); k.stuetze(30); k.h.deckung = 99; k.beende_zug()
	gleich([k.zug, k.stuetzen[0]], [2, 30], "Junges Harz haelt"); k.h.deckung = 99; k.beende_zug(); gleich([k.zug, k.stuetzen[0]], [3, 30], "Junges Harz haelt noch"); k.h.deckung = 99; k.beende_zug(); gleich([k.zug, k.stuetzen[0]], [4, 28], "Junges Harz endet")
	k = _kampf(_g("staub_1"), fuenf); k.zieh = [Ader.STAUB, Ader.STAUB]; k.ziehe(2); gleich(k.h.licht, 5, "Feine Nase")
	k = _kampf(_g("staub_2a"), fuenf); k.staub_hand(3); k.verpuffe(); gleich(k.h.deckung, 6, "Filter")
	k = _kampf(_g("staub_2b"), fuenf + ["hauen", "hauen"]); k.staub_hand(3); k.verpuffe(); gleich(k.hand.size(), 6, "Funkenflug")
	gleich(_kampf(_g("staub_4a"), fuenf + ["hauen", "hauen", "hauen"]).hand.size(), 7, "Kohlenkeller")
	k = _kampf(_g("staub_4b"), fuenf); k.staub_hand(2); k.loese("zugende"); gleich(k.h.deckung, 2, "Russmantel")
	k = _kampf(_g("lampe_2a"), fuenf); gleich(k.h.deckung, 7, "Dicker Docht"); gleich(_kampf(_g("lampe_2b"), fuenf + ["hauen", "hauen"]).hand.size(), 6, "Volle Lungen")
	k = _kampf(_g("lampe_4a"), fuenf); k.verliere(999); gleich([k.h.leben, k.ausgang], [8, ""], "Letzter Funke"); k.verliere(999); gleich(k.ausgang, "tod", "nur einmal"); k = _kampf(_g("lampe_4a"), fuenf, {"funke": true}); k.verliere(999); gleich(k.ausgang, "tod", "schon verbraucht")
	var f := Fortschritt.new(); f.erz = 9999; f.faehrten.append("erste_fahrt"); for id: String in Geaeder.D: if Geaeder.passt("marthe", id): f.kaufe(id)
	f.glut.assign(["lampe_1", "lampe_3", "risse_3"]); var lauf := Lauf.neu(4, f.ausbau()); gleich([lauf.leben_max, lauf.lohn, lauf.wuehlen], [82, 140, 1], "Startwerte"); gleich(lauf.deck.filter(func(c: Dictionary) -> bool: return c.plus).size(), 1, "Eine geschaerfte Startkarte")
	f.glut.assign(["staub_3", "stuetzen_3", "lampe_4b"]); lauf = Lauf.neu(4, f.ausbau()); gleich(lauf.deck.filter(func(c: Dictionary) -> bool: return c.id == "schraemen").size(), 1, "Schwarzes Erbe"); lauf.leben = 20; lauf.schaerfe(0); gleich(lauf.leben, 30, "Warme Glut")
func _patina() -> void:
	gleich([Patina.stufe(0), Patina.stufe(Patina.SCHWELLE[0]), Patina.stufe(Patina.SCHWELLE[2] - 1), Patina.stufe(Patina.SCHWELLE[2])], [0, 1, 2, 3], "Stufen")
	for r: String in Relikte.D:
		for st in [0, 1, 2, 3]: for w in ([-1] if st < 2 else [-1, 0, 1]):
			var k := _kampf([], ["hauen", "ducken", "strebe", "schraemen", "durchbruch", "anreissen"], {"relikte": [r], "patina": {r: [st, w]}}); while not k.wahl.is_empty(): k.loese_wahl([])
			k.staub_hand(1); k.verpuffe(); k.spiele(k.hand.find_custom(func(c: Dictionary) -> bool: return c.id in ["hauen", "anreissen", "schraemen"]), 0); while not k.wahl.is_empty(): k.loese_wahl([0])
			k.beende_zug(); ok(k.zug == 2 and Relikte.mit(r, [st, w]).text != "", "Patina %s %d %d" % [r, st, w])
			if Helden.passt("hedwig", Relikte.D[r].ader):
				k = _kampf([], ["lotschlag", "abstand", "augenmass", "pflock", "krumme_sieben", "abstecken", "lotschlag"], {"held": "hedwig", "relikte": [r], "patina": {r: [st, w]}}); while not k.wahl.is_empty(): k.loese_wahl([])
				k.spiele(0, 0); while not k.wahl.is_empty(): k.loese_wahl([0])
				for t in 4:
					k.beende_zug(); while not k.wahl.is_empty(): k.loese_wahl([0])
				var th := Mass.sprich(Relikte.mit(r, [st, w], "hedwig").text, "hedwig"); ok(k.zug == 5 and not "Riss" in th and not "tütze" in th and not "Staub" in th and not "Licht" in th, "Patina bei Hedwig %s %d %d: %s" % [r, st, w, th])
			if Helden.passt("pirmin", Relikte.D[r].ader):
				k = _kampf([], ["stockhieb", "kragen_hoch", "neuzugang", "nach_hause", "pfiff", "tuer_auf", "stockhieb"], {"held": "pirmin", "relikte": [r], "patina": {r: [st, w]}}); while not k.wahl.is_empty(): k.loese_wahl([])
				k.spiele(0, 0); while not k.wahl.is_empty(): k.loese_wahl([0])
				for t in 4:
					k.fliege(t % k.voegel.size(), [0, Schwarm.KAEFIG, 0, Schwarm.PIRMIN][t]); k.beende_zug(); while not k.wahl.is_empty(): k.loese_wahl([0])
				var tp: String = Relikte.mit(r, [st, w], "pirmin").text; ok(k.zug == 5 and not "Riss" in tp and not "tütze" in tp and not "Staub" in tp, "Patina bei Pirmin %s %d %d: %s" % [r, st, w, tp])
			if not Helden.passt("jost", Relikte.D[r].ader): continue
			k = _kampf([], ["stochern", "mantel_zu", "kienholz", "nasses_laub", "stochern", "stochern", "stochern"], {"held": "jost", "relikte": [r], "patina": {r: [st, w]}}); while not k.wahl.is_empty(): k.loese_wahl([])
			k.spiele(0, 0); for t in 4:
				k.beende_zug(); while not k.wahl.is_empty(): k.loese_wahl([0])
			var tx: String = Relikte.mit(r, [st, w], "jost").text; ok(k.zug == 5 and not "Riss" in tx and not "tütze" in tx and not "Staub" in tx, "Patina bei Jost %s %d %d" % [r, st, w])
	gleich(_kampf([], ["hauen"], {"relikte": ["meissel"], "patina": {"meissel": [1, -1]}}).gegner[0].risse, 4, "Meissel Stufe 1"); gleich(_kampf([], ["hauen"], {"relikte": ["sohlen"], "patina": {"sohlen": [3, 1]}}).h.deckung, 16, "Sohlen Stufe 3 handwarm")
	gleich(Relikte.D.meissel.haken[0][1][0][1], 3, "Grunddaten bleiben unveraendert")
	var l := Lauf.neu(1, {"patina": {"korb": [3, 0]}}); l.nimm_relikt("korb"); gleich(l.lauf_wert("heil_nach_kampf"), 7, "Korb lebendig doppelt")
func _praegung() -> void:
	var a := Blatt.neu("strebe", 1); a["praeg"] = 1; gleich([Blatt.werte(a).n, Blatt.werte(Blatt.neu("strebe", 2)).n], [10, 7], "Strebe gepraegt und blank"); ok("10" in Blatt.text(a), "Text folgt")
	for id: String in Blatt.pool("", ""):
		for st in [1, 2, 3]:
			var c := Blatt.neu(id, 0); c["praeg"] = st; var c2 := Blatt.neu(id, 9); c2["praeg"] = st; var k := _kampf([], [c, "ducken", "ducken", "ducken", "ducken", "ducken", "ducken", "ducken", c2], {"held": "hedwig" if Hedwig.KARTEN.has(id) else "pirmin" if Pirmin.KARTEN.has(id) else "marthe"}); k.hand = [c]; k.h.licht = 21 if k.held == "hedwig" else 5; k.risse(0, 2); var d: int = k.h.deckung
			ok(k.spiele(0, 0), id + " spielbar"); if Blatt.haupt(c) == "": ok(k.h.deckung >= d + Blatt.PRAEG_DECKUNG[st] or k.ausgang != "", id + " gibt Deckung")
			if st == 3: ok(k.praeg_weg.has("*") or k.ausgang != "", id + " zieht nach")
			ok((k.zieh + k.hand + k.ablage + k.raus).all(func(x: Dictionary) -> bool: return x.id != id or x.get("praeg", 0) == 0), id + " danach blank"); gleich([c.praeg, c2.praeg], [st, st], id + " im Deck weiter gepraegt")
	var f := Fortschritt.new(); f.gespielt = {"hauen": 900, "keil": 900, "strebe": Fortschritt.PRAEG[0]}; gleich([f.praegstufe("hauen"), f.praegstufe("keil"), f.praegstufe("strebe"), f.praegstufe("rauben")], [0, 3, 1, 0], "Praegestufen"); ok(f.schalte("strebe") and not f.schalte("hauen") and not f.schalte("keil"), "nur ein Platz"); f.faehrten.append("vierte_sohle"); ok(f.schalte("keil"), "zweiter Platz")
	var l := Lauf.neu(1, f.ausbau()); gleich(l.deck.filter(func(c: Dictionary) -> bool: return c.get("praeg", 0) == 1).size(), 1, "Deck gepraegt")
func _faehrten() -> void:
	# Hedwig und Pirmin gehen auch mit Geduld auf, ohne je Sohle 3 oder 4 gesehen zu haben. Die alten Wege bleiben
	var g := Fortschritt.new(); g.gesamt = {"sieg_waechter": 2, "sohle_hoch": 2}; g.pruefe(); gleich(g.figuren(), ["marthe", "jost"], "Zwei Waechter"); g.gesamt.sieg_waechter = 3; g.pruefe(); gleich([g.figuren(), "wettergaengerin" in g.frei("aspekte"), g.wartend.any(func(q: Dictionary) -> bool: return q.get("figur", "") == "hedwig")], [["marthe", "jost", "hedwig"], true, true], "Drei Waechter bringen Hedwig")
	g.gesamt.sieg_waechter = 6; g.pruefe(); gleich(g.figuren().size(), 4, "Sechs Waechter bringen Pirmin"); var vorher := g.wartend.filter(func(q: Dictionary) -> bool: return q.has("figur")).size(); g.gesamt.sohle_hoch = 4; g.pruefe(); gleich(g.wartend.filter(func(q: Dictionary) -> bool: return q.has("figur")).size(), vorher, "Keine Figur wird zweimal gefeiert")
	g = Fortschritt.new(); g.gesamt = {"sohle_hoch": 4}; g.pruefe(); ok("hedwig" in g.figuren() and "pirmin" in g.figuren(), "Die alten Wege gelten weiter")
	var f := Fortschritt.new(); var l := Lauf.neu(2, f.ausbau()); gleich(l._schlusswahl().size(), 2, "Staub noch zu"); for i in 300: for c: Dictionary in l._karten(["kampf", "brocken", "waechter"][i % 3], 4): ok(c.id in f.frei("karten"), "Karte frei: " + c.id)
	l._falle(); l.stat["risse_hoch"] = 26; var neu := f.verbuche(l); ok("erste_fahrt" in neu.faehrten and "tiefe_risse" in neu.faehrten and "s01" in neu.seiten, "Faehrten erledigt"); ok("schlagwetter" in f.frei("karten") and "staub" in f.frei("schluss"), "freigeschaltet"); gleich(f.wert("runs"), 1, "ein Abstieg")
	gleich(Gespraeche.naechstes(Fortschritt.new()), "willkommen", "Begruessung"); gleich(Gespraeche.naechstes(f), "erster_fall", "Nach dem ersten Fall")
## Abholen und Andenken: Gebucht ist sofort, abgeholt wird spaeter, und nichts davon geht verloren
func _abholen() -> void:
	var alle := []; for g: String in Andenken.GRUPPEN: alle.append_array(Andenken.GRUPPEN[g].faehrten); gleich(Andenken.D.values().filter(func(a: Dictionary) -> bool: return a.gruppe == g).size(), 2, "Zwei Andenken: " + g)
	var soll := Faehrten.D.keys(); soll.sort(); alle.sort(); gleich(alle, soll, "Jede Faehrte in genau einer Gruppe")
	for id: String in Andenken.D:
		var g: String = Andenken.D[id].gruppe; var l: Array = Andenken.GRUPPEN[g].faehrten; var z := Andenken.ziel(id); ok(z <= l.size(), id + " erreichbar"); ok(not id in Andenken.da(l.slice(0, z - 1)) and id in Andenken.da(l.slice(0, z)), id + " genau an der Schwelle")
	gleich(Andenken.da(alle).size(), 14, "Am Ende stehen alle")
	var f := Fortschritt.new(); f.gesamt = {"sohle_hoch": 3, "runs": 1}; f.pruefe(); var erz := f.erz; var offen := f.zu_holen(); ok(offen.size() >= 3 and f.abgeholt.is_empty(), "Erledigtes wartet am Brett"); gleich(f.hole_ab("druck_20"), [], "Unerledigtes laesst sich nicht holen"); ok(f.abgeholt.is_empty(), "nichts geholt")
	f.hole_ab(offen[0]); gleich(f.hole_ab(offen[0]), [], "Nur einmal"); gleich([f.abgeholt.size(), f.erz], [1, erz], "Abholen bucht nichts doppelt"); var m := Fortschritt.laden(bytes_to_var(var_to_bytes(f.sichern()))); gleich(m.zu_holen(), offen.slice(1), "Mittendrin beendet: Der Rest wartet weiter")
	var kam := []; for q: String in m.zu_holen(): kam.append_array(m.hole_ab(q))
	ok("grubenlampe" in kam, "Drei tiefe Faehrten bringen die Grubenlampe: %s, %s" % [kam, m.abgeholt]); gleich(m.neue_andenken(), Andenken.da(m.abgeholt), "Noch nicht aufgestellt"); m.aufgestellt.assign(Andenken.da(m.abgeholt)); gleich(Fortschritt.laden(m.sichern()).neue_andenken(), [], "Aufgestelltes bleibt")
	var alt := f.sichern(); alt.erase("abgeholt"); alt.erase("aufgestellt"); var a := Fortschritt.laden(alt); gleich([a.zu_holen(), a.abgeholt], [[], f.faehrten], "Aeltere Staende: Erledigtes gilt als abgeholt")
## Jede Faehigkeit und jeder farbige Begriff auf einer Karte ist erklaert, und der Schalter wirkt
func _woerter() -> void:
	for h: String in Helden.D: for i in 3: ok(Helden.ADERSATZ.has(Helden.D[h].adern[i]), "Satz fehlt: " + Helden.D[h].adern[i]); ok(Helden.D[h].adern[i] in Blatt.D[Helden.VORSTELLUNG[h].zeig[i]].ader, "Beispielkarte passt zur Faehigkeit")
	var zu := {"risse": ["risse", "bruch"], "stuetzen": ["stuetze"], "staub": ["staub", "verpufft"], "glut": ["glut", "weiss"], "meiler": ["meiler"], "rauch": ["rauch", "verbrennen"], "mass": ["soll", "landung"], "peilung": ["peilung", "offen"], "festpunkt": ["fest"], "schwarm": ["voegel", "picken"], "lockruf": ["lockruf", "umsetzen"], "kaefig": ["kaefig", "gefangene"]}
	for id: String in Blatt.D:
		for plus: bool in [false, true]:
			var k := {"id": id, "plus": plus}; var da := Stil.stichworte(k); for s: String in da: ok(Stil.STICHWORT.has(s), "Unbekanntes Stichwort " + s)
			for w: String in Blatt.text(k).replace("
", " ").split(" "): for q: Array in Stil.WORTFARBE: if w.begins_with(q[0]): ok(zu[q[1]].any(func(s: String) -> bool: return s in da), "%s: „%s“ ist farbig, aber nicht erklaert (%s)" % [id, w, da]); break
	gleich(Stand.new().opt.erklaeren, true, "Anfangs an")
	for o: String in ["ansicht", "daten", "regeln", "kern"]: for n: String in DirAccess.get_files_at("res://" + o): if n.ends_with(".gd"): ok(not "Füllort" in FileAccess.get_file_as_string("res://%s/%s" % [o, n]), "Füllort steht noch in " + n)
## Eine kleine Laufbahn mit Bot, Kaeufen, Speichern und Laden
func _kreislauf() -> void:
	var f := Fortschritt.new(); var b := Bot.new(); b.art = "gierig"; var neues := 0
	for n in 12:
		b.vorliebe = [["risse", "stuetzen"], ["stuetzen", "staub"], ["risse", "staub"]][n % 3]; var l := b.run(700 + n, 12, f.ausbau(), 1); var neu := f.verbuche(l); neues += neu.faehrten.size() + neu.seiten.size()
		for id: String in Geaeder.D: f.kaufe(id)
		var g := Gespraeche.naechstes(f); f.gesagt.append(g); ok(g != "", "Gespraech"); f.pruefe(); var kopie: Fortschritt = Fortschritt.laden(bytes_to_var(var_to_bytes(f.sichern()))); gleich(kopie.sichern(), f.sichern(), "Speichern und Laden")
	ok(f.erz >= 0 and f.wert("runs") == 12 and neues >= 12, "Laufbahn: %d Neuigkeiten" % neues); print("   nach 12 Abstiegen: %d Faehrten, %d Seiten, %d Adern, %d gepraegte Karten, %d gereifte Relikte" % [f.faehrten.size(), f.seiten.size(), f.gekauft.size(), f.gespielt.keys().filter(func(k: String) -> bool: return f.praegstufe(k) > 0).size(), f.reife.keys().filter(func(r: String) -> bool: return Patina.stufe(f.reife[r]) > 0).size()])
func _kaue() -> void:
	var f := Fortschritt.new(); f.erz = 100; ok(not f.baue_aus("schrein_sinn") and f.baue_aus("odilie_plus") and not f.baue_aus("odilie_plus"), "Ausbauen"); gleich([f.erz, f.kaue, f.ausbau().kaue], [40, ["odilie_plus"], ["odilie_plus"]], "bezahlt"); ok(Lauf.neu(1, f.ausbau()).hat_kaue("odilie_plus") and not Lauf.neu(1, f.ausbau()).hat_kaue("laden_reroll"), "wirkt")
	gleich(f.druck_max(), 0, "Kein Druck am Anfang"); f.gesamt["sohle_hoch"] = 4; gleich(f.druck_max(), 1, "Alte Staende mit Sohle 4 haben Stufe 1"); f.gesamt["druck_frei_hoch"] = 7; gleich(f.druck_max(), 7, "Freie Stufe"); f.gesamt["druck_frei_hoch"] = 40; gleich(f.druck_max(), 20, "Hoechstens 20")
	for i in 45: var l := Lauf.neu(i, f.ausbau(), {"tag": 20261228, "aspekt": "zimmerfrau"}); l.sohle = 1 + i % 3; l._falle(); f.verbuche(l)
	gleich([f.chronik.size(), f.chronik[0].saat, f.chronik[0].aspekt, f.chronik[0].deck.size(), f.tage[20261228][0]], [40, 44, "zimmerfrau", 10, 3], "Chronik und Tagesbestes"); gleich(Fortschritt.laden(bytes_to_var(var_to_bytes(f.sichern()))).sichern(), f.sichern(), "Chronik gespeichert")
	var alt := f.sichern(); for n: String in ["kaue", "chronik", "tage"]: alt.erase(n)
	gleich([Fortschritt.laden(alt).kaue, Fortschritt.laden(alt).chronik, Fortschritt.laden(alt).tage], [[], [], {}], "Aelterer Fortschritt")
## Meldungen mitten im Abstieg: jede einmal, und am Ende wird genau dasselbe verbucht wie ohne sie
func _live() -> void:
	var f := Fortschritt.new(); f.gespielt = {"keil": Fortschritt.PRAEG[0] - 2}; f.reife = {"glocke": Patina.SCHWELLE[0] - 1}; var l := Lauf.neu(2, f.ausbau()); l.relikte.assign(["glocke"]); l.stat["risse_hoch"] = 26; var vor := f.sichern(); var a := f.pruefe_live(l); ok(["faehrte", "tiefe_risse"] in a and not ["faehrte", "erste_fahrt"] in a, "Faehrte gemeldet"); gleich(f.pruefe_live(l), [], "nur einmal"); gleich(f.sichern(), vor, "nichts verbucht")
	var k := _kampf([], ["hauen", "hauen", "hauen"]); k.verlauf = {"keil": 1}; gleich(f.pruefe_live(l, k), [], "Noch eine fehlt"); k.verlauf = {"keil": 2}; l.reife = {"glocke": 1}; gleich(f.pruefe_live(l, k), [["patina", "glocke"], ["praegung", "keil"]], "Patina und Praegung"); l = Lauf.laden(l.sichern()); gleich(f.pruefe_live(l, k), [], "auch nach dem Laden nur einmal")
	var g: Fortschritt = Fortschritt.laden(f.sichern()); l._falle(); var m := Lauf.laden(l.sichern()); m.gemeldet.clear(); gleich(f.verbuche(l), g.verbuche(m), "Meldungen aendern die Buchung nicht")
