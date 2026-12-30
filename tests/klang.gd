extends Pruefer
## Musikwahl: Welches Stueck laeuft wo, welche Schicht liegt darueber, und passt sie auf die Laenge ihres Stuecks
func _initialize() -> void: _los.call_deferred()
func _los() -> void:
	var klang: Node = root.get_node("Klang"); gleich(klang.fehlt(), [], "Klaenge fehlen"); var l: Dictionary = klang.stuecke()
	for n: String in l:
		var a := load("res://klang/musik/%s.wav" % n) as AudioStreamWAV; if l[n] == "" or a == null: continue
		var c := load("res://klang/musik/%s_%s.wav" % [n, l[n]]) as AudioStreamWAV; ok(c != null and is_equal_approx(a.get_length(), c.get_length()), "%s und seine Schicht sind verschieden lang" % n)
	var s: Node = load("res://ansicht/spiel.gd").new(); s.st = Stand.new(); gleich(s._stueck("titel"), ["kaue"], "Titel"); gleich(s._stueck("abschluss"), ["kaue"], "Abschluss ohne Abstieg")
	var lauf := Lauf.neu(5, {}, {"aspekt": "hauerin"}); s.st.lauf = lauf; gleich(s._stueck("kaue"), ["kaue"], "In der Kaue bleibt es beim Lied der Kaue")
	lauf.etage = Weg.ETAGEN; var waechter := {}
	for i in Zonen.LISTE.size():
		var z: String = Zonen.LISTE[i]; lauf.zone = z; lauf.sohle = i + 1; var weg: String = "abstieg" if i == 0 else z; var kampf: String = "kampf" if i == 0 else "kampf_" + z
		for w: String in ["weg", "handel", "rast", "fund", "beute", "wende", "verwerfung"]: gleich(s._stueck(w), [weg, i + 1], "Unterwegs in " + z)
		for art: String in ["kampf", "brocken"]: lauf.angebot = {"als": art, "gegner": Zonen.gruppen(z, "schwer" if art == "kampf" else art)[0]}; gleich(s._stueck("kampf"), [kampf, i + 1, art == "brocken"], "%s in %s" % [art, z])
		for g: Array in Zonen.gruppen(z, "waechter"): lauf.angebot = {"als": "waechter", "gegner": g}; var n: String = s._stueck("kampf")[0]; waechter[n] = true; ok(l.get(n, "") == "wut", "Waechter ohne eigenes Stueck: " + n); ok(g[0] == "klopferin" or "auftritt_" + g[0] in klang.LAUTE, "Kein Auftritt: " + g[0])
	gleich(waechter.size(), 12, "Zwoelf verschiedene Stuecke")
	# Die Schichten im laufenden Betrieb
	klang.musik("abstieg", 1); gleich(klang._stueck.abstieg.schicht, klang.STILL, "Sohle 1 bleibt, wie sie war"); var vor: float = klang.STILL
	for so in range(2, 9): var q := {"art": "schatten", "sohle": so}; var x: float = klang._schicht(q); ok(x > vor, "Sohle %d ist nicht dichter als die davor" % so); vor = x
	gleich(klang._schicht({"art": "schatten", "sohle": 40}), vor, "Ab Sohle 8 bleibt es dabei"); gleich(klang.leiern(1, 3.3), 1.0, "Sohle 1 leiert nicht"); gleich(klang.leiern(0, 3.3), 1.0, "Daheim leiert nichts")
	for so in range(2, 60): for t in 40: ok(absf(klang.leiern(so, t * 0.37) - 0.97) < 0.045, "Sohle %d zu stark verstimmt" % so)
	klang.musik("kampf", 1, true); gleich(klang._stueck.kampf.schicht, 0.0, "Brocken sofort hoerbar"); klang.musik("kampf", 1, false); gleich(klang._schicht(klang._stueck.kampf), klang.STILL, "Normaler Kampf ohne Brockenschicht")
	klang.musik("waechter_wal", 3); gleich(klang._stueck.waechter_wal.schicht, klang.STILL, "Der Waechter ist noch ruhig"); klang.setze_spannung(true, false)
	for i in 200: klang._process(0.05)
	gleich(klang._stueck.waechter_wal.schicht, 0.0, "Wut bricht auf"); ok(klang._stueck.kampf.p.stream_paused and klang._stueck.abstieg.p.stream_paused, "Alte Stuecke laufen noch"); klang.setze_spannung(false, false)
	for i in 100: klang._process(0.05)
	gleich(klang._stueck.waechter_wal.schicht, klang.STILL, "Wut klingt ab"); klang.musik("kaue"); gleich(klang._stueck.kaue.p.stream.stream_count, 1, "Das Lied der Kaue hat keine Schicht"); for x: Node in [s.meldungen._flaeche, s.meldungen, s._schleier, s]: x.free()
	fertig("Klang")
