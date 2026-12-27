extends Pruefer
## Grubenplan, Gleichlauf, Speichern und Laden, Wirtschaft des Runs
func _init() -> void: _plaene(10000); _gleichlauf(); _wirtschaft(); _funde(); fertig("lauf")

func _plaene(zahl: int) -> void:
	var z := RandomNumberGenerator.new(); var arten := {}; var knoten := 0; var gabeln := 0; var schlimm := {}
	for n in zahl:
		z.seed = n; var p := Weg.neu(z); var da := {}; for s: int in Weg.einstiege(p): da[s] = true
		if da.size() < 2: schlimm["nur ein Einstieg"] = n
		for e in Weg.ETAGEN:
			var weiter := {}
			for s: int in p[e]:
				var k: Dictionary = p[e][s]; knoten += 1; arten[k.art] = arten.get(k.art, 0) + 1; if k.nach.size() > 1: gabeln += 1
				if not da.has(s): schlimm["unerreichbar"] = n
				if e < Weg.ETAGEN - 1 and k.nach.is_empty(): schlimm["Sackgasse"] = n
				if (e == Weg.TRUHE) != (k.art == "truhe"): schlimm["Truhe falsch"] = n
				if e == Weg.ETAGEN - 1 and k.art != "fuellort": schlimm["kein Fuellort am Ende"] = n
				if e < Weg.AB.get(k.art, 0): schlimm["zu frueh"] = n
				for t: int in k.nach:
					weiter[t] = true; if absi(t - s) > 1 or not p[e + 1].has(t): schlimm["falsches Ziel"] = n
					elif k.art in Weg.NICHT_ZWEIMAL and p[e + 1][t].art == k.art and e + 1 != Weg.ETAGEN - 1: schlimm["doppelt"] = n
					for t2: int in p[e].get(s + 1, {"nach": []}).nach: if t2 < t: schlimm["gekreuzt"] = n
			da = weiter
	gleich(schlimm, {}, "Grubenplaene"); print("   je Plan %.1f Knoten, %.1f Gabelungen, Arten %s" % [float(knoten) / zahl, float(gabeln) / zahl, arten])

## Zufaelliger Spieler. sprung = nach so vielen Schritten wird einmal gespeichert und neu geladen
func _spiele(saat: int, sprung := -1) -> Array:
	var l := Lauf.neu(saat); var w := RandomNumberGenerator.new(); w.seed = saat * 31 + 5; var spur := []; var schritt := 0
	while l.phase != "ende" and schritt < 4000:
		schritt += 1; if schritt == sprung: l = Lauf.laden(bytes_to_var(var_to_bytes(l.sichern())))
		match l.phase:
			"weg": var o := l.moeglich(); l.gehe(o[w.randi_range(0, o.size() - 1)])
			"kampf":
				var k := l.beginne_kampf(true); k.h.leben = mini(k.h.leben * 3, 200)
				while k.ausgang == "" and schritt < 4000:
					schritt += 1; if schritt == sprung: k = Kampf.laden(bytes_to_var(var_to_bytes(k.sichern()))); l = Lauf.laden(bytes_to_var(var_to_bytes(l.sichern())))
					var o := []; for i in k.hand.size(): if k.kann(i): o.append(i)
					if o.is_empty() or w.randf() < 0.08: k.beende_zug()
					else: var n: int = o[w.randi_range(0, o.size() - 1)]; var b := k.lebende(); k.spiele(n, b[w.randi_range(0, b.size() - 1)])
					spur.append(hash([k.h, k.stuetzen, k.gegner, k.hand, k.zieh, k.ablage]))
				k.h.leben = maxi(mini(k.h.leben, l.leben_max), 1 if k.ausgang == "sieg" else 0); l.beende_kampf(k)
			"beute": l.nimm_beute(w.randi_range(-1, l.angebot.karten.size() - 1))
			"schlussstein": l.nimm_schlussstein(l.angebot.wahl[w.randi_range(0, 2)])
			"truhe": l.nimm_truhe()
			"rast": if w.randf() < 0.5: l.raste()
			else: l.schaerfe(w.randi_range(0, l.deck.size() - 1))
			"handel": l.kaufe(0); l.entferne(0); l.verlasse()
			"fund": var i := w.randi_range(0, 2); l.waehle_fund(i if l.fund_geht(i) else 2)
			"auswahl": var o := l.waehlbar(l.angebot.tun); l.waehle_karte(o[w.randi_range(0, o.size() - 1)])
			"wende": l.tiefer()
			"verwerfung": l.nimm_verwerfung(l.angebot.wahl[0])
		spur.append(hash([l.leben, l.lohn, l.erz, l.sohle, l.etage, l.phase, l.deck, l.relikte, l.angebot]))
	return [l.sohle, l.etage, l.ausgang, hash(spur), spur.size()]
func _gleichlauf() -> void:
	var tief := 0
	for s in 40:
		var a := _spiele(s); gleich(_spiele(s), a, "Run %d zweimal" % s); tief = maxi(tief, a[0]); ok(a[2] == "gefallen", "Run %d endet" % s)
		for t in 6: gleich(_spiele(s, 3 + (t * 37 + s * 11) % maxi(a[4], 4)), a, "Run %d mit Speichern" % s)
	print("   tiefster Zufallsrun: Sohle ", tief)

func _wirtschaft() -> void:
	var l := Lauf.neu(1); gleich([l.deck.size(), l.leben, l.lohn, l.sohle], [10, 72, 60, 1], "Anfang"); l.erz = 50; l._falle(); gleich([l.erz, l.ausgang], [30, "gefallen"], "60 % Erz beim Fallen")
	l = Lauf.neu(1); l.leben = 10; gleich(l.rastwert(), 21, "Fuellort heilt 30 %"); l.nimm_verwerfung("knappes_oel"); gleich(l.rastwert(), 14, "Knappes Oel"); l.raste(); gleich(l.leben, 24, "Rast")
	l.schaerfe(0); ok(l.deck[0].plus, "Schaerfen"); l._lade_laden(); gleich([l.angebot.waren.size(), l.angebot.entfernen], [7, 60], "Laden"); l.lohn = 1000; var n := l.deck.size() + l.relikte.size(); ok(l.kaufe(0) and l.kaufe(l.angebot.waren.size() - 1), "Kauf"); gleich(l.deck.size() + l.relikte.size(), n + 2, "Ware da")
	n = l.deck.size(); ok(l.entferne(0) and not l.entferne(0), "nur einmal entfernen"); gleich(l.deck.size(), n - 1, "Karte weg"); l.nimm_verwerfung("alte_rechnung"); gleich(l._preis(100), 140, "Alte Rechnung"); l.lohn = 0; l._lade_laden(); ok(not l.kaufe(0), "Ohne Lohn kein Kauf")
	l.phase = "wende"; l.erz = 80; l.fahre_auf(); gleich([l.erz, l.ausgang, l.phase], [80, "aufgefahren", "ende"], "Auffahren behaelt alles")
	var z := {}; l = Lauf.neu(9); for i in 4000: for k: Dictionary in l._karten("kampf", 3): var r: String = Blatt.daten(k.id).rang; z[r] = z.get(r, 0) + 1
	print("   Raritaeten in 12000 Karten: ", z); ok(z.h > 6500 and z.s > 2900 and z.k > 500, "Raritaeten")

## Jede Wahl jedes Funds, auch in der spaeteren Fassung, bei guter und schlechter Verfassung
func _funde() -> void:
	for id: String in Funde.D:
		for spaet: bool in ([false, true] if Funde.D[id].has("spaeter") else [false]):
			for i in 3:
				var d: Dictionary = Funde.D[id].spaeter if spaet else Funde.D[id]; if i >= d.wahl.size(): continue
				ok(d.wahl[i].text != "" and d.wahl[i].dann != "", "%s %d hat Text" % [id, i])
				for saat in 12:
					var l := Lauf.neu(saat); l.etage = 5; l.spalte = l.plan[5].keys()[0]; l.lohn = 100; l.leben = 5 if saat % 2 else 50; l.phase = "fund"; l.angebot = {"id": id}
					if spaet: l.merk[d.merk] = true
					var vor := [l.deck.size(), l.relikte.size()]; var s := l.waehle_fund(i); var t := "%s %d%s" % [id, i, " spaeter" if spaet else ""]
					ok(l.phase in ["weg", "auswahl", "beute", "kampf"] and l.leben >= 1 and l.leben <= l.leben_max and l.lohn >= 0 and s != "", t + " Zustand"); ok(l.phase == "weg" or not l.angebot.is_empty(), t + " Angebot")
					var ein := {}; for u: Array in d.wahl[i].tun: ein[u[0]] = true
					if ein.has("relikt"): gleich(l.relikte.size(), vor[1] + 1, t + " Relikt")
					if l.phase == "auswahl":
						l.waehle_karte(l.waehlbar(l.angebot.tun)[0]); gleich(l.phase, "weg", t + " danach")
						gleich(l.deck.size() - vor[0], {"schaerfen": 0, "entfernen": -1, "verdoppeln": 1, "tauschen": 0}[d.wahl[i].tun.filter(func(u: Array) -> bool: return u[0] == "wahl")[0][1]], t + " Deck")
					elif l.phase == "beute": l.nimm_beute(0); gleich([l.phase, l.deck.size()], ["weg", vor[0] + 1], t + " Karten")
					elif l.phase == "kampf": var k := l.beginne_kampf(true); k.ausgang = "sieg"; k.h.leben = 20; l.beende_kampf(k); ok(l.phase == "beute" and l.angebot.get("relikt", "") != "", t + " Kampflohn"); l.nimm_beute(-1); gleich([l.phase, l.relikte.size()], ["weg", vor[1] + 1], t + " nach dem Kampf")
	var l := Lauf.neu(3); l.phase = "fund"; l.angebot = {"id": "spieltisch"}; l.lohn = 10; ok(not l.fund_geht(0) and l.fund_geht(1), "Ohne Lohn kein Spiel")
