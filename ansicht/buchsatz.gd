class_name Buchsatz
## Seitenfolge und Textsatz des Schichtbuchs (buch.gd), ohne Oberflaeche, damit die Regeltests nachmessen koennen.
const LINKS := Rect2(262, 112, 340, 556)
const RECHTS := Rect2(692, 112, 332, 556)
const KLEINSTE_HAND := 22
const ROEMISCH := ["I", "II", "III", "IV", "V", "VI"]
## Alle Blaetter der Reihe nach, nur was schon gefunden oder gehoert ist
static func blaetter(f: Fortschritt) -> Array[Dictionary]:
	var o: Array[Dictionary] = []
	for t: String in Schichtbuch.TEILE:
		o.append({"art": "teil", "teil": t, "id": "", "n": 0})
		for id: String in Schichtbuch.im_teil(t):
			if t != "gesinde":
				if id in f.seiten: o.append({"art": "seite", "teil": t, "id": id, "n": 0})
				continue
			var z := kapitel(id, f).size(); if z > 0: for n in 1 + ceili((z - 1) * 0.5): o.append({"art": "wesen", "teil": t, "id": id, "n": n})
	return o
## Was ein Wesen bisher erzaehlt hat: [[Ueberschrift, Text], ...]
static func kapitel(id: String, f: Fortschritt) -> Array:
	var wer := id.substr(2); var o := []; var z := []
	if wer != "fuenfte":
		for k in mini(int(f.wesen.get(wer, 0)), Wesen.KAPITEL): o.append([ROEMISCH[k], "\n\n".join(PackedStringArray(Wesen.D[wer].kapitel[k].map(Sprache.t)))])
		return o
	if not f.wesen.has(wer): return o
	for s: String in Wesen.FUENFTE.zeilen: var w := s.get_slice(":", 0); z.append(Sprache.t(s.substr(3)) if w == "-" else Sprache.f("%s: %s", [Wesen.D[w].name, s.substr(w.length() + 2)]))
	for i in range(0, z.size(), 4): o.append(["", "\n\n".join(z.slice(i, i + 4))])
	return o
static func schrift(h: Dictionary, druck: bool) -> Font: return Stil.schrift("text" if druck else h.schrift)
static func grad(h: Dictionary, druck: bool, gr: int) -> int: return gr if druck else roundi(gr * float(h.get("gr", 1.0)) * Stil.handmass(h.schrift))
static func titelgroesse(s: String, h: Dictionary, druck: bool, b: float) -> int:
	var f := schrift(h, druck); var g := 36; while g > 16 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, grad(h, druck, g)).x > b: g -= 1
	return grad(h, druck, g)
static var _gesetzt := {}
static func vergiss() -> void: _gesetzt.clear()
## Setzt Abschnitte (Schichtbuch.abschnitte) so gross wie moeglich: [Grad, [[Zeile, Abschnitt, Schriftgrad, Hoehe], ...], passt]. Leere Zeile = Absatz
static func setze(a: Array, druck: bool, platz: Vector2, gross := 29) -> Array:
	var k := [a, druck, platz, gross].hash(); if _gesetzt.has(k): return _gesetzt[k]
	var o := []
	for g in range(gross, KLEINSTE_HAND - 1, -1):
		var l := []; var hoch := 0.0
		for n in a.size():
			var h: Dictionary = Schichtbuch.HAENDE[a[n][1]]; var f := schrift(h, druck); var gr := grad(h, druck, g); var zh := gr * (1.2 if druck else float(h.zeile)); if n > 0: var luft := g * (0.5 if a[n][3] else 0.22); l.append(["", n, gr, luft]); hoch += luft
			var erster := true
			for ab: String in (a[n][0] as String).split("\n\n"):
				if not erster: l.append(["", n, gr, g * 0.5]); hoch += g * 0.5
				erster = false; var z := ""
				for q: Array in Sprache.stuecke(ab):
					var w: String = q[0]; var m := w if z == "" else z + (" " if q[1] else "") + w; if z != "" and f.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > platz.x: l.append([z, n, gr, zh]); hoch += zh; z = w
					else: z = m
				l.append([z, n, gr, zh]); hoch += zh
		o = [g, l, hoch <= platz.y]; if o[2]: break
	_gesetzt[k] = o; return o
