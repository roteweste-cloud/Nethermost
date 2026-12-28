extends SceneTree
## Balancemessung: godot --headless --script res://tests/messe.gd -- <art> <adern mit + oder "alle"> <ab> <zahl> <Ausgabedatei>
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var b := Bot.new(); b.art = a[0]; b.abschlag = int(OS.get_environment("ABSCHLAG")) if OS.get_environment("ABSCHLAG") != "" else b.abschlag; b.vorliebe = [] if a[1] == "alle" else Array(a[1].split("+")); var runs := []; if a.size() > 5: Tiefe.probe_leben = float(a[5]); Tiefe.probe_schaden = float(a[6])
	var ausbau: Dictionary = {}
	if a.size() > 7 and a[7] != "": var q := FileAccess.open(a[7], FileAccess.READ); ausbau = q.get_var()   # Fortschritt aus kampagne.gd
	# Wer spielt, ergibt sich aus der Vorliebe: ihr erster Aspekt. ASPEKT=... stellt einen anderen ein
	var start := {"probe": true, "segen": true} if a.size() > 9 else {}; var asp := OS.get_environment("ASPEKT"); if asp == "" and not b.vorliebe.is_empty() and Helden.ader_von(b.vorliebe[0]) != "marthe": asp = Helden.D[Helden.ader_von(b.vorliebe[0])].aspekte[0]
	if asp != "": start["aspekt"] = asp
	var t := Time.get_ticks_msec()
	for s in range(int(a[2]), int(a[2]) + int(a[3])):
		var l := b.run(s, int(a[8]) if a.size() > 8 else 12, ausbau, 99, start); runs.append({"sohle": l.sohle, "etage": l.etage, "deck": l.deck.size(), "schluss": l.schluss, "relikte": l.relikte, "karten": l.deck.map(func(k: Dictionary) -> String: return k.id), "erz": l.erz, "traenke": l.stat.get("traenke", 0), "ende": l.letzter} if start.is_empty() else {"sohle": l.sohle, "etage": l.etage, "deck": l.deck.size(), "schluss": l.schluss, "relikte": l.relikte, "karten": l.deck.map(func(k: Dictionary) -> String: return k.id), "erz": l.erz, "traenke": l.stat.get("traenke", 0), "ende": l.letzter, "brand": l.brand, "stat": l.stat})
	var f := FileAccess.open(a[4], FileAccess.WRITE); f.store_string(JSON.stringify({"art": a[0], "adern": a[1], "ms": Time.get_ticks_msec() - t, "runs": runs, "protokoll": b.protokoll})); f.close(); quit()
