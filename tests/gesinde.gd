extends Kampfpruefer
## Das Gesinde: Texte, Reihenfolge der Kapitel, Neuladen, Relikte nach Brocken und die Herzstuecke nach dem Waechter
func _init() -> void: _texte(); _kapitel(); _relikte(); _herzen(); _odilie(); fertig("gesinde")
func _texte() -> void:
	gleich([Wesen.VON.keys(), Wesen.D.size()], [Zonen.LISTE, 4], "Ein Wesen je Gebiet"); var alle := []
	for w: String in Wesen.D:
		var d: Dictionary = Wesen.D[w]; gleich([d.kapitel.size(), d.zwischen.size(), d.gruss.keys(), d.rat.size()], [Wesen.KAPITEL, 8, Helden.D.keys(), 2], w + " vollstaendig")
		for k: Array in d.kapitel: ok(k.size() >= 3 and k.size() <= 5, w + ": Laenge eines Kapitels"); alle.append_array(k)
		for k: Array in d.zwischen: alle.append_array(k)
		alle.append_array(d.gruss.values() + d.rat)
	for z: String in Zonen.LISTE: for g: Array in Zonen.gruppen(z, "waechter"): ok(Wesen.WAECHTER.has(g[0]), "Satz ueber " + g[0])
	for h: String in Relikte.HERZ.keys() + Relikte.TIEFEN_HERZ.keys(): ok(Relikte.daten(h).get("sage", "") != "", "Zeile fuer " + h); alle.append(Relikte.daten(h).sage)
	alle.append_array(Wesen.WAECHTER.values()); for t: String in alle: ok(t.length() <= 210, "Zu lang: " + t); ok(alle.count(t) == 1, "Doppelt: " + t)
	for z: String in Wesen.FUENFTE.zeilen: ok(z.get_slice(":", 0) in Wesen.D.keys() + ["-"], "Sprecher: " + z)
func _da(f: Fortschritt, zone: String, held := "marthe", probe := false) -> Lauf:
	var l := Lauf.neu(5, f.ausbau(), {"aspekt": Helden.D[held].aspekte[0], "probe": probe}); l.zone = zone; l.phase = "wende"; l.angebot = {"wer": Zonen.gruppen(zone, "waechter")[0][0], "wahl": l._herzen()}; return l
func _kapitel() -> void:
	var f := Fortschritt.new()
	for k in Wesen.KAPITEL:
		var l := _da(f, "meer"); var w := Wesen.waehle(f, l); gleich([w.wer, w.dazu.ebbe], ["ebbe", k + 1], "Kapitel %d" % (k + 1)); for s: String in Wesen.D.ebbe.kapitel[k]: ok(s in w.zeilen, "Satz fehlt")
		ok(Wesen.WAECHTER.krake in w.zeilen, "Was der Waechter war"); gleich(Wesen.waehle(f, l), w, "Ohne Hoeren kommt dasselbe noch einmal"); gleich(w.rat, Wesen.D.ebbe.rat[1 if k == 5 else 0], "Rat")
		l.angebot["wort"] = w; l = Lauf.laden(bytes_to_var(var_to_bytes(l.sichern()))); gleich(l.angebot.wort, w, "Wort im Spielstand"); f.hoere(w); f = Fortschritt.laden(bytes_to_var(var_to_bytes(f.sichern()))); gleich(f.wesen.ebbe, k + 1, "gehoert")
	ok("g_ebbe" in f.ungelesen, "Steht im Schichtbuch"); var z := {}; for i in 8: var w := Wesen.waehle(f, _da(f, "meer")); z[w.zeilen[-1]] = true; f.hoere(w)
	gleich([z.size(), f.wesen.ebbe], [8, 6], "Acht Zwischenworte"); var j := Wesen.waehle(f, _da(f, "meer", "jost")); gleich(j.zeilen[0], Wesen.D.ebbe.gruss.jost, "Jost wird begruesst"); f.hoere(j); ok(not Wesen.D.ebbe.gruss.jost in Wesen.waehle(f, _da(f, "meer", "jost")).zeilen, "Aber nur einmal")
	var p := Wesen.waehle(f, _da(f, "alter_mann", "marthe", true)); gleich([p.dazu, p.zeilen[0]], [{}, Wesen.D.muhme.kapitel[0][0]], "Probeschicht: stellt sich vor, zaehlt nicht")
	for n: String in Wesen.D: f.wesen[n] = 6
	gleich(Wesen.waehle(f, _da(f, "himmel", "marthe", true)).wer, "unruh", "Probeschicht ohne die fuenfte"); var w5 := Wesen.waehle(f, _da(f, "himmel")); gleich(w5.wer, "fuenfte", "Der fuenfte Platz"); f.hoere(w5); gleich(Wesen.waehle(f, _da(f, "himmel")).wer, "unruh", "Nur einmal")
	var alt := f.sichern(); for n: String in ["wesen", "gesprochen"]: alt.erase(n)
	gleich(Wesen.waehle(Fortschritt.laden(alt), _da(f, "himmel")).dazu.unruh, 1, "Spielstand vor 0.9 faengt vorn an")
## Jeder Brocken gibt ein Relikt, und wenn keines mehr uebrig ist, etwas anderes
func _relikte() -> void:
	for leer in 2: for s in 40:
		var l := Lauf.neu(s); if leer == 1: l.relikte.assign(Relikte.D.keys())
		l.gehe(l.moeglich()[0]); l.phase = "kampf"; l.angebot = {"gegner": ["steiger"], "als": "brocken"}; l.erz = 0; var scharf := l.deck.filter(func(c: Dictionary) -> bool: return c.plus).size(); var k := l.beginne_kampf(true); k.ausgang = "sieg"; l.beende_kampf(k)
		if leer == 0: ok(l.angebot.relikt != "" and not l.angebot.has("ersatz"), "Brocken ohne Relikt"); var r: String = l.angebot.relikt; l.nimm_beute(-1); ok(r in l.relikte, "Relikt eingesteckt")
		else: gleich([l.angebot.relikt, l.angebot.ersatz != "", l.erz == l.angebot.erz, l.angebot.erz >= Lauf.ERZ.brocken * 2, l.deck.filter(func(c: Dictionary) -> bool: return c.plus).size() > scharf], ["", true, true, true, true], "Ersatz")
func _herzen() -> void:
	for s in 20:
		var l := Lauf.neu(s); l.etage = Weg.ETAGEN; l.phase = "kampf"; l.angebot = {"gegner": l.waechter()[0]}; var k := l.beginne_kampf(true); k.ausgang = "sieg"; l.beende_kampf(k); var wer: String = l.waechter()[0][0]; l.nimm_beute(-1)
		gleich([l.phase, l.angebot.wer, l.angebot.wahl.size()], ["wende", wer, 3], "Begegnung nach dem Waechter"); var a := Lauf.laden(bytes_to_var(var_to_bytes(l.sichern()))); var h: Array = l.angebot.wahl; ok(h[0] != h[1] and h[1] != h[2] and h[0] != h[2], "Drei verschiedene")
		var n := l.relikte.size(); a.fahre_auf(); gleich([a.relikte.size(), a.phase], [n, "ende"], "Auffahren nimmt nichts mit"); var b := Lauf.laden(l.sichern()); b.tiefer(); gleich([b.relikte.size(), b.phase, b.sohle, b.stat.get("herzen", 0)], [n, "verwerfung", 2, 0], "Ohne Herz"); l.tiefer(h[1]); gleich([h[1] in l.relikte, l.phase, l.stat.herzen], [true, "verwerfung", 1], "Mit Herz"); gleich(l.plan, b.plan, "Das Herz verschiebt den Plan nicht")
	var alt := Lauf.neu(3).sichern(); alt.phase = "wende"; alt.angebot = {}; gleich(Lauf.laden(alt).angebot.wahl.size(), 3, "Stand vor 0.9 bekommt sein Angebot")
	var p := Lauf.neu(3, {}, {"probe": true}); p.sohle = 2; gleich(p._herzen(), [], "Am Ende der Probeschicht keine Herzen")
func _odilie() -> void:
	for id: String in Gespraeche.WICHTIG: ok(Gespraeche.D.has(id) and not Gespraeche.D[id].get("oft", false), "Wichtig: " + id)
	for h: String in Helden.D: gleich(Gespraeche.WICHTIG.filter(func(i: String) -> bool: return Gespraeche.D[i].get("held", "marthe") == h).size(), 8, "Acht wichtige fuer " + h)
	var f := Fortschritt.new(); gleich(Gespraeche.meldet(f), "willkommen", "Begruessung"); Gespraeche.gefuehrt("willkommen", f); gleich(Gespraeche.meldet(f), "", "Dann ist Ruhe"); var zuletzt := -9; var n := 0
	for r in range(1, 40):
		f.gesamt["runs"] = r; f.gesamt["sohle_hoch"] = 8; f.letzter = {"ausgang": "gefallen" if r % 3 else "aufgefahren", "sohle": 1 + r % 8, "siege": 9}
		var id := Gespraeche.meldet(f); if id != "": ok(r >= zuletzt + 2, "Zwei hintereinander"); zuletzt = r; n += 1; gleich(Gespraeche.naechstes(f), id, "Wichtiges zuerst"); Gespraeche.gefuehrt(id, f)
	ok(n >= 4 and n <= 8, "%d Meldungen in 39 Abstiegen" % n)
