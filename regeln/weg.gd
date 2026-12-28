class_name Weg
## Grubenplan einer Sohle: 14 Etagen mit bis zu 6 Knoten, darunter der Waechter.
## Ein Knoten ist {"art", "dunkel", "nach": Spalten der naechsten Etage}. Leere Plaetze fehlen im Woerterbuch.
const ETAGEN := 14
const SPALTEN := 6
const WEGE := 5
const TRUHE := 6                      # auf dieser Etage steht auf jedem Weg eine Truhe
const ARTEN := {"kampf": 46, "fund": 22, "brocken": 11, "fuellort": 11, "troedler": 10}
const AB := {"brocken": 4, "fuellort": 4, "troedler": 2}      # fruehestens auf dieser Etage
const NICHT_ZWEIMAL := ["brocken", "fuellort", "troedler"]    # nie zweimal hintereinander auf einem Weg

## brocken_mehr = Zuschlag in Prozent auf die Haeufigkeit der Brocken
static func neu(z: RandomNumberGenerator, brocken_mehr := 0) -> Array[Dictionary]:
	var p: Array[Dictionary] = []
	for e in ETAGEN: p.append({})
	var erste := -1
	for w in WEGE:
		var s := z.randi_range(0, SPALTEN - 1)
		if w == 1: while s == erste: s = z.randi_range(0, SPALTEN - 1)     # mindestens zwei Einstiege
		if w == 0: erste = s
		for e in ETAGEN:
			if not p[e].has(s): p[e][s] = {"art": "", "dunkel": false, "nach": []}
			if e == ETAGEN - 1: break
			var frei: Array[int] = []
			for n in [s - 1, s, s + 1]: if n >= 0 and n < SPALTEN and not _kreuzt(p[e], s, n): frei.append(n)
			var ziel: int = frei[z.randi_range(0, frei.size() - 1)]
			if not ziel in p[e][s].nach: p[e][s].nach.append(ziel); p[e][s].nach.sort()
			s = ziel
	for e in ETAGEN: for s: int in p[e]: _belege(p, e, s, z, brocken_mehr)
	return p
## Macht aus einem Fund einen Schrein. Mit eigenem Zufall, damit der Plan sonst derselbe bleibt.
static func schrein(p: Array[Dictionary], z: RandomNumberGenerator) -> void:
	var l := []; for e in range(2, ETAGEN - 1): for s: int in p[e]: if p[e][s].art == "fund" and not p[e][s].dunkel: l.append(p[e][s])
	if not l.is_empty(): l[z.randi_range(0, l.size() - 1)].art = "schrein"
## Laesst so viele Brocken brennen, jeder mit einer eigenen Unart
static func entzuende(p: Array[Dictionary], z: RandomNumberGenerator, wie_viele: int) -> void:
	var l := []; for e in ETAGEN: for s: int in p[e]: p[e][s].erase("brennt"); if p[e][s].art == "brocken": l.append(p[e][s])
	for n in mini(wie_viele, l.size()): var i := z.randi_range(0, l.size() - 1); l[i]["brennt"] = Kampf.BRENNT.keys()[z.randi_range(0, 3)]; l.remove_at(i)
## Zwei Strecken duerfen sich nicht schneiden
static func _kreuzt(etage: Dictionary, von: int, nach: int) -> bool:
	return nach != von and etage.has(nach) and von in etage[nach].nach
static func _belege(p: Array[Dictionary], e: int, s: int, z: RandomNumberGenerator, brocken_mehr: int) -> void:
	var k: Dictionary = p[e][s]
	if e == 0: k.art = "kampf"; return
	if e == TRUHE: k.art = "truhe"; return
	if e == ETAGEN - 1: k.art = "fuellort"; return
	var davor := {}
	for v: int in p[e - 1]: if s in p[e - 1][v].nach: davor[p[e - 1][v].art] = true
	var summe := 0; var frei := {}
	for a: String in ARTEN:
		if e < AB.get(a, 0) or (a in NICHT_ZWEIMAL and davor.has(a)) or (a == "fuellort" and e == ETAGEN - 2): continue
		frei[a] = ARTEN[a] * (100 + brocken_mehr) / 100 if a == "brocken" else ARTEN[a]; summe += frei[a]
	var n := z.randi_range(1, summe)
	for a: String in frei:
		n -= frei[a]
		if n <= 0: k.art = a; break
	k.dunkel = e > 1 and z.randf() < 0.2      # zeigt sich erst aus der Naehe und gibt mehr
static func einstiege(p: Array[Dictionary]) -> Array: var l := p[0].keys(); l.sort(); return l
