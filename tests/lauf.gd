extends Kampfpruefer
## Grubenplan, Gleichlauf, Speichern und Laden, Wirtschaft des Runs
func _init() -> void: _plaene(10000); _gleichlauf(); _wirtschaft(); _funde(); _funde_neu(); _alter_stand(); puppen(); _segen(); _schrein(); _feuer(); _druck(); _tag(); _tief(); fertig("lauf")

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
func _spiele(saat: int, sprung := -1, start := {}) -> Array:
	var l := Lauf.neu(saat, {}, start); var w := RandomNumberGenerator.new(); w.seed = saat * 31 + 5; var spur := []; var schritt := 0
	while l.phase != "ende" and schritt < 4000:
		schritt += 1; if schritt == sprung: l = Lauf.laden(bytes_to_var(var_to_bytes(l.sichern())))
		match l.phase:
			"weg": var o := l.moeglich(); l.gehe(o[w.randi_range(0, o.size() - 1)])
			"kampf":
				var k := l.beginne_kampf(true); k.h.leben = mini(k.h.leben * 3, 200)
				while k.ausgang == "" and schritt < 4000:
					if not k.wahl.is_empty(): var q: Dictionary = k.wahl[0]; k.loese_wahl(range(q.karten.size()).slice(0, w.randi_range(q.min, q.max)))
					if k.ausgang != "": break
					schritt += 1; if schritt == sprung: k = Kampf.laden(bytes_to_var(var_to_bytes(k.sichern()))); l = Lauf.laden(bytes_to_var(var_to_bytes(l.sichern())))
					if w.randf() < 0.05: k.hebe_arm(k.lebende()[0])
					if not k.traenke.is_empty() and w.randf() < 0.1: k.trinke(0, k.lebende()[0]); if k.ausgang != "": break
					var o := []; for i in k.hand.size(): if k.kann(i): o.append(i)
					if o.is_empty() or w.randf() < 0.08: k.beende_zug()
					else: var n: int = o[w.randi_range(0, o.size() - 1)]; var b := k.lebende(); k.spiele(n, b[w.randi_range(0, b.size() - 1)])
					spur.append(hash([k.h, k.stuetzen, k.gegner, k.hand, k.zieh, k.ablage]))
				k.h.leben = maxi(mini(k.h.leben, l.leben_max), 1 if k.ausgang == "sieg" else 0); l.beende_kampf(k)
			"beute": l.nimm_beutetrank(w.randi_range(-1, 1)); l.nimm_beute(w.randi_range(-1, l.angebot.karten.size() - 1))
			"schlussstein": l.nimm_schlussstein(l.angebot.wahl[w.randi_range(0, 2)])
			"herzstueck": l.nimm_herzstueck((l.angebot.wahl + [""])[w.randi_range(0, l.angebot.wahl.size())])
			"truhe": l.nimm_truhe()
			"segen": l.nimm_segen(w.randi_range(0, l.angebot.wahl.size() - 1))
			"schrein": var o := ["verdoppeln", "fluch", ""] + (["opfern"] if l.angebot.opfer != "" else []); l.nimm_schrein(o[w.randi_range(0, o.size() - 1)])
			"rast": if w.randf() < 0.2 and l.kann_saeubern(): l.saeubere()
			elif w.randf() < 0.2: l.staehle()
			elif w.randf() < 0.3 and l.kann_abschlagen(): l.schlage_ab()
			elif w.randf() < 0.5: l.schaerfe(w.randi_range(0, l.deck.size() - 1))
			elif l.kann_rasten(): l.raste()
			else: l.geh_weiter()
			"handel": l.kaufe(0); l.lege_neu_aus(); l.kaufe(l.angebot.waren.size() - 1); l.entferne(0); l.verlasse()
			"fund": var o := range(l.fund().wahl.size()).filter(func(i: int) -> bool: return l.fund_geht(i)); l.waehle_fund(o[w.randi_range(0, o.size() - 1)])
			"auswahl": var o := l.waehlbar(l.angebot.tun); l.waehle_karte(o[w.randi_range(0, o.size() - 1)])
			"wende": gleich(l.angebot.wahl.size(), 3, "Drei Herzstuecke"); l.tiefer((l.angebot.wahl + [""])[w.randi_range(0, 3)])
			"verwerfung": l.nimm_verwerfung(l.angebot.wahl[0])
		spur.append(hash([l.stein, l.leben, l.lohn, l.erz, l.sohle, l.etage, l.phase, l.deck, l.relikte, l.traenke, l.zone, l.angebot]))
	return [l.sohle, l.etage, l.ausgang, hash(spur), spur.size()]
func _gleichlauf() -> void:
	var tief := 0
	for s in 40:
		var a := _spiele(s); gleich(_spiele(s), a, "Run %d zweimal" % s); tief = maxi(tief, a[0]); ok(a[2] == "gefallen", "Run %d endet" % s)
		for t in 6: gleich(_spiele(s, 3 + (t * 37 + s * 11) % maxi(a[4], 4)), a, "Run %d mit Speichern" % s)
	for s in 24:
		var st := {"segen": true, "warm": s % 2 == 0, "aspekt": Helden.ASPEKTE.keys()[s % Helden.ASPEKTE.size()], "tiefendruck": s % 21, "mods": Segen.tag(20260101 + s) if s % 3 == 0 else []}; var a := _spiele(500 + s, -1, st); gleich(_spiele(500 + s, -1, st), a, "Start %d zweimal" % s); ok(a[2] == "gefallen", "Start %d endet" % s)
		for t in 4: gleich(_spiele(500 + s, 2 + (t * 41 + s * 7) % maxi(a[4], 4), st), a, "Start %d mit Speichern" % s)
	print("   tiefster Zufallsrun: Sohle ", tief)

func _wirtschaft() -> void:
	var l := Lauf.neu(1); gleich([l.deck.size(), l.leben, l.lohn, l.sohle], [10, 76, 60, 1], "Anfang"); l.erz = 50; l._falle(); gleich([l.erz, l.ausgang], [30, "gefallen"], "60 % Erz beim Fallen")
	l = Lauf.neu(1); l.leben = 10; gleich(l.rastwert(), 22, "Fuellort heilt 30 %"); l.nimm_verwerfung("knappes_oel"); gleich(l.rastwert(), 15, "Knappes Oel"); l.raste(); gleich(l.leben, 25, "Rast"); for st in 6: l = Lauf.neu(1); l.leben = 10; l.stein = st; var sagt := l.rastheilung(); l.raste(); gleich(l.leben - 10, sagt, "Der Fuellort verspricht nicht zu viel, %d Stein" % st)
	l.schaerfe(0); ok(l.deck[0].plus, "Schaerfen"); l._lade_laden(); var arten := {}; for x: Dictionary in l.angebot.waren: arten[x.was] = arten.get(x.was, 0) + 1
	gleich([arten, l.angebot.entfernen, l.angebot.waren.slice(0, 7).map(func(x: Dictionary) -> bool: return Blatt.fuer_alle(x.id))], [{"karte": 7, "relikt": 3, "trank": 3}, 60, [false, false, false, false, false, true, true]], "Laden: 14 Dinge"); l.lohn = 1000; var n := l.deck.size() + l.relikte.size() + l.traenke.size(); ok(l.kaufe(0) and l.kaufe(6) and l.kaufe(l.angebot.waren.size() - 1), "Kauf"); gleich(l.deck.size() + l.relikte.size() + l.traenke.size(), n + 3, "Ware da")
	n = l.deck.size(); ok(l.entferne(0) and not l.entferne(0), "nur einmal entfernen"); gleich(l.deck.size(), n - 1, "Karte weg"); l.nimm_verwerfung("alte_rechnung"); gleich(l._preis(100), 140, "Alte Rechnung"); l.lohn = 0; l._lade_laden(); ok(not l.kaufe(0), "Ohne Lohn kein Kauf")
	l.phase = "wende"; l.erz = 80; l.fahre_auf(); gleich([l.erz, l.ausgang, l.phase], [80, "aufgefahren", "ende"], "Auffahren behaelt alles")
	var z := {}; l = Lauf.neu(9); for i in 4000: for k: Dictionary in l._karten("kampf", 3): var r: String = Blatt.daten(k.id).rang; z[r] = z.get(r, 0) + 1
	print("   Raritaeten in 12000 Karten: ", z); ok(z.h > 6500 and z.s > 2900 and z.k > 500, "Raritaeten")

## Jede Wahl jedes Funds, auch in der spaeteren Fassung und in Folgeschritten, bei guter und schlechter Verfassung
func _funde() -> void:
	for id: String in Funde.D:
		var basis: Dictionary = Funde.D[id]; var asp: String = {"marthe": "hauerin", "jost": "koehler", "hedwig": "markscheiderin", "pirmin": "vogelwart"}[basis.get("held", "marthe")]
		var teile := [[false, ""]]
		if basis.has("spaeter"): teile.append([true, ""])
		if basis.has("schritte"): for sc: String in basis.schritte: teile.append([false, sc])
		for teil: Array in teile:
			var spaet: bool = teil[0]; var schritt: String = teil[1]
			var d: Dictionary = basis.spaeter if spaet else basis.schritte[schritt] if schritt != "" else basis
			for i in d.wahl.size():
				ok(d.wahl[i].text != "" and d.wahl[i].dann != "", "%s %d hat Text" % [id, i])
				for saat in 6:
					var l := Lauf.neu(saat, {}, {"aspekt": asp}); l.etage = 5; l.spalte = l.plan[5].keys()[0]; l.lohn = 120; l.leben = 5 if saat % 2 else 50; l.phase = "fund"; l.angebot = {"id": id} if schritt == "" else {"id": id, "schritt": schritt}
					if spaet: l.merk[d.merk] = true
					l.nimm_relikt("korb"); l.nimm_trank("kaffee"); l.stein = 1; l.brand = 1; l.abweichung = 1; l.gefangen = [{"id": "tropfling", "n": 2}]; if d.wahl[i].get("braucht", [""])[0] == "fluch": l.nimm_karte("schachtschuld")
					l.leben = mini(l.leben, l.leben_max); var vor := [l.deck.size(), l.relikte.size()]; var ein := {}; for u: Array in d.wahl[i].tun: ein[u[0]] = ein.get(u[0], 0) + 1
					var geht := l.fund_geht(i); if not geht: ok(not d.wahl[i].get("braucht", []).is_empty(), id); continue
					var s := l.waehle_fund(i); var t := "%s %d%s%s" % [id, i, " spaeter" if spaet else "", " " + schritt if schritt != "" else ""]
					ok(l.phase in ["weg", "fund", "auswahl", "beute", "kampf"] and l.leben >= 1 and l.leben <= l.leben_max and l.lohn >= 0 and s != "" and l.traenke.size() <= l.guertel(), t + " Zustand"); ok(l.phase == "weg" or not l.angebot.is_empty(), t + " Angebot")
					if ein.has("relikt") and not ein.has("relikt_weg"): ok(l.relikte.size() >= vor[1] + ein.relikt, t + " Relikt")
					var deck: int = vor[0] + ein.get("karte", 0) + ein.get("karte_rang", 0) + ein.get("karte_legende", 0) + ein.get("fluch", 0); if not ein.has("glueck"): gleich(l.deck.size(), deck, t + " Karten")
					if l.phase == "auswahl":
						var tun_a: Array = d.wahl[i].tun.filter(func(u: Array) -> bool: return u[0] == "wahl")[0]; var n_w := 0
						while l.phase == "auswahl" and n_w < 5: n_w += 1; l.waehle_karte(l.waehlbar(l.angebot.tun)[0])
						gleich(l.phase, "weg", t + " danach")
						gleich(l.deck.size() - deck, {"schaerfen": 0, "entfernen": -n_w, "verdoppeln": n_w, "tauschen": 0}[tun_a[1]], t + " Deck")
					elif l.phase == "beute": l.nimm_beute(0); gleich([l.phase, l.deck.size()], ["weg", deck + 1], t + " Beute")
					elif l.phase == "kampf": var r: int = l.relikte.size(); var k := l.beginne_kampf(true); k.ausgang = "sieg"; k.h.leben = 20; l.beende_kampf(k); ok(l.phase == "beute" and l.angebot.get("relikt", "") != "", t + " Kampflohn"); l.nimm_beute(-1); ok(l.phase == "weg" and l.relikte.size() >= r + 1, t + " nach dem Kampf")
	var l := Lauf.neu(3); l.phase = "fund"; l.angebot = {"id": "spieltisch"}; l.lohn = 10; ok(not l.fund_geht(0) and l.fund_geht(1), "Ohne Lohn kein Spiel")
	gleich(Funde.D.size(), 105, "Zahl der Funde"); for q: String in Zonen.LISTE: ok(Funde.D.values().filter(func(d: Dictionary) -> bool: return d.get("zone", "") == q).size() >= 9, "genug eigene Funde: " + q)
	# Held-Filter und mehrstufiges Speichern/Laden
	for h_a: Array in [["hauerin", "marthe"], ["koehler", "jost"], ["markscheiderin", "hedwig"], ["vogelwart", "pirmin"]]:
		var lh := Lauf.neu(17, {}, {"aspekt": h_a[0]}); var eigen_da := false
		for n in 80: var f := lh._fund(); ok(Funde.D[f].get("held", "") in ["", h_a[1]], "Fremder Held-Fund %s bei %s" % [f, h_a[1]]); if Funde.D[f].get("held", "") == h_a[1]: eigen_da = true
		ok(eigen_da, "Eigene Story-Funde tauchen auf fuer " + h_a[1])
	var lm := Lauf.neu(5); lm.phase = "fund"; lm.angebot = {"id": "tiefenschacht"}; lm.waehle_fund(0); gleich([lm.phase, lm.angebot.schritt], ["fund", "s2"], "Mehrstufiger Fund Schritt 2")
	lm = Lauf.laden(lm.sichern()); gleich([lm.phase, lm.angebot.schritt, lm.fund().wahl.size()], ["fund", "s2", 2], "Mehrstufiger Fund gespeichert")
	# Temp-Effekte: Kampf-Dauer, Sohlen-Dauer und Speichern
	var lt := Lauf.neu(9); lt._f(["temp", 2, {"haken": [["kampfstart", [["wucht", 3]]]]}]); lt._f(["temp", 0, {"lauf": {"auswahl": 1}}, "sohle"]); lt = Lauf.laden(lt.sichern()); gleich(lt.lauf_wert("auswahl"), 1, "Sohlen-Effekt")
	for c in 3: _kampf(lt, ["tropfling"]); var kt := lt.beginne_kampf(true); gleich(kt.h.wucht, 3 if c < 2 else 0, "Temp-Wucht Kampf %d" % c); kt.ausgang = "sieg"; lt.beende_kampf(kt); lt.nimm_beute(-1)
	lt.phase = "wende"; lt.angebot = {"wer": "", "wahl": lt._herzen()}; lt.tiefer(""); gleich(lt.lauf_wert("auswahl"), 0, "Sohlen-Effekt nach Tiefergehen weg")
	# Was die Wahl verspricht, muss auch geschehen: Zahlen im Text und in den Wirkungen vergleichen
	for id: String in Funde.D:
		var bs: Dictionary = Funde.D[id]; var alle_d: Array = [bs] + ([bs.spaeter] if bs.has("spaeter") else []) + (bs.schritte.values() if bs.has("schritte") else [])
		for d: Dictionary in alle_d: for x: Dictionary in d.wahl: for u: Array in x.tun: _verspricht(id, x, u)
## Hoechstes Leben gibt gleich so viel Leben dazu. Was die Wahl danach abzieht, ist deshalb um so viel groesser als im Text.
## Jede Wahl jedes Funds mit jeder Figur und frischem Spielstand: Anfangs fehlen den Neuen noch ganze Kartenraenge
func _funde_neu() -> void:
	for asp: String in ["hauerin", "koehler", "markscheiderin", "vogelwart"]:
		for id: String in Funde.D:
			for spaet in ([false, true] if Funde.D[id].has("spaeter") else [false]):
				var d: Dictionary = Funde.D[id].spaeter if spaet else Funde.D[id]
				for i in d.wahl.size():
					var l := Lauf.neu(7 + i, Fortschritt.new().ausbau(), {"aspekt": asp}); if spaet: l.merk[d.merk] = true
					l.lohn = 999; l.phase = "fund"; l.angebot = {"id": id}; if not l.fund_geht(i): l.nimm_trank(l.zufallstrank()); l.nimm_relikt("korb")
					if not l.fund_geht(i): continue
					var vor := l.deck.size(); l.waehle_fund(i); ok(not d.wahl[i].tun.any(func(t: Array) -> bool: return t[0] == "karte_rang") or l.deck.size() > vor, "%s %d gibt %s keine Karte" % [id, i, asp])
		var l := Lauf.neu(3, Fortschritt.new().ausbau(), {"aspekt": asp}); l._lade_schrein(); ok(l.angebot.karte != "", "Schrein mit " + asp)
		l.phase = "auswahl"; l.angebot = {"tun": "tauschen"}; var n := l.deck.size(); l.waehle_karte(0); gleich(l.deck.size(), n, "Tauschen mit " + asp)
func _verspricht(id: String, x: Dictionary, u: Array) -> void:
	if not u[0] in ["lohn", "leben", "max", "erz", "heile"]: return
	var mit := 0; if u[0] == "leben": for v: Array in x.tun: if v[0] == "max": mit += maxi(int(v[1]), 0)
	ok(str(absi(int(u[1]) + mit)) in x.folge, "%s: %s steht nicht in „%s“" % [id, u, x.folge])
## Ein Abstieg aus einer aelteren Fassung laesst sich weiterspielen: unbekannte Kennungen fallen heraus, Neues bekommt Anfangswerte
func _alter_stand() -> void:
	var l := Lauf.neu(5); l.sohle = 2; l.verwerfungen.assign(["nasses_holz", "harter_berg"]); l.relikte.assign(["korb", "gibtesnicht"]); var d := l.sichern(); for f in ["zone", "traenke", "trank_glueck"]: d.erase(f)
	var m := Lauf.laden(d); gleich([m.verwerfungen, m.relikte, m.zone, m.traenke, m.trank_glueck], [["harter_berg"], ["korb"], "alter_mann", [], 35], "Alter Stand")
	l.phase = "verwerfung"; l.angebot = {"wahl": ["sinterwasser", "nasses_holz"]}; m = Lauf.laden(l.sichern()); ok(m.phase == "weg" or not m.angebot.wahl.is_empty(), "Alte Verwerfungen zur Wahl")

## Stellt sie vor einen Kampf. Wer noch nirgends steht, steht dann auf dem ersten Knoten
func _kampf(l: Lauf, gegner: Array) -> void:
	l.phase = "kampf"; l.angebot = {"gegner": gegner}; if l.etage < 0: l.etage = 0; l.spalte = l.plan[0].keys()[0]
func _segen() -> void:
	for id: String in Segen.D:
		var d: Dictionary = Segen.D[id]; ok(d.text != "" and Stil.gibt(d.bild), "Segen " + id)
		var asp: String = {"marthe": "hauerin", "jost": "koehler", "hedwig": "markscheiderin", "pirmin": "vogelwart"}[d.get("held", "marthe")]
		for saat in 8:
			var l := Lauf.neu(saat, {}, {"segen": true, "aspekt": asp}); gleich(l.phase, "segen", "Beginnt mit dem Segen"); l.angebot = {"wahl": [d.duplicate(true)]}; var vor := l.deck.size(); l = Lauf.laden(l.sichern()); l.nimm_segen(0); var n := 0
			while l.phase == "auswahl" and n < 5: n += 1; l.waehle_karte(l.waehlbar(l.angebot.tun)[0])
			if l.phase == "beute": l.nimm_beute(0); n = 1
			gleich(l.phase, "weg", id + " fuehrt auf den Weg"); gleich(l.angebot, {}, id + " raeumt auf"); ok(l.lohn >= 0 and l.leben > 0 and l.leben <= l.leben_max, id + " Zustand")
			var soll: int = {"aufraeumen": -1, "auslegen": 1, "abdruck": 1, "fachstueck": 1, "ausmisten": -1, "pfand": 1, "schwur": 1, "leichtsinn": -1}.get(id, 0); gleich(l.deck.size() - vor, soll, id + " Deck"); if id in ["pfand", "schwur", "letztes_hemd"]: ok(l.relikte.size() >= (2 if id == "pfand" else 1), id + " Relikte")
			gleich(n, {"aufraeumen": 1, "umlernen": 2, "schaerfen": 1, "auslegen": 1, "abdruck": 1, "fachstueck": 1, "ausmisten": 1, "leichtsinn": 2, "schleifwut": 3}.get(id, 0), id + " Zahl der Wahlen")
	var arten := {}; for s in 200: var o: Array = Lauf.neu(s, {}, {"segen": true}).angebot.wahl; arten[o.map(func(x: Dictionary) -> String: return x.art)] = true
	gleich(arten.keys(), [["sicher", "deck", "taktik", "gier", "herz"]], "Fuenf Angebote"); gleich(Lauf.neu(1, {"kaue": []}, {"segen": true}).angebot.wahl.size(), 4, "Ohne Ausbau vier")
	var l := Lauf.neu(3, {}, {"segen": true}); l.nimm_segen(4); ok(Relikte.herz(l.relikte[0]) and l.ohne_stein, "Herzstueck statt Schlussstein"); l.etage = Weg.TRUHE - 1; l.spalte = l.plan[l.etage].keys()[0]; l.gehe(l.moeglich()[0]); ok(l.phase == "truhe" and l.schluss == "", "Truhe gibt dann ein Relikt")
	# Schlafpulver: drei leichte Kaempfe, die weder Patina noch Unversehrt zaehlen
	l = Lauf.neu(3, {}, {"segen": true, "warm": true}); gleich(l.angebot.wahl[0].art, "warm", "Schlafpulver"); l.nimm_segen(0); l.relikte.assign(["glocke"])
	for i in 4:
		l.phase = "kampf"; l.etage = 0; l.spalte = l.plan[0].keys()[0]; l.angebot = {"gegner": ["puppe"]}; var k := l.beginne_kampf(true); gleich(k.gegner[0].leben, 1 if i < 3 else _hart("leicht"), "Kampf %d" % i); k.ausgang = "sieg"; l.beende_kampf(k); l.nimm_beute(-1)
	gleich([l.stat.get("unversehrt", 0), l.reife.get("glocke", 0)], [1, 1], "Geschenktes zaehlt nicht")

func _schrein() -> void:
	var da := 0; for s in 400: var l := Lauf.neu(s); for e: Dictionary in l.plan: for k: Dictionary in e.values(): if k.art == "schrein": da += 1; ok(not k.dunkel, "Schrein ist zu sehen")
	ok(da > 340 and da <= 400, "Fast immer ein Schrein: %d" % da)
	for was: String in ["verdoppeln", "opfern", "fluch", ""]:
		for s in 20:
			var l := Lauf.neu(s); l.relikte.assign(["glocke", "korb"]); l.phase = "schrein"; l._lade_schrein(); var a := l.angebot.duplicate(); l = Lauf.laden(l.sichern()); gleich(l.angebot, a, "Schrein gespeichert"); var vor := l.deck.size(); var t := l.nimm_schrein(was)
			if was == "verdoppeln": gleich([l.phase, l.angebot.tun], ["auswahl", "verdoppeln"], "Verdoppeln"); l.waehle_karte(0)
			gleich([l.phase, l.deck.size() - vor], ["weg", {"verdoppeln": 1, "fluch": 2}.get(was, 0)], "Schrein " + was); if was == "opfern": ok(not a.opfer in l.relikte and l.relikte.size() >= 3 and t != "", "Opfer")
			if was == "fluch": ok(l.deck[-1].plus and l.deck[-1].id == a.karte and l.deck[-2].id == a.fluch and Blatt.daten(a.fluch).name in t, "Fluch und Karte")
	var l := Lauf.neu(1); l.nimm_relikt("talisman"); var n := l.deck.size(); l.nimm_karte("schachtschuld"); gleich([l.deck.size(), l.schutz], [n, Relikte.D.talisman.lauf.fluch_schutz - 1], "Talisman"); l.schutz = 0; l.nimm_karte("schachtschuld"); gleich(l.deck.size(), n + 1, "Talisman ist verbraucht")
	while l.deck.size() > 5: l.deck.remove_at(0)
	gleich([l.waehlbar("entfernen"), l.waehlbar("tauschen"), 4 in l.waehlbar("verdoppeln"), 4 in l.waehlbar("schaerfen")], [[4], [4], false, false], "Flueche: immer zu entfernen, nie zu schaerfen oder zu verdoppeln"); l.lohn = 500; l._lade_laden(); ok(not l.entferne(0) and l.entferne(4), "Auch beim Troedler")

func _feuer() -> void:
	for s in 150:
		var l := Lauf.neu(s); var b := 0; var f := 0; for e: Dictionary in l.plan: for k: Dictionary in e.values(): b += int(k.art == "brocken"); f += int(k.has("brennt")); ok(not k.has("brennt") or k.art == "brocken" and Kampf.BRENNT.has(k.brennt), "Nur Brocken brennen")
		gleich(f, mini(2, b), "Zwei brennen"); l.nimm_verwerfung("glimmende_brocken"); f = 0; for e: Dictionary in l.plan: for k: Dictionary in e.values(): f += int(k.has("brennt"))
		gleich(f, b, "Glimmende Brocken: alle"); var w := l.waechter(); gleich(Lauf.laden(l.sichern()).waechter(), w, "Der Waechter steht fest"); l.etage = Weg.ETAGEN - 1; l.spalte = l.plan[l.etage].keys()[0]; l.gehe(-1 if l.moeglich().is_empty() else l.moeglich()[0]); gleich(l.angebot.gegner, w[0], "Vorschau stimmt")
	var l := Lauf.neu(4); var wo := []; for e in l.plan.size(): for s: int in l.plan[e]: if l.plan[e][s].has("brennt"): wo = [e, s]
	l.etage = wo[0]; l.spalte = wo[1]; _kampf(l, ["puppe"]); l.nimm_relikt("schlagwetter_zeiger"); var k := l.beginne_kampf(true); ok(k.gegner[0].leben in [roundi(_hart("brocken") * 0.8), _hart("brocken")], "Schlagwetter-Zeiger: %d" % k.gegner[0].leben); k.ausgang = "sieg"; var g := l.deck.filter(func(c: Dictionary) -> bool: return c.plus).size(); l.beende_kampf(k)
	ok(l.angebot.has("relikt") and l.angebot.get("trank", "") != "" and l.angebot.has("geschaerft"), "Beute vom Feuer"); gleich([l.deck.filter(func(c: Dictionary) -> bool: return c.plus).size(), l.stat.sieg_brennend, l.brocken_sohle], [g + 1, 1, 1], "geschaerft und gezaehlt")
	# Troedler und Fuellort
	for s in 60: l = Lauf.neu(s, {}, {"aspekt": Helden.ASPEKTE.keys()[s % Helden.ASPEKTE.size()]}); l._lade_laden(); var ids: Array = l.angebot.waren.map(func(x: Dictionary) -> String: return x.was + x.id); gleich([ids.size(), ids.filter(func(x: String) -> bool: return ids.count(x) > 1)], [13, []], "Auslage %d ohne Doppelte" % s)
	l = Lauf.neu(5); l.lohn = 1000; l._lade_laden(); gleich(l.angebot.waren.filter(func(x: Dictionary) -> bool: return x.get("halb", false)).size(), 1, "Ein halber Preis"); for p: int in [40, 70, 100]: var vor := l.lohn; gleich(l.preis_neu(), p, "Preis"); ok(l.lege_neu_aus(), "neu ausgelegt"); gleich(vor - l.lohn, p, "bezahlt")
	ok(l.preis_neu() == -1 and not l.lege_neu_aus(), "Dreimal ist Schluss"); l = Lauf.neu(5, {"kaue": []}); l._lade_laden(); gleich([l.preis_neu(), l.kann_saeubern()], [-1, false], "Ohne Ausbau nicht")
	l = Lauf.neu(5); l.phase = "rast"; l.leben = 40; l.staehle(); gleich([l.phase, l.leben, l.gestaehlt], ["weg", 45, true], "Staehlen"); _kampf(l, ["puppe"]); k = l.beginne_kampf(true); gleich(k.h.wucht, 2, "2 Wucht"); k.ausgang = "sieg"; l.beende_kampf(k); _kampf(l, ["puppe"]); gleich(l.beginne_kampf(true).h.wucht, 0, "nur einmal")
	l.phase = "rast"; l.saeubere(); l.waehle_karte(0); ok(l.phase == "weg" and not l.kann_saeubern(), "Saeubern einmal je Sohle"); l.sohle = 2; ok(l.kann_saeubern(), "auf der naechsten wieder")

## 200 Leben, wie sie in dieser Kampfart auf Sohle 1 stehen
func _hart(art: String) -> int: return roundi(200 * Tiefe.art_leben(art))
func _druck() -> void:
	gleich(Tiefe.DRUCK.size(), 20, "20 Stufen"); var brocken := [0, 0]
	for d in 21:
		var l := Lauf.neu(7, {}, {"tiefendruck": d}); gleich([l.druck(), l.leben_max, l.guertel(), l.deck.size()], [d, 76 if d < 14 else 70, 3 if d < 11 else 2, 10 if d < 10 else 11], "Druck %d Anfang" % d); gleich(l.leben, l.leben_max if d < 6 else l.leben_max * 90 / 100, "Druck %d Leben" % d); gleich(l._preis(100), 100 if d < 8 else 110, "Druck %d Preise" % d)
		for a: Array in [["kampf", d >= 7, 0.0, "leicht"], ["brocken", d >= 7, 0.12 if d >= 3 else 0.0, "brocken"], ["waechter", d >= 7, 0.15 if d >= 4 else 0.0, "waechter"]]:
			l.phase = "kampf"; l.etage = 0; l.spalte = l.plan[0].keys()[0]; l.angebot = {"gegner": ["schlaeger"]}; if a[0] == "waechter": l.etage = Weg.ETAGEN
			elif a[0] == "brocken": l.plan[0][l.spalte].art = "brocken"
			var k := l.beginne_kampf(true); var g: Dictionary = k.gegner[0]; ok(absf(g.leben - _hart(a[3]) * (1.1 if a[1] else 1.0) * (1.0 + a[2])) <= 1.0, "Druck %d %s Leben %d" % [d, a[0], g.leben]); gleich(g.wucht, 1 if a[0] == "brocken" and d >= 17 else 0, "Druck %d Wucht" % d); ok((g.deckung > 0) == (a[0] == "waechter" and d >= 19), "Druck %d Deckung" % d)
			g.wucht = 0; ok(absf(k.hieb(g, 100) - 100.0 * Tiefe.art_schaden(a[3]) * (1.0 + (0.1 if d >= 2 else 0.0) + (0.1 if d >= 16 else 0.0)) * (1.15 if a[0] == "waechter" and d >= 4 else 1.0)) <= 1.0, "Druck %d %s Schaden %d" % [d, a[0], k.hieb(g, 100)])
	for s in 300: for i in 2: for e: Dictionary in Lauf.neu(s, {}, {"tiefendruck": i}).plan: for k: Dictionary in e.values(): brocken[i] += int(k.art == "brocken")
	ok(brocken[1] > brocken[0] * 1.2 and brocken[1] < brocken[0] * 1.5, "Mehr Brocken: %s" % [brocken])
	# Erz, zwei Waechter, frei werdende Stufen
	var l := Lauf.neu(7, {}, {"tiefendruck": 20}); l.sohle = 3; l.zone = Zonen.LISTE[2]; gleich(l.waechter().size(), 2, "Zwei Waechter"); l.etage = Weg.ETAGEN; l.phase = "kampf"; l.angebot = {"gegner": l.waechter()[0]}; var k := l.beginne_kampf(true); var saat := k.z.seed; k.ausgang = "sieg"; k.h.leben = 30; l.beende_kampf(k)
	gleich([l.phase, l.angebot.gegner, l.leben], ["kampf", l.waechter()[1], l.leben_max], "Der zweite folgt sofort"); l = Lauf.laden(l.sichern()); k = l.beginne_kampf(true); ok(k.z.seed != saat, "eigener Zufall"); k.ausgang = "sieg"; l.beende_kampf(k); gleich([l.phase, l.stat.druck_frei_hoch, l.stat.tiefendruck_hoch], ["beute", 20, 20], "danach Beute"); l.nimm_beute(-1); gleich([l.phase, l.angebot.wahl.size(), l.angebot.wer], ["wende", 3, l.waechter()[1][0]], "dann genau eine Begegnung")
	l = Lauf.neu(7, {}, {"tiefendruck": 4}); l.sohle = 3; l.etage = Weg.ETAGEN; _kampf(l, ["puppe"]); k = l.beginne_kampf(true); k.ausgang = "sieg"; var o := Lauf.neu(7); o.sohle = 3; o.etage = Weg.ETAGEN; o.phase = "kampf"; o.angebot = {"gegner": ["puppe"]}; l.beende_kampf(k); o.beende_kampf(k); gleich([l.erz, l.stat.druck_frei_hoch, o.stat.druck_frei_hoch], [roundi(o.erz * 1.2), 5, 1], "Mehr Erz, naechste Stufe frei")

func _tag() -> void:
	var alle := {}
	for t in 400: var a := Segen.tag(20260101 + t); gleich(Segen.tag(20260101 + t), a, "Tag gleich"); ok(a.size() == 3 and a[0] != a[1] and a[1] != a[2] and a[0] != a[2], "drei verschiedene"); for m: String in a: alle[m] = true
	gleich(alle.size(), Segen.TAG.size(), "Jede Tagesregel kommt vor")
	for m: String in Segen.TAG:
		var l := Lauf.neu(20261228, {}, {"tag": 20261228, "mods": [m]}); gleich(Lauf.neu(20261228, {}, {"tag": 20261228, "mods": [m]}).sichern(), l.sichern(), m + " zweimal gleich"); _kampf(l, ["puppe"]); var k := l.beginne_kampf(true); var n := Lauf.neu(20261228)
		match m:
			"zwei_steine": gleich(l.steine().size(), 1, m); l.nimm_schlussstein(l._steine_frei()[0]); gleich(l.steine().size(), 2, m)
			"fliegendes_deck": gleich(k.hand.size(), 7, m)
			"zahltag": gleich(l._preis(100), 150, m)
			"frisch_geschliffen": ok(l.deck.all(func(c: Dictionary) -> bool: return c.plus), m)
			"schwere_last": gleich([l.deck.size() >= n.deck.size() + 2, l.relikte.size() >= 2], [true, true], m)
			"duenne_haut": gleich([l.leben_max, k.h.licht], [56, 4], m)
			"alte_bekannte": gleich([k.gegner[0].leben, k.h.wucht], [roundi(200 * Tiefe.art_leben("leicht") * 1.2), 2], m)
			"doppelte_brocken": ok(l.plan != n.plan, m)
			"glutrot": ok(l.plan.all(func(e: Dictionary) -> bool: return e.values().all(func(q: Dictionary) -> bool: return q.art != "brocken" or q.has("brennt"))), m)
			_: ok(false, "ungeprueft: " + m)
	for a: String in Helden.ASPEKTE: var d: Dictionary = Helden.ASPEKTE[a]; var l := Lauf.neu(3, {"tausch": [["hauen", "schraemen"]], "scharf": ["strebe"]}, {"aspekt": a}); gleich([l.leben_max, l.deck.size()], [d.leben, d.deck.size()], "Aspekt " + a); ok(d.relikte.all(func(r: String) -> bool: return r in l.relikte), "Aspekt %s Relikte" % a)

## Sehr tief: Herzstuecke und Verwerfungen gehen nie aus, Leben bleibt im Rahmen
func _tief() -> void:
	for s in 30:
		var l := Lauf.neu(s); l.nimm_schlussstein("risse"); l.phase = "weg"
		for i in 30:
			l.phase = "wende"; l.angebot = {"wer": "", "wahl": l._herzen()}; gleich(l.angebot.wahl.size(), 3, "Sohle %d Herzstuecke" % l.sohle); var h: String = l.angebot.wahl[s % 3]; l.tiefer(h); ok(l.sohle >= 5 or not Relikte.TIEFEN_HERZ.has(h), "Tiefenherz erst spaeter"); ok(h in l.relikte, "Herz mitgenommen"); if l.phase != "verwerfung": ok(false, "keine Verwerfung auf Sohle %d" % l.sohle); break
			l.nimm_verwerfung(l.angebot.wahl[s % l.angebot.wahl.size()]); ok(l.leben_max >= 10 and l.leben >= 1 and l.leben <= l.leben_max, "Leben im Rahmen"); l = Lauf.laden(l.sichern()); _kampf(l, ["schlaeger", "puppe"]); var k := l.beginne_kampf(true); ok(k.h.licht >= 0 and k.gegner[0].leben > 0, "Kampf auf Sohle %d" % l.sohle)
		ok(l.steine().size() <= Relikte.SCHLUSSSTEINE.size() and l.sohle == 31, "Sohle 31")

