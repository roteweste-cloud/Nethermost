class_name Wirkung
extends Schwarm
## Alle Wirkungen, die Karten, Schichten und Relikte ausloesen. Jede heisst w_<name> und bekommt
## t = [Name, Werte ...], w = die Werte der Karte (ein Text in t ist ein Verweis auf w), i = Ziel.

func _v(t: Array, k: int, w: Dictionary, sonst := 0) -> int:
	if t.size() <= k: return sonst
	return int(w[t[k]]) if t[k] is String else int(t[k])

# --- Allgemein ---
func w_schaden(t: Array, w: Dictionary, i: int) -> void: for k in _v(t, 2, w, 1): treffe(i, _v(t, 1, w))
func w_schaden_alle(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w))
func w_deckung(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w))
func w_ziehen(t: Array, w: Dictionary, _i: int) -> void: ziehe(_v(t, 1, w))
func w_licht(t: Array, w: Dictionary, _i: int) -> void: mehr_licht(_v(t, 1, w))
func w_wucht(t: Array, w: Dictionary, _i: int) -> void: h.wucht += _v(t, 1, w); e("wucht", {"n": _v(t, 1, w)})
func w_heilen(t: Array, w: Dictionary, _i: int) -> void: heile(_v(t, 1, w))
func w_neue_hand(t: Array, w: Dictionary, _i: int) -> void: ablage.append_array(hand.map(func(k: Dictionary) -> Dictionary: return kalt(k)) if held == "pirmin" else hand); hand = []; e("hand_weg"); ziehe(_v(t, 1, w))
## ["schicht", Kennung, Wert]: wirkt bis zum Ende des Kampfes. Mehrere gleiche addieren sich.
func w_schicht(t: Array, w: Dictionary, _i: int) -> void:
	var id: String = t[1]; var neu := not schichten.has(id); schichten[id] = int(schichten.get(id, 0)) + _v(t, 2, w); zaehl.schichten_hoch = maxi(zaehl.schichten_hoch, schichten.size()); e("schicht", {"id": id, "n": schichten[id]})
	if neu: for q: Array in Blatt.SCHICHTEN[id].get("haken", []): haenge_an(q[0], q[1], id)

# --- Risse ---
func w_risse(t: Array, w: Dictionary, i: int) -> void: risse(i, _v(t, 1, w))
func w_risse_alle(t: Array, w: Dictionary, _i: int) -> void: risse_alle(_v(t, 1, w))
func w_bruch(t: Array, w: Dictionary, i: int) -> void: bruch(i, _v(t, 1, w))
func w_keil(_t: Array, _w: Dictionary, i: int) -> void: if lebt(i): risse(i, gegner[i].risse)
func w_nachsetzen(t: Array, w: Dictionary, i: int) -> void: if lebt(i): treffe(i, _v(t, 1, w) * (2 if gegner[i].risse >= _v(t, 2, w) else 1))
func w_absplittern(t: Array, w: Dictionary, i: int) -> void: decke(bruch(i, _v(t, 1, w)))
## Ab genug Rissen trifft derselbe Bruch alle Gegner
func w_bergschlag(t: Array, w: Dictionary, i: int) -> void:
	if not lebt(i): return
	var n: int = gegner[i].risse; var je := _v(t, 1, w)
	if n >= _v(t, 2, w): for k in lebende(): if k != i: schade(k, je * n)
	bruch(i, je)

# --- Stuetzen ---
func w_stuetze(t: Array, w: Dictionary, _i: int) -> void: for k in _v(t, 2, w, 1): stuetze(_v(t, 1, w))
func w_staerke(t: Array, w: Dictionary, _i: int) -> void: staerke_stuetzen(_v(t, 1, w))
func w_rauben(t: Array, w: Dictionary, _i: int) -> void:
	if stuetzen.is_empty(): return
	var k := staerkste(); var n := (stuetzen[k] + _v(t, 1, w)) * stuetzen.size(); entferne_stuetze(k, "geraubt"); schade_alle(n)
func w_einsturz(t: Array, w: Dictionary, _i: int) -> void:
	var n := summe_stuetzen() * _v(t, 1, w)
	while not stuetzen.is_empty(): entferne_stuetze(stuetzen.size() - 1, "geraubt")      # dabei kann ein Gegner fallen und im Sterben noch zuschlagen
	schade_alle(n)
func w_schulterstoss(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * stuetzen.size())
func w_gewoelbe(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 2, w) if stuetzen.size() >= 3 else _v(t, 1, w))
func w_widerlager(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w) * stuetzen.size())

# --- Staub ---
func w_staub_ablage(t: Array, w: Dictionary, _i: int) -> void: staub_ablage(_v(t, 1, w))
func w_staub_hand(t: Array, w: Dictionary, _i: int) -> void: staub_hand(_v(t, 1, w))
func w_staub_zieh(t: Array, w: Dictionary, _i: int) -> void:
	for k in _v(t, 1, w): zieh.insert(z.randi_range(0, zieh.size()), STAUB)
func w_wetterzug(t: Array, w: Dictionary, _i: int) -> void:
	var n := ziehe(_v(t, 1, w)); while n > 0 and ausgang == "": n = ziehe(n)
func w_schlagwetter(t: Array, w: Dictionary, _i: int) -> void: var n := verpuffe(); schade_alle(_v(t, 1, w) * n * n)
## Zuendet auch den Staub in der Ablage
func w_kette(t: Array, w: Dictionary, _i: int) -> void:
	var n := staub_in(ablage); ablage = ohne_staub(ablage); n += verpuffe(); schade_alle(_v(t, 1, w) * n * n)
func w_staubtuch(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * staub_in(hand))
func w_funken(t: Array, w: Dictionary, i: int) -> void: for k in 1 + staub_in(hand): treffe(i, _v(t, 1, w))
func w_auskehren(_t: Array, _w: Dictionary, _i: int) -> void: ziehe(verpuffe())
func w_kanarie(t: Array, w: Dictionary, _i: int) -> void: if staub_in(hand) >= 2: w_licht(t, w, -1)
func w_halstuch(_t: Array, w: Dictionary, _i: int) -> void: if w.menge == 1: ziehe(1)

# --- Bruecken ---
func w_setzriss(t: Array, w: Dictionary, _i: int) -> void: risse_alle(_v(t, 1, w) * stuetzen.size())
func w_verdaemmen(t: Array, w: Dictionary, _i: int) -> void:
	var n := verpuffe() * _v(t, 1, w); if n <= 0: return
	if stuetzen.is_empty(): stuetze(n)
	else: staerke_stuetzen(n)
	schade_alle(n)
func w_bohrmehl(_t: Array, w: Dictionary, _i: int) -> void: decke(int(w.menge) * int(w.x)); staub_hand(int(w.menge) * int(w.x) / 3)
func w_sprengloch(t: Array, w: Dictionary, i: int) -> void: risse(i, verpuffe() * _v(t, 1, w)); bruch(i, _v(t, 2, w))

# --- Relikte ---
func w_schleifstein(t: Array, w: Dictionary, i: int) -> void: if zaehl.angriffe % _v(t, 1, w) == 0: schade(i, _v(t, 2, w) + h.wucht)
func w_jeder_dritte(t: Array, w: Dictionary, _i: int) -> void: if zug % 3 == 0: w_licht(t, w, -1)

# --- Geaeder und Patina ---
func w_erster_risse(t: Array, w: Dictionary, i: int) -> void: if zaehl.angriffe == 1: risse(i, _v(t, 1, w))
func w_erster_schaden(t: Array, w: Dictionary, i: int) -> void: if zaehl.angriffe == 1: schade(i, _v(t, 1, w))
func w_erster_muerbe(t: Array, w: Dictionary, i: int) -> void: if zaehl.angriffe == 1: _auf(i, "muerbe", _v(t, 1, w))
func w_blendung_stark(t: Array, w: Dictionary, _i: int) -> void:
	var b := -1
	for k in lebende(): if b < 0 or gegner[k].leben > gegner[b].leben: b = k
	if b >= 0: _auf(b, "blendung", _v(t, 1, w))
func w_schutt_ablage(t: Array, w: Dictionary, _i: int) -> void: schutt_ablage(_v(t, 1, w))
func w_erster_gegen(t: Array, w: Dictionary, i: int) -> void: if zaehl.treffer_genommen == 1: schade(i, _v(t, 1, w))
func w_nachhall(t: Array, w: Dictionary, _i: int) -> void: if int(w.menge) >= _v(t, 1, w): ziehe(1)
## Risse auf den Gegner mit dem meisten Leben
func w_narbe(t: Array, w: Dictionary, _i: int) -> void:
	var b := -1
	for k in lebende(): if b < 0 or gegner[k].leben > gegner[b].leben: b = k
	if b >= 0: risse(b, _v(t, 1, w))
func w_spaene(t: Array, w: Dictionary, _i: int) -> void: schade(zufallsziel(), _v(t, 1, w))
func w_nase(t: Array, w: Dictionary, _i: int) -> void: if zaehl.staub_kampf == 1: w_licht(t, w, -1)
func w_filter(t: Array, w: Dictionary, _i: int) -> void: decke(int(w.menge) * _v(t, 1, w))
func w_russmantel(t: Array, w: Dictionary, _i: int) -> void: decke(staub_in(hand) * _v(t, 1, w))
func w_nackt(t: Array, w: Dictionary, _i: int) -> void: if h.deckung == 0: decke(_v(t, 1, w))

# --- Bedingte Wirkungen: ["je", 3, Wirkung] bei jedem dritten Mal, ["ab", 3, Wirkung] ab 3, ["genau", 3, Wirkung] beim dritten Mal ---
func _tu(t: Array, w: Dictionary, i: int) -> void: call("w_" + t[0], t, w, i)
func w_je(t: Array, w: Dictionary, i: int) -> void: if int(w.menge) > 0 and int(w.menge) % int(t[1]) == 0: _tu(t[2], w, i)
func w_ab(t: Array, w: Dictionary, i: int) -> void: if int(w.menge) >= int(t[1]): _tu(t[2], w, i)
func w_genau(t: Array, w: Dictionary, i: int) -> void: if int(w.menge) == int(t[1]): _tu(t[2], w, i)
func w_zug_je(t: Array, w: Dictionary, i: int) -> void: if zug % int(t[1]) == 0: _tu(t[2], w, i)
func w_zug_genau(t: Array, w: Dictionary, i: int) -> void: if zug == int(t[1]): _tu(t[2], w, i)
func w_zug_bis(t: Array, w: Dictionary, i: int) -> void: if zug <= int(t[1]): _tu(t[2], w, i)
func w_wenn(t: Array, w: Dictionary, i: int) -> void: if gilt(t[1]): _tu(t[2], w, i)
func gilt(was: String) -> bool:
	match was:
		"halb": return h.leben * 2 <= h.max
		"leere_hand": return hand.is_empty()
		"angriff1": return zaehl.angriffe_zug == 1
		"drei_stuetzen": return stuetzen.size() >= 3
		"gross": return m("gross", false)
		"licht_uebrig": return h.licht > 0
		"drei_heiss": return heisse() >= 3
		"drei_meiler": return meiler.size() >= 3
		"rauch4": return h.rauch >= 4
	push_error("Unbekannte Bedingung " + was); return false

# --- Fuer alle Figuren: Zustaende, Tempo, Vorrat ---
func w_treffer_alle(t: Array, w: Dictionary, _i: int) -> void: for q in _v(t, 2, w, 1): for k in lebende(): treffe(k, _v(t, 1, w))
func w_schade(t: Array, w: Dictionary, i: int) -> void: schade(i, _v(t, 1, w))
func _auf(i: int, was: String, n: int) -> void:
	for k in ([i] if i >= 0 else lebende()): if lebt(k): gegner[k][was] += n; e("gegner_zustand", {"ziel": k, "was": was, "n": n})
func w_g_muerbe(t: Array, w: Dictionary, i: int) -> void: _auf(i, "muerbe", _v(t, 1, w))
func w_g_blendung(t: Array, w: Dictionary, i: int) -> void: _auf(i, "blendung", _v(t, 1, w))
func w_g_starr(t: Array, w: Dictionary, i: int) -> void: _auf(i, "starr", _v(t, 1, w))
func w_wucht_zug(t: Array, w: Dictionary, _i: int) -> void: h.wucht_zug += _v(t, 1, w); e("wucht", {"n": _v(t, 1, w)})
func w_echo(t: Array, w: Dictionary, _i: int) -> void: h.echo += _v(t, 1, w, 1); e("echo")
func w_wachsam(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + (_v(t, 2, w) if greift_an() else 0))
func greift_an() -> bool:
	for k in lebende(): if gegner[k].starr == 0 and gegner[k].absicht != "" and tun_von(k).any(func(t: Array) -> bool: return t[0] in Gegner.HIEBE): return true
	return false
func w_morgen(t: Array, w: Dictionary, _i: int) -> void: h.morgen_licht += _v(t, 1, w); h.morgen_karten += _v(t, 2, w)
func w_ausnutzen(t: Array, w: Dictionary, i: int) -> void:
	if not lebt(i): return
	var gut: bool = gegner[i].muerbe > 0 or gegner[i].blendung > 0; treffe(i, _v(t, 1, w)); if gut and ausgang == "": w_licht(["licht", 1], w, -1); ziehe(1)
func w_alles_schaden(t: Array, w: Dictionary, i: int) -> void: var n: int = ceili(h.licht / float(lichtwert())); h.licht = 0; for k in n: treffe(i, _v(t, 1, w))
func w_alles_deckung(t: Array, w: Dictionary, _i: int) -> void: var n: int = ceili(h.licht / float(lichtwert())); h.licht = 0; decke(n * _v(t, 1, w))
func w_hinterhalt(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) * (2 if gespielt == 1 else 1))
func w_schlussakkord(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * maxi(gespielt - 1, 0))
func w_lehrgeld(t: Array, w: Dictionary, i: int) -> void:
	if not lebt(i): return
	treffe(i, _v(t, 1, w)); if not lebt(i): w_beute(["beute", _v(t, 2, w)], w, i)
func w_beute(t: Array, w: Dictionary, _i: int) -> void: h.beute += _v(t, 1, w); e("beute", {"n": _v(t, 1, w)})
## Eigenes Blut kostet nie das letzte Leben
func w_aderlass(t: Array, w: Dictionary, _i: int) -> void: verliere(mini(_v(t, 1, w), h.leben - 1))
func _neue_nr() -> int: frische_nr += 1; return frische_nr
func gib_karte(k: Dictionary) -> void: (hand if hand.size() < HAND_MAX else ablage).append(k); e("bekommen", {"karte": k})
func w_zwilling(_t: Array, _w: Dictionary, _i: int) -> void:
	if letzte.is_empty(): return
	var k := kalt(letzte).duplicate(); k.nr = _neue_nr(); k["frei"] = true; k["praeg"] = 0; gib_karte(k)
func w_losglueck(t: Array, w: Dictionary, _i: int) -> void:
	var l := Blatt.pool("", held).filter(func(id: String) -> bool: return not Blatt.schafft(id)); for q in _v(t, 1, w): var k := Blatt.neu(l[z.randi_range(0, l.size() - 1)], _neue_nr()); k["frei"] = true; gib_karte(k)
func w_schaerfe_hand(_t: Array, _w: Dictionary, _i: int) -> void:
	for n in hand.size(): if not Blatt.hindernis(hand[n].id): hand[n] = hand[n].duplicate(); hand[n].plus = true
	e("hand_neu")
func w_hand_frei(_t: Array, _w: Dictionary, _i: int) -> void:
	var l := []; for n in hand.size(): if Blatt.kosten(hand[n]) > 0: l.append(n)
	if not l.is_empty(): var n: int = l[z.randi_range(0, l.size() - 1)]; hand[n] = hand[n].duplicate(); hand[n]["frei"] = true; e("hand_neu")

# --- Auswahl: Die Spielerin sucht aus. Die Karte wird erst ganz abgehandelt, dann oeffnet kampf.gd die Auswahl. ---
## dann = Wirkungen nach der Antwort, ader = nur Karten dieser Ader ("" = alle)
func _frage(was: String, n: int, w: Dictionary, i: int, dann := [], ader := "") -> void: wahl.append({"was": was, "n": n, "w": w, "ziel": i, "dann": dann, "ader": ader, "offen": false})
func w_vorausschau(t: Array, w: Dictionary, i: int) -> void: _frage("vorausschau", _v(t, 1, w), w, i)
func w_entdecke(t: Array, w: Dictionary, i: int) -> void: _frage("entdecken", 1, w, i, [], t[1])
func w_erinnere(t: Array, w: Dictionary, i: int) -> void: _frage("ablage", _v(t, 1, w), w, i)
func w_suche(t: Array, w: Dictionary, i: int) -> void: _frage("zieh", _v(t, 1, w), w, i)
func w_verbrauche(t: Array, w: Dictionary, i: int) -> void: _frage("verbrauche_hand", _v(t, 1, w), w, i, t[2] if t.size() > 2 else [])
func w_kopiere(t: Array, w: Dictionary, i: int) -> void: _frage("kopiere_hand", _v(t, 1, w), w, i)
func w_spanne(t: Array, w: Dictionary, i: int) -> void: _frage("einspannen", _v(t, 1, w), w, i)
## Folge einer Auswahl: Deckung, wenn ein Hindernis dabei war
func w_deckung_last(t: Array, w: Dictionary, _i: int) -> void: if int(w.get("last", 0)) > 0: decke(_v(t, 1, w))
## Aller Staub auf der Hand verpufft, je Staub Deckung
func w_asche(t: Array, w: Dictionary, _i: int) -> void: decke(verpuffe() * _v(t, 1, w))
func w_schuld(t: Array, w: Dictionary, _i: int) -> void: verliere(_v(t, 1, w))
func w_max(t: Array, w: Dictionary, _i: int) -> void: h.max += _v(t, 1, w); heile(_v(t, 1, w))
func w_heile_p(t: Array, w: Dictionary, _i: int) -> void: heile(h.max * _v(t, 1, w) / 100)
func w_geist(_t: Array, _w: Dictionary, _i: int) -> void: h.geist = 1; e("geist")
func w_reinige(_t: Array, _w: Dictionary, _i: int) -> void:
	for n: String in ["muerbe", "blendung", "klamm", "dunkel", "zehrung", "frost", "rost"]: h[n] = 0
	e("gereinigt")
func _setze_mod(n: String, v: Variant) -> void: mod = mod.duplicate(); mod[n] = v
func w_schutt_zieh(t: Array, w: Dictionary, _i: int) -> void: for q in _v(t, 1, w): zieh.insert(z.randi_range(0, zieh.size()), SCHUTT)
func w_zustand(t: Array, w: Dictionary, _i: int) -> void: h[t[1]] += _v(t, 2, w); e("zustand", {"was": t[1], "n": _v(t, 2, w)})
func w_spare_licht(t: Array, w: Dictionary, _i: int) -> void: if h.licht > 0: h.morgen_licht += _v(t, 1, w)

# --- Weitere Risse, Stuetzen, Staub ---
func w_teilbruch(t: Array, w: Dictionary, i: int) -> void: bruch(i, _v(t, 1, w), 50)
func w_kernriss(t: Array, w: Dictionary, i: int) -> void: if lebt(i): schade(i, _v(t, 1, w) * int(gegner[i].risse))
func w_ausbreiten(_t: Array, _w: Dictionary, i: int) -> void:
	if lebt(i): var n: int = gegner[i].risse; for k in lebende(): if k != i: risse(k, n)
## Der Gegner mit den meisten Rissen nimmt halb so viel Schaden, wie er Risse hat
func w_nachgeben(_t: Array, w: Dictionary, _i: int) -> void:
	var b := -1; for k in lebende(): if b < 0 or gegner[k].risse > gegner[b].risse: b = k
	if b >= 0: schade(b, int(gegner[b].risse) * int(w.x) / 2)
func w_balkenwurf(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + (0 if stuetzen.is_empty() else stuetzen[staerkste()]))
func w_umlegen(t: Array, w: Dictionary, _i: int) -> void:
	if stuetzen.is_empty(): return
	var k := schwaechste(); var n := stuetzen[k]; entferne_stuetze(k, "geraubt"); decke(n + _v(t, 1, w)); ziehe(1)
func w_flechtwerk(t: Array, w: Dictionary, _i: int) -> void: staerke_stuetzen(_v(t, 1, w) * stuetzen.size())
func w_bollwerk(_t: Array, _w: Dictionary, _i: int) -> void:
	for k in stuetzen.size(): stuetzen[k] *= 2
	if not stuetzen.is_empty(): e("stuetzen_staerker", {"n": summe_stuetzen() / 2})
func w_ramme(t: Array, w: Dictionary, i: int) -> void: for n: int in stuetzen.duplicate(): treffe(i, maxi(n * _v(t, 1, w) / 100, 1))
func w_staerke_schwaechste(t: Array, w: Dictionary, _i: int) -> void:
	if not stuetzen.is_empty(): var k := schwaechste(); stuetzen[k] += _v(t, 1, w); e("stuetze_staerker", {"platz": k, "n": _v(t, 1, w)})
func w_leim(t: Array, w: Dictionary, _i: int) -> void: _setze_mod("splittert_nie", true); staerke_stuetzen(_v(t, 1, w))
func w_harz(t: Array, w: Dictionary, _i: int) -> void:
	if stuetzen.is_empty(): stuetze(2 * _v(t, 1, w))
	else: staerke_stuetzen(_v(t, 1, w))
func w_flamme(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w)); if ausgang == "" and verpuffe(1) > 0: treffe(i, _v(t, 2, w))
func _hole_staub(l: Array) -> int:
	var n := mini(staub_in(l), HAND_MAX - hand.size()); for q in n: l.remove_at(l.rfind(STAUB)); hand.append(STAUB)
	return n
func w_einatmen(_t: Array, _w: Dictionary, _i: int) -> void: var n := _hole_staub(ablage); if n > 0: e("staub", {"n": n, "ort": "hand"})
func w_blasebalg(_t: Array, _w: Dictionary, _i: int) -> void: var n := _hole_staub(ablage) + _hole_staub(zieh); if n > 0: e("staub", {"n": n, "ort": "hand"})
func w_faust(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * staub_in(hand))
func w_staubteufel(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w) * staub_in(hand))
func w_grubenbrand(_t: Array, w: Dictionary, _i: int) -> void: staub_ablage(int(w.menge) / 2)
func w_je_staub_schaden(t: Array, w: Dictionary, _i: int) -> void: schade_alle(int(w.menge) * _v(t, 1, w))
func w_felsanker(t: Array, w: Dictionary, i: int) -> void: if lebt(i) and gegner[i].risse > 0: stuetze(mini(int(gegner[i].risse), _v(t, 1, w)))
func w_kerbschlag(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w)); risse(i, _v(t, 2, w) * stuetzen.size())
func w_russbalken(t: Array, w: Dictionary, _i: int) -> void: stuetze(_v(t, 1, w) + _v(t, 2, w) * staub_in(hand))
func w_sprengkammer(_t: Array, _w: Dictionary, _i: int) -> void:
	if stuetzen.is_empty(): return
	var k := staerkste(); var n := stuetzen[k]; entferne_stuetze(k, "geraubt"); schade_alle(n * (1 + verpuffe()))
func w_zuendriss(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w)); risse(i, _v(t, 2, w) * staub_in(hand))
func w_felsfaust(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + 2 * (h.wucht + h.wucht_zug))
func w_drei_kurz(t: Array, w: Dictionary, i: int) -> void: for q in 3: treffe(i, _v(t, 1, w))
# --- Felsarm ---
func w_stein(t: Array, w: Dictionary, _i: int) -> void: h.stein = clampi(h.stein + _v(t, 1, w), 0, STEIN_MAX); e("stein", {"n": _v(t, 1, w)})
func w_licht_voll(_t: Array, _w: Dictionary, _i: int) -> void: var n: int = maxi(h.lichtmax - h.licht, 0); h.licht += n; e("licht", {"n": n})
func w_nein(t: Array, w: Dictionary, _i: int) -> void: h.nein += _v(t, 1, w, 1); e("nein_bereit")
## Mit dem Kopf durch die Wand: Deckung zaehlt nicht
func w_kopf(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(h.stein), true)
func w_feierabend(t: Array, w: Dictionary, _i: int) -> void:
	for k in lebende(): if gegner[k].leben > _v(t, 1, w): return
	schluss_machen()
## Der Kampf ist vorbei, egal wie viel Leben noch da ist
func schluss_machen() -> void:
	for k in lebende(): gegner[k].leben = 0; zaehl.tot += 1; e("tot", {"ziel": k})
	ausgang = "sieg"; e("sieg")
func w_streichholz(_t: Array, _w: Dictionary, _i: int) -> void: if not m("waechter", false): schluss_machen()
func w_koenigswasser(t: Array, w: Dictionary, i: int) -> void: if lebt(i): var n: int = gegner[i].risse; bruch(i, _v(t, 1, w)); risse(i, n)

# --- Jost: Glut ---
func w_schuerhaken(t: Array, w: Dictionary, i: int) -> void:
	if stufe(jetzt) < WEISS: treffe(i, _v(t, 1, w))
	else: for k in lebende(): treffe(k, _v(t, 1, w))
func w_fache_an(t: Array, w: Dictionary, i: int) -> void: _frage("anfachen", _v(t, 1, w), w, i)
func w_fache_alle(t: Array, w: Dictionary, _i: int) -> void: for n in hand.size(): heize(n, _v(t, 1, w))
## Die kaelteste Karte, bei Gleichstand die aelteste
func w_fache_heisseste(t: Array, w: Dictionary, _i: int) -> void:
	var b := -1; for n in hand.size(): if _taugt("anfachen", hand[n]) and (b < 0 or stufe(hand[n]) < stufe(hand[b])): b = n
	if b >= 0: heize(b, _v(t, 1, w))
func w_nagel(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * heisse())
func w_ofentuer(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * heisse())
func w_funkenregen(t: Array, w: Dictionary, _i: int) -> void: var n := _v(t, 1, w) + _v(t, 2, w) * heisse(); for k in lebende(): treffe(k, n)
func w_zange(t: Array, w: Dictionary, i: int) -> void: _frage("zange", _v(t, 1, w), w, i)
func w_nachlegen(t: Array, w: Dictionary, _i: int) -> void:
	var vor := hand.map(func(k: Dictionary) -> int: return k.nr); ziehe(_v(t, 1, w)); for n in hand.size(): if not hand[n].nr in vor and not Blatt.hindernis(hand[n].id): heize(n, _v(t, 2, w))
func w_abschrecken(t: Array, w: Dictionary, i: int) -> void: _frage("abschrecken", _v(t, 1, w), w, i, [["je_stufe_deckung", t[2]]])
## w.stufen = wie heiss die ausgesuchten Karten zusammen waren
func w_je_stufe_deckung(t: Array, w: Dictionary, _i: int) -> void: decke(int(w.get("stufen", 0)) * _v(t, 1, w))
func w_amboss(t: Array, w: Dictionary, i: int) -> void: for q in 2 if stufe(jetzt) >= WEISS else 1: treffe(i, _v(t, 1, w))
func w_nicht_anfassen(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w) * weisse())
func w_geduld(t: Array, w: Dictionary, _i: int) -> void: if gespielt <= GEDULD_KARTEN: h.morgen_licht += _v(t, 1, w)
func w_funkenwasser(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w) * heisse())
# --- Jost: Meiler ---
func w_einlegen(t: Array, w: Dictionary, i: int) -> void: _frage("einlegen", _v(t, 1, w), w, i)
func w_erdmantel(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * meiler.size())
func w_meilerstoss(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * meiler.size())
func w_nachtwache(t: Array, w: Dictionary, _i: int) -> void:
	for q in _v(t, 1, w):
		if meiler_platz() <= 0: return
		for n in range(zieh.size() - 1, -1, -1): if not Blatt.hindernis(zieh[n].id): var k: Dictionary = zieh[n]; zieh.remove_at(n); schichte(k); break
func w_luftloch(t: Array, w: Dictionary, _i: int) -> void: meiler_reift(_v(t, 1, w))
func w_aufbrechen(_t: Array, _w: Dictionary, _i: int) -> void: meiler_reift(99)
func w_umstossen(t: Array, w: Dictionary, _i: int) -> void:
	var n := meiler.size(); if n == 0: return
	for q: Dictionary in meiler: ablage.append(kalt(q.karte))
	meiler = []; e("meiler_leer", {"n": n}); schade_alle(n * _v(t, 1, w))
func w_huette(t: Array, w: Dictionary, _i: int) -> void:
	for q in _v(t, 1, w):
		var l := []; for n in ablage.size(): if not Blatt.hindernis(ablage[n].id) and not ablage[n].nr in ruht: l.append(n)
		if l.is_empty() or meiler_platz() <= 0: return
		var n: int = l[z.randi_range(0, l.size() - 1)]; var k: Dictionary = ablage[n]; ablage.remove_at(n); schichte(k)
func w_langer_brand(t: Array, w: Dictionary, i: int) -> void: _frage("langer_brand", _v(t, 1, w), w, i)
func w_grasnarbe(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) * meiler.size())
func w_meisterstueck(t: Array, w: Dictionary, i: int) -> void: _frage("meisterstueck", _v(t, 1, w), w, i)
# --- Jost: Rauch ---
func w_rauch(t: Array, w: Dictionary, _i: int) -> void: rauch(_v(t, 1, w))
func w_husten(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_rauch_weg() * _v(t, 1, w))
func w_qualm(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(h.rauch))
func w_verbrenne(t: Array, w: Dictionary, i: int) -> void: _frage("verbrenne", _v(t, 1, w), w, i, t[2] if t.size() > 2 else [])
func w_nicht_sehe(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) * (2 if h.rauch >= _v(t, 2, w) else 1))
func w_aschehaufen(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(zaehl.get("verbrannt", 0)))
func w_rauch_doppelt(_t: Array, _w: Dictionary, _i: int) -> void: rauch(h.rauch)
func w_frische_luft(t: Array, w: Dictionary, _i: int) -> void: var n := _rauch_weg() / _v(t, 1, w) * _v(t, 2, w); if n > 0: h.licht += n; e("licht", {"n": n})
func w_stickluft(t: Array, w: Dictionary, i: int) -> void: schade(i, _v(t, 1, w) * int(h.rauch))
func w_schwefel(t: Array, w: Dictionary, _i: int) -> void: schade_alle(_v(t, 1, w) * int(h.rauch))
func w_aus_der_asche(t: Array, w: Dictionary, i: int) -> void: _frage("asche", _v(t, 1, w), w, i)
# --- Jost: Bruecken und Brandmal ---
func w_offener_meiler(t: Array, w: Dictionary, i: int) -> void: for q in 1 + meiler.size(): treffe(i, _v(t, 1, w))
func w_heiss_einlegen(t: Array, w: Dictionary, i: int) -> void: _frage("einlegen", _v(t, 1, w), w, i, [["je_stufe_deckung", t[2]]])
func w_kohlenbrenner(t: Array, w: Dictionary, i: int) -> void:
	treffe(i, _v(t, 1, w))
	for q in meiler.size():
		var l := []; for n in hand.size(): if _taugt("anfachen", hand[n]): l.append(n)
		if l.is_empty() or ausgang != "": return
		heize(l[z.randi_range(0, l.size() - 1)], _v(t, 2, w))
func w_feuerschlucker(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(w.get("stufen", 0)))
func w_ueberhitzt(t: Array, w: Dictionary, _i: int) -> void:
	var l := hand.filter(func(k: Dictionary) -> bool: return stufe(k) == WEISS); hand = hand.filter(func(k: Dictionary) -> bool: return stufe(k) < WEISS)
	for k: Dictionary in l: if ausgang == "": verbrenne(k); h.licht += _v(t, 1, w); rauch(_v(t, 2, w)); e("licht", {"n": _v(t, 1, w)})
func w_funken_im_qualm(t: Array, w: Dictionary, _i: int) -> void:
	for q in _v(t, 1, w):
		var l := []; for n in hand.size(): if _taugt("anfachen", hand[n]): l.append(n)
		if not l.is_empty(): heize(l[z.randi_range(0, l.size() - 1)], WEISS)
func w_brandgeruch(t: Array, w: Dictionary, _i: int) -> void: rauch(_v(t, 1, w) * stufe(jetzt))
func w_schwelbrand(t: Array, w: Dictionary, _i: int) -> void: rauch(_v(t, 1, w) * meiler.size())
func w_zugedeckt(t: Array, w: Dictionary, _i: int) -> void: rauch(_v(t, 1, w) * meiler.size())
func w_meilerbrand(t: Array, w: Dictionary, _i: int) -> void:
	var l := meiler; meiler = []; for q: Dictionary in l: if ausgang == "": verbrenne(q.karte); schade_alle(_v(t, 1, w))
func w_brandnarbe(t: Array, w: Dictionary, i: int) -> void: treffe(i, _v(t, 1, w) + _v(t, 2, w) * int(h.brand))
func w_brandmal(t: Array, w: Dictionary, _i: int) -> void: brandmal(_v(t, 1, w))
func w_zu_asche(t: Array, w: Dictionary, i: int) -> void:
	if lebt(i) and gegner[i].leben <= _v(t, 1, w): gegner[i].leben = 0; e("zu_asche", {"ziel": i}); _stirbt(i); rauch(_v(t, 2, w))

# --- Legendaere Karten ---
## ["noch_einmal", Feld]: Was einmal je Kampf geht (Felsarm, Ins Feuer, Der Berg irrt sich, Kaefig zu), geht noch einmal
func w_noch_einmal(t: Array, _w: Dictionary, _i: int) -> void: h[t[1]] = 0; e("noch_einmal", {"was": t[1]})
func w_berg_bricht(t: Array, w: Dictionary, _i: int) -> void:
	risse_alle(_v(t, 1, w)); for k in lebende(): bruch(k, _v(t, 2, w))
func w_grosser_atem(t: Array, w: Dictionary, _i: int) -> void: staub_hand(2); schade_alle(verpuffe() * _v(t, 1, w))
func w_felsherz(t: Array, w: Dictionary, _i: int) -> void: decke(_v(t, 1, w) + _v(t, 2, w) * int(h.stein))
func w_alles_ins_feuer(t: Array, w: Dictionary, _i: int) -> void:
	var l := hand; var n := l.size(); for k: Dictionary in l: n += stufe(k)
	hand = []; for k: Dictionary in l: if ausgang == "": verbrenne(k)
	schade_alle(n * _v(t, 1, w))
## Was gerade verbrannt ist, liegt zuoberst auf dem Verbrauchten. Nur was Asche waere, kommt zurueck
func w_ewiges_feuer(t: Array, w: Dictionary, _i: int) -> void:
	if h.ewig >= _v(t, 1, w) or raus.is_empty() or not raus[-1].has("asche") or hand.size() >= HAND_MAX: return
	h.ewig += 1; var k: Dictionary = raus.pop_back().duplicate(); k.erase("asche"); hand.append(k); e("hand_neu")
func w_koehlerfest(_t: Array, _w: Dictionary, _i: int) -> void:
	meiler_reift(99); w_nachtwache(["", MEILER_MAX + 9], {}, -1)
func w_blosse_haende(t: Array, w: Dictionary, _i: int) -> void: var n := _v(t, 1, w) + _v(t, 2, w) * int(h.brand); for k in lebende(): treffe(k, n)
