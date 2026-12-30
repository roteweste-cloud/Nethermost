class_name Erklaerung
## Was die Begriffe auf einer Karte bedeuten, neben der angewaehlten Karte. Eine Stelle fuer alle Bildschirme, abschaltbar im Menue (Stand.OPTIONEN.erklaeren).
## Warnungen, die gerade zaehlen (Ungueltig, Geht genau auf ...), gehoeren nicht hierher: Die zeigt der Kampf immer.
const WARTE := 160                    # ms, bis die Tafeln kommen. Wer nur drueberwischt, sieht kein Geflacker
static var an := true
static var _wer := ""
static var _ab := 0
## Tafeln fuer Kampfbild.tafeln, leer = nichts zu erklaeren oder abgeschaltet
static func begriffe(k: Dictionary, immer := false) -> Array:
	if not an and not immer: return []
	return Stil.stichworte(k).map(func(s: String) -> Array: return [Stil.wort(s)[0], Stil.wort(s)[1], Stil.wortfarbe(Stil.wort(s)[0], Stil.BEIN), ""])
static func hoehe(l: Array, w: float) -> float:
	var h := 0.0; for q: Array in l: h += 19.0 + (21.0 if q[0] != "" else 0.0) + Stil.satzhoehe(q[1], 16, w - 22.0)
	return h
## Wo die Tafeln stehen: rechts von der Karte, sonst links, immer ganz im Bild und nie auf der Karte. bild = sichtbarer Ausschnitt
static func platz(l: Array, mitte: Vector2, mass: float, bild: Rect2, w: float) -> Vector2:
	var hb := Kartenbild.G.x * 0.5 * mass + 12.0; var x := mitte.x + hb; if x + w > bild.end.x: x = mitte.x - hb - w
	return Vector2(x, clampf(mitte.y - Kartenbild.G.y * 0.5 * mass, bild.position.y, maxf(bild.end.y - hoehe(l, w), bild.position.y)))
## karte liegt mit dieser Mitte und Groesse auf ci. rechts = weiter nach rechts darf nichts stehen, oben = Platz fuer die Kopfzeile
static func neben(ci: CanvasItem, karte: Dictionary, mitte: Vector2, mass: float, rechts := INF, oben := 60.0) -> void:
	var wer := "%s|%s" % [karte.id, karte.get("nr", 0)]; if wer != _wer: _wer = wer; _ab = Time.get_ticks_msec() + WARTE
	if Time.get_ticks_msec() < _ab: return
	var l := begriffe(karte); if l.is_empty(): return
	var um := ci.get_global_transform_with_canvas().affine_inverse(); var o := um * Vector2.ZERO; var e := um * ci.get_viewport_rect().size; var bild := Rect2(o + Vector2(6, oben), Vector2(minf(e.x - 6.0, rechts) - o.x - 6.0, e.y - o.y - oben - 8.0)); var w := 226.0
	while l.size() > 1 and hoehe(l, w) > bild.size.y: l.pop_back()
	Kampfbild.tafeln(ci, platz(l, mitte, mass, bild, w), w, l)
