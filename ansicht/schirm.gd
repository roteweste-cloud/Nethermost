class_name Schirm
extends Node2D
## Grundlage aller Bildschirme ausserhalb des Kampfs. Ein Bildschirm legt Felder an (Rechteck + was beim Druecken geschieht) und malt.
## Auswahl per Stick, Steuerkreuz, Maus oder Finger kommt von hier. Koordinaten 1280 x 800, unten mittig im Fenster, li/re/ob = Raender breiterer Fenster.
signal fertig(was: Variant)
var st: Stand
var felder: Array[Dictionary] = []    # {id, r, tun, an, ...}
var wahl := 0
var li := 0.0
var re := 1280.0
var ob := 0.0
var zeit := 0.0
var kopf := false                     # Kopfleiste des Abstiegs zeigen
var gesperrt := false                 # etwas liegt darueber oder es wird gewechselt
var tempo := 1.0
var strecke := false                  # Hintergrund dehnen statt beschneiden, wenn seine Mitte und Raender passen muessen
var fest := false                     # Hintergrund bleibt im Massstab der Felder, was daneben frei bleibt, wird dunkel (gemalte Tische und Schraenke)
var _grund := Sprite2D.new()
var _dunkel := 0.0
var _ueber: Node
var _ruettel := 0.0
var _hinten := Leinwand.neu(_male_hinten)
var _vorn := Leinwand.neu(_male_alles)

func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _grund.centered = false; add_child(_grund); move_child(_grund, 0); add_child(_hinten); move_child(_hinten, 1); _vorn.z_index = 60; add_child(_vorn)
	get_viewport().size_changed.connect(_richte_ein); _richte_ein()
func _richte_ein() -> void:
	var s := get_viewport_rect().size; position = Vector2(s.x * 0.5 - 640, s.y - 800); li = -position.x; re = 1280 + position.x; ob = -position.y
	if _grund.texture: var g := _grund.texture.get_size(); var m := maxf(s.x / g.x, s.y / g.y); _grund.scale = Vector2(m, m); _grund.position = Vector2(640 - g.x * m * 0.5, 800 - g.y * m)
	if strecke and _grund.texture and s.x / s.y < 2.0: _grund.scale = s / _grund.texture.get_size(); _grund.position = Vector2(li, ob)
	if fest and _grund.texture: var g := _grund.texture.get_size(); var m := 800.0 / g.y; _grund.scale = Vector2(m, m); _grund.position = Vector2(640 - g.x * m * 0.5, 0)
	baue()
## Hintergrundbild fuellt das Fenster, dunkel = 0 (voll) bis 1 (schwarz)
func grund(n: String, dunkel := 0.0) -> void: _grund.texture = Stil.bild(n); _dunkel = dunkel; _grund.modulate = Color(1.0 - dunkel, 1.0 - dunkel * 0.95, 1.0 - dunkel * 0.86)
## Bei festem Hintergrund: der Streifen darum herum, weich auslaufend
func umrande(ci: CanvasItem, f := Color("0d1016")) -> void: rahme(ci, li, re, ob, _grund.position.x, f)
static func rahme(ci: CanvasItem, li_: float, re_: float, ob_: float, x0: float, f: Color) -> void:
	var x1 := 1280.0 - x0; var leer := Color(f, 0.0); if ob_ < 0.0: ci.draw_rect(Rect2(li_, ob_, re_ - li_, -ob_), f); verlauf(ci, Rect2(li_, 0, re_ - li_, 46), f, leer)
	if li_ < x0 + 1.0: for q: Array in [[li_, x0 + 1.0, x0 + 60.0], [re_, x1 - 1.0, x1 - 60.0]]: ci.draw_rect(Rect2(minf(q[0], q[1]), ob_, absf(q[1] - q[0]), 800.0 - ob_), f); ci.draw_polygon(PackedVector2Array([Vector2(q[1], ob_), Vector2(q[2], ob_), Vector2(q[2], 800), Vector2(q[1], 800)]), PackedColorArray([f, leer, leer, f]))
func baue() -> void:
	var alt: String = felder[wahl].id if wahl < felder.size() else ""; felder.clear(); _baue(); wahl = clampi(wahl, 0, maxi(felder.size() - 1, 0))
	for i in felder.size(): if felder[i].id == alt: wahl = i
func feld(id: String, r: Rect2, tun: Callable, an := true, mehr := {}) -> void: var f := {"id": id, "r": r, "tun": tun, "an": an}; f.merge(mehr); felder.append(f)
func gewaehlt() -> String: return felder[wahl].id if wahl < felder.size() else ""
func waehle(id: String) -> void: for i in felder.size(): if felder[i].id == id: wahl = i
# --- von den Bildschirmen ausgefuellt ---
func _baue() -> void: pass
func _male(_ci: CanvasItem) -> void: pass
func _male_hinten(_ci: CanvasItem) -> void: pass
func _zurueck() -> void: pass
func _hinweise() -> Array: return [["ja", "Wählen"]]
func _takt(_d: float) -> void: pass
## Welche Karte sich gerade gross ansehen laesst: {karten = alle zum Blaettern, i = diese, ort und mass = wo sie liegt}, leer = keine
func _ansehen() -> Dictionary: return {}
func _maus_wahl_erlaubt(_i: int, _p: Vector2) -> bool: return true

# --- Bedienung ---
func _process(d: float) -> void:
	zeit += d; _ruettel = maxf(_ruettel - d * 4.0, 0.0); _takt(d); if gesperrt or _ueber != null or zeit < 0.12: return
	for q: Array in [["links", Vector2.LEFT], ["rechts", Vector2.RIGHT], ["hoch", Vector2.UP], ["runter", Vector2.DOWN]]: if Eingabe.schritt(q[0]): _richtung(q[1])
	if Eingabe.maus: var p := Eingabe.maus_in(self); var i := unter(p); var q := _ansehen() if i >= 0 and i != wahl else {}; if i >= 0 and _maus_wahl_erlaubt(i, p) and (q.is_empty() or not Grosskarte.lupe(q.ort, q.mass).has_point(p)): _setze_wahl(i)      # auf der Lupe bleibt ihre Karte angewaehlt
	if Eingabe.gedrueckt("ja"): druecke()
	elif Eingabe.gedrueckt("nein"): _zurueck()
	elif Eingabe.gedrueckt("arm"): sieh_an()
	elif kopf and Eingabe.gedrueckt("zieh"): zeige_deck()
	elif kopf and Eingabe.gedrueckt("ablage"): zeige_gepaeck()
func _richtung(v: Vector2) -> void: if not felder.is_empty(): _setze_wahl(nachbar(wahl, v))
func _setze_wahl(i: int) -> void: if i != wahl and i >= 0: wahl = i; Klang.spiele("tick")
## Das naechste Feld in dieser Richtung, sonst dasselbe
func nachbar(i: int, v: Vector2) -> int:
	if i >= felder.size(): return 0
	var best := i; var bw := INF; var a: Rect2 = felder[i].r; var c := a.get_center()
	for j in felder.size():
		if j == i: continue
		var b: Rect2 = felder[j].r; var q := b.get_center() - c; var l := q.dot(v); if l < 6.0: continue
		var quer := absf(q.y) if v.y == 0.0 else absf(q.x); var ueberlappt := (minf(a.end.y, b.end.y) > maxf(a.position.y, b.position.y)) if v.y == 0.0 else (minf(a.end.x, b.end.x) > maxf(a.position.x, b.position.x))
		var w := l + quer * (0.4 if ueberlappt else 2.6) + (0.0 if ueberlappt else 60.0); if w < bw: bw = w; best = j
	return best
func unter(p: Vector2) -> int:
	for i in range(felder.size() - 1, -1, -1): if (felder[i].r as Rect2).has_point(p): return i
	return -1
func druecke() -> void:
	if wahl >= felder.size() or gesperrt: return
	if not felder[wahl].an: _ruettel = 1.0; Klang.spiele("nein"); return
	Klang.spiele("ja"); (felder[wahl].tun as Callable).call()
func _unhandled_input(e: InputEvent) -> void:
	if gesperrt or _ueber != null or zeit < 0.12 or not e is InputEventMouseButton or not e.pressed: return
	if e.button_index == MOUSE_BUTTON_LEFT:
		var p := Eingabe.maus_in(self)
		if kopf: for q: Array in _kopfknoepfe(): if q[0].has_point(p): get_viewport().set_input_as_handled(); q[2].call(); return
		var q := _ansehen(); if not q.is_empty() and Grosskarte.lupe(q.ort, q.mass).has_point(p): get_viewport().set_input_as_handled(); sieh_an(); return
		var i := unter(p); if i >= 0: get_viewport().set_input_as_handled(); wahl = i; druecke()
	elif e.button_index == MOUSE_BUTTON_RIGHT: _zurueck()
func ende(was: Variant = null) -> void: if not gesperrt: gesperrt = true; fertig.emit(was)

# --- Was auf den Hintergruenden lebt ---
## Schwebende Lichtpunkte, die langsam aufsteigen
static func staub(ci: CanvasItem, t: float, r: Rect2, n := 26, f := Color(1.0, 0.72, 0.38, 0.55)) -> void:
	for i in n: var q := fposmod(t * (0.035 + 0.02 * fposmod(i * 0.37, 1.0)) + i * 0.618, 1.0); ci.draw_circle(Vector2(r.position.x + r.size.x * fposmod(i * 0.381, 1.0) + 24.0 * sin(t * 0.5 + i), r.end.y - r.size.y * 0.975 * q), 1.4 + fposmod(i * 0.7, 1.0) * 1.4, Color(f, f.a * sin(q * PI)))
## Flackernder Schein einer gemalten Laterne
static func laterne(ci: CanvasItem, t: float, r: Rect2, a: float) -> void: ci.draw_texture_rect(Effekt.weich(), r, false, Color(1.0, 0.62, 0.22, a * (0.8 + 0.12 * sin(t * 5.3) * sin(t * 2.1) + 0.08 * sin(t * 1.4))))
## Der obere Streifen eines festen Hintergrunds noch einmal, ueber allem, was darunter wegrollt
static func kopfstreifen(ci: CanvasItem, n: String, hoch: float, f: Color, x0 := -1000.0, x1 := 2300.0) -> void:
	var t := Stil.bild(n); var m := t.get_height() / 800.0; var li_ := 640.0 - t.get_width() / m * 0.5; var a := maxf(x0, li_); var b := minf(x1, 1280.0 - li_)
	ci.draw_rect(Rect2(x0, -800, x1 - x0, 800.0 + minf(hoch, 1.0)), Color("0d1016")); if hoch <= 0.0: return
	if x0 < li_: ci.draw_rect(Rect2(x0, 0, li_ - x0, hoch), Color("0d1016"))
	if x1 > 1280.0 - li_: ci.draw_rect(Rect2(1280.0 - li_, 0, x1 - 1280.0 + li_, hoch), Color("0d1016"))
	ci.draw_texture_rect_region(t, Rect2(a, 0, b - a, hoch), Rect2((a - li_) * m, 0, (b - a) * m, hoch * m), f); verlauf(ci, Rect2(x0, hoch, x1 - x0, 16), Color(0, 0, 0, 0.45), Color(0, 0, 0, 0))
## Zeichenflaeche ci zeigt, was hinter ihr liegt, unscharf und dunkel. Gemalt wird darauf nur mit male_schleier
static func schleier(ci: CanvasItem, hell := 0.34) -> void: var m := ShaderMaterial.new(); m.shader = preload("res://ansicht/schleier.gdshader"); m.set_shader_parameter("hell", hell); ci.material = m
static func male_schleier(ci: CanvasItem, a := 1.0) -> void: ci.draw_rect(Rect2(-1000, -800, 3300, 2400), Color(0.012, 0.022, 0.034, a))

# --- Ueberlagerungen ---
func lege_auf(n: Node2D, sig: Signal) -> void: _ueber = n; n.z_index = 200; add_child(n); sig.connect(func(_x: Variant = null) -> void: schliesse(), CONNECT_ONE_SHOT | CONNECT_DEFERRED)
func schliesse() -> void: if _ueber != null: _ueber.queue_free(); _ueber = null; zeit = 0.0; baue()
func sieh_an() -> void: var q := _ansehen(); if not q.is_empty(): var g := Grosskarte.neu(q.karten, q.i); lege_auf(g, g.zu)
func zeige_deck() -> void: var s := Stapelbild.neu("Dein Deck", "", st.lauf.deck); lege_auf(s, s.zu); Klang.spiele("karte")
func zeige_gepaeck() -> void: var g := Gepaeck.new(); g.st = st; lege_auf(g, g.fertig); Klang.spiele("karte")

# --- Malen ---
func _male_alles(ci: CanvasItem) -> void:
	_male(ci); if kopf: _male_kopf(ci)
	if _ueber != null or gesperrt: return
	var q := _ansehen(); if Eingabe.maus and not q.is_empty(): Grosskarte.male_lupe(ci, Grosskarte.lupe(q.ort, q.mass))
	if not Eingabe.maus: hinweise(ci, ([] if q.is_empty() else [["arm", "Groß ansehen"]]) + _hinweise())
func _kopfknoepfe() -> Array: return [[Rect2(re - 60, ob + 6, 52, 40), "menue", func() -> void: st.menue.emit()], [Rect2(re - 168, ob + 6, 102, 40), "Gepäck", zeige_gepaeck], [Rect2(re - 270, ob + 6, 96, 40), Sprache.f("Deck %d", st.lauf.deck.size()), zeige_deck]]
func _male_kopf(ci: CanvasItem) -> void:
	var l := st.lauf; var y := ob + 32.0; var x := li + 18.0; verlauf(ci, Rect2(li, ob - 2, re - li, 78), Color(0.015, 0.03, 0.05, 0.94), Color(0.02, 0.04, 0.06, 0))
	Stil.zeile(ci, Vector2(x, y + 1), Helden.D[l.held()].name, Stil.passend(Helden.D[l.held()].name, 28, 90.0, "titel"), Stil.BEIN, "titel", -1, 5); Stil.symbol(ci, "zeichen/heilen", Vector2(li + 122, y - 8), 25); Stil.zeile(ci, Vector2(li + 138, y), "%d/%d" % [l.leben, l.leben_max], 21, Color("ff9a86"), "zahl", -1, 5)
	Stil.symbol(ci, "ding/lohn", Vector2(li + 226, y - 8), 28); Stil.zeile(ci, Vector2(li + 243, y), str(l.lohn), 21, Color("ffd98a"), "zahl", -1, 5); Stil.symbol(ci, "weg/erz", Vector2(li + 306, y - 8), 26); Stil.zeile(ci, Vector2(li + 322, y), str(l.erz), 21, Color("ffc35a"), "zahl", -1, 5)
	Stil.zeile(ci, Vector2(li + 372, y), Sprache.f("Sohle %d%s", [l.sohle, "" if l.etage < 0 else " · Wächter" if l.etage >= Weg.ETAGEN else Sprache.f(" · Etage %d", (l.etage + 1))]), 18, Stil.MATT, "fett", -1, 4)
	var alle := l.steine().map(func(q: String) -> String: return "ss_" + q) + l.relikte; var gu := maxi(l.guertel(), l.traenke.size()); var x0 := li + 566.0 + gu * 31.0; var platz := re - 296.0 - x0; var trank := -1; var je := minf(40.0, platz / maxf(alle.size(), 1.0)); var zeig := -1
	for i in gu:
		var c := Vector2(li + 552 + i * 31, y - 8); if Eingabe.maus and Rect2(c - Vector2(15, 20), Vector2(30, 40)).has_point(Eingabe.maus_in(self)) and i < l.traenke.size(): trank = i
		if i < l.traenke.size(): Stil.symbol(ci, "trank/" + l.traenke[i], c, 42.0 if trank == i else 33.0)
		else: Stil.symbol(ci, "trank/leer", c, 30.0, Color(1, 1, 1, 0.55))
	for i in alle.size():
		var c := Vector2(x0 + i * je, y - 8); if Eingabe.maus and absf(Eingabe.maus_in(self).x - c.x) < je * 0.5 and absf(Eingabe.maus_in(self).y - c.y) < 20.0: zeig = i
		Stil.symbol(ci, "relikt/" + alle[i], c, 44.0 if zeig == i else 34.0)
	for q: Array in _kopfknoepfe():
		var r: Rect2 = q[0]; if q[1] == "menue": taste_oder(ci, r, "menue", "☰")
		else: taste_oder(ci, r, "zieh" if q[1].begins_with("Deck") else "ablage", q[1])
	if zeig >= 0: var t := relikttext(alle[zeig], l); Kampfbild.tafeln(ci, Vector2(clampf(x0 + zeig * je - 130, li + 8, re - 270), ob + 56), 260, [[t[0], t[1], Stil.GOLD, ""]])
	if trank >= 0: var t := tranktext(l.traenke[trank], l); Kampfbild.tafeln(ci, Vector2(clampf(li + 422 + trank * 31, li + 8, re - 270), ob + 56), 260, [[t[0], t[1], Stil.GOLD, ""]])
## Kleiner Knopf der Kopfleiste. Mit Controller zeigt er seine Taste
func taste_oder(ci: CanvasItem, r: Rect2, a: String, s: String) -> void:
	var an := Eingabe.maus and r.has_point(Eingabe.maus_in(self)); ci.draw_colored_polygon(Stil.achteck(r, 6), Color(0.10, 0.17, 0.21, 0.95) if not an else Color(0.2, 0.33, 0.38, 0.98)); var c := r.get_center()
	if s == "☰": for i in 3: ci.draw_rect(Rect2(c.x - 10, c.y - 8 + i * 6.5, 20, 3), Stil.BEIN)
	elif Eingabe.maus: Stil.zeile(ci, c + Vector2(0, 6), s, 18, Stil.BEIN, "fett", 0)
	else: taste(ci, Vector2(r.position.x + 17, c.y), a); Stil.zeile(ci, c + Vector2(15, 6), s, 16, Stil.BEIN, "fett", 0)
## Eine Figur weiter: L1 und R1
func naechste_figur(jetzt: String, v: int, alle: bool) -> String: var l: Array = Helden.D.keys().filter(func(h: String) -> bool: return alle or h in st.fort.figuren()); return l[posmod(l.find(jetzt) + v, l.size())]
## Kleines Schild mit Kopf, Name und Anspruch. felder: "h_<Figur>"
func figurenschild(ci: CanvasItem, q: Dictionary, hier: bool) -> void:
	var id: String = q.id.substr(2); var d: Dictionary = Helden.D[id]; var frei: bool = id in st.fort.figuren(); var r: Rect2 = q.r; r.position += _versatz(q); var an := ist(q); if an or hier: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(40, 26, 40, 26), false, Color(1.0, 0.6, 0.25, 0.42 if hier else 0.25))
	Stil.tafel(ci, r, Color.WHITE if an else Stil.GOLD if hier else Color(0.5, 0.45, 0.35, 0.6), Color(0.12, 0.20, 0.23, 0.97) if hier else Color(0.05, 0.08, 0.10, 0.94), 8.0); kopfbild(ci, id, Rect2(r.position + Vector2(5, 5), Vector2(40, 40)), Color.WHITE if frei else Color(0.02, 0.03, 0.05))
	Stil.zeile(ci, r.position + Vector2(54, 25), d.name, 24, Color("ffe3ae") if hier or an else Stil.BEIN if frei else Stil.MATT, "titel"); Stil.zeile(ci, r.position + Vector2(54, 42), d.beruf, 15, Stil.MATT, "kursiv")
	for i in 3: ci.draw_circle(Vector2(r.end.x - 42 + i * 13, r.position.y + 37), 4.2, Color("ffb24a") if i < int(d.anspruch) else Color(0.2, 0.24, 0.26), true, -1.0, true)
## Kopf einer Figur aus ihrem Standbild, quadratisch
static func kopfbild(ci: CanvasItem, id: String, r: Rect2, f := Color.WHITE) -> void:
	var t := Stil.bild("figur/" + id); var g: Array = Helden.D[id].kopf if Helden.D.has(id) else [0.13, 0.0, 0.62]; var b: float = g[2] * t.get_width(); ci.draw_texture_rect_region(t, r, Rect2(g[0] * t.get_width(), g[1] * t.get_height(), b, b), f)
static func relikttext(id: String, l: Lauf, held := "") -> Array:
	if id.begins_with("ss_"): var s: Dictionary = Relikte.SCHLUSSSTEINE[id.trim_prefix("ss_")]; return [s.name, s.text]
	var d := Relikte.mit(id, l.patina(id) if l else [0, -1], held if held != "" else l.held() if l else "marthe"); return [d.name, d.text]
static func tranktext(id: String, l: Lauf) -> Array: return [Traenke.D[id].name, Traenke.text(id, l.sohle if l else 1, l.trank_mehr() if l else 0)]
static func verlauf(ci: CanvasItem, r: Rect2, oben: Color, unten: Color) -> void: ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([oben, oben, unten, unten]))
static func tastenbreite(a: String) -> float: return maxf(Stil.breite(Eingabe.name_von(a), 15, "fett") + 12.0, 24.0)
## Beschriftung einer Taste, gibt die Breite zurueck
static func taste(ci: CanvasItem, c: Vector2, a: String) -> float:
	if Eingabe.maus: return 0.0
	var s := Eingabe.name_von(a); var w := tastenbreite(a); var rund := s.length() == 1 and Eingabe.pad and s != "☰"
	if rund: ci.draw_circle(c, 12, {"A": Color("4f9a4a"), "B": Color("b8443a"), "X": Color("3a78b0"), "Y": Color("b8953a")}.get(s, Color("3a4650")))
	else: ci.draw_colored_polygon(Stil.achteck(Rect2(c.x - w * 0.5, c.y - 11, w, 22), 5), Color("3a4650"))
	if s == "☰": for i in 3: ci.draw_rect(Rect2(c.x - 6, c.y - 5 + i * 4, 12, 2), Color.WHITE)
	else: Stil.zeile(ci, c + Vector2(0, 5), s, 15, Color.WHITE, "fett", 0)
	return w
func hinweise(ci: CanvasItem, l: Array) -> void:
	var x := re - 18.0; var q := l.duplicate(); q.reverse()
	for i in q.size():       # von rechts nach links; eine Taste ohne Text gehoert zur naechsten
		var h: Array = q[i]; var w := tastenbreite(h[0]); x -= Stil.breite(h[1], 17); Stil.zeile(ci, Vector2(x, 786), h[1], 17, Stil.BEIN, "text", -1, 5); x -= w * 0.5 + (7.0 if h[1] != "" else 0.0)
		taste(ci, Vector2(x, 781), h[0]); x -= w * 0.5 + (5.0 if i + 1 < q.size() and q[i + 1][1] == "" else 18.0)
func ueberschrift(ci: CanvasItem, s: String, unter := "", y := 118.0) -> void:
	var gr := 56; while gr > 30 and Stil.breite(s, gr, "titel") > re - li - 120.0: gr -= 1
	Stil.zeile(ci, Vector2(640, y), s, gr, Stil.GOLD, "titel", 0, 12); if unter != "": Stil.zeile(ci, Vector2(640, y + 34), unter, 21, Stil.BEIN, "kursiv", 0, 6)
func ist(f: Dictionary) -> bool: return gewaehlt() == f.id
func _versatz(f: Dictionary) -> Vector2: return Vector2(sin(zeit * 60.0) * 5.0 * _ruettel, 0) if ist(f) else Vector2.ZERO
## Emaille-Knopf mit Text
func knopf(ci: CanvasItem, f: Dictionary, s: String, gr := 24, a := "") -> void:
	var r: Rect2 = f.r; r.position += _versatz(f); var an := ist(f); while gr > 13 and Stil.breite(s, gr, "titel") > r.size.x - 30.0: gr -= 1
	if an and f.an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(46, 34, 46, 34), false, Color(1.0, 0.5, 0.22, 0.42 + 0.16 * sin(zeit * 4.0)))
	platte(ci, "ding/knopf_an" if an and f.an else "ding/knopf_aus", r, Color.WHITE if f.an else Color(0.6, 0.64, 0.7)); Stil.zeile(ci, r.get_center() + Vector2(0, gr * 0.32), s, gr, Color("fff0dc") if f.an else Stil.MATT, "titel", 0, 6)
	if a != "": taste(ci, Vector2(r.end.x - 4, r.position.y + 4), a)
## Knopfplatte in drei Teilen: Die Enden behalten ihre Form, nur die Mitte wird so breit wie noetig
static func platte(ci: CanvasItem, n: String, r: Rect2, f := Color.WHITE) -> void:
	var t := Stil.bild(n); var g := t.get_size(); var e := g.y * 0.52; var b := minf(e * r.size.y / g.y, r.size.x * 0.5)
	for q: Array in [[0.0, e, r.position.x, b], [e, g.x - e * 2.0, r.position.x + b, r.size.x - b * 2.0], [g.x - e, e, r.end.x - b, b]]:
		if q[3] > 0.0: ci.draw_texture_rect_region(t, Rect2(q[2], r.position.y, q[3], r.size.y), Rect2(q[0], 0, q[1], g.y), f)
## Grosse Wahltafel: w = {titel, text, farbe, bild, fuss, bildgroesse}
func wahltafel(ci: CanvasItem, f: Dictionary, w: Dictionary) -> void:
	var r: Rect2 = f.r; var an := ist(f); r.position += _versatz(f) + Vector2(0, -6 if an else 0); var fa: Color = w.get("farbe", Stil.GOLD); var hell := 1.0 if f.an else 0.55
	if an: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(r.size.x * 0.28, r.size.y * 0.22, r.size.x * 0.28, r.size.y * 0.22), false, Color(fa, 0.42 + 0.1 * sin(zeit * 3.5)))
	Stil.tafel(ci, r, Color(fa, 1.0 if an else 0.55), Color(0.07, 0.115, 0.145, 0.97) if an else Color(0.05, 0.08, 0.10, 0.94), 12.0); if an: ci.draw_polyline(_zu(Stil.achteck(r.grow(-4), 10)), Color(fa, 0.35), 1.5, true)
	var y := r.position.y + 16.0; var bg: float = w.get("bildgroesse", 118.0)
	if w.get("bild", "") != "": ci.draw_texture_rect(Effekt.weich(), Rect2(r.get_center().x - bg * 0.8, y + bg * 0.5 - bg * 0.8, bg * 1.6, bg * 1.6), false, Color(fa, 0.22 if not an else 0.4)); Stil.symbol(ci, w.bild, Vector2(r.get_center().x, y + bg * 0.5), bg * (1.06 if an else 1.0), Color(hell, hell, hell)); y += bg + 8.0
	var tg := 28; while tg > 18 and Stil.breite(w.titel, tg, "titel") > r.size.x - 28: tg -= 1
	Stil.zeile(ci, Vector2(r.get_center().x, y + 24), w.titel, tg, Color(fa.lerp(Color.WHITE, 0.25), hell), "titel", 0, 4); y += 40.0
	Stil.satz(ci, Rect2(r.position.x + 18, y, r.size.x - 36, 0), w.text, w.get("schrift", 18), Color(Stil.BEIN, hell), true); if w.get("fuss", "") != "": Stil.zeile(ci, Vector2(r.get_center().x, r.end.y - 16), w.fuss, 17, Color(Stil.MATT, hell), "kursiv", 0)
static func _zu(p: PackedVector2Array) -> PackedVector2Array: p.append(p[0]); return p
## Reihe gleich grosser Rechtecke, mittig um x = 640
static func reihe(n: int, i: int, b: float, h: float, y: float, luft := 26.0) -> Rect2: return Rect2(640.0 - (n * b + (n - 1) * luft) * 0.5 + i * (b + luft), y, b, h)
func warte(s: float) -> void:
	if tempo < 30.0: await get_tree().create_timer(s / tempo, false).timeout
	else: await get_tree().process_frame
