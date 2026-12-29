class_name Abstiegsbild
extends Schirm
## Am Schacht: mit welchem Aspekt es hinabgeht, wie hoch der Tiefendruck ist, welche Saat gilt oder ob es der Tages-Abstieg wird.
## Endet mit {aspekt, tiefendruck, saat, tag, mods} oder "nein". Die Probeschicht haengt noch probe = true an.
var aspekt := "hauerin"
var figur := "marthe"
var druck := 0
var saat := 0                         # 0 = zufaellig
var tages := false
var _datum := 0
var _gross := {}                      # Aspekt -> wie weit sein Gemaelde hervorgetreten ist, 0 bis 1
var _fx := Effekt.neu()
## Waagerechte Mitte der Figur in ihrem Gemaelde, damit der schmale Ausschnitt sie trifft
const FOKUS := {"sprengmeisterin": 0.45, "absteckerin": 0.46, "glutwaechter": 0.47, "meilerbauer": 0.44, "weitseherin": 0.42, "wettergaengerin": 0.48}
const MITTE := [364.0, 588.0, 812.0, 1036.0]
const TAFEL := Rect2(176, 512, 928, 166)
var _heute: Array = []
static func neu(st_: Stand) -> Abstiegsbild: var a := Abstiegsbild.new(); a.st = st_; return a
static func heute() -> int: var d := Time.get_date_dict_from_system(); return d.year * 10000 + d.month * 100 + d.day
static func tagesaspekt(datum: int) -> String: return Helden.ASPEKTE.keys()[posmod(hash([datum, "aspekt"]), Helden.ASPEKTE.size())]
func _ready() -> void:
	_datum = heute(); _heute = Segen.tag(_datum); var f := st.fort
	figur = f.held if f.held in f.figuren() else "marthe"; aspekt = (Helden.D[figur].aspekte as Array).filter(func(q: String) -> bool: return q in f.frei("aspekte"))[0]
	for c: Dictionary in f.chronik: if int(c.tag) == 0 and Helden.von(c.aspekt) == figur and c.aspekt in f.frei("aspekte"): aspekt = c.aspekt; druck = mini(int(c.druck), f.druck_max()); break
	grund("ort/schacht", 0.12); super(); _fx.z_index = 70; add_child(_fx); _gross[_hier()] = 1.0; waehle("los")
## Der Aspekt, mit dem es hinabgeht
func _hier() -> String: return tagesaspekt(_datum) if tages else aspekt
## Die drei mit eigener Faehigkeit haengen in den farbigen Nischen, der Alleskoenner rechts im goldenen Licht
func _reihe() -> Array: var l: Array = Helden.D[Helden.von(_hier())].aspekte.duplicate(); l.sort_custom(func(a: String, b: String) -> bool: return Helden.ASPEKTE[a].ader != "" and Helden.ASPEKTE[b].ader == ""); return l
func _baue() -> void:
	var l := _reihe(); feld("h_" + Helden.von(_hier()), Rect2(li + 20, ob + 16, 206, 50), _zurueck); for i in l.size(): feld("a_" + l[i], Rect2(MITTE[i] - 98, 146, 196, 344), _nimm_aspekt.bind(l[i]), l[i] in st.fort.frei("aspekte") and not tages)
	feld("minus", Rect2(40, 698, 50, 50), _stelle.bind(-1), druck > 0 and not tages); feld("plus", Rect2(216, 698, 50, 50), _stelle.bind(1), druck < st.fort.druck_max() and not tages)
	feld("saat", Rect2(278, 692, 226, 62), _saatfeld, not tages); feld("tag", Rect2(516, 692, 226, 62), func() -> void: tages = not tages; baue()); feld("probe", Rect2(754, 692, 226, 62), _probe); feld("los", Rect2(1006, 688, 234, 70), _los, tages or aspekt in st.fort.frei("aspekte"))
func _nimm_aspekt(a: String) -> void:
	if a != aspekt: var c := (felder[wahl].r as Rect2).get_center(); _fx.ring(c, _farbe(a), 230, 0.45); _fx.funken(c + Vector2(0, 150), 22, 420, _farbe(a))
	aspekt = a; baue()
func _takt(d: float) -> void: for q in felder: if q.id.begins_with("a_"): var a: String = q.id.substr(2); _gross[a] = lerpf(_gross.get(a, 0.0), 1.0 if a == _hier() else 0.35 if ist(q) else 0.0, 1.0 - exp(-11.0 * d))
func _stelle(v: int) -> void: druck = clampi(druck + v, 0, st.fort.druck_max()); baue()
func _saatfeld() -> void: var s := Saatfeld.new(); s.wert = str(saat) if saat > 0 else ""; lege_auf(s, s.fertig); s.fertig.connect(func(w: Variant) -> void: if w != null: saat = int(w))
func _los() -> void: ende({"aspekt": tagesaspekt(_datum), "tiefendruck": 0, "saat": _datum, "tag": _datum, "mods": _heute} if tages else {"aspekt": aspekt, "tiefendruck": druck, "saat": saat, "tag": 0, "mods": []})
## Zwei kurze Sohlen, auf denen alle Gegner mit eigener Regel vorkommen
func _probe() -> void: ende({"aspekt": aspekt, "tiefendruck": 0, "saat": 0, "tag": 0, "mods": [], "probe": true})
func _zurueck() -> void: ende("nein")
func _hinweise() -> Array: return [["nein", "Andere Figur"], ["ja", "Hinab" if gewaehlt() in ["los", "probe"] else "Wählen"]]
static func _farbe(a: String) -> Color: var d: Dictionary = Helden.ASPEKTE[a]; return Stil.ADER[d.ader] if d.ader != "" else Color("ffcf7a")
func _male_hinten(ci: CanvasItem) -> void:
	verlauf(ci, Rect2(li, ob, re - li, 120), Color(0.02, 0.03, 0.06, 0.8), Color(0.02, 0.03, 0.06, 0)); verlauf(ci, Rect2(li, 470, re - li, 330), Color(0.02, 0.03, 0.06, 0), Color(0.02, 0.03, 0.06, 0.88))
	var t := zeit if st.opt.ruettel else 0.0
	for i in 26: var q := fposmod(t * (0.035 + 0.02 * fposmod(i * 0.37, 1.0)) + i * 0.618, 1.0); ci.draw_circle(Vector2(lerpf(li, re, fposmod(i * 0.381, 1.0)) + 24.0 * sin(t * 0.5 + i), 800.0 - 780.0 * q), 1.4 + fposmod(i * 0.7, 1.0) * 1.4, Color(1.0, 0.72, 0.38, 0.55 * sin(q * PI)))
func _male(ci: CanvasItem) -> void:
	var held := Helden.von(_hier()); Stil.zeile(ci, Vector2(640, 62), "Heute fährt %s hinab" % Helden.ASPEKTE[_hier()].name if tages else "Wie fährt %s hinab?" % Helden.D[held].name, 46, Stil.GOLD, "titel", 0, 12); figurenschild(ci, felder[0], true); var oben := {}
	for q in felder:
		if not q.id.begins_with("a_"): continue
		if q.id.substr(2) == _hier(): oben = q
		else: _gemaelde(ci, q)
	_gemaelde(ci, oben); _tafel(ci); _leiste(ci)
## Ein Gemaelde in seiner Nische. Das gewaehlte tritt hervor, gesperrte sind nur ein Schattenriss
func _gemaelde(ci: CanvasItem, q: Dictionary) -> void:
	var id: String = q.id.substr(2); var d: Dictionary = Helden.ASPEKTE[id]; var g: float = _gross.get(id, 0.0); var frei: bool = id in st.fort.frei("aspekte") or tages; var hier := id == _hier(); var fa := _farbe(id); var c := (q.r as Rect2).get_center() + _versatz(q)
	var gr := Vector2(190, 338).lerp(Vector2(220, 380), g); var r := Rect2(c - gr * 0.5 + Vector2(0, -4.0 * g), gr); ci.draw_rect(Rect2(r.position + Vector2(7, 10), r.size), Color(0, 0, 0, 0.45))
	if g > 0.02: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(90, 70, 90, 70), false, Color(fa, (0.55 + 0.08 * sin(zeit * 2.3)) * g))
	ci.draw_colored_polygon(Stil.achteck(r.grow(5), 14), Color.WHITE if ist(q) else Color(fa.darkened(0.45), 1.0).lerp(fa, g)); ci.draw_colored_polygon(Stil.achteck(r.grow(1), 11), Color(0.03, 0.05, 0.08))
	var t := Stil.bild("aspekt/" + id); var tg := t.get_size(); var zoom := 1.0 + 0.05 * g + 0.012 * g * sin(zeit * 0.7); var in_ := r.grow(-1); var h := tg.y / zoom; var b := h * in_.size.x / in_.size.y; var x := clampf(tg.x * FOKUS.get(id, 0.5) - b * 0.5, 0.0, tg.x - b)
	ci.draw_texture_rect_region(t, in_, Rect2(x, (tg.y - h) * 0.3, b, h), Color.WHITE.darkened(0.3 * (1.0 - g)) if frei else Color(0.30, 0.34, 0.50))
	verlauf(ci, Rect2(in_.position.x, in_.end.y - 112, in_.size.x, 112), Color(0.02, 0.03, 0.05, 0), Color(0.02, 0.03, 0.05, 0.97)); var m := r.get_center().x; var ng := 26; while ng > 18 and Stil.breite(d.name, ng, "titel") > r.size.x - 16: ng -= 1
	Stil.zeile(ci, Vector2(m, r.end.y - 36), d.name, ng, fa.lerp(Color.WHITE, 0.4) if frei else Stil.MATT, "titel", 0, 6); Stil.zeile(ci, Vector2(m, r.end.y - 14), "Von allem etwas" if d.ader == "" else Stil.ADERNAME[d.ader], 17, Stil.BEIN if frei else Stil.MATT, "kursiv", 0, 4)
	if not frei: Stil.symbol(ci, "weg/dunkel", Vector2(m, r.position.y + 164), 54, Color(1, 1, 1, 0.8)); var weg := _weg(id); var w: Dictionary = Faehrten.D[weg]; var n := mini(st.fort.wert(w.was), w.n); Stil.zeile(ci, Vector2(m, r.position.y + 210), "Noch nicht frei", 18, Stil.BEIN, "titel", 0, 5); Stil.zeile(ci, Vector2(m, r.position.y + 233), "%d von %d" % [n, w.n], 16, Color("ffd98a"), "zahl", 0, 4); ci.draw_rect(Rect2(m - 60, r.position.y + 242, 120, 6), Color(0, 0, 0, 0.6)); ci.draw_rect(Rect2(m - 60, r.position.y + 242, 120.0 * n / w.n, 6), fa)
	elif hier: Stil.symbol(ci, "ding/siegel", r.position + Vector2(r.size.x - 20, 22), 46.0 * g)
static func _weg(a: String) -> String: return Faehrten.D.keys().filter(func(g: String) -> bool: return a in Faehrten.D[g].gibt.get("aspekte", []))[0]
## Die Tafel in der Mitte erklaert, was gerade angewaehlt ist, sonst den gewaehlten Aspekt
func _tafel(ci: CanvasItem) -> void:
	var w := gewaehlt(); var r := TAFEL; var a := w.substr(2) if w.begins_with("a_") else _hier(); var fa := _farbe(a); var f := st.fort; var o := r.position; Stil.tafel(ci, r, {"tag": Color("9fd6e0"), "minus": Color("ff9a86"), "plus": Color("ff9a86"), "saat": Stil.GOLD, "probe": Stil.GOLD}.get(w, fa), Color(0.045, 0.065, 0.095, 0.95), 12.0)
	match w:
		"minus", "plus":
			Stil.zeile(ci, o + Vector2(26, 36), "Tiefendruck", 26, Color("ff9a86"), "titel")
			if tages: Stil.satz(ci, Rect2(o.x + 26, o.y + 50, 870, 0), "Beim Tages-Abstieg gilt für alle dasselbe.", 19, Stil.BEIN)
			elif f.druck_max() == 0: Stil.satz(ci, Rect2(o.x + 26, o.y + 50, 870, 0), "Bezwinge den Wächter von Sohle 3, dann kannst du es dir hier schwerer machen. Je Stufe gibt es 5 % mehr Erz.", 19, Stil.BEIN)
			else:
				Stil.zeile(ci, Vector2(r.end.x - 26, o.y + 34), "bis Stufe %d frei, +%d %% Erz" % [f.druck_max(), druck * 5], 18, Color("ffd98a"), "text", 1); if druck == 0: Stil.satz(ci, Rect2(o.x + 26, o.y + 50, 870, 0), "Jede Stufe macht den Berg härter und bringt 5 % mehr Erz. Die Stufen zählen zusammen.", 19, Stil.BEIN)
				for i in mini(druck, 6): Stil.satz(ci, Rect2(o.x + 26 + (i / 3) * 442, o.y + 50 + (i % 3) * 37, 424, 0), "%d: %s" % [druck - i, Tiefe.DRUCK[druck - 1 - i].text], 15, Stil.BEIN if i == 0 else Stil.MATT)
		"saat": Stil.zeile(ci, o + Vector2(26, 36), "Saat", 26, Stil.GOLD, "titel"); Stil.satz(ci, Rect2(o.x + 26, o.y + 50, 870, 0), "Gleiche Saat, gleicher Berg. Zum Teilen oder Noch-einmal-Versuchen. Ohne Zahl ist jeder Abstieg neu.", 19, Stil.BEIN)
		"probe": Stil.zeile(ci, o + Vector2(26, 36), "Probeschicht", 26, Stil.GOLD, "titel"); Stil.satz(ci, Rect2(o.x + 26, o.y + 50, 870, 0), "Zwei kurze Sohlen, auf denen sechs alte Bekannte warten. Gut, um eine Figur kennenzulernen.", 19, Stil.BEIN)
		"tag":
			var best: Array = f.tage.get(_datum, []); Stil.zeile(ci, o + Vector2(26, 36), "Tages-Abstieg: %s" % Helden.ASPEKTE[tagesaspekt(_datum)].name, 26, Color("9fd6e0"), "titel"); Stil.zeile(ci, Vector2(r.end.x - 26, o.y + 34), "Heute noch nicht gewagt" if best.is_empty() else "Dein Bestes heute: Sohle %d, Etage %d" % [best[0], int(best[1]) + 1], 17, Color("ffd98a"), "text", 1); var y := o.y + 50.0
			for m: String in _heute: y += Stil.satz(ci, Rect2(o.x + 26, y, 870, 0), Segen.TAG[m].name + ": " + Segen.TAG[m].text, 17, Stil.BEIN) + 5.0
		_: _zeig_aspekt(ci, a, fa)
func _zeig_aspekt(ci: CanvasItem, id: String, fa: Color) -> void:
	var d: Dictionary = Helden.ASPEKTE[id]; var o := TAFEL.position; Stil.satz(ci, Rect2(o.x + 24, o.y + 12, 400, 0), d.text, 19, Color("ffe3ae"))
	if not id in st.fort.frei("aspekte") and not tages: var w: Dictionary = Faehrten.D[_weg(id)]; Stil.zeile(ci, o + Vector2(24, 118), "So wird es frei", 22, fa, "titel"); Stil.satz(ci, Rect2(o.x + 24, o.y + 126, 400, 0), "Fährte „%s“: %s" % [w.name, w.text], 16, Stil.BEIN)
	else: Stil.symbol(ci, "zeichen/heilen", o + Vector2(36, 141), 25); Stil.zeile(ci, o + Vector2(54, 148), "%d Leben" % d.leben, 20, Color("ff9a86"), "fett")
	if d.ader != "": Stil.satz(ci, Rect2(o.x + 24, o.y + 40, 400, 0), Helden.ADERSATZ[d.ader], 16, Stil.BEIN)
	else: Stil.satz(ci, Rect2(o.x + 24, o.y + 60, 400, 0), "Kann alle drei Fähigkeiten ein wenig. Gut für den Anfang.", 16, Stil.BEIN)
	# Startdeck als kleine Karten, Relikt darunter
	var n := {}; for k: String in d.deck: n[k] = n.get(k, 0) + 1
	var l := n.keys(); var je := minf(76.0, 470.0 / l.size()); var hoch := 62.0
	for i in l.size():
		var k: String = l[i]; var roh := k.trim_suffix("+"); var p := o + Vector2(928 - 24 - je * (l.size() - i - 0.5), hoch); var eigen: Array = Blatt.daten(roh).ader; Figurenwahl._kaertchen(ci, roh, p, minf(je - 12.0, 62.0), Stil.ADER.get(eigen[0], fa) if not eigen.is_empty() else Color("63c0c8"), 1.0)
		if n[k] > 1 or k.ends_with("+"): var e := p + Vector2(minf(je - 12.0, 62.0) * 0.5 - 2, -38); ci.draw_circle(e, 13, Color("b8432f") if n[k] > 1 else Color("4d8a3a"), true, -1.0, true); Stil.zeile(ci, e + Vector2(0, 6), "%d×" % n[k] if n[k] > 1 else "+", 15, Color.WHITE, "zahl", 0)
	if d.relikte.is_empty(): Stil.zeile(ci, Vector2(o.x + 904, o.y + 148), "Startdeck, ohne Relikt", 16, Stil.MATT, "kursiv", 1); return
	var q := Relikte.mit(d.relikte[0], [0, -1], d.held); Stil.symbol(ci, "relikt/" + d.relikte[0], o + Vector2(456, 137), 42); Stil.zeile(ci, o + Vector2(484, 129), q.name, 17, Stil.GOLD, "titel"); Stil.satz(ci, Rect2(o.x + 484, o.y + 132, 424, 0), q.text, 14, Stil.BEIN)
func _feld(id: String) -> Dictionary: return felder.filter(func(q: Dictionary) -> bool: return q.id == id)[0]
## Untere Leiste: vier kleine Tafeln und der Knopf nach unten
func _leiste(ci: CanvasItem) -> void:
	Stil.tafel(ci, Rect2(40, 692, 226, 62), Color(0.5, 0.45, 0.35, 0.7), Color(0.05, 0.08, 0.10, 0.94), 9.0); Stil.zeile(ci, Vector2(153, 712), "Tiefendruck", 15, Stil.MATT, "text", 0); Stil.zeile(ci, Vector2(153, 745), str(0 if tages else druck), 32, Color("ffd98a") if druck > 0 and not tages else Stil.BEIN, "zahl", 0)
	for q: Array in [["minus", "−"], ["plus", "+"]]: _kleiner(ci, _feld(q[0]), q[1])
	_kleiner(ci, _feld("saat"), str(_datum) if tages else "zufällig" if saat == 0 else str(saat), false, "Saat"); _kleiner(ci, _feld("tag"), "an" if tages else "aus", tages, "Tages-Abstieg"); _kleiner(ci, _feld("probe"), "Zwei Sohlen", false, "Probeschicht"); knopf(ci, _feld("los"), "Hinab", 32)
func _kleiner(ci: CanvasItem, q: Dictionary, s: String, hell := false, kopf_ := "") -> void:
	var r: Rect2 = q.r; r.position += _versatz(q); var an := ist(q); if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(34, 26, 34, 26), false, Color(1.0, 0.6, 0.25, 0.4))
	Stil.tafel(ci, r, Stil.GOLD if an or hell else Color(0.5, 0.45, 0.35, 0.7), Color(0.13, 0.23, 0.26) if hell else Color(0.09, 0.15, 0.18) if an else Color(0.05, 0.08, 0.10, 0.94), 9.0); var c := r.get_center(); if kopf_ != "": Stil.zeile(ci, Vector2(c.x, r.position.y + 20), kopf_, 15, Stil.MATT, "text", 0)
	Stil.zeile(ci, c + Vector2(0, 9 if kopf_ == "" else 21), s, 26 if kopf_ == "" else 23, (Color("ffe3ae") if an or hell else Stil.BEIN) if q.an else Color(Stil.MATT, 0.5), "titel", 0)
