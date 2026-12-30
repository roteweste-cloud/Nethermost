class_name Begegnung
extends Schirm
## Nach jedem Waechter kommt das Wesen des Gebiets (wesen.gd): Auftritt, Erzaehlung Satz fuer Satz, dann drei Herzstuecke und die Frage auffahren oder tiefer.
## Endet mit "auf", "tiefer" (ohne Herz) oder der Kennung des gewaehlten Herzstuecks.
## Was erzaehlt wird, steht im Angebot des Laufs (wort), damit Neuladen nichts ueberspringt; gehoert = die Geschichte ist schon durch.
var _wort := {}
var _d := {}
var _akt := "auftritt"                # auftritt, rede, wahl
var _satz := 0
var _an := 0.0                        # Zeit seit dem letzten Satz oder Akt
var _basis := []                      # Lage des Hintergrunds ohne Bewegung
var _fx: Effekt
const HERZROT := Color("ff8a62")
static func neu(st_: Stand) -> Begegnung: var b := Begegnung.new(); b.st = st_; return b
static func bild(wer: String, zone: String) -> String: var n := "ort/wesen_" + wer; return n if Stil.gibt(n) else "ort/" + ("waechter" if zone == Zonen.LISTE[0] else zone + "_waechter")
func _ready() -> void:
	var a := st.lauf.angebot
	if not a.has("wort"): a["wort"] = Wesen.waehle(st.fort, st.lauf); st.sichere()
	_wort = a.wort; _d = Wesen.daten(_wort.wer); grund(bild(_wort.wer, st.lauf.zone), 0.0); _fx = Effekt.neu(); _fx.z_index = 70; super(); add_child(_fx)
	if a.get("gehoert", false): _zur_wahl()
	else: Klang.spiele("tief", 0.8, -5.0)
func _richte_ein() -> void: super(); _basis = [_grund.position, _grund.scale]
func _baue() -> void:
	if _akt != "wahl": feld("weiter", Rect2(li, ob, re - li, 800 - ob), _weiter); return
	if _an < 0.5: return      # wer sich durch die Erzaehlung drueckt, soll nicht aus Versehen ein Herz greifen
	var h: Array = st.lauf.angebot.wahl; for i in h.size(): feld(h[i], reihe(h.size(), i, 330.0, 262.0, 402.0, 24.0), ende.bind(h[i]))
	if h.is_empty(): feld("auf", Rect2(460, 690, 360, 66), ende.bind("auf")); return
	feld("auf", Rect2(262, 712, 366, 60), ende.bind("auf")); feld("tiefer", Rect2(652, 712, 366, 60), ende.bind("tiefer"))
func _weiter() -> void:
	if _akt == "auftritt": _akt = "rede"; _satz = 0; _an = 0.0
	elif _satz + 1 < _wort.zeilen.size(): _satz += 1; _an = 0.0; Klang.spiele("seite", 1.0, -6.0)
	else: _zur_wahl()
func _zur_wahl() -> void:
	var a := st.lauf.angebot; if not a.get("gehoert", false): a["gehoert"] = true; st.fort.hoere(_wort); st.sichere()
	_akt = "wahl"; _an = 0.0; kopf = true; wahl = 0; baue(); Klang.spiele("ader", 0.8)
	for i in a.wahl.size(): var c := reihe(a.wahl.size(), i, 330.0, 262.0, 402.0, 24.0); var p := Vector2(c.get_center().x, 410); _fx.ring(p, HERZROT, 170, 0.5); _fx.glanz(p, HERZROT, 220, 0.6); _fx.funken(p, 16, 380, HERZROT)
func _zurueck() -> void: if _akt != "wahl": _zur_wahl()
func _hinweise() -> Array: return [["zieh", "Deck"], ["ja", "Wählen"]] if _akt == "wahl" else [["nein", "Überspringen"], ["ja", "Weiter"]]
func _takt(d: float) -> void:
	var vor := _an; _an += d * minf(tempo, 30.0); if _akt == "wahl" and vor < 0.5 and _an >= 0.5: baue()
	if _akt == "auftritt" and _an > 2.4: _weiter()
	if not _basis.is_empty(): var m := 1.03 + 0.022 * sin(zeit * 0.21); var g := _grund.texture.get_size() * (_basis[1] as Vector2); _grund.scale = _basis[1] * m; _grund.position = _basis[0] - g * (m - 1.0) * Vector2(0.5, 0.45) + Vector2(sin(zeit * 0.17), cos(zeit * 0.13)) * g.x * 0.005
	var hell := 0.72 if _akt == "wahl" else 1.0; _grund.modulate = _grund.modulate.lerp(Color(hell, hell, minf(hell * 1.04, 1.0)), 1.0 - exp(-4.0 * d))
## Was durchs Bild schwebt. Jedes Teilchen hat seine Bahn aus seiner Nummer, nichts muss gemerkt werden
func _male_hinten(ci: CanvasItem) -> void:
	var w := Effekt.weich(); var f: Color = _d.farbe; var br := re - li; var ho := 800.0 - ob
	for i in 46:
		var a := fposmod(i * 0.6180339, 1.0); var b := fposmod(i * 0.7548777, 1.0); var v := 0.5 + fposmod(i * 0.5698403, 1.0); var u := fposmod(b + zeit * v * 0.045, 1.0); var licht := sin(u * PI); var x := li + a * br + sin(zeit * v * 0.6 + i) * 26.0; var y := 800.0 - u * ho; var gr := 3.0 + 7.0 * v
		match _d.teilchen:
			"glut": ci.draw_texture_rect(w, Rect2(x - gr, y - gr, gr * 2, gr * 2), false, Color(1.0, 0.55, 0.2, licht * 0.8)); ci.draw_circle(Vector2(x, y), 1.6, Color(1.0, 0.85, 0.5, licht))
			"fenster": y = ob + u * ho; var q := Rect2(x - gr * 0.5, y - gr * 0.7, gr, gr * 1.4); ci.draw_texture_rect(w, q.grow(gr * 1.4), false, Color(1.0, 0.75, 0.35, licht * 0.35)); ci.draw_rect(q, Color(1.0, 0.86, 0.5, licht * 0.55))
			"blasen": ci.draw_arc(Vector2(x, y), gr * 0.8, 0, TAU, 20, Color(0.75, 1.0, 0.95, licht * 0.55), 1.4, true); ci.draw_circle(Vector2(x - gr * 0.25, y - gr * 0.3), gr * 0.16, Color(1, 1, 1, licht * 0.7))
			"sterne": x = li + a * br; y = ob + b * ho * 0.75; var s := pow(0.5 + 0.5 * sin(zeit * v * 1.6 + i * 2.4), 3.0); ci.draw_texture_rect(w, Rect2(x - gr, y - gr, gr * 2, gr * 2), false, Color(f, s * 0.7)); for r in 2: var e := Vector2.from_angle(r * PI * 0.5) * gr * 1.3 * s; ci.draw_line(Vector2(x, y) - e, Vector2(x, y) + e, Color(1, 1, 1, s * 0.8), 1.2, true)
	verlauf(ci, Rect2(li, 380, re - li, 420), Color(0.02, 0.02, 0.05, 0.0), Color(0.02, 0.02, 0.05, 0.93)); if _akt == "wahl": verlauf(ci, Rect2(li, ob, re - li, 230), Color(0.02, 0.02, 0.05, 0.8), Color(0.02, 0.02, 0.05, 0.0))
func _male(ci: CanvasItem) -> void:
	var f: Color = _d.farbe
	if _akt == "wahl": _male_wahl(ci, f); return
	var da := clampf(zeit / 0.9, 0.0, 1.0); var wohin := 0.0 if _akt == "auftritt" else 1.0; var y := 636.0 - 78.0 * (wohin * minf(_an * 3.0, 1.0) if _satz == 0 else wohin)
	Stil.zeile(ci, Vector2(640, y), _d.name, 68, Color(f.lerp(Color.WHITE, 0.25), da), "titel", 0, 13 if da >= 1.0 else 0); Stil.zeile(ci, Vector2(640, y + 34), _d.bei, 25, Color(f, da * 0.9), "kursiv", 0, 6 if da >= 1.0 else 0)
	if _akt != "rede": return
	var s: String = _wort.zeilen[_satz]; var wer := s.get_slice(":", 0); var t := clampf(_an / 0.35, 0.0, 1.0); var farbe := Stil.BEIN
	if wer in Wesen.D: s = s.substr(wer.length() + 2); farbe = (Wesen.D[wer].farbe as Color).lerp(Color.WHITE, 0.35); Stil.zeile(ci, Vector2(640, 634), Wesen.D[wer].name, 21, Color(Wesen.D[wer].farbe, t), "fett", 0, 5)
	elif wer == "-": s = s.substr(3)
	_sage(ci, s, 652.0 + 8.0 * (1.0 - t), Color(farbe, t), "kursiv" if wer == "-" else "text")
	var n: int = _wort.zeilen.size(); for i in n: ci.draw_circle(Vector2(640 + (i - (n - 1) * 0.5) * 18.0, 776), 4.0 if i == _satz else 2.6, Color(f, 1.0 if i <= _satz else 0.35), true, -1.0, true)
## Gesprochenes, mittig, hoechstens 900 breit
func _sage(ci: CanvasItem, s: String, y: float, f: Color, art: String) -> void:
	s = Sprache.umbruch(Sprache.t(s)); var sch := Stil.schrift(art); var gr := 29; while gr > 22 and sch.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_CENTER, 920, gr).y > 108.0: gr -= 1
	ci.draw_multiline_string_outline(sch, Vector2(180, y + gr), s, HORIZONTAL_ALIGNMENT_CENTER, 920, gr, -1, 7, Color(0.02, 0.02, 0.05, f.a * 0.8)); ci.draw_multiline_string(sch, Vector2(180, y + gr), s, HORIZONTAL_ALIGNMENT_CENTER, 920, gr, -1, f)
func _male_wahl(ci: CanvasItem, f: Color) -> void:
	var l := st.lauf; var da := clampf(_an / 0.5, 0.0, 1.0); Stil.zeile(ci, Vector2(640, 128), _d.name, 50, f.lerp(Color.WHITE, 0.25), "titel", 0, 11); Stil.zeile(ci, Vector2(640, 162), Sprache.zitat(_wort.rat) if _wort.wer != "fuenfte" else _wort.rat, 25, Color(Stil.BEIN, da), "kursiv", 0, 6 if da >= 1.0 else 0)
	var h: Array = l.angebot.wahl; var s := l.sohle
	for i in h.size():
		var r := reihe(h.size(), i, 330.0, 262.0, 402.0 + 40.0 * pow(1.0 - da, 2.0), 24.0); var q := {"id": h[i], "r": r, "an": true}; _herz(ci, q, i, da)
	if felder.is_empty(): return
	if h.is_empty(): Stil.zeile(ci, Vector2(640, 640), "Die Probeschicht endet hier.", 30, Stil.BEIN, "titel", 0, 8); Stil.zeile(ci, Vector2(640, 670), Sprache.f("Du nimmst alle %d Erz mit nach oben.", l.erz), 21, Stil.BEIN, "kursiv", 0, 6); knopf(ci, felder[0], "Auffahren", 26); return
	var rekord := st.fort.wert("sohle_hoch"); var aus := l.ausblick(); var wohin := "Wohin der Berg dich führt, weiß niemand."
	if not aus.is_empty(): wohin = Sprache.f("Dort: %s, %s.", [Zonen.D[aus[0]].name, Sprache.reihe(aus[1].map(func(g: Array) -> String: return Gegner.D[g[0]].name))]) if st.fort.wert("ort_" + aus[0]) > 0 else "Was dort liegt, steht auf keinem Plan."
	match gewaehlt():
		"auf": Stil.satz(ci, Rect2(190, 672, 900, 34), "Der Abstieg endet hier, bei Tageslicht. Alles Erz ist sicher, die Herzstücke bleiben liegen.", 18, Stil.BEIN, true, true)
		_: Stil.satz(ci, Rect2(130, 670, 1020, 38), Sprache.f("%sSohle %d%s: Gegner haben %d %% mehr Leben und machen %d %% mehr Schaden, dazu kommt eine Verwerfung. Du heilst die Hälfte deiner Wunden. Fällst du, bleiben dir 60 %% vom Erz. %s", ["" if gewaehlt() == "tiefer" else "Mit dem Herz geht es tiefer. ", s + 1, ", so tief wie noch nie" if s >= rekord else "", roundi((Tiefe.leben(s + 1) / Tiefe.leben(s) - 1.0) * 100), roundi((Tiefe.schaden(s + 1) / Tiefe.schaden(s) - 1.0) * 100), wohin]), 16, Stil.BEIN, true, true)
	knopf(ci, felder[-2], Sprache.f("Auffahren mit %d Erz", l.erz), 24); knopf(ci, felder[-1], "Ohne Herz tiefer", 24)
## Eine Tafel, aus deren Oberkante das Herz ragt. Es schlaegt, und das gewaehlte schlaegt schneller
func _herz(ci: CanvasItem, q: Dictionary, i: int, da: float) -> void:
	var r: Rect2 = q.r; var an := ist(q); var d := Relikte.daten(q.id); if an: r.position.y -= 8.0
	var takt := fposmod(zeit * (1.35 if an else 0.85) + i * 0.31, 1.0); var schlag := exp(-takt * 9.0) + 0.6 * exp(-absf(takt - 0.24) * 16.0); var c := Vector2(r.get_center().x, r.position.y + 12.0)
	if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(80, 60, 80, 50), false, Color(HERZROT, 0.42 * da))
	Stil.tafel(ci, r, Color(HERZROT, da if an else da * 0.55), Color(0.10, 0.07, 0.10, 0.96 * da) if an else Color(0.05, 0.05, 0.08, 0.9 * da), 14.0); if an: ci.draw_polyline(_zu(Stil.achteck(r.grow(-5), 11)), Color(HERZROT, 0.3), 1.5, true)
	var gl := 104.0 + 34.0 * schlag; ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(gl, gl), Vector2(gl, gl) * 2.0), false, Color(1.0, 0.42, 0.22, (0.55 + 0.3 * schlag) * da)); Stil.symbol(ci, "relikt/" + q.id, c, (132.0 if an else 120.0) * (1.0 + 0.07 * schlag), Color(1, 1, 1, da))
	Stil.zeile(ci, Vector2(c.x, r.position.y + 106), d.name, 30, Color(HERZROT.lerp(Color.WHITE, 0.45), da), "titel", 0, 4 if da >= 1.0 else 0); var gr := 19; while gr > 16 and Stil.satzhoehe(d.text, gr, r.size.x - 36) > 74.0: gr -= 1
	Stil.satz(ci, Rect2(r.position.x + 18, r.position.y + 118, r.size.x - 36, 74), d.text, gr, Color(Stil.BEIN, da), true, true)
	ci.draw_line(Vector2(c.x - 60, r.position.y + 201), Vector2(c.x + 60, r.position.y + 201), Color(HERZROT, 0.4 * da), 1.5, true); ci.draw_multiline_string(Stil.schrift("kursiv"), Vector2(r.position.x + 22, r.position.y + 223), Sprache.umbruch(Sprache.t(d.sage)), HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 44, 18, 2, Color(0.85, 0.74, 0.68, da))
