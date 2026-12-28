class_name Kampf
extends Wirkung
## Ablauf eines Kampfes: beginnen, Karten spielen, Zug beenden, Gegner handeln.
## Gleiche Angaben und gleiche Eingaben ergeben immer denselben Kampf.

const ZIEHEN := 5
const DUENNE_LUFT := 14      # so viele Karten je Zug sind frei, jede weitere kostet 1 Leben
const UNRUHE := 11           # so viele Zuege bleibt der Berg ruhig, danach +25 % Gegnerschaden je Zug

## o: leben, max, deck, relikte, schluss, verwerfungen, gegner (Kennungen), sohle, saat, traenke, art (kampf, brocken, waechter)
var sohle := 1
static func beginne(o: Dictionary) -> Kampf:
	var k := Kampf.new(); k.z.seed = o.saat; k.h.leben = o.leben; k.h.max = o.max; k.stumm = o.get("stumm", false); k.sohle = o.sohle; k.traenke = o.get("traenke", []).duplicate(); k.mod["gross"] = o.get("art", "kampf") != "kampf"
	k.f_leben = Tiefe.leben(o.sohle); k.f_schaden = Tiefe.schaden(o.sohle)
	for r: String in o.get("relikte", []): k._quelle(Relikte.mit(r, o.get("patina", {}).get(r, [0, -1])))
	for q: Dictionary in o.get("quellen", []): k._quelle(q)
	if o.get("funke", false): k.mod.erase("funke")
	if o.get("schluss", "") != "": k._quelle(Relikte.SCHLUSSSTEINE[o.schluss])
	for v: String in o.get("verwerfungen", []): k._quelle(Tiefe.VERWERFUNGEN[v])
	k.zieh = o.deck.duplicate(); k.mische(k.zieh)
	k.h.lichtmax += int(k.m("licht")); if o.get("art", "") == "brocken": k.f_leben *= 1.0 + int(k.m("brocken_leben")) / 100.0
	for id: String in o.gegner: k.rufe(id)
	k.loese("kampfstart"); k._zugbeginn(); return k
func _quelle(q: Dictionary) -> void:
	for n: String in q.get("mod", {}):
		var v: Variant = q.mod[n]
		if v is bool: mod[n] = v
		elif n in ["risse_je", "stuetzen_max", "erster_treffer", "duenne_luft", "unruhe"]: mod[n] = v   # Grenzwerte ersetzen, alles andere addiert sich
		else: mod[n] = mod.get(n, 0) + v
	for p: Array in q.get("haken", []): haenge_an(p[0], p[1])
func rufe(id: String) -> void:
	var g := Gegner.neu(id, z, f_leben); g.deckung += roundi((int(m("gegner_deckung")) + Gegner.D[id].get("eigen", {}).get("kruste", 0)) * f_leben); g.wucht += int(m("gegner_wucht")); gegner.append(g); Gegner.plane(g, z); e("gegner", {"ziel": gegner.size() - 1})

## Billige Kopie zum Vorausdenken. Neuer Zufall, damit niemand in den echten Ziehstapel schaut.
func kopie(saat: int) -> Kampf:
	var k := Kampf.new(); k.h = h.duplicate(); k.stuetzen = stuetzen.duplicate(); k.gegner = gegner.duplicate(true)
	k.zieh = zieh.duplicate(); k.hand = hand.duplicate(); k.ablage = ablage.duplicate(); k.raus = raus.duplicate()
	k.schichten = schichten.duplicate(); k.praeg_weg = praeg_weg.duplicate(); k.haken = haken; k.mod = mod; k.zaehl = zaehl.duplicate(); k.zug = zug; k.gespielt = gespielt
	k.traenke = traenke.duplicate(); k.frische_nr = frische_nr; k.letzte = letzte; k.sohle = sohle
	k.f_leben = f_leben; k.f_schaden = f_schaden; k.ausgang = ausgang; k.stumm = true; k.z.seed = saat; return k

# --- Vorschau fuer die Anzeige ---
func schnappschuss() -> Dictionary:
	var d := super(); d["absichten"] = []
	for i in gegner.size(): d.absichten.append(absicht(i) if lebt(i) and gegner[i].absicht != "" else {"hiebe": [], "sonst": []})
	return d
## So viel Leben kostet der angekuendigte Gegnerzug, wenn die Heldin jetzt aufhoert: Er wird an einer Kopie durchgespielt.
func drohender_verlust() -> int:
	var k := kopie(1); k._zugende(); if k.ausgang == "": k._gegnerzug()
	return h.leben - k.h.leben
## Kopie, in der die Karte schon gespielt ist. Was sie ziehen wuerde, bleibt verdeckt.
func probe(n: int, ziel: int) -> Kampf:
	var k := kopie(1); k.zieh = []; for i in 40: k.zieh.append({"id": "verdeckt", "plus": false, "nr": -2})
	k.spiele(n, ziel); return k
func probe_trank(n: int, ziel: int) -> Kampf:
	var k := kopie(1); k.zieh = []; for i in 40: k.zieh.append({"id": "verdeckt", "plus": false, "nr": -2})
	k.trinke(n, ziel); return k

# --- Speichern ---
const FELDER := ["h", "stuetzen", "gegner", "zieh", "hand", "ablage", "raus", "schichten", "haken", "mod", "zaehl", "zug", "gespielt", "verlauf", "praeg_weg", "frische_nr", "traenke", "letzte", "sohle", "f_leben", "f_schaden", "ausgang"]
func sichern() -> Dictionary:
	var d := {"saat": z.seed, "stand": z.state}
	for f: String in FELDER: var v: Variant = get(f); d[f] = v.duplicate(true) if v is Array or v is Dictionary else v
	return d
static func laden(d: Dictionary) -> Kampf:
	var k := Kampf.new()
	for f: String in FELDER:
		var v: Variant = d[f]
		if f == "stuetzen": k.stuetzen.assign(v)
		elif f == "gegner": k.gegner.assign(v.map(func(g: Dictionary) -> Dictionary: return g.duplicate(true)))
		else: k.set(f, v.duplicate(true) if v is Array or v is Dictionary else v)
	k.z.seed = d.saat; k.z.state = d.stand; return k

# --- Zug der Heldin ---
func _zugbeginn() -> void:
	zug += 1; gespielt = 0; zaehl.staub_zug = 0; zaehl.angriffe_zug = 0; h.deckung = mini(h.deckung, int(schichten.get("festung", 0))); h.wucht_zug = 0; h.geist = 0
	for g in gegner: g.heute = 0
	if zug > 1: splittere()
	h.licht = maxi(h.lichtmax - h.dunkel, 0) + h.morgen_licht; h.dunkel = 0; h.morgen_licht = 0; e("zug", {"n": zug})
	if zug == 1: loese("erster_zug")
	loese("zugstart"); if ausgang != "": return
	var warm: bool = m("warm", false); var n: int = ZIEHEN + int(m("ziehen_mehr")) + h.morgen_karten + (int(m("start_ziehen")) if zug == 1 else 0) - (0 if warm else h.klamm); h.klamm = 0; h.morgen_karten = 0
	ziehe(maxi(n, 1)); if h.frost > 0 and not warm: _friere(h.frost)
	h.frost = 0; loese("gezogen")
## Frost: so viele Karten der neuen Hand sind in diesem Zug nicht spielbar
func _friere(n: int) -> void:
	var l := []; for i in hand.size(): if Blatt.kosten(hand[i]) >= 0: l.append(i)
	mische(l); for i: int in l.slice(0, n): hand[i] = hand[i].duplicate(); hand[i]["eis"] = true
	e("gefroren")
## Praegung wirkt je Karte einmal im Kampf. Hier steht, welche schon verbraucht sind ("*" = die Zusatzkarte der Meisterpraegung)
var praeg_weg := {}
func _entpraege(id: String) -> void:
	praeg_weg[id] = true
	for l: Array in [zieh, hand, ablage, raus]:
		for i in l.size(): if l[i].id == id and l[i].get("praeg", 0) > 0: l[i] = l[i].duplicate(); l[i].praeg = 0      # Kopie: Das Deck des Laufs bleibt unberuehrt
func kosten(k: Dictionary) -> int: return Blatt.kosten(k)
func kann(n: int) -> bool:
	if ausgang != "" or n < 0 or n >= hand.size(): return false
	var c := kosten(hand[n]); return c >= 0 and c <= h.licht
## Spielt Karte n der Hand auf Gegner ziel. Karten ohne Ziel uebergeben -1.
func spiele(n: int, ziel := -1) -> bool:
	if not kann(n): return false
	var k: Dictionary = hand[n]; var d := Blatt.daten(k.id)
	if d.ziel == "einer" and not lebt(ziel): return false
	var c := kosten(k); h.licht -= c; hand.remove_at(n); gespielt += 1; zaehl.karten += 1; zaehl.karten_hoch = maxi(zaehl.karten_hoch, gespielt); verlauf[k.id] = int(verlauf.get(k.id, 0)) + 1; e("gespielt", {"karte": k, "ziel": ziel})
	if gespielt > int(m("duenne_luft", DUENNE_LUFT)): e("duenne_luft"); verliere(1)
	if ausgang == "":
		var w := Blatt.werte(k); var mal := 1
		if d.art == "angriff" and h.echo > 0: h.echo -= 1; mal = 2
		for q in mal: for t: Array in d.tun: if ausgang == "": call("w_" + t[0], t, w, ziel)
		if d.art == "angriff": zaehl.angriffe += 1; zaehl.angriffe_zug += 1; loese("angriff", ziel if lebt(ziel) else zufallsziel(), zaehl.angriffe)
		elif d.art == "handgriff": zaehl.handgriffe += 1; loese("handgriff", -1, zaehl.handgriffe)
		elif d.art == "schicht": loese("schicht_gespielt")
		if c == 0 and not d.get("alles", false): loese("gratis")
		elif c >= 2: loese("teuer")
		loese("karte", -1, zaehl.karten); loese("karte_zug", -1, gespielt); _takte()
		var p: int = k.get("praeg", 0)
		if p > 0:
			_entpraege(k.id); if Blatt.haupt(k) == "": decke(Blatt.PRAEG_DECKUNG[p])
			if p >= 3 and ausgang == "" and not praeg_weg.has("*"): praeg_weg["*"] = true; ziehe(1)
			k = k.duplicate(); k.praeg = 0
	# Schichten bleiben im Kampf liegen, Einmaliges ist verbraucht
	if k.id != "zwilling": letzte = k
	if d.art == "schicht" or Blatt.einmalig(k):
		raus.append(k); if d.art != "schicht": zaehl.verbraucht += 1; loese("verbraucht", -1, zaehl.verbraucht)
	else: ablage.append(k)
	return true
## Gegner, die Karten mitzaehlen: ["karten", n, [Handlungen]] unter "takt"
func _takte() -> void:
	for i in gegner.size():
		var t: Array = Gegner.D[gegner[i].id].get("takt", []); if t.is_empty() or not lebt(i) or ausgang != "": continue
		gegner[i].takt += 1; if gegner[i].takt < int(t[0]): continue
		gegner[i].takt = 0; e("takt", {"ziel": i}); for a: Array in t[1]: if ausgang == "" and lebt(i): _handle(i, gegner[i], a)
## Trinkt Trank n auf Gegner ziel. Kostet kein Licht und zaehlt nicht als Karte.
func kann_trinken(n: int) -> bool: return ausgang == "" and n >= 0 and n < traenke.size() and not Traenke.D[traenke[n]].get("von_selbst", false)
func trinke(n: int, ziel := -1) -> bool:
	if not kann_trinken(n): return false
	var id: String = traenke[n]; var d: Dictionary = Traenke.D[id]; if d.ziel == "einer" and not lebt(ziel): return false
	traenke.remove_at(n); zaehl.traenke += 1; e("trank", {"id": id, "ziel": ziel}); var w := Traenke.werte(id, sohle, int(m("trank_mehr")))
	for t: Array in d.tun: if ausgang == "": call("w_" + t[0], t, w, ziel if d.ziel == "einer" else -1)
	loese("trank", -1, zaehl.traenke); return true
func taschen() -> int: return maxi(1 + int(m("taschen")) + int(schichten.get("vorrat", 0)), 0)
func _zugende() -> void:
	loese("zugende"); if h.zehrung > 0 and ausgang == "": var n: int = h.zehrung; h.zehrung = n * 2 / 3; e("zehrt", {"n": n}); verliere(n)
## behalten: Nummern (nr) der Karten, die in der Brusttasche bleiben
func beende_zug(behalten: Array = []) -> void:
	if ausgang != "": return
	_zugende(); if ausgang != "": return
	var bleibt := []; var frei := taschen(); var staub_bleibt: bool = m("staub_bleibt", false)
	for q: Dictionary in hand:
		var k := q; if k.has("eis"): k = k.duplicate(); k.erase("eis")
		if k.id == "staub" and staub_bleibt: bleibt.append(k)
		elif Blatt.daten(k.id).get("bleibt", false): bleibt.append(k)
		elif frei > 0 and Blatt.daten(k.id).art != "staub" and k.nr in behalten: bleibt.append(k); frei -= 1
		else: ablage.append(k)
	hand = bleibt; e("zugende"); _gegnerzug()
	if ausgang == "": _zugbeginn()

# --- Zug der Gegner ---
func unruhe() -> float: return pow(1.25, maxi(zug - int(m("unruhe", UNRUHE)), 0))
## Schaden eines Hiebs, so wie er angezeigt wird und trifft
func hieb(g: Dictionary, n: int) -> int:
	var s := roundi((n + g.wucht) * f_schaden * unruhe()); return s / 2 if g.blendung > 0 else s
## Wer alle anfeuert, wirkt erst nach dem Gegnerzug. Sonst traefen die Uebrigen haerter, als sie angekuendigt haben. Aus demselben Grund steht in den Daten der Hieb vor eigener Wucht und Muerbe.
var _anfeuern := 0
func _gegnerzug() -> void:
	_anfeuern = 0
	for i in gegner.size():
		var g := gegner[i]; if g.leben <= 0: continue
		g.deckung = 0
		if g.starr > 0: g.starr -= 1; e("starr", {"ziel": i})      # bleibt bei seinem Vorhaben
		else:
			e("gegnerzug", {"ziel": i, "was": g.absicht})
			for t: Array in Gegner.zug(g).tun:
				_handle(i, g, t); if ausgang != "": return
				if g.leben <= 0: break
			if g.leben <= 0: continue
			var mehr := eigen(i, "waechst"); if mehr > 0: g.wucht += mehr; e("staerker", {"ziel": i, "n": mehr})
			Gegner.plane(g, z)
		var kruste := eigen(i, "kruste"); if kruste > 0: g.deckung += roundi(kruste * f_leben); e("panzer", {"ziel": i})
	if _anfeuern > 0: for k in lebende(): gegner[k].wucht += _anfeuern; e("staerker", {"ziel": k, "n": _anfeuern})
func _handle(i: int, g: Dictionary, t: Array) -> void:
	match t[0]:
		"hieb", "saugt":
			for n in (t[2] if t.size() > 2 else 1):
				var s := hieb(g, t[1]); if g.blendung > 0: g.blendung -= 1
				var vor: int = h.leben; e("hieb", {"von": i, "schaden": s}); getroffen(i, s); if ausgang == "": loese("angegriffen", i)
				if t[0] == "saugt" and h.leben < vor and g.leben > 0: g.leben = mini(g.leben + roundi((vor - h.leben) * f_leben / f_schaden), g.max); e("geheilt", {"ziel": i})
				if ausgang != "" or g.leben <= 0: return
		"platzt": var s := hieb(g, t[1]); e("hieb", {"von": i, "schaden": s}); getroffen(i, s); if ausgang == "" and g.leben > 0: g.leben = 0; g.wieder = true; _stirbt(i)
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
		"flieht": h.beute -= int(g.get("dieb", 0)); g.leben = 0; e("geflohen", {"ziel": i}); if lebende().is_empty(): ausgang = "sieg"; e("sieg")
		"stiehlt": g["dieb"] = int(g.get("dieb", 0)) + int(t[1]); e("gestohlen", {"ziel": i, "n": t[1]})
		_: push_error("Unbekannte Gegneraktion " + str(t[0]))
## Schnappt eine Karte aus der Ablage, sonst vom Ziehstapel. Sie kommt zurueck, wenn er faellt.
func _nimm(i: int, g: Dictionary) -> void:
	for l: Array in [ablage, zieh]:
		var o := []; for k in l.size(): if Blatt.daten(l[k].id).art != "staub": o.append(k)
		if o.is_empty(): continue
		var n: int = o[z.randi_range(0, o.size() - 1)]; g.karten.append(l[n]); e("geschnappt", {"ziel": i, "karte": l[n]}); l.remove_at(n); return
## Was Gegner i vorhat, fertig ausgerechnet: Hiebe als [Schaden, Zahl, saugt], dazu die uebrigen Absichten
func absicht(i: int) -> Dictionary:
	var g := gegner[i]; var o := {"hiebe": [], "sonst": []}; if g.starr > 0: o.sonst.append("starr"); return o
	for t: Array in Gegner.zug(g).tun:
		if t[0] in Gegner.HIEBE: o.hiebe.append([hieb(g, t[1]), t[2] if t.size() > 2 else 1, t[0]])
		else: o.sonst.append(t[0])
	return o
## Summe aller angekuendigten Hiebe, eigene Muerbe schon eingerechnet
func drohender_schaden() -> int:
	var s := 0; var muerb: int = h.muerbe
	for i in lebende():
		for a: Array in absicht(i).hiebe:
			for n: int in a[1]: s += a[0] * 3 / 2 if muerb > 0 else a[0]; muerb -= 1
	return s
