class_name Glut
extends Ader
## Josts Regeln. Seine Hand bleibt liegen, und was wartet, wird heisser: kalt, glimmend, gluehend, weissgluehend. Wer dann noch
## einen Zug wartet, verbrennt die Karte. Der Meiler backt eine Karte in zwei Zuegen fertig, gespielt verbrennt sie. Verbranntes gibt Rauch und
## wird Asche. Ist nichts mehr zu ziehen, kehrt er sie zusammen: Alles Verbrannte kommt kalt zurueck.
## Die Stufe steht als "glut" an der Karte selbst (0 fehlt), was sie bewirkt, rechnet blatt.gd.
const WEISS := 3
const ZIEHEN_JOST := 3        # so viele Karten zieht er ab dem zweiten Zug
const MEILER_MAX := 3
const MEILER_ZUEGE := 2
const DICHT := 8              # ab so viel Rauch sieht man nicht mehr, was die Gegner vorhaben
const GEDULD_KARTEN := 2
const BRAND_MAX := 5
const BRAND_LEBEN := 3        # so viel hoechstes Leben kostet ein Brandmal
const STUFENNAME := ["kalt", "glimmt", "glüht", "weißglühend"]

var meiler: Array = []        # [{"karte": Karte, "zuege": bis sie fertig ist}, ...]
var geopfert: Array = []      # Nummern der Karten, die fuer den ganzen Abstieg im Feuer sind
var jetzt := {}               # die Karte, die gerade wirkt

func schnappschuss() -> Dictionary: var d := super(); d["meiler"] = meiler.duplicate(); return d
func blind() -> bool: return m("blind", false) or (h.rauch >= DICHT and not m("klarsicht", false))
static func stufe(k: Dictionary) -> int: return int(k.get("glut", 0))
static func brennbar(k: Dictionary) -> bool: return not Blatt.D[k.id].get("kuehl", false)
## Ohne alles, was nur auf der Hand gilt
static func kalt(k: Dictionary) -> Dictionary:
	if not (k.has("glut") or k.has("sang") or k.has("doppelt") or k.has("einmal") or k.has("ernte")): return k
	var c := k.duplicate(); if c.has("einmal") or c.has("ernte"): c.erase("frei")
	for n: String in ["glut", "sang", "lang", "doppelt", "einmal", "ernte"]: c.erase(n)
	return c

# --- Glut ---
func heize(platz: int, n: int) -> void:
	var k: Dictionary = hand[platz]; if not brennbar(k) or n == 0: return
	var neu := clampi(stufe(k) + n, 0, WEISS); if neu == stufe(k): return
	k = k.duplicate(); if neu == 0: k.erase("glut")
	else: k["glut"] = neu
	hand[platz] = k; if neu == WEISS: zaehl["weiss"] = int(zaehl.get("weiss", 0)) + 1
	e("angefacht" if n > 0 else "abgekuehlt", {"platz": platz, "karte": k})
func heisse() -> int:
	var n := 0; for k: Dictionary in hand: if stufe(k) > 0: n += 1
	return n
func weisse() -> int:
	var n := 0; for k: Dictionary in hand: if stufe(k) == WEISS: n += 1
	return n
## Die Karte liegt nicht mehr auf der Hand und wird zu Asche. Hindernisse und gespielte einmalige Karten sind ganz weg.
## Asche kommt erst zurueck, wenn sonst nichts mehr zu ziehen ist, und nie im selben Zug (ruht)
func verbrenne(k: Dictionary, gespielt_ := false) -> void:
	k = kalt(k).duplicate(); k.erase("nochmal"); if not Blatt.hindernis(k.id) and not (gespielt_ and Blatt.einmalig(k)): k["asche"] = true; ruht.append(k.nr)
	raus.append(k); zaehl["verbrannt"] = int(zaehl.get("verbrannt", 0)) + 1; h.rauch += 1 + int(m("rauch_je_brand")); zaehl["rauch_hoch"] = maxi(int(zaehl.get("rauch_hoch", 0)), h.rauch)
	e("verbrannt", {"karte": k}); loese("verbrannt", -1, zaehl.verbrannt); loese("verbraucht", -1, zaehl.verbraucht)
func _kehre_asche() -> void:
	var l := raus.filter(func(k: Dictionary) -> bool: return k.has("asche") and not k.nr in ruht); if l.is_empty(): return
	raus = raus.filter(func(k: Dictionary) -> bool: return not (k.has("asche") and not k.nr in ruht))
	for q: Dictionary in l: var k := q.duplicate(); k.erase("asche"); zieh.append(k)
	mische(zieh); e("asche_zurueck", {"n": l.size()}); loese("gemischt")
## Zugende: Alles Liegengebliebene wird heisser. behalten = Nummern der Karten, die er aus dem Feuer nimmt
func _glut_am_zugende(behalten: Array, frei: int) -> void:
	var bleibt := []; var brennt := []; var grenze := WEISS + int(m("glut_laenger"))
	for q: Dictionary in hand:
		if q.has("eis"): var k := q.duplicate(); k.erase("eis"); bleibt.append(k); continue      # Gefrorenes wird nicht heiss
		if q.has("halt"): var k := q.duplicate(); k.erase("halt"); bleibt.append(k); continue
		if not brennbar(q): bleibt.append(q); continue
		if frei > 0 and q.nr in behalten and q.nr >= 0: frei -= 1; bleibt.append(q); continue
		var alt := stufe(q) + int(q.get("lang", 0)); if alt >= grenze: brennt.append(q); continue
		var k := q.duplicate(); if alt >= WEISS: k["lang"] = int(k.get("lang", 0)) + 1
		else: k["glut"] = mini(alt + (2 if Blatt.D[q.id].get("hastig", false) else 1), WEISS); if k.glut == WEISS: zaehl["weiss"] = int(zaehl.get("weiss", 0)) + 1
		bleibt.append(k)
	hand = bleibt; for k: Dictionary in brennt: if ausgang == "": verbrenne(k)

# --- Rauch ---
func rauch(n: int) -> void:
	if n <= 0: return
	n += int(m("rauch_plus")); h.rauch += n; zaehl["rauch_hoch"] = maxi(int(zaehl.get("rauch_hoch", 0)), h.rauch); e("rauch", {"n": n}); loese("rauch", -1, n)
func _rauch_weg() -> int:
	var n: int = h.rauch; if n > 0: h.rauch = 0; e("rauch_weg", {"n": n}); loese("rauch_weg", -1, n)
	return n
## Nach dem Zug der Gegner zieht der Rauch ab
func _rauch_zieht_ab() -> void:
	if h.rauch > 0: h.rauch = h.rauch * 3 / 4 if m("rauch_haelt", false) else h.rauch / 2; e("rauch_zieht")

# --- Meiler ---
func meiler_platz() -> int: return MEILER_MAX + int(m("meiler_mehr")) + int(schichten.get("breiter_grund", 0)) - meiler.size()
func schichte(k: Dictionary, laenger := false) -> bool:
	if meiler_platz() <= 0: return false
	k = kalt(k); if laenger: k = k.duplicate(); k["doppelt"] = true
	meiler.append({"karte": k, "zuege": maxi(MEILER_ZUEGE + (1 if laenger else 0) - int(m("meiler_schnell")), 1)}); zaehl["meiler"] = int(zaehl.get("meiler", 0)) + 1; zaehl["meiler_hoch"] = maxi(int(zaehl.get("meiler_hoch", 0)), meiler.size())
	e("eingelegt", {"karte": k, "platz": meiler.size() - 1}); loese("eingelegt"); return true
func meiler_reift(n: int) -> void:
	if meiler.is_empty(): return
	for i in meiler.size(): meiler[i] = meiler[i].duplicate(); meiler[i].zuege = maxi(int(meiler[i].zuege) - n, 0)
	var i := 0
	while i < meiler.size() and ausgang == "":
		if meiler[i].zuege > 0 or hand.size() >= HAND_MAX: i += 1; continue
		var k: Dictionary = meiler[i].karte.duplicate(); meiler.remove_at(i); k["glut"] = WEISS; k["frei"] = true
		k["ernte" if m("meiler_zweimal", false) and not k.has("nochmal") else "einmal"] = true; k["nochmal"] = true; k.erase("eis"); hand.append(k); e("meiler_fertig", {"karte": k, "platz": i}); zaehl["meiler_fertig"] = int(zaehl.get("meiler_fertig", 0)) + 1; loese("meiler_fertig", -1, zaehl.meiler_fertig)
	
# --- Auswahl auf der Hand (siehe kampf.gd) ---
const HANDWAHL := ["anfachen", "zange", "abschrecken", "einlegen", "langer_brand", "verbrenne", "meisterstueck"]
func _taugt(was: String, k: Dictionary) -> bool:
	if was == "verbrenne": return true
	if Blatt.hindernis(k.id): return false
	match was:
		"anfachen": return brennbar(k) and stufe(k) < WEISS
		"zange": return brennbar(k) and not k.has("halt")
		"abschrecken": return stufe(k) > 0
		"einlegen", "langer_brand": return meiler_platz() > 0 and not k.has("einmal")
		"meisterstueck": return meiler_platz() > 0 and not Blatt.schafft(k.id)
	return true
## platz = Stellen auf der Hand, die hinterste zuerst
func _tu_mit(was: String, platz: Array, w: Dictionary) -> void:
	for i: int in platz:
		var k: Dictionary = hand[i]
		match was:
			"anfachen": heize(i, int(w.get("g", 1)))
			"zange": k = k.duplicate(); k["halt"] = true; hand[i] = k
			"abschrecken": heize(i, -WEISS)
			"einlegen", "langer_brand": if meiler_platz() > 0: hand.remove_at(i); schichte(k, was == "langer_brand")
			"verbrenne": hand.remove_at(i); verbrenne(k)
			"meisterstueck": while meiler_platz() > 0: var c := kalt(k).duplicate(); frische_nr += 1; c.nr = frische_nr; c["praeg"] = 0; schichte(c)

# --- Ins Feuer: einmal je Kampf wirkt eine Karte sofort, umsonst, weissgluehend und zweimal. Dafuer ist sie fuer den ganzen Abstieg weg. ---
func kann_feuer(n: int) -> bool:
	if held != "jost" or ausgang != "" or not wahl.is_empty() or h.feuer_weg > 0 or h.brand >= BRAND_MAX or n < 0 or n >= hand.size(): return false
	return opferbar(hand[n])
func opferbar(k: Dictionary) -> bool: return not Blatt.hindernis(k.id) and k.nr >= 0 and k.nr < 100000 and Blatt.D[k.id].kosten >= 0
func brandmal(n: int) -> void:
	var neu: int = clampi(h.brand + n, 0, BRAND_MAX) - h.brand; if neu == 0: return
	h.brand += neu; h.max = maxi(h.max - neu * BRAND_LEBEN, 10); h.leben = mini(h.leben, h.max); e("brandmal", {"n": neu})
