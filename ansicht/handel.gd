class_name Handelsbild
extends Schirm
## Der Troedler Krummholz. Oben fuenf Karten der Figur, darunter zwei fuer alle und drei Relikte, unten drei Traenke und eine Karte loswerden
const SPRUCH := ["„Alles gefunden, nichts gestohlen. Fragen Sie das Zeug.“", "„Der Berg gibt, der Krummholz wechselt.“", "„Das da? Das hat mal Ihnen gehört. Sonderpreis.“", "„Umtausch nur, solange Sie sich erinnern.“", "„Ich nehme auch Erinnerungen. Spaß. Lohn, bitte.“"]
var _karten := {}
var _spruch := ""
static func neu(st_: Stand) -> Handelsbild: var h := Handelsbild.new(); h.st = st_; h.kopf = true; return h
func _ready() -> void: grund("ort/troedler", 0.12); _spruch = SPRUCH[hash([st.lauf.saat, st.lauf.etage, st.lauf.sohle]) % SPRUCH.size()]; super()
func _richte_ein() -> void: super(); _grund.scale *= 1.2; _grund.position = Vector2(li - (re - li) * 0.2, ob - (800 - ob) * 0.2); baue()
func _platz(i: int) -> Vector2: return Vector2(540 + (i % 5) * 160.0, 204 if i < 5 else 456)
func _ort(w: Dictionary) -> Vector2: return Vector2(534 + w.reihe * 114.0, 672) if w.was == "trank" else _platz(w.reihe + (7 if w.was == "relikt" else 0))
const WEG_ORT := Vector2(912, 672)
func _geht(w: Dictionary) -> bool: return w.preis <= st.lauf.lohn and not (w.was == "trank" and _voll())
func _voll() -> bool: return st.lauf.traenke.size() >= st.lauf.guertel()
func _baue() -> void:
	var a := st.lauf.angebot; var n := 0
	for i in a.waren.size(): var w: Dictionary = a.waren[i]; var q: int = w.platz; var o := _ort(w); feld("w%d" % q, Rect2(o - Vector2(58, 46), Vector2(116, 128)) if w.was == "trank" else Rect2(o - Vector2(77, 108), Vector2(154, 236)), _kaufe.bind(q), _geht(w), {"ware": w}); n += 1
	if a.entfernen < 9000: feld("entfernen", Rect2(WEG_ORT - Vector2(92, 46), Vector2(184, 128)), func() -> void: ende("entfernen"), a.entfernen <= st.lauf.lohn and not st.lauf.waehlbar("entfernen").is_empty())
	if st.lauf.preis_neu() >= 0: feld("neu", Rect2(re - 250, 632, 220, 58), _lege_neu, st.lauf.preis_neu() <= st.lauf.lohn)
	feld("weiter", Rect2(re - 250, 702, 220, 58), ende.bind("weiter")); _lege()
	if zeit <= 0.0: wahl = 0
func _lege() -> void:
	var da := {}
	for f in felder: if f.has("ware") and f.ware.was == "karte":
		da[f.id] = true; if _karten.has(f.id): continue
		var c := Kartenbild.neu({"id": f.ware.id, "plus": f.ware.plus, "nr": -20 - f.ware.platz, "praeg": st.lauf.ausbau.get("praegung", {}).get(f.ware.id, 0)}); _karten[f.id] = c; add_child(c); c.setze(_ort(f.ware), 0.0, 0.98)
	for id: String in _karten.keys(): if not da.has(id): _karten[id].queue_free(); _karten.erase(id)
func _lege_neu() -> void:
	if st.lauf.lege_neu_aus(): Klang.spiele("vorausschau"); for id: String in _karten.keys(): _karten[id].queue_free(); _karten.erase(id)
	baue(); waehle("neu"); st.sichere()
func _kaufe(q: int) -> void:
	var l: Array = st.lauf.angebot.waren
	for i in l.size():
		if l[i].platz != q: continue
		if st.lauf.kaufe(i): Klang.spiele("lohn"); baue(); st.sichere()
		return
func _ansehen() -> Dictionary:
	if not _karten.has(gewaehlt()): return {}
	var da := felder.filter(func(f: Dictionary) -> bool: return _karten.has(f.id)).map(func(f: Dictionary) -> Kartenbild: return _karten[f.id]); var c: Kartenbild = _karten[gewaehlt()]; return {"karten": da.map(func(q: Kartenbild) -> Dictionary: return q.karte), "i": da.find(c), "ort": c.ziel_ort, "mass": 1.09}
func _zurueck() -> void: waehle("weiter")
func _takt(_d: float) -> void:
	for f in felder: if _karten.has(f.id): var c: Kartenbild = _karten[f.id]; var an := ist(f); c.ziel_ort = _ort(f.ware) + _versatz(f) - Vector2(0, 8 if an else 0); c.ziel_mass = 1.09 if an else 0.98; c.z_index = 10 if an else 0; c.schein = 1.0 if an else 0.0; c.spielbar = f.an
func _male_hinten(ci: CanvasItem) -> void:
	var f := Color(0.03, 0.06, 0.075, 0.62); var o := Color(f, 0.0); ci.draw_polygon(PackedVector2Array([Vector2(300, ob), Vector2(470, ob), Vector2(470, 800), Vector2(300, 800)]), PackedColorArray([o, f, f, o])); ci.draw_rect(Rect2(470, ob, re - 470, 800 - ob), f)
func _male(ci: CanvasItem) -> void:
	Stil.zeile(ci, Vector2(li + 36, 140), "Krummholz", 50, Stil.GOLD, "titel", -1, 10); Stil.zeile(ci, Vector2(li + 38, 170), "Trödler, meistens hier", 19, Stil.BEIN, "kursiv", -1, 6)
	Stil.tafel(ci, Rect2(li + 24, 690, 400, 76)); Stil.satz(ci, Rect2(li + 40, 690, 368, 76), _spruch, 20, Stil.BEIN, true, true)
	for f in felder:
		var r: Rect2 = f.r; var an := ist(f)
		if f.has("ware"):
			var w: Dictionary = f.ware; var c := _ort(w) + _versatz(f)
			if w.was == "trank":
				if an: ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(86, 86), Vector2(172, 172)), false, Color(Stil.GOLD, 0.5))
				Stil.tafel(ci, Rect2(c - Vector2(54, 44), Vector2(108, 88)), Stil.GOLD if an else Color(0.6, 0.48, 0.28, 0.6)); Stil.symbol(ci, "trank/" + w.id, c, 90.0 if an else 80.0, Color.WHITE if f.an else Color(0.6, 0.62, 0.66)); _preis(ci, c + Vector2(0, 62), w.preis, w.preis <= st.lauf.lohn, an); continue
			if w.was == "relikt":
				if an: ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(110, 110), Vector2(220, 220)), false, Color(Stil.GOLD, 0.5))
				Stil.tafel(ci, Rect2(c - Vector2(72, 86), Vector2(144, 172)), Stil.GOLD if an else Color(0.6, 0.48, 0.28, 0.6)); Stil.symbol(ci, "relikt/" + w.id, c - Vector2(0, 22), 106.0 if an else 96.0, Color.WHITE if f.an else Color(0.6, 0.62, 0.66)); Stil.satz(ci, Rect2(c.x - 68, c.y + 34, 136, 44), Relikte.daten(w.id).name, 18, Stil.BEIN, true, true)
			_preis(ci, c + Vector2(0, 122), w.preis, f.an, an); if w.get("halb", false): var hp := c + Vector2(76, 122); ci.draw_colored_polygon(Stil.achteck(Rect2(hp.x - 32, hp.y - 14, 64, 28), 7), Color("c23a28")); Stil.zeile(ci, hp + Vector2(0, 7), "−50 %", 19, Color.WHITE, "zahl", 0)
		elif f.id == "entfernen": var c := WEG_ORT + _versatz(f); Stil.tafel(ci, Rect2(c - Vector2(90, 44), Vector2(180, 88)), Color("ff8a6a") if an else Color(0.6, 0.35, 0.28, 0.7)); Stil.symbol(ci, "ding/ablage", c - Vector2(50, 0), 64, Color.WHITE if f.an else Color(0.55, 0.58, 0.62)); Stil.satz(ci, Rect2(c.x - 18, c.y - 40, 102, 80), "Eine Karte loswerden", 19, Stil.BEIN, true, true); _preis(ci, c + Vector2(0, 62), st.lauf.angebot.entfernen, f.an, an)
		elif f.id == "neu": knopf(ci, f, Sprache.f("Neue Ware: %d", st.lauf.preis_neu()), 22)
		else: knopf(ci, f, "Weiterziehen", 23)
	var f: Dictionary = felder[wahl]; if zeit < 0.4 or not f.has("ware"): return
	var l := []
	if f.ware.was == "relikt": var t := relikttext(f.ware.id, st.lauf); l.append([t[0], t[1], Stil.GOLD, ""])
	elif f.ware.was == "trank":
		var t := tranktext(f.ware.id, st.lauf); l.append([t[0], t[1], Stil.GOLD, ""]); if _voll(): l.append(["", "Dein Gürtel ist voll. Im Gepäck kannst du einen Trank weggießen.", Color("ffbe9a"), ""])
	else: l = Erklaerung.begriffe(f.ware)
	Kampfbild.tafeln(ci, Vector2(li + 200, clampf(682.0 - Erklaerung.hoehe(l, 236), ob + 180, 330)), 236, l)
func _preis(ci: CanvasItem, c: Vector2, n: int, geht: bool, an: bool) -> void:
	ci.draw_colored_polygon(Stil.achteck(Rect2(c.x - 44, c.y - 15, 88, 30), 6), Color(0.05, 0.08, 0.10, 0.95)); if an: ci.draw_polyline(_zu(Stil.achteck(Rect2(c.x - 44, c.y - 15, 88, 30), 6)), Stil.GOLD, 1.5, true)
	Stil.symbol(ci, "ding/lohn", c - Vector2(23, 0), 26); Stil.zeile(ci, c + Vector2(-6, 8), str(n), 22, Color("ffd98a") if geht else Stil.ROT, "zahl")
