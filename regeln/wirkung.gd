class_name Wirkung
extends Ader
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
func w_licht(t: Array, w: Dictionary, _i: int) -> void: h.licht += _v(t, 1, w); e("licht", {"n": _v(t, 1, w)})
func w_wucht(t: Array, w: Dictionary, _i: int) -> void: h.wucht += _v(t, 1, w); e("wucht", {"n": _v(t, 1, w)})
func w_heilen(t: Array, w: Dictionary, _i: int) -> void: heile(_v(t, 1, w))
func w_neue_hand(t: Array, w: Dictionary, _i: int) -> void: ablage.append_array(hand); hand = []; e("hand_weg"); ziehe(_v(t, 1, w))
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
	for k in range(stuetzen.size() - 1, -1, -1): entferne_stuetze(k, "geraubt")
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
