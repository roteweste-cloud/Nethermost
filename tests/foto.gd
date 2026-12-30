extends SceneTree
## Stellt Kampflagen her und fotografiert sie: tools/foto.sh <Zielordner> <Breite>x<Hoehe> gegner=a,b hand=x,y+ [stuetzen=7,9] [risse=5,0] [relikte=..] [staub=2] [leben=40] [sohle=1] [traenke=..] [held=jost meiler=holzstoss:1,kienholz:2 rauch=5 brand=2, Hitze einer Handkarte als stochern*3] [held=hedwig soll=12 licht=7 offen=3 abweichung=2 fest=1,3] schritte=foto:a;wahl:2;ja;warte:0.2;foto:b
var _q := {}
func _initialize() -> void: _los.call_deferred()
func _ohne() -> void: for t: String in Sprache.fehlt: print("WARN ohne Uebersetzung: ", t.replace("\n", " / "))
func _los() -> void:
	var a := OS.get_cmdline_user_args(); var ordner := a[0]; Sprache.stelle("de"); Sprache.pruefe = Sprache.fremd()
	for s in a.slice(1): var i := s.find("="); _q[s.left(i)] = s.substr(i + 1)
	var deck := []; var l: Array = _q.hand.split(",") if _q.has("hand") else []; var nr := 0; var held: String = _q.get("held", "marthe"); var heiss := l.map(func(s: String) -> int: return int(s.get_slice("*", 1)) if "*" in s else 0); l = l.map(func(s: String) -> String: return s.get_slice("*", 0))
	for id: String in Jost.START + ["husten", "verheizen"] if held == "jost" else Hedwig.START + ["feldstecher", "pflock", "augenmass", "schnurschlag"] if held == "hedwig" else Pirmin.START + ["neuzugang", "abflug", "napf_fuellen", "tuer_auf"] if held == "pirmin" else Marthe.START + ["schlagwetter", "rauben", "keil", "gewoelbe"]: deck.append(Blatt.neu(id, nr)); nr += 1
	for i in range(l.size() - 1, -1, -1): deck.append(Blatt.neu((l[i] as String).trim_suffix("+"), nr, (l[i] as String).ends_with("+"))); nr += 1
	var rel: Array = _q.relikte.split(",") if _q.has("relikte") else []
	var k := Kampf.beginne({"held": held, "brand": int(_q.get("brand", 0)), "abweichung": int(_q.get("abweichung", 0)), "leben": int(_q.get("leben", 61)), "max": 72, "haerte": _q.get("haerte", "kampf"), "deck": deck, "relikte": rel, "gegner": Array(_q.gegner.split(",")), "traenke": Array((_q.get("traenke", "") as String).split(",", false)), "sohle": int(_q.get("sohle", 1)), "saat": int(_q.get("saat", 7)), "brennt": _q.get("brennt", ""), "schluss": _q.get("schluss", ""), "stein": int(_q.get("stein", 0)), "art": _q.get("art", "kampf")})
	if not l.is_empty(): # Wunschhand: die gezogene Hand gegen die gewuenschte tauschen
		k.zieh.append_array(k.hand); k.hand = []
		for i in l.size(): for c: Dictionary in k.zieh + k.ablage: if c.nr >= deck.size() - l.size() and c.id == (l[i] as String).trim_suffix("+") and not c in k.hand: k.hand.append(c); k.zieh.erase(c); k.ablage.erase(c); break
	for i in mini(heiss.size(), k.hand.size()): if heiss[i] > 0: k.hand[i]["glut"] = heiss[i]
	for s: String in _q.get("meiler", "").split(",", false): nr += 1; k.meiler.append({"karte": Blatt.neu(s.get_slice(":", 0), nr), "zuege": int(s.get_slice(":", 1))})
	k.h.rauch = int(_q.get("rauch", 0))
	for s: String in _q.get("stuetzen", "").split(",", false): k.stuetzen.append(int(s))
	var r: PackedStringArray = _q.get("risse", "").split(",", false); for i in r.size(): k.gegner[i].risse = int(r[i])
	var fe: PackedStringArray = _q.get("fest", "").split(",", false); for i in fe.size(): k.gegner[i].fest = int(fe[i])
	for i in int(_q.get("staub", 0)): k.hand.append(Ader.STAUB)
	if held == "hedwig": k.h.soll = int(_q.get("soll", 12)); k.h.offene = int(_q.get("offen", 0)); k.h.abweichung = int(_q.get("abweichung", 0)); k.h.sicher = int(_q.get("sicher", 0))
	if held == "pirmin":      # voegel=3:0,2:-1,1:-2,2:-3 (Kraft:Platz, -3 = erste freie Handkarte), gefangen=russkind,tropfling, fluege=2
		if _q.has("gefangen"): k.gefangen = Array(_q.gefangen.split(",")).map(func(s: String) -> Dictionary: return {"id": s, "n": Schwarm.zahm(s)})
		if _q.has("voegel"):
			k.voegel.clear(); var i := 0
			for s: String in _q.voegel.split(","): var o := int(s.get_slice(":", 1)); k.voegel.append({"wer": i, "kraft": int(s.get_slice(":", 0)), "ort": o, "karte": k.hand[i % k.hand.size()].nr if o == Schwarm.KARTE else 0}); i += 1
			k._zaehle_voegel()
		k.h.fluege = int(_q.get("fluege", 2))
	k.h.licht = int(_q.get("licht", 3 if held != "hedwig" else k.h.soll)); k.h.deckung = int(_q.get("deckung", 0))
	if _q.has("schichten"): for s: String in _q.schichten.split(","): k.schichten[s] = 2
	if _q.has("letzte"): k.letzte = {"id": _q.letzte, "plus": false, "nr": 999}
	if _q.has("wut"): k.gegner[0].leben = int(k.gegner[0].max * 0.45); Gegner.plane(k.gegner[0], k.z)      # wuetender Brocken: wut=1 haerte=brocken
	k.gegner[0].blendung = int(_q.get("blendung", 0))
	k._ohne_marken(); k._zeige_auf_karten()
	k.ereignisse = k.ereignisse.filter(func(e: Dictionary) -> bool: return e.art == "gegner")
	var info := {"sohle": int(_q.get("sohle", 1)), "etage": 4, "lohn": 87, "relikte": rel, "schluss": _q.get("schluss", ""), "verwerfungen": Array((_q.get("berg", "") as String).split(",", false)), "bild": _q.get("bild", "ort/" + Zonen.von(_q.gegner.split(",")[0]))}
	var ein := root.get_node("Eingabe"); ein.pad = _q.get("geraet", "pad") == "pad"; ein.maus = _q.get("geraet", "pad") == "maus"
	var s: Node2D = load("res://ansicht/kampf.gd").neu(k, info); root.add_child(s); while s.beschaeftigt: await process_frame
	await create_timer(0.7).timeout
	for i in k.stuetzen.size(): s._pf.append({"x": s._pf_x(i), "hoch": 1.0, "n": float(k.stuetzen[i]), "zuck": 0.0, "art": 1 + i % 3, "blitz": 0.0})
	for t: String in _q.schritte.split(";"):
		var w := t.split(":")
		match w[0]:
			"foto": await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/%s.jpg" % [ordner, w[1]], 0.9)
			"raus":
				for i in int(w[1]): k.raus.append(k.zieh[i])
				s._stand(k.schnappschuss())
			"warte": await create_timer(float(w[1])).timeout
			"ruhe":
				while s.beschaeftigt: await process_frame
				await create_timer(0.35).timeout
			"wahl": s.hand.wahl = int(w[1]); s._schau_zeit = 1.0
			"ziel": s.ziel = int(w[1]); s._rechne_vor()
			"fps": var n := Engine.get_frames_drawn(); var z := Time.get_ticks_usec(); await create_timer(2.0).timeout; print("FPS %.0f, Skript %.2f ms, Teilchen %d" % [(Engine.get_frames_drawn() - n) * 1e6 / (Time.get_ticks_usec() - z), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, s._fx.anzahl()])
			_: s.tue(w[0])
	_ohne(); quit()
