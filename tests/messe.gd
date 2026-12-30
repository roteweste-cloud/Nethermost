extends SceneTree
## Balancemessung: godot --headless --script res://tests/messe.gd -- <art> <adern mit + oder "alle"> <ab> <zahl> <Ausgabedatei> [Leben Schaden [Ausbau [bis Sohle [probe]]]]
## Umgebung: FRISCH=1 = wie am allerersten Tag, nichts freigeschaltet und nichts ausgebaut (sonst gilt alles als frei), SEGEN=1 = mit Odilies Segen wie im echten Spiel,
## BIS=3 = nach dem Waechter dieser Sohle ist Schluss, DRUCK=5 = mit Tiefendruck, OHNE=1 = ohne legendaere Karten, ASPEKT, ABSCHLAG und MUT siehe balance.sh, STELL="EILE=0.06,RISSDECKEL=0.15" stellt Werte des Bots um
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var b := Bot.new(); b.art = a[0]; b.abschlag = int(_env("ABSCHLAG", str(b.abschlag))); b.mut = float(_env("MUT", str(b.mut))); b.vorliebe = [] if a[1] == "alle" else Array(a[1].split("+")); var runs := []; if a.size() > 5: Tiefe.probe_leben = float(a[5]); Tiefe.probe_schaden = float(a[6])
	for q in _env("STELL").split(",", false): (b.get_script() as Script).set(q.get_slice("=", 0), float(q.get_slice("=", 1)))
	# Wer spielt, ergibt sich aus der Vorliebe: ihr erster Aspekt. ASPEKT=... stellt einen anderen ein
	var start := {}; var asp := _env("ASPEKT"); if asp == "" and not b.vorliebe.is_empty() and Helden.ader_von(b.vorliebe[0]) != "marthe": asp = Helden.D[Helden.ader_von(b.vorliebe[0])].aspekte[0]
	if a.size() > 9: start["probe"] = true; start["segen"] = true
	if asp != "": start["aspekt"] = asp
	Lauf.ohne_legenden = _env("OHNE") != ""
	if _env("SEGEN") != "": start["segen"] = true
	if _env("DRUCK") != "": start["tiefendruck"] = int(_env("DRUCK"))
	var ausbau: Dictionary = {}
	if a.size() > 7 and a[7] != "": var q := FileAccess.open(a[7], FileAccess.READ); ausbau = q.get_var()   # Fortschritt aus kampagne.gd
	elif _env("FRISCH") != "": var f := Fortschritt.new(); f.held = Helden.von(asp) if asp != "" else "marthe"; ausbau = f.ausbau()
	var t := Time.get_ticks_msec(); var bis := int(a[8]) if a.size() > 8 else int(_env("BIS", "12"))
	for s in range(int(a[2]), int(a[2]) + int(a[3])):
		var l := b.run(s, bis, ausbau, 99, start); runs.append({"saat": s, "sohle": l.sohle, "etage": l.etage, "ausgang": l.ausgang, "waechter": int(l.stat.get("sieg_waechter", 0)), "brocken": int(l.stat.get("sieg_brocken", 0)), "deck": l.deck.size(), "schluss": l.schluss, "relikte": l.relikte, "karten": l.deck.map(func(k: Dictionary) -> String: return k.id), "erz": l.erz, "traenke": l.stat.get("traenke", 0), "ende": l.letzter, "brand": l.brand, "stein": l.stein, "max": l.leben_max})
	var f := FileAccess.open(a[4], FileAccess.WRITE); f.store_string(JSON.stringify({"art": a[0], "adern": a[1], "aspekt": asp, "ms": Time.get_ticks_msec() - t, "runs": runs, "protokoll": b.protokoll})); f.close(); quit()
func _env(n: String, sonst := "") -> String: var v := OS.get_environment(n); return v if v != "" else sonst
