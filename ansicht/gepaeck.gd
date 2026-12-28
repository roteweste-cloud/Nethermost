class_name Gepaeck
extends Schirm
## Uebersicht waehrend des Abstiegs: Traenke am Guertel, Relikte, Schlussstein, Verwerfungen. Einen Trank kann man hier weggiessen.
const B := 730.0                     # Breite des Felds links
var _weg := -1                       # dieser Trank wird beim naechsten Druecken weggegossen
func _ready() -> void: super(); _dunkel = 0.0
func _alle() -> Array: return st.lauf.steine().map(func(s: String) -> String: return "ss_" + s) + st.lauf.relikte
## Verwerfungen, gleiche nur einmal: [[Kennung, Anzahl], ...]
func _berg() -> Array:
	var n := {}; for v in st.lauf.verwerfungen: n[v] = n.get(v, 0) + 1
	return n.keys().map(func(v: String) -> Array: return [v, n[v]])
func _vh() -> float: return 0.0 if st.lauf.verwerfungen.is_empty() else 40.0 + ceilf(_berg().size() / 3.0) * 44.0
## Die Relikte werden kleiner, bis alle zwischen Guertel und Verwerfungen passen
func _g() -> float:
	var g := 92.0; var n := _alle().size(); while g > 36.0 and ceilf(n / floorf(B / g)) * g > 440.0 - _vh(): g -= 2.0
	return g
func _baue() -> void:
	var l := st.lauf; var alle := _alle(); var g := _g(); var je := int(B / g)
	for i in l.traenke.size(): feld("t%d" % i, Rect2(150 + i * 80, 168, 72, 72), _giesse.bind(i))
	for i in alle.size(): feld("r%d" % i, Rect2(150 + (i % je) * g, 300 + i / je * g, g - 8, g - 8), ende)
	for i in _berg().size(): feld("v%d" % i, Rect2(150 + (i % 3) * 244, 780 - _vh() + i / 3 * 44, 236, 38), ende)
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
func _male_hinten(ci: CanvasItem) -> void: ci.draw_rect(Rect2(-1000, -800, 3300, 2400), Color(0.02, 0.035, 0.05, 0.97))
func _male(ci: CanvasItem) -> void:
	var l := st.lauf; ueberschrift(ci, "Gepäck", "", 96); Stil.zeile(ci, Vector2(150, 156), "Gürtel, %d von %d Plätzen" % [l.traenke.size(), l.guertel()], 24, Stil.BEIN, "titel")
	for i in range(l.traenke.size(), l.guertel()): var r := Rect2(150 + i * 80, 168, 72, 72); Stil.tafel(ci, r, Color(0.4, 0.45, 0.45, 0.3)); Stil.symbol(ci, "trank/leer", r.get_center(), 56, Color(1, 1, 1, 0.4))
	Stil.zeile(ci, Vector2(150, 286), "Relikte", 24, Stil.BEIN, "titel"); if _alle().is_empty(): Stil.zeile(ci, Vector2(150, 336), "Noch nichts gefunden. Truhen, Brocken und Funde ändern das.", 19, Stil.MATT, "kursiv")
	if not l.verwerfungen.is_empty(): Stil.zeile(ci, Vector2(150, 768 - _vh()), "Verwerfungen", 24, Color("ff9a86"), "titel")
	for f in felder:
		if f.id == "leer": continue
		var r: Rect2 = f.r; var an := ist(f)
		if f.id[0] == "v": var v: Array = _berg()[int(f.id.substr(1))]; Stil.tafel(ci, r, Color("ff7a5c") if an else Color(0.6, 0.3, 0.25, 0.7)); Stil.zeile(ci, r.get_center() + Vector2(0, 7), Tiefe.verwerfung(v[0]).name + (" ×%d" % v[1] if v[1] > 1 else ""), 19, Stil.BEIN, "titel", 0)
		elif _ist_trank(f.id): var i := int(f.id.substr(1)); Stil.tafel(ci, r, Color("ff7a5c") if _weg == i else Stil.GOLD if an else Color(0.4, 0.45, 0.45, 0.5)); Stil.symbol(ci, "trank/" + l.traenke[i], r.get_center(), 72.0 if an else 64.0)
		else: Stil.tafel(ci, r, Stil.GOLD if an else Color(0.4, 0.45, 0.45, 0.5)); Stil.symbol(ci, "relikt/" + _alle()[int(f.id.substr(1))], r.get_center(), r.size.x * (0.92 if an else 0.8))
	var id := gewaehlt(); if id in ["", "leer"]: return
	var trank := _ist_trank(id); var nr := int(id.substr(1)); var berg := id[0] == "v"; var bild: String = "trank/" + l.traenke[nr] if trank else Deutung.VERWERFUNG[_berg()[nr][0]] if berg else "relikt/" + _alle()[nr]
	var t: Array = [Tiefe.verwerfung(_berg()[nr][0]).name, Tiefe.verwerfung(_berg()[nr][0]).text] if berg else tranktext(l.traenke[nr], l) if trank else relikttext(_alle()[nr], l)
	var r := Rect2(920, 190, 270, 350); Stil.tafel(ci, r); if bild != "": Stil.symbol(ci, bild, Vector2(1055, 262), 118)
	var gr := 23; while gr > 16 and Stil.breite(t[0], gr, "titel") > 250: gr -= 1
	Stil.zeile(ci, Vector2(1055, 354), t[0], gr, Stil.GOLD, "titel", 0); Stil.satz(ci, Rect2(938, 366, 234, 0), t[1], 18, Stil.BEIN, true)
	if trank: Stil.satz(ci, Rect2(938, 486, 234, 44), "Noch einmal, und er ist weg." if _weg >= 0 else "Trinken kannst du ihn im Kampf." + (" Anklicken: weggießen." if Eingabe.maus else ""), 16, Color("ff9a86") if _weg >= 0 else Stil.MATT, true, true)
