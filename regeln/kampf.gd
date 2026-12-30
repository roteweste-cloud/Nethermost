class_name Kampf
extends Vogelwerk
## Ablauf eines Kampfes: beginnen, Karten spielen, Zug beenden, Gegner handeln.
## Gleiche Angaben und gleiche Eingaben ergeben immer denselben Kampf.

const ZIEHEN := 5
const BRENNT := {"leben25": "Ein Viertel mehr Leben", "wucht2": "Beginnt mit 2 Wucht", "panzer12": "Beginnt mit Deckung", "regen": "Heilt sich in jedem Zug"}      # was ein Brennender Brocken kann
const REGEN := 4             # Prozent des Hoechstwerts, die ein Brennender Brocken mit "regen" je Zug heilt

## o: leben, max, deck, relikte, schluss, verwerfungen, gegner (Kennungen), sohle, saat, traenke, art (kampf, brocken, waechter)
## Dazu freiwillig: schluss_mehr (weitere Schlusssteine), brennt (siehe BRENNT), leben_f und schaden_f (Tiefendruck), schwach (Gegner beginnen mit 1 Leben)
var sohle := 1
static func beginne(o: Dictionary) -> Kampf:
	var k := Kampf.new(); k.held = o.get("held", "marthe"); k.z.seed = o.saat; k.h.leben = o.leben; k.h.max = o.max; k.stumm = o.get("stumm", false); k.sohle = o.sohle; k.traenke = o.get("traenke", []).duplicate(); k.mod["gross"] = o.get("art", "kampf") != "kampf"; k.mod["waechter"] = o.get("art", "") == "waechter"; k.h.stein = o.get("stein", 0); k.h.brand = o.get("brand", 0); k.h.abweichung = o.get("abweichung", 0)
	k.f_leben = Tiefe.leben(o.sohle) * o.get("leben_f", 1.0); k.f_schaden = Tiefe.schaden(o.sohle) * o.get("schaden_f", 1.0)
	if o.has("haerte"): k.f_leben *= Tiefe.art_leben(o.haerte); k.f_schaden *= Tiefe.art_schaden(o.haerte)
	for r: String in o.get("relikte", []): k._quelle(Relikte.mit(r, o.get("patina", {}).get(r, [0, -1]), k.held), r)
	for q: Dictionary in o.get("quellen", []): k._quelle(q)
	if o.get("funke", false): k.mod.erase("funke")
	if o.get("schluss", "") != "": k._quelle(Relikte.SCHLUSSSTEINE[o.schluss], "ss_" + o.schluss)
	for s: String in o.get("schluss_mehr", []): k._quelle(Relikte.SCHLUSSSTEINE[s], "ss_" + s)
	for v: String in o.get("verwerfungen", []): k._quelle(Tiefe.verwerfung(v))
	k.zieh = o.deck.duplicate(); k.mische(k.zieh)
	k.h.lichtmax += int(k.m("licht")); k.f_leben *= 1.0 + int(k.m("gegner_leben")) / 100.0; if o.get("art", "") == "brocken": k.f_leben *= 1.0 + int(k.m("brocken_leben")) / 100.0
	if o.get("art", "") == "waechter": k.mod["gegner_wucht"] = int(k.m("gegner_wucht")) + int(k.m("waechter_wucht"))
	var brennt: String = o.get("brennt", ""); if brennt != "": k.mod["brennt"] = brennt; if brennt == "leben25": k.f_leben *= 1.25
	for id: String in o.gegner: k.rufe(id)
	k._schwarm_beginnt(o.get("gefangen", []))
	for g in k.gegner:
		if o.get("art", "") == "waechter": g.deckung += int(g.max) * int(k.m("waechter_panzer")) / 100
		match brennt:
			"wucht2": g.wucht += 2
			"panzer12": g.deckung += roundi(12 * k.f_leben)
		if o.get("schwach", false): g.leben = 1
	k.loese("kampfstart"); k._zugbeginn(); return k
func _quelle(q: Dictionary, von := "") -> void:
	for n: String in q.get("mod", {}):
		var v: Variant = q.mod[n]
		if v is bool: mod[n] = v
		elif n in ["risse_je", "stuetzen_max", "erster_treffer"]: mod[n] = v   # Grenzwerte ersetzen, alles andere addiert sich
		else: mod[n] = mod.get(n, 0) + v
	for p: Array in q.get("haken", []): haenge_an(p[0], p[1], "", von)
func rufe(id: String) -> void:
	var g := Gegner.neu(id, z, f_leben); g.deckung += roundi((int(m("gegner_deckung")) + Gegner.D[id].get("eigen", {}).get("kruste", 0)) * f_leben); g.wucht += int(m("gegner_wucht")); gegner.append(g); Gegner.plane(g, z); e("gegner", {"ziel": gegner.size() - 1})

## Billige Kopie zum Vorausdenken. Neuer Zufall, damit niemand in den echten Ziehstapel schaut.
func kopie(saat: int) -> Kampf:
	var k := Kampf.new(); k.held = held; k.h = h.duplicate(); k.stuetzen = stuetzen.duplicate(); k.gegner = gegner.duplicate(true)
	k.zieh = zieh.duplicate(); k.hand = hand.duplicate(); k.ablage = ablage.duplicate(); k.raus = raus.duplicate()
	k.schichten = schichten.duplicate(); k.praeg_weg = praeg_weg.duplicate(); k.haken = haken; k.mod = mod; k.zaehl = zaehl.duplicate(); k.zug = zug; k.gespielt = gespielt
	k.traenke = traenke.duplicate(); k.frische_nr = frische_nr; k.letzte = letzte; k.sohle = sohle; k.wahl = wahl.duplicate(); k.ruht = ruht.duplicate(); k.zug_schaden = zug_schaden; k.zug_offen = zug_offen; k.voegel = voegel.duplicate(); k.gefangen = gefangen.duplicate(); k.meiler = meiler.duplicate(); k.geopfert = geopfert.duplicate()
	k.f_leben = f_leben; k.f_schaden = f_schaden; k.ausgang = ausgang; k.stumm = true; k.z.seed = saat; return k

# --- Vorschau fuer die Anzeige ---
func schnappschuss() -> Dictionary:
	var d := super(); d["absichten"] = []; d["zaehler"] = zaehlerstand()
	for i in gegner.size():
		d.absichten.append(absicht(i) if lebt(i) and gegner[i].absicht != "" else {"hiebe": [], "sonst": []})
		if lebt(i) and eigen(i, "dreht") > 0 and gegner[i].starr == 0: d.absichten[-1]["dann"] = naechste(i, 2)
	return d
## Wie weit zaehlende Relikte sind: Kennung -> [Stand, Ziel]. Einen Schritt vor dem Ziel sind sie bereit. Kommt aus den Haken, weil Patina die Ziele aendert.
func zaehlerstand() -> Dictionary:
	var o := {}
	for bei: String in haken:
		var zahl: int = {"karte": zaehl.karten, "karte_zug": gespielt, "angriff": zaehl.angriffe, "handgriff": zaehl.handgriffe, "trank": zaehl.traenke, "verbraucht": zaehl.verbraucht, "landung": int(zaehl.get("landungen", 0)), "umgesetzt": int(zaehl.get("umgesetzt", 0)), "gepickt": int(zaehl.get("gepickt", 0))}.get(bei, -1)
		for q: Array in haken[bei]:
			if q.size() < 3 or q[2] == "" or o.has(q[2]): continue
			for t: Array in q[0]:
				match t[0]:
					"je", "schleifstein": if zahl >= 0: o[q[2]] = [zahl % int(t[1]), int(t[1])]
					"genau": if zahl >= 0 and zahl < int(t[1]): o[q[2]] = [zahl, int(t[1])]
					"zug_je": o[q[2]] = [zug % int(t[1]), int(t[1])]
					"jeder_dritte": o[q[2]] = [zug % 3, 3]
					"zug_genau": if zug < int(t[1]): o[q[2]] = [zug, int(t[1])]
	return o
## Welche Werte einer Wirkung Schaden, Deckung oder Stuetzen sind. Alles andere bleibt auf der Karte, wie es ist.
const LEBENDIG := {"krumme_sieben": "s", "vorausberechnet": "s", "kreuzblick": "s", "fluchtlinie": "s", "dreimal_gemessen": "s", "hier_nach_dort": "s", "rueckblick": "s", "schiefes_lot": "s", "schlussrechnung": "s", "lot_haengt": "d", "toter_winkel": "d", "haengt_schief": "d",
	"schaden": "s", "treffer_alle": "s", "nachsetzen": "s", "schulterstoss": "s", "balkenwurf": "s", "faust": "s", "kerbschlag": "s", "zuendriss": "s", "ausnutzen": "s", "hinterhalt": "s", "schlussakkord": "s", "lehrgeld": "s", "alles_schaden": "s", "funken": "s", "flamme": "ss", "drei_kurz": "s", "felsfaust": "f", "kopf": "s",
	"schaden_alle": "a", "deckung": "d", "staubtuch": "d", "gewoelbe": "dd", "wachsam": "d", "alles_deckung": "d", "stuetze": "p", "russbalken": "p",
	"felsherz": "d", "blosse_haende": "s",
	"schnabel": "s", "geflatter": "s", "hin_und_her": "s", "abflug": "s", "kunstflug": "s", "gitterstab": "s", "federkleid": "d", "landeplatz": "d", "hinter_gittern": "d", "fuetterung": "d"}
## Die Werte der Karte, wie sie jetzt gegen dieses Ziel wirken wuerden. Nur was sich vom Aufdruck unterscheidet: Name -> Wert
func live(k: Dictionary, ziel := -1) -> Dictionary:
	var o := {}; var w := Blatt.werte(k); if Blatt.hindernis(k.id): return o
	for t: Array in Blatt.daten(k.id).tun:
		var arten: String = LEBENDIG.get(t[0], "")
		for i in arten.length():
			if t.size() <= i + 1 or not t[i + 1] is String or o.has(t[i + 1]): continue
			var n := int(w[t[i + 1]]); var v := n
			match arten[i]:
				"s": v = trefferwert(ziel, n)
				"f": v = trefferwert(ziel, n + 2 * (h.wucht + h.wucht_zug))
				"a": v = n + (riss_plus(ziel) if lebt(ziel) else 0)
				"d": v = deckwert(n)
				"p": v = n + int(m("stuetze_plus")) + (int(m("erste_stuetze")) if zaehl.stuetzen == 0 else 0)
			o[t[i + 1]] = v
	for n: String in o.keys(): if o[n] == int(w[n]): o.erase(n)
	return o
## So viel Leben kostet der angekuendigte Gegnerzug, wenn die Heldin jetzt aufhoert: Er wird an einer Kopie durchgespielt.
func drohender_verlust() -> int:
	var k := kopie(1); k._zugende(); if held == "jost" and k.ausgang == "": k._glut_am_zugende([], 0)
	if k.ausgang == "": k._gegnerzug()
	return h.leben - k.h.leben
## Kopie, in der die Karte schon gespielt ist. Was sie ziehen wuerde, bleibt verdeckt.
func probe(n: int, ziel: int) -> Kampf:
	var k := _verdeckte_kopie(); k.spiele(n, ziel); return k
## Kopie, in der nur bekannt ist, was offen liegt
func _verdeckte_kopie() -> Kampf:
	var k := kopie(1); var da := obere(); da.reverse(); k.zieh = []; for i in 40: k.zieh.append({"id": "verdeckt", "plus": false, "nr": -2})
	k.zieh.append_array(da); return k
func probe_trank(n: int, ziel: int) -> Kampf:
	var k := _verdeckte_kopie(); k.trinke(n, ziel); return k

# --- Speichern ---
const FELDER := ["held", "h", "stuetzen", "gegner", "zieh", "hand", "ablage", "raus", "schichten", "haken", "mod", "zaehl", "zug", "gespielt", "verlauf", "praeg_weg", "frische_nr", "traenke", "letzte", "sohle", "f_leben", "f_schaden", "ausgang", "wahl", "ruht", "zug_schaden", "zug_offen", "meiler", "geopfert", "voegel", "gefangen"]
func sichern() -> Dictionary:
	var d := {"saat": z.seed, "stand": z.state}
	for f: String in FELDER: var v: Variant = get(f); d[f] = v.duplicate(true) if v is Array or v is Dictionary else v
	return d
## Was ein aelterer Stand noch nicht kennt, behaelt seinen Anfangswert, auch einzelne Zaehler
static func laden(d: Dictionary) -> Kampf:
	var k := Kampf.new()
	for f: String in FELDER:
		if not d.has(f): continue
		var v: Variant = d[f]; if f in ["h", "zaehl"]: v = (k.get(f) as Dictionary).merged(v, true)
		if f == "stuetzen": k.stuetzen.assign(v)
		elif f == "gegner": k.gegner.assign(v.map(func(g: Dictionary) -> Dictionary: return g.duplicate(true).merged({"klopf": 0, "fest": 0, "offen": false, "gehorcht": true})))
		else: k.set(f, v.duplicate(true) if v is Array or v is Dictionary else v)
	k.z.seed = d.saat; k.z.state = d.stand; return k

# --- Zug der Heldin ---
func _zugbeginn() -> void:
	zug += 1; gespielt = 0; ruht = []; zug_schaden = 0; zaehl.staub_zug = 0; zaehl.angriffe_zug = 0; h.deckung = mini(h.deckung, int(schichten.get("festung", 0))); h.wucht_zug = 0; h.geist = 0; h.eisen = 0; h.ewig = 0; h.nullpunkt = 0
	for g in gegner: g.heute = 0
	if zug > 1: splittere()
	if held == "pirmin": _fluege_neu()
	if misst(): _neues_soll()
	else: h.licht = maxi(h.lichtmax - h.dunkel, 0) + h.morgen_licht
	h.dunkel = 0; h.morgen_licht = 0; e("zug", {"n": zug})
	if not meiler.is_empty(): meiler_reift(1)
	if zug == 1: loese("erster_zug")
	loese("zugstart"); if ausgang != "": return
	zug_offen = true; oeffne_wahl(); if wahl.is_empty(): _ziehe_hand()
## Zweite Haelfte des Zugbeginns. Eine Vorausschau davor wartet erst auf ihre Antwort.
var zug_offen := false
func _ziehe_hand() -> void:
	zug_offen = false
	var warm: bool = m("warm", false); var n: int = (ZIEHEN_JOST if held == "jost" and zug > 1 else ZIEHEN) + int(m("ziehen_mehr")) + h.morgen_karten + (int(m("start_ziehen")) if zug == 1 else 0) - (0 if warm else h.klamm); h.klamm = 0; h.morgen_karten = 0
	var lag := hand.size(); ziehe(maxi(n, 1)); if h.frost > 0 and not warm: _friere(h.frost)
	if m("ziehen_glimmt", false): for i in range(lag, hand.size()): if not Blatt.hindernis(hand[i].id): heize(i, 1)
	if zug == 1: if h.brand > 0: _brandhand()
	if zug == 1: loese("erste_hand")
	h.frost = 0; loese("gezogen"); _zeige_auf_karten(); oeffne_wahl()
## Je Brandmal glueht eine Karte der ersten Hand schon
func _brandhand() -> void:
	var l := []; for i in hand.size(): if _taugt("anfachen", hand[i]): l.append(i)
	mische(l); for i: int in l.slice(0, h.brand): heize(i, 2)
## Frost: so viele Karten der neuen Hand sind in diesem Zug nicht spielbar
func _friere(n: int) -> void:
	var l := []; for i in hand.size(): if Blatt.kosten(hand[i]) >= 0: l.append(i)
	mische(l); for i: int in l.slice(0, n): hand[i] = hand[i].duplicate(); hand[i]["eis"] = true
	e("gefroren")
## Der Steiger zeigt auf eine Karte, die sie jetzt spielen koennte (befehl), der Buergermeister stempelt eine ungueltig (stempel).
## Das Zeichen haengt an der Karte selbst und faellt spaetestens mit dem naechsten Zug ab.
const MARKEN := ["befehl", "stempel"]
func _zeige_auf_karten() -> void:
	for i in lebende():
		var g := gegner[i]; if g.starr > 0: continue
		if (Gegner.zug(g).tun as Array).any(func(t: Array) -> bool: return t[0] == "befehl"): g.gehorcht = not _markiere("befehl", i)
		if eigen(i, "stempelt") > 0: _markiere("stempel", i)
func _markiere(was: String, i: int) -> bool:
	var l := []; for n in hand.size(): var c := kosten(hand[n]); if c >= 0 and c <= h.licht and not MARKEN.any(func(q: String) -> bool: return hand[n].has(q)): l.append(n)
	if l.is_empty(): return false
	var n: int = l[z.randi_range(0, l.size() - 1)]; hand[n] = hand[n].duplicate(); hand[n][was] = i + 1; e("markiert", {"ziel": i, "was": was, "platz": n}); return true
func _ohne_marken() -> void:
	for l: Array in [zieh, hand, ablage, raus]:
		for n in l.size(): if l[n].has("befehl") or l[n].has("stempel"): l[n] = l[n].duplicate(); l[n].erase("befehl"); l[n].erase("stempel")
## Praegung wirkt je Karte einmal im Kampf. Hier steht, welche schon verbraucht sind ("*" = die Zusatzkarte der Meisterpraegung)
var praeg_weg := {}
func _entpraege(id: String) -> void:
	praeg_weg[id] = true
	for l: Array in [zieh, hand, ablage, raus]:
		for i in l.size(): if l[i].id == id and l[i].get("praeg", 0) > 0: l[i] = l[i].duplicate(); l[i].praeg = 0      # Kopie: Das Deck des Laufs bleibt unberuehrt
func _kohle(k: Dictionary) -> bool: return Flueche.D.has(k.id) and m("fluch_spielbar", false)
func kosten(k: Dictionary) -> int: 
	if _kohle(k) and not k.has("eis"): return lichtwert()
	if misst() and Blatt.D[k.id].get("passt", false) and not (k.has("eis") or k.has("frei") or k.has("geschenkt")): return clampi(h.licht, 1, int(Blatt.werte(k).m))      # nimmt sich, was noch fehlt
	return Blatt.kosten(k, held)
func kann(n: int) -> bool:
	if ausgang != "" or not wahl.is_empty() or n < 0 or n >= hand.size(): return false
	var c := kosten(hand[n]); return c >= 0 and c <= h.licht
## Spielt Karte n der Hand auf Gegner ziel. Karten ohne Ziel uebergeben -1.
func spiele(n: int, ziel := -1) -> bool:
	if not kann(n): return false
	var k: Dictionary = hand[n]; var d := Blatt.daten(k.id)
	if d.ziel == "einer" and not lebt(ziel): return false
	var c := kosten(k); var kohle := _kohle(k); h.licht -= c; hand.remove_at(n); gespielt += 1; ruht.append(k.nr); zaehl.karten += 1; zaehl.karten_hoch = maxi(zaehl.karten_hoch, gespielt); verlauf[k.id] = int(verlauf.get(k.id, 0)) + 1; e("gespielt", {"karte": k, "ziel": ziel})
	if k.has("halt") or k.has("billig") or k.has("geschenkt"): k = k.duplicate(); k.erase("halt"); k.erase("billig"); k.erase("geschenkt")
	if k.has("befehl") or k.has("stempel"):
		var b: int = int(k.get("befehl", 0)) - 1; var s: int = int(k.get("stempel", 0)) - 1; k = k.duplicate(); k.erase("befehl"); k.erase("stempel")
		if lebt(b): gegner[b].gehorcht = true; e("gehorcht", {"ziel": b})
		if lebt(s): e("ungueltig", {"ziel": s}); verliere(stempelwert(s))
	if held == "pirmin": var mit := vogel_auf(k.nr); if mit >= 0: setze(mit, ziel if lebt(ziel) else PIRMIN)      # wer auf der Karte sass, fliegt mit
	if ausgang == "":
		var w := Blatt.werte(k); var mal := 2 if gespielt <= int(m("erste_doppelt")) else 1; jetzt = k
		if k.has("doppelt"): mal += 1
		if k.get("glut", 0) == WEISS:
			if schichten.has("zwei_feuer") and h.eisen < schichten.zwei_feuer: h.eisen += 1; mal += 1
			zaehl["weiss_gespielt"] = int(zaehl.get("weiss_gespielt", 0)) + 1; loese("weiss_gespielt", ziel, zaehl.weiss_gespielt)
		if d.art == "angriff" and h.echo > 0: h.echo -= 1; mal += 1
		bezahlt = c; landet = not kohle and _landet(c); if landet: mal += _landungen(c)
		for q in mal: for t: Array in d.tun if not kohle else [["deckung", 8]]: if ausgang == "": call("w_" + t[0], t, w, ziel if not landet or d.ziel != "einer" or lebt(ziel) else _naechstes_ziel())
		if landet and ausgang == "": _nach_landung(ziel if lebt(ziel) else -1)
		landet = false; h.wieder = ziel; h.wieder_zahl = c
		if d.art == "angriff": zaehl.angriffe += 1; zaehl.angriffe_zug += 1; loese("angriff", ziel if lebt(ziel) else zufallsziel(), zaehl.angriffe)
		elif d.art == "handgriff": zaehl.handgriffe += 1; loese("handgriff", -1, zaehl.handgriffe)
		elif d.art == "schicht": loese("schicht_gespielt")
		if c == 0 and not d.get("alles", false): loese("gratis")
		elif c >= 2 * lichtwert(): loese("teuer")
		loese("karte", -1, zaehl.karten); loese("karte_zug", -1, gespielt); _takte()
		var p: int = k.get("praeg", 0)
		if p > 0:
			_entpraege(k.id); if Blatt.haupt(k) == "": decke(Blatt.PRAEG_DECKUNG[p])
			if p >= 3 and ausgang == "" and not praeg_weg.has("*"): praeg_weg["*"] = true; ziehe(1)
			k = k.duplicate(); k.praeg = 0
	# Schichten bleiben im Kampf liegen, Einmaliges ist verbraucht
	if k.id != "zwilling" and not Blatt.hindernis(k.id): letzte = k
	if k.has("opfer"): geopfert.append(k.nr); h.feuer_weg = 1; zaehl["geopfert"] = int(zaehl.get("geopfert", 0)) + 1; e("geopfert", {"karte": k}); brandmal(1)
	elif k.has("einmal") and d.art != "schicht": verbrenne(k, true)      # aus dem Meiler
	elif d.art == "schicht" or Blatt.einmalig(k) or kohle:
		raus.append(kalt(k)); if d.art != "schicht": zaehl.verbraucht += 1; loese("verbraucht", -1, zaehl.verbraucht)
	elif k.has("ernte"): k = kalt(k).duplicate(); k["einmal"] = true; ablage.append(k)      # Zwei Ernten: beim naechsten Mal ist sie verbraucht
	elif not (d.get("in_meiler", false) and ausgang == "" and schichte(k)): ablage.append(kalt(k))
	jetzt = {}; _raeume_auf(); oeffne_wahl(); return true
## Punktlandung: So oft wirkt die Karte noch einmal. Was knapp daneben war, zaehlt als ganz gelegt
func _landungen(c: int) -> int:
	if h.licht <= int(schichten.get("feinmass", 0)) + int(m("toleranz")): h.licht = 0
	e("landung", {"n": c}); return 1 + int(schichten.get("goldener_schnitt", 0))
## Faellt das Ziel beim ersten Mal, geht das zweite Mal an den vordersten, der noch steht
func _naechstes_ziel() -> int: var l := lebende(); return -1 if l.is_empty() else l[0]
## Der Berg irrt sich: siehe mass.gd. Die letzte Karte wirkt noch einmal, als waere sie von Anfang an aufgegangen
func irre() -> bool:
	if not kann_irren(): return false
	h.irrt_weg = 1; h.soll = gelegt(); h.licht = 0; zaehl["geirrt"] = int(zaehl.get("geirrt", 0)) + 1; e("irrt"); abweichung(1)
	var k := letzte; var d := Blatt.daten(k.id); var w := Blatt.werte(k); var ziel: int = h.wieder if d.ziel != "einer" or lebt(h.wieder) else _naechstes_ziel(); jetzt = k; bezahlt = h.wieder_zahl; landet = true
	for q in _landungen(bezahlt): for t: Array in d.tun: if ausgang == "": call("w_" + t[0], t, w, ziel)
	if ausgang == "": _nach_landung(ziel)
	landet = false; jetzt = {}; oeffne_wahl(); return true
## Ich weiss, was kommt: Die oberste Karte laesst sich vom Ziehstapel spielen
func kann_oben() -> bool:
	if ausgang != "" or not wahl.is_empty() or not schichten.has("ich_weiss") or zieh.is_empty(): return false
	var c := kosten(zieh[-1]); return c >= 0 and c <= h.licht
func spiele_oben(ziel := -1) -> bool:
	if not kann_oben() or (Blatt.daten(zieh[-1].id).ziel == "einer" and not lebt(ziel)): return false
	hand.append(_aus_dem_stapel(zieh.size() - 1)); return spiele(hand.size() - 1, ziel)
## Ins Feuer: siehe glut.gd
func ins_feuer(n: int, ziel := -1) -> bool:
	if not kann_feuer(n) or (Blatt.daten(hand[n].id).ziel == "einer" and not lebt(ziel)): return false
	var k: Dictionary = hand[n].duplicate(); k.erase("eis"); k["frei"] = true; k["glut"] = WEISS; k["doppelt"] = true; k["opfer"] = true; hand[n] = k; return spiele(n, ziel)

# --- Auswahl mitten im Kampf ---
## Oeffnet die vorderste Auswahl: legt fest, welche Karten zur Wahl stehen (karten, platz = wo sie liegen) und wie viele es sein duerfen (min, max).
## Gibt es nichts auszuwaehlen, geschieht gleich, was danach kaeme.
func oeffne_wahl() -> void:
	while not wahl.is_empty():
		if ausgang != "": wahl = []; return
		if wahl[0].offen: return
		var q: Dictionary = wahl[0].duplicate(); var platz := []; var karten := []; var n: int = q.n
		match q.was:
			"vorausschau", "peilung": for i in mini(n, zieh.size()): platz.append(zieh.size() - 1 - i); karten.append(zieh[-1 - i])
			"entdecken":
				var l := Blatt.pool("", held).filter(func(id: String) -> bool: return not Blatt.schafft(id) and (q.ader == "" or q.ader in Blatt.daten(id).ader)); mische(l)
				for id: String in l.slice(0, 3 + int(m("entdecken_mehr"))): var k := Blatt.neu(id, _neue_nr()); k["frei"] = true; platz.append(platz.size()); karten.append(k)
			"asche": n = mini(n, HAND_MAX - hand.size()); for i in raus.size(): if raus[i].has("asche") and not Blatt.hindernis(raus[i].id) and not Blatt.schafft(raus[i].id): platz.append(i); karten.append(raus[i])
			"vormerken": n = mini(n, HAND_MAX - hand.size()); for i in offen(): if not Blatt.hindernis(zieh[-1 - i].id): platz.append(zieh.size() - 1 - i); karten.append(zieh[-1 - i])
			"obenauf_ablage": for i in ablage.size(): if not Blatt.hindernis(ablage[i].id) and not Blatt.schafft(ablage[i].id): platz.append(i); karten.append(ablage[i])
			"zieh", "ablage":
				var l: Array = get(q.was); n = mini(n, HAND_MAX - hand.size())
				for i in l.size(): if not Blatt.hindernis(l[i].id) and not (q.was == "ablage" and Blatt.schafft(l[i].id)): platz.append(i)
				platz.sort_custom(func(a: int, b: int) -> bool: return [Blatt.urname(l[a]), a] < [Blatt.urname(l[b]), b]); karten = platz.map(func(i: int) -> Dictionary: return l[i])      # nach Namen, die Reihenfolge des Stapels bleibt geheim
			_:
				for i in hand.size():
					var geht: bool = _taugt(q.was, hand[i]) if q.was in HANDWAHL else q.was == "verbrauche_hand" or not (Blatt.hindernis(hand[i].id) or (q.was == "kopiere_hand" and Blatt.schafft(hand[i].id)))
					if geht: platz.append(i); karten.append(hand[i])
		if q.was in ["einlegen", "langer_brand"]: n = mini(n, meiler_platz())
		n = mini(n, karten.size()); if n <= 0: wahl.pop_front(); _danach(q, []); continue
		q.merge({"karten": karten, "platz": platz, "max": n, "min": 0 if q.was in ["vorausschau", "peilung"] else 1 if q.was in ["einspannen", "zange", "asche"] or (q.was == "einlegen" and n > 1) else n, "offen": true}, true); wahl[0] = q; e("wahl", {"was": q.was}); return
func _danach(q: Dictionary, karten: Array) -> void:
	var w: Dictionary = q.w.merged({"last": karten.filter(func(k: Dictionary) -> bool: return Blatt.hindernis(k.id)).size(), "stufen": karten.reduce(func(s: int, k: Dictionary) -> int: return s + stufe(k), 0)}, true)
	for t: Array in q.dann: if ausgang == "": call("w_" + t[0], t, w, q.ziel)
## Beantwortet die offene Auswahl. welche = Stellen in wahl[0].karten. false = so geht es nicht
func loese_wahl(welche: Array) -> bool:
	if ausgang != "" or wahl.is_empty(): return false
	var q: Dictionary = wahl[0]; var da := {}
	for i: int in welche:
		if i < 0 or i >= q.karten.size() or da.has(i): return false
		da[i] = true
	if welche.size() < q.min or welche.size() > q.max: return false
	wahl.pop_front(); var karten := welche.map(func(i: int) -> Dictionary: return q.karten[i]); var platz := welche.map(func(i: int) -> int: return q.platz[i]); platz.sort(); platz.reverse()
	match q.was:
		"vorausschau":
			if misst(): h.offene = maxi(h.offene, mini(q.karten.size(), zieh.size()))      # was sie gesehen hat, weiss sie
			for i: int in platz: ablage.append(_aus_dem_stapel(i))
		"peilung": _peile(q, karten, platz)
		"vormerken": for i: int in platz: hand.append(_aus_dem_stapel(i))
		"obenauf_hand": for i: int in platz: hand.remove_at(i)
		"obenauf_ablage": for i: int in platz: ablage.remove_at(i)
		"entdecken": for k: Dictionary in karten: gib_karte(k)
		"zieh": for i: int in platz: hand.append(_aus_dem_stapel(i))
		"ablage": for i: int in platz: hand.append(ablage[i]); ablage.remove_at(i)
		"verbrauche_hand": for i: int in platz: raus.append(hand[i]); hand.remove_at(i)
		"kopiere_hand": for k: Dictionary in karten: var c := kalt(k).duplicate(); c.nr = _neue_nr(); c["frei"] = true; c["praeg"] = 0; c.erase("eis"); gib_karte(c)
		"asche": for i: int in platz: var k: Dictionary = raus[i].duplicate(); raus.remove_at(i); k.erase("asche"); k["glut"] = WEISS; hand.append(k)
		"anfachen", "zange", "abschrecken", "einlegen", "langer_brand", "verbrenne", "meisterstueck": _tu_mit(q.was, platz, q.w)
		"einspannen": for i: int in platz: hand[i] = hand[i].duplicate(); hand[i]["halt"] = true; hand[i]["billig"] = int(hand[i].get("billig", 0)) + 1
	if q.was in ["obenauf_hand", "obenauf_ablage"]: for i in range(karten.size() - 1, -1, -1): _obenauf(ohne_zugdinge(karten[i]))
	e("gewaehlt", {"was": q.was, "karten": karten})
	if q.was == "vorausschau" and not karten.is_empty(): zaehl.aussortiert += karten.size(); loese("aussortiert", -1, karten.size())
	if q.was == "verbrauche_hand": for k in karten: zaehl.verbraucht += 1; loese("verbraucht", -1, zaehl.verbraucht)
	_danach(q, karten); _raeume_auf(); oeffne_wahl()
	if wahl.is_empty() and zug_offen and ausgang == "": _ziehe_hand()
	return true
## Gegner, die Karten mitzaehlen: ["karten", n, [Handlungen]] unter "takt"
func _takte() -> void:
	for i in gegner.size():
		if lebt(i) and ausgang == "" and gegner[i].starr == 0 and eigen(i, "dreht") > 0: Gegner.plane(gegner[i], z); e("dreht", {"ziel": i})
		var t: Array = Gegner.D[gegner[i].id].get("takt", []); if t.is_empty() or not lebt(i) or ausgang != "": continue
		gegner[i].takt += 1; if gegner[i].takt < int(t[0]): continue
		gegner[i].takt = 0; e("takt", {"ziel": i}); for a: Array in t[1]: if ausgang == "" and lebt(i): _handle(i, gegner[i], a)
## Trinkt Trank n auf Gegner ziel. Kostet kein Licht und zaehlt nicht als Karte.
func kann_trinken(n: int) -> bool: return ausgang == "" and wahl.is_empty() and n >= 0 and n < traenke.size() and not (traenke[n] == "streichholz" and m("waechter", false)) and not Traenke.D[traenke[n]].get("von_selbst", false)
func trinke(n: int, ziel := -1) -> bool:
	if not kann_trinken(n): return false
	var id: String = traenke[n]; var d: Dictionary = Traenke.D[id]; if d.ziel == "einer" and not lebt(ziel): return false
	traenke.remove_at(n); zaehl.traenke += 1; e("trank", {"id": id, "ziel": ziel}); var w := Traenke.werte(id, sohle, int(m("trank_mehr")))
	for t: Array in d.tun: if ausgang == "": call("w_" + t[0], t, w, ziel if d.ziel == "einer" else -1)
	loese("trank", -1, zaehl.traenke); _raeume_auf(); oeffne_wahl(); return true
func taschen() -> int: return maxi(1 + int(m("taschen")) + int(schichten.get("vorrat", 0)), 0)
func _zugende() -> void:
	loese("zugende"); if held == "pirmin" and ausgang == "": _schwarm_am_zugende()
	for k: Dictionary in hand.duplicate():
		for t: Array in Flueche.D.get(k.id, {}).get("zugende", []): if ausgang == "": e("fluch", {"karte": k}); call("w_" + t[0], t, {}, -1)
	if h.zehrung > 0 and ausgang == "": var n: int = h.zehrung; h.zehrung = n * 2 / 3; e("zehrt", {"n": n}); verliere(n)
## behalten: Nummern (nr) der Karten, die in der Brusttasche bleiben
func beende_zug(behalten: Array = []) -> void:
	if ausgang != "" or not wahl.is_empty(): return
	_zugende(); if ausgang != "": return
	if held == "jost": _glut_am_zugende(behalten, taschen())
	else: _lege_ab(behalten)
	if ausgang != "": wahl = []; return
	_ohne_marken(); e("zugende"); _gegnerzug(); if held == "jost": _rauch_zieht_ab()
	if ausgang == "": _zugbeginn()
	if ausgang != "": wahl = []      # der Kampf ist vorbei, es gibt nichts mehr zu waehlen
## Ohne alles, was nur in diesem Zug gilt
static func ohne_zugdinge(k: Dictionary) -> Dictionary:
	if not (k.has("eis") or k.has("geschenkt")): return k
	var c := k.duplicate(); c.erase("eis"); c.erase("geschenkt"); return c
func _lege_ab(behalten: Array) -> void:
	var bleibt := []; var frei := taschen(); var staub_bleibt: bool = m("staub_bleibt", false)
	for q: Dictionary in hand:
		var k := q; if k.has("eis") or k.has("geschenkt"): k = ohne_zugdinge(k)
		if k.id == "staub" and staub_bleibt: bleibt.append(k)
		elif k.has("halt") or vogel_auf(k.nr) >= 0: k = k.duplicate(); k.erase("halt"); bleibt.append(k)
		elif Blatt.daten(k.id).get("bleibt", false): bleibt.append(k)
		elif frei > 0 and not Blatt.hindernis(k.id) and k.nr in behalten: bleibt.append(k); frei -= 1
		else: ablage.append(kalt(k) if held == "pirmin" else k)
	hand = bleibt

# --- Zug der Gegner ---
## Schaden eines Hiebs, so wie er angezeigt wird und trifft. Rauch nimmt jedem Hieb 1, und jeder Vogel, der auf ihm sitzt
func hieb(g: Dictionary, n: int) -> int:
	var s := roundi((n + g.wucht) * f_schaden); return maxi((s / 2 if g.blendung > 0 else s) - int(h.rauch) - int(g.get("voegel", 0)), 0)
## Wer alle anfeuert, wirkt erst nach dem Gegnerzug. Sonst traefen die Uebrigen haerter, als sie angekuendigt haben. Aus demselben Grund steht in den Daten der Hieb vor eigener Wucht und Muerbe.
var _anfeuern := 0
func _gegnerzug() -> void:
	_anfeuern = 0; for g in gegner: if g.get("offen", false): g.offen = false; g.klopf = 0
	for i in gegner.size():
		var g := gegner[i]; if g.leben <= 0: continue
		g.deckung = 0
		if g.starr > 0: g.starr -= 1; e("starr", {"ziel": i})      # bleibt bei seinem Vorhaben
		else:
			e("gegnerzug", {"ziel": i, "was": g.absicht})
			for t: Array in tun_von(i):
				_handle(i, g, t); if ausgang != "": return
				if g.leben <= 0: break
			if g.leben <= 0: continue
			var mehr := eigen(i, "waechst"); if mehr > 0: g.wucht += mehr; e("staerker", {"ziel": i, "n": mehr})
			Gegner.plane(g, z)
		var kruste := eigen(i, "kruste"); if kruste > 0: g.deckung += roundi(kruste * f_leben); e("panzer", {"ziel": i})
		if m("brennt", "") == "regen" and g.leben < g.max: g.leben = mini(g.leben + maxi(int(g.max) * REGEN / 100, 1), g.max); e("geheilt", {"ziel": i})
	if _anfeuern > 0: for k in lebende(): gegner[k].wucht += _anfeuern; e("staerker", {"ziel": k, "n": _anfeuern})
## Ein Hieb von Gegner i: Erst der Felsarm, dann der Berg, sonst trifft er sie
func _hiebe(i: int, s: int) -> void:
	if h.arm == i and i >= 0:
		h.arm = -1; h.arm_weg = 1; h.stein = mini(h.stein + 1, STEIN_MAX); zaehl["gefangen"] = int(zaehl.get("gefangen", 0)) + 1; zaehl["fang_hoch"] = maxi(int(zaehl.get("fang_hoch", 0)), s); e("fang", {"von": i, "schaden": s}); return
	if h.nein > 0: h.nein -= 1; e("nein", {"von": i, "schaden": s}); schade(i, s); return
	e("hieb", {"von": i, "schaden": s}); getroffen(i, s)
## Der Felsarm faengt einmal je Kampf den naechsten Hieb eines Gegners. Noch einmal derselbe Gegner nimmt den Arm wieder herunter, bis dahin kostet es nichts.
func kann_arm() -> bool: return held == "marthe" and ausgang == "" and wahl.is_empty() and h.arm_weg == 0 and h.stein < STEIN_MAX
func hebe_arm(i: int) -> bool:
	if not kann_arm() or not lebt(i): return false
	h.arm = -1 if h.arm == i else i; e("arm", {"ziel": h.arm}); return true
func stempelwert(i: int) -> int: return roundi(eigen(i, "stempelt") * f_schaden)
## Was der Kittel gerade anhat: [Schaden, Zahl der Hiebe], bei allem ausser Angriffen [0, 0]
func kragen(grenze: int) -> Array:
	if letzte.is_empty() or Blatt.daten(letzte.id).art != "angriff": return [0, 0]
	var w := Blatt.werte(letzte); var s := int(w.get("s", 5)); return [clampi(s, 1, grenze), 1]
func tun_von(i: int) -> Array:
	var g := gegner[i]; var tun: Array = Gegner.zug(g).tun; var ohr := eigen(i, "gehoer") * gespielt
	if ohr == 0 and not tun.any(func(t: Array) -> bool: return t[0] in ["anprobe", "befehl"]): return tun
	return tun.map(func(t: Array) -> Array:
		match t[0]:
			"anprobe": var a := kragen(t[2]); return ["hieb", a[0]] if a[1] > 0 else ["panzer", t[1]]
			"befehl": return ["hieb", t[1], 1 if g.get("gehorcht", true) else 3]
			"hieb": return ["hieb", t[1] + ohr] + t.slice(2)
		return t)
func _handle(i: int, g: Dictionary, t: Array) -> void:
	match t[0]:
		"hieb", "saugt":
			for n in (t[2] if t.size() > 2 else 1):
				var s := hieb(g, t[1]); if g.blendung > 0: g.blendung -= 1
				var vor: int = h.leben; _hiebe(i, s); if ausgang == "": loese("angegriffen", i)
				if t[0] == "saugt" and h.leben < vor and g.leben > 0: g.leben = mini(g.leben + roundi((vor - h.leben) * f_leben / f_schaden), g.max); e("geheilt", {"ziel": i})
				if ausgang != "" or g.leben <= 0: return
		"platzt": var s := hieb(g, t[1]); _hiebe(i, s); if ausgang == "" and g.leben > 0: g.leben = 0; g.wieder = true; _stirbt(i)
		"laedt": e("laedt", {"ziel": i})
		"panzer": g.deckung += roundi(t[1] * f_leben); e("panzer", {"ziel": i})
		"panzer_alle": for k in lebende(): gegner[k].deckung += roundi(t[1] * f_leben); e("panzer", {"ziel": k})
		"wucht": g.wucht += t[1]; e("staerker", {"ziel": i, "n": t[1]})
		"wucht_alle": _anfeuern += int(t[1])
		"heilen": g.leben = mini(g.leben + roundi(t[1] * f_leben), g.max); e("geheilt", {"ziel": i})
		"heilen_alle": for k in lebende(): gegner[k].leben = mini(gegner[k].leben + roundi(t[1] * f_leben), gegner[k].max); e("geheilt", {"ziel": k})
		"schutt": schutt_ablage(t[1])
		"zehrung": var n := roundi(t[1] * f_schaden); h.zehrung += n; e("zustand", {"was": "zehrung", "n": n})
		"muerbe", "blendung", "klamm", "dunkel", "frost", "rost": h[t[0]] += t[1]; e("zustand", {"was": t[0], "n": t[1]})
		"ruf": if lebende().size() < 4: rufe(t[1])
		"nimmt": _nimm(i, g)
		"flieht": h.beute -= int(g.get("dieb", 0)); g.leben = 0; _voegel_heim(i); h.arm = -1 if h.arm == i else h.arm; e("geflohen", {"ziel": i}); if lebende().is_empty(): ausgang = "sieg"; e("sieg")
		"stiehlt": g["dieb"] = int(g.get("dieb", 0)) + int(t[1]); e("gestohlen", {"ziel": i, "n": t[1]})
		_: push_error("Unbekannte Gegneraktion " + str(t[0]))
## Schnappt eine Karte aus der Ablage, sonst vom Ziehstapel. Sie kommt zurueck, wenn er faellt.
func _nimm(i: int, g: Dictionary) -> void:
	for l: Array in [ablage, zieh]:
		var o := []; for k in l.size(): if not Blatt.hindernis(l[k].id): o.append(k)
		if o.is_empty(): continue
		var n: int = o[z.randi_range(0, o.size() - 1)]; g.karten.append(l[n]); e("geschnappt", {"ziel": i, "karte": l[n]})
		if l == zieh: _aus_dem_stapel(n)
		else: l.remove_at(n)
		return
## Was Gegner i vorhat, fertig ausgerechnet: Hiebe als [Schaden, Zahl, saugt], dazu die uebrigen Absichten
func absicht(i: int) -> Dictionary:
	var g := gegner[i]; var o := {"hiebe": [], "sonst": []}; if g.starr > 0: o.sonst.append("starr"); return o
	var halb := int(g.blendung); var hell := g if halb == 0 else g.merged({"blendung": 0}, true)      # Blendung halbiert nur so viele Hiebe, wie sie zaehlt, der Rest trifft voll
	for t: Array in tun_von(i):
		if t[0] in Gegner.HIEBE:
			var n: int = t[2] if t.size() > 2 else 1; var h_ := mini(halb, n); halb -= h_
			if h_ > 0: o.hiebe.append([hieb(g, t[1]), h_, t[0]])
			if n > h_: o.hiebe.append([hieb(hell, t[1]), n - h_, t[0]])
		else: o.sonst.append(t[0])
	return o
## Was nach dem jetzigen Vorhaben kaeme, wenn Karten das Karussell weiterdrehen: [Bild, Zahl], leer fuer den freien Platz
func naechste(i: int, n: int) -> Array:
	var g := gegner[i]; var d: Dictionary = Gegner.D[g.id]; var f: Array = d.wut if g.wut else d.folge; var o := []
	for j in n:
		var t: Array = d.zuege[f[(int(g.schritt) + j) % f.size()]].tun; var h_: Array = t.filter(func(q: Array) -> bool: return q[0] in Gegner.HIEBE)
		if t.all(func(q: Array) -> bool: return q[0] == "wucht"): o.append(["", ""])
		elif h_.is_empty(): o.append(["zeichen/panzer", ""])
		else: o.append(["zeichen/pferd", str(hieb(g, h_[0][1])) + ("×%d" % h_[0][2] if h_[0].size() > 2 else "")])
	return o
## Summe aller angekuendigten Hiebe, eigene Muerbe schon eingerechnet. Was der Arm oder der Berg abfaengt, zaehlt nicht mit
func drohender_schaden() -> int:
	var s := 0; var muerb: int = h.muerbe; var nein: int = h.nein; var arm: int = h.arm
	for i in lebende():
		for a: Array in absicht(i).hiebe:
			for n: int in a[1]:
				if i == arm: arm = -1; continue
				if nein > 0: nein -= 1; continue
				s += a[0] * 3 / 2 if muerb > 0 else a[0]; muerb -= 1
	return s
