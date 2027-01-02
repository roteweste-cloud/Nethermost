class_name Pirminbild
extends RefCounted
## Alles auf der Buehne, was nur Pirmin hat: seine Voegel, wo sie sitzen und wie sie fliegen, der Kaefig in seiner Hand mit Voegeln und Gefangenen und die Fluege.
## Gerechnet wird hier nichts, die Regeln stehen in regeln/schwarm.gd. a = das Kampfbild, das diese Teile zeichnet.
## Einen Vogel umsetzen: anfassen und hinziehen, oder antippen und das Ziel antippen. Mit dem Controller erst den Vogel, dann den Platz (Modus FLUG, stufe 0 und 1)
const GOLD := Color("ffd84a")
const GRUEN := Color("8fe06a")
const PURPUR := Color("e08a9c")
const GR := 76.0                      # Kantenlaenge eines Vogelbilds auf der Buehne
const FUSS := 0.75                    # auf dieser Hoehe stehen im Bild die Fuesse
## Plaetze auf ihm, als Anteil seines Standbilds: Arm, Kopf, Schulter, Fluegel, Knie
const AUF_IHM := [[0.86, 0.405], [0.62, 0.305], [0.40, 0.395], [0.80, 0.165], [0.29, 0.165], [0.76, 0.60], [0.95, 0.40], [0.13, 0.12]]
## Plaetze auf einem Gegner, als Anteil seiner Flaeche. Vorn links ist meist das Gesicht, das bleibt lange frei
const AUF_GEGNER := [[0.74, 0.20], [0.46, 0.13], [0.90, 0.40], [0.58, 0.46], [0.24, 0.20], [0.96, 0.62], [0.36, 0.52], [0.10, 0.44]]
const IM_KAEFIG := [[-0.02, 0.30], [-0.30, 0.22], [0.26, 0.24], [-0.10, -0.02], [0.18, -0.08], [-0.34, -0.12], [0.0, 0.05], [0.3, 0.0]]
## Bild -> [Mitte des Kaefigs im Bild, Fusspunkt]
const KAEFIG_IM := {"": [0.18, 0.842, 0.56], "_schlag": [0.88, 0.815, 0.51], "_abwehr": [0.152, 0.842, 0.525]}
var a: Kampfbild
var leinwand: Node2D                  # die Voegel, ueber der Hand
var vogel := -1                       # aufgenommener oder gerade ausgesuchter Vogel
var stufe := 0                        # Controller: 0 = welcher Vogel, 1 = wohin
var platz: Array = []                 # Ziel als [ort, karte], leer = keins
var _manuell := false                 # Vogel von Hand ausgesucht (statt automatisch staerksten freien)
var _kette_ziel: Array = []           # letztes Ziel fuer Kettenflug nach dem Abspielen
var _v: Array[Dictionary] = []        # Vogel -> {p, von, t, dauer, ort, karte, pick, zu, puls, links}
var _bisse: Array[Dictionary] = []    # Gefangene, die eben zuschnappen: id, von, zu, t, weg
var _auf := 0.0                       # Kaefigtuer steht eben offen
var _puls := 0.0                      # die Fluege haben sich geaendert
var _zu := 0.0                        # eben ist einer gefangen worden
var _kaefig := Vector2.ZERO

func _init(bild: Kampfbild) -> void: a = bild
func voegel() -> Array: return a.b.get("voegel", [])
func gefangen() -> Array: return a.b.get("gefangen", [])
static func bild(wer: int, haltung: String) -> Texture2D: return Stil.bild("vogel/%d_%s" % [wer, haltung])
## Bildstufe: Kaefig leer, einer oder zwei darin, voll. Umgerechnet auf die Zaehlweise von Figur.steinstufe
func stein() -> int: return [0, 2, 2, 5][mini(gefangen().size(), 3)]

# --- Wo etwas ist ---
func _haltung() -> String: var n: String = a.held._bild.texture.resource_path; return "_schlag" if "_schlag" in n else "_abwehr" if "_abwehr" in n else ""
func _im_bild(u: float, v: float, fuss: float) -> Vector2:
	var h := a.held; var t := h._bild.texture; var br := h.hoch * t.get_width() / t.get_height(); return h.position + Vector2((u - fuss) * br, h._bild.position.y + (v - 0.985) * h.hoch) + h.regung_an(u, v)
func kaefig() -> Vector2: return _kaefig
func _kaefig_soll() -> Vector2: var q: Array = KAEFIG_IM[_haltung()]; return _im_bild(q[0], q[1], q[2])
func _reihe(v: int) -> int:      # der wievielte ist er auf seinem Platz
	var q: Dictionary = voegel()[v]; var n := 0; for i in v: if voegel()[i].ort == q.ort: n += 1
	return n
func _karte(nr: int) -> Kartenbild:
	for c in a.hand.karten: if c.karte.nr == nr: return c
	return null
## Hierhin gehoert der Vogel: Punkt unter seinen Fuessen
func sitz(v: int) -> Vector2:
	var q: Dictionary = voegel()[v]; var n := _reihe(v)
	match int(q.ort):
		Schwarm.PIRMIN: var o: Array = AUF_IHM[n % 8]; return _im_bild(o[0], o[1], KAEFIG_IM[""][2]) if _haltung() == "" else _im_bild(o[0], o[1] - 0.08, 0.54)
		Schwarm.KAEFIG: var o: Array = IM_KAEFIG[n % 8]; return _kaefig + Vector2(o[0], o[1]) * a.held.hoch * 0.22
		Schwarm.KARTE: var c := _karte(q.karte); return c.position + (Vector2(0.24, -0.5) * Kartenbild.G * c.masse * c.scale).rotated(c.rotation) if c != null else a.held.kopf()
	var f := a._fig(q.ort); if f == null: return _v[v].p if v < _v.size() else a.held.kopf()
	var r := f.flaeche(); var o: Array = AUF_GEGNER[n % 8]; return Vector2(r.position.x + o[0] * r.size.x, r.position.y + maxf(o[1] * f.hoch, 64.0)) + f.versatz + Vector2(0, f._bild.position.y - f.versatz.y + f.schwebt)
## Sitzt er auf einer Karte, bleibt sie gross, solange die Maus auf ihm steht
func kartenplatz(v: int) -> int: return a.hand.karten.find(_karte(voegel()[v].karte)) if voegel()[v].ort == Schwarm.KARTE else -1
func vogelort(v: int) -> Vector2: return _v[v].p if v < _v.size() else _kaefig
func unter(p: Vector2) -> int:
	var best := -1; var d := 27.0
	for v in _v.size(): var w := p.distance_to(_v[v].p - Vector2(0, 16)); if w < d and v < voegel().size(): d = w; best = v
	return best
func im_kaefig(p: Vector2) -> bool: return p.distance_to(_kaefig) < 62.0
func fluegort() -> Vector2: return Vector2(a.li + 252.0, 640.0)

# --- Ereignisse. Gibt zurueck, ob es eines von ihren war ---
func zeige(ev: Dictionary) -> bool:
	var fx := a._fx; var h := a.held; var n: int = ev.get("n", 0); _gleiche_ab(); var p: Vector2 = _v[ev.vogel].p if ev.has("vogel") and ev.vogel < _v.size() else _kaefig
	match ev.art:
		"flug": fx.splitter(p, Color("ffd84a"), 4, 120, 9, -0.4); await a.warte(0.11)
		"heimflug": await a.warte(0.05)
		"kaefig_auf": _auf = 1.0; fx.ring(_kaefig, GOLD, 130, 0.4, 14); fx.funken(_kaefig, 12 + n * 3, 320, GOLD); fx.zahl(_kaefig - Vector2(0, 70), "Tür auf", GOLD, 28); a.wackle(2.0 + n); await a.warte(0.16)
		"kraft": _v[ev.vogel].puls = 1.0; fx.zahl(p - Vector2(0, 34), "%+d" % n, GRUEN if n > 0 else Stil.ROT, 24); await a.warte(0.05)
		"neuer_vogel":
			_v[ev.vogel].p = Vector2(a.li - 40.0, 180.0); _v[ev.vogel].von = _v[ev.vogel].p; _v[ev.vogel].t = 0.0; _v[ev.vogel].puls = 1.0
			fx.zahl(h.kopf() + Vector2(20, 40), Schwarm.NAMEN[int(voegel()[ev.vogel].wer)], GOLD, 30, "zeichen/schwarm"); await a.warte(0.18)
		"pick": _v[ev.vogel].pick = 1.0; _v[ev.vogel].zu = a._fig(ev.ziel).mitte() if a._fig(ev.ziel) else p; await a.warte(0.085)
		"gesang":
			var c := _karte(ev.karte.nr); _v[ev.vogel].puls = 1.0; a.hand.gleiche_ab(a.b.hand, a.hand.stapel); a._faerbe_hand(); if c: c.blitze(); fx.zahl(c.position - Vector2(-10, 110), "+%d" % (int(voegel()[ev.vogel].kraft) * Schwarm.GESANG) if int(ev.karte.get("billig", 0)) == 0 else "billiger", GOLD, 28)
			await a.warte(0.14)
		"fluege": _puls = 1.0; fx.zahl(fluegort() - Vector2(0, 36), "+%d" % n, Color("7fe0d8"), 30, "zeichen/lockruf"); await a.warte(0.09)
		"eingefangen":
			var f := a._fig(ev.ziel); _zu = 1.0; a._titel = "Käfig zu"; a._titel_zeit = 1.2; a._blitz_rand(Color("7a1f3a"), 0.8)
			if f:
				a.figuren[ev.ziel] = null; var t := f.create_tween(); t.tween_property(f, "versatz", Vector2(0, -40), 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
				t.tween_property(f, "position", _kaefig + Vector2(0, 40), 0.30).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(f, "scale", Vector2(0.16, 0.16), 0.30); t.parallel().tween_property(f, "rotation", -1.2, 0.30); t.tween_callback(f.queue_free)
			await a.warte(0.44); fx.ring(_kaefig, PURPUR, 170, 0.45, 18); fx.funken(_kaefig, 20, 420, Color("d79aff")); fx.zahl(_kaefig - Vector2(0, 80), Sprache.f("%d von %d", [n, Schwarm.FANG_MAX]), PURPUR, 32, "zeichen/kaefig"); a.wackle(9.0); a._wucht(2, _kaefig); a.sage(h, Sprueche.KAEFIG[mini(n, Sprueche.KAEFIG.size()) - 1], 0.2)
			a._stelle_auf(); await a.warte(0.30)
		"biss": _biss(ev.wer, a._fig(ev.ziel).mitte() if a._fig(ev.ziel) else Vector2(900, 400), false); await a.warte(0.17)
		"freigelassen": _biss(ev.wer, Vector2(a.re + 120.0, 500.0), true); _auf = 1.0; fx.zahl(_kaefig - Vector2(0, 80), "Lauf", GOLD, 32); await a.warte(0.35)
		"gefuettert": fx.zahl(_kaefig - Vector2(0, 74), "Futter", PURPUR, 26, "zeichen/kaefig"); await a.warte(0.16)
		"koeder": fx.zahl(h.kopf() + Vector2(40, 40), "Köder", GOLD, 30, "zeichen/kaefig"); await a.warte(0.12)
		_: return false
	return true
func _biss(wer: String, zu: Vector2, weg: bool) -> void: _bisse.append({"id": wer, "von": _kaefig, "zu": zu, "t": 0.0, "weg": weg})

# --- Bewegung ---
## Bringt die Liste auf den Stand der Regeln. Hat ein Vogel den Platz gewechselt, fliegt er los
func _gleiche_ab() -> void:
	var l := voegel(); while _v.size() > l.size(): _v.pop_back()
	for v in l.size():
		if v >= _v.size(): _v.append({"p": Vector2(a.li - 40.0, 200.0 + 30.0 * v) if a._zeit > 0.5 else Vector2.INF, "von": Vector2.ZERO, "t": 1.0, "dauer": 0.4, "ort": l[v].ort, "karte": l[v].karte, "pick": 0.0, "zu": Vector2.ZERO, "puls": 0.0, "links": false})
		var q := _v[v]; if q.ort != l[v].ort or q.karte != l[v].karte: q.ort = l[v].ort; q.karte = l[v].karte; q.von = q.p; q.t = 0.0; q.dauer = clampf(q.p.distance_to(sitz(v)) / 1300.0, 0.24, 0.55)
func bewege(d: float) -> void:
	if leinwand != null: leinwand.position = a._buehne.position; leinwand.scale = a._buehne.scale
	var soll := _kaefig_soll(); _kaefig = soll if _kaefig == Vector2.ZERO else _kaefig.lerp(soll, 1.0 - exp(-26.0 * d)); _auf = maxf(_auf - d * 1.6, 0.0); _zu = maxf(_zu - d * 1.4, 0.0); _puls = maxf(_puls - d * 2.6, 0.0); _gleiche_ab()
	for v in _v.size():
		var q := _v[v]; var zu := sitz(v); q.puls = maxf(q.puls - d * 2.2, 0.0); q.pick = maxf(q.pick - d * 5.5 * a.tempo, 0.0)
		if q.p == Vector2.INF: q.p = zu; continue
		if gezogen(v): var m := Eingabe.maus_in(a) + Vector2(0, 14); q.links = m.x < q.p.x - 2.0 if absf(m.x - q.p.x) > 3.0 else q.links; q.p = q.p.lerp(m, 1.0 - exp(-22.0 * d)); q.von = q.p; q.t = 0.0; q.dauer = 0.25; continue
		if q.t < 1.0:
			q.t = minf(q.t + d * a.tempo / q.dauer, 1.0); var x: float = smoothstep(0.0, 1.0, q.t); var hoch := minf(q.von.distance_to(zu) * 0.22, 110.0); q.p = q.von.lerp(zu, x) - Vector2(0, sin(x * PI) * hoch); q.links = zu.x < q.von.x
			if q.t >= 1.0: q.links = _schaut_links(v)
		else: q.p = q.p.lerp(zu, 1.0 - exp(-24.0 * d)); q.links = _schaut_links(v)
	for q in _bisse: q.t += d * a.tempo * (1.4 if q.weg else 3.2)
	_bisse = _bisse.filter(func(q: Dictionary) -> bool: return q.t < 1.0)
## Auf einem Gegner schaut er zu dessen Mitte, sonst nach vorn
func _schaut_links(v: int) -> bool: var o: int = voegel()[v].ort; return o >= 0 and AUF_GEGNER[_reihe(v) % 8][0] > 0.5
func gezogen(v: int) -> bool: return a.modus == Kampfbild.FLUG and v == vogel and Eingabe.maus

# --- Umsetzen: anfassen, Platz suchen, fliegen ---
func _ordnung() -> Array[int]: return a.k.voegel_nach_staerke(true)
func _bester_fuer(z: Array) -> int:
	if z.is_empty(): return -1
	for v: int in _ordnung(): if a.k.geht(v, z[0], z[1]): return v
	return -1
func hat_kette() -> bool: return not _kette_ziel.is_empty()
func nimm(v: int) -> bool:
	if a.beschaeftigt or v < 0: return false
	if not a.k.kann_fliegen(): a._klage_an("Kein Flug mehr in diesem Zug"); return false
	if voegel()[v].ort == Schwarm.KARTE and Eingabe.maus: a.hand.wahl = -1
	vogel = v; stufe = 1; platz = []; _manuell = true; _kette_ziel = []; a.modus = Kampfbild.FLUG; a.schau = []; Klang.spiele("fluegel", 1.2); if not Eingabe.maus: _erster_platz()
	a._rechne_vor(); return true
## Eigener Shortcut / Fluegel-Klick: waehlt den staerksten freien Vogel und springt (je nach Option) direkt zur Zielwahl
func greife() -> void:
	if a.beschaeftigt: return
	if not a.k.kann_fliegen(): a._klage_an("Kein Flug mehr in diesem Zug"); return
	a._schau_aus(); a._gurt_zu(); var ord := _ordnung(); if ord.is_empty(): return
	vogel = ord[0]; platz = []; _manuell = false; _kette_ziel = []; a.modus = Kampfbild.FLUG; Klang.spiele("fluegel", 1.0)
	if a.vogel_direkt:
		stufe = 1; if not Eingabe.maus: _erster_platz(); a._rechne_vor()
	else: stufe = 0
func aus() -> void: a.modus = Kampfbild.WAHL; platz = []; stufe = 0; _manuell = false; a._vor = {}; a._maus_unten = Vector2.INF; a._zieht = false
func zurueck() -> void:
	_kette_ziel = []
	if stufe == 1 and not Eingabe.maus and not a.vogel_direkt: stufe = 0; platz = []; a._vor = {}; Klang.spiele("tick", 0.8)
	else: Klang.spiele("fluegel", 0.8); aus()
## Alle Plaetze, auf die geflogen werden darf (im Direkt-Modus alle Ziele, die irgendein Vogel erreichen kann)
func plaetze() -> Array:
	var frei := a.vogel_direkt and not _manuell
	var ok_ziel := func(o: int, k := 0) -> bool: return _bester_fuer([o, k]) >= 0 if frei else a.k.geht(vogel, o, k)
	var l := []; for o: int in [Schwarm.KAEFIG, Schwarm.PIRMIN]: if ok_ziel.call(o): l.append([o, 0])
	for i in a.lebend(): if ok_ziel.call(i): l.append([i, 0])
	for c in a.hand.karten: if ok_ziel.call(Schwarm.KARTE, c.karte.nr): l.append([Schwarm.KARTE, c.karte.nr])
	return l
func _erster_platz() -> void:
	var l := plaetze(); platz = l[0] if not l.is_empty() else []
	for q: Array in l: if q[0] >= 0: platz = q; break
	_passe_vogel_an()
func _passe_vogel_an() -> void:
	if not a.vogel_direkt or _manuell or platz.is_empty(): return
	if not a.k.geht(vogel, platz[0], platz[1]):
		var b := _bester_fuer(platz); if b >= 0: vogel = b
func wechsle_vogel(r: int) -> void:
	var ord := _ordnung(); if ord.is_empty(): return
	vogel = ord[posmod(ord.find(vogel) + r, ord.size())]; _manuell = true; Klang.spiele("tick")
	if stufe == 1:
		if platz.is_empty() or not a.k.geht(vogel, platz[0], platz[1]): _erster_platz()
		a._rechne_vor()
func waehle(r: int) -> void:
	if stufe == 0: var ord := _ordnung(); if not ord.is_empty(): vogel = ord[posmod(ord.find(vogel) + r, ord.size())]; Klang.spiele("tick"); return
	var l := plaetze(); if l.is_empty(): return
	platz = l[posmod(l.find(platz) + r, l.size())]; _passe_vogel_an(); Klang.spiele("tick"); a._rechne_vor()
func ja() -> void:
	if stufe == 0: stufe = 1; _manuell = true; _erster_platz(); Klang.spiele("fluegel", 1.2); a._rechne_vor()
	else: fliege()
func zeige_auf(p: Vector2) -> void:
	var neu := []; var g := a._gegner_unter(p); var n := a.hand.unter(p)
	if g >= 0: neu = [g, 0]
	elif n >= 0: neu = [Schwarm.KARTE, a.hand.karten[n].karte.nr]
	elif im_kaefig(p): neu = [Schwarm.KAEFIG, 0]
	elif a.held.flaeche().has_point(p): neu = [Schwarm.PIRMIN, 0]
	if not neu.is_empty():
		if a.vogel_direkt and not _manuell:
			var b := _bester_fuer(neu)
			if b >= 0: vogel = b
			else: neu = []
		elif not a.k.geht(vogel, neu[0], neu[1]): neu = []
	a.hand.wahl = n if not neu.is_empty() and neu[0] == Schwarm.KARTE else -1
	if neu != platz: platz = neu; if not neu.is_empty(): Klang.spiele("tick")
	if not neu.is_empty(): a._rechne_vor()
	else: a._vor = {}
func anzahl_alle() -> int:
	if stufe != 1 or platz.is_empty() or vogel < 0 or vogel >= voegel().size(): return 0
	var start := vogel if _manuell or voegel()[vogel].ort == Schwarm.KAEFIG else -1
	return a.k.mehrere_ziele(platz[0], platz[1], start).size()
func fliege() -> void:
	if platz.is_empty(): zurueck(); return
	var v := vogel; var z := platz; var war_kaefig: bool = voegel()[v].ort == Schwarm.KAEFIG
	_kette_ziel = z if a.vogel_kette and not war_kaefig and z[0] != Schwarm.KARTE else []
	aus(); if Eingabe.maus: a.hand.wahl = -1
	if a.k.fliege(v, z[0], z[1]): a._spiele_ab()
	else: _kette_ziel = []
func fliege_alle() -> void:
	if stufe != 1 or platz.is_empty() or vogel < 0 or vogel >= voegel().size(): return
	var z := platz; var start := vogel if _manuell or voegel()[vogel].ort == Schwarm.KAEFIG else -1
	_kette_ziel = []; aus(); if Eingabe.maus: a.hand.wahl = -1
	if a.k.fliege_mehrere(z[0], z[1], start) > 0: a._spiele_ab()
func nach_flug() -> void:
	if _kette_ziel.is_empty() or a.modus != Kampfbild.WAHL or not a.k.kann_fliegen(): _kette_ziel = []; return
	var z := _kette_ziel; _kette_ziel = []; var next := _bester_fuer(z)
	if next < 0: return
	vogel = next; stufe = 1; platz = z; _manuell = false; a.modus = Kampfbild.FLUG; a._rechne_vor()
## Maus im Modus FLUG: loslassen nach dem Ziehen fliegt, antippen auch. Mit Umschalt fliegen alle bis max. Fluege mit
func klick(e: InputEventMouseButton, p: Vector2) -> void:
	var links := e.button_index == MOUSE_BUTTON_LEFT; var alle := Input.is_key_pressed(KEY_SHIFT)
	if not e.pressed:
		if links and a._zieht:
			if alle: fliege_alle()
			else: fliege()
		a._maus_unten = Vector2.INF; a._zieht = false; return
	var neu := -1; for v in _v.size(): if v != vogel and p.distance_to(_v[v].p - Vector2(0, 16)) < 27.0: neu = v
	if not links or (platz.is_empty() and neu < 0): zurueck()
	elif platz.is_empty(): nimm(neu)
	elif alle: fliege_alle()
	else: fliege()
func probe() -> Kampf:
	var q := a.k._verdeckte_kopie()
	if not platz.is_empty():
		if Input.is_key_pressed(KEY_SHIFT) and Eingabe.maus: q.fliege_mehrere(platz[0], platz[1], vogel if _manuell or voegel()[vogel].ort == Schwarm.KAEFIG else -1)
		else: q.fliege(vogel, platz[0], platz[1])
	return q

# --- Kaefig zu: der Knopf ---
func fangbar() -> Array: return a.lebend().filter(func(i: int) -> bool: return a.k.kann_fangen(i))
func warum_nicht() -> String:
	if gefangen().size() >= Schwarm.FANG_MAX: return "Der Käfig ist voll"
	if a.k.h.zu_weg > 0: return "In diesem Kampf sitzt schon einer"
	if a.k.kaefig_platz() <= 0: return "Kein Platz, da sitzen deine Vögel"
	return Sprache.f("Noch zu munter. Unter %d %% Leben geht er hinein", a.k.fanggrenze()) if not a.lebend().all(func(i: int) -> bool: return Zonen.ist(a.b.gegner[i].id, "waechter")) else "Ein Wächter passt in keinen Käfig"
func greife_kaefig() -> void:
	if a.modus == Kampfbild.ARM: a._gurt_zu(); return
	if a.modus == Kampfbild.FLUG: aus()
	if a.modus == Kampfbild.ZIEL: a.lege_zurueck()
	a._schau_aus(); a._gurt_zu(); var l := fangbar(); if l.is_empty(): a._klage_an(warum_nicht()); return
	a.ziel = a.ziel if a.ziel in l else l[0]; a.modus = Kampfbild.ARM; Klang.spiele("gitter", 1.2); a._rechne_vor()

# --- Zeichnen: alles ueber den Figuren und Karten ---
## Hinter den Balken: Schein des Kaefigs, wenn er offen steht, und die Marke an fangbaren Gegnern
func male_hinten(ci: CanvasItem) -> void:
	var z := a._zeit; if _auf > 0.0 or _zu > 0.0: ci.draw_texture_rect(Effekt.weich(), Rect2(_kaefig - Vector2(110, 110), Vector2(220, 220)), false, Color(1.0, 0.85, 0.4, 0.8 * _auf) if _auf > _zu else Color(0.8, 0.4, 1.0, 0.8 * _zu))
	if a.modus == Kampfbild.FLUG and stufe == 1 and a.k.geht(vogel, Schwarm.KAEFIG): ci.draw_texture_rect(Effekt.weich(), Rect2(_kaefig - Vector2(90, 90), Vector2(180, 180)), false, Color(1.0, 0.85, 0.35, (0.75 if platz == [Schwarm.KAEFIG, 0] else 0.25) + 0.12 * sin(z * 6.0)))
	if a.beschaeftigt or a.k.ausgang != "": return
	for i: int in fangbar(): var f := a._fig(i); if f: var p := f.boden() + Vector2(f.breit * 0.34 + 14.0, -26.0 + 3.0 * sin(z * 3.0)); ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(34, 34), Vector2(68, 68)), false, Color(0.95, 0.4, 0.5, 0.5 + 0.2 * sin(z * 4.0))); Stil.symbol(ci, "zeichen/kaefig", p, 34.0)
func male_voegel(ci: CanvasItem) -> void:
	if a._hell <= 0.0 and a.k.ausgang == "": return
	var l := voegel(); var z := a._zeit; var frei: bool = not a.beschaeftigt and a.k.kann_fliegen() and a.modus in [Kampfbild.WAHL, Kampfbild.SCHAU, Kampfbild.FLUG]; var ist_hier: int = a.schau[1] if a.schau.size() > 1 and a.schau[0] == "vogel" else -1
	for q in _bisse:
		var t := Stil.bild("figur/" + q.id); var x: float = q.t if q.weg else sin(q.t * PI); var p: Vector2 = q.von.lerp(q.zu, x) - Vector2(0, sin(q.t * PI) * 60.0); var g := Vector2(84.0 * t.get_width() / t.get_height(), 84.0); ci.draw_set_transform(p, sin(q.t * 20.0) * 0.15, Vector2(-1, 1)); ci.draw_texture_rect(t, Rect2(-g * 0.5, g), false, Color(0.9, 0.72, 1.0)); ci.draw_set_transform(Vector2.ZERO)
	for v in mini(l.size(), _v.size()):
		var q := _v[v]; if q.p == Vector2.INF: continue
		var o: int = l[v].ort; var hier: bool = v == ist_hier or (a.modus == Kampfbild.FLUG and v == vogel); var fliegt: bool = q.t < 1.0 or gezogen(v) or q.pick > 0.0 or (o == Schwarm.PIRMIN and _haltung() != ""); var klein := 0.72 if o == Schwarm.KAEFIG and not fliegt else 1.0
		var p: Vector2 = q.p; if q.pick > 0.0: p = p.lerp(q.zu, sin(q.pick * PI) * 0.75)
		if not fliegt: p.y -= pow(maxf(sin(z * 1.35 + v * 2.4), 0.0), 14.0) * 7.0
		var nacht: Color = a._nacht(Color.WHITE).lerp(Color.WHITE, 0.55); var g: float = GR * klein * (1.0 + 0.30 * q.puls + (0.16 if hier else 0.0)); var mitte := p - Vector2(0, g * 0.32)
		if hier or frei: ci.draw_texture_rect(Effekt.weich(), Rect2(mitte - Vector2(g, g) * 0.62, Vector2(g, g) * 1.24), false, Color(1.0, 0.84, 0.3, 0.75 if hier else 0.20 + 0.10 * sin(z * 3.0 + v)))
		var t := bild(l[v].wer, ("auf" if fposmod(z * 9.0 + v * 0.37, 1.0) < 0.5 else "ab") if fliegt else "sitz"); ci.draw_set_transform(p, (-0.18 if q.links else 0.18) * float(q.t < 1.0), Vector2(-1.0 if q.links else 1.0, 1.0)); ci.draw_texture_rect(t, Rect2(-g * 0.5, -g * (FUSS if not fliegt else 0.62), g, g), false, nacht); ci.draw_set_transform(Vector2.ZERO)
		if q.t < 1.0 and not gezogen(v): continue
		var m := marke(v); var r := 10.5 if klein == 1.0 else 9.0; var c := p + Vector2(0, 7.0); ci.draw_circle(c, r + 1.5, Color(0.03, 0.04, 0.06, 0.92), true, -1.0, true); ci.draw_arc(c, r, 0, TAU, 22, m[1], 1.8, true); Stil.zeile(ci, c + Vector2(0, 6), str(m[0]), 18 if klein == 1.0 else 16, Color.WHITE, "zahl", 0, 3)
## Was er auf seinem Platz am Zugende tut, als Zahl und Farbe
func marke(v: int) -> Array:
	var q: Dictionary = voegel()[v]; var s: Dictionary = a.b.schichten
	match int(q.ort):
		Schwarm.PIRMIN: return [int(q.kraft) + int(s.get("aufgeplustert", 0)), Stil.BLAU]
		Schwarm.KAEFIG: return [int(q.kraft), GRUEN]
		Schwarm.KARTE: return [int(q.kraft) * Schwarm.GESANG, GOLD]
	return [int(q.kraft) + int(s.get("scharfe_schnaebel", 0)) + int(a.k.m("pick_plus")), Color("ff7a5c")]
## Fluege neben dem Kaefigknopf: ein Fluegel mit Zahl
func male_fluege(ci: CanvasItem) -> void:
	var p := fluegort(); var n: int = a.b.h.fluege; var an: bool = n > 0 and a._hell > 0.0 and a.k.ausgang == ""; var g := 50.0 + 12.0 * _puls; ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(48, 44), Vector2(96, 88)), false, Color(0.02, 0.03, 0.05, 0.85))
	if an: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(44, 40), Vector2(88, 80)), false, Color(1.0, 0.85, 0.3, 0.34 + 0.10 * sin(a._zeit * 2.6) + 0.3 * _puls))
	Stil.symbol(ci, "ding/fluegel", p - Vector2(3, 5), g, Color.WHITE if an else Color(0.42, 0.45, 0.5, 0.9)); Stil.zeile(ci, p + Vector2(13, 21), str(n), 27, Color("fff0c2") if an else Color("8a949c"), "zahl", 0, 6)
	if an and not a.beschaeftigt and a.modus in [Kampfbild.WAHL, Kampfbild.SCHAU]: a._zeichen(ci, p + Vector2(26, -24), "vogel")
func male_knopf(ci: CanvasItem) -> void:
	var p := a._armort(); var n := gefangen().size(); var an: bool = a.modus == Kampfbild.ARM; var bereit: bool = a._hell > 0.0 and (not fangbar().is_empty() if not a.beschaeftigt else false); var offen: bool = a.b.h.zu_weg == 0 and n < Schwarm.FANG_MAX; var hier := a.schau == ["arm"]; var z := a._zeit
	ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(76, 70), Vector2(152, 146)), false, Color(0.02, 0.03, 0.05, 0.85))
	if bereit or an: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(70, 64), Vector2(140, 128)), false, Color(0.95, 0.35, 0.5, (0.85 if an else 0.55 if hier else 0.42) + 0.10 * sin(z * (7.0 if an else 3.4))))
	ci.draw_set_transform(p - Vector2(0, 6), sin(z * (9.0 if an else 1.4)) * (0.10 if an else 0.03)); Stil.symbol(ci, "ding/fang" if a.b.h.zu_weg > 0 else "ding/kaefig_auf" if bereit or an else "ding/kaefig", Vector2.ZERO, 90.0 if hier or an else 82.0, Color.WHITE if offen else Color(0.45, 0.47, 0.53, 0.92)); ci.draw_set_transform(Vector2.ZERO)
	for i in Schwarm.FANG_MAX: var q := p + Vector2((i - (Schwarm.FANG_MAX - 1) * 0.5) * 16.0, 44.0); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(7, 7), Vector2(14, 14)), 4.0), Color(0.03, 0.05, 0.07, 0.95)); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(5, 5), Vector2(10, 10)), 3.0), PURPUR if i < n else Color(0.22, 0.17, 0.22))
	if an: Stil.zeile(ci, p + Vector2(0, -50), "schnappt zu", 17, Color("ffc0cc"), "fett", 0, 5)
	elif bereit: a._zeichen(ci, p + Vector2(42, -34), "arm")
## Gross ueber der Hand: wer fliegt wohin und was das bringt
func male_ansage(ci: CanvasItem) -> void:
	if a.modus == Kampfbild.ARM:
		var f := a._fig(a.ziel); if f == null: return
		a._bogen_zum_ziel(ci, _kaefig, PURPUR); Stil.zeile(ci, Vector2(640, 76), Sprache.f("%s: schlägt jeden Zug für %d, frisst %d Leben je Kampf", [Gegner.D[a.b.gegner[a.ziel].id].name, Schwarm.zahm(a.b.gegner[a.ziel].id), Schwarm.FUTTER]), 27, Color("ffc0cc"), "titel", 0, 8); return
	if vogel < 0 or vogel >= voegel().size(): return
	var q: Dictionary = voegel()[vogel]; var name: String = Schwarm.NAMEN[int(q.wer)]; var s := Sprache.t(name) + (Sprache.t(": nehmen?") if stufe == 0 else Sprache.t(": wohin?"))
	if stufe == 1 and not platz.is_empty():
		var alle: bool = q.ort == Schwarm.KAEFIG; var zu := _ziel_ort(); s = ("Tür auf, alle zusammen " if alle else name + " ") + satz(platz[0], q); if not Eingabe.maus: _bogen(ci, _v[vogel].p - Vector2(0, 20), zu)
		var viel := anzahl_alle(); if not alle and viel > 1: s += " · " + (Sprache.f("Umschalt+Klick: %d zugleich", viel) if Eingabe.maus else Sprache.f("%s: %d zugleich", [Eingabe.name_von("behalten"), viel]))
		if platz[0] >= 0: a._winkel(ci, a._fig(platz[0]).flaeche().grow(4.0 + 3.0 * sin(a._zeit * 6.0)), GOLD)
		elif platz[0] == Schwarm.PIRMIN: a._winkel(ci, a.held.flaeche().grow(3.0 * sin(a._zeit * 6.0)), GOLD)
		elif platz[0] == Schwarm.KARTE: var c := _karte(platz[1]); if c: var gr := Kartenbild.G * c.masse * c.scale; a._winkel(ci, Rect2(c.position - gr * 0.5, gr).grow(5.0), GOLD)
	Stil.zeile(ci, Vector2(640, 76), s, 27, Color("ffe6a0"), "titel", 0, 8)
func _ziel_ort() -> Vector2:
	match int(platz[0]):
		Schwarm.PIRMIN: return a.held.mitte()
		Schwarm.KAEFIG: return _kaefig
		Schwarm.KARTE: var c := _karte(platz[1]); return c.position - Vector2(0, Kartenbild.G.y * 0.5 * c.masse) if c else a.held.mitte()
	return a._fig(platz[0]).mitte() if a._fig(platz[0]) else a.held.mitte()
func _bogen(ci: CanvasItem, von: Vector2, zu: Vector2) -> void:
	var h := Vector2(lerpf(von.x, zu.x, 0.4), minf(von.y, zu.y) - 80.0); for i in 16: var t := fposmod(i / 16.0 + a._zeit * 0.4, 1.0); ci.draw_circle(von.bezier_interpolate(von.lerp(h, 0.66), zu.lerp(h, 0.66), zu, t), 2.5 + 4.0 * t, Color(GOLD, 0.9 * smoothstep(0.0, 0.15, t)), true, -1.0, true)
static func satz(ort: int, q: Dictionary) -> String:
	match ort:
		Schwarm.PIRMIN: return Sprache.f("zu Pirmin: %d Deckung je Zug", q.kraft) if q.ort != Schwarm.KAEFIG else "zu Pirmin: Deckung je Zug"
		Schwarm.KAEFIG: return "in den Käfig: wächst jeden Zug"
		Schwarm.KARTE: return Sprache.f("auf diese Karte: bleibt, +%d", (int(q.kraft) * Schwarm.GESANG))
	return Sprache.f("auf den Gegner: pickt für %d, Hiebe 1 schwächer", q.kraft) if q.ort != Schwarm.KAEFIG else "auf den Gegner"

# --- Erklaerungen ---
func vogeltafel(v: int) -> Array:
	if v >= voegel().size(): return ["", "", GOLD, ""]
	var q: Dictionary = voegel()[v]; var m := marke(v); var wo := ""
	match int(q.ort):
		Schwarm.PIRMIN: wo = Sprache.f("Sitzt auf Pirmin und gibt am Zugende %d Deckung.", m[0])
		Schwarm.KAEFIG: wo = "Sitzt im Käfig und wird jeden Zug um 1 stärker. Holst du einen heraus, kommen alle mit."
		Schwarm.KARTE: wo = Sprache.f("Sitzt auf einer Karte. Am Zugende bleibt sie auf der Hand und bekommt %d dazu.", m[0])
		_: wo = Sprache.f("Sitzt auf dem Gegner, pickt am Zugende für %d und macht jeden seiner Hiebe um 1 schwächer.", m[0])
	return [Schwarm.NAMEN[int(q.wer)] + Sprache.f(", Kraft %d", q.kraft), wo + ((" Zieh ihn, wohin du willst." if Eingabe.maus else Sprache.f(" Umsetzen: %s.", Eingabe.name_von("vogel"))) if a.k.kann_fliegen() else ""), GOLD, "zeichen/schwarm"]
func fluegtafel() -> Array: var n: int = a.b.h.fluege; return ["Kein Flug mehr" if n == 0 else "1 Flug" if n == 1 else Sprache.f("%d Flüge", n), "Ein Flug setzt einen Vogel um: auf einen Gegner, auf Pirmin, auf eine Karte oder in den Käfig. Jeden Zug ist einer umsonst.", Color("7fe0d8"), "zeichen/lockruf"]
func knopftafel() -> Array:
	var n := gefangen().size(); var wie := "Der Käfig ist voll." if n >= Schwarm.FANG_MAX else "In diesem Kampf sitzt schon einer." if a.b.h.zu_weg > 0 else Sprache.f("Einmal je Kampf fängst du einen Gegner, der höchstens %d %% Leben hat. Wächter passen nicht hinein.", a.k.fanggrenze())
	return ["Käfig zu", wie + Sprache.f(" Gefangene bleiben den ganzen Abstieg, schlagen am Ende jedes Zuges zu, nehmen Vögeln den Platz weg und fressen je Kampf %d Leben. Gefangen: %d von %d.", [Schwarm.FUTTER, n, Schwarm.FANG_MAX]), PURPUR, "ding/fang"]
func fangtafeln() -> Array: return gefangen().map(func(g: Dictionary) -> Array: return [Gegner.D[g.id].name, Sprache.f("Schlägt am Ende jedes Zuges für %d zu.", a.k.bisswert(g)), PURPUR, "zeichen/kaefig"])
func kaefigtafeln() -> Array:
	var n := voegel().filter(func(q: Dictionary) -> bool: return q.ort == Schwarm.KAEFIG).size(); return [[Sprache.t("Der Käfig"), (Sprache.t("Leer. ") if n == 0 else Sprache.t("Ein Vogel darin. ") if n == 1 else Sprache.f("%d Vögel darin. ", n)) + Sprache.t("Vögel im Käfig werden jeden Zug um 1 stärker, tun sonst aber nichts. Holst du einen heraus, kommen alle zusammen."), GOLD, "zeichen/kaefig"]] + fangtafeln()
func lehre() -> Array:
	var b := a.b; var ziehen := "Zieh einen Vogel hin." if Eingabe.maus else Sprache.f("Vogel nehmen: %s.", Eingabe.name_von("vogel")); var l := a.lebend(); var f := a._fig(l[0]) if not l.is_empty() else null
	var leer := not a.hand.karten.any(func(c: Kartenbild) -> bool: return c.spielbar)
	if b.zug <= 1 and b.h.umgesetzt == 0: return ["Deine Vögel", Sprache.f("Sie arbeiten für dich, je nachdem, wo sie sitzen. Auf einem Gegner picken sie am Zugende und machen seine Hiebe schwächer. %s", ziehen), f.mitte() if f else a.held.mitte(), 120.0]
	if leer and b.zug <= 2: return [Sprache.t("Mehr Licht ist nicht da"), Sprache.t("Beende den Zug") + (Sprache.t(" mit dem Knopf unten rechts.") if Eingabe.maus else Sprache.f(": %s.", (Sprache.f("%s halten", Eingabe.name_von("ende")) if Eingabe.pad else Eingabe.name_von("ende")))) + Sprache.t(" Dann tut jeder Vogel, was sein Platz hergibt."), a._knopffeld().get_center(), 104.0]
	if b.zug <= 1: return ["Wer bei dir bleibt", "Vögel auf Pirmin geben am Zugende Deckung. Umsetzen kannst du jeden Zug einen, mehr nur mit Karten.", a.held.mitte(), 150.0]
	if b.zug == 2 and b.h.umgesetzt == 0: return ["Auf eine Karte", Sprache.f("Setz einen Vogel auf eine Handkarte. Sie bleibt liegen und wird stärker, solange er darauf sitzt. %s", ziehen), Vector2(640, 716), 0.0]
	if b.zug == 3 and b.h.umgesetzt == 0: return ["In den Käfig", Sprache.f("Hier wird ein Vogel jeden Zug stärker, hilft aber nicht. Holst du einen heraus, kommen alle auf einmal. %s", ziehen), _kaefig, 66.0]
	if not fangbar().is_empty(): return ["Käfig zu", Sprache.f("Wer kaum noch Leben hat, passt in den Käfig. Dort bleibt er den ganzen Abstieg und schlägt für dich zu. Er frisst aber auch. %s.", ("Klick auf den Käfig" if Eingabe.maus else Sprache.f("Fangen: %s", Eingabe.name_von("arm")))), a._armort(), 52.0]
	if b.zug in [4, 5]: return [Sprache.t("Sieh dich um"), (Sprache.t("Zeig auf Gegner, Vögel oder Pirmin") if Eingabe.maus else Sprache.t("Drück nach oben und wähle Gegner, Vögel oder Pirmin")) + Sprache.t(". Alles hier erklärt sich selbst, wenn du es ansiehst."), a.held.mitte(), 0.0]
	return []
