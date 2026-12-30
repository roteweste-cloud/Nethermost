class_name Vogelwerk
extends Lotwerk
## Was Pirmins Karten, Schichten und Relikte ausloesen. Aufbau wie in wirkung.gd, die Regeln dahinter stehen in schwarm.gd.

# --- Schwarm ---
## ["vogel", Zahl, Kraft]
func w_vogel(t: Array, w: Dictionary, _i: int) -> void: for q in _v(t, 1, w): neuer_vogel(_v(t, 2, w, VOGEL_KRAFT))
func w_nestling(t: Array, w: Dictionary, _i: int) -> void: for q in _v(t, 1, w): neuer_vogel(_v(t, 2, w, VOGEL_KRAFT), KAEFIG)
func w_futter(t: Array, w: Dictionary, _i: int) -> void: staerke_vogel(schwaechster(range(voegel.size())), _v(t, 1, w))
func w_futter_alle(t: Array, w: Dictionary, _i: int) -> void: for v in voegel.size(): staerke_vogel(v, _v(t, 1, w))
func w_alle_auf(_t: Array, _w: Dictionary, i: int) -> void: for v in draussen(): setze(v, i)
## Alle auf dem Ziel picken sofort
func w_picke_ziel(t: Array, w: Dictionary, i: int) -> void: for v in auf(i) if i >= 0 else []: picke(v, _v(t, 1, w, 1))
func w_picke_alle(t: Array, w: Dictionary, _i: int) -> void: for v in voegel.size(): picke(v, _v(t, 1, w, 1))
func w_schnabel(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * zahl_auf(i))
func w_federkleid(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * zahl_auf(PIRMIN))
func w_geflatter(t: Array, w: Dictionary, _i: int) -> void: var n := _v(t, 1, w) + _v(t, 2, w) * voegel.size(); for k in lebende(): treffe(k, n)
## Jeder Vogel pickt das Ziel, egal wo er sitzt. Nur aus dem Kaefig kommt keiner heran
func w_alle_mann(_t: Array, _w: Dictionary, i: int) -> void: for v in draussen(): _pick(v, i)
func w_himmel_voll(_t: Array, _w: Dictionary, _i: int) -> void: for k in lebende(): for v in draussen(): _pick(v, k)
func w_schatten(t: Array, w: Dictionary, _i: int) -> void: for k in lebende(): if zahl_auf(k) > 0: _auf(k, "blendung", _v(t, 1, w))
func w_alte_freunde(t: Array, w: Dictionary, i: int) -> void: var v := staerkster(range(voegel.size())); if v >= 0: treffe(i, int(voegel[v].kraft) * _v(t, 1, w))

# --- Lockruf ---
func w_lockruf(t: Array, w: Dictionary, _i: int) -> void: mehr_fluege(_v(t, 1, w))
## Er schlaegt hier und dort zu, der staerkste Vogel kommt mit
func w_hin_und_her(t: Array, w: Dictionary, i: int) -> void:
	treffe(i, _v(t, 1, w)); var b := i; for k in lebende(): if k != i: b = k; break
	treffe(b, _v(t, 1, w)); var v := staerkster(draussen()); if v >= 0 and ausgang == "": setze(v, i if lebt(i) else b)
func w_abflug(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(h.umgesetzt))
func w_landeplatz(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * int(h.umgesetzt))
func w_scheuche(_t: Array, _w: Dictionary, i: int) -> void: for v in auf(i): setze(v, PIRMIN)
func w_zugvoegel(t: Array, w: Dictionary, _i: int) -> void: ziehe(mini(int(h.umgesetzt), _v(t, 1, w)))
func w_durcheinander(_t: Array, _w: Dictionary, _i: int) -> void: for v in draussen(): setze(v, zufallsziel())
func w_abloesung(_t: Array, _w: Dictionary, i: int) -> void:
	var hin := auf(PIRMIN); var her := draussen().filter(func(v: int) -> bool: return voegel[v].ort >= 0)
	for v: int in her: setze(v, PIRMIN)
	for v in hin: setze(v, i)
func w_kunstflug(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(zaehl.get("umgesetzt", 0)))
## ["umgesetzt_ab", 2, Wirkung]: ab so vielen in diesem Zug
func w_umgesetzt_ab(t: Array, w: Dictionary, i: int) -> void: if h.umgesetzt >= int(t[1]): _tu(t[2], w, i)
## Landet ein Vogel, wo schon einer sitzt (menge = wie viele schon da waren)
func w_formation(t: Array, w: Dictionary, i: int) -> void: if int(w.menge) > 0: schade(i, _v(t, 1, w))
func w_schwarmflug(t: Array, w: Dictionary, i: int) -> void:
	for v in draussen(): if voegel[v].ort != i and lebt(i): setze(v, i); picke(v, _v(t, 1, w))

# --- Kaefig ---
func w_reife(t: Array, w: Dictionary, _i: int) -> void: reife(_v(t, 1, w))
func w_tuer_auf(t: Array, w: Dictionary, i: int) -> void: oeffne(i, _v(t, 1, w))
func w_losgelassen(t: Array, w: Dictionary, _i: int) -> void: oeffne(VERTEILT, _v(t, 1, w))
func w_gitterstab(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * zahl_auf(KAEFIG))
func w_hinter_gittern(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * zahl_auf(KAEFIG))
func w_nach_hause(_t: Array, _w: Dictionary, _i: int) -> void:
	var l := draussen(); l.sort_custom(func(a: int, b: int) -> bool: return voegel[a].kraft > voegel[b].kraft); for v in l: setze(v, KAEFIG)
func w_freigang(t: Array, w: Dictionary, _i: int) -> void: decke(oeffne(PIRMIN).size() * _v(t, 1, w))
func w_kaefig_deckung(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) * zahl_auf(KAEFIG))
func w_kaefig_schaden(t: Array, w: Dictionary, _i: int) -> void: for v in auf(KAEFIG): schade(zufallsziel(), _v(t, 1, w))
func w_mauser(_t: Array, _w: Dictionary, _i: int) -> void: var v := staerkster(auf(KAEFIG)); if v >= 0: staerke_vogel(v, int(voegel[v].kraft))
func w_ausbruch(_t: Array, _w: Dictionary, _i: int) -> void:
	var l := oeffne(VERTEILT); for k in lebende(): for v in l: _pick(v, k)
func w_grosse_pause(_t: Array, _w: Dictionary, _i: int) -> void: reife(h.umgesetzt)
func w_kaefig_leer(t: Array, w: Dictionary, i: int) -> void: if zahl_auf(KAEFIG) == 0: _tu(t[1], w, i)
func w_kaefig_voll(t: Array, w: Dictionary, i: int) -> void: if zahl_auf(KAEFIG) >= int(t[1]): _tu(t[2], w, i)
func w_auf_pirmin(t: Array, w: Dictionary, i: int) -> void: if zahl_auf(PIRMIN) >= int(t[1]): _tu(t[2], w, i)
func w_flug_uebrig(t: Array, w: Dictionary, i: int) -> void: if h.fluege > 0: _tu(t[1], w, i)
## Zu Kampfbeginn sitzt der staerkste oder schwaechste schon im Kaefig
func w_frueh_rein(t: Array, w: Dictionary, _i: int) -> void:
	var l := draussen(); var v := staerkster(l) if t[1] == "stark" else schwaechster(l); if v < 0 or kaefig_platz() <= 0: return
	_lege(v, KAEFIG); staerke_vogel(v, _v(t, 2, w))

# --- Gefangene ---
func w_fuetterung(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * gefangen.size())
func w_los_fass(_t: Array, _w: Dictionary, i: int) -> void:
	for g: Dictionary in gefangen: if ausgang == "": var z_ := i if lebt(i) else lebende()[0]; e("biss", {"wer": g.id, "ziel": z_}); schade(z_, bisswert(g))
func w_koeder(t: Array, w: Dictionary, _i: int) -> void: h.koeder = maxi(h.koeder, _v(t, 1, w)); e("koeder")
func w_freilassen(t: Array, w: Dictionary, _i: int) -> void: if lass_frei(): schade_alle(_v(t, 1, w))

# --- Legendaere Karten ---
## Der neunte passt immer noch dazu. Ist er schon da, wird er staerker
func w_neunter_vogel(t: Array, w: Dictionary, _i: int) -> void:
	if held != "pirmin": return
	var v := -1; for q in voegel.size(): if voegel[q].wer == NEUNTER: v = q
	if v >= 0: staerke_vogel(v, _v(t, 1, w))
	else: v = voegel.size(); voegel.append({"wer": NEUNTER, "kraft": _v(t, 1, w), "ort": PIRMIN, "karte": 0}); zaehl["voegel_hoch"] = maxi(int(zaehl.get("voegel_hoch", 0)), voegel.size()); e("neuer_vogel", {"vogel": v}); loese("neuer_vogel", -1, voegel.size())
	for k in lebende(): _pick(v, k)
func w_freiheit(t: Array, w: Dictionary, i: int) -> void:
	for v in auf(KAEFIG): staerke_vogel(v, mini(int(voegel[v].kraft), _v(t, 1, w)))
	oeffne(i, 1)
