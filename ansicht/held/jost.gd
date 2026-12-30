class_name Jostbild
extends RefCounted
## Alles auf der Buehne, was nur Jost hat: Meiler, Rauch, heisse Karten und das Eisen, mit dem er eine Karte ins Feuer gibt.
## Gerechnet wird hier nichts, die Regeln stehen in regeln/glut.gd. a = das Kampfbild, das diese Teile zeichnet.
const GLUTFARBE := [Color("ffb43c"), Color("ffb43c"), Color("ff8a2c"), Color("fff0b8")]      # je Stufe
const MOOS := Color("a9b45a")
const QUALM := Color("b6bfdc")
var a: Kampfbild
var _auf := {}                        # Platz -> springt eben auf, laeuft von 1 nach 0
var _dicht := 0.0                     # so viel Rauch zeigt die Buehne gerade
var _fahnen: Array[Dictionary] = []

func _init(bild: Kampfbild) -> void:
	a = bild; for i in 16: _fahnen.append({"x": randf(), "y": randf(), "v": randf_range(0.012, 0.035), "g": randf_range(130.0, 230.0), "z": randf() * 9.0})

# --- Plaetze ---
func platzzahl() -> int: return Glut.MEILER_MAX + int(a.k.m("meiler_mehr")) + int(a.b.schichten.get("breiter_grund", 0))
func ort(i: int) -> Vector2: var n := maxi(platzzahl(), a.b.meiler.size()); var je := minf(74.0, 226.0 / maxf(n - 1, 1)); return Vector2(446.0 + i * je, 588.0 - (i % 2) * 14.0)
func feld(i: int) -> Rect2: return Rect2(ort(i) - Vector2(37, 118), Vector2(74, 122))
func unter(p: Vector2) -> int:
	for i in platzzahl(): if feld(i).has_point(p): return i
	return -1

# --- Ereignisse. Gibt zurueck, ob es eines von seinen war ---
func zeige(ev: Dictionary) -> bool:
	var fx := a._fx; var h := a.held; var hand := a.hand; var n: int = ev.get("n", 0)
	match ev.art:
		"angefacht", "abgekuehlt":
			hand.gleiche_ab(a.b.hand, hand.stapel); a._faerbe_hand(); var p := hand.platz(ev.platz) - Vector2(0, 70); var s := Glut.stufe(ev.karte)
			if ev.art == "abgekuehlt": fx.wolke(p, 5, Color("bfe6ee"), 30, 60, 40); fx.zahl(p, "kalt", Color("bfe6ee"), 24)
			else: fx.glanz(p, GLUTFARBE[s], 130, 0.35); fx.funken(p, 3 + s * 3, 240, GLUTFARBE[s]); if s == Glut.WEISS: fx.zahl(p, "weißglühend", GLUTFARBE[3], 24)
			await a.warte(0.06)
		"verbrannt":
			for c in hand.karten:
				if c.karte.nr == ev.karte.nr: fx.funken(c.position - Vector2(0, 60), 18, 420); fx.wolke(c.position - Vector2(0, 80), 7, Color("5a5468"), 40, 70, 70); break
			fx.glanz(Vector2(640, 660), Color(1.0, 0.5, 0.15), 260, 0.35); hand.gleiche_ab(a.b.hand, hand.stapel, "staub"); fx.zahl(Vector2(640, 566), Sprache.f("%s verbrennt", Blatt.name(ev.karte)), Color("ffb48a"), 25, "zeichen/glut"); await a.warte(0.16)
		"rauch":
			fx.wolke(h.mitte() + Vector2(60, 60), 5 + mini(n, 8), QUALM, 120, 80, 40); fx.zahl(h.kopf() + Vector2(40, 60), "+%d" % n, QUALM, 32, "zeichen/rauch"); if a.k.blind(): a.sage(h, Sprueche.QUALM[0], 0.2, "qualm")
			await a.warte(0.10)
		"rauch_weg":
			for i in a.lebend(): var f := a._fig(i); if f: fx.wolke(f.mitte(), 6 + mini(n, 10), QUALM, 80, 90, 50)
			fx.ring(h.mitte() + Vector2(60, 0), QUALM, 420, 0.5, 22); a.wackle(3.0 + minf(n, 12.0) * 0.5); await a.warte(0.14)
		"rauch_zieht": await a.warte(0.03)
		"eingelegt": _auf[ev.platz] = 1.0; var p := ort(ev.platz); hand.gleiche_ab(a.b.hand, hand.stapel, ""); fx.wolke(p, 6, Color("6a7a3c"), 40, 46); fx.splitter(p - Vector2(0, 30), Color("5b4630"), 7, 220, 12); a.wackle(2.0); await a.warte(0.12)
		"meiler_fertig":
			var p := ort(ev.platz) - Vector2(0, 50); fx.glanz(p, Color(1.0, 0.6, 0.2), 220, 0.4); fx.funken(p, 24, 560); fx.splitter(p, Color("4e5a2c"), 9, 320, 24); a.wackle(3.0); hand.gleiche_ab(a.b.hand, p); a._faerbe_hand(); await a.warte(0.14)
		"meiler_leer":
			for i in platzzahl(): fx.splitter(ort(i) - Vector2(0, 30), Color("4e5a2c"), 6, 300, 24); fx.funken(ort(i) - Vector2(0, 40), 6, 380)
			a.wackle(5.0); await a.warte(0.12)
		"geopfert":
			a._blitz_rand(Color("ff7a1c"), 0.9); fx.ring(Vector2(640, 215), Color("ffb03c"), 360, 0.5, 30); fx.funken(Vector2(640, 215), 46, 820); fx.wolke(Vector2(640, 215), 12, Color("4a4458"), 80, 100, 80); fx.zahl(Vector2(640, 150), Sprache.f("%s ist für immer weg", Blatt.name(ev.karte)), Color("ffd9a0"), 28, "ding/schuerhaken"); a.wackle(9.0); a._wucht(2, Vector2(640, 215)); a.sage(h, (Sprueche.FEUER_VOLL if a.b.h.brand >= Glut.BRAND_MAX else Sprueche.FEUER).pick_random(), 0.5); await a.warte(0.4 + a._halt)
		"brandmal": h.leuchte(Color("ff8a3c"), 0.7); fx.zahl(h.kopf() + Vector2(-40, 40), "%+d" % n, Color("ffb48a"), 34, "zeichen/brandmal"); await a.warte(0.14)
		"zu_asche":
			var f := a._fig(ev.get("ziel", -1)); if f: fx.wolke(f.mitte(), 14, Color("8a8298"), 90, 110, 60)
			await a.warte(0.14)
		"asche_zurueck": fx.wolke(hand.stapel, 7, Color("a8a0b4"), 30, 50, 30); fx.zahl(hand.stapel + Vector2(30, -60), Sprache.f("+%d aus der Asche", n), Color("d8d0e0"), 24); await a.warte(0.18)
		_: return false
	return true

func bewege(d: float) -> void:
	for i: int in _auf.keys(): _auf[i] -= d * 3.5; if _auf[i] <= 0.0: _auf.erase(i)
	_dicht = lerpf(_dicht, minf(float(a.b.h.rauch), 14.0), 1.0 - exp(-3.0 * d))
	for f in _fahnen: f.x = fposmod(f.x + f.v * d, 1.0)

# --- Zeichnen ---
## Der Meiler: je Platz ein Huegel, darueber die eingelegte Karte und wie viele Zuege sie noch braucht
func male_meiler(ci: CanvasItem) -> void:
	var l: Array = a.b.meiler; var z := a._zeit; var hier: int = a.schau[1] if a.schau.size() > 1 and a.schau[0] == "meiler" else -1
	for i in maxi(platzzahl(), l.size()):
		var p := ort(i); var voll := i < l.size(); var auf: float = _auf.get(i, 0.0); var g := 82.0 * (1.0 + 0.16 * sin(auf * PI)); ci.draw_texture_rect(Figur.schattenbild(), Rect2(p.x - 46, p.y - 10, 92, 22), false, Color(1, 1, 1, 0.8))
		var t := Stil.bild("ding/meiler" if voll else "ding/meiler_leer"); var hoch := g * t.get_height() / t.get_width()
		if voll: ci.draw_texture_rect(Effekt.weich(), Rect2(p.x - 74, p.y - 96, 148, 130), false, Color(1.0, 0.5, 0.16, (0.55 if int(l[i].zuege) <= 1 else 0.3) + 0.08 * sin(z * 3.0 + i)))
		ci.draw_texture_rect(t, Rect2(p.x - g * 0.5, p.y - hoch + 6.0, g, hoch), false, a._nacht(Color.WHITE) if voll else Color(a._nacht(Color.WHITE), 0.62))
		if not voll: continue
		var k: Dictionary = l[i].karte; var c := p - Vector2(0, hoch + 20.0); medaillon(ci, k.id, c, 21.0 if hier != i else 25.0); var n := int(l[i].zuege); var q := c + Vector2(18, 15); ci.draw_circle(q, 11.5, Color(0.04, 0.05, 0.05, 0.94)); Stil.zeile(ci, q + Vector2(0, 6.5), str(n), 19, Color("ffe08a") if n <= 1 else Stil.BEIN, "zahl", 0)
		if k.has("doppelt"): Stil.zeile(ci, c + Vector2(-20, -12), "×2", 18, Color("ffe08a"), "zahl", 0, 5)
static func medaillon(ci: CanvasItem, id: String, c: Vector2, r: float) -> void:
	var t := Stil.bild("karte/" + id); var g := t.get_size(); var kreis := PackedVector2Array(); var uv := PackedVector2Array(); for i in 24: var v := Vector2.from_angle(TAU * i / 24.0); kreis.append(c + v * r); uv.append(Vector2(0.5, 0.5) + v * Vector2(0.48 * g.y / g.x, 0.48))
	ci.draw_circle(c, r + 4.0, Color(0.03, 0.05, 0.05, 0.9)); ci.draw_polygon(kreis, PackedColorArray([Color.WHITE]), uv, t); ci.draw_arc(c, r + 1.0, 0, TAU, 30, Kartenbild.farbe({"id": id}), 3.0, true)
## Rauch steht vor den Figuren und wird mit jedem Punkt dichter. Ab DICHT verschwinden die Absichten darin
func male_rauch(ci: CanvasItem) -> void:
	if _dicht < 0.05: return
	var s := clampf(_dicht / float(Glut.DICHT), 0.0, 1.35); var breit := a.re - a.li
	for f in _fahnen: var g: float = f.g * (0.75 + 0.4 * s); var p := Vector2(a.li + fposmod(f.x, 1.0) * (breit + 300.0) - 150.0, lerpf(430.0 - 190.0 * s, 560.0, f.y) + sin(a._zeit * 0.5 + f.z) * 14.0); var rand := smoothstep(0.0, 0.12, f.x) * smoothstep(1.0, 0.88, f.x); ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(g, g * 0.5), Vector2(g * 2.0, g)), false, Color(0.60, 0.63, 0.80, 0.42 * s * rand))
## Knopf fuer „Ins Feuer“: der Haken, darunter fuenf Brandmale
func male_knopf(ci: CanvasItem) -> void:
	var p := a._armort(); var mal: int = a.b.h.brand; var voll := mal >= Glut.BRAND_MAX; var bereit: bool = a.b.h.feuer_weg == 0 and not voll and a._hell > 0.0; var an := a.feuer; var hier := a.schau == ["arm"]; var z := a._zeit
	ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(76, 70), Vector2(152, 146)), false, Color(0.02, 0.03, 0.05, 0.85))
	if bereit: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(70, 64), Vector2(140, 128)), false, Color(1.0, 0.42, 0.12, (0.85 if an else 0.5 if hier else 0.26) + 0.08 * sin(z * (7.0 if an else 2.2))))
	Stil.symbol(ci, "ding/schuerhaken", p + Vector2(0, -8 if an else -4), 92.0 if hier or an else 84.0, Color.WHITE if bereit or an else Color(0.42, 0.45, 0.5, 0.9))
	for i in Glut.BRAND_MAX: var q := p + Vector2((i - 2) * 14.0, 40.0 - absf(i - 2) * 1.5); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(6, 6), Vector2(12, 12)), 3.5), Color(0.03, 0.05, 0.07, 0.95)); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(4.4, 4.4), Vector2(8.8, 8.8)), 2.6), Color("ff8a3a") if i < mal else Color(0.22, 0.17, 0.15))
	if an: Stil.zeile(ci, p + Vector2(0, -50), "ins Feuer", 17, Color("ffd98a"), "fett", 0, 5)
	elif bereit: a._zeichen(ci, p + Vector2(42, -34), "arm")
## Was auf der Karte selbst zu sehen ist: Stufen als Flammen, Rand, der mit der Hitze heller wird, und die Warnung vor dem Verbrennen
static func male_karte(c: Kartenbild) -> void:
	var k := c.karte; var s := Glut.stufe(k); var m := c.masse; if laenger < 0 or (s <= 0 and not k.has("halt")): return
	if s > 0:
		var f: Color = GLUTFARBE[s]; c.draw_polyline(c._rand(2.0), Color(f, 0.30 + 0.12 * s), (4.0 + 2.5 * s) * m, true); c.draw_polyline(c._rand(3.0), Color(f.lightened(0.25), 0.95), 2.0 * m, true)
		var u := (Vector2(78, 137 if Kartenbild.rang(k) != "l" else 86 if k.has("halt") or brennt_gleich(k) and not k.has("opfer") else 122) - Kartenbild.G * 0.5) * m
		for i in Glut.WEISS: var q := u + Vector2((i - 1) * 19.0, 0) * m; c.draw_circle(q, 10.0 * m, Color(0.04, 0.03, 0.05, 0.92)); Stil.symbol(c, "zeichen/glut", q, 19.0 * m, Color.WHITE if i < s else Color(0.3, 0.3, 0.38, 0.8))
	if k.has("halt"): _band(c, "bleibt, wie sie ist", Color("8fd0e0"))
	elif brennt_gleich(k) and not k.has("opfer"): _band(c, "verbrennt am Zugende", Color("ff7a4a"))
## Auf legendaeren Karten steht das Band ueber dem Namen, unten ist alles Text
static func _band(c: Kartenbild, s: String, f: Color) -> void:
	var m := c.masse; var r := Rect2((Vector2(12, 96 if Kartenbild.rang(c.karte) == "l" else 198) - Kartenbild.G * 0.5) * m, Vector2(132, 17) * m); c.draw_colored_polygon(Stil.achteck(r, 4.0 * m), Color(0.08, 0.03, 0.03, 0.94)); Stil.zeile(c, r.get_center() + Vector2(0, 4.6) * m, s, roundi(13.0 * m), f, "fett", 0)
static var laenger := -1              # Ruhige Hand: so viele Zuege darf Weissglut laenger liegen. -1 = es kaempft gar nicht Jost
static func brennt_gleich(k: Dictionary) -> bool: return Glut.stufe(k) + int(k.get("lang", 0)) >= Glut.WEISS + laenger and Glut.brennbar(k)

# --- Erklaerungen ---
func knopftafel() -> Array:
	var n: int = a.b.h.brand; var wie := "Fünf Brandmale. Mehr Feuer hält er nicht aus." if n >= Glut.BRAND_MAX else "In diesem Kampf hat er schon eine Karte verheizt." if a.b.h.feuer_weg > 0 else "Einmal je Kampf wirft er eine Handkarte ins Feuer: Sie kostet nichts, ist weißglühend und wirkt zweimal. Danach ist sie für den ganzen Abstieg weg."
	return ["Ins Feuer", wie + Sprache.f(" Brandmale: %d von %d.", [n, Glut.BRAND_MAX]) + (Sprache.f(" So viele Karten deiner ersten Hand glühen schon, dafür fehlen dir %d Leben.", (n * Glut.BRAND_LEBEN)) if n > 0 else Sprache.f(" Jedes kostet %d höchstes Leben, dafür glüht eine Karte deiner ersten Hand schon.", Glut.BRAND_LEBEN)), Color("ffb46a"), "ding/schuerhaken"]
func meilertafel(i: int) -> Array:
	var l: Array = a.b.meiler; if i >= l.size(): return ["Freier Platz", Sprache.f("Hier kann eine Karte im Meiler liegen. Nach %d Zügen kommt sie weißglühend und umsonst zurück.", maxi(Glut.MEILER_ZUEGE - int(a.k.m("meiler_schnell")), 1)), MOOS, "zeichen/meiler"]
	var n := int(l[i].zuege); return [Blatt.name(l[i].karte), (Sprache.t("Kommt zu Beginn deines nächsten Zuges") if n <= 1 else Sprache.f("Kommt in %d Zügen", n)) + Sprache.t(" weißglühend und umsonst auf deine Hand") + (Sprache.t(" und wirkt zweimal") if l[i].karte.has("doppelt") else "") + Sprache.t(". Danach verbrennt sie."), MOOS, "zeichen/meiler"]
func rauchtafel() -> Array: return [Sprache.f("%d Rauch", a.b.h.rauch), Sprache.t("Nimmt jedem Hieb so viel Schaden. Nach dem Zug der Gegner zieht die Hälfte ab.") + (Sprache.t(" So dicht, dass du nicht siehst, was sie vorhaben.") if a.k.blind() else Sprache.f(" Ab %d siehst du nicht mehr, was die Gegner vorhaben.", Glut.DICHT)), QUALM, "zeichen/rauch"]
