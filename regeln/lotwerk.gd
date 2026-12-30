class_name Lotwerk
extends Wirkung
## Was Hedwigs Karten, Schichten und Relikte ausloesen. Aufbau wie in wirkung.gd, die Regeln dahinter stehen in mass.gd.

# --- Mass ---
func w_soll(t: Array, w: Dictionary, _i: int) -> void: soll_plus(_v(t, 1, w))
func w_soll_weg(t: Array, w: Dictionary, _i: int) -> void: soll_plus(-_v(t, 1, w))
## ["landet", Wirkung]: nur wenn diese Karte eine Punktlandung ist
func w_landet(t: Array, w: Dictionary, i: int) -> void: if landet: _tu(t[1], w, i)
func w_krumme_sieben(t: Array, w: Dictionary, i: int) -> void:
	if not landet: treffe(i, _v(t, 1, w))
	else: for k in lebende(): treffe(k, _v(t, 1, w))
func w_je_zahl_deckung(t: Array, w: Dictionary, _i: int) -> void: decke(bezahlt * _v(t, 1, w))
func w_rest_verwerten(t: Array, w: Dictionary, _i: int) -> void: decke(int(h.licht) * _v(t, 1, w))
func w_quersumme(t: Array, w: Dictionary, i: int) -> void: treffe(i, gelegt() + _v(t, 1, w))
func w_schlussrechnung(t: Array, w: Dictionary, _i: int) -> void: var n := _v(t, 1, w) + _v(t, 2, w) * int(h.landungen); for k in lebende(): treffe(k, n)
func w_sicher(t: Array, w: Dictionary, _i: int) -> void: h.sicher += _v(t, 1, w); e("sicher")
## Das naechste Soll gilt schon jetzt, das jetzige kommt danach
func w_vorgezogen(_t: Array, _w: Dictionary, _i: int) -> void: if misst(): var jetzt_: int = h.soll; soll_plus(int(h.soll_dann) - jetzt_); h.soll_dann = jetzt_
func w_morgen_soll(t: Array, w: Dictionary, _i: int) -> void: h.morgen_soll += _v(t, 1, w)
## Fehlt am Zugende hoechstens so viel
func w_knapp(t: Array, w: Dictionary, i: int) -> void: if h.licht > 0 and h.licht <= int(t[1]): _tu(t[2], w, i)

# --- Peilung ---
## Zweimal hintereinander gepeilt ist einmal weiter gepeilt
func w_peilung(t: Array, w: Dictionary, i: int) -> void:
	var n := _v(t, 1, w)
	if not wahl.is_empty() and wahl[-1].was == "peilung" and not wahl[-1].offen: wahl[-1] = wahl[-1].merged({"n": wahl[-1].n + n}, true)
	else: _frage("peilung", n, w, i)
func w_wenn_offen(t: Array, w: Dictionary, i: int) -> void: if offen() > 0: _tu(t[1], w, i)
func w_abgreifen(t: Array, w: Dictionary, _i: int) -> void: var n := _v(t, 1, w) + (_v(t, 2, w) if offen() > 0 else 0); ziehe(n)
func w_vorausberechnet(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * obere_zahl())
func w_lot_haengt(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * obere_zahl())
func w_vormerken(t: Array, w: Dictionary, i: int) -> void: _frage("vormerken", _v(t, 1, w), w, i)
func w_kreuzblick(t: Array, w: Dictionary, i: int) -> void: for q in 1 + mini(offen(), _v(t, 2, w)): treffe(i, _v(t, 1, w))
func w_vorgriff(t: Array, w: Dictionary, _i: int) -> void:
	for q in _v(t, 1, w):
		if hand.size() >= HAND_MAX: return
		var vor := hand.size(); ziehe(1)
		if hand.size() == vor + 1 and not Blatt.hindernis(hand[-1].id): hand[-1] = hand[-1].duplicate(); hand[-1]["geschenkt"] = true; e("hand_neu")
func w_obenauf_hand(t: Array, w: Dictionary, i: int) -> void: _frage("obenauf_hand", _v(t, 1, w), w, i)
func w_obenauf_ablage(t: Array, w: Dictionary, i: int) -> void: _frage("obenauf_ablage", _v(t, 1, w), w, i)
func w_fluchtlinie(t: Array, w: Dictionary, _i: int) -> void: var n := _v(t, 1, w) + _v(t, 2, w) * offen(); for k in lebende(): treffe(k, n)
func w_dreimal_gemessen(t: Array, w: Dictionary, i: int) -> void: for q in _v(t, 2, w): treffe(i, _v(t, 1, w) + obere_zahl())
func w_vorschuss(_t: Array, _w: Dictionary, _i: int) -> void: if offen() > 0 and hand.size() < HAND_MAX: var n := obere_zahl(); ziehe(1); soll_plus(n)

# --- Festpunkte ---
func w_fest(t: Array, w: Dictionary, i: int) -> void: festpunkt(i, _v(t, 1, w))
func w_fest_alle(t: Array, w: Dictionary, _i: int) -> void: for k in lebende(): festpunkt(k, _v(t, 1, w))
func w_fest_wenigste(t: Array, w: Dictionary, _i: int) -> void:
	for q in _v(t, 1, w):
		var b := -1; for k in lebende(): if b < 0 or gegner[k].fest < gegner[b].fest: b = k
		festpunkt(b, 1)
func w_hier_nach_dort(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + (_v(t, 2, w) if lebt(i) and gegner[i].fest > 0 else 0))
func w_toter_winkel(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * alle_festpunkte())
func w_dreiecksnetz(t: Array, w: Dictionary, _i: int) -> void: for k in markierte(): schade(k, _v(t, 1, w) * int(gegner[k].fest))
func w_umstecken(_t: Array, _w: Dictionary, i: int) -> void: if lebt(i): festpunkt(i, _staerkste_marke() - int(gegner[i].fest))
func _staerkste_marke() -> int:
	var n := 0; for k in lebende(): n = maxi(n, gegner[k].fest)
	return n
func w_nachziehen(_t: Array, _w: Dictionary, i: int) -> void: if lebt(i): festpunkt(i, gegner[i].fest)
func w_rueckblick(t: Array, w: Dictionary, i: int) -> void: if lebt(i): treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(gegner[i].fest))
func w_schlusspunkt(t: Array, w: Dictionary, _i: int) -> void:
	var n := _staerkste_marke(); if n == 0: return
	for k in lebende(): gegner[k].fest = 0
	e("gezogene_punkte", {"n": n}); schade_alle(n * _v(t, 1, w))
func w_winkelmass(t: Array, w: Dictionary, i: int) -> void: if lebt(i): soll_plus(_v(t, 1, w) * int(gegner[i].fest))
func w_abrechnung(t: Array, w: Dictionary, _i: int) -> void: var n := gelegt() + _v(t, 1, w); for k in markierte(): schade(k, n)
func w_durchblick(t: Array, w: Dictionary, _i: int) -> void: var n := _v(t, 1, w) + _v(t, 2, w) * offen(); for k in markierte(): schade(k, n)
## Schaden an jedem Markierten, der Zahl nach
func w_marken_schaden(t: Array, w: Dictionary, _i: int) -> void: for k in markierte(): schade(k, _v(t, 1, w))

# --- Abweichung ---
func w_abweichung(t: Array, w: Dictionary, _i: int) -> void: abweichung(_v(t, 1, w))
func w_schiefes_lot(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(h.abweichung))
func w_haengt_schief(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * int(h.abweichung))
# --- Relikte, Traenke, Geaeder ---
func w_erster_fest(t: Array, w: Dictionary, i: int) -> void: if zaehl.angriffe == 1: festpunkt(i, _v(t, 1, w))
## Festpunkte auf den Gegner mit dem meisten Leben
func w_fest_narbe(t: Array, w: Dictionary, _i: int) -> void:
	var b := -1; for k in lebende(): if b < 0 or gegner[k].leben > gegner[b].leben: b = k
	festpunkt(b, _v(t, 1, w))
func w_je_landung(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w) + _v(t, 2, w) * int(h.landungen))
func w_offen_schaden(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w) + _v(t, 2, w) * offen())

# --- Legendaere Karten ---
func w_nullpunkt(t: Array, w: Dictionary, _i: int) -> void: if h.nullpunkt == 0: h.nullpunkt = 1; soll_plus(_v(t, 1, w))
func w_grosses_lot(t: Array, w: Dictionary, i: int) -> void: treffe(i, mini(int(h.soll) * _v(t, 1, w), _v(t, 2, w)))
func w_offenlegen(t: Array, w: Dictionary, _i: int) -> void: h.offene = maxi(h.offene, mini(_v(t, 1, w), zieh.size())); e("offengelegt")
