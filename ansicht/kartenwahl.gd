class_name Kartenwahl
extends Node2D
## Eine Auswahl mitten im Kampf: Vorausschau, Entdecken, Holen, Verbrauchen, Kopieren, Einspannen. q ist der offene Eintrag aus Kampf.wahl.
## Geht es um genau eine Karte, zaehlt der erste Druck. Sonst hakt man an und bestaetigt. Eingaben reicht das Kampfbild durch (tue, zeige_auf, klick, rolle).
signal gewaehlt(welche: Array)
const JE := 6
const SCHRITT := Vector2(176, 238)
const WORTE := {
	"vorausschau": ["Vorausschau", "Das ziehst du als Nächstes, von links nach rechts. Was du anhakst, wandert in die Ablage.", "Ablegen"],
	"entdecken": ["Entdecken", "Nimm eine davon auf die Hand. Sie kostet in diesem Kampf nichts.", "Nehmen"],
	"zieh": ["Aus dem Ziehstapel", "Such dir aus, was du auf die Hand nimmst.", "Nehmen"],
	"ablage": ["Aus der Ablage", "Such dir aus, was du auf die Hand nimmst.", "Nehmen"],
	"verbrauche_hand": ["Verbrauchen", "Diese Karte ist danach für den Kampf weg.", "Verbrauchen"],
	"kopiere_hand": ["Spiegeln", "Von dieser Karte bekommst du eine Kopie. Sie kostet nichts.", "Kopieren"],
	"anfachen": ["Anfachen", "Diese Karte wird heißer.", "Anfachen"],
	"zange": ["Zange", "Was du hier auswählst, wird am Zugende nicht heißer.", "Festhalten‖Zange"],
	"abschrecken": ["Abschrecken", "Diese Karte wird kalt. Je Stufe bekommst du Deckung.", "Abschrecken"],
	"einlegen": ["In den Meiler", "Kommt nach zwei Zügen weißglühend und umsonst zurück.", "Einlegen"],
	"langer_brand": ["Langer Brand", "Kommt erst nach drei Zügen zurück, wirkt dafür zweimal.", "Einlegen"],
	"verbrenne": ["Verbrennen", "Diese Karte wird zu Asche und gibt Rauch.", "Verbrennen"],
	"meisterstueck": ["Meisterstück", "Kopien dieser Karte füllen jeden freien Platz im Meiler.", "Schichten"],
	"asche": ["Aus der Asche", "Such dir aus, was weißglühend auf deine Hand zurückkommt.", "Herausholen"],
	"einspannen": ["Einspannen", "Bleibt am Zugende auf der Hand und kostet weniger.", "Einspannen"],
	"peilung": ["Peilung", "Das ziehst du als Nächstes, von links nach rechts. Wähle sie in der Reihenfolge, in der du sie haben willst.", "Ordnen"],
	"vormerken": ["Vormerken", "Eine der offenen Karten kommt gleich auf deine Hand.", "Nehmen"],
	"obenauf_ablage": ["Wiedervorlage", "Kommt aus der Ablage oben auf den Ziehstapel, offen.", "Obenauf"],
	"obenauf_hand": ["Zurücklegen", "Kommt von der Hand oben auf den Ziehstapel, offen.", "Obenauf"],
}
var q := {}
var an: Array = []                    # angehakte Stellen
var wahl := 0                         # n = der Knopf darunter
var versteckt := false                # kurz auf die Buehne schauen
var _karten: Array[Kartenbild] = []
var _roll := 0.0
var _zeit := 0.0
var _oben := Leinwand.neu(_male)
static func neu(q_: Dictionary) -> Kartenwahl: var s := Kartenwahl.new(); s.q = q_; return s
func einzeln() -> bool: return q.min == 1 and q.max == 1
func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; Schirm.schleier(self, 0.32)
	for k: Dictionary in q.karten: var c := Kartenbild.neu(k); _karten.append(c); add_child(c)
	for i in _karten.size(): _karten[i].setze(_ort(i) + Vector2(0, 50), 0.0, 1.0)
	_oben.z_index = 60; add_child(_oben)
func _je() -> int: return JE
func _ort(i: int) -> Vector2: var n := _karten.size(); var in_reihe := mini(n - i / JE * JE, JE); return Vector2(640 + (i % JE - (in_reihe - 1) * 0.5) * SCHRITT.x, (400.0 if n <= JE else 290.0) + i / JE * SCHRITT.y - _roll)
func _bis() -> float: return maxf(((_karten.size() - 1) / JE - 1) * SCHRITT.y, 0.0)
func feld(i: int) -> Rect2: return knopf() if i >= _karten.size() else Rect2(_ort(i) - Vector2(80, 111), Vector2(160, 222))
func knopf() -> Rect2: return Rect2(530, 676, 220, 62)
func blick() -> Rect2: return Rect2(1040, 118, 190, 40)
func bereit() -> bool: return an.size() >= q.min
var gross: Grosskarte                 # die angewaehlte Karte, gross angesehen
func sieh_an() -> void:
	if wahl >= _karten.size(): return
	gross = Grosskarte.neu(_karten.map(func(c: Kartenbild) -> Dictionary: return c.karte), wahl); gross.z_index = 100; add_child(gross); gross.zu.connect(func() -> void: gross.queue_free(); gross = null, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
func _process(d: float) -> void:
	_zeit += d; queue_redraw(); if not Eingabe.maus and wahl < _karten.size(): _roll = lerpf(_roll, clampf((wahl / JE - 1) * SCHRITT.y, 0.0, _bis()), 1.0 - exp(-12.0 * d))
	for i in _karten.size():
		var c := _karten[i]; var hier := i == wahl; c.visible = not versteckt; c.ziel_ort = _ort(i) - Vector2(0, 14 if i in an else 0); c.ziel_mass = 1.16 if hier else 1.0; c.z_index = 20 if hier else 0; c.schein = 1.0 if hier or i in an else 0.0; c.scheinfarbe = Color("ff8a6a") if i in an else Stil.GOLD
func tue(a: String) -> void:
	if gross != null: return
	var n := _karten.size()
	if versteckt: versteckt = false; return
	match a:
		"links": wahl = posmod(mini(wahl, n - 1) - 1, n); Klang.spiele("tick")
		"rechts": wahl = posmod(wahl + 1, n) if wahl < n else 0; Klang.spiele("tick")
		"hoch": wahl = n - 1 if wahl >= n else maxi(wahl - JE, wahl % JE)
		"runter": wahl = wahl + JE if wahl + JE < n else n - 1 if wahl / JE < (n - 1) / JE else n if not einzeln() else wahl
		"ja": druecke(wahl)
		"ende", "behalten": druecke(n)
		"zieh": versteckt = true
		"arm": sieh_an()
func druecke(i: int) -> void:
	if i >= _karten.size():
		if not einzeln() and bereit(): gewaehlt.emit(an.duplicate())
		else: Klang.spiele("nein")
	elif einzeln(): gewaehlt.emit([i])
	elif i in an: an.erase(i); Klang.spiele("tick")
	elif an.size() < q.max: an.append(i); Klang.spiele("karte")
	elif q.max == 1: an = [i]; Klang.spiele("karte")
	else: Klang.spiele("nein")
func unter(p: Vector2) -> int:
	if not einzeln() and knopf().has_point(p): return _karten.size()
	if p.y > 662.0 or p.y < 166.0: return -1
	for i in _karten.size(): if feld(i).has_point(p): return i
	return -1
func zeige_auf(p: Vector2) -> void: var i := unter(p) if gross == null else -1; if i >= 0 and i != wahl and not versteckt: wahl = i; Klang.spiele("tick")
func klick(p: Vector2) -> void:
	if gross != null: return
	if versteckt: versteckt = false; return
	if blick().has_point(p): versteckt = true; return
	if wahl < _karten.size() and unter(p) == wahl and Grosskarte.lupe(_karten[wahl].ziel_ort, 1.16).has_point(p): sieh_an(); return
	var i := unter(p); if i >= 0: wahl = i; druecke(i)
func rolle(v: float) -> void: _roll = clampf(_roll + v, 0.0, _bis())
func _draw() -> void: if not versteckt: Schirm.male_schleier(self, minf(_zeit * 6.0, 1.0))
func _male(ci: CanvasItem) -> void:
	var w: Array = WORTE[q.was]
	if versteckt: Stil.tafel(ci, Rect2(480, 118, 320, 40)); Stil.zeile(ci, Vector2(640, 145), "Klicken: zurück zur Auswahl" if Eingabe.maus else "Beliebige Taste: zurück zur Auswahl", 19, Stil.BEIN, "text", 0); return
	if _karten.size() > JE: Schirm.verlauf(ci, Rect2(-1000, 60, 3300, 120), Color(0.02, 0.035, 0.05, 1), Color(0.02, 0.035, 0.05, 0)); Schirm.verlauf(ci, Rect2(-1000, 620, 3300, 180), Color(0.02, 0.035, 0.05, 0), Color(0.02, 0.035, 0.05, 1))
	Stil.zeile(ci, Vector2(640, 122), w[0], 52, Stil.GOLD, "titel", 0, 10); Stil.zeile(ci, Vector2(640, 154), w[1], 20, Stil.BEIN, "kursiv", 0, 6)
	if q.was == "peilung":
		for n in an.size(): var p: Vector2 = _karten[an[n]].position + Vector2(56, -92); ci.draw_circle(p, 21, Color("0b1218"), true, -1.0, true); ci.draw_circle(p, 18, Stil.ADER.peilung, true, -1.0, true); Stil.zeile(ci, p + Vector2(0, 10), str(n + 1), 28, Color("1a1410"), "zahl", 0)
	else: for i in an: Stil.symbol(ci, "ding/ablage" if q.was == "vorausschau" else "ding/kosten", _karten[i].position + Vector2(62, -96), 46)
	if Eingabe.maus: var b := blick(); Stil.tafel(ci, b, Stil.GOLD if b.has_point(Eingabe.maus_in(self)) else Color(0.5, 0.45, 0.35, 0.6)); Stil.zeile(ci, b.get_center() + Vector2(0, 6), "Bühne ansehen", 18, Stil.BEIN, "text", 0)
	else: Schirm.taste(ci, Vector2(1070, 138), "zieh"); Stil.zeile(ci, Vector2(1092, 144), "Bühne ansehen", 18, Stil.BEIN, "text", -1, 4); Schirm.taste(ci, Vector2(70, 138), "arm"); Stil.zeile(ci, Vector2(92, 144), "Groß ansehen", 18, Stil.BEIN, "text", -1, 4)
	if gross != null: return
	if Eingabe.maus and wahl < _karten.size() and unter(Eingabe.maus_in(self)) == wahl: Grosskarte.male_lupe(ci, Grosskarte.lupe(_karten[wahl].ziel_ort, 1.16))
	if wahl < _karten.size() and _zeit > 0.3: _erklaere(ci, _karten[wahl])
	if einzeln(): return
	var r := knopf(); var hier := wahl >= _karten.size(); if hier: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(46, 34, 46, 34), false, Color(1.0, 0.5, 0.22, 0.42 + 0.16 * sin(_zeit * 4.0)))
	Schirm.platte(ci, "ding/knopf_an" if bereit() else "ding/knopf_aus", r); Stil.zeile(ci, r.get_center() + Vector2(0, 8), "Alles behalten" if q.was == "vorausschau" and an.is_empty() else "So lassen" if q.was == "peilung" and an.is_empty() else Sprache.f("%s (%d)", [w[2], an.size()]), 24, Color("fff0dc") if bereit() else Stil.MATT, "titel", 0, 6); Schirm.taste(ci, Vector2(r.end.x - 4, r.position.y + 4), "behalten")
## Stichworte dort, wo sie keine andere Karte verdecken: rechts neben kurzen Reihen, unter langen. Bei mehreren Reihen neben der Karte
func _erklaere(ci: CanvasItem, c: Kartenbild) -> void:
	var l := Erklaerung.begriffe(c.karte)
	if l.is_empty(): return
	var n := _karten.size(); if n > JE: Erklaerung.neben(ci, c.karte, c.ziel_ort, c.ziel_mass, INF, 170.0); return
	if n <= 4: Kampfbild.tafeln(ci, Vector2(640.0 + n * SCHRITT.x * 0.5 + 22.0, 290), 220.0, l.slice(0, 4)); return
	var m := mini(l.size(), 4); for i in m: Kampfbild.tafeln(ci, Vector2(640.0 - m * 113.0 + i * 226.0, 548), 220.0, [l[i]])
