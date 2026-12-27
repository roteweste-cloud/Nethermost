extends SceneTree
## Schreibt Ausbau-Dateien fuer Messungen: teile.gd -- <Ordner>. Jede enthaelt nur einen Teil des Fortschritts, voll ausgebaut.
func _init() -> void:
	var o := OS.get_cmdline_user_args()[0]; var f := Fortschritt.new(); f.faehrten.assign(Faehrten.D.keys()); f.erz = 99999
	for id: String in Geaeder.D: f.kaufe(id)
	f.glut.assign(["stuetzen_2b", "stuetzen_3", "risse_3", "risse_4b", "lampe_2b"]); var g := f.ausbau(); g.patina = {}; g.praegung = {}; for x: String in ["karten", "relikte", "funde", "schluss"]: g.erase(x)
	_schreibe(o + "/geaeder.dat", g); _schreibe(o + "/nichts.dat", {})
	var w := ["stuetzen_2b", "stuetzen_3", "risse_3", "risse_4b", "lampe_2b"]
	for i in 6:
		f.glut.assign(w.filter(func(x: String) -> bool: return i == 5 or x != w[i])); if i == 5: f.glut.assign(["stuetzen_1", "stuetzen_2a", "risse_1", "lampe_2a"])
		var x := f.ausbau(); x.patina = {}; x.praegung = {}; for y: String in ["karten", "relikte", "funde", "schluss"]: x.erase(y)
		_schreibe(o + "/ohne_%s.dat" % (w[i] if i < 5 else "4andere"), x)
	for st in [1, 3]:
		var p := {}; for r: String in Relikte.D: p[r] = [st, 0]
		_schreibe(o + "/patina%d.dat" % st, {"patina": p})
	for st in [1, 2, 3]: _schreibe(o + "/praeg10_%d.dat" % st, {"praegung": _praeg(st, 10)})
	for v: Array in [["g3p7", 3, 7, 3, 3], ["g3p5", 3, 5, 3, 3], ["g3p7s2", 3, 7, 2, 3], ["g3p0", 3, 0, 3, 3], ["g0p7", 0, 7, 3, 3], ["g3p5pa1", 3, 5, 3, 1]]:
		f.glut.assign(["stuetzen_2b", "stuetzen_3", "risse_4b", "lampe_2b"].slice(0, v[1])); var x := f.ausbau(); for y: String in ["karten", "relikte", "funde", "schluss"]: x.erase(y)
		x.patina = {}; for r: String in Relikte.D: x.patina[r] = [v[4], 0 if v[4] > 1 else -1]
		x.praegung = _praeg(v[3], v[2]); _schreibe(o + "/%s.dat" % v[0], x)
	for k: String in Geaeder.D: _schreibe(o + "/k_%s.dat" % k, {"quellen": [Geaeder.D[k]], "scharf": Geaeder.D[k].get("scharf", []), "tausch": Geaeder.D[k].get("tausch", [])})
	quit()
func _schreibe(p: String, d: Dictionary) -> void: var q := FileAccess.open(p, FileAccess.WRITE); q.store_var(d); q.close()
func _praeg(st: int, nur: int) -> Dictionary:
	var q := {}
	for k: String in Blatt.pool():
		var ad: Array = Marthe.KARTEN[k].ader
		if not "staub" in ad and not ad.is_empty() and q.size() < nur: q[k] = st
	return q
