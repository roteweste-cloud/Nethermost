class_name Hedwigbild
extends RefCounted
## Alles auf der Buehne, was nur Hedwig hat: die Scheibe mit dem Soll, offene Karten an der Leine, Pfloecke und Schnuere zwischen den Markierten
## und das Lot, das nicht mehr weiss, wo unten ist. Gerechnet wird hier nichts, die Regeln stehen in regeln/mass.gd. a = das Kampfbild, das diese Teile zeichnet.
const BLAU := Color("7fb2ff")
const TINTE := Color("2f5fc4")
const ROT := Color("ff6f8a")
const ECKE := Vector2(34, 46)         # halb so gross ist ein Zettel an der Leine
var a: Kampfbild
var _puls := 0.0                      # das Soll hat sich eben geaendert
var _stimmt := 0.0                    # eben aufgegangen, laeuft von 1 nach 0
var _auf := {}                        # Gegner -> sein Pflock faehrt eben in den Boden
var _riss := 0.0                      # eben sind alle Schnuere gerissen
var _dreh := 0.0                      # so steht das Lot auf dem Knopf gerade
var _hilfe := {"key": [], "rest": -1, "landet": false, "kosten": -1, "direkt": {}, "kombi": {}}

func _init(bild: Kampfbild) -> void: a = bild; _dreh = _neigung(int(a.k.h.abweichung))
## Je Abweichung neigt sich das Lot ein Stueck: erst zur Seite, am Ende steht es nach oben
static func _neigung(n: int) -> float: return -PI * n / float(Mass.ABW_MAX)

# --- Ereignisse. Gibt zurueck, ob es eines von ihren war ---
func zeige(ev: Dictionary) -> bool:
	var fx := a._fx; var h := a.held; var n: int = ev.get("n", 0); var scheibe := mitte()
	match ev.art:
		"soll": _puls = 1.0; fx.zahl(scheibe - Vector2(-10, 74), Sprache.f("Soll %+d", n), BLAU if n > 0 else Color("ffb48a"), 28); await a.warte(0.12)
		"sicher": _puls = 1.0; fx.ring(scheibe, BLAU, 110, 0.4, 10); fx.zahl(scheibe - Vector2(-10, 74), "Die nächste sitzt", BLAU, 24); await a.warte(0.12)
		"landung":
			_stimmt = 1.0; var viele: int = a.b.h.landungen; fx.ring(scheibe, Color("fff0b8"), 170, 0.45, 16); fx.funken(scheibe, 22, 420, Color("ffe08a")); fx.ring(h.mitte(), BLAU, 300, 0.5, 22); fx.glanz(h.mitte(), Color(0.45, 0.68, 1.0), 260, 0.45); a._blitz_rand(TINTE, 0.55)
			fx.zahl(h.kopf() + Vector2(30, 34), "Stimmt genau", Color("fff0b8"), 34); a.wackle(3.0); if viele == 2: a.sage(h, Sprueche.GENAU.pick_random(), 0.2, "genau")
			Klang.spiele("landung", minf(1.0 + 0.06 * viele, 1.4)); await a.warte(0.24)
		"obenauf": fx.glanz(ort(0), Color("ffe6a0"), 90, 0.3); await a.warte(0.08)
		"festpunkt":
			var f := a._fig(ev.ziel); _auf[ev.ziel] = 1.0
			if f: var p := pflock(ev.ziel); fx.splitter(p, Color("8a93a0"), 6 + n * 2, 260, 16); fx.ring(p, ROT, 90, 0.35, 10); fx.zahl(p - Vector2(0, 70), "+%d" % n, ROT, 30, "zeichen/fest"); a.wackle(1.5 + n)
			await a.warte(0.10)
		"gezogene_punkte": _riss = 1.0; a.wackle(6.0); a._blitz_rand(ROT, 0.6); await a.warte(0.16)
		"irrt":
			_stimmt = 1.0; a._titel = "Der Berg irrt sich"; a._titel_zeit = 1.3; a._blitz_rand(Color("4a86ff"), 0.95); fx.ring(scheibe, BLAU, 240, 0.5, 16); fx.ring(h.mitte(), Color("fff0b8"), 280, 0.5, 14)
			for i in 5: fx.splitter(Vector2(200.0 + i * 220.0, 560.0), Color("5a6a86"), 5, 420, 30)
			a.wackle(12.0); a._wucht(2, h.mitte()); a.sage(h, Sprueche.IRRTUM[mini(int(a.b.h.abweichung), Sprueche.IRRTUM.size() - 1)], 1.35); await a.warte(0.45)
		"abweichung": h.leuchte(BLAU, 0.7); fx.zahl(h.kopf() + Vector2(-40, 40), "%+d" % n, BLAU, 34, "zeichen/abweichung"); await a.warte(0.16)
		_: return false
	return true

func bewege(d: float) -> void:
	_puls = maxf(_puls - d * 2.6, 0.0); _stimmt = maxf(_stimmt - d * 1.1, 0.0); _riss = maxf(_riss - d * 2.4, 0.0); _dreh = lerpf(_dreh, _neigung(int(a.b.h.abweichung)), 1.0 - exp(-3.0 * d))
	for i: int in _auf.keys(): _auf[i] -= d * 4.0; if _auf[i] <= 0.0: _auf.erase(i)

# --- Das Soll: eine Scheibe, die sich mit jeder gelegten Zahl fuellt ---
func mitte() -> Vector2: return Vector2(a.li + Kampfbild.LAMPE.x, 634.0)
## Zahl der Karte, um die es gerade geht: aufgenommen oder angesehen. -1 = keine
func _plan() -> int:
	if a.beschaeftigt or a.k.ausgang != "": return -1
	if a.modus == Kampfbild.ARM and a.armtat == "oben": return a.k.kosten(a.k.zieh[-1])
	var c: Kartenbild = a.hand.auf if a.modus == Kampfbild.ZIEL else a.hand.gewaehlt() if a.modus == Kampfbild.WAHL else null; if c == null or not c.spielbar: return -1
	return a.k.kosten(c.karte)
## Berechnet passende Folge-Karten ueber Mass.kombis()
static func delta_nach(k: Kampf, karte: Dictionary, ziel := -1) -> Dictionary: return Mass.delta_nach(k, karte, ziel)
static func kombis(k: Kampf, idx_hand: int, von_oben := false, ziel := -1) -> Dictionary: return Mass.kombis(k, idx_hand, von_oben, ziel)
func aktualisiere_hilfe() -> void:
	if a.beschaeftigt or a.k.ausgang != "" or not a.modus in [Kampfbild.WAHL, Kampfbild.ZIEL, Kampfbild.ARM]:
		if not _hilfe.key.is_empty(): _hilfe = {"key": [], "rest": -1, "landet": false, "kosten": -1, "direkt": {}, "kombi": {}}; for c in a.hand.karten: c.passts = 0
		return
	var von_oben: bool = a.modus == Kampfbild.ARM and a.armtat == "oben"
	var c_sel: Kartenbild = a.hand.auf if a.modus == Kampfbild.ZIEL else a.hand.gewaehlt() if a.modus == Kampfbild.WAHL else null
	var idx := -1 if von_oben or c_sel == null or not c_sel.spielbar else a.hand.karten.find(c_sel)
	if not von_oben and idx < 0:
		if not _hilfe.key.is_empty(): _hilfe = {"key": [], "rest": -1, "landet": false, "kosten": -1, "direkt": {}, "kombi": {}}; for c in a.hand.karten: c.passts = 0
		return
	var hand_key := a.k.hand.map(func(x: Dictionary) -> Array: return [x.nr, a.k.kosten(x)])
	var key := [idx, von_oben, a.ziel, int(a.k.h.licht), int(a.k.h.soll), int(a.k.h.sicher), a.k.schichten.get("feinmass", 0), a.k.zieh[-1].nr if not a.k.zieh.is_empty() else -1, hand_key]
	if key == _hilfe.key: return
	var res := kombis(a.k, idx, von_oben, a.ziel); res["key"] = key; _hilfe = res
	for c in a.hand.karten:
		var nr: int = c.karte.nr
		c.passts = 2 if _hilfe.direkt.has(nr) else 1 if _hilfe.kombi.has(nr) else 0
func male_soll(ci: CanvasItem) -> void:
	var p := mitte(); var h: Dictionary = a.b.h; var soll := maxi(int(h.soll), 1); var liegt := soll - int(h.licht); var hell: bool = a._hell > 0.0; var voll: bool = h.licht == 0 and hell; var z := a._zeit; var n := _plan(); var trifft := n > 0 and a.k.wuerde_landen(n); var r := 56.0
	ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(120, 116), Vector2(240, 240)), false, Color(0.02, 0.03, 0.06, 0.88))
	var schein: Color = Color("ffe08a") if voll or trifft else BLAU; ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(104, 104), Vector2(208, 208)), false, Color(schein, (0.30 if voll or trifft else 0.16) + 0.4 * _stimmt + 0.2 * _puls + 0.04 * sin(z * 2.4)))
	ci.draw_circle(p, r + 5.0, Color(0.03, 0.05, 0.10, 0.96), true, -1.0, true); ci.draw_arc(p, r + 5.0, 0, TAU, 56, Color("c9a04a"), 3.5, true); ci.draw_circle(p, r - 13.0, Color(0.07, 0.11, 0.21, 1.0), true, -1.0, true)
	# Je Mass ein Feld, oben faengt es an. Was die Karte in der Hand legen wuerde, blinkt schon
	var je := TAU / soll; var luecke := minf(je * 0.16, 0.05)
	for i in soll:
		var w := -PI * 0.5 + i * je; var kommt := n > 0 and i >= liegt and i < liegt + n; var f: Color = Color("ffe08a") if voll else Color("6aa2ff") if i < liegt else (Color("ffe08a") if trifft else Color("cfe0ff")) if kommt else Color(0.20, 0.27, 0.40)
		if kommt: f.a = 0.65 + 0.3 * sin(z * 7.0)
		ci.draw_arc(p, r - 5.0, w + luecke, w + je - luecke, maxi(3, 48 / soll), f, 11.0, true)
	var zahl: String = "✓" if voll else str(int(h.licht)); var gr := roundi(42.0 + 10.0 * _puls + 12.0 * _stimmt); Stil.zeile(ci, p + Vector2(0, 11), zahl, gr, Color("fff0b8") if voll else Color("e8f0ff"), "zahl", 0, 8)
	Stil.zeile(ci, p + Vector2(0, 29), "aufgegangen" if voll and soll > 0 else Sprache.f("von %d", soll), 13 if voll else 16, Color("ffe08a") if voll else Color("a9c2ec"), "fett", 0, 4)
	if h.sicher > 0: Stil.symbol(ci, "zeichen/mass", p + Vector2(46, -44), 30.0 + 2.0 * sin(z * 4.0)); if h.sicher > 1: Stil.zeile(ci, p + Vector2(58, -32), "×%d" % h.sicher, 16, Color.WHITE, "zahl", 0, 5)
	var zeig_rest: bool = hell and a.k.ausgang == "" and _hilfe.rest >= 0
	if zeig_rest:
		var rt := Sprache.t("→ Punktlandung!") if _hilfe.landet and _hilfe.rest == 0 else Sprache.f("→ noch %d", _hilfe.rest)
		var rf := Color("ffe08a") if _hilfe.landet or not _hilfe.direkt.is_empty() else Color("a8d4ff") if not _hilfe.kombi.is_empty() else Color("b4c6e0")
		var rw := Stil.breite(rt, 18, "fett") + 20.0; var rr := Rect2(p.x - rw * 0.5, p.y - 86.0, rw, 24.0)
		ci.draw_colored_polygon(Stil.achteck(rr, 6), Color(0.03, 0.05, 0.10, 0.92)); ci.draw_polyline(Schirm._zu(Stil.achteck(rr, 6)), Color(rf, 0.7), 1.5, true)
		Stil.zeile(ci, Vector2(p.x, p.y - 68.0), rt, 18, rf, "fett", 0, 4)
	if hell and a.k.ausgang == "": Stil.zeile(ci, p + Vector2(0, -98 if zeig_rest else -70), Sprache.f("danach %d", a.b.dann), 17, Color("a9c2ec"), "fett", 0, 5)

# --- Offene Karten: Zettel an einer Leine ueber ihr, links haengt, was als Naechstes kommt ---
func ort(i: int) -> Vector2: var n := maxi(a.b.get("obere", []).size(), 1); var je := minf(42.0, 330.0 / n); return Vector2(a.li + 100.0 + i * je, a.ob + 92.0 + 5.0 * sin(PI * (i + 0.5) / n))
func unter(p: Vector2) -> int:
	var l: Array = a.b.get("obere", []); for i in l.size(): if Rect2(ort(i) - Vector2(19, 22), Vector2(38, 56)).has_point(p): return i
	return -1
func male_leine(ci: CanvasItem) -> void:
	var l: Array = a.b.get("obere", []); if l.is_empty() or a._hell <= 0.0: return
	var z := a._zeit; var seil := PackedVector2Array([Vector2(a.li + 66.0, a.ob + 68.0)]); for i in l.size(): seil.append(ort(i) - Vector2(0, 22));
	seil.append(ort(l.size() - 1) + Vector2(38, -28)); ci.draw_polyline(seil, Color(0.03, 0.04, 0.07, 0.8), 5.0, true); ci.draw_polyline(seil, Color("e8d9a8"), 2.0, true)
	var oben: bool = a.k.kann_oben() and not a.beschaeftigt; var hier: int = a.schau[1] if a.schau.size() > 1 and a.schau[0] == "offen" else -1
	for i in range(l.size() - 1, -1, -1):
		var k: Dictionary = l[i]; var p := ort(i); var d := sin(z * 1.4 + i * 1.7) * 0.045; var m := 1.28 if hier == i or (i == 0 and a.modus == Kampfbild.ARM and a.armtat == "oben") else 1.0; var s := Blatt.kosten(k, "hedwig"); var f := Kartenbild.farbe(k) if not Blatt.hindernis(k.id) else Color("7a7480")
		if i == 0 and oben:
			var lf := Color(1.0, 0.85, 0.4, 0.85 + 0.15 * sin(z * 6.0)) if _hilfe.direkt.has(-1) else Color(0.5, 0.72, 1.0, 0.65) if _hilfe.kombi.has(-1) else Color(1.0, 0.85, 0.4, 0.55 + 0.2 * sin(z * 4.0))
			ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(46, 44), Vector2(92, 104)), false, lf)
		ci.draw_set_transform(p - Vector2(0, 22), d, Vector2(m, m)); var r := Rect2(-ECKE.x * 0.5, 0, ECKE.x, ECKE.y); ci.draw_rect(r.grow(3.0), Color(0.03, 0.04, 0.07, 0.85)); ci.draw_rect(r.grow(1.5), Color("f0e6cc"))
		var t := Stil.bild("karte/" + k.id); var g := t.get_size(); var w := g.y * ECKE.x / (ECKE.y - 14.0); ci.draw_texture_rect_region(t, Rect2(r.position, Vector2(ECKE.x, ECKE.y - 14.0)), Rect2((g.x - w) * 0.5, 0, w, g.y)); ci.draw_rect(Rect2(r.position.x, r.end.y - 14.0, ECKE.x, 14.0), f.darkened(0.45))
		Stil.zeile(ci, Vector2(0, r.end.y - 1.5), str(s) if s >= 0 else "–", 16, Color.WHITE, "zahl", 0, 4); ci.draw_circle(Vector2(0, 0), 3.0, ROT); ci.draw_set_transform(Vector2.ZERO)
	if oben and a.modus in [Kampfbild.WAHL, Kampfbild.SCHAU]: a._zeichen(ci, ort(0) + Vector2(-26, 14), "zieh")

# --- Festpunkte: ein Pflock je Gegner, von Pflock zu Pflock laeuft die Schnur ---
func pflock(i: int) -> Vector2: var f := a._fig(i); return Vector2(f.boden().x - f.breit * 0.34, 560.0) if f else Vector2(900, 560)
func male_pfloecke(ci: CanvasItem) -> void:
	var l: Array[int] = []; for i in a.lebend(): if a.b.gegner[i].fest > 0 and a._fig(i) != null: l.append(i)
	if l.is_empty(): return
	var z := a._zeit; var t := Stil.bild("ding/pflock")
	for q in l.size() - 1:
		var von := pflock(l[q]) - Vector2(0, 74); var zu := pflock(l[q + 1]) - Vector2(0, 74); var s := PackedVector2Array(); for i in 17: var x := i / 16.0; s.append(von.lerp(zu, x) + Vector2(0, sin(x * PI) * (16.0 + 2.0 * sin(z * 2.0 + q))))
		var glut := 0.35 + 0.12 * sin(z * 3.0 + q) + 0.08 * mini(int(a.b.gegner[l[q]].fest), 5); ci.draw_polyline(s, Color(1.0, 0.25, 0.35, glut * 0.4), 9.0, true); ci.draw_polyline(s, Color("ff8a9c"), 2.2, true)
	for i in l:
		var p := pflock(i); var n: int = a.b.gegner[i].fest; var auf: float = _auf.get(i, 0.0); var hoch := 82.0 * (1.0 + 0.25 * sin(auf * PI)); var b := hoch * t.get_width() / t.get_height()
		ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(52, 118), Vector2(104, 100)), false, Color(1.0, 0.3, 0.4, 0.16 + 0.07 * n)); ci.draw_texture_rect(t, Rect2(p.x - b * 0.5, p.y - hoch - 20.0 * auf, b, hoch), false, a._nacht(Color.WHITE))
		var c := p - Vector2(0, hoch + 13.0); ci.draw_circle(c, 12.5, Color(0.10, 0.03, 0.05, 0.94), true, -1.0, true); ci.draw_arc(c, 12.5, 0, TAU, 24, ROT, 2.0, true); Stil.zeile(ci, c + Vector2(0, 7), str(n), 21, Color("ffe3e8"), "zahl", 0)

# --- Knopf fuer "Der Berg irrt sich": das Lot, darunter fuenf Marken ---
func male_knopf(ci: CanvasItem) -> void:
	var p := a._armort(); var n: int = a.b.h.abweichung; var an: bool = a.modus == Kampfbild.ARM and a.armtat == "irrt"; var bereit: bool = a._hell > 0.0 and (a.k.kann_irren() if not a.beschaeftigt else a.b.h.irrt_weg == 0 and n < Mass.ABW_MAX); var hier := a.schau == ["arm"]; var z := a._zeit
	ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(76, 70), Vector2(152, 146)), false, Color(0.02, 0.03, 0.05, 0.85))
	if bereit: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(70, 64), Vector2(140, 128)), false, Color(0.3, 0.55, 1.0, (0.85 if an else 0.55 if hier else 0.30) + 0.08 * sin(z * (7.0 if an else 2.2))))
	var m := 88.0 if hier or an else 78.0; ci.draw_set_transform(p - Vector2(0, 6), _dreh + sin(z * (5.0 if an else 1.5)) * (0.22 if an else 0.07)); Stil.symbol(ci, "ding/lot", Vector2.ZERO, m, Color.WHITE if bereit or an else Color(0.42, 0.45, 0.52, 0.9)); ci.draw_set_transform(Vector2.ZERO)
	for i in Mass.ABW_MAX: var q := p + Vector2((i - 2) * 14.0, 42.0 - absf(i - 2) * 1.5); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(6, 6), Vector2(12, 12)), 3.5), Color(0.03, 0.05, 0.07, 0.95)); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(4.4, 4.4), Vector2(8.8, 8.8)), 2.6), BLAU if i < n else Color(0.15, 0.19, 0.28))
	if an: Stil.zeile(ci, p + Vector2(0, -50), "irrt sich", 17, Color("cfe0ff"), "fett", 0, 5)
	elif bereit: a._zeichen(ci, p + Vector2(42, -34), "arm")

## Was gleich geschieht, gross ueber der Hand
func male_ansage(ci: CanvasItem) -> void:
	if a.armtat == "oben":
		var c: Dictionary = a.k.zieh[-1]; if a._oben_einzeln(): a._bogen_zum_ziel(ci, ort(0) + Vector2(0, 26), Kartenbild.farbe(c))
		Stil.zeile(ci, Vector2(640, 76), Sprache.f("%s vom Ziehstapel", Blatt.name(c)), 27, Color("ffe6a0"), "titel", 0, 8); return
	Stil.zeile(ci, Vector2(640, 76), Sprache.f("Das Soll war eben immer schon %d. %s wirkt noch einmal.", [int(a.b.h.soll) - int(a.b.h.licht), Blatt.name(a.k.letzte)]), 27, Color("cfe0ff"), "titel", 0, 8)

# --- Auf der Karte: ihre Zahl statt der Lampen. Gold, wenn sie genau aufgeht ---
static func eigen(k: Dictionary) -> bool: return Stil.wer == "hedwig" or Hedwig.KARTEN.has(k.id)
static func male_zahl(c: Kartenbild, n: int) -> void:
	var m := c.masse; var p := (Vector2(8, 8) - Kartenbild.G * 0.5) * m; var alles: bool = Blatt.daten(c.karte.id).has("alles"); if n < 0 and not alles: return
	var gold := c.landet or c.passts == 2; var blau := not gold and c.passts == 1; var rand := Color("ffe08a") if gold else Color("8fd0ff") if blau else Color("c9a04a"); var grund := Color("8a5a12") if gold else Color("2454b8") if blau else Color("1b3f8f") if n > 0 or alles else Color("2a3038")
	if not c.spielbar and Stil.wer == "hedwig": rand = rand.darkened(0.45); grund = Color("20242c")
	if gold: c.draw_circle(p, 25.0 * m, Color(1.0, 0.85, 0.4, 0.35)); c.draw_circle(p, 21.0 * m, Color(1.0, 0.85, 0.4, 0.4))
	elif blau: c.draw_circle(p, 23.0 * m, Color(0.5, 0.76, 1.0, 0.28))
	c.draw_circle(p, 18.5 * m, Color(0.02, 0.03, 0.06, 0.95), true, -1.0, true); c.draw_circle(p, 16.5 * m, rand, true, -1.0, true); c.draw_circle(p, 13.8 * m, grund, true, -1.0, true)
	Stil.zeile(c, p + Vector2(0, (8.4 if not alles else 5.0) * m), "Rest" if alles else str(n), roundi((25 if not alles else 13) * m), Color.WHITE if c.spielbar else Color(0.68, 0.72, 0.78), "zahl" if not alles else "fett", 0, roundi(4 * m))

# --- Erklaerungen ---
func knopftafel() -> Array:
	var n: int = a.b.h.abweichung; var wie := "Fünf Abweichungen. Mehr Irrtum verträgt der Berg nicht." if n >= Mass.ABW_MAX else "In diesem Kampf hat er sich schon geirrt." if a.b.h.irrt_weg > 0 else "Einmal je Kampf ist das Soll genau das, was schon daliegt. Die letzte Karte wirkt noch einmal, als wäre sie aufgegangen."
	return ["Der Berg irrt sich", wie + Sprache.f(" Abweichung: %d von %d.", [n, Mass.ABW_MAX]) + (Sprache.f(" Das Soll schwankt um %d mehr, dafür macht jede Punktlandung %d Schaden an alle.", [n, n * Mass.ABW_SCHADEN]) if n > 0 else Sprache.f(" Je Abweichung schwankt das Soll um 1 mehr, dafür macht jede Punktlandung %d Schaden an alle.", Mass.ABW_SCHADEN)), BLAU, "ding/lot"]
func solltafel() -> Array: return [Sprache.f("Soll %d", a.b.h.soll), Sprache.f("Es fehlen %d. Geht die Summe genau auf, wirkt die letzte Karte zweimal. Das nächste Soll ist %d.", [a.b.h.licht, a.b.dann]) if a.b.h.licht > 0 else Sprache.f("Genau aufgegangen. Das nächste Soll ist %d.", a.b.dann), BLAU, "zeichen/mass"]
func offentafel(i: int) -> Array:
	var l: Array = a.b.get("obere", []); if i >= l.size(): return ["", "", BLAU, ""]
	return [Blatt.name(l[i]) + (" (%d)" % maxi(Blatt.kosten(l[i], "hedwig"), 0) if not Blatt.hindernis(l[i].id) else ""), Blatt.text(l[i]) + (Sprache.t(" Ziehst du als Nächstes.") if i == 0 else Sprache.f(" Kommt als %d. Karte.", (i + 1))) + (Sprache.t(" Klick, und du spielst sie von hier.") if i == 0 and Eingabe.maus and a.k.kann_oben() else ""), Kartenbild.farbe(l[i]), "zeichen/peilung"]
func lehre() -> Array:
	var ja := "Klick" if Eingabe.maus else Eingabe.name_von("ja"); var leer := not a.hand.karten.any(func(c: Kartenbild) -> bool: return c.spielbar); var b := a.b
	if leer and b.zug <= 2: return [Sprache.t("Mehr passt nicht hinein") if b.h.licht > 0 else Sprache.t("Genau aufgegangen"), Sprache.t("Beende den Zug") + (Sprache.t(" mit dem Knopf unten rechts.") if Eingabe.maus else Sprache.f(": %s.", (Sprache.f("%s halten", Eingabe.name_von("ende")) if Eingabe.pad else Eingabe.name_von("ende")))) + Sprache.t(" Dann kommt ein neues Soll. Welches, steht jetzt schon über der Scheibe."), a._knopffeld().get_center(), 104.0]
	if b.zug <= 1 and a._gelernt == 0: return ["Dein Soll", Sprache.f("Jede Karte trägt eine Zahl. Du kannst spielen, bis dein Soll voll ist. Die Scheibe zeigt, was noch hineinpasst. Nimm eine Karte auf: %s.", ja), mitte(), 74.0]
	if b.zug <= 1: return ["Punktlandung", "Geht die Summe genau auf, wirkt die letzte Karte zweimal. Trägt eine Karte ihre Zahl in Gold, ginge es mit ihr jetzt auf.", mitte(), 74.0]
	if b.zug == 2: return ["Die letzte zählt", Sprache.f("Rechne von hinten: Heb dir für den Schluss auf, was zweimal wirken soll. Und eine Karte darfst du am Zugende behalten: %s.", ("Rechtsklick" if Eingabe.maus else Eingabe.name_von("behalten"))), Vector2(640, 716), 0.0]
	if b.zug == 3 and b.h.irrt_weg == 0: return ["Der Berg irrt sich", Sprache.f("Geht es nicht auf? Einmal je Kampf erklärst du einfach das zum Soll, was schon daliegt. Danach schwankt es für den ganzen Abstieg ein wenig stärker. %s.", ("Klick auf das Lot" if Eingabe.maus else Sprache.f("Lot nehmen: %s", Eingabe.name_von("arm")))), a._armort(), 52.0]
	if b.zug in [3, 4]: return [Sprache.t("Sieh dich um"), (Sprache.t("Zeig auf Gegner, Relikte oder Hedwig") if Eingabe.maus else Sprache.t("Drück nach oben und wähle Gegner, Relikte oder Hedwig")) + Sprache.t(". Alles hier erklärt sich selbst, wenn du es ansiehst."), a.held.mitte(), 0.0]
	return []
