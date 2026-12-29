extends SceneTree
## Simulierte Laufbahn: kampagne.gd -- <Vorliebe> <erste Saat> <Abstiege> <Ordner> [Art des Bots]. Die Figur ergibt sich aus der Vorliebe, sie spielt immer ihren ersten Aspekt, mit Odilies Segen. Schreibt alle paar Abstiege eine Zeile und bei 10, 25 und 50 den Ausbau.
## Knoten nach gemessenem Nutzen, der beste zuerst (28.12.2026, je 60 Abstiege)
const GUT := ["staub_4a", "risse_4b", "risse_4a", "risse_2a", "stuetzen_2a", "stuetzen_2b", "lampe_4a", "risse_3", "staub_4b", "staub_3", "stuetzen_1", "stuetzen_4b", "stuetzen_4a", "risse_2b", "staub_2b", "staub_2a", "stuetzen_3", "lampe_4b", "risse_1", "staub_1", "lampe_2b", "lampe_2a", "lampe_1"]
## Ohne Risse fehlt Schaden, da zaehlen andere Knoten mehr
const GUT_SCHADEN := ["stuetzen_2b", "staub_3", "stuetzen_4a"]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var f := Fortschritt.new(); var b := Bot.new(); b.art = a[4] if a.size() > 4 else "plan"; b.vorliebe = Array(a[0].split("+")); f.held = Helden.ader_von(b.vorliebe[0]); var start := {"aspekt": Helden.D[f.held].aspekte[0], "segen": true}; var tiefe := 0.0; var auf := 0; var erzsumme := 0; var t := Time.get_ticks_msec(); var raenge := []; var eps := []; var feps := []
	_schreibe("%s/ausbau_%s_0.dat" % [a[3], a[0]], f.ausbau())
	for n in int(a[2]):
		var l := b.run(int(a[1]) + n, 7, f.ausbau(), 2, start); var neu_ := f.verbuche(l); raenge.append(f.rang(l.held()) - int(neu_.vor[0])); eps.append(neu_.ep.reduce(func(x: int, q: Array) -> int: return x + q[2], 0)); feps.append(neu_.faehrten.reduce(func(x: int, q: String) -> int: return x + int(Faehrten.D[q].ep), 0)); erzsumme += l.erz; tiefe += l.sohle - 1 + minf(l.etage, 14) / 15.0; auf += 1 if l.ausgang == "aufgefahren" else 0
		var kauf := true
		while kauf:     # erst die billigsten, die eigenen Adern zuerst
			kauf = false; var o := Geaeder.D.keys().filter(func(k: String) -> bool: return f.offen(k)); if o.is_empty(): break
			o.sort_custom(func(x: String, y: String) -> bool: return _rang(f, b, x) < _rang(f, b, y)); kauf = f.kaufe(o[0])
		f.glut.clear(); for k: String in _gute(f, b): if f.glut.size() < f.glut_max() and (Geaeder.D[k].ast in b.vorliebe or Geaeder.D[k].ast == "lampe") and f.hat(k) and not f.glut.any(func(x: String) -> bool: return Geaeder.kauf(x) == Geaeder.kauf(k)): f.schuere(k)
		for r: String in f.reife: if Patina.stufe(f.reife[r]) >= 2 and not f.eigen.has(r): f.eigen[r] = 0
		var oft := f.gespielt.keys().filter(func(k: String) -> bool: return f.praegstufe(k) > 0); oft.sort_custom(func(x: String, y: String) -> bool: return f.gespielt[x] * (2 if b.passt(x) and x not in ["hauen", "ducken"] else 1) > f.gespielt[y] * (2 if b.passt(y) and y not in ["hauen", "ducken"] else 1)); f.aktiv.assign(oft.slice(0, f.plaetze())); f.pruefe()
		if n + 1 in [1, 2, 3, 5, 10, 25, 50]:
			print("%s nach %2d: Erz je Abstieg %5.1f, Tiefe %.2f, auf %d, Faehrten %d, Seiten %d, Adern %d, Praegung %s, Patina %s" % [a[0], n + 1, float(erzsumme) / (n + 1), tiefe / (n + 1), auf, f.faehrten.size(), f.seiten.size(), f.gekauft.size(), [1, 2, 3].map(func(s: int) -> int: return oft.filter(func(k: String) -> bool: return f.praegstufe(k) >= s).size()), [1, 2, 3].map(func(s: int) -> int: return f.reife.values().filter(func(x: int) -> bool: return Patina.stufe(x) >= s).size())])
			if n + 1 in [1, 10, 25, 50]: _schreibe("%s/ausbau_%s_%d.dat" % [a[3], a[0], n + 1], f.ausbau())
	print("%s Raenge je Abstieg: %s = %d | Erfahrung %s | aus Faehrten %s" % [a[0], "".join(raenge.map(str)), raenge.reduce(func(x: int, y: int) -> int: return x + y, 0), str(eps.slice(0, 14)), str(feps.slice(0, 14))])
	print("   offen: ", Faehrten.D.keys().filter(func(x: String) -> bool: return not x in f.faehrten), "  %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0)); quit()
## Welche Adern gluehen sollen, die beste zuerst. Gemessen ist das nur fuer Marthe, bei den anderen gilt: je weiter aussen, desto staerker
func _gute(f: Fortschritt, b: Bot) -> Array:
	if f.held == "marthe": return (GUT_SCHADEN if not "risse" in b.vorliebe else []) + GUT
	var l := Geaeder.D.keys().filter(func(k: String) -> bool: return Geaeder.D[k].stufe > 0 and Geaeder.D[k].ast in Helden.D[f.held].adern + ["lampe"]); l.sort_custom(func(x: String, y: String) -> bool: return Geaeder.D[x].stufe > Geaeder.D[y].stufe or (Geaeder.D[x].stufe == Geaeder.D[y].stufe and x < y)); return l
func _schreibe(p: String, d: Dictionary) -> void: var q := FileAccess.open(p, FileAccess.WRITE); q.store_var(d); q.close()
func _rang(f: Fortschritt, b: Bot, k: String) -> float: var d: Dictionary = Geaeder.D[k]; return f.preis(k) * (1.0 if d.ast in b.vorliebe or d.ast == "" else 1.3 if d.ast == "lampe" else 4.0)
