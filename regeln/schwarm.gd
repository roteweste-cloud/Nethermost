class_name Schwarm
extends Mass
## Pirmins Regeln. Er selbst schlaegt kaum zu, sein Schwarm tut es: Jeder Vogel sitzt irgendwo, und am Zugende tut er, was sein Platz hergibt.
## Auf einem Gegner: pickt ihn und nimmt jedem seiner Hiebe 1. Auf Pirmin: Deckung. Auf einer Handkarte: Sie bleibt da und wird staerker.
## Im Kaefig: waechst. Umgesetzt wird mit Fluegen, einer je Zug ist umsonst. Der Kaefig geht nur ganz auf: Alle fliegen zusammen heraus.
## Ein Vogel ist {wer = Name, kraft, ort, karte = Nummer der Karte, auf der er sitzt}. Veraendert wird immer eine Kopie, damit kopie() billig bleibt.
const PIRMIN := -1
const KAEFIG := -2
const KARTE := -3
const NAMEN := ["Lotte", "Kasimir", "Piep", "Der Dicke", "Fräulein Amsel", "Oskar", "Nummer Sieben", "Elfriede", "Der Neunte"]
const NEUNTER := 8            # kommt nur mit einer legendaeren Karte und zaehlt nicht zum vollen Schwarm
const ANFANG := [1, 1, 1]      # Kraft der drei, mit denen er kommt
const SCHWARM_MAX := 8
const VOGEL_KRAFT := 2         # ein neuer Vogel
const FLUEGE := 1
const GESANG := 2              # so oft zaehlt die Kraft auf einer Karte
const KAEFIG_PLATZ := 6
const FANG_P := 25             # ab so viel Prozent Leben laesst sich ein Gegner einfangen
const FANG_MAX := 3
const FUTTER := 2              # so viel Leben kostet jeder Gefangene zu Beginn jedes Kampfes

var voegel: Array = []
var gefangen: Array = []       # [{"id": Gegner, "n": sein halber schwaechster Hieb}, ...], bleiben den ganzen Abstieg

func schnappschuss() -> Dictionary:
	var d := super(); if held == "pirmin": d["voegel"] = voegel.duplicate(true); d["gefangen"] = gefangen.duplicate(true)
	return d
func _schwarm_beginnt(alte: Array) -> void:
	if held != "pirmin": return
	gefangen = alte.duplicate(true); for n: int in ANFANG: voegel.append({"wer": voegel.size(), "kraft": n, "ort": PIRMIN, "karte": 0})
	zaehl["voegel_hoch"] = voegel.size(); var isst: int = mini(gefangen.size() * FUTTER, h.leben - 1); if isst > 0: e("gefuettert", {"n": isst}); verliere(isst)
func _fluege_neu() -> void: h.fluege = FLUEGE + int(m("fluege")) + int(schichten.get("trillerpfeife", 0)); h.umgesetzt = 0

# --- Wer sitzt wo ---
func auf(ort: int) -> Array[int]:
	var o: Array[int] = []; for v in voegel.size(): if voegel[v].ort == ort: o.append(v)
	return o
func zahl_auf(ort: int) -> int: return auf(ort).size()
func draussen() -> Array[int]:
	var o: Array[int] = []; for v in voegel.size(): if voegel[v].ort != KAEFIG: o.append(v)
	return o
## Der staerkste oder schwaechste aus einer Auswahl, bei Gleichstand der vorderste. -1 = keiner da
func staerkster(l: Array) -> int:
	var b := -1; for v: int in l: if b < 0 or voegel[v].kraft > voegel[b].kraft: b = v
	return b
func schwaechster(l: Array) -> int:
	var b := -1; for v: int in l: if b < 0 or voegel[v].kraft < voegel[b].kraft: b = v
	return b
func vogel_auf(nr: int) -> int:
	for v in voegel.size(): if voegel[v].ort == KARTE and voegel[v].karte == nr: return v
	return -1
func kaefig_platz() -> int: return KAEFIG_PLATZ + int(m("kaefig_mehr")) - gefangen.size() - zahl_auf(KAEFIG)
## Die Zahl steht auch am Gegner, damit hieb() sie kennt
func _zaehle_voegel() -> void: for i in gegner.size(): gegner[i]["voegel"] = zahl_auf(i)

# --- Umsetzen ---
func _lege(v: int, ort: int, karte := 0) -> void: var q: Dictionary = voegel[v].duplicate(); q.ort = ort; q.karte = karte; voegel[v] = q; _zaehle_voegel()
func setze(v: int, ort: int, karte := 0) -> void:
	var von: int = voegel[v].ort; if ausgang != "" or (von == ort and voegel[v].karte == karte) or (ort >= 0 and not lebt(ort)): return
	if ort == KAEFIG and kaefig_platz() <= 0: return
	var schon := zahl_auf(ort) if ort >= 0 else 0; _lege(v, ort, karte); h.umgesetzt += 1; zaehl["umgesetzt"] = int(zaehl.get("umgesetzt", 0)) + 1; zaehl["umgesetzt_hoch"] = maxi(int(zaehl.get("umgesetzt_hoch", 0)), h.umgesetzt)
	e("flug", {"vogel": v, "von": von, "nach": ort, "karte": karte})
	loese("umgesetzt", ort if ort >= 0 else -1, zaehl.umgesetzt); loese("umgesetzt_zug", -1, h.umgesetzt)
	if ort == KAEFIG: loese("eingesperrt")
	if ort >= 0:
		loese("gelandet", ort, schon)
		for q in int(m("sturzflug")) + int(schichten.get("sturzflug", 0)): picke(v)
## Zurueck auf seine Schulter, weil der Platz weg ist. Zaehlt nicht als Umsetzen
func _heim(v: int) -> void: e("heimflug", {"vogel": v, "von": voegel[v].ort}); _lege(v, PIRMIN)
func _voegel_heim(i: int) -> void: for v in auf(i): _heim(v)
## Karten verlassen die Hand auf vielen Wegen. Wer darauf sass, kommt zurueck
func _raeume_auf() -> void:
	for v in auf(KARTE): if not hand.any(func(k: Dictionary) -> bool: return k.nr == voegel[v].karte): _heim(v)
func kann_fliegen() -> bool: return held == "pirmin" and ausgang == "" and wahl.is_empty() and h.fluege > 0
func besetzbar(k: Dictionary) -> bool: return not Blatt.hindernis(k.id) and k.nr >= 0 and Blatt.D[k.id].kosten >= 0 and vogel_auf(k.nr) < 0
func geht(v: int, ort: int, karte := 0) -> bool:
	if not kann_fliegen() or v < 0 or v >= voegel.size() or (voegel[v].ort == ort and voegel[v].karte == karte): return false
	if ort >= 0: return lebt(ort)
	if ort == PIRMIN: return true
	if voegel[v].ort == KAEFIG: return false      # heraus geht es nur auf einen Gegner oder auf Pirmin
	if ort == KAEFIG: return kaefig_platz() > 0
	return hand.any(func(k: Dictionary) -> bool: return k.nr == karte and besetzbar(k))
## Ein Flug: Vogel v wechselt den Platz. Sitzt er im Kaefig, geht die Tuer auf, und alle kommen mit
func fliege(v: int, ort: int, karte := 0) -> bool:
	if not geht(v, ort, karte): return false
	h.fluege -= 1; if voegel[v].ort == KAEFIG: oeffne(ort)
	else: setze(v, ort, karte)
	return true
## Alle Voegel, staerkster zuerst (bei Gleichstand vorderster). Optional freie Voegel vor denen im Kaefig
func voegel_nach_staerke(draussen_zuerst := true) -> Array[int]:
	var o: Array[int] = []; for v in voegel.size(): o.append(v)
	o.sort_custom(func(a: int, b: int) -> bool:
		if draussen_zuerst and (voegel[a].ort == KAEFIG) != (voegel[b].ort == KAEFIG): return voegel[a].ort != KAEFIG
		if voegel[a].kraft != voegel[b].kraft: return voegel[a].kraft > voegel[b].kraft
		return a < b)
	return o
## Welche Voegel bei einem Schwarm-Befehl an diesen Platz fliegen wuerden (staerkste zuerst, hoechstens so viele wie Fluege)
func mehrere_ziele(ort: int, karte := 0, start := -1) -> Array[int]:
	if not kann_fliegen(): return []
	if start >= 0 and start < voegel.size() and voegel[start].ort == KAEFIG:
		return [start] if geht(start, ort, karte) else []
	var ord := voegel_nach_staerke(true); var l: Array[int] = []
	if start >= 0 and start < voegel.size() and voegel[start].ort != KAEFIG and geht(start, ort, karte): l.append(start)
	for v: int in ord:
		if v in l or voegel[v].ort == KAEFIG: continue
		if geht(v, ort, karte): l.append(v)
	var grenze: int = mini(int(h.fluege), 1 if ort == KARTE else kaefig_platz() if ort == KAEFIG else l.size())
	return l.slice(0, maxi(grenze, 0))
## Schickt mehrere Voegel nacheinander an denselben Platz: je Vogel 1 Flug, volle Regel-Treue
func fliege_mehrere(ort: int, karte := 0, start := -1) -> int:
	var l := mehrere_ziele(ort, karte, start); var n := 0
	for v: int in l:
		if fliege(v, ort, karte): n += 1
		else: break
	return n
func mehr_fluege(n: int) -> void: if n > 0: h.fluege += n; e("fluege", {"n": n})
## ort = wohin alle fliegen, VERTEILT = jeder auf einen zufaelligen Gegner. mal = so oft pickt jeder sofort. Gibt zurueck, wer herausgekommen ist
const VERTEILT := -9
func oeffne(ort: int, mal := 0) -> Array[int]:
	var l := auf(KAEFIG); if l.is_empty() or ausgang != "": return l
	zaehl["kaefig_auf"] = int(zaehl.get("kaefig_auf", 0)) + 1; e("kaefig_auf", {"n": l.size()}); mal += int(m("tuer_pickt"))
	for v in l: if schichten.has("langer_winter"): staerke_vogel(v, schichten.langer_winter)
	for v in l: setze(v, zufallsziel() if ort == VERTEILT else ort if ort < 0 or lebt(ort) else PIRMIN)
	for v in l: picke(v, mal)
	loese("kaefig_auf", ort if ort >= 0 and lebt(ort) else -1, l.size()); return l

# --- Kraft und neue Voegel ---
func staerke_vogel(v: int, n: int) -> void:
	if v < 0 or n == 0: return
	var q: Dictionary = voegel[v].duplicate(); q.kraft = maxi(q.kraft + n, 1); voegel[v] = q; zaehl["kraft_hoch"] = maxi(int(zaehl.get("kraft_hoch", 0)), q.kraft); e("kraft", {"vogel": v, "n": n})
## Ist der Schwarm voll, wird dafuer der schwaechste staerker
func neuer_vogel(kraft: int, ort := PIRMIN) -> void:
	if held != "pirmin": return
	if voegel.size() >= SCHWARM_MAX: staerke_vogel(schwaechster(range(voegel.size())), 1); return
	var wer := 0; while voegel.any(func(q: Dictionary) -> bool: return q.wer == wer): wer += 1
	voegel.append({"wer": wer, "kraft": kraft, "ort": ort if ort != KAEFIG or kaefig_platz() > 0 else PIRMIN, "karte": 0}); _zaehle_voegel(); zaehl["voegel_hoch"] = maxi(int(zaehl.get("voegel_hoch", 0)), voegel.size()); e("neuer_vogel", {"vogel": voegel.size() - 1}); loese("neuer_vogel", -1, voegel.size())

# --- Was ein Vogel tut ---
func pickwert(v: int) -> int: return int(voegel[v].kraft) + int(schichten.get("scharfe_schnaebel", 0)) + int(m("pick_plus"))
## Pickt den Gegner, auf dem er sitzt
func picke(v: int, mal := 1) -> void: for q in mal: if voegel[v].ort >= 0: _pick(v, voegel[v].ort)
func _pick(v: int, i: int) -> void:
	if ausgang != "" or not lebt(i): return
	zaehl["gepickt"] = int(zaehl.get("gepickt", 0)) + 1; e("pick", {"vogel": v, "ziel": i}); schade(i, pickwert(v)); loese("gepickt", i, zaehl.gepickt)
func schutzwert(v: int) -> int: return int(voegel[v].kraft) + int(schichten.get("aufgeplustert", 0))
func _schwarm_am_zugende() -> void:
	_raeume_auf(); var leit := staerkster(range(voegel.size()))
	for v in voegel.size(): if voegel[v].ort >= 0: picke(v, 1 + (int(schichten.get("leitvogel", 0)) if v == leit else 0))
	if schichten.has("ueberall"): for v in voegel.size(): if voegel[v].ort in [PIRMIN, KARTE]: for q: int in schichten.ueberall: var z_ := zufallsziel(); if z_ >= 0: _pick(v, z_)
	for g: Dictionary in gefangen: beisse(g)
	if ausgang != "": return
	var d := 0; for v in auf(PIRMIN): d += schutzwert(v)
	decke(d)
	for v in auf(KARTE):
		for n in hand.size():
			if hand[n].nr != voegel[v].karte: continue
			var k: Dictionary = hand[n].duplicate(); if Blatt.haupt(k) == "": k["billig"] = int(k.get("billig", 0)) + 1
			k["sang"] = int(k.get("sang", 0)) + int(voegel[v].kraft) * GESANG; hand[n] = k; e("gesang", {"vogel": v, "platz": n, "karte": k})
	reife(1 + int(m("reift_mehr")) + int(schichten.get("eingewoehnt", 0)))
func reife(n: int) -> void: for v in auf(KAEFIG): staerke_vogel(v, n)

# --- Kaefig zu: Einmal je Kampf faengt er einen angeschlagenen Gegner ein. Er bleibt den ganzen Abstieg, schlaegt am Ende jedes Zuges zu und frisst mit. ---
static func zahm(id: String) -> int:
	var b := 99; for z_: Dictionary in Gegner.D[id].zuege.values(): for t: Array in z_.tun: if t[0] in Gegner.HIEBE: b = mini(b, int(t[1]))
	return (b + 1) / 2 if b < 99 else 2
func fanggrenze() -> int: return maxi(FANG_P, int(h.koeder))
func kann_kaefig() -> bool: return held == "pirmin" and ausgang == "" and wahl.is_empty() and h.zu_weg == 0 and gefangen.size() < FANG_MAX and kaefig_platz() > 0
func kann_fangen(i: int) -> bool: return kann_kaefig() and lebt(i) and gegner[i].leben * 100 <= gegner[i].max * fanggrenze() and not Zonen.ist(gegner[i].id, "waechter")
func fange(i: int) -> bool:
	if not kann_fangen(i): return false
	var g := gegner[i]; h.zu_weg = 1; gefangen.append({"id": g.id, "n": zahm(g.id)}); zaehl["gefangen_tier"] = int(zaehl.get("gefangen_tier", 0)) + 1; zaehl["gefangen_hoch"] = maxi(int(zaehl.get("gefangen_hoch", 0)), gefangen.size())
	e("eingefangen", {"ziel": i, "n": gefangen.size()}); g.leben = 0; g.wieder = true; _stirbt(i, true); return true
func bisswert(g: Dictionary) -> int: return maxi(roundi((int(g.n) + int(schichten.get("gute_pflege", 0))) * f_schaden), 1)
## Ein Gefangener schlaegt den vordersten Gegner
func beisse(g: Dictionary) -> void:
	var l := lebende(); if ausgang != "" or l.is_empty(): return
	e("biss", {"wer": g.id, "ziel": l[0]}); schade(l[0], bisswert(g)); loese("gebissen", l[0])
func lass_frei() -> bool:
	if gefangen.is_empty(): return false
	var n := schwacher_fang(gefangen); var g: Dictionary = gefangen[n]; gefangen.remove_at(n); e("freigelassen", {"wer": g.id}); return true
static func schwacher_fang(l: Array) -> int:
	var b := 0; for n in l.size(): if l[n].n < l[b].n: b = n
	return b
