class_name Gepaeck
extends Schirm
## Die ausgerollte Ledertasche: Uebersicht waehrend des Abstiegs: Traenke am Guertel, Relikte, Schlussstein, Verwerfungen. Einen Trank kann man hier weggiessen.
const B := 730.0                     # Breite des Felds links
var _weg := -1                       # dieser Trank wird beim naechsten Druecken weggegossen
func _ready() -> void: fest = true; grund("ort/gepaeck", 0.1); super()
func _alle() -> Array: return st.lauf.steine().map(func(s: String) -> String: return "ss_" + s) + st.lauf.relikte
## Verwerfungen, gleiche nur einmal: [[Kennung, Anzahl], ...]
func _berg() -> Array:
	var n := {}; for v in st.lauf.verwerfungen: n[v] = n.get(v, 0) + 1
	return n.keys().map(func(v: String) -> Array: return [v, n[v]])
func _vh() -> float: return 0.0 if st.lauf.verwerfungen.is_empty() else 40.0 + ceilf(_berg().size() / 3.0) * 44.0
## Die Relikte werden kleiner, bis alle zwischen Guertel und Verwerfungen passen
func _g() -> float:
	var g := 92.0; var n := _alle().size(); while g > 36.0 and ceilf(n / floorf(B / g)) * g > 408.0 - _vh(): g -= 2.0
	return g
func _baue() -> void:
	var l := st.lauf; var alle := _alle(); var g := _g(); var je := int(B / g)
	for i in l.traenke.size(): feld("t%d" % i, Rect2(324 + i * 80, 168, 72, 72), _giesse.bind(i))
	for i in alle.size(): feld("r%d" % i, Rect2(150 + (i % je) * g, 300 + i / je * g, g - 8, g - 8), ende)
	for i in _berg().size(): feld("v%d" % i, Rect2(150 + (i % 3) * 244, 748 - _vh() + i / 3 * 44, 236, 38), ende)
	if felder.is_empty(): feld("leer", Rect2(540, 360, 200, 60), ende)
func _giesse(i: int) -> void:
	if _weg != i: _weg = i; return
	_weg = -1; st.lauf.giesse_weg(i); st.sichere(); Klang.spiele("trinken", 0.8); baue()
func _zurueck() -> void: ende()
func _takt(_d: float) -> void:
	if _weg >= 0 and gewaehlt() != "t%d" % _weg: _weg = -1
	if zeit > 0.2 and Eingabe.gedrueckt("ablage"): ende()
func _hinweise() -> Array: return [["nein", "Zurück"]] + ([["ja", "Weggießen" if _weg < 0 else "Wirklich weggießen"]] if _ist_trank(gewaehlt()) else [])
func _ist_trank(id: String) -> bool: return id.length() == 2 and id[0] == "t" and id.substr(1).is_valid_int()
func _male_hinten(ci: CanvasItem) -> void: umrande(ci); var f := 0.8 + 0.12 * sin(zeit * 5.3) * sin(zeit * 2.1) + 0.08 * sin(zeit * 1.4); ci.draw_texture_rect(Effekt.weich(), Rect2(-30, -70, 480, 480), false, Color(1.0, 0.62, 0.22, 0.24 * f))
## Eine aufgenaehte Ledertasche. an = angewaehlt, warnt = rot
func _tasche(ci: CanvasItem, r: Rect2, an: bool, warnt := false, leer := false) -> void:
	var f := Color("5a3420") if an else Color("3a2217"); ci.draw_colored_polygon(Stil.achteck(Rect2(r.position + Vector2(2, 4), r.size), 9), Color(0, 0, 0, 0.35)); ci.draw_colored_polygon(Stil.achteck(r, 9), Color(f, 0.5 if leer else 0.94)); if an: ci.draw_texture_rect(Effekt.weich(), r.grow(r.size.x * 0.12), false, Color(1.0, 0.72, 0.34, 0.42 + 0.08 * sin(zeit * 4.0)))
	var n := Stil.achteck(r.grow(-4), 7); var s_ := Color("ff7a5c") if warnt else Color("ffd98a") if an else Color(0.85, 0.72, 0.5, 0.25 if leer else 0.5)
	for i in n.size(): ci.draw_dashed_line(n[i], n[(i + 1) % n.size()], s_, 1.6, 5.0)
## Alles rutscht beim Oeffnen kurz nacheinander in seine Tasche
func _herein(i: int) -> float: var t := clampf((zeit - 0.02 - i * 0.018) * 5.5, 0.0, 1.0); return t * (1.0 + 0.32 * sin(t * PI))
## Ein Lichtstreif laeuft ueber das Gewaehlte
func _glanz(ci: CanvasItem, r: Rect2) -> void: var k := fmod(zeit * 0.7, 1.6); if k < 1.0: var x := r.position.x + 8 + (r.size.x - 26) * k; ci.draw_colored_polygon(PackedVector2Array([Vector2(x + 8, r.position.y + 6), Vector2(x + 16, r.position.y + 6), Vector2(x + 6, r.end.y - 6), Vector2(x - 2, r.end.y - 6)]), Color(1, 0.95, 0.8, 0.22 * sin(k * PI)))
func _male(ci: CanvasItem) -> void:
	var l := st.lauf; ueberschrift(ci, "Gepäck", "", 96); Stil.zeile(ci, Vector2(324, 156), "Gürtel, %d von %d Plätzen" % [l.traenke.size(), l.guertel()], 24, Stil.BEIN, "titel")
	for i in range(l.traenke.size(), l.guertel()): var r := Rect2(324 + i * 80, 168, 72, 72); _tasche(ci, r, false, false, true); Stil.symbol(ci, "trank/leer", r.get_center(), 56, Color(1, 1, 1, 0.4))
	Stil.zeile(ci, Vector2(150, 286), "Relikte", 24, Stil.BEIN, "titel"); if _alle().is_empty(): Stil.zeile(ci, Vector2(150, 336), "Noch nichts gefunden. Truhen, Brocken und Funde ändern das.", 19, Stil.MATT, "kursiv")
	if not l.verwerfungen.is_empty(): Stil.zeile(ci, Vector2(150, 736 - _vh()), "Verwerfungen", 24, Color("ff9a86"), "titel")
	for f in felder:
		if f.id == "leer": continue
		var r: Rect2 = f.r; var an := ist(f)
		if f.id[0] == "v": var v: Array = _berg()[int(f.id.substr(1))]; Stil.tafel(ci, r, Color("ff7a5c") if an else Color(0.6, 0.3, 0.25, 0.7)); Stil.zeile(ci, r.get_center() + Vector2(0, 7), Tiefe.verwerfung(v[0]).name + (" ×%d" % v[1] if v[1] > 1 else ""), 19, Stil.BEIN, "titel", 0)
		elif _ist_trank(f.id): var i := int(f.id.substr(1)); _tasche(ci, r, an, _weg == i); ci.draw_set_transform(r.get_center() + Vector2(0, -26), (0.13 if an else 0.05) * sin(zeit * (3.4 if an else 1.5) + i * 1.3) if st.opt.ruettel else 0.0); Stil.symbol(ci, "trank/" + l.traenke[i], Vector2(0, 26), (72.0 if an else 62.0) * _herein(i)); ci.draw_set_transform(Vector2.ZERO)
		else: _tasche(ci, r, an); var i := int(f.id.substr(1)); var c := r.get_center() + (Vector2(0, -2.0 - 2.0 * sin(zeit * 3.0)) if an else Vector2.ZERO); Stil.symbol(ci, "relikt/" + _alle()[i], c, r.size.x * (0.94 if an else 0.78) * _herein(i + l.traenke.size())); if an: _glanz(ci, r)
	var id := gewaehlt(); if id in ["", "leer"]: return
	var trank := _ist_trank(id); var nr := int(id.substr(1)); var berg := id[0] == "v"; var bild: String = "trank/" + l.traenke[nr] if trank else Deutung.VERWERFUNG[_berg()[nr][0]] if berg else "relikt/" + _alle()[nr]
	var t: Array = [Tiefe.verwerfung(_berg()[nr][0]).name, Tiefe.verwerfung(_berg()[nr][0]).text] if berg else tranktext(l.traenke[nr], l) if trank else relikttext(_alle()[nr], l)
	var r := Rect2(920, 190, 270, 350); Stil.tafel(ci, r); if bild != "": Stil.symbol(ci, bild, Vector2(1055, 262), 118)
	var gr := 23; while gr > 16 and Stil.breite(t[0], gr, "titel") > 250: gr -= 1
	Stil.zeile(ci, Vector2(1055, 354), t[0], gr, Stil.GOLD, "titel", 0); Stil.satz(ci, Rect2(938, 366, 234, 0), t[1], 18, Stil.BEIN, true)
	if trank: Stil.satz(ci, Rect2(938, 486, 234, 44), "Noch einmal, und er ist weg." if _weg >= 0 else "Trinken kannst du ihn im Kampf." + (" Anklicken: weggießen." if Eingabe.maus else ""), 16, Color("ff9a86") if _weg >= 0 else Stil.MATT, true, true)
