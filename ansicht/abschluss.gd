class_name Abschlussbild
extends Schirm
## Ende eines Abstiegs: was war, was bleibt, was neu ist
var _neu := {}
var _l: Lauf
var _zeilen: Array = []
var _roll := 0.0
static func neu(st_: Stand, l: Lauf, neu_: Dictionary) -> Abschlussbild: var a := Abschlussbild.new(); a.st = st_; a._l = l; a._neu = neu_; return a
func _ready() -> void:
	grund("ort/wende" if _l.ausgang == "aufgefahren" else "ort/" + _l.zone, 0.45 if _l.ausgang == "aufgefahren" else 0.72)
	for f: String in _neu.faehrten: _zeilen.append(["weg/faehrten", "Fährte: " + Faehrten.D[f].name, Brettbild.lohn(f), Stil.GOLD])
	for r: String in _neu.reif: var s := Patina.stufe(st.fort.reife[r]); _zeilen.append(["relikt/" + r, "%s ist jetzt %s" % [Relikte.D[r].name, Patina.STUFENNAME[s]], "Wähle in der Sammlung eine Eigenheit." if s == 2 else Patina.EINS[r].text if s == 1 else "Die Eigenheit wirkt doppelt.", Color("ffbe7a")])
	for k: String in _neu.gepraegt: _zeilen.append(["ding/kosten", "„%s“ ist %s" % [Blatt.D[k].name, Fortschritt.PRAEGNAME[st.fort.praegstufe(k)].to_lower()], "Die Prägung wirkt schon." if k in st.fort.aktiv else "Setze die Prägung in der Sammlung ein.", Color("9fd6e0")])
	for s: String in _neu.seiten: _zeilen.append(["weg/buch", "Neue Seite: " + Schichtbuch.D[s].titel, "Sie liegt im Schichtbuch.", Color("e6d2a4")])
	super(); Klang.spiele("fund" if _l.ausgang == "aufgefahren" else "fall")
func _baue() -> void:
	feld("weiter", Rect2(530, 712, 220, 62), ende.bind("kaue")); feld("noch", Rect2(774, 712, 260, 62), ende.bind("abstieg"))
	feld("saat", Rect2(246, 712, 260, 62), func() -> void: DisplayServer.clipboard_set(str(_l.saat)); _kopiert = true)
var _kopiert := false
func _hinweise() -> Array: return [["ja", "Weiter"]]
func _richtung(v: Vector2) -> void:
	if v.x != 0.0: super(v); return
	_roll = clampf(_roll + v.y * 76.0, 0.0, _bis())
func _bis() -> float: return maxf(_zeilen.size() * 76.0 - 400.0, 0.0)
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _roll = clampf(_roll + (76.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -76.0), 0.0, _bis()); return
	super(e)
func _male(ci: CanvasItem) -> void:
	var auf := _l.ausgang == "aufgefahren"; Stil.zeile(ci, Vector2(640, 104), "Tageslicht" if auf else "Deine Marke bleibt unten", 72, Stil.GOLD if auf else Color("b9c6d6"), "titel", 0, 13)
	Stil.zeile(ci, Vector2(640, 142), ("Du fährst auf, mit allem Erz in den Taschen." if auf else "Gefallen auf Sohle %d%s. Drei Fünftel deines Erzes kommen trotzdem oben an." % [_l.sohle, "" if _l.letzter == "" else ", " + Gegner.D[_l.letzter].name]), 21, Stil.BEIN, "kursiv", 0, 6)
	var l := [["Sohle", str(_l.sohle)], ["Kämpfe", str(_l.kaempfe)], ["Relikte", str(_l.relikte.size())], ["Karten im Deck", str(_l.deck.size())]] + ([["Tiefendruck", str(_l.druck())]] if _l.druck() > 0 else []); var links := 200.0 if not _zeilen.is_empty() else 480.0; Stil.tafel(ci, Rect2(links, 186, 320, 330 + (l.size() - 4) * 40)); var y := 226.0
	for q: Array in l: Stil.zeile(ci, Vector2(links + 24, y), q[0], 22, Stil.BEIN); Stil.zeile(ci, Vector2(links + 296, y), q[1], 25, Stil.BEIN, "zahl", 1); y += 40.0
	ci.draw_line(Vector2(links + 24, y - 16), Vector2(links + 296, y - 16), Color(Stil.GOLD, 0.5), 1.5); var t := clampf(zeit * 1.2 - 0.3, 0.0, 1.0); Stil.symbol(ci, "weg/erz", Vector2(links + 56, y + 40), 74); Stil.zeile(ci, Vector2(links + 100, y + 54), "+%d Erz" % roundi(_neu.erz * t), 42, Color("ffd98a"), "zahl", -1, 6); Stil.zeile(ci, Vector2(links + 24, y + 108), "Jetzt hast du %d." % st.fort.erz, 20, Stil.MATT)
	var i := 0
	for q: Array in _zeilen:
		var r := Rect2(560, 186 + i * 76.0 - _roll, 520, 68); i += 1; if r.position.y < 150 or r.end.y > 690: continue
		var a := clampf(zeit * 3.0 - i * 0.35, 0.0, 1.0); if a <= 0.0: continue
		r.position.x += (1.0 - a) * 60.0; Stil.tafel(ci, r, Color(q[3], 0.8 * a), Color(0.05, 0.08, 0.10, 0.94 * a)); Stil.symbol(ci, q[0], r.position + Vector2(36, 34), 50, Color(1, 1, 1, a)); Stil.zeile(ci, r.position + Vector2(72, 29), q[1], 23 if Stil.breite(q[1], 23, "titel") < 436 else 18, Color(q[3], a), "titel"); var gr := 17; while gr > 13 and Stil.breite(q[2], gr) > 436: gr -= 1
		Stil.zeile(ci, r.position + Vector2(72, 53), q[2], gr, Color(Stil.BEIN, a))
	if _bis() > 0.0: Stil.zeile(ci, Vector2(820, 706), "↓ mehr" if _roll < _bis() else "↑", 16, Stil.MATT, "text", 0, 4)
	knopf(ci, felder[0], "Zur Kaue"); knopf(ci, felder[1], "Noch ein Abstieg", 22); knopf(ci, felder[2], "Saat kopiert" if _kopiert else "Saat kopieren", 22)
