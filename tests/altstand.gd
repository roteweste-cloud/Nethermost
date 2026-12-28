extends SceneTree
## Oeffnet Spielstaende einer frueheren Fassung und spielt jeden Abstieg mit dem Testspieler zu Ende: altstand.gd -- <Ordner mit */stand.dat>
var _n := 0
var _bad := 0
func ok(c: bool, t: String) -> void:
	_n += 1
	if not c: _bad += 1; print("FEHLER  ", t)
func _init() -> void:
	var o := OS.get_cmdline_user_args()[0]; var b := Bot.new(); b.art = "gierig"; b.vorliebe = ["risse", "stuetzen"]; var phasen := {}; var kampfe := 0; var i := 0
	for d: String in DirAccess.get_directories_at(o):
		Stand.ordner = "%s/%s/" % [o, d]; var st := Stand.lade(); i += 1; b.w.seed = i; ok(not st.kaputt, d + ": nicht lesbar")
		var g := Fortschritt.laden(st.fort.sichern()); ok(str(g.sichern()) == str(st.fort.sichern()), d + ": Fortschritt nicht stabil"); for f: String in st.fort.faehrten: ok(Faehrten.D.has(f), "Unbekannte Faehrte " + f)
		for r: String in st.fort.frei("relikte"): ok(Relikte.D.has(r), "Unbekanntes Relikt " + r)
		for c: String in st.fort.frei("karten"): ok(Blatt.D.has(c), "Unbekannte Karte " + c)
		if st.lauf == null: continue
		phasen[st.lauf.phase] = phasen.get(st.lauf.phase, 0) + 1
		if not st.kampf.is_empty(): kampfe += 1; var k := Kampf.laden(st.kampf); b.kaempfe(k, st.lauf.deck); ok(k.ausgang != "", d + ": Kampf ohne Ende"); st.lauf.beende_kampf(k)
		var l := b.weiter(st.lauf, 6, 5); ok(l.phase == "ende" and l.ausgang != "", d + ": kein Ende"); st.fort.verbuche(l)
	print("TESTS altstand_regeln: %d, Fehler %d   (%s, davon %d mitten im Kampf)" % [_n, _bad, phasen, kampfe]); quit(1 if _bad else 0)
