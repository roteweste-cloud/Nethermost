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
var _heute: Array = []
static func neu(st_: Stand) -> Abstiegsbild: var a := Abstiegsbild.new(); a.st = st_; return a
static func heute() -> int: var d := Time.get_date_dict_from_system(); return d.year * 10000 + d.month * 100 + d.day
static func tagesaspekt(datum: int) -> String: return Helden.ASPEKTE.keys()[posmod(hash([datum, "aspekt"]), Helden.ASPEKTE.size())]
func _ready() -> void:
	_datum = heute(); _heute = Segen.tag(_datum); var f := st.fort
	if not f.chronik.is_empty(): var c: Dictionary = f.chronik.filter(func(q: Dictionary) -> bool: return int(q.tag) == 0).front() if f.chronik.any(func(q: Dictionary) -> bool: return int(q.tag) == 0) else {}; if not c.is_empty(): aspekt = c.aspekt if c.aspekt in f.frei("aspekte") else "hauerin"; figur = Helden.von(aspekt); druck = mini(int(c.druck), f.druck_max())
	grund("ort/kaue", 0.72); super(); waehle("los")
func _baue() -> void:
	figurenreihe(76, _nimm_figur, true); var l: Array = Helden.D[Helden.von(tagesaspekt(_datum)) if tages else figur].aspekte; for i in l.size(): feld("a_" + l[i], reihe(l.size(), i, 280, 262, 146, 18), _nimm_aspekt.bind(l[i]), l[i] in st.fort.frei("aspekte") and not tages)
	feld("minus", Rect2(58, 472, 52, 52), _stelle.bind(-1), druck > 0 and not tages); feld("plus", Rect2(330, 472, 52, 52), _stelle.bind(1), druck < st.fort.druck_max() and not tages)
	feld("saat", Rect2(472, 472, 336, 52), _saatfeld, not tages); feld("tag", Rect2(858, 472, 364, 52), func() -> void: tages = not tages; baue()); feld("los", Rect2(500, 704, 280, 72), _los, tages or aspekt in st.fort.frei("aspekte")); feld("probe", Rect2(858, 712, 364, 56), _probe)
func _nimm_aspekt(a: String) -> void: aspekt = a; baue()
func _nimm_figur(h: String) -> void:
	if tages: return
	var l: Array = Helden.D[h].aspekte; var frei := l.filter(func(q: String) -> bool: return q in st.fort.frei("aspekte")); figur = h; aspekt = l[0] if frei.is_empty() else frei[0]; Klang.spiele("seite"); baue(); waehle("h_" + h)
func _takt(_d: float) -> void:
	if Eingabe.gedrueckt("zieh"): _nimm_figur(naechste_figur(figur, -1, true))
	elif Eingabe.gedrueckt("ablage"): _nimm_figur(naechste_figur(figur, 1, true))
func _stelle(v: int) -> void: druck = clampi(druck + v, 0, st.fort.druck_max()); baue()
func _saatfeld() -> void: var s := Saatfeld.new(); s.wert = str(saat) if saat > 0 else ""; lege_auf(s, s.fertig); s.fertig.connect(func(w: Variant) -> void: if w != null: saat = int(w))
func _los() -> void: ende({"aspekt": tagesaspekt(_datum), "tiefendruck": 0, "saat": _datum, "tag": _datum, "mods": _heute} if tages else {"aspekt": aspekt, "tiefendruck": druck, "saat": saat, "tag": 0, "mods": []})
## Zwei kurze Sohlen, auf denen alle Gegner mit eigener Regel vorkommen
func _probe() -> void: ende({"aspekt": aspekt, "tiefendruck": 0, "saat": 0, "tag": 0, "mods": [], "probe": true})
func _zurueck() -> void: ende("nein")
func _hinweise() -> Array: return [["nein", "Kaue"], ["zieh", ""], ["ablage", "Figur"], ["ja", "Hinab" if gewaehlt() in ["los", "probe"] else "Wählen"]]
func _male(ci: CanvasItem) -> void:
	var f := st.fort; Stil.zeile(ci, Vector2(640, 56), "Am Schacht", 46, Stil.GOLD, "titel", 0, 12); var hier := tagesaspekt(_datum) if tages else aspekt
	for q in felder:
		if q.id.begins_with("h_"): figurenschild(ci, q, q.id.substr(2) == Helden.von(hier))
		elif q.id.begins_with("a_"): _aspekt(ci, q, q.id.substr(2) == hier)
		elif q.id in ["minus", "plus"]: _kleiner(ci, q, "−" if q.id == "minus" else "+")
	# Tiefendruck
	Stil.zeile(ci, Vector2(220, 458), "Tiefendruck", 27, Color("ff9a86"), "titel", 0, 6); Stil.zeile(ci, Vector2(220, 512), str(0 if tages else druck), 44, Color("ffd98a") if druck > 0 and not tages else Stil.BEIN, "zahl", 0, 6); var y := 552.0
	if tages: Stil.satz(ci, Rect2(48, y - 12, 344, 0), "Beim Tages-Abstieg gilt für alle dasselbe.", 18, Stil.MATT, true)
	elif f.druck_max() == 0: Stil.satz(ci, Rect2(48, y - 12, 344, 0), "Bezwinge den Wächter von Sohle 3, dann kannst du es dir hier schwerer machen. Je Stufe gibt es 5 % mehr Erz.", 18, Stil.MATT, true)
	else:
		Stil.zeile(ci, Vector2(220, y), "bis Stufe %d frei, +%d %% Erz" % [f.druck_max(), druck * 5], 17, Color("ffd98a"), "text", 0, 4); y += 12.0; var n := 7 if druck > 7 else druck
		for i in n: var st_ := druck - 1 - i; y += Stil.satz(ci, Rect2(48, y, 344, 0), "%d: %s" % [st_ + 1, Tiefe.DRUCK[st_].text], 15, Stil.BEIN if i == 0 else Stil.MATT) + 3.0; if y > 740.0: break
	# Saat
	var sf := felder.filter(func(q: Dictionary) -> bool: return q.id == "saat")[0] as Dictionary; Stil.zeile(ci, Vector2(640, 458), "Saat", 27, Stil.BEIN, "titel", 0, 6); _kleiner(ci, sf, str(_datum) if tages else "zufällig" if saat == 0 else str(saat)); Stil.satz(ci, Rect2(478, 536, 324, 0), "Gleiche Saat, gleicher Berg. Zum Teilen oder Noch-einmal-Versuchen.", 17, Stil.MATT, true)
	# Tages-Abstieg
	var tf := felder.filter(func(q: Dictionary) -> bool: return q.id == "tag")[0] as Dictionary; Stil.zeile(ci, Vector2(1040, 458), "Tages-Abstieg", 27, Color("9fd6e0"), "titel", 0, 6); _kleiner(ci, tf, "Heute: an" if tages else "Heute: aus", tages); y = 536.0
	for m: String in _heute: y += Stil.satz(ci, Rect2(858, y, 364, 0), Segen.TAG[m].name + ": " + Segen.TAG[m].text, 16, Stil.BEIN if tages else Stil.MATT) + 4.0
	var best: Array = f.tage.get(_datum, []); Stil.zeile(ci, Vector2(1040, y + 18), "Heute noch nicht gewagt" if best.is_empty() else "Dein Bestes heute: Sohle %d, Etage %d" % [best[0], int(best[1]) + 1], 17, Color("ffd98a"), "text", 0, 4)
	knopf(ci, felder[-2], "Hinab", 32); knopf(ci, felder[-1], "Probeschicht", 25); Stil.zeile(ci, Vector2(1040, 704), "Zwei kurze Sohlen, sechs alte Bekannte", 16, Stil.MATT, "kursiv", 0, 4)
func _kleiner(ci: CanvasItem, q: Dictionary, s: String, hell := false) -> void:
	var r: Rect2 = q.r; r.position += _versatz(q); var an := ist(q); if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(34, 26, 34, 26), false, Color(1.0, 0.6, 0.25, 0.4))
	Stil.tafel(ci, r, Stil.GOLD if an or hell else Color(0.5, 0.45, 0.35, 0.6), Color(0.13, 0.23, 0.26) if hell else Color(0.09, 0.15, 0.18) if an else Color(0.05, 0.08, 0.10)); Stil.zeile(ci, r.get_center() + Vector2(0, 9), s, 26, (Color("ffe3ae") if an or hell else Stil.BEIN) if q.an else Color(Stil.MATT, 0.5), "titel", 0)
func _aspekt(ci: CanvasItem, q: Dictionary, gewaehlt_: bool) -> void:
	var id: String = q.id.substr(2); var d: Dictionary = Helden.ASPEKTE[id]; var r: Rect2 = q.r; r.position += _versatz(q) + Vector2(0, -5 if ist(q) else 0); var frei: bool = id in st.fort.frei("aspekte") or tages; var fa: Color = Stil.ADER.get(d.ader, Stil.GOLD); var a := 1.0 if frei else 0.45
	if gewaehlt_ or ist(q): ci.draw_texture_rect(Effekt.weich(), r.grow_individual(60, 44, 60, 44), false, Color(fa, 0.42 if gewaehlt_ else 0.22))
	Stil.tafel(ci, r, Color.WHITE if ist(q) else Color(fa, 1.0 if gewaehlt_ else 0.45), Color(0.10, 0.17, 0.20, 0.98) if gewaehlt_ else Color(0.05, 0.08, 0.10, 0.94), 11.0); var x := r.position.x + 16.0; Stil.zeile(ci, r.position + Vector2(140, 36), d.name, 26, Color(fa.lerp(Color.WHITE, 0.3), a), "titel", 0, 4)
	if not frei: Stil.symbol(ci, "weg/dunkel", r.position + Vector2(140, 96), 64, Color(1, 1, 1, 0.6)); var weg: String = Faehrten.D.keys().filter(func(g: String) -> bool: return id in Faehrten.D[g].gibt.get("aspekte", []))[0]; Stil.satz(ci, Rect2(x, r.position.y + 142, 248, 0), "Fährte „%s“: %s" % [Faehrten.D[weg].name, Faehrten.D[weg].text], 18, Stil.MATT, true); return
	Stil.symbol(ci, "zeichen/heilen", Vector2(x + 14, r.position.y + 62), 24); Stil.zeile(ci, Vector2(x + 30, r.position.y + 69), "%d Leben" % d.leben, 19, Color("ff9a86"), "fett"); if not d.relikte.is_empty(): Stil.symbol(ci, "relikt/" + d.relikte[0], Vector2(r.end.x - 36, r.position.y + 60), 42)
	var h := Stil.satz(ci, Rect2(x, r.position.y + 90, 248, 0), d.text, 18, Stil.BEIN); var n := {}; for k: String in d.deck: n[k] = n.get(k, 0) + 1
	var teile := n.keys().map(func(k: String) -> String: return ("%d× " % n[k] if n[k] > 1 else "") + Blatt.daten(k.trim_suffix("+")).name + ("+" if k.ends_with("+") else "")); if not d.relikte.is_empty(): teile.append("Relikt: " + Relikte.D[d.relikte[0]].name)
	Stil.satz(ci, Rect2(x, r.position.y + 100 + h, 248, 0), ", ".join(teile), 16, Stil.MATT)
