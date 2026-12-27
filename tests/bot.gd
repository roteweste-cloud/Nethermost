class_name Bot
## Spielt ganze Runs ohne Anzeige. art: "zufall", "gierig" (eine Karte voraus) oder "plan" (Strahlsuche ueber den ganzen Zug).
## vorliebe: Adern, aus denen er Karten nimmt. Leer = wahllos.
const STRAHL := {"gierig": 1, "plan": 6}
const TIEFE := 9
## Grobe Einschaetzung fuer die Kartenwahl, 0 bis 10
const WERT := {
	"anreissen": 5, "haarriss": 6, "durchbruch": 6, "kurze_schlaege": 4, "abklopfen": 5, "keil": 6, "nachsetzen": 6, "klueftung": 8, "absplittern": 6, "sollbruch": 6, "bergschlag": 7,
	"strebe": 5, "nachkeilen": 5, "rauben": 6, "schulterstoss": 6, "verzug": 6, "tuerstock": 7, "gewoelbe": 6, "zimmerung": 5, "einsturz": 7, "grundpfeiler": 9, "widerlager": 7,
	"schraemen": 6, "wetterzug": 6, "schlagwetter": 7, "aufwirbeln": 5, "grober_hieb": 5, "staubtuch": 6, "funkenschlag": 7, "auskehren": 5, "russlunge": 6, "kettenzuendung": 8, "zweiter_atem": 8,
	"gebirgsdruck": 7, "setzriss": 7, "verdaemmen": 6, "kohlenstoss": 5, "bohrmehl": 5, "sprengloch": 8, "lampe": 5, "schichtwechsel": 4, "henkelmann": 6, "hauen": 1, "ducken": 2, "durchatmen": 3}
const QUELLE := {"risse": ["anreissen", "haarriss", "abklopfen", "klueftung", "setzriss", "gebirgsdruck", "keil"], "stuetzen": ["strebe", "verzug", "tuerstock", "grundpfeiler"], "staub": ["schraemen", "aufwirbeln", "grober_hieb", "zweiter_atem", "bohrmehl", "kohlenstoss"]}
const ERTRAG := {"risse": ["durchbruch", "absplittern", "bergschlag", "sprengloch", "nachsetzen"], "stuetzen": ["rauben", "einsturz", "schulterstoss", "gewoelbe", "widerlager", "gebirgsdruck", "setzriss"], "staub": ["schlagwetter", "kettenzuendung", "staubtuch", "funkenschlag", "auskehren", "russlunge", "verdaemmen", "sprengloch"]}
const SCHICHTWERT := {"klueftung": 9.0, "sollbruch": 5.0, "zimmerung": 4.0, "grundpfeiler": 13.0, "widerlager": 8.0, "russlunge": 5.0, "zweiter_atem": 9.0, "gebirgsdruck": 5.0, "kohlenstoss": 3.0, "bohrmehl": 3.0}

var art := "plan"
var vorliebe: Array = []
var w := RandomNumberGenerator.new()
var protokoll := {"gegner": {}, "gewaehlt": {}, "gesehen": {}, "gespielt": {}, "zuege": []}
var _hat := {}                # was das Deck kann, fuer die Bewertung

func _zaehle(id: String, was: String, n := 1) -> void: protokoll[was][id] = protokoll[was].get(id, 0) + n

# --- Kampf ---
func kaempfe(k: Kampf, deck: Array) -> void:
	_hat = {}
	for a: String in ERTRAG: for c: Dictionary in deck: if c.id in ERTRAG[a]: _hat[a] = _hat.get(a, 0) + 1
	while k.ausgang == "":
		if art == "zufall": _wuerfle(k)
		else: _plane(k)
		if k.ausgang == "": k.beende_zug(_behalte(k))
		if k.zug > 60: k.verliere(9999)
func _wuerfle(k: Kampf) -> void:
	while k.ausgang == "":
		var o := []
		for i in k.hand.size(): if k.kann(i): o.append(i)
		if o.is_empty(): return
		var l := k.lebende(); k.spiele(o[w.randi_range(0, o.size() - 1)], l[w.randi_range(0, l.size() - 1)])
func _behalte(k: Kampf) -> Array:
	var l := k.hand.filter(func(c: Dictionary) -> bool: return c.id != "staub"); l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _haltewert(a) > _haltewert(b))
	return l.slice(0, k.taschen()).map(func(c: Dictionary) -> int: return c.nr)
func _haltewert(c: Dictionary) -> float: return WERT.get(c.id, 0) + (1.0 if c.plus else 0.0) + Blatt.kosten(c) * 0.5
func _plane(k: Kampf) -> void:
	while k.ausgang == "":
		var weg := _suche(k); if weg.is_empty(): return
		for s: Array in weg:
			# Karten ueber ihre Kennung wiederfinden, die Reihenfolge der Hand kann sich aendern
			var n := -1
			for i in k.hand.size(): if k.hand[i].id == s[0] and k.hand[i].plus == s[1]: n = i; break
			if n < 0 or not k.kann(n): break
			var vorher := k.hand.size(); var id: String = s[0]
			if not k.spiele(n, s[2]): break
			_zaehle(id, "gespielt")
			if k.ausgang != "" or k.hand.size() != vorher - 1: break       # etwas gezogen: neu nachdenken
func _suche(k: Kampf) -> Array:
	var a := k.kopie(w.randi()); a.mische(a.zieh); var bester := bewerte(a); var weg := []; var strahl := [[a, [], bester]]; var breite: int = STRAHL[art]
	for t in TIEFE:
		var neu := []; var da := {}
		for s: Array in strahl:
			var b: Kampf = s[0]; if b.ausgang != "": continue
			var schon := {}
			for i in b.hand.size():
				var c: Dictionary = b.hand[i]; if c.id == "staub" or not b.kann(i): continue
				var kn: String = c.id + ("+" if c.plus else ""); if schon.has(kn): continue
				schon[kn] = true
				for ziel: int in b.lebende() if Blatt.daten(c.id).ziel == "einer" else [-1]:
					var d := b.kopie(w.randi()); d.spiele(i, ziel); var p := bewerte(d); var h := hash([snappedf(p, 0.01), d.h.licht, d.hand.size()])
					if da.has(h): continue
					da[h] = true; neu.append([d, s[1] + [[c.id, c.plus, ziel]], p])
		if neu.is_empty(): break
		neu.sort_custom(func(x: Array, y: Array) -> bool: return x[2] > y[2]); strahl = neu.slice(0, breite)
		if strahl[0][2] > bester + 0.001: bester = strahl[0][2]; weg = strahl[0][1]
		elif art == "gierig": break
	return weg

## Wie gut ist die Lage, wenn der Zug jetzt endet? Einheit: ungefaehr ein Lebenspunkt
func bewerte(k: Kampf) -> float:
	if k.ausgang == "sieg": return 1000.0 + k.h.leben
	if k.ausgang == "tod": return -1000.0
	var droht: int = maxi(k.drohender_schaden() - int(k.h.deckung), 0); var st := k.stuetzen.duplicate(); var rest := droht
	while rest > 0 and not st.is_empty():
		if st[0] > rest: st[0] -= rest; rest = 0
		else: rest -= st[0]; st.pop_front()
	var p: float = -rest * (1.0 + 12.0 / maxf(k.h.leben, 1.0)); if rest >= k.h.leben: p -= 500.0
	p += k.h.leben
	var fl := k.f_leben; var masse := 0.0
	for i in k.lebende():
		var g := k.gegner[i]; masse += g.leben; p -= (g.leben + g.deckung * 0.5) * 0.36 / fl + 3.0 + g.wucht * 0.8
		if g.risse > 0: p += minf(g.risse * (1.0 if _hat.get("risse", 0) > 0 else 0.25), g.leben * 0.3) / fl
	var bleibt := clampf(masse / fl / 45.0, 0.2, 2.2)
	var weg: int = 0 if k.m("splittert_nie", false) else maxi(2 - int(k.schichten.get("zimmerung", 0)), 0)
	for n: int in st: p += maxf(n - weg, 0) * 0.42 + (0.8 if _hat.get("stuetzen", 0) > 0 else 0.2)
	for s: String in k.schichten: p += SCHICHTWERT[s] * bleibt * (1.0 if k.schichten[s] < 3 else 1.3)
	p += k.h.wucht * 4.0 * bleibt + k.h.licht * 0.05
	var staub := Ader.staub_in(k.ablage) + Ader.staub_in(k.zieh)
	p -= staub * (0.15 if _hat.get("staub", 0) > 1 else 0.7)
	var hs := Ader.staub_in(k.hand); if k.m("staub_bleibt", false) and hs > 0: p += hs * 0.8 if _hat.get("staub", 0) > 0 else -hs * 1.0
	for c: Dictionary in k.hand: if c.id != "staub": p += WERT.get(c.id, 0) * 0.06
	return p

# --- Ausserhalb des Kampfes ---
func passt(id: String) -> bool:
	if vorliebe.is_empty(): return true
	for a: String in Blatt.daten(id).ader: if not a in vorliebe: return false
	return true
func kartenwert(c: Dictionary, deck: Array) -> float:
	if not passt(c.id): return -1.0
	var p: float = WERT[c.id] + (1.5 if c.plus else 0.0); var gleich := 0; var q := {}; var er := {}
	for d: Dictionary in deck:
		if d.id == c.id: gleich += 1
		for a: String in QUELLE: if d.id in QUELLE[a]: q[a] = q.get(a, 0) + 1
		for a: String in ERTRAG: if d.id in ERTRAG[a]: er[a] = er.get(a, 0) + 1
	p -= gleich * (0.8 if Blatt.daten(c.id).art != "schicht" else 1.5)
	if not vorliebe.is_empty():
		for a: String in QUELLE: if c.id in QUELLE[a]: p += clampf(er.get(a, 0) * 1.5 - q.get(a, 0) + 1.0, -2.0, 1.5)
		for a: String in ERTRAG: if c.id in ERTRAG[a]: p += clampf(q.get(a, 0) * 0.7 - er.get(a, 0), -2.0, 2.0)
	return p - maxf(deck.size() - 18, 0) * 0.35
func waehle(karten: Array, deck: Array) -> int:
	if vorliebe.is_empty(): return w.randi_range(0, karten.size() - 1) if deck.size() < 24 else -1
	var b := -1; var bp := 4.4
	for i in karten.size(): var p := kartenwert(karten[i], deck); if p > bp: bp = p; b = i
	return b
func _wegwert(l: Lauf, e: int, s: int, tief: int) -> float:
	var k: Dictionary = l.plan[e][s]; var anteil := float(l.leben) / l.leben_max; var p := 0.0
	match k.art:
		"brocken": p = 3.5 if anteil > 0.75 and l.deck.size() > 13 else -3.0
		"fuellort": p = 1.5 + (1.0 - anteil) * 3.0
		"troedler": p = 2.5 if l.lohn > 140 else 0.5
		"fund": p = 1.2
		"kampf": p = 1.4 if anteil > 0.5 else -0.5
	if tief <= 0 or k.nach.is_empty(): return p
	var b := -99.0
	for n: int in k.nach: b = maxf(b, _wegwert(l, e + 1, n, tief - 1))
	return p + b * 0.8
func _liebste(l: Lauf) -> String:
	if l.angebot.wahl.filter(func(a: String) -> bool: return a in vorliebe).is_empty(): return l.angebot.wahl[0]
	for a: String in l.adern(): if a in vorliebe and a in l.angebot.wahl: return a
	return l.angebot.wahl.filter(func(a: String) -> bool: return a in vorliebe)[0]
func _schlechteste(l: Lauf) -> int:
	var b := 0; var bp := 99.0
	for i in l.deck.size(): var p: float = WERT[l.deck[i].id] + (2 if l.deck[i].plus else 0) + (0.0 if passt(l.deck[i].id) else -1.5); if p < bp: bp = p; b = i
	return b
func _beste(l: Lauf) -> int:
	var b := 0; var bp := -99.0
	for i in l.deck.size(): var p := kartenwert(l.deck[i], []) + (1.0 if l.deck[i].plus else 0.0); if p > bp: bp = p; b = i
	return b
func _schaerfste(l: Lauf) -> int:
	var b := -1; var bp := -1.0
	for i in l.deck.size(): if not l.deck[i].plus: var p: float = WERT[l.deck[i].id]; if p > bp: bp = p; b = i
	return b

## Was eine Wirkung aus einem Fund ungefaehr wert ist, in Lebenspunkten
func _fundwert(l: Lauf, t: Array) -> float:
	var not_ := 1.0 + 1.5 * (1.0 - float(l.leben) / l.leben_max)
	match t[0]:
		"lohn": return int(t[1]) * 0.11
		"leben": return -99.0 if l.leben + int(t[1]) < 12 else int(t[1]) * not_
		"heile": return minf(t[1], l.leben_max - l.leben) * 0.8
		"heile_p": return minf(l.leben_max * int(t[1]) / 100, l.leben_max - l.leben) * 0.8
		"max": return int(t[1]) * 1.6
		"erz": return int(t[1]) * 0.5
		"relikt": return 15.0
		"karten", "karte_rang": return 7.0
		"karte": return 3.0
		"schaerfe": return 5.0 * int(t[1])
		"wahl": return {"schaerfen": 7.0, "entfernen": 7.0, "verdoppeln": 6.0, "tauschen": 6.0}[t[1]]
		"kampf": return -14.0 * not_ + 12.0
		"glueck":
			var a := 0.0; var b := 0.0
			for u: Array in t[2]: a += _fundwert(l, u)
			for u: Array in t[3]: b += _fundwert(l, u)
			return a * int(t[1]) / 100.0 + b * (1.0 - int(t[1]) / 100.0)
	return 0.0
func _fundwahl(l: Lauf) -> int:
	var f := l.fund(); var b := f.wahl.size() - 1 as int; var bp := -999.0
	for i in f.wahl.size():
		if not l.fund_geht(i): continue
		var p := 0.0; for t: Array in f.wahl[i].tun: p += _fundwert(l, t)
		if p > bp: bp = p; b = i
	return b
## auf = ab dieser Sohle faehrt er nach dem Waechter auf, wenn er angeschlagen ist
func run(saat: int, bis_sohle := 12, ausbau := {}, auf := 99) -> Lauf:
	w.seed = saat * 7919 + 13; var l := Lauf.neu(saat, ausbau)
	while l.phase != "ende":
		match l.phase:
			"weg":
				var o := l.moeglich(); var b: int = o[0]; var bp := -999.0
				if art == "zufall": b = o[w.randi_range(0, o.size() - 1)]
				elif l.etage < Weg.ETAGEN - 1:
					for s: int in o: var p := _wegwert(l, l.etage + 1, s, 6); if p > bp: bp = p; b = s
				l.gehe(b)
			"kampf":
				var k := l.beginne_kampf(true); var vor := l.leben; var n := "%d %s" % [l.sohle, "+".join(l.angebot.gegner)]; var kn: String = l.knoten().art; kaempfe(k, l.deck); l.beende_kampf(k)
				var g: Array = protokoll.gegner.get(n, [0, 0, 0, 0, kn]); g[0] += 1; g[1] += vor - k.h.leben; g[2] += 1 if k.ausgang == "tod" else 0; g[3] += k.zug; protokoll.gegner[n] = g
			"beute":
				if art != "zufall" and l.wuehlen > 0 and l.angebot.lohn > 0 and not vorliebe.is_empty() and waehle(l.angebot.karten, l.deck) < 0: l.wuehle()
				var n := waehle(l.angebot.karten, l.deck) if art != "zufall" else w.randi_range(-1, l.angebot.karten.size() - 1)
				for c: Dictionary in l.angebot.karten: _zaehle(c.id, "gesehen")
				if n >= 0: _zaehle(l.angebot.karten[n].id, "gewaehlt")
				l.nimm_beute(n)
			"schlussstein": l.nimm_schlussstein(_liebste(l) if not vorliebe.is_empty() else l.angebot.wahl[w.randi_range(0, l.angebot.wahl.size() - 1)])
			"truhe": l.nimm_truhe()
			"rast":
				var s := _schaerfste(l); if l.leben > l.leben_max * 0.6 and s >= 0: l.schaerfe(s)
				else: l.raste()
			"handel":
				if art != "zufall":
					if l.entferne(_schlechteste(l)): pass
					for i in range(l.angebot.waren.size() - 1, -1, -1):
						var x: Dictionary = l.angebot.waren[i]; if x.was == "relikt" or kartenwert(x, l.deck) >= 7.5: l.kaufe(i)
				l.verlasse()
			"fund":
				var i := _fundwahl(l)
				if art == "zufall": i = w.randi_range(0, 2); i = i if l.fund_geht(i) else 2
				_zaehle("%s %d" % [l.angebot.id, i], "gewaehlt"); l.waehle_fund(i)
			"auswahl":
				var o := l.waehlbar(l.angebot.tun); var i: int = o[w.randi_range(0, o.size() - 1)]
				if art != "zufall": i = _schaerfste(l) if l.angebot.tun == "schaerfen" else _schlechteste(l) if l.angebot.tun in ["entfernen", "tauschen"] else _beste(l)
				l.waehle_karte(i)
			"wende": if l.sohle >= bis_sohle or (l.sohle >= auf and l.leben < l.leben_max * 0.7): l.fahre_auf()
			else: l.tiefer()
			"verwerfung": l.nimm_verwerfung(l.angebot.wahl[w.randi_range(0, l.angebot.wahl.size() - 1)])
	return l
