class_name Kampf
extends Wirkung
## Ablauf eines Kampfes: beginnen, Karten spielen, Zug beenden, Gegner handeln.
## Gleiche Angaben und gleiche Eingaben ergeben immer denselben Kampf.

const ZIEHEN := 5
const DUENNE_LUFT := 14      # so viele Karten je Zug sind frei, jede weitere kostet 1 Leben
const UNRUHE := 11           # so viele Zuege bleibt der Berg ruhig, danach +25 % Gegnerschaden je Zug

## o: leben, max, deck, relikte, schluss, verwerfungen, gegner (Kennungen), sohle, saat
static func beginne(o: Dictionary) -> Kampf:
	var k := Kampf.new(); k.z.seed = o.saat; k.h.leben = o.leben; k.h.max = o.max; k.stumm = o.get("stumm", false)
	k.f_leben = Tiefe.leben(o.sohle); k.f_schaden = Tiefe.schaden(o.sohle)
	for r: String in o.get("relikte", []): k._quelle(Relikte.mit(r, o.get("patina", {}).get(r, [0, -1])))
	for q: Dictionary in o.get("quellen", []): k._quelle(q)
	if o.get("funke", false): k.mod.erase("funke")
	if o.get("schluss", "") != "": k._quelle(Relikte.SCHLUSSSTEINE[o.schluss])
	for v: String in o.get("verwerfungen", []): k._quelle(Tiefe.VERWERFUNGEN[v])
	k.zieh = o.deck.duplicate(); k.mische(k.zieh)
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
	var g := Gegner.neu(id, z, f_leben); g.deckung += int(round(int(m("gegner_deckung")) * f_leben)); gegner.append(g); Gegner.plane(g, z); e("gegner", {"ziel": gegner.size() - 1})

## Billige Kopie zum Vorausdenken. Neuer Zufall, damit niemand in den echten Ziehstapel schaut.
func kopie(saat: int) -> Kampf:
	var k := Kampf.new(); k.h = h.duplicate(); k.stuetzen = stuetzen.duplicate(); k.gegner = gegner.duplicate(true)
	k.zieh = zieh.duplicate(); k.hand = hand.duplicate(); k.ablage = ablage.duplicate(); k.raus = raus.duplicate()
	k.schichten = schichten.duplicate(); k.praeg_weg = praeg_weg.duplicate(); k.haken = haken; k.mod = mod; k.zaehl = zaehl.duplicate(); k.zug = zug; k.gespielt = gespielt
	k.f_leben = f_leben; k.f_schaden = f_schaden; k.ausgang = ausgang; k.stumm = true; k.z.seed = saat; return k

# --- Vorschau fuer die Anzeige ---
func schnappschuss() -> Dictionary:
	var d := super(); d["absichten"] = []
	for i in gegner.size(): d.absichten.append(absicht(i) if lebt(i) and gegner[i].absicht != "" else {"hiebe": [], "sonst": []})
	return d
## So viel Leben kostet der angekuendigte Gegnerzug, wenn die Heldin jetzt aufhoert. Deckung, Stuetzen und Schichten sind eingerechnet.
func drohender_verlust() -> int:
	var k := kopie(1); k.loese("zugende")
	for i in k.gegner.size():
		if k.ausgang != "" or not k.lebt(i): continue
		for t: Array in Gegner.zug(k.gegner[i]).tun: if t[0] in ["hieb", "nagen"] and k.ausgang == "" and k.lebt(i): k._handle(i, k.gegner[i], t)
	return h.leben - k.h.leben
## Kopie, in der die Karte schon gespielt ist. Was sie ziehen wuerde, bleibt verdeckt.
func probe(n: int, ziel: int) -> Kampf:
	var k := kopie(1); k.zieh = []; for i in 40: k.zieh.append({"id": "verdeckt", "plus": false, "nr": -2})
	k.spiele(n, ziel); return k

# --- Speichern ---
const FELDER := ["h", "stuetzen", "gegner", "zieh", "hand", "ablage", "raus", "schichten", "haken", "mod", "zaehl", "zug", "gespielt", "verlauf", "praeg_weg", "f_leben", "f_schaden", "ausgang"]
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
	zug += 1; gespielt = 0; zaehl.staub_zug = 0; h.deckung = 0
	if zug > 1: splittere()
	h.licht = maxi(h.lichtmax - h.dunkel, 0); h.dunkel = 0; e("zug", {"n": zug})
	if zug == 1: loese("erster_zug")
	loese("zugstart"); ziehe(maxi(ZIEHEN - h.klamm + (int(m("start_ziehen")) if zug == 1 else 0), 1)); h.klamm = 0; loese("gezogen")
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
	var c := kosten(k); h.licht -= c; hand.remove_at(n); gespielt += 1; zaehl.karten_hoch = maxi(zaehl.karten_hoch, gespielt); verlauf[k.id] = int(verlauf.get(k.id, 0)) + 1; e("gespielt", {"karte": k, "ziel": ziel})
	if gespielt > int(m("duenne_luft", DUENNE_LUFT)): e("duenne_luft"); verliere(1)
	if ausgang == "":
		var w := Blatt.werte(k)
		for t: Array in d.tun: call("w_" + t[0], t, w, ziel)
		if d.art == "angriff": zaehl.angriffe += 1; loese("angriff", ziel if lebt(ziel) else zufallsziel())
		if c == 0: loese("gratis")
		var p: int = k.get("praeg", 0)
		if p > 0:
			_entpraege(k.id); if Blatt.haupt(k) == "": decke(Blatt.PRAEG_DECKUNG[p])
			if p >= 3 and ausgang == "" and not praeg_weg.has("*"): praeg_weg["*"] = true; ziehe(1)
			k = k.duplicate(); k.praeg = 0
	# Schichten bleiben im Kampf liegen, Einmaliges ist verbraucht
	if d.art == "schicht" or Blatt.einmalig(k): raus.append(k)
	else: ablage.append(k)
	return true
func taschen() -> int: return 1 + int(m("taschen"))
## behalten: Nummern (nr) der Karten, die in der Brusttasche bleiben
func beende_zug(behalten: Array = []) -> void:
	if ausgang != "": return
	loese("zugende"); if ausgang != "": return
	var bleibt := []; var frei := taschen(); var staub_bleibt: bool = m("staub_bleibt", false)
	for k: Dictionary in hand:
		if k.id == "staub" and staub_bleibt: bleibt.append(k)
		elif frei > 0 and k.id != "staub" and k.nr in behalten: bleibt.append(k); frei -= 1
		else: ablage.append(k)
	hand = bleibt; e("zugende"); _gegnerzug()
	if ausgang == "": _zugbeginn()

# --- Zug der Gegner ---
func unruhe() -> float: return pow(1.25, maxi(zug - int(m("unruhe", UNRUHE)), 0))
## Schaden eines Hiebs, so wie er angezeigt wird und trifft
func hieb(g: Dictionary, n: int) -> int:
	var s := roundi((n + g.wucht) * f_schaden * unruhe()); return s / 2 if g.blendung > 0 else s
func _gegnerzug() -> void:
	for i in gegner.size():
		var g := gegner[i]; if g.leben <= 0: continue
		g.deckung = 0; e("gegnerzug", {"ziel": i, "was": g.absicht})
		for t: Array in Gegner.zug(g).tun:
			_handle(i, g, t); if ausgang != "": return
			if g.leben <= 0: break
		if g.leben <= 0: continue
		var kitt: int = Gegner.D[g.id].get("kitten", 0) + int(m("sinter")); if kitt > 0 and g.risse > 0: g.risse = maxi(g.risse - kitt, 0); e("gekittet", {"ziel": i, "n": kitt})
		Gegner.plane(g, z)
func _handle(i: int, g: Dictionary, t: Array) -> void:
	match t[0]:
		"hieb", "nagen":
			for n in (t[2] if t.size() > 2 else 1):
				var s := hieb(g, t[1]); if g.blendung > 0: g.blendung -= 1
				e("hieb", {"von": i, "schaden": s}); getroffen(i, s, t[0] == "nagen"); if ausgang != "" or g.leben <= 0: return
		"panzer": g.deckung += roundi(t[1] * f_leben); e("panzer", {"ziel": i})
		"wucht": g.wucht += t[1]; e("staerker", {"ziel": i, "n": t[1]})
		"kitten": g.risse = maxi(g.risse - int(t[1]), 0); e("gekittet", {"ziel": i, "n": t[1]})
		"heilen": g.leben = mini(g.leben + roundi(t[1] * f_leben), g.max); e("geheilt", {"ziel": i})
		"staub": staub_ablage(t[1])
		"frisst":
			var n := staub_in(ablage); ablage = ohne_staub(ablage); g.wucht += n; if n > 0: e("frisst", {"ziel": i, "n": n})
		"muerbe", "blendung", "klamm", "dunkel": h[t[0]] += t[1]; e("zustand", {"was": t[0], "n": t[1]})
		"ruf": if lebende().size() < 4: rufe(t[1])
		"flieht": h.beute -= int(g.get("dieb", 0)); g.leben = 0; e("geflohen", {"ziel": i}); if lebende().is_empty(): ausgang = "sieg"; e("sieg")
		"stiehlt": g["dieb"] = int(g.get("dieb", 0)) + int(t[1]); e("gestohlen", {"ziel": i, "n": t[1]})
		_: push_error("Unbekannte Gegneraktion " + str(t[0]))
## Was Gegner i vorhat, fertig ausgerechnet: Hiebe als [Schaden, Zahl], dazu die uebrigen Absichten
func absicht(i: int) -> Dictionary:
	var g := gegner[i]; var o := {"hiebe": [], "sonst": []}
	for t: Array in Gegner.zug(g).tun:
		if t[0] in ["hieb", "nagen"]: o.hiebe.append([hieb(g, t[1]), t[2] if t.size() > 2 else 1, t[0] == "nagen"])
		else: o.sonst.append(t[0])
	return o
## Summe aller angekuendigten Hiebe, eigene Muerbe schon eingerechnet
func drohender_schaden() -> int:
	var s := 0; var muerb: int = h.muerbe
	for i in lebende():
		for a: Array in absicht(i).hiebe:
			for n: int in a[1]: s += a[0] * 3 / 2 if muerb > 0 else a[0]; muerb -= 1
	return s
