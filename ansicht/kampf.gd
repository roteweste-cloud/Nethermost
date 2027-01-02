class_name Kampfbild
extends Node2D
## Der Kampfbildschirm. Die Regeln (regeln/kampf.gd) rechnen sofort zu Ende, hier werden ihre Ereignisse nacheinander abgespielt.
## Alles liegt in Buehnenkoordinaten 1280 x 800, unten mittig im Fenster. li, re und ob sind die Raender breiterer Fenster.
signal fertig(k: Kampf)
signal stand                          # nach jeder Karte und jedem Zug, zum Speichern
signal menue
const HELD := Vector2(292, 549)
const LAMPE := Vector2(94, 640)
const KNOPF := Rect2(1066, 616, 178, 78)
const PFOSTEN := 566.0
enum {WAHL, ZIEL, SCHAU, STAPEL, AUS, GURT, WURF, AUSWAHL, ARM, FLUG}      # GURT = Trank aussuchen, WURF = Ziel fuer den Trank, AUSWAHL = eine Karte fragt nach (kartenwahl.gd), ARM = wessen Hieb der Felsarm faengt, bei Hedwig siehe armtat, FLUG = Pirmin setzt einen Vogel um
## Ereignis -> [Geraeusch, Tonhoehe]. Was von Zahlen abhaengt, steht bei der Anzeige selbst
const LAUT := {"zug": ["zug", 1.0], "gespielt": ["spiel", 1.0], "gezogen": ["karte", 1.0], "gemischt": ["seite", 0.8], "licht": ["licht", 1.0], "wucht": ["ader", 1.25], "deckung": ["deckung", 1.0], "geblockt": ["block", 1.0], "tot": ["tot", 1.0], "geflohen": ["schritte", 1.2], "risse": ["riss", 1.0], "bruch": ["bruch", 1.0],
	"stuetze": ["stuetze", 1.0], "stuetze_staerker": ["stuetze", 1.35], "stuetzen_staerker": ["stuetze", 1.35], "stuetze_weg": ["splitter", 0.8], "stuetze_getroffen": ["splitter", 1.0], "splittern": ["splitter", 1.25], "staub": ["staub", 1.0], "verpufft": ["verpufft", 1.0], "schicht": ["ader", 1.0], "gegnerzug": ["gegner", 1.0], "panzer": ["deckung", 0.8], "staerker": ["zauber", 1.0],
	"geheilt": ["heilen", 0.8], "trank": ["trinken", 1.0], "gefroren": ["eis", 1.0], "schutt": ["splitter", 0.7], "schutt_weg": ["staub", 1.3], "zehrt": ["schmerz", 0.8], "starr": ["block", 0.7], "laedt": ["zauber", 0.7], "takt": ["zug", 1.4], "kehrt_wieder": ["zauber", 0.6], "geschnappt": ["karte", 0.7], "karten_zurueck": ["karte", 1.2], "bekommen": ["karte", 1.1],
	"gegner_zustand": ["zauber", 1.1], "echo": ["ader", 1.4], "geist": ["deckung", 1.3], "gereinigt": ["heilen", 1.2], "hand_neu": ["karte", 1.3], "beute": ["lohn", 1.0], "funke": ["feuer", 1.0], "dornen": ["splitter", 1.5], "zustand": ["zauber", 1.2], "gestohlen": ["lohn", 1.0], "sieg": ["sieg", 1.0], "tod": ["fall", 1.0], "arm": ["deckung", 0.7], "fang": ["fang", 1.0], "nein": ["fang", 0.8], "nein_bereit": ["ader", 0.7], "stein": ["schwer", 0.7], "tuer_auf": ["tuer", 1.0], "ungueltig": ["stempel", 0.8], "dreht": ["tick", 0.7],
	"angefacht": ["glut", 1.0], "abgekuehlt": ["eis", 1.3], "verbrannt": ["feuer", 0.8], "rauch": ["qualm", 1.0], "rauch_weg": ["verpufft", 0.8], "eingelegt": ["meiler", 1.0], "meiler_fertig": ["aufbruch", 1.0], "meiler_leer": ["bruch", 0.8], "geopfert": ["insfeuer", 1.0], "brandmal": ["schmerz", 0.7], "zu_asche": ["tot", 0.8], "asche_zurueck": ["seite", 0.6],
	"soll": ["tick", 0.8], "sicher": ["ader", 1.3], "irrt": ["irrt", 1.0], "abweichung": ["lot", 0.8], "gepeilt": ["vorausschau", 1.2], "obenauf": ["karte", 1.3], "festpunkt": ["pflock", 1.0], "gezogene_punkte": ["pflock", 0.6],
	"flug": ["fluegel", 1.0], "heimflug": ["fluegel", 0.8], "kaefig_auf": ["gitter", 1.2], "kraft": ["piep", 1.2], "neuer_vogel": ["piep", 1.0], "pick": ["pick", 1.0], "gesang": ["gesang", 1.0], "fluege": ["pfiff", 1.0], "eingefangen": ["kaefigzu", 1.0], "biss": ["biss", 1.0], "freigelassen": ["gitter", 0.8], "gefuettert": ["biss", 0.7], "koeder": ["karte", 0.7],
	"wahl": ["vorausschau", 1.0], "fluch": ["fluch", 1.0]}

var k: Kampf
var info := {"sohle": 1, "etage": 1, "lohn": 0, "relikte": [], "schluss": "", "patina": {}, "bild": "ort/alter_mann", "lehre": false, "plaetze": 3, "steine": [], "verwerfungen": []}
var ruettel := true
var buehne := true                    # die Buehne wird mit jedem ausgegebenen Licht dunkler
var vogel_direkt := true              # Pirmin: Shortcut springt direkt zur Zielwahl mit dem staerksten Vogel
var vogel_kette := true               # Pirmin: nach einem Flug auf demselben Ziel bleiben, solange Fluege da sind
var b := {}                           # Stand, den die Anzeige gerade zeigt
var modus := WAHL
var beschaeftigt := false
var tempo := 1.0
var ziel := -1                        # Gegner, auf den gezielt wird
var schau := []                       # ["held"], ["gegner", i], ["relikt", i] oder ["schicht", i]
var gurt := 0                         # gewaehlter Trank
var tasche: Array = []                # nr der Karten, die bleiben sollen
var hand := Handfaecher.new()
var held: Figur
var jost: Jostbild                    # nur wenn Jost kaempft (held/jost.gd)
var hedwig: Hedwigbild                # nur wenn Hedwig kaempft (held/hedwig.gd)
var pirmin: Pirminbild                # nur wenn Pirmin kaempft (held/pirmin.gd)
var armtat := ""                      # Hedwig im Modus ARM: "irrt" = der Berg irrt sich, "oben" = spielt die oberste Karte vom Stapel
var feuer := false                    # Jost: die naechste Karte geht ins Feuer
var figuren: Array[Figur] = []        # wie k.gegner, Gefallene sind null
var li := 0.0
var re := 1280.0
var ob := 0.0
var droht := 0                        # so viel Leben kostet der angekuendigte Zug
var _vor := {}                        # Vorschau der aufgenommenen Karte
var _anz := {}                        # weich nachlaufende Balkenwerte
var _weg := {}                        # Gegner, deren Absicht schon ausgefuehrt ist
var _pf: Array[Dictionary] = []       # Stuetzen auf der Buehne
var _buehne := Node2D.new()
var _figuren := Node2D.new()
var _grund := Sprite2D.new()
var _schimmer := Sprite2D.new()
var _armlicht := Sprite2D.new()       # Schein des Felsarms oder der Ofentuer
var _schein := 1.0
var _dunkel := 0.0                    # 0 = volles Licht, 1 = Nacht
var _reden: Array[Dictionary] = []    # Sprechblasen: p = Spitze, s = Satz, ab = beginnt in, zeit = steht so lange, r = nach rechts
var _gesagt := {}                     # was in diesem Kampf schon gesagt wurde
var _fx: Effekt
var _stapelbild: Stapelbild
var _wackel := 0.0
var _zeit := 0.0
var _hell := 1.0
var _lampe := 0.0                     # Zucken der Lampe
var _druck := 0.0                     # gehaltener Zugende-Knopf
var _puffer: Array = []               # was waehrend der Anzeige schon gedrueckt wurde: [Handlung, gilt bis]. "#nr" spielt eine Karte, "@nr" nimmt sie nur auf
var _klage := ""
var _klage_zeit := 0.0
var _titel := ""
var _titel_zeit := 0.0
var _karte_farbe := Stil.GOLD
var _schau_zeit := 0.0
var _maus_unten := Vector2.INF
var _zieht := false
var _letzte := {}                     # zuletzt gespielte Karte
var _motten: Array[Dictionary] = []
var _auswahl: Kartenwahl
var _halt := 0.0                      # so lange steht die Buehne nach einem schweren Treffer still
var _zoom := 0.0
var _zoom_ort := Vector2(640, 420)
var _rand := 0.0                      # Blitz am Bildrand
var _randfarbe := Stil.ROT
var _puls := {}                       # Relikt oder Schicht -> eben ausgeloest, laeuft von 1 nach 0
var _kette := 0                       # Ausloesungen kurz hintereinander, fuer die Tonhoehe
var _kette_zeit := 0.0
var _treffer_zug := 0
var _combo := 0.0                     # Sichtbarkeit und Aufspringen der Zugsumme
var _combo_puls := 0.0
var _combo_text := ""
var _combo_klang := false
var _wuetend := {}                    # Gegner, deren Wut schon gemeldet ist
var _brennt := ""
var _kommt := 0                       # Summe aller angekuendigten Hiebe
var _vor_nr := -1                     # Karte, deren Wirkung beim Zeigen vorgerechnet ist
var _funken_zeit := 0.0
var _gelernt := 0                     # so viele Karten hat die Spielerin im ersten Kampf schon gespielt

static func neu(kampf: Kampf, info_: Dictionary) -> Kampfbild: var s := Kampfbild.new(); s.k = kampf; s.info.merge(info_, true); return s
func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_grund.texture = Stil.bild(info.bild if Stil.gibt(info.bild) else "ort/alter_mann"); _grund.centered = false; _schimmer.texture = Effekt.weich(); var add := CanvasItemMaterial.new(); add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; _schimmer.material = add; _armlicht.texture = Effekt.weich(); _armlicht.material = add; _armlicht.modulate = Color(1.0, 0.55, 0.2, 0.0)
	_figuren.y_sort_enabled = true; _fx = Effekt.neu()
	for i in 34: _motten.append({"p": Vector2(randf_range(-80, 1360), randf_range(60, 600)), "v": Vector2(randf_range(-9, 9), randf_range(-12, 4)), "g": randf_range(1.0, 2.6), "z": randf() * 9.0, "f": Color("ffcf7a") if randf() < 0.6 else Color("c98be8")})
	for n: Node in [_grund, _schimmer, Leinwand.neu(_male_luft), _figuren, _armlicht, Leinwand.neu(_male_stuetzen), Leinwand.neu(_male_eigenes), Leinwand.neu(_male_balken), _fx]: _buehne.add_child(n)
	for n: Node in [_buehne, Leinwand.neu(_male_schleier), Leinwand.neu(_male_pult), hand]: add_child(n)
	var oben := Leinwand.neu(_male_oben); oben.z_index = 80; add_child(oben)
	var rand := Leinwand.neu(_male_rand); rand.z_index = 70; add_child(rand); _brennt = k.m("brennt", "")
	held = Figur.neu(k.held); held.ort = HELD; _figuren.add_child(held); var li_: Array = Figur.D[k.held].get("licht", [-86, -246]); _armlicht.position = HELD + Vector2(li_[0], li_[1]); _schein = Figur.D[k.held].get("schein", 1.0); Jostbild.laenger = -1; Stil.wer = k.held; if k.held == "hedwig": hedwig = Hedwigbild.new(self)
	if k.held == "jost": jost = Jostbild.new(self); Jostbild.laenger = int(k.m("glut_laenger"))
	if k.held == "pirmin": pirmin = Pirminbild.new(self); pirmin.leinwand = Leinwand.neu(pirmin.male_voegel); pirmin.leinwand.z_index = 60; add_child(pirmin.leinwand)
	get_viewport().size_changed.connect(_richte_ein); _richte_ein(); hand.tempo = tempo; held.tempo = minf(tempo, 4.0)
	b = k.ereignisse[0].bild if not k.ereignisse.is_empty() else k.schnappschuss(); _anz["held"] = {"leben": float(b.h.leben), "geist": float(b.h.leben)}; _setze_stufe(); _setze_fort(); for i in b.gegner.size(): if b.gegner[i].wut: _wuetend[i] = true
	_spiele_ab()
func _exit_tree() -> void: Klang.setze_spannung(false, false)
## Die Spur der Eigenkraft ist der Figur anzusehen: Stein im Arm, Brandmale oder Abweichung
func _setze_stufe() -> void: held.setze_stein(maxi(maxi(b.h.stein, b.h.brand), b.h.abweichung) if pirmin == null else pirmin.stein())
## Ein wieder geladener Kampf hat keine Ereignisse mehr: gleich alles hinstellen
func _setze_fort() -> void:
	if k.ereignisse.any(func(e: Dictionary) -> bool: return e.art == "gegner"): return
	for i in k.gegner.size(): if k.gegner[i].leben > 0: _neuer(i)
	for i in k.stuetzen.size(): _pf.append({"x": _pf_x(i), "hoch": 1.0, "n": float(k.stuetzen[i]), "zuck": 0.0, "art": 1 + i % 3, "blitz": 0.0})
func _richte_ein() -> void:
	var s := get_viewport_rect().size; position = Vector2(s.x * 0.5 - 640, s.y - 800); li = -position.x; re = 1280 + position.x; ob = -position.y
	var m := maxf(1.23, s.x / 1280.0 * 1.03); _grund.scale = Vector2(m, m) * 1280.0 / _grund.texture.get_width(); _grund.position = Vector2(640 - 640 * m, 556 - 600 * m); _schimmer.position = _grund.position + Vector2(163, 358) * m
	hand.stapel = Vector2(li + 58, 744); hand.ablage = Vector2(re - 58, 744)
func warte(s: float) -> void:
	if tempo < 30.0: await get_tree().create_timer(s / tempo, false).timeout
	else: await get_tree().process_frame

# =============================== Ereignisse abspielen ===============================
func _spiele_ab() -> void:
	beschaeftigt = true
	while not k.ereignisse.is_empty():
		var ev: Dictionary = k.ereignisse.pop_front(); await _zeige(ev); if not is_inside_tree(): return
	_stand(k.schnappschuss()); beschaeftigt = false; if k.ausgang == "": stand.emit()
	droht = 0 if k.ausgang != "" or blind() else k.drohender_verlust(); _kommt = 0 if k.ausgang != "" or blind() else k.drohender_schaden(); _vor_nr = -1
	if k.ausgang == "sieg": modus = AUS; await warte(0.75); fertig.emit(k)
	elif k.ausgang == "tod": modus = AUS; await warte(1.9); fertig.emit(k)
	elif not k.wahl.is_empty(): _oeffne_auswahl()
	elif pirmin != null and pirmin.hat_kette(): pirmin.nach_flug()
	elif hand.wahl < 0 and not Eingabe.maus: hand.wahl = _erste_spielbare()
func _stand(s: Dictionary) -> void:
	b = s; hand.gleiche_ab(b.hand, hand.stapel); tasche = tasche.filter(func(n: int) -> bool: return b.hand.any(func(c: Dictionary) -> bool: return c.nr == n)); _faerbe_hand()
func _faerbe_hand() -> void:
	# Die Regeln sind der Anzeige voraus, solange noch Ereignisse laufen. Live-Werte gelten deshalb erst danach
	var gegen := ziel if modus in [ZIEL, WURF] else lebend()[0] if lebend().size() == 1 else -1
	for i in hand.karten.size():
		var c := hand.karten[i]; var ko := 0 if feuer else k.kosten(c.karte); c.spielbar = k.kann_feuer(i) if feuer else ko >= 0 and ko <= b.h.licht; c.behalten = c.karte.nr in tasche; c.licht = ko if ko != Blatt.kosten(c.karte, k.held) else -99; c.landet = c.spielbar and hedwig != null and k.wuerde_landen(ko)
		if k.ereignisse.is_empty(): c.live = k.live(c.karte, gegen)
func _erste_spielbare() -> int:
	for i in hand.karten.size(): if hand.karten[i].spielbar: return i
	return mini(0, hand.karten.size() - 1)
## Mit dem Blinden Herzen bleibt verborgen, was Gegner vorhaben
## Laesst jemanden etwas sagen. Haelt nie auf: Die Blase steht kurz da und vergeht. einmal = nur einmal je Kampf
func sage(wer: Figur, s: String, ab := 0.0, einmal := "") -> void:
	if s == "" or wer == null or (einmal != "" and _gesagt.has(einmal)): return
	if einmal != "": _gesagt[einmal] = true
	_reden = _reden.filter(func(q: Dictionary) -> bool: return q.id != wer.get_instance_id()); var p := wer.kopf() + (Vector2(64, 74) if wer.held else Vector2(-wer.breit * 0.22, 46)); _reden.append({"id": wer.get_instance_id(), "p": p, "s": s, "ab": ab, "zeit": 1.5 + s.length() * 0.045, "r": wer.held})
func _satz(i: int, anlass: String, einmal := false) -> void: sage(_fig(i), Sprueche.satz(b.gegner[i].id, anlass), 0.0, "%d%s" % [i, anlass] if einmal else "")
func blind() -> bool: return k.blind()
func _fig(i: int) -> Figur: return figuren[i] if i >= 0 and i < figuren.size() else null
func wackle(n: float) -> void: if ruettel: _wackel = minf(maxf(_wackel, n), 22.0)
## Schwere des Augenblicks: Die Buehne steht kurz still und rueckt zum Aufprall hin. Folgt dem Schalter fuers Wackeln und schrumpft mit dem Tempo
func _wucht(stufe: int, p: Vector2) -> void:
	if not ruettel or stufe <= 0 or tempo >= 30.0: return
	_halt = maxf(_halt, [0.0, 0.035, 0.065, 0.095][stufe] / tempo); _zoom = maxf(_zoom, [0.0, 0.012, 0.024, 0.038][stufe]); _zoom_ort = p; _buehne.process_mode = PROCESS_MODE_DISABLED
func _blitz_rand(f: Color, staerke := 0.8) -> void: _randfarbe = f; _rand = maxf(_rand, staerke if ruettel else staerke * 0.4)
static func trefferstufe(n: int) -> int: return 3 if n >= 75 else 2 if n >= 35 else 1 if n >= 15 else 0
## Je laenger die Serie, desto hoeher der Ton
static func _leiter(n: int) -> float: return 1.0 + minf(n * 0.03, 0.35)

func _zeige(ev: Dictionary) -> void:
	var g := _fig(ev.get("ziel", -1)); var n: int = ev.get("n", 0); var von := hand.stapel; var nach := "ablage"; b = ev.bild; if LAUT.has(ev.art): Klang.spiele(LAUT[ev.art][0], LAUT[ev.art][1] * (_leiter(b.gespielt - 1) if ev.art == "gespielt" else 1.0))
	_pruefe_wut(); _zaehle_combo()
	_setze_stufe()
	if jost != null and await jost.zeige(ev): return
	if hedwig != null and await hedwig.zeige(ev): return
	if pirmin != null and await pirmin.zeige(ev): return
	match ev.art:
		"gegner":
			_neuer(ev.ziel); _auftritt(ev.ziel); if _brennt != "" and ev.ziel == 0: _titel = "Brennender Brocken"; _titel_zeit = 1.6; Klang.spiele("brennend"); _blitz_rand(Color("9a4ae0"), 0.7)
			if ev.ziel == 0 and _waechter(): Klang.spiele("klopfzeichen", 0.8) if b.gegner[0].id == "klopferin" else Klang.spiele("auftritt_" + b.gegner[0].id)
			elif ev.ziel == 0 and k.m("gross", false): Klang.spiele("brocken")
			await warte(0.10)
		"ausgeloest": await _ausgeloest(ev); return
		"wahl": return
		"gewaehlt":
			match ev.was:
				"entdecken", "kopiere_hand": von = Vector2(640, 400); _fx.glanz(von, Stil.GOLD, 200, 0.35)
				"verbrauche_hand": nach = "staub"
				"ablage": von = hand.ablage
				"vorausschau": if not ev.karten.is_empty(): _fx.zahl(hand.ablage - Vector2(10, 54), "+%d" % ev.karten.size(), Stil.BEIN, 28, "zeichen/vorausschau")
			hand.gleiche_ab(b.hand, von, nach); _faerbe_hand(); await warte(0.12); return
		"fluch": held.leuchte(Color("8a4ac0"), 0.5); _blitz_rand(Color("5a2a90"), 0.6); _fx.wolke(held.mitte(), 7, Color("5a3a80"), 60, 80); _fx.zahl(held.kopf() + Vector2(20, 60), Blatt.name(ev.karte), Color("d3a8ff"), 26, "zeichen/fluch"); await warte(0.2)
		"zug":
			_weg.clear(); _treffer_zug = 0; _combo_klang = false; _lampe = 1.0; _fx.glanz(Vector2(li + LAMPE.x, LAMPE.y), Stil.GOLD, 150, 0.4)
			if n > 1: _titel = "Dein Zug"; _titel_zeit = 0.9; await warte(0.16)
		"gespielt": _lausche(); await _gespielt(ev)
		"gezogen": hand.gleiche_ab(b.hand, von); _faerbe_hand(); await warte(0.042); return
		"gemischt": _fx.wolke(hand.stapel, 5, Color("7fb6c4"), 20, 40); await warte(0.18)
		"hand_weg", "zugende": hand.gleiche_ab(b.hand, von); await warte(0.22)
		"licht": _lampe = 1.0; _fx.zahl(Vector2(li + LAMPE.x, LAMPE.y - 62), "+%d" % n, Stil.GOLD, 32); await warte(0.1)
		"noch_einmal": held.leuchte(Stil.GOLD, 0.5); _fx.ring(held.mitte(), Stil.GOLD, 190, 0.45, 12); _fx.zahl(held.kopf(), "Noch einmal", Stil.GOLD, 30); await warte(0.15)
		"wucht": held.leuchte(Color("ff9a3c")); _fx.zahl(held.kopf(), "+%d" % n, Color("ffb05a"), 34, "zeichen/wucht"); await warte(0.12)
		"leben":
			Klang.spiele("schmerz" if n < 0 else "heilen", clampf(1.1 + n * 0.012, 0.75, 1.1) if n < 0 else 1.0)
			if n < 0:
				held.wanke(clampf(-n / 9.0, 0.6, 1.8), Color("ff5a3c")); _fx.splitter(held.mitte(), Color("d8452b"), 5 - n / 2, 300, 24, -1); _fx.zahl(held.mitte() + Vector2(10, -60), str(n), Stil.ROT, clampi(36 - n, 38, 62), "", 0.0, 1 if n <= -12 else 0); wackle(6.0 - n * 0.6)
				if n <= -12: _blitz_rand(Color("a01818"), 0.9); _wucht(1 if n > -25 else 2, held.mitte())
				await warte(0.12 + _halt)
			else: held.leuchte(Color("8fe06a"), 0.4); _fx.zahl(held.mitte() - Vector2(0, 60), "+%d" % n, Stil.GRUEN, 38); await warte(0.12)
		"deckung": held.wehre(); _schild(held, n); await warte(0.10)
		"geblockt": held.wehre(12.0); _fx.zahl(held.mitte() + Vector2(46, -30), str(n), Stil.BLAU, 32, "zeichen/panzer"); _fx.ring(held.mitte() + Vector2(50, 0), Stil.BLAU, 110, 0.25, 9); _fx.splitter(held.mitte() + Vector2(60, 0), Color("6fc3d8"), 7, 260, 14, -0.6); wackle(3); await warte(0.08)
		"treffer": await _treffer(g, ev)
		"tot": _satz(ev.ziel, "tot"); _stirb(ev.ziel); await warte(0.16)
		"geflohen": if g: var t := g.create_tween(); t.tween_property(g, "versatz", Vector2(700, 0), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(g.queue_free); figuren[ev.ziel] = null; _titel = "Entwischt"; _titel_zeit = 1.0; await warte(0.35)
		"risse": if g: _fx.risse(g.mitte() + Vector2(randf_range(-26, 26), randf_range(-30, 30)), 5, 58.0 + n * 4.0, 0.5); _fx.funken(g.mitte(), 5 + n, 260); _fx.zahl(g.mitte() - Vector2(0, g.hoch * 0.26), "+%d" % n, Stil.ADER.risse, 32, "zeichen/risse", 0.05); await warte(0.08)
		"bruch":
			if g: _fx.risse(g.mitte(), 11, 170, 0.6); _fx.glanz(g.mitte(), Color(1.0, 0.45, 0.12), 300, 0.4); _fx.ring(g.mitte(), Color(1.0, 0.5, 0.2), 230, 0.42, 20); _fx.funken(g.mitte(), 34, 720); _fx.splitter(g.mitte(), Color("3fb0b0"), 14, 520, 30); wackle(9.0 + n * 0.4); g.leuchte(Color.WHITE, 0.8 if ruettel else 0.4); g._zustand.risse = 1.0; _blitz_rand(Color("ff5a24"), 0.75); _wucht(2, g.mitte())
			held.gluehen = 4.0; held.create_tween().tween_property(held, "gluehen", 1.0, 0.7); await warte(0.10)
		"stuetze", "stuetze_staerker", "stuetzen_staerker", "stuetze_weg", "stuetze_getroffen", "splittern": await _stuetze(ev)
		"staub":
			von = Vector2(640, 520); _fx.wolke(Vector2(640, 640) if ev.ort == "hand" else hand.ablage, 7, Stil.ADER.staub, 70 if ev.ort == "hand" else 24, 62)
			if ev.ort == "ablage": _fx.zahl(hand.ablage - Vector2(10, 54), "+%d" % n, Stil.ADER.staub, 28, "zeichen/staub")
			await warte(0.12)
		"verpufft":
			nach = "staub"; for i in lebend(): var f := _fig(i); if f: _fx.wolke(f.mitte(), 6 + n * 2, Color("b45ce0"), 70, 80, 60)
			_fx.glanz(Vector2(900, 400), Color("a040e0"), 420, 0.5); _fx.ring(Vector2(620, 420), Stil.ADER.staub, 520, 0.5, 26); _fx.funken(Vector2(700, 430), 16 + n * 5, 800, Color("e08cff")); wackle(5.0 + n * 2.0); _blitz_rand(Color("a040e0"), minf(0.4 + n * 0.12, 0.9)); _wucht(1 if n < 4 else 2, Vector2(800, 420)); hand.gleiche_ab(b.hand, von, nach); await warte(0.16 + _halt)
		"schicht": held.leuchte(_karte_farbe, 0.4); _fx.ring(held.mitte(), _karte_farbe, 190, 0.45, 14); await warte(0.12)
		"gegnerzug":
			_weg[ev.ziel] = true; if g: g.leuchte(Color("ffd9a0"), 0.22); g.rege(ev.was, 1, 0.42)
			match ev.was:
				"aermel": _satz(ev.ziel, "anprobe")
				"zufallen", "erlass": _satz(ev.ziel, ev.was, true)
				"ruege", "stock": if g and not b.gegner[ev.ziel].get("gehorcht", true): _satz(ev.ziel, "trotz")
			await warte(0.14)
		"hieb":
			var f := _fig(ev.von); if f: await warte(f.schlage(130.0 if f.schwebt == 0.0 else 170.0)); _hieb(f)
		"arm":
			var an: bool = b.h.arm >= 0; held.halte(Figur.D[held.id].abwehr[0] if an else "", Figur.D[held.id].abwehr[1]); held.leuchte(Color("ff9a3c"), 0.25); if an: _fx.ring(held.punkt(0.7, 0.34), Color("ffb05a"), 130, 0.35, 12)
			await warte(0.08)
		"fang":
			var f := _fig(ev.von); if f: await warte(f.schlage(130.0 if f.schwebt == 0.0 else 170.0))
			var p := held.punkt(0.74, 0.30); held.fange(); _fx.ring(p, Color("ffb05a"), 250, 0.42, 26); _fx.glanz(p, Color(1.0, 0.55, 0.2), 260, 0.35); _fx.funken(p, 30, 720); _fx.splitter(p, Color("5a8f96"), 18, 460, 24, 1); _fx.zahl(p + Vector2(20, -60), str(ev.schaden), Color("cfe6ea"), 52, "ding/faust", 0.0, 1); wackle(9.0); _wucht(2, p); if f: f.wanke(0.7, Color("ffb05a"))
			await warte(0.34 + _halt); _fx.zahl(held.kopf() + Vector2(-60, 40), "+1", Color("ffd98a"), 36, "zeichen/stein"); held.leuchte(Color("ff9a3c"), 0.6); sage(held, (Sprueche.VOLL if b.h.stein >= Ader.STEIN_MAX else Sprueche.FANG).pick_random(), 0.1); await warte(0.2)
		"nein":
			var f := _fig(ev.von); if f: await warte(f.schlage(130.0)); _hieb(f)
			_fx.ring(held.mitte(), Color("ffb05a"), 260, 0.45, 24); held.leuchte(Color("ffb05a"), 0.7); sage(held, Sprueche.NEIN[0]); wackle(6.0); await warte(0.16)
		"nein_bereit": held.leuchte(Color("ffb05a"), 0.6); _fx.ring(held.mitte(), Color("ffb05a"), 190, 0.5, 16); await warte(0.12)
		"stein": held.leuchte(Color("ff9a3c"), 0.6); _fx.zahl(held.kopf() + Vector2(-60, 40), "%+d" % n, Color("ffd98a"), 36, "zeichen/stein"); _fx.splitter(held.punkt(0.2, 0.33), Color("5a8f96"), 12, 260, 20); await warte(0.14)
		"tuer_auf": if g: _fx.glanz(g.mitte(), Color(1.0, 0.75, 0.35), 300, 0.5); _fx.zahl(g.kopf() + Vector2(0, 50), "Offen", Color("ffe6a8"), 34, "zeichen/klopfen"); _satz(ev.ziel, "auf", true); await warte(0.16)
		"markiert":
			hand.gleiche_ab(b.hand, von); if g: g.rege("ruege" if ev.was == "befehl" else "stempel", 1, 0.5)
			var p := hand.platz(ev.platz) - Vector2(0, 60)
			if ev.was == "stempel": await warte(0.2); Klang.spiele("stempel"); _fx.ring(p, Color("d8301c"), 120, 0.3, 16); _fx.splitter(p, Color("c4221c"), 8, 220, 30); wackle(4.0)
			else: Klang.spiele("tick", 0.6); _fx.glanz(p, Color("ffd25a"), 130, 0.45)
			await warte(0.14)
		"gehorcht": if g: _satz(ev.ziel, "gehorcht")
		"ungueltig": if g: g.rege("stempel"); _satz(ev.ziel, "ungueltig"); _fx.zahl(held.kopf() + Vector2(20, 60), "Ungültig", Color("ff8a78"), 30, "zeichen/stempelt"); await warte(0.12)
		"dreht":
			if g: g.rege("drehen", 1, 0.24); if ev.ziel < b.absichten.size() and b.absichten[ev.ziel].hiebe.is_empty(): _satz(ev.ziel, "leer", true)
			await warte(0.05)
		"panzer": if g: _schild(g, 0); await warte(0.16)
		"staerker": if g: g.wirke(); g.leuchte(Color("ff9a3c")); _fx.zahl(g.mitte(), "+%d" % n, Color("ffb05a"), 32, "zeichen/wucht"); await warte(0.2)
		"geheilt": if g: g.leuchte(Color("8fe06a"), 0.4); _fx.zahl(g.mitte(), "+", Stil.GRUEN, 34, "zeichen/heilen"); await warte(0.16)
		"zustand": held.leuchte(Color("b9a0ff"), 0.35); _fx.zahl(held.kopf() + Vector2(20, 60), Stil.STICHWORT[ev.was][0], Color("e6d9a8"), 26, "zeichen/" + ev.was); await warte(0.2)
		"gegner_zustand": if g: g.leuchte(Color("b9a0ff"), 0.3); _fx.zahl(g.kopf() + Vector2(0, 60), Stil.STICHWORT[ev.was][0], Color("e6d9a8"), 26, "zeichen/" + ev.was); await warte(0.1)
		"starr": if g: g.wanke(0.2, Color("8a8fa8")); _fx.zahl(g.kopf() + Vector2(0, 60), "Starr", Color("d6d9e6"), 28, "zeichen/starr"); await warte(0.25)
		"laedt": if g: g.wirke(); g.leuchte(Color("ffd23c"), 0.5); _fx.glanz(g.mitte(), Color("ffb020"), g.hoch * 0.7, 0.5); _fx.zahl(g.mitte(), "Holt aus", Color("ffd98a"), 28, "zeichen/laedt"); await warte(0.24)
		"takt": if g: _fx.zahl(g.kopf() + Vector2(0, 40), "Jetzt!", Color("ffd98a"), 32, "zeichen/takt"); g.wirke(); await warte(0.18)
		"kehrt_wieder": if g: _satz(ev.ziel, "wieder"); g.leuchte(Color("b48cff"), 0.9); _fx.ring(g.mitte(), Color("b48cff"), g.hoch * 0.6, 0.5, 18); _fx.wolke(g.boden(), 9, Color("9a7ad8"), 70, 80, 70); _fx.zahl(g.mitte(), "Kehrt wieder", Color("d9c6ff"), 32, "zeichen/kehrt_wieder"); wackle(5); await warte(0.4)
		"dornen": if g: _fx.splitter(g.mitte() - Vector2(g.breit * 0.3, 0), Color("8fbf5a"), 8, 420, 16, -1); await warte(0.06)
		"schutt": _fx.splitter(hand.ablage - Vector2(0, 30), Color("9a8a90"), 8, 220, 24); _fx.zahl(hand.ablage - Vector2(10, 54), "+%d" % n, Color("d8c8c0"), 28, "zeichen/schutt"); await warte(0.14)
		"schutt_weg": _fx.wolke(hand.stapel, 5, Color("9a8a90"), 24, 40); await warte(0.06)
		"zehrt": held.leuchte(Color("8fbf5a"), 0.4); _fx.zahl(held.kopf() + Vector2(20, 60), "Zehrung", Color("cfe08a"), 26, "zeichen/zehrung"); await warte(0.1)
		"gefroren": _fx.wolke(Vector2(640, 690), 10, Color("9fe4f2"), 260, 60); _fx.zahl(Vector2(640, 600), "Eingefroren", Color("bff0fa"), 30, "zeichen/frost"); await warte(0.2)
		"trank": await _trinkt(ev)
		"geschnappt": if g: await warte(g.schlage(90.0)); _fx.zahl(g.mitte(), Blatt.name(ev.karte), Color("ffd98a"), 26, "zeichen/nimmt"); await warte(0.16)
		"karten_zurueck": _fx.glanz(hand.ablage, Stil.GOLD, 120, 0.4); _fx.zahl(hand.ablage - Vector2(10, 54), "zurück", Stil.GOLD, 26); await warte(0.12)
		"echo": held.leuchte(Color("ffd98a"), 0.4); _fx.ring(held.mitte(), Color("ffd98a"), 160, 0.4, 10); _fx.ring(held.mitte(), Color("ffd98a"), 230, 0.6, 8); await warte(0.14)
		"geist": held.leuchte(Color("9fe4f2"), 0.7); _fx.ring(held.mitte(), Color("9fe4f2"), 200, 0.6, 16); await warte(0.16)
		"gereinigt": held.leuchte(Color("8fe0ea"), 0.5); _fx.splitter(held.kopf() + Vector2(0, 40), Color("7fd8ea"), 16, 260, 40); await warte(0.12)
		"hand_neu": hand.gleiche_ab(b.hand, von); _faerbe_hand(); await warte(0.12); return
		"bekommen": von = Vector2(640, 420); _fx.glanz(von, Stil.GOLD, 160, 0.35); hand.gleiche_ab(b.hand, von); _faerbe_hand(); await warte(0.12); return
		"beute": _fx.zahl(held.mitte() - Vector2(0, 40), "+%d" % n, Stil.GOLD, 32, "ding/lohn"); await warte(0.14)
		"funke": held.leuchte(Color("ffd98a"), 1.0); _fx.glanz(held.mitte(), Color("ffb84a"), 380, 0.8); _fx.funken(held.mitte(), 40, 620); _fx.zahl(held.mitte() - Vector2(0, 60), "+%d" % n, Stil.GRUEN, 44); _titel = "Noch nicht"; _titel_zeit = 1.4; await warte(0.6)
		"gestohlen": _fx.zahl(held.mitte() - Vector2(0, 40), "−%d" % n, Stil.GOLD, 32, "ding/lohn"); await warte(0.2)
		"sieg": _titel = "Überstanden"; _titel_zeit = 9.0; await warte(0.35)
		"tod": _hell = 0.0; held.ruhe(); held.create_tween().tween_property(held, "lehnen", -0.35, 0.8); held.create_tween().tween_property(held, "modulate:a", 0.0, 1.4); _titel = "Dein Licht erlischt"; _titel_zeit = 9.0; await warte(0.5)
	hand.gleiche_ab(b.hand, von, nach); _faerbe_hand()

## Wer auftritt, sagt seinen Satz. Die Heldin oder der Held antwortet manchmal
func _auftritt(i: int) -> void:
	var id: String = b.gegner[i].id; if _gesagt.has("auf" + id): return
	_gesagt["auf" + id] = true; var f := _fig(i); if f == null: return
	var ort := f.ort; f.ort = f.ort; sage(f, Sprueche.satz(id, "auftritt"), 0.45); f.ort = ort; if id == "grubenpferd": f.rege("ohren", 3)
	if randf() < 0.4: sage(held, Sprueche.satz(id, k.held), 2.3 if Sprueche.STAR.get(id, {}).has("auftritt") else 0.6)
## Das Grubenpferd hoert jede Karte: Die Ohren zucken, der Atem wird laenger
func _lausche() -> void:
	for i in lebend():
		var f := _fig(i); if f == null or f.id != "grubenpferd": continue
		f.rege("ohren", 2, 0.2); for v in [Vector2(0.06, 0.45), Vector2(0.16, 0.49)]: _fx.wolke(f.punkt(v.x, v.y), 1 + b.gespielt, Color("ffcfa0"), 10.0 + b.gespielt * 6.0, 22.0 + b.gespielt * 8.0, 8.0)
func _gespielt(ev: Dictionary) -> void:
	var c: Dictionary = ev.karte; var d := Blatt.daten(c.id); _letzte = c; _karte_farbe = Kartenbild.farbe(c); tasche.erase(c.nr)
	var wie := "schicht" if d.art == "schicht" else "einmalig" if Blatt.einmalig(c) else "ablage"; var zu := Vector2(li + 34, ob + 112 + 50 * mini(b.schichten.size(), 8))
	hand.spiele(c, wie, zu, func(x: Kartenbild) -> void: _fx.splitter(x.position, _karte_farbe, 26, 420, 60); _fx.wolke(x.position, 5, _karte_farbe, 40, 70))
	if d.art == "angriff":
		var f := _fig(ev.ziel); await warte(held.schlage(150.0 if f else 110.0)); _bogen(held.mitte() + Vector2(190, 0))
	else: await warte(held.wirke())
func _bogen(p: Vector2) -> void: _fx.funken(p + Vector2(40, 30), 7, 380); _fx.ring(p + Vector2(30, 10), _karte_farbe, 90, 0.2, 10)
func _treffer(g: Figur, ev: Dictionary) -> void:
	if g == null: return
	var n: int = ev.schaden; var stufe := trefferstufe(n); _treffer_zug += 1; Klang.spiele("block" if n <= 0 else "schwer" if stufe > 0 else "hieb", clampf(1.12 - n * 0.008, 0.8, 1.12) * _leiter(_treffer_zug - 1)); if stufe > 1: Klang.spiele("hitstop", 1.1 if stufe == 2 else 0.85)
	var p := g.mitte() + Vector2(randf_range(-22, 22), randf_range(-26, 26)); if g.id == "haustuer": g.rege("klopfer", 1, 0.22); Klang.spiele("klopf", 1.0 + 0.12 * int(b.gegner[ev.ziel].klopf))
	if ev.geblockt > 0: _fx.ring(p, Stil.BLAU, 120, 0.25, 10); _fx.zahl(g.mitte() + Vector2(-44, -10), str(ev.geblockt), Stil.BLAU, 28, "zeichen/panzer")
	if n > 0:
		g.wanke(clampf(n / 14.0, 0.5, 1.9)); _fx.splitter(p, g.farbe, clampi(5 + n / 3, 5, 26), 260 + n * 7, 22, 1); _fx.funken(p, clampi(4 + n / 3, 4, 24), 360 + n * 6, _karte_farbe.lerp(Color(1, 0.8, 0.5), 0.4)); _fx.glanz(p, _karte_farbe, 90 + n * 2, 0.22)
		_fx.zahl(g.mitte() - Vector2(0, g.hoch * 0.18), str(n), [Color("fff2d6"), Color("ffe6a8"), Color("ffd25a"), Color("ffc02a")][stufe], [clampi(34 + n / 2, 36, 42), 52, 68, 96][stufe], "", 0.0, stufe); wackle(1.5 + n * 0.28); _wucht(stufe, p)
		if stufe > 1: _fx.ring(p, Color(1.0, 0.75, 0.35), 260 if stufe == 2 else 420, 0.45, 24); _fx.splitter(p, g.farbe, 18, 620, 40, 1)
		if stufe > 2: _blitz_rand(Color("ffb030"), 1.0); _fx.glanz(p, Color("ffb040"), 520, 0.5); _fx.funken(p, 40, 900, Color("ffd98a"))
	else: g.wanke(0.3, Stil.BLAU)
	await warte(0.075 + _halt)
func _hieb(f: Figur) -> void:
	var p := Vector2(PFOSTEN + 10, 440) if not b.stuetzen.is_empty() and b.h.deckung == 0 else held.mitte() + Vector2(50, 0); _fx.funken(p, 8, 380, Color("ffd9a0")); _fx.splitter(p, f.farbe, 5, 240, 12, -1); wackle(2)
func _schild(f: Figur, n: int) -> void:
	_fx.ring(f.mitte(), Stil.BLAU, f.hoch * 0.52, 0.42, 14); _fx.glanz(f.mitte(), Color(0.2, 0.5, 0.62), f.hoch * 0.6, 0.35); f.leuchte(Color("6fc3d8"), 0.3)
	if n > 0: _fx.zahl(f.mitte() + Vector2(0, -20), "+%d" % n, Stil.BLAU, 34, "zeichen/panzer")

func _trinkt(ev: Dictionary) -> void:
	var f: Dictionary = Traenke.D[ev.id]; var g := _fig(ev.ziel); var von := held.mitte() - Vector2(-20, 60); _karte_farbe = Stil.ADER[f.get("ader", "")]; var t := Stil.bild("trank/" + ev.id)
	if g: await warte(held.schlage(60.0)); _fx.scherben(t, Rect2(g.mitte() - Vector2(34, 34), Vector2(68, 68))); _fx.wolke(g.mitte(), 6, _karte_farbe, 40, 60); await warte(0.1); return
	await warte(held.wirke()); _fx.glanz(von, _karte_farbe, 190, 0.45); _fx.scherben(t, Rect2(von - Vector2(34, 34), Vector2(68, 68))); _fx.zahl(held.kopf() + Vector2(0, 30), f.name, Color("ffe3b0"), 26); await warte(0.16)

# --- Gegner auf der Buehne ---
func lebend() -> Array[int]:
	var o: Array[int] = []
	for i in b.gegner.size(): if b.gegner[i].leben > 0: o.append(i)
	return o
func _neuer(i: int) -> void:
	while figuren.size() <= i: figuren.append(null)
	var f := Figur.neu(b.gegner[i].id); figuren[i] = f; _figuren.add_child(f); f.ort = Vector2(1420, 549); _anz[i] = {"leben": float(b.gegner[i].leben), "geist": float(b.gegner[i].leben)}; _stelle_auf(true); f.modulate.a = 0.0; f.versatz = Vector2(90, 0)
	var t := f.create_tween().set_speed_scale(tempo); t.tween_property(f, "versatz", Vector2.ZERO, 0.34).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); t.parallel().tween_property(f, "modulate:a", 1.0, 0.25)
## Verteilt die Gegner, vorn steht der erste. Zu viele ruecken zusammen.
func _stelle_auf(sofort := false) -> void:
	var l := lebend().filter(func(i: int) -> bool: return _fig(i) != null); if l.is_empty(): return
	var b_ := 0.0; for i: int in l: b_ += _fig(i).breit * 0.86
	var platz := 600.0; var m := minf(platz / b_, 1.0); var x := 958.0 - b_ * m * 0.5
	for j in l.size():
		var f := _fig(l[j]); var w := f.breit * 0.86 * m; var o := Vector2(x + w * 0.5 + (Figur.D[f.id].fuss - 0.5) * f.breit, 549.0 + (0.0 if l.size() < 3 else (9.0 if j % 2 else -9.0))); x += w
		if sofort: f.ort = o
		else: f.create_tween().tween_property(f, "ort", o, 0.35).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
func _waechter() -> bool: return info.get("ort", "") == "Wächter"
func _stirb(i: int) -> void:
	var f := _fig(i); if f == null: return
	figuren[i] = null; var r := f.flaeche(); r.size.y = f.hoch; r.position += Vector2(f.versatz.x, 0); _fx.scherben(Stil.bild("figur/" + f.id), r); _fx.wolke(f.boden() - Vector2(0, 20), 9, Color("5b6f7c"), f.breit * 0.35, 70); _fx.glanz(f.mitte(), Color(1, 0.8, 0.5), f.hoch * 0.7, 0.25); wackle(8); _wucht(1, f.mitte()); if k.m("gross", false) and lebend().is_empty(): _blitz_rand(Color("ffc040"), 1.0); _wucht(3, f.mitte()); if _waechter(): Klang.spiele("waechterfall")
	f.queue_free(); _stelle_auf()
	if ziel == i: ziel = -1

## Ein Relikt oder eine Schicht hat etwas getan: Das Zeichen springt auf, Ketten klettern in der Tonhoehe
func _ausgeloest(ev: Dictionary) -> void:
	var i: int = b.schichten.keys().find(ev.von) if ev.schicht else _relikte().find(ev.von); if i < 0: return
	var p := (_schicht_feld(i) if ev.schicht else _relikt_feld(i)).get_center()
	_kette = _kette + 1 if _kette_zeit > 0.0 else 0; _kette_zeit = 0.9; _puls[ev.von] = 1.0; Klang.spiele("relikt_ping", _leiter(_kette * 2)); _fx.funken(p, 8, 240, Color("ffd98a")); await warte(0.035)
func _pruefe_wut() -> void:
	for i in b.gegner.size():
		var g: Dictionary = b.gegner[i]; if not g.wut or _wuetend.has(i) or g.leben <= 0: continue
		_wuetend[i] = true; var f := _fig(i); _titel = "Wut"; _titel_zeit = 1.3; _satz(i, "wut"); Klang.spiele("gegner", 0.55, 6.0); Klang.spiele("brennend", 0.7); _blitz_rand(Color("d02010"), 1.0); wackle(12.0)
		if f: f.wirke(); f.leuchte(Color("ff3a1a"), 0.8); _fx.ring(f.mitte(), Color("ff3a1a"), f.hoch, 0.6, 28); _fx.funken(f.mitte(), 30, 700, Color("ff6a3a"))
func _zaehle_combo() -> void:
	var s: int = b.zug_schaden; var n: int = b.gespielt; var an := (s >= 20 or n >= 4) and _weg.is_empty() and _hell > 0.0
	if not an: return
	var t := " · ".join(([Sprache.f("%d Schaden", s)] if s > 0 else []) + ([Sprache.f("%d Karten", n)] if n > 1 else [])); if t == _combo_text: return
	_combo_text = t; _combo = 1.6; _combo_puls = 1.0; if not _combo_klang and (n >= 5 or s >= 40): _combo_klang = true; Klang.spiele("combo")
# --- Auswahl mitten im Kampf ---
func _oeffne_auswahl() -> void:
	_schau_aus(); modus = AUSWAHL; _vor = {}; hand.auf = null; hand.wahl = -1; _auswahl = Kartenwahl.neu(k.wahl[0]); _auswahl.z_index = 90; add_child(_auswahl); _auswahl.gewaehlt.connect(beantworte)
## Gibt die Antwort an die Regeln weiter. welche = Stellen in k.wahl[0].karten
func beantworte(welche: Array) -> void:
	if modus != AUSWAHL or not k.loese_wahl(welche): return
	_auswahl.queue_free(); _auswahl = null; modus = WAHL; Klang.spiele("ja"); _spiele_ab()

# --- Stuetzen ---
func _pf_x(i: int) -> float: return PFOSTEN - i * (34.0 if b.stuetzen.size() > 4 else 40.0)
func _stuetze(ev: Dictionary) -> void:
	var p: int = ev.get("platz", -1)
	match ev.art:
		"stuetze":
			_pf.append({"x": _pf_x(p) - 30.0, "hoch": 0.0, "n": float(ev.n), "zuck": 1.0, "art": 1 + (_pf.size() + b.zug) % 3, "blitz": 1.0}); _fx.wolke(Vector2(_pf_x(p), 552), 5, Color("b99a62"), 22, 46); _fx.splitter(Vector2(_pf_x(p), 545), Color("c99542"), 6, 240, 12); wackle(3); await warte(0.13)
		"stuetze_staerker", "stuetzen_staerker":
			for i in _pf.size():
				if p < 0 or i == p: _pf[i].blitz = 1.0; _fx.zahl(Vector2(_pf_x(i), 400), "+%d" % ev.n, Stil.ADER.stuetzen, 26); _fx.glanz(Vector2(_pf_x(i), 460), Color("7a9a30"), 90, 0.3)
			await warte(0.12)
		"stuetze_weg":
			if p < _pf.size():
				var q := _pf[p]; _pf.remove_at(p); var h := _pf_hoch(q); _fx.scherben(Stil.bild("ding/stuetze_%d" % q.art), Rect2(q.x - 32, 552 - h, 64, h), 1.0 if ev.wie == "geraubt" else -0.6, 3, 7, 0.9); _fx.splitter(Vector2(q.x, 470), Color("d8a04a"), 14, 380, 30, 1.0 if ev.wie == "geraubt" else -0.5); wackle(5)
			await warte(0.12)
		"stuetze_getroffen":
			if not _pf.is_empty(): _pf[0].zuck = 1.0; _fx.splitter(Vector2(_pf[0].x + 8, 450), Color("d8a04a"), 9, 300, 14, -0.4); _fx.zahl(Vector2(_pf[0].x, 380), "−%d" % ev.n, Color("e6bf6a"), 30); wackle(3)
			await warte(0.09)
		"splittern":
			for q in _pf: q.zuck = 0.5; _fx.splitter(Vector2(q.x, 480), Color("c99542"), 3, 150, 16)
			await warte(0.05)
	for i in _pf.size(): if i < b.stuetzen.size(): _pf[i].n = float(b.stuetzen[i])
func _nacht(f: Color) -> Color: return f * Color.WHITE.lerp(Color(0.36, 0.42, 0.54), _dunkel)
func _pf_hoch(q: Dictionary) -> float: return (196.0 + minf(q.n, 40.0) * 2.4) * q.hoch
## Kopf und Fuss behalten ihre Form, nur der Schaft streckt sich
func _pfosten(ci: CanvasItem, t: Texture2D, w: float, h: float, f: Color) -> void:
	var g := t.get_size(); var e := minf(w * 0.62, h * 0.4); var q := g.x * 0.62
	for z: Array in [[-h, e, 0.0, q], [-h + e, h - 2.0 * e, q, g.y - 2.0 * q], [-e, e, g.y - q, q]]: ci.draw_texture_rect_region(t, Rect2(-w * 0.5, z[0], w, z[1]), Rect2(0, z[2], g.x, z[3]), f)
func _male_stuetzen(ci: CanvasItem) -> void:
	for i in range(_pf.size() - 1, -1, -1):
		var q := _pf[i]; var t := Stil.bild("ding/stuetze_%d" % q.art); var h := _pf_hoch(q); var w := 56.0 + minf(q.n, 40.0) * 0.4; var y := 556.0 + (i % 2) * 5.0
		ci.draw_texture_rect(Figur.schattenbild(), Rect2(q.x - 44, y - 12, 88, 22), false, Color(1, 1, 1, 0.9)); ci.draw_set_transform(Vector2(q.x, y), sin(_zeit * 60.0) * 0.06 * q.zuck); _pfosten(ci, t, w, h, _nacht(Color.WHITE).lerp(Color(1.9, 1.9, 1.2), q.blitz)); ci.draw_set_transform(Vector2.ZERO)
	for i in range(mini(_pf.size(), b.stuetzen.size()) - 1, -1, -1):
		var q := _pf[i]; var p := Vector2(q.x, 556.0 + (i % 2) * 5.0 - _pf_hoch(q) * 0.70); ci.draw_colored_polygon(Stil.achteck(Rect2(p - Vector2(17, 14), Vector2(34, 28)), 7), Color(0.05, 0.08, 0.06, 0.82)); Stil.zeile(ci, p + Vector2(0, 8), str(b.stuetzen[i]), 24, Color("e4f0a8") if b.stuetzen[i] > 2 else Color("ff9a6a"), "zahl", 0)

# =============================== Eingabe ===============================
func _process(d: float) -> void:
	_halt -= d; if _halt <= 0.0 and _buehne.process_mode == PROCESS_MODE_DISABLED: _buehne.process_mode = PROCESS_MODE_INHERIT
	_zeit += d; _schau_zeit += d; _titel_zeit -= d; _klage_zeit -= d; _kette_zeit -= d; _lampe = move_toward(_lampe, 0.0, d * 2.2); _bewege(d)
	if modus == STAPEL: return
	var frei := not beschaeftigt and modus != AUS and k.ausgang == ""
	_druck = clampf(_druck + (d / 0.34 if Eingabe.pad and Eingabe.haelt("ende") and frei and modus in [WAHL, GURT, FLUG] else -d * 5.0), 0.0, 1.0)
	if modus == AUSWAHL and frei:
		for a: String in ["links", "rechts", "hoch", "runter"]: if Eingabe.schritt(a): _auswahl.tue(a)
		for a: String in ["ja", "ende", "behalten", "zieh", "arm"]: if modus == AUSWAHL and Eingabe.gedrueckt(a): tue(a)
	elif modus != AUS:
		for i in 10: if Eingabe.gedrueckt("k%d" % ((i + 1) % 10)):
			if frei: ziffer(i)
			elif i < hand.karten.size(): _merke_vor("#%d" % hand.karten[i].karte.nr)
		if modus == WAHL and not Eingabe.maus:
			if Eingabe.schritt("links") and not hand.karten.is_empty(): hand.wahl = posmod(maxi(hand.wahl, 0) - 1, hand.karten.size()); _schau_zeit = 0.0; Klang.spiele("tick")
			if Eingabe.schritt("rechts") and not hand.karten.is_empty(): hand.wahl = posmod(hand.wahl + 1, hand.karten.size()); _schau_zeit = 0.0; Klang.spiele("tick")
		for a: String in ["ja", "nein", "behalten", "ende", "zieh", "ablage", "hoch", "runter", "trank", "arm", "vogel"]:
			if not Eingabe.gedrueckt(a) or (a == "ende" and Eingabe.pad): continue
			if frei: tue(a)
			elif a in ["ja", "ende"]: _merke_vor(a)
		if modus in [ZIEL, SCHAU, GURT, WURF, ARM, FLUG] and frei:
			if Eingabe.schritt("links"): tue("links")
			if Eingabe.schritt("rechts"): tue("rechts")
	if not beschaeftigt and modus in [WAHL, ZIEL] and k.ausgang == "" and not _puffer.is_empty():
		var q: Array = _puffer.pop_front(); if _zeit < q[1]: _spiele_vorgemerkt(q[0])
	if _druck >= 1.0 and frei: _druck = 0.0; Input.action_release("e_ende"); beende_zug()
	if Eingabe.maus and frei: _maus()
func _merke_vor(a: String) -> void: if _puffer.size() < 3: _puffer.append([a, _zeit + (0.7 if a in ["ja", "ende"] else 1.8)])
func _spiele_vorgemerkt(a: String) -> void:
	if a[0] != "#" and a[0] != "@": tue(a); return
	for i in hand.karten.size():
		if hand.karten[i].karte.nr != int(a.substr(1)): continue
		if a[0] == "#": ziffer(i)
		elif modus == WAHL: nimm(i)
		return
## Zifferntaste: spielt die Karte gleich, wenn klar ist, gegen wen. Sonst nimmt sie sie auf, ein zweiter Druck spielt sie
func ziffer(i: int) -> void:
	if modus == ZIEL:
		var war := hand.karten.find(hand.auf); if war == i: spiele(); return
		lege_zurueck()
	elif modus in [SCHAU, GURT, WURF, ARM, FLUG]: _schau_aus(); _gurt_zu()
	if modus == WAHL and i < hand.karten.size() and nimm(i) and not feuer and (not _einzeln() or lebend().size() == 1): spiele()
## Alle Handlungen laufen hier durch, auch in den Tests
func tue(a: String) -> void:
	if modus == AUSWAHL: _auswahl.tue(a); return
	match a:
		"ja":
			if modus == WAHL: nimm(hand.wahl)
			elif modus == ZIEL: spiele()
			elif modus == SCHAU: _schau_aus()
			elif modus == GURT: greife(gurt)
			elif modus == WURF: trinke()
			elif modus == ARM: hebe()
			elif modus == FLUG: pirmin.ja()
		"nein":
			if modus == ZIEL: lege_zurueck()
			elif modus == WAHL and feuer: feuer_aus()
			elif modus == SCHAU: _schau_aus()
			elif modus == WURF: modus = GURT; _vor = {}
			elif modus in [GURT, ARM]: _gurt_zu()
			elif modus == FLUG: pirmin.zurueck()
		"links", "rechts":
			var r := 1 if a == "rechts" else -1
			if (modus == ZIEL and _einzeln()) or modus == WURF or (modus == ARM and (hedwig == null or _oben_einzeln())): var l: Array = lebend() if modus != ARM or pirmin == null else pirmin.fangbar(); ziel = l[posmod(maxi(l.find(ziel), 0) + r, l.size())]; _rechne_vor()
			elif modus == FLUG: pirmin.waehle(r)
			elif modus == SCHAU: _schaue(r, 0)
			elif modus == GURT: gurt = posmod(gurt + r, maxi(k.traenke.size(), 1)); Klang.spiele("tick"); _rechne_vor()
		"hoch":
			if modus == WAHL: modus = SCHAU; schau = ["gegner", lebend()[0]]; _schau_zeit = 9.0
			elif modus == SCHAU: _schaue(0, -1)
		"runter":
			if modus == ZIEL: lege_zurueck()
			elif modus == SCHAU: _schaue(0, 1)
			elif modus in [GURT, WURF, ARM]: _gurt_zu()
			elif modus == FLUG: pirmin.zurueck()
		"arm": greife_arm()
		"vogel":
			if pirmin != null:
				if modus == FLUG: pirmin.aus()
				elif modus in [WAHL, SCHAU, ZIEL, GURT, WURF, ARM]:
					if modus == ZIEL: lege_zurueck()
					pirmin.greife()
		"trank":
			if modus in [GURT, WURF]: _gurt_zu()
			elif modus in [WAHL, SCHAU, ARM]:
				if k.traenke.is_empty(): _klage_an("An deinem Gürtel hängt kein Trank")
				else: _schau_aus(); modus = GURT; gurt = clampi(gurt, 0, k.traenke.size() - 1); Klang.spiele("karte", 1.2); _rechne_vor()
		"behalten":
			if modus == WAHL: merke(hand.wahl)
			elif modus == FLUG and pirmin != null: pirmin.fliege_alle()
		"ende": if modus in [WAHL, SCHAU, GURT, FLUG]: _schau_aus(); beende_zug()
		"zieh", "ablage":
			if modus == FLUG and pirmin != null: pirmin.wechsle_vogel(-1 if a == "zieh" else 1)
			elif a == "zieh" and hedwig != null and modus in [WAHL, SCHAU] and k.kann_oben(): greife_oben()
			elif a == "zieh" and modus == ARM and armtat == "oben": _gurt_zu(); zeige_stapel(a)
			elif modus in [WAHL, SCHAU]: zeige_stapel(a)
func _einzeln() -> bool: return hand.auf != null and Blatt.daten(hand.auf.karte.id).ziel == "einer"
func nimm(i: int) -> bool:
	if beschaeftigt or i < 0 or i >= hand.karten.size(): return false
	var c := hand.karten[i]
	if feuer and not k.kann_feuer(i): _klage_an(Blatt.name(c.karte) + Sprache.t(" brennt nicht") if not Blatt.hindernis(c.karte.id) else Sprache.t("Das hier wird man so nicht los")); return false
	if not feuer and not k.kann(i): _klage_an(("Zu wenig Licht" if hedwig == null else "Passt nicht mehr ins Soll" if b.h.licht > 0 else "Das Soll ist voll") if k.kosten(c.karte) >= 0 else "Eingefroren, bis dein Zug endet" if c.karte.has("eis") else Sprache.f("%s lässt sich nicht spielen", Blatt.name(c.karte))); c.position.x += 14; return false
	Klang.spiele("karte", 1.15); hand.wahl = i; hand.auf = c; modus = ZIEL; hand.auf_ort = Vector2(640, 634); ziel = ziel if ziel in lebend() else lebend()[0]; _rechne_vor(); return true
func lege_zurueck() -> void: Klang.spiele("karte", 0.85); hand.auf = null; modus = WAHL; _vor = {}; _zieht = false; _faerbe_hand()
func spiele() -> void:
	if hand.auf == null: return
	var i := hand.karten.find(hand.auf); var z := ziel if _einzeln() else -1; modus = WAHL; _vor = {}; _zieht = false
	var ging := k.ins_feuer(i, z) if feuer else k.spiele(i, z); feuer = false
	if not ging: hand.auf = null; _faerbe_hand(); return
	_gelernt += 1
	if Eingabe.maus: hand.wahl = -1
	_spiele_ab()
# --- Felsarm ---
## Hebt den Arm gegen einen Gegner. Ist er schon oben, geht er wieder herunter. Steht nur einer da, braucht es kein Zielen
func greife_arm() -> void:
	if beschaeftigt or modus in [STAPEL, AUS, AUSWAHL]: return
	if jost != null: greife_feuer(); return
	if hedwig != null: greife_lot(); return
	if pirmin != null: pirmin.greife_kaefig(); return
	if modus == ARM: _gurt_zu(); return
	if modus == ZIEL: lege_zurueck()
	_schau_aus(); _gurt_zu()
	if not k.kann_arm(): _klage_an("Der Arm ist voll Stein" if k.h.stein >= Ader.STEIN_MAX else "Der Arm hat in diesem Kampf schon etwas gefangen"); return
	if k.h.arm >= 0: ziel = k.h.arm; hebe(); return
	var l := lebend(); ziel = l[0]; for i: int in l: if _schwere(i) > _schwere(ziel): ziel = i
	if l.size() == 1: hebe(); return
	modus = ARM; hand.wahl = -1 if Eingabe.maus else hand.wahl; Klang.spiele("karte", 0.7); _rechne_vor()
## Jost: Der Haken liegt bereit, die naechste aufgenommene Karte geht ins Feuer. Noch einmal gedrueckt, und er legt ihn weg.
## Es braucht immer zwei Schritte (Karte aufnehmen, ausspielen), weil die Karte danach fuer immer weg ist
func greife_feuer() -> void:
	if feuer: feuer_aus(); return
	if modus == ZIEL: lege_zurueck()
	_schau_aus(); _gurt_zu()
	if k.h.brand >= Glut.BRAND_MAX: _klage_an("Fünf Brandmale. Mehr hält er nicht aus"); return
	if k.h.feuer_weg > 0: _klage_an("In diesem Kampf ist schon etwas im Feuer"); return
	if not range(k.hand.size()).any(func(i: int) -> bool: return k.kann_feuer(i)): _klage_an("Nichts auf der Hand, das brennt"); return
	feuer = true; Klang.spiele("feuer", 0.8); _faerbe_hand(); if not Eingabe.maus and (hand.wahl < 0 or not hand.karten[hand.wahl].spielbar): hand.wahl = _erste_spielbare()
func feuer_aus() -> void:
	if modus == ZIEL: hand.auf = null; modus = WAHL; _vor = {}
	feuer = false; Klang.spiele("karte", 0.7); _faerbe_hand()
func _probe_feuer(i: int, z: int) -> Kampf:
	var p := k.kopie(1); p.zieh = []; for j in 40: p.zieh.append({"id": "verdeckt", "plus": false, "nr": -2})
	p.ins_feuer(i, z); return p
## Hedwig: Das Lot dreht sich schon, ein zweiter Druck bestaetigt. Was danach bleibt, steht dabei
func greife_lot() -> void:
	if modus == ARM: if armtat == "irrt": hebe()
	if modus == ARM: _gurt_zu(); return
	if beschaeftigt: return
	if modus == ZIEL: lege_zurueck()
	_schau_aus(); _gurt_zu()
	if not k.kann_irren(): _klage_an("Mehr Irrtum verträgt der Berg nicht" if k.h.abweichung >= Mass.ABW_MAX else "In diesem Kampf hat er sich schon geirrt" if k.h.irrt_weg > 0 else "Es ist doch schon aufgegangen" if k.h.licht <= 0 else "Leg erst etwas, dann irrt er sich"); return
	ziel = ziel if ziel in lebend() else lebend()[0]; armtat = "irrt"; modus = ARM; Klang.spiele("lot"); _rechne_vor()
## Hedwig: die oberste Karte vom Stapel aufnehmen (Ich weiss, was kommt)
func greife_oben() -> void:
	if beschaeftigt or not k.kann_oben(): return
	if modus == ZIEL: lege_zurueck()
	_schau_aus(); _gurt_zu(); ziel = ziel if ziel in lebend() else lebend()[0]; armtat = "oben"; modus = ARM; Klang.spiele("karte", 1.15); _rechne_vor()
func _oben_einzeln() -> bool: return armtat == "oben" and not k.zieh.is_empty() and Blatt.daten(k.zieh[-1].id).ziel == "einer"
func hebe() -> void:
	if hedwig != null:
		var tat := armtat; var ging := k.irre() if tat == "irrt" else k.spiele_oben(ziel if _oben_einzeln() else -1); _gurt_zu(); if ging: _spiele_ab()
		return
	modus = WAHL; _vor = {}; if k.hebe_arm(ziel) if pirmin == null else k.fange(ziel): _spiele_ab()
## Haertester angekuendigter Hieb: Den ersten faengt der Arm
func _schwere(i: int) -> int: return int(b.absichten[i].hiebe[0][0]) if i < b.absichten.size() and not b.absichten[i].hiebe.is_empty() else 0
# --- Traenke ---
func _gurt_zu() -> void: modus = WAHL; _vor = {}; armtat = ""
## Nimmt Trank i vom Guertel. Braucht er ein Ziel, wird erst gezielt, sonst wirkt er gleich
func greife(i: int) -> void:
	if beschaeftigt or i < 0 or i >= k.traenke.size(): return
	gurt = i
	if not k.kann_trinken(i): _klage_an("Der Wächter würde es auspusten" if k.traenke[i] == "streichholz" else "Der wirkt von selbst, wenn du fällst"); return
	if Traenke.D[k.traenke[i]].ziel == "einer": modus = WURF; ziel = ziel if ziel in lebend() else lebend()[0]; Klang.spiele("karte", 1.3); _rechne_vor(); return
	trinke()
func trinke() -> void:
	var id: String = k.traenke[gurt]; var z := ziel if Traenke.D[id].ziel == "einer" else -1; _gurt_zu()
	if k.trinke(gurt, z): gurt = 0; _spiele_ab()
func merke(i: int) -> void:
	if i < 0 or i >= hand.karten.size(): return
	var c := hand.karten[i].karte; if Blatt.hindernis(c.id): _klage_an(Blatt.name(c) + (Sprache.t(" passt nicht in die Brusttasche") if jost == null else Sprache.t(" lässt sich nicht aus dem Feuer nehmen"))); return
	if c.nr in tasche: tasche.erase(c.nr)
	else:
		tasche.append(c.nr); Klang.spiele("karte", 0.7); if tasche.size() > k.taschen(): tasche.pop_front()
	_faerbe_hand()
func beende_zug() -> void:
	if beschaeftigt or k.ausgang != "": return
	hand.auf = null; modus = WAHL; _vor = {}; feuer = false; k.beende_zug(tasche.duplicate()); tasche.clear(); droht = 0; _spiele_ab()
func _klage_an(s: String) -> void: Klang.spiele("nein"); _klage = s; _klage_zeit = 1.4
func _rechne_vor() -> void:
	if modus in [GURT, WURF] and not k.kann_trinken(gurt): _vor = {}; return
	if modus == ZIEL: _faerbe_hand()
	var p := pirmin.probe() if modus == FLUG else _probe_arm() if modus == ARM else _probe_feuer(hand.karten.find(hand.auf), ziel if _einzeln() else -1) if modus == ZIEL and feuer else k.probe(hand.karten.find(hand.auf), ziel if _einzeln() else -1) if modus == ZIEL else k.probe(hand.wahl, -1) if modus == WAHL else k.probe_trank(gurt, ziel if modus == WURF else -1); _vor = {"droht": p.drohender_verlust() if p.ausgang == "" and not blind() else 0, "kommt": p.drohender_schaden() if p.ausgang == "" and not blind() else 0, "gegner": []}
	for i in k.gegner.size(): var n: Dictionary = p.gegner[i]; _vor.gegner.append({"schaden": k.gegner[i].leben - maxi(n.leben, 0), "risse": n.risse, "tot": n.leben <= 0 and k.gegner[i].leben > 0, "deckung": n.deckung})
func _probe_arm() -> Kampf:
	if pirmin != null: var q := k._verdeckte_kopie(); q.fange(ziel); return q
	if hedwig == null: var q := k.kopie(1); q.hebe_arm(ziel); return q
	var p := k._verdeckte_kopie(); if armtat == "irrt": p.irre()
	else: p.spiele_oben(ziel if _oben_einzeln() else -1)
	return p
func _schau_aus() -> void:
	if modus == SCHAU: modus = WAHL
	schau = []
## Umsehen mit dem Controller: unten die Figuren, darueber Schichten und Relikte
func _schaue(dx: int, dy: int) -> void:
	var figs := [["held"]]; if jost != null: for i in b.meiler.size(): figs.append(["meiler", i])
	if hedwig != null: figs.push_front(["soll"]); for i in b.obere.size(): figs.append(["offen", i])
	if pirmin != null: figs = [["fluege"], ["kaefig"], ["held"]]; for i in pirmin.voegel().size(): figs.append(["vogel", i])
	for i in lebend(): figs.append(["gegner", i])
	var dinge := []; for i in b.schichten.size(): dinge.append(["schicht", i])
	for i in b.traenke.size(): dinge.append(["trank", i])
	for i in _relikte().size(): dinge.append(["relikt", i])
	for i in _berg().size(): dinge.append(["verwerfung", i])
	var unten := schau in figs
	if dy > 0:
		if unten: _schau_aus()
		else: schau = ["held"]
		return
	if dy < 0:
		if unten and not dinge.is_empty(): schau = dinge[-1]
		return
	var l := figs if unten else dinge; schau = l[posmod(l.find(schau) + dx, l.size())]
func _relikte() -> Array: return (info.steine if not info.steine.is_empty() else [info.schluss] if info.schluss != "" else []).map(func(s: String) -> String: return "ss_" + s) + info.relikte
## Verwerfungen, gleiche zusammengezaehlt: [[Kennung, Anzahl], ...]
func _berg() -> Array:
	var n := {}; for v: String in info.verwerfungen: n[v] = n.get(v, 0) + 1
	return n.keys().map(func(v: String) -> Array: return [v, n[v]])
func _berg_feld(i: int) -> Rect2: return Rect2(re - 38, ob + 84 + i * 32, 30, 30)
func zeige_stapel(a: String) -> void:
	if a == "ablage" and k.ablage.is_empty() and not k.raus.is_empty(): a = "raus"
	var l: Array = (k.zieh if a == "zieh" else k.raus if a == "raus" else k.ablage).duplicate(); if l.is_empty(): _klage_an("Dieser Stapel ist leer"); return
	_schau_aus(); modus = STAPEL; _stapelbild = Stapelbild.neu({"zieh": "Ziehstapel", "ablage": "Ablage", "raus": "Verbraucht"}[a], "Die Reihenfolge bleibt verborgen." if a == "zieh" else "Kommt erst nach dem Kampf wieder." if a == "raus" else "" if k.raus.is_empty() or Eingabe.maus else Sprache.f("Noch einmal %s: verbrauchte Karten.", Eingabe.name_von("ablage")), l, a != "zieh"); _stapelbild.z_index = 100; add_child(_stapelbild)
	_stapelbild.zu.connect(func() -> void:
		modus = WAHL; _stapelbild.queue_free(); if a == "ablage" and Eingabe.gedrueckt("ablage") and not k.raus.is_empty(): zeige_stapel("raus"))

# --- Maus und Finger ---
func _gegner_unter(p: Vector2) -> int:
	var best := -1; var d := INF
	for i in lebend():
		var f := _fig(i); if f == null or not f.trifft(p): continue
		var w := minf(absf(p.x - f.boden().x), absf(p.x - f.versatz.x - f.boden().x))
		if w < d: d = w; best = i
	return best
func _maus() -> void:
	var p := Eingabe.maus_in(self)
	if modus == AUSWAHL: _auswahl.zeige_auf(p)
	elif modus == ZIEL:
		var g := _gegner_unter(p); if _einzeln() and g >= 0 and g != ziel: ziel = g; _rechne_vor()
		if _zieht and not _einzeln(): hand.auf_ort = p
		elif _maus_unten != Vector2.INF and p.distance_to(_maus_unten) > 14.0 and not _zieht: _zieht = true
	elif modus in [WURF, ARM]:
		var g := _gegner_unter(p); if g >= 0 and g != ziel and (pirmin == null or modus == WURF or k.kann_fangen(g)): ziel = g; _rechne_vor()
	elif modus == FLUG:
		pirmin.zeige_auf(p); if _maus_unten != Vector2.INF and p.distance_to(_maus_unten) > 14.0: _zieht = true
	elif modus == WAHL:
		var vo := pirmin.unter(p) if pirmin != null else -1; var n := hand.unter(p) if vo < 0 else pirmin.kartenplatz(vo); if n != hand.wahl: hand.wahl = n; _schau_zeit = 0.0; if n >= 0: Klang.spiele("tick")
		# Was sich nicht erst ein Ziel suchen muss, zeigt seine Wirkung schon beim Zeigen
		var nr: int = hand.karten[n].karte.nr if n >= 0 and Blatt.daten(hand.karten[n].karte.id).ziel != "einer" and k.kann(n) and not feuer else -1
		if nr != _vor_nr and (nr < 0 or _schau_zeit > 0.08): _vor_nr = nr; _vor = {}; if nr >= 0: _rechne_vor()
		schau = []
		if vo >= 0: schau = ["vogel", vo]
		elif n < 0:
			var g := _gegner_unter(p)
			if pirmin != null and pirmin.im_kaefig(p): schau = ["kaefig"]
			elif pirmin != null and p.distance_to(pirmin.fluegort()) < 30.0: schau = ["fluege"]
			elif jost != null and jost.unter(p) >= 0: schau = ["meiler", jost.unter(p)]
			elif hedwig != null and hedwig.unter(p) >= 0: schau = ["offen", hedwig.unter(p)]
			elif hedwig != null and p.distance_to(hedwig.mitte()) < 58.0: schau = ["soll"]
			elif g >= 0: schau = ["gegner", g]
			elif held.flaeche().has_point(p): schau = ["held"]
			else:
				if p.distance_to(_armort()) < 40.0: schau = ["arm"]
				for i in b.schichten.size(): if _schicht_feld(i).has_point(p): schau = ["schicht", i]
				for i in _relikte().size(): if _relikt_feld(i).has_point(p): schau = ["relikt", i]
				for i in b.traenke.size(): if _gurt_feld(i).has_point(p): schau = ["trank", i]
				for i in _berg().size(): if _berg_feld(i).has_point(p): schau = ["verwerfung", i]
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and modus != STAPEL and _menuefeld().has_point(Eingabe.maus_in(self)): menue.emit(); return
	if not e is InputEventMouseButton or modus in [STAPEL, AUS]: return
	var p := Eingabe.maus_in(self)
	if beschaeftigt:      # schon die naechste Karte greifen, waehrend die letzte noch fliegt
		if modus == WAHL and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and p.y > 640.0: var i := hand.unter(p); if i >= 0: _merke_vor("@%d" % hand.karten[i].karte.nr)
		return
	if modus == AUSWAHL:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _auswahl.klick(p)
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _auswahl.rolle(90.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -90.0)
		return
	if modus in [GURT, WURF] and e.pressed:
		for i in k.traenke.size(): if _gurt_feld(i).has_point(p) and e.button_index == MOUSE_BUTTON_LEFT: greife(i); return
		if modus == WURF and _gegner_unter(p) >= 0 and e.button_index == MOUSE_BUTTON_LEFT: ziel = _gegner_unter(p); trinke()
		else: _gurt_zu()
		return
	if modus == FLUG: pirmin.klick(e, p); return
	if modus == ARM and hedwig != null and e.pressed:
		var g := _gegner_unter(p); var auf := p.distance_to(_armort()) < 40.0 if armtat == "irrt" else g >= 0 if _oben_einzeln() else hedwig.unter(p) == 0 or p.y < 560.0
		if auf and e.button_index == MOUSE_BUTTON_LEFT: if g >= 0: ziel = g
		if auf and e.button_index == MOUSE_BUTTON_LEFT: hebe()
		else: _gurt_zu()
		return
	if modus == ARM and e.pressed:
		var g := _gegner_unter(p); if g >= 0 and e.button_index == MOUSE_BUTTON_LEFT and (pirmin == null or k.kann_fangen(g)): ziel = g; hebe()
		else: _gurt_zu()
		return
	if e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
		if modus == ZIEL: lege_zurueck()
		elif feuer: feuer_aus()
		elif hand.wahl >= 0: merke(hand.wahl)
	elif e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if modus == ZIEL:
			if _einzeln():
				if _gegner_unter(p) >= 0: ziel = _gegner_unter(p); spiele()
				else: lege_zurueck()
			elif p.y < 640.0 or hand.auf.trifft(Eingabe.ort): spiele()
			else: lege_zurueck()
			return
		if _knopffeld().has_point(p): beende_zug(); return
		if p.distance_to(_armort()) < 40.0: greife_arm(); return
		if hedwig != null and hedwig.unter(p) == 0 and k.kann_oben(): greife_oben(); return
		if pirmin != null and p.distance_to(pirmin.fluegort()) < 34.0 and k.kann_fliegen(): pirmin.greife(); return
		if pirmin != null and pirmin.unter(p) >= 0 and (k.kann_fliegen() or hand.unter(p) < 0):
			if pirmin.nimm(pirmin.unter(p)): _maus_unten = p; _zieht = false
			return
		for i in k.traenke.size(): if _gurt_feld(i).has_point(p): modus = GURT; gurt = i; schau = []; Klang.spiele("karte", 1.2); _rechne_vor(); return
		if p.distance_to(hand.stapel) < 46: zeige_stapel("zieh"); return
		if p.distance_to(hand.ablage) < 46: zeige_stapel("ablage"); return
		if b.raus > 0 and p.distance_to(_raus_ort()) < 26: zeige_stapel("raus"); return
		hand.wahl = hand.unter(p); if hand.wahl >= 0 and nimm(hand.wahl): _maus_unten = p; _zieht = false
	elif e.button_index == MOUSE_BUTTON_LEFT:
		var zog := _zieht; _maus_unten = Vector2.INF; _zieht = false
		if modus == ZIEL and zog:
			if _einzeln() and _gegner_unter(p) >= 0: ziel = _gegner_unter(p); spiele()
			elif not _einzeln() and p.y < 560.0: spiele()
			else: lege_zurueck()

# =============================== Bewegung und Licht ===============================
func _bewege(d: float) -> void:
	_wackel = move_toward(_wackel, 0.0, d * 46.0); _zoom = move_toward(lerpf(_zoom, 0.0, 1.0 - exp(-9.0 * d * tempo)), 0.0, d * 0.01) if _halt <= 0.0 else _zoom; _buehne.scale = Vector2.ONE * (1.0 + _zoom); _buehne.position = Vector2(sin(_zeit * 71.0), cos(_zeit * 83.0)) * _wackel * 0.5 - _zoom_ort * _zoom
	_rand = maxf(_rand - d * 2.4, 0.0); _combo_puls = maxf(_combo_puls - d * 5.0, 0.0); _combo = maxf(_combo - d * (3.0 if not _weg.is_empty() or b.gespielt == 0 else 0.0), 0.0); for id: String in _puls.keys(): _puls[id] -= d * 1.7; if _puls[id] <= 0.0: _puls.erase(id)
	if jost != null: jost.bewege(d)
	if hedwig != null: hedwig.bewege(d)
	if pirmin != null: pirmin.bewege(d)
	Klang.setze_spannung(_wuetend.keys().any(func(i: int) -> bool: return i < b.gegner.size() and b.gegner[i].leben > 0), _wenig() and k.ausgang == ""); _zuende(d)
	# Die Figur ist die Lampe: Mit jedem ausgegebenen Licht erlischt Glut im Arm, und die Buehne wird dunkler. Karten, Zahlen und Absichten bleiben hell
	var an := clampf(float(b.h.licht) / maxf(b.h.lichtmax if hedwig == null else b.h.soll, 1.0), 0.0, 1.0); var fl := 0.5 + 0.5 * sin(_zeit * 7.3) * sin(_zeit * 3.1 + 1.0) + 0.25 * sin(_zeit * 17.0); var nacht := pow(1.0 - an, 0.95) * 0.88 if buehne else 0.0
	if _hell <= 0.0: nacht = 1.0; an = 0.0
	_dunkel = lerpf(_dunkel, nacht, 1.0 - exp(-(9.0 if nacht < _dunkel else 2.6) * d)); held.feuer = an; held.dunkel = _dunkel * 0.7; for f in figuren: if f != null: f.dunkel = _dunkel
	_grund.modulate = Color.WHITE.lerp(Color(0.13, 0.17, 0.27), _dunkel) * Color(0.98 + 0.015 * fl, 1.0, 1.0) * Color.WHITE.lerp(Color(0.80, 0.74, 0.96), PlanTiefe.tief(info.sohle)); var s := (5.6 + 0.25 * fl) * (1.0 if _hell > 0.0 else 0.0); _schimmer.scale = _schimmer.scale.lerp(Vector2(s, s), 1.0 - exp(-8.0 * d)); _schimmer.modulate = Color(1.0, 0.58, 0.2, (0.20 + 0.05 * fl) * (1.0 - 0.75 * _dunkel))
	var al := lerpf(_armlicht.modulate.a / _schein, an * (0.40 + 0.07 * fl) + _lampe * 0.35, 1.0 - exp(-7.0 * d)) if _hell > 0.0 else 0.0; _armlicht.modulate.a = al * _schein; _armlicht.scale = Vector2.ONE * (3.2 + 2.0 * an + 0.12 * fl)
	for q in _reden: q.ab -= d; if q.ab <= 0.0: q.zeit -= d
	_reden = _reden.filter(func(q: Dictionary) -> bool: return q.zeit > 0.0)
	for q in _motten:
		q.p += (q.v + Vector2(sin(_zeit * 0.7 + q.z) * 8.0, 0)) * d; if q.p.y < 40.0 or q.p.y > 610.0 or q.p.x < li - 30 or q.p.x > re + 30: q.p = Vector2(randf_range(li, re), randf_range(480, 600))
	for i in _pf.size(): var q := _pf[i]; q.x = lerpf(q.x, _pf_x(i), 1.0 - exp(-12.0 * d)); q.hoch = lerpf(q.hoch, 1.0, 1.0 - exp(-16.0 * d)); q.zuck = move_toward(q.zuck, 0.0, d * 3.5); q.blitz = move_toward(q.blitz, 0.0, d * 3.0)
	_laufe("held", b.h.leben, d); for i in b.gegner.size(): if _anz.has(i): _laufe(i, b.gegner[i].leben, d)
	if hedwig != null: hedwig.aktualisiere_hilfe()
	for i in hand.karten.size():
		var c := hand.karten[i]
		if c.passts == 2 and i != hand.wahl and c != hand.auf: c.scheinfarbe = Color("ffe08a"); c.schein = 0.82 + 0.14 * sin(_zeit * 6.0)
		elif c.passts == 1 and i != hand.wahl and c != hand.auf: c.scheinfarbe = Color("7fb2ff"); c.schein = 0.52
		else: c.scheinfarbe = Color("ff6a1c") if feuer else Stil.GOLD if c != hand.auf else Kartenbild.farbe(c.karte); c.schein = (0.95 if i == hand.wahl or c == hand.auf else 0.36) if c.spielbar and not beschaeftigt else (0.5 if i == hand.wahl else 0.0)
	hand.ruhig = beschaeftigt or (modus == SCHAU and not Eingabe.maus); hand.unten = lerpf(hand.unten, 1.0 if k.ausgang != "" else 0.0, 1.0 - exp(-6.0 * d))
func _wenig() -> bool: return b.h.leben * 4 < b.h.max and b.h.leben > 0
## Risse, Wut und Flammen liegen auf den Figuren selbst
func _zuende(d: float) -> void:
	_funken_zeit -= d; var sprueht := _funken_zeit <= 0.0 and _brennt != "" and _halt <= 0.0; if sprueht: _funken_zeit = 0.07
	for i in lebend():
		var f := _fig(i); if f == null: continue
		f.risse = clampf(b.gegner[i].risse / 15.0, 0.0, 1.0); f.wut = 1.0 if b.gegner[i].wut else 0.0; f.brennend = 1.0 if _brennt != "" else 0.0
		if f.id == "haustuer": f.halte("haustuer_offen" if b.gegner[i].get("offen", false) else "", 0.566)
		if sprueht: _fx.hell.dazu({"art": "funke", "p": f.mitte() + Vector2(randf_range(-0.4, 0.4) * f.breit, randf_range(-0.3, 0.45) * f.hoch), "v": Vector2(randf_range(-20, 20), randf_range(-170, -70)), "g": -60.0, "d": randf_range(0.4, 0.9), "f": Color("c070ff") if randf() < 0.5 else Color("ffc04a"), "gr": randf_range(1.6, 3.4)})
func _male_rand(ci: CanvasItem) -> void:
	var a := _rand; var f := _randfarbe; if _wenig() and _hell > 0.0 and a < 0.3: f = Color("b01414"); a = maxf(a, 0.26 + 0.16 * pow(maxf(sin(_zeit * 6.8), 0.0), 3.0))
	if a <= 0.01: return
	var v := Color(f, minf(a, 1.0) * 0.5); var n := Color(f, 0.0); var t := 130.0
	_verlauf(ci, Rect2(li, ob, re - li, t), v, n); _verlauf(ci, Rect2(li, 800 - t, re - li, t), n, v)
	for q: Array in [[li, li + t * 1.3], [re, re - t * 1.3]]: ci.draw_polygon(PackedVector2Array([Vector2(q[0], ob), Vector2(q[1], ob), Vector2(q[1], 800), Vector2(q[0], 800)]), PackedColorArray([v, n, n, v]))
func _laufe(w: Variant, soll: int, d: float) -> void: var a: Dictionary = _anz[w]; a.leben = move_toward(lerpf(a.leben, soll, 1.0 - exp(-22.0 * d)), soll, d * 4.0); a.geist = maxf(move_toward(lerpf(a.geist, soll, 1.0 - exp(-2.6 * d)), soll, d * 3.0), a.leben)
func _male_luft(ci: CanvasItem) -> void:
	PlanTiefe.kampf(ci, info.sohle, _zeit if ruettel else 0.0)
	for i in 5: var p := Vector2(560 + i * 90 + sin(_zeit * 0.23 + i * 2.1) * 60, 470 + cos(_zeit * 0.31 + i) * 22); var g := 150.0 + 30.0 * sin(_zeit * 0.4 + i * 1.7); ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(g, g * 0.55), Vector2(g * 2, g * 1.1)), false, Color(0.62, 0.32, 0.78, 0.13))
	for q in _motten: ci.draw_circle(q.p, q.g, Color(q.f, 0.25 + 0.3 * sin(_zeit * 1.3 + q.z)))

## Was nur diese Figur auf der Buehne hat
func _male_eigenes(ci: CanvasItem) -> void:
	if jost != null: jost.male_meiler(ci); jost.male_rauch(ci)
	if hedwig != null: hedwig.male_pfloecke(ci)
	if pirmin != null: pirmin.male_hinten(ci)

# =============================== Balken und Absichten ===============================
func _male_balken(ci: CanvasItem) -> void:
	var c := hand.auf; var alle: bool = c != null and Blatt.daten(c.karte.id).ziel == "alle"; var puls := 0.6 + 0.4 * sin(_zeit * 6.0)
	if modus == ZIEL and c != null:
		var f := Kartenbild.farbe(c.karte); if not alle and not _einzeln(): _markiere(ci, held, f, puls)
		for i in lebend(): if alle or (_einzeln() and i == ziel): _markiere(ci, _fig(i), f, puls)
	elif modus in [GURT, WURF] and gurt < b.traenke.size():
		var q: Dictionary = Traenke.D[b.traenke[gurt]]; var f: Color = Stil.ADER[q.get("ader", "")]; if q.ziel == "selbst": _markiere(ci, held, f, puls)
		for i in lebend(): if q.ziel == "alle" or (modus == WURF and i == ziel): _markiere(ci, _fig(i), f, puls)
	elif modus == ARM: _markiere(ci, _fig(ziel), Color("ff9a3c"), puls)
	elif modus == SCHAU and not schau.is_empty(): _markiere(ci, held if schau[0] == "held" else _fig(schau[1]) if schau[0] == "gegner" else null, Stil.BEIN, puls)
	if _hell > 0.0: _balken(ci, "held", held, b.h, _vor.get("droht", droht) if not beschaeftigt else 0, 186.0)
	if _hell > 0.0 and not beschaeftigt and k.ausgang == "" and not blind(): _male_kommt(ci)
	var l := lebend().filter(func(i: int) -> bool: return _fig(i) != null); var eng := 190.0   # so viel Platz hat jeder Balken bis zum Nachbarn
	for j in l.size() - 1: eng = minf(eng, absf(_fig(l[j + 1]).boden().x - _fig(l[j]).boden().x) - 44.0)
	for i: int in l:
		var f := _fig(i); var v: Dictionary = _vor.gegner[i] if _vor.has("gegner") and i < _vor.gegner.size() else {}; _balken(ci, i, f, b.gegner[i], v.get("schaden", 0), clampf(f.breit * 0.62, 58.0, maxf(eng, 58.0)), v)
		if f.id == "leerer_kittel": _male_kragen(ci, f)
		if not _weg.has(i): _absicht(ci, i, f)
## Im Kragen des Kittels haengt die Karte, die er gerade anprobiert: die zuletzt gespielte
func _male_kragen(ci: CanvasItem, f: Figur) -> void:
	if b.letzte.is_empty(): return
	var t := Stil.bild("karte/" + b.letzte.id); var g := t.get_size(); var p := f.punkt(0.46, 0.21); var r := Rect2(-17, -23, 34, 46); var w := g.y * r.size.x / r.size.y
	ci.draw_set_transform(p + Vector2(0, sin(_zeit * 1.9) * 1.5), 0.10 + sin(_zeit * 1.3) * 0.05); ci.draw_texture_rect(Effekt.weich(), r.grow(24), false, Color(0.2, 0.95, 0.85, 0.55)); ci.draw_rect(r.grow(2.5), Color("12302f")); ci.draw_texture_rect_region(t, r, Rect2((g.x - w) * 0.5, 0, w, g.y), Color(0.85, 1.1, 1.08)); ci.draw_rect(r.grow(1.0), Kartenbild.farbe(b.letzte), false, 2.0); ci.draw_set_transform(Vector2.ZERO)
## Ueber der Heldin: alles, was die Gegner zusammen austeilen, und was davon durchkommt
func _male_kommt(ci: CanvasItem) -> void:
	var n: int = _vor.get("kommt", _kommt); if n <= 0: return
	var weg: int = _vor.get("droht", droht); var s := "→ −%d" % weg if weg > 0 else "hält"; var p := held.kopf() + Vector2(8, 10); var b1 := Stil.breite(str(n), 27, "zahl"); var ganz := 34.0 + b1 + 10.0 + Stil.breite(s, 21, "fett"); var x := p.x - ganz * 0.5
	ci.draw_texture_rect(Effekt.weich(), Rect2(x - 26, p.y - 34, ganz + 52, 62), false, Color(0.02, 0.04, 0.06, 0.75)); Stil.symbol(ci, Deutung.hiebbild("", "hieb", n), Vector2(x + 14, p.y - 4), 32); Stil.zeile(ci, Vector2(x + 34, p.y + 6), str(n), 27, Color("ffe3c4"), "zahl", -1, 7); Stil.zeile(ci, Vector2(x + 44 + b1, p.y + 5), s, 21, Stil.ROT if weg > 0 else Stil.GRUEN, "fett", -1, 6)
func _markiere(ci: CanvasItem, f: Figur, farbe: Color, puls: float) -> void:
	if f == null: return
	var p := f.boden(); var w := f.breit * 0.46; ci.draw_set_transform(p, 0.0, Vector2(1.0, 0.24)); ci.draw_arc(Vector2.ZERO, w, 0, TAU, 44, Color(farbe, 0.9 * puls), 7.0, true); ci.draw_arc(Vector2.ZERO, w * 0.86, 0, TAU, 44, Color(farbe, 0.3), 12.0, true); ci.draw_set_transform(Vector2.ZERO)
func _balken(ci: CanvasItem, wer: Variant, f: Figur, w: Dictionary, verlust: int, breit: float, v := {}) -> void:
	var p := f.boden(); var r := Rect2(p.x - breit * 0.5, 568, breit, 15); var a: Dictionary = _anz[wer]; var m := maxf(w.max, 1.0); var farbe := Color("d8402f") if w.deckung == 0 else Color("3b8ea8")
	ci.draw_colored_polygon(Stil.achteck(r.grow(3), 6), Color(0.03, 0.05, 0.07, 0.92)); ci.draw_colored_polygon(Stil.achteck(r, 4), Color(0.16, 0.12, 0.15))
	var x := func(q: float) -> float: return clampf(q / m, 0.0, 1.0) * breit
	if a.geist > a.leben + 0.2: ci.draw_rect(Rect2(r.position.x + x.call(a.leben), r.position.y, x.call(a.geist) - x.call(a.leben), r.size.y), Color("f7d9a0"))
	ci.draw_rect(Rect2(r.position, Vector2(x.call(a.leben), r.size.y)), farbe); ci.draw_rect(Rect2(r.position, Vector2(x.call(a.leben), r.size.y * 0.42)), farbe.lightened(0.18))
	if verlust > 0: var u: float = x.call(maxf(a.leben - verlust, 0.0)); ci.draw_rect(Rect2(r.position.x + u, r.position.y, x.call(a.leben) - u, r.size.y), Color("ffd27a").lerp(farbe, 0.35 + 0.35 * sin(_zeit * 7.0)))
	Stil.zeile(ci, Vector2(p.x, r.position.y + 13), "%d/%d" % [w.leben, w.max], 17, Stil.BEIN, "zahl", 0, 5)
	if w.deckung > 0: var q := Vector2(r.position.x - 12, r.position.y + 6); Stil.symbol(ci, "zeichen/panzer", q, 42); Stil.zeile(ci, q + Vector2(0, 7), str(w.deckung), 21, Color.WHITE, "zahl", 0, 5)
	var ri: int = v.get("risse", w.get("risse", 0)); if ri > 0: var q := Vector2(r.end.x + 14, r.position.y + 6); Stil.symbol(ci, "zeichen/risse", q, 50); Stil.zeile(ci, q + Vector2(0, 8), str(ri), 23, Color("ffe9b8"), "zahl", 0, 6)
	# Vorschau
	if wer is String and verlust > 0: Stil.zeile(ci, Vector2(r.end.x + 8, r.position.y + 14), "−%d" % verlust, 23, Stil.ROT if verlust < w.leben else Color(1, 0.3, 0.2).lerp(Color.WHITE, 0.5 + 0.5 * sin(_zeit * 9.0)), "zahl", -1, 6)
	if v.get("tot", false): Stil.zeile(ci, f.mitte() + Vector2(0, 16), "fällt", 40, Color("fff2d6"), "titel", 0, 8)
	elif not wer is String and verlust > 0: Stil.zeile(ci, f.mitte() + Vector2(0, 14), "−%d" % verlust, 42, Color("fff2d6"), "zahl", 0, 8)
	# Zustaende
	var z := Deutung.zustaende(w).filter(func(q: Array) -> bool: return q[0] != "fest"); var je := minf(38.0, maxf(breit + 60.0, 110.0) / maxf(z.size(), 1.0)); var zx := p.x - (z.size() - 1) * je * 0.5
	for q: Array in z: Stil.symbol(ci, q[2], Vector2(zx, 600), minf(27.0, je + 1.0)); Stil.zeile(ci, Vector2(zx + je * 0.26, 612), q[1], 17, Color.WHITE, "zahl", 0, 5); zx += je
func _absicht(ci: CanvasItem, i: int, f: Figur) -> void:
	if i >= b.absichten.size(): return
	var a: Dictionary = b.absichten[i]; var t := []; var w := 0.0; var id: String = b.gegner[i].id; var arm: bool = b.h.arm == i or (modus == ARM and ziel == i)
	if blind():
		if not a.hiebe.is_empty() or not a.sonst.is_empty(): Stil.zeile(ci, f.kopf() + Vector2(0, -10 + sin(_zeit * 2.2 + i) * 3.0), "?", 40, Color("b9a0d8"), "titel", 0, 8)
		return
	for q: Array in a.hiebe: var s := str(q[0]) + ("×%d" % q[1] if q[1] > 1 else ""); var gr := 38.0 + clampf(q[0], 0.0, 28.0) * 0.4; t.append([Deutung.hiebbild(id, q[2], q[0]), s, gr]); w += gr + Stil.breite(s, 30, "zahl") + 13.0
	for q: String in a.sonst: t.append(["zeichen/" + Deutung.ABSICHT[q][0], "", 34.0]); w += 38.0
	if a.hiebe.is_empty() and a.has("dann"): t.push_front(["", "leer", 0.0]); w += 64.0
	if t.is_empty(): return
	if arm: t.push_front(["ding/faust", "", 40.0]); w += 44.0
	var p := f.kopf() + Vector2(0, -22 + sin(_zeit * 2.2 + i) * 3.0); p.y = maxf(p.y, ob + 84.0); p.x = clampf(p.x, li + w * 0.5 + 8, re - w * 0.5 - 8); ci.draw_texture_rect(Effekt.weich(), Rect2(p.x - w * 0.7, p.y - 38, w * 1.4, 76), false, Color(0.02, 0.04, 0.06, 0.75)); var x := p.x - w * 0.5
	for q: Array in t:
		if q[0] == "ding/faust": ci.draw_texture_rect(Effekt.weich(), Rect2(x - 14, p.y - 34, 68, 68), false, Color(1.0, 0.55, 0.2, 0.7 + 0.2 * sin(_zeit * 5.0)))
		if q[0] != "": Stil.symbol(ci, q[0], Vector2(x + q[2] * 0.5, p.y), q[2]); x += q[2] + 6.0
		if q[1] != "": Stil.zeile(ci, Vector2(x, p.y + 11), q[1], 30, Color("ffe3c4"), "zahl", -1, 7); x += Stil.breite(q[1], 30, "zahl") + 7.0
		else: x += 3.0
	# Das Karussell zeigt, welche Pferde als Naechste vorn stehen
	x = p.x + w * 0.5 + 10.0
	for q: Array in a.get("dann", []):
		if x > re - 14.0: break
		Stil.zeile(ci, Vector2(x, p.y + 6), "›", 20, Stil.MATT, "fett", -1, 5); x += 9.0
		if q[0] == "": Stil.zeile(ci, Vector2(x, p.y + 6), "leer", 18, Stil.MATT, "fett", -1, 5); x += 38.0; continue
		Stil.symbol(ci, q[0], Vector2(x + 14, p.y), 29, Color(1, 1, 1, 0.88)); x += 31.0; Stil.zeile(ci, Vector2(x, p.y + 7), q[1], 20, Color("e0c8ac"), "zahl", -1, 5); x += Stil.breite(q[1], 20, "zahl") + 6.0

# =============================== Pult: Leiste, Lampe, Stapel, Knopf ===============================
func _verlauf(ci: CanvasItem, r: Rect2, oben: Color, unten: Color) -> void: ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([oben, oben, unten, unten]))
func _male_schleier(ci: CanvasItem) -> void:
	_verlauf(ci, Rect2(li, 610, re - li, 90), Color(0.02, 0.04, 0.06, 0), Color(0.02, 0.04, 0.06, 0.72)); _verlauf(ci, Rect2(li, 700, re - li, 110), Color(0.02, 0.04, 0.06, 0.72), Color(0.015, 0.03, 0.05, 0.95))
	_verlauf(ci, Rect2(li, ob - 2, re - li, 74), Color(0.015, 0.03, 0.05, 0.9), Color(0.02, 0.04, 0.06, 0))
	if _hell <= 0.0: ci.draw_rect(Rect2(li, ob, re - li, 800 - ob), Color(0.0, 0.01, 0.02, 0.55 * clampf(9.0 - _titel_zeit, 0.0, 1.0)))
func _schicht_feld(i: int) -> Rect2: return Rect2(li + 12, ob + 90 + i * 50, 44, 44)
## Guertel und Relikte teilen sich die Kopfleiste. Wird es viel, ruecken sie zusammen
func _plaetze() -> int: return maxi(info.plaetze, b.traenke.size())
func _gurt_feld(i: int) -> Rect2: return Rect2(li + 444 + i * 33, ob + 6, 33, 36)
func _relikt_feld(i: int) -> Rect2: var x := li + 456.0 + _plaetze() * 33.0; var je := minf(42.0, (re - 150.0 - x) / maxf(_relikte().size(), 1.0)); return Rect2(x + i * je, ob + 5, je - 1.0, 38)
func _menuefeld() -> Rect2: return Rect2(re - 60, ob + 6, 52, 38)
func _knopffeld() -> Rect2: return Rect2(re - 214, KNOPF.position.y, KNOPF.size.x, KNOPF.size.y)
func _armort() -> Vector2: return Vector2(li + 188, 664)
## Knopf des Felsarms: die Faust, darunter fuenf Steine, die sich fuellen
func _male_armknopf(ci: CanvasItem) -> void:
	if jost != null: jost.male_knopf(ci); return
	if hedwig != null: hedwig.male_knopf(ci); return
	if pirmin != null: pirmin.male_knopf(ci); return
	var p := _armort(); var stein: int = b.h.stein; var voll := stein >= Ader.STEIN_MAX; var bereit: bool = b.h.arm_weg == 0 and not voll and _hell > 0.0; var oben: bool = b.h.arm >= 0 or modus == ARM; var hier := schau == ["arm"]
	ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(76, 70), Vector2(152, 146)), false, Color(0.02, 0.03, 0.05, 0.85))
	if bereit: ci.draw_texture_rect(Effekt.weich(), Rect2(p - Vector2(64, 58), Vector2(128, 116)), false, Color(1.0, 0.55, 0.2, (0.75 if oben else 0.5 if hier else 0.26) + 0.08 * sin(_zeit * (6.0 if oben else 2.2))))
	Stil.symbol(ci, "ding/faust", p + Vector2(0, -8 if oben else -2), 100.0 if hier or oben else 92.0, Color.WHITE if bereit or oben else Color(0.42, 0.47, 0.52, 0.9))
	for i in Ader.STEIN_MAX: var q := p + Vector2((i - 2) * 14.0, 36.0 - absf(i - 2) * 1.5); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(6, 6), Vector2(12, 12)), 3.5), Color(0.03, 0.05, 0.07, 0.95)); ci.draw_colored_polygon(Stil.achteck(Rect2(q - Vector2(4.4, 4.4), Vector2(8.8, 8.8)), 2.6), (Color("ff8a3a") if voll else Color("6fb0b6")) if i < stein else Color(0.16, 0.2, 0.23))
	if oben: Stil.zeile(ci, p + Vector2(0, -50), "fängt", 17, Color("ffd98a"), "fett", 0, 5)
	elif bereit: _zeichen(ci, p + Vector2(42, -34), "arm")
func _male_pult(ci: CanvasItem) -> void:
	# Kopfleiste
	var y := ob + 32.0; Stil.zeile(ci, Vector2(li + 18, y + 1), Helden.D[k.held].name, Stil.passend(Helden.D[k.held].name, 28, 90.0, "titel"), Stil.BEIN, "titel", -1, 5); Stil.symbol(ci, "zeichen/heilen", Vector2(li + 122, y - 8), 25); Stil.zeile(ci, Vector2(li + 138, y), "%d/%d" % [b.h.leben, b.h.max], 21, Color("ff9a86"), "zahl", -1, 5)
	var weg: int = _vor.get("droht", droht)   # auch hier, weil eine grosse Karte den Balken am Boden verdecken kann
	if weg > 0 and not beschaeftigt and _hell > 0.0: Stil.zeile(ci, Vector2(li + 138, y + 24), "tödlich!" if weg >= b.h.leben else Sprache.f("%d droht", -weg), 17, Color("ff7a5c"), "fett", -1, 5)
	Stil.symbol(ci, "ding/lohn", Vector2(li + 226, y - 8), 28); Stil.zeile(ci, Vector2(li + 243, y), str(maxi(info.lohn + int(b.h.beute) - _gestohlen(), 0)), 21, Color("ffd98a"), "zahl", -1, 5); Stil.zeile(ci, Vector2(li + 296, y), Sprache.f("Sohle %d · %s", [info.sohle, info.ort if info.has("ort") else Sprache.f("Etage %d", info.etage)]), 18, Stil.MATT, "fett", -1, 4)
	for i in _plaetze():
		var f := _gurt_feld(i); var c := f.get_center(); var an: bool = (modus in [GURT, WURF] and gurt == i) or (schau.size() > 1 and schau[0] == "trank" and schau[1] == i)
		if i >= b.traenke.size(): Stil.symbol(ci, "trank/leer", c, 26, Color(0.8, 0.8, 0.85, 0.4)); continue
		if an: ci.draw_texture_rect(Effekt.weich(), f.grow(18), false, Color(Stil.GOLD, 0.75))
		Stil.symbol(ci, "trank/" + b.traenke[i], c, 46.0 if an else 36.0)
	if not b.traenke.is_empty() and not beschaeftigt and modus in [WAHL, SCHAU]: _zeichen(ci, Vector2(_gurt_feld(0).position.x + 4, ob + 52), "trank")
	var re_l := _relikte()
	for i in re_l.size():
		var f := _relikt_feld(i); var an: bool = schau.size() > 1 and schau[0] == "relikt" and schau[1] == i; if an: ci.draw_texture_rect(Effekt.weich(), f.grow(16), false, Color(Stil.GOLD, 0.7))
		var c := f.get_center(); var pu: float = _puls.get(re_l[i], 0.0); var zz: Array = b.zaehler.get(re_l[i], []); var bereit: bool = not zz.is_empty() and zz[1] - zz[0] == 1
		if pu > 0.0 or bereit: var gl := 34.0 + pu * 30.0; ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(gl, gl), Vector2(gl, gl) * 2.0), false, Color(1.0, 0.78, 0.3, maxf(pu, (0.45 + 0.25 * sin(_zeit * 5.0)) if bereit else 0.0)))
		Stil.symbol(ci, "relikt/" + re_l[i], c, (42.0 if an else 36.0) * (1.0 + 0.5 * pu))
		if not zz.is_empty(): var zs := "%d/%d" % zz; var zb := Stil.breite(zs, 13, "zahl") + 8.0; ci.draw_colored_polygon(Stil.achteck(Rect2(c.x - zb * 0.5, c.y + 10, zb, 15), 4), Color(0.03, 0.05, 0.07, 0.92)); Stil.zeile(ci, c + Vector2(0, 22), zs, 13, Color("ffd98a") if bereit else Stil.BEIN, "zahl", 0)
	for i in re_l.size():
		var pu: float = _puls.get(re_l[i], 0.0); if pu > 0.25: Stil.zeile(ci, Vector2(clampf(_relikt_feld(i).get_center().x, li + 60, re - 90), ob + 62), Schirm.relikttext(re_l[i], null, k.held)[0], 17, Color(1.0, 0.88, 0.55, minf(pu * 2.0, 1.0)), "titel", 0, 6)
	var bg := _berg()
	for i in bg.size():
		var f := _berg_feld(i); var an: bool = schau.size() > 1 and schau[0] == "verwerfung" and schau[1] == i; ci.draw_circle(f.get_center(), 16.0, Color(0.10, 0.03, 0.04, 0.8), true, -1.0, true); ci.draw_arc(f.get_center(), 16.0, 0, TAU, 24, Color("ff8a6a") if an else Color(0.6, 0.3, 0.25, 0.7), 1.5, true); Stil.symbol(ci, Deutung.VERWERFUNG[bg[i][0]], f.get_center(), 28.0 if an else 23.0); if bg[i][1] > 1: Stil.zeile(ci, f.get_center() + Vector2(-13, 13), "×%d" % bg[i][1], 14, Color.WHITE, "zahl", 0, 4)
	if Eingabe.maus: var f := _menuefeld(); ci.draw_colored_polygon(Stil.achteck(f, 6), Color(0.2, 0.33, 0.38, 0.98) if f.has_point(Eingabe.maus_in(self)) else Color(0.10, 0.17, 0.21, 0.95)); for i in 3: ci.draw_rect(Rect2(f.get_center().x - 10, f.get_center().y - 8 + i * 6.5, 20, 3), Stil.BEIN)
	Stil.zeile(ci, Vector2(re - (70 if Eingabe.maus else 16), y), Sprache.f("Zug %d", maxi(b.zug, 1)), 18, Stil.MATT, "fett", 1, 4)
	# Schichten links
	var n := 0
	for id: String in b.schichten:
		var f := _schicht_feld(n); var c := f.get_center(); var t := Stil.bild("karte/" + id); var g := t.get_size(); var an: bool = schau.size() > 1 and schau[0] == "schicht" and schau[1] == n; var gr := 52.0 if an else 44.0; var kreis := PackedVector2Array(); var uv := PackedVector2Array()
		for i in 20: var v := Vector2.from_angle(TAU * i / 20.0); kreis.append(c + v * gr * 0.42 * (1.0 + 0.4 * _puls.get(id, 0.0))); uv.append(Vector2(0.5, 0.5) + v * Vector2(0.48 * g.y / g.x, 0.48))
		if _puls.has(id): ci.draw_texture_rect(Effekt.weich(), Rect2(c - Vector2(56, 56), Vector2(112, 112)), false, Color(1.0, 0.78, 0.3, _puls[id]))
		ci.draw_polygon(kreis, PackedColorArray([Color.WHITE]), uv, t); ci.draw_arc(c, gr * 0.44, 0, TAU, 28, Kartenbild.farbe({"id": id}), 3.5, true); Stil.zeile(ci, c + Vector2(15, 20), str(b.schichten[id]), 18, Color.WHITE, "zahl", 0, 6); n += 1
	if hedwig != null: hedwig.male_leine(ci); hedwig.male_soll(ci)
	else: _male_lampe(ci)
	if pirmin != null: pirmin.male_fluege(ci)
	_male_armknopf(ci)
	# Stapel
	_stapel(ci, hand.stapel, "ding/ziehstapel", b.zieh, "zieh"); _stapel(ci, hand.ablage, "ding/ablage", b.ablage, "ablage")
	if b.raus > 0: var ro := _raus_ort(); var hier := Eingabe.maus and Eingabe.maus_in(self).distance_to(ro) < 26; Stil.symbol(ci, "ding/ablage", ro, 52 if hier else 46, Color(0.72, 0.5, 0.86, 0.95)); ci.draw_circle(ro + Vector2(0, 4), 11, Color(0.03, 0.05, 0.07, 0.88)); Stil.zeile(ci, ro + Vector2(0, 10), str(b.raus), 17, Color("e0c0ff"), "zahl", 0); if hier: Stil.zeile(ci, ro - Vector2(0, 32), "Verbraucht", 16, Stil.BEIN, "text", 0, 5)
	# Zugende
	var r := _knopffeld(); var fertig_ := not hand.karten.any(func(c: Kartenbild) -> bool: return c.spielbar); var zu := beschaeftigt or k.ausgang != ""; var druck := _druck * 3.0
	if fertig_ and not zu: ci.draw_texture_rect(Effekt.weich(), r.grow_individual(50, 40, 50, 40), false, Color(1.0, 0.45, 0.2, 0.45 + 0.2 * sin(_zeit * 4.0)))
	Schirm.platte(ci, "ding/knopf_aus" if zu else "ding/knopf_an", Rect2(r.position + Vector2(0, druck), r.size), Color(0.75, 0.8, 0.85) if zu else Color.WHITE)
	Stil.zeile(ci, r.get_center() + Vector2(0, 8 + druck), "Zug beenden" if not zu else "Gegner" if modus != AUS and _weg.size() > 0 else "…", 25, Color("fff0dc") if not zu else Stil.MATT, "titel", 0, 6)
	if _druck > 0.0: ci.draw_rect(Rect2(r.position.x + 18, r.end.y - 15, (r.size.x - 36) * _druck, 4), Color("ffe08a"))
	if not zu: _zeichen(ci, Vector2(r.end.x - 4, r.position.y + 4), "ende")
	_hinweise(ci)
func _male_lampe(ci: CanvasItem) -> void:
	var l := Vector2(li + LAMPE.x, LAMPE.y); var an_ := clampf(float(b.h.licht) / maxf(b.h.lichtmax, 1.0), 0.0, 1.4); var fl := 0.92 + 0.08 * sin(_zeit * 9.0) * sin(_zeit * 4.1)
	ci.draw_texture_rect(Effekt.weich(), Rect2(l - Vector2(120, 110), Vector2(240, 240)), false, Color(0.02, 0.03, 0.05, 0.85))
	if b.h.licht > 0 and _hell > 0.0: ci.draw_texture_rect(Effekt.weich(), Rect2(l - Vector2(105, 95), Vector2(210, 210)), false, Color(1.0, 0.62, 0.22, (0.22 + 0.3 * an_) * fl + _lampe * 0.3))
	ci.draw_set_transform(l - Vector2(0, 62), sin(_zeit * 1.3) * 0.02 + sin(_zeit * 24.0) * 0.07 * _lampe); Stil.symbol(ci, "ding/lampe_an" if b.h.licht > 0 and _hell > 0.0 else "ding/lampe_aus", Vector2(0, 62), 128.0 + _lampe * 8.0); ci.draw_set_transform(Vector2.ZERO)
	Stil.zeile(ci, l + Vector2(0, 33), "%d/%d" % [b.h.licht, b.h.lichtmax], 38, Color("fff0c2") if b.h.licht > 0 else Color("a9b8c4"), "zahl", 0, 9)
func _raus_ort() -> Vector2: return Vector2(hand.ablage.x - 76.0, 764.0)
func _gestohlen() -> int:
	var s := 0; for g: Dictionary in b.gegner: if g.leben > 0: s += int(g.get("dieb", 0))
	return s
func _stapel(ci: CanvasItem, p: Vector2, bild: String, n: int, a: String) -> void:
	Stil.symbol(ci, bild, p, 84, Color.WHITE if n > 0 else Color(0.4, 0.45, 0.5, 0.8)); ci.draw_circle(p + Vector2(0, 6), 17, Color(0.03, 0.05, 0.07, 0.86)); Stil.zeile(ci, p + Vector2(0, 14), str(n), 23, Stil.BEIN, "zahl", 0); _zeichen(ci, p + Vector2(-32 if a == "zieh" else 32, -34), a)
## Beschriftung einer Taste, gibt die Breite zurueck
func _zeichen(ci: CanvasItem, c: Vector2, a: String) -> float:
	if Eingabe.maus: return 0.0
	var s := Eingabe.name_von(a); var w := maxf(Stil.breite(s, 15, "fett") + 12.0, 24.0); var rund := s.length() == 1 and Eingabe.pad
	if rund: ci.draw_circle(c, 12, {"A": Color("4f9a4a"), "B": Color("b8443a"), "X": Color("3a78b0"), "Y": Color("b8953a")}.get(s, Color("3a4650")))
	else: ci.draw_colored_polygon(Stil.achteck(Rect2(c.x - w * 0.5, c.y - 11, w, 22), 5), Color("3a4650"))
	Stil.zeile(ci, c + Vector2(0, 5), s, 15, Color.WHITE, "fett", 0); return w
func _hinweise(ci: CanvasItem) -> void:
	if beschaeftigt or modus in [AUS, AUSWAHL] or Eingabe.maus: return
	var flug_l: Array = ([["ja", "Nehmen"]] if pirmin == null or pirmin.stufe == 0 else [["ja", "Fliegen"]] + ([["behalten", Sprache.f("Alle (%d)", pirmin.anzahl_alle())]] if pirmin.anzahl_alle() > 1 else []) + [["zieh", ""], ["ablage", "Vogel"]]) + [["nein", "Zurück"]]
	var l: Array = [["ja", "Diese"], ["nein", "Doch nicht"]] if modus == WAHL and feuer else [["ja", "Verheizen‖Knopf"], ["nein", "Zurück"]] if modus == ZIEL and feuer else [["ja", "Aufnehmen"], ["behalten", "Behalten" if jost == null else "Schonen"]] if modus == WAHL else [["ja", "Spielen"], ["nein", "Zurück"]] if modus == ZIEL else [["ja", "Trinken" if gurt < b.traenke.size() and Traenke.D[b.traenke[gurt]].ziel != "einer" else "Zielen"], ["nein", "Zurück"]] if modus == GURT else [["ja", "Werfen"], ["nein", "Zurück"]] if modus == WURF else [["ja", "Fangen" if hedwig == null else "Er irrt sich" if armtat == "irrt" else "Spielen"], ["nein", "Zurück"]] if modus == ARM else flug_l if modus == FLUG else [["nein", "Zurück"]]; var x := re - 16.0; l.reverse()
	for q: Array in l: x -= Stil.breite(q[1], 16) ; Stil.zeile(ci, Vector2(x, ob + 62), q[1], 16, Stil.MATT, "text", -1, 4); var w := Schirm.tastenbreite(q[0]); x -= 7.0 + w * 0.5; _zeichen(ci, Vector2(x, ob + 57), q[0]); x -= w * 0.5 + 14.0

# =============================== Ganz oben: Zielbogen, Erklaerungen, Ansagen ===============================
func _male_oben(ci: CanvasItem) -> void:
	if info.lehre and not beschaeftigt and modus in [WAHL, ZIEL] and k.ausgang == "": _male_lehre(ci)
	if feuer and not beschaeftigt and modus in [WAHL, ZIEL] and _klage_zeit <= 0.0: Stil.zeile(ci, Vector2(640, 440), "Welche Karte geht ins Feuer?" if modus == WAHL else Sprache.f("%s wirkt zweimal und ist danach für immer weg", Blatt.name(hand.auf.karte)), 27, Color("ffb46a"), "titel", 0, 8)
	if modus == ZIEL and hand.auf != null and _einzeln(): _bogen_zum_ziel(ci, hand.auf.position - Vector2(0, Kartenbild.G.y * 0.5 * hand.auf_mass - 6), Kartenbild.farbe(hand.auf.karte))
	elif modus == WURF and gurt < b.traenke.size(): _bogen_zum_ziel(ci, _gurt_feld(gurt).get_center() + Vector2(0, 26), Stil.ADER[Traenke.D[b.traenke[gurt]].get("ader", "")])
	elif modus == ARM and hedwig != null: hedwig.male_ansage(ci)
	elif modus in [ARM, FLUG] and pirmin != null: pirmin.male_ansage(ci)
	elif modus == ARM: _bogen_zum_ziel(ci, _armort() - Vector2(0, 40), Color("ff9a3c"))
	if not beschaeftigt and modus in [WAHL, ZIEL, SCHAU] and k.ausgang == "": _male_befehl(ci)
	for q in _reden: if q.ab <= 0.0: _male_rede(ci, q)
	if modus in [GURT, WURF] and gurt < b.traenke.size() and not beschaeftigt: _tranktafel(ci, gurt)
	var c := hand.auf if modus == ZIEL else hand.gewaehlt() if modus == WAHL else null
	if c != null and not beschaeftigt and modus == WAHL and _schau_zeit > 0.15 and schau.is_empty(): _erklaere_karte(ci, c)
	elif not schau.is_empty() and not beschaeftigt: _erklaere_schau(ci)
	if _combo > 0.0 and modus != AUS and k.ausgang == "": var a := minf(_combo, 1.0); var gr := roundi(27.0 + 9.0 * _combo_puls); Stil.zeile(ci, Vector2(640, ob + 104 + gr * 0.3), _combo_text, gr, Color(1.0, 0.84, 0.42, a), "zahl", 0, 8)
	if _klage_zeit > 0.0: Stil.zeile(ci, Vector2(640, 440), _klage, 28, Color(Stil.ROT, minf(_klage_zeit * 3.0, 1.0)), "titel", 0, 8)
	if _titel_zeit > 0.0: var a := minf(minf(_titel_zeit * 3.0, 1.0), 1.0); var gross := modus == AUS or k.ausgang != ""; Stil.zeile(ci, Vector2(640, 250 if gross else 190), _titel, 84 if gross else 54, Color(Stil.GOLD if _hell > 0.0 else Color("b9c6d6"), a), "titel", 0, 12)
## Vom Finger des Steigers laeuft ein Faden Licht zu der Karte, die er meint
func _male_befehl(ci: CanvasItem) -> void:
	for c in hand.karten:
		var i: int = int(c.karte.get("befehl", 0)) - 1; var f := _fig(i); if f == null or c == hand.auf: continue
		var von := f.punkt(0.01, 0.225); var zu := c.position - Vector2(0, Kartenbild.G.y * 0.5 * c.masse * c.scale.y - 8.0); var h := Vector2(lerpf(von.x, zu.x, 0.55), minf(von.y, zu.y) - 40.0); var l := PackedVector2Array(); for t in 25: l.append(von.bezier_interpolate(von.lerp(h, 0.66), zu.lerp(h, 0.66), zu, t / 24.0))
		var a := 0.55 + 0.2 * sin(_zeit * 4.0); ci.draw_polyline(l, Color(1.0, 0.72, 0.25, a * 0.25), 9.0, true); ci.draw_polyline(l, Color(1.0, 0.88, 0.55, a), 2.2, true); var t := fposmod(_zeit * 0.8, 1.0); ci.draw_circle(l[int(t * 24.0)], 4.5, Color(1.0, 0.93, 0.7, 0.95 - 0.5 * t))
## Sprechblase: helles Papier, kleine Spitze zum Mund
func _male_rede(ci: CanvasItem, q: Dictionary) -> void:
	var a := minf(q.zeit * 4.0, 1.0); var w := Stil.breite(q.s, 23, "titel") + 30.0; var p: Vector2 = q.p; var r := Rect2(p.x + 16 if q.r else p.x - w - 16, p.y - 40, w, 38); r.position.x = clampf(r.position.x, li + 8, re - w - 8); r.position.y = maxf(r.position.y, ob + 70)
	var s := 1.0 if q.r else -1.0; var kante := Vector2(r.position.x + 14 if q.r else r.end.x - 14, r.end.y - 3); var spitze := PackedVector2Array([kante, kante + Vector2(16 * s, 0), Vector2(p.x + 4 * s, p.y + 10)])
	var dunkel := PackedVector2Array([kante - Vector2(4 * s, 0), kante + Vector2(21 * s, 0), Vector2(p.x + 2 * s, p.y + 15)]); ci.draw_colored_polygon(Stil.achteck(r.grow(3), 9), Color(0.05, 0.06, 0.08, 0.9 * a)); ci.draw_colored_polygon(dunkel, Color(0.05, 0.06, 0.08, 0.9 * a)); ci.draw_colored_polygon(Stil.achteck(r, 7), Color(0.95, 0.91, 0.82, a)); ci.draw_colored_polygon(spitze, Color(0.95, 0.91, 0.82, a)); Stil.zeile(ci, Vector2(r.get_center().x, r.position.y + 27), q.s, 23, Color(0.13, 0.10, 0.09, a), "titel", 0)
## Hinweise im allerersten Kampf: immer an derselben Stelle, mit einem Ring um das, wovon sie reden
func _lehre() -> Array:
	if hedwig != null: return hedwig.lehre()
	if pirmin != null: return pirmin.lehre()
	var ja := "Klick" if Eingabe.maus else Eingabe.name_von("ja"); var leer := not hand.karten.any(func(c: Kartenbild) -> bool: return c.spielbar); var lampe := Vector2(li + LAMPE.x, LAMPE.y); var knopf := _knopffeld().get_center(); var l := lebend(); var f := _fig(l[0]) if not l.is_empty() else null
	if leer: return [Sprache.t("Dein Licht ist verbraucht"), Sprache.t("Beende den Zug") + (Sprache.t(" mit dem Knopf unten rechts.") if Eingabe.maus else Sprache.f(": %s.", (Sprache.f("%s halten", Eingabe.name_von("ende")) if Eingabe.pad else Eingabe.name_von("ende")))) + Sprache.t(" Danach ist der Gegner dran, und deine Lampe füllt sich wieder."), knopf, 104.0]
	if b.zug <= 1 and _gelernt == 0:
		if modus == WAHL: return ["Deine Lampe", Sprache.f("Jede Karte kostet so viel Licht, wie kleine Lampen auf ihr brennen. Nimm eine Karte auf: %s.", ja), lampe, 84.0]
		return ["Karte spielen", Sprache.f("Der Pfeil zeigt das Ziel, und über dem Ziel steht schon, was die Karte anrichtet. Ausspielen: %s.", ja), f.mitte() if f and _einzeln() else held.mitte(), 130.0]
	if b.zug <= 1: return ["Was der Gegner vorhat", "Über jedem Gegner steht sein nächster Zug. Deckung fängt den Schaden ab, hält aber nur bis zu deinem nächsten Zug.", f.kopf() - Vector2(0, 22) if f else held.mitte(), 62.0]
	if jost != null: return _lehre_jost()
	if b.zug == 2: return ["Die Brusttasche", Sprache.f("Eine Karte darfst du am Zugende behalten, der Rest wandert in die Ablage. Auswählen: %s.", ("Rechtsklick" if Eingabe.maus else Eingabe.name_von("behalten"))), Vector2(640, 716), 0.0]
	if b.zug == 3 and b.h.arm_weg == 0 and b.h.arm < 0: return ["Der Felsarm", Sprache.f("Einmal je Kampf fängt er einen Hieb ab, egal wie schwer. Danach sitzt ein Stein mehr darin, für den ganzen Abstieg: Deine Angriffe werden härter, Heilung wirkt schwächer. %s.", ("Klick auf die Faust" if Eingabe.maus else Sprache.f("Heben: %s", Eingabe.name_von("arm")))), _armort(), 52.0]
	if b.zug in [3, 4]: return [Sprache.t("Sieh dich um"), (Sprache.t("Zeig auf Gegner, Relikte oder Marthe") if Eingabe.maus else Sprache.t("Drück nach oben und wähle Gegner, Relikte oder Marthe")) + Sprache.t(". Alles hier erklärt sich selbst, wenn du es ansiehst."), held.mitte(), 0.0]
	return []
func _lehre_jost() -> Array:
	if b.zug == 2: return ["Deine Hand bleibt liegen", "Was du nicht spielst, wird jeden Zug heißer und stärker. Drei Flammen sind weißglühend. Lässt du sie dann noch einmal liegen, verbrennt sie.", Vector2(640, 716), 0.0]
	if b.zug == 3: return ["Der Meiler", "Karten, die du einlegst, kommen nach zwei Zügen weißglühend und umsonst zurück. Dafür brauchst du Karten wie Einschichten.", jost.ort(1) - Vector2(0, 30), 74.0]
	if b.zug == 4 and b.h.feuer_weg == 0: return ["Ins Feuer", Sprache.f("Einmal je Kampf verheizt er eine Karte: Sie wirkt sofort zweimal und ist danach für den ganzen Abstieg weg. Gut gegen Karten, die du nicht mehr brauchst. %s.", ("Klick auf den Haken" if Eingabe.maus else Sprache.f("Haken nehmen: %s", Eingabe.name_von("arm")))), _armort(), 52.0]
	if b.zug in [4, 5]: return [Sprache.t("Sieh dich um"), (Sprache.t("Zeig auf Gegner, Relikte oder Jost") if Eingabe.maus else Sprache.t("Drück nach oben und wähle Gegner, Relikte oder Jost")) + Sprache.t(". Alles hier erklärt sich selbst, wenn du es ansiehst."), held.mitte(), 0.0]
	return []
func _male_lehre(ci: CanvasItem) -> void:
	var q := _lehre(); if q.is_empty(): return
	if q[3] > 0.0: ci.draw_arc(q[2], q[3] + 4.0 * sin(_zeit * 4.0), 0, TAU, 56, Color(Stil.GOLD, 0.55 + 0.3 * sin(_zeit * 4.0)), 4.0, true)
	var r := Rect2(li + 78, ob + 74, 372, 0); r.size.y = 50.0 + Stil.satzhoehe(q[1], 19, r.size.x - 32); Stil.tafel(ci, r, Stil.GOLD, Color(0.055, 0.085, 0.11, 0.97)); Stil.symbol(ci, "ding/lampe_an", r.position + Vector2(6, 14), 40); Stil.zeile(ci, r.position + Vector2(30, 28), q[0], 24, Stil.GOLD, "titel"); Stil.satz(ci, Rect2(r.position + Vector2(16, 38), Vector2(r.size.x - 32, 0)), q[1], 19)
func _tranktafel(ci: CanvasItem, i: int) -> void:
	var id: String = b.traenke[i]; var d: Dictionary = Traenke.D[id]; var tipp: String = "" if not k.kann_trinken(i) else "Klick auf einen Gegner." if Eingabe.maus and modus == WURF else "Noch ein Klick, und du trinkst ihn." if Eingabe.maus and modus == GURT and d.ziel != "einer" else "Noch ein Klick, dann wähl das Ziel." if Eingabe.maus and modus == GURT else ""
	tafeln(ci, Vector2(clampf(_gurt_feld(i).position.x - 20, li + 8, re - 290), ob + (52 if Eingabe.maus else 70)), 280, [[d.name, Traenke.text(id, info.sohle, int(k.m("trank_mehr"))), Stil.GOLD, "trank/" + id]] + ([["", tipp, Stil.MATT, ""]] if tipp != "" else []))
func _bogen_zum_ziel(ci: CanvasItem, von: Vector2, f: Color) -> void:
	var g := _fig(ziel); var zu := g.mitte() if g else Eingabe.maus_in(self); if Eingabe.maus and _gegner_unter(Eingabe.maus_in(self)) < 0: zu = Eingabe.maus_in(self)
	var h := Vector2(lerpf(von.x, zu.x, 0.25), minf(von.y, zu.y) - 90.0); const N := 15
	for i in N:
		var t := fposmod(float(i) / N + _zeit * 0.35 / 1.6, 1.0); var p := von.bezier_interpolate(von.lerp(h, 0.66), zu.lerp(h, 0.66), zu, t); var q := von.bezier_interpolate(von.lerp(h, 0.66), zu.lerp(h, 0.66), zu, t + 0.01); var w := (q - p).angle(); var s := (9.0 + 12.0 * t) * smoothstep(0.0, 0.12, t) * smoothstep(1.0, 0.93, t)
		if s > 0.6: ci.draw_set_transform(p, w, Vector2(s, s)); ci.draw_colored_polygon(PackedVector2Array([Vector2(1.25, 0), Vector2(-0.7, 0.95), Vector2(-0.2, 0), Vector2(-0.7, -0.95)]), Color(0.04, 0.05, 0.07, 0.75)); ci.draw_colored_polygon(PackedVector2Array([Vector2(1.0, 0), Vector2(-0.5, 0.68), Vector2(-0.12, 0), Vector2(-0.5, -0.68)]), f.lightened(0.25 * t))
	ci.draw_set_transform(Vector2.ZERO); if g: _winkel(ci, g.flaeche().grow(4.0 + 3.0 * sin(_zeit * 6.0)), f)
## Vier Klammern um das Ziel
func _winkel(ci: CanvasItem, r: Rect2, f: Color) -> void:
	r = r.intersection(Rect2(li + 4, ob + 60, re - li - 8, 640)); var l := 26.0
	for q: Array in [[r.position, 1, 1], [Vector2(r.end.x, r.position.y), -1, 1], [r.end, -1, -1], [Vector2(r.position.x, r.end.y), 1, -1]]: ci.draw_polyline(PackedVector2Array([q[0] + Vector2(l * q[1], 0), q[0], q[0] + Vector2(0, l * q[2])]), Color(f, 0.95), 4.0, true)
const ARTNAME := {"angriff": "Angriff", "handgriff": "Handgriff", "schicht": "Schicht", "staub": "Hindernis", "fluch": "Fluch"}
const RANGNAME := {"g": "Grundkarte", "h": "häufig", "s": "selten", "k": "kostbar", "l": "legendär", "-": "", "f": ""}
func _erklaere_karte(ci: CanvasItem, c: Kartenbild) -> void:
	var d := Blatt.daten(c.karte.id); var l := []; var ad := Sprache.reihe((d.ader as Array).map(func(x: String) -> String: return Stil.ADERNAME[x])); var kopf: Array = [ARTNAME[d.art]] + ([ad] if ad != "" else []) + ([RANGNAME[d.rang]] if RANGNAME[d.rang] != "" else []); if Erklaerung.an: l.append(["", Sprache.reihe(kopf, " · "), Stil.MATT, Kartenbild.ART[d.art][0] if Kartenbild.ART.has(d.art) else ""]); l.append_array(Erklaerung.begriffe(c.karte))
	if c.karte.has("befehl"): var i := int(c.karte.befehl) - 1; if i < b.gegner.size() and b.gegner[i].leben > 0: l.append(["Die da", "Der Steiger meint diese Karte. Spielst du sie, schlägt er einmal zu. Spielst du sie nicht, dreimal.", Color("ffd25a"), "zeichen/stock"])
	if c.karte.has("stempel"): var i := int(c.karte.stempel) - 1; if i < b.gegner.size() and b.gegner[i].leben > 0: l.append(["Ungültig", Sprache.f("Spielst du sie trotzdem, verlierst du %d Leben. Im nächsten Zug ist sie wieder gültig.", k.stempelwert(i)), Color("ff8a78"), "zeichen/stempelt"])
	if jost != null and Glut.stufe(c.karte) > 0 and (Erklaerung.an or Jostbild.brennt_gleich(c.karte)): var s := Glut.stufe(c.karte); l.push_front([Sprache.gross(Sprache.t(Glut.STUFENNAME[s])), Sprache.f("+%d %% auf den Hauptwert.", roundi(Blatt.GLUT_JE * s * 100.0)) + (Sprache.t(" Verbrennt am Zugende, wenn du sie liegen lässt.") if Jostbild.brennt_gleich(c.karte) else Sprache.t(" Liegt sie weiter, wird sie heißer.") if s < Glut.WEISS else ""), Jostbild.GLUTFARBE[s], "zeichen/glut"])
	if c.landet: l.push_front(["Geht genau auf", "Mit dieser Karte wäre das Soll voll. Sie wirkt zweimal.", Color("ffe08a"), "zeichen/mass"])
	if c.behalten and Erklaerung.an: l.append([Stil.STICHWORT.behalten[0], Stil.wort("behalten")[1] if jost == null else "Diese Karte wird am Zugende nicht heißer.", Color("e0a878"), "ding/tasche"])
	var hb := Kartenbild.G.x * 0.5 * c.ziel_mass + 14.0; var x := c.ziel_ort.x + hb if c.ziel_ort.x < 660.0 else c.ziel_ort.x - hb - 236.0; tafeln(ci, Vector2(x, 0), 236.0, l, 792.0)
func _erklaere_schau(ci: CanvasItem) -> void:
	var l := []; var p := Vector2.ZERO
	match schau[0]:
		"gegner":
			var i: int = schau[1]; var f := _fig(i); if f == null or not i in lebend(): return
			var g: Dictionary = b.gegner[i]; l.append([Gegner.D[g.id].name, Sprache.f("%d von %d Leben", [g.leben, g.max]), Stil.GOLD, ""])
			if i < b.absichten.size():
				if blind(): l.append(["Hat etwas vor", "Dein Blindes Herz lässt dich nicht sehen, was.", Color("b9a0d8"), "relikt/herz_blind"] if k.m("blind", false) else ["Hat etwas vor", "Aber bei dem Rauch sieht man nichts.", Jostbild.QUALM, "zeichen/rauch"])
				else:
					for q: Array in b.absichten[i].hiebe: l.append([Sprache.f("%d Schaden", q[0]) if q[1] == 1 else Sprache.f("%d-mal %d Schaden", [q[1], q[0]]), Deutung.ABSICHT[q[2]][1] + ".", Color("ff9a86"), Deutung.hiebbild(g.id, q[2], q[0])])
					if b.absichten[i].has("dann") and b.absichten[i].hiebe.is_empty() and b.absichten[i].sonst.is_empty(): l.append(["Leer", "Auf diesem Platz sitzt niemand. Es tut nichts.", Stil.BEIN, "zeichen/pferd"])
					for q: Array in Gegner.zug(g).tun if g.absicht != "" and g.starr == 0 else []: if Deutung.ROH.has(q[0]): var ro: Array = Deutung.ROH[q[0]]; l.append([ro[1], Sprache.fuelle(ro[2], {"h": k.hieb(g, q[2]) if q[0] == "anprobe" else 0}), Color("9fd4e6"), "zeichen/" + ro[0]])
					for q: String in b.absichten[i].sonst: l.append(["", Deutung.ABSICHT[q][1] + ".", Stil.BEIN, "zeichen/" + Deutung.ABSICHT[q][0]])
			if g.risse > 0: l.append([Sprache.f("%d Risse", g.risse), Sprache.f("+%d Schaden für jeden deiner Treffer.", (g.risse / int(k.m("risse_je", Ader.RISSE_JE)))), Stil.ADER.risse, "zeichen/risse"])
			if _brennt != "": l.append([Sprache.t("Brennt"), Sprache.t(Kampf.BRENNT[_brennt]) + Sprache.t(". Dafür gibt es mehr Beute."), Color("d79aff"), "zeichen/brennend"])
			if g.wut: l.append(["Wut", "Unter der Hälfte des Lebens schlägt er anders zu.", Color("ff7a5c"), "zeichen/wucht"])
			_zustand_tafeln(l, g); var tod := Deutung.tod(g, k); if not tod.is_empty(): l.append(tod)
			p = Vector2(f.boden().x - f.breit * 0.5 - 250.0, 0)
		"meiler": tafeln(ci, Vector2(clampf(jost.ort(schau[1]).x - 120.0, li + 8, re - 250), 0), 242.0, [jost.meilertafel(schau[1])], 448.0); return
		"offen": tafeln(ci, Vector2(clampf(hedwig.ort(schau[1]).x - 40.0, li + 8, re - 250), ob + 168), 242.0, [hedwig.offentafel(schau[1])]); return
		"soll": tafeln(ci, Vector2(li + 170, 0), 262.0, [hedwig.solltafel()], 660.0); return
		"vogel": var o := pirmin.vogelort(schau[1]); tafeln(ci, Vector2(clampf(o.x + 44.0, li + 8, re - 258), clampf(o.y - 60.0, ob + 60, 560)), 250.0, [pirmin.vogeltafel(schau[1])]); return
		"fluege": tafeln(ci, Vector2(li + 290, 0), 250.0, [pirmin.fluegtafel()], 700.0); return
		"kaefig": tafeln(ci, Vector2(pirmin.kaefig().x + 74.0, 0), 250.0, pirmin.kaefigtafeln(), 640.0); return
		"held": l.append([Helden.D[k.held].voll, Sprache.f("%d von %d Leben", [b.h.leben, b.h.max]), Stil.GOLD, ""]); _held_tafeln(l); p = Vector2(HELD.x + 170, 0)
		"arm": tafeln(ci, Vector2(li + 240, 0), 262.0, [_armtafel()], 700.0); return
		"schicht": var id: String = b.schichten.keys()[schau[1]]; l.append([Blatt.daten(id).name, Sprache.fuelle(Blatt.D[id].text, {"n": b.schichten[id]}), Kartenbild.farbe({"id": id}), ""]); tafeln(ci, Vector2(li + 66, _schicht_feld(schau[1]).position.y), 250, l); return
		"trank":
			if schau[1] < b.traenke.size(): _tranktafel(ci, schau[1])
			return
		"verwerfung":
			if schau[1] < _berg().size(): var v: Array = _berg()[schau[1]]; var d := Tiefe.verwerfung(v[0]); tafeln(ci, Vector2(re - 306, _berg_feld(schau[1]).position.y), 250, [[Sprache.t(d.name) + (" ×%d" % v[1] if v[1] > 1 else ""), d.text, Color("ff9a86"), ""]])
			return
		"relikt":
			if schau[1] >= _relikte().size(): return
			var id: String = _relikte()[schau[1]]; var d: Dictionary = Relikte.SCHLUSSSTEINE[id.trim_prefix("ss_")] if id.begins_with("ss_") else Relikte.mit(id, info.patina.get(id, [0, -1]), k.held); l.append([d.name, d.text, Stil.GOLD, ""]); if b.zaehler.has(id): l.append(["", Sprache.f("Steht bei %d von %d.", b.zaehler[id]), Stil.MATT, ""])
			tafeln(ci, Vector2(clampf(_relikt_feld(schau[1]).position.x, li + 8, re - 270), ob + 52), 260, l); return
	tafeln(ci, Vector2(clampf(p.x, li + 8, re - 250), ob + 96), 242.0, l)
func _armtafel() -> Array:
	if jost != null: return jost.knopftafel()
	if hedwig != null: return hedwig.knopftafel()
	if pirmin != null: return pirmin.knopftafel()
	var s: int = b.h.stein; var wie := "Voll. Er fängt nichts mehr." if s >= Ader.STEIN_MAX else "Er hat in diesem Kampf schon etwas gefangen." if b.h.arm_weg > 0 else "Er ist oben und fängt den nächsten Hieb. Noch einmal, und er geht wieder herunter." if b.h.arm >= 0 else "Einmal je Kampf fängt er den nächsten Hieb eines Gegners ab, egal wie schwer. Schlägt der mehrmals zu, nur den ersten. Danach sitzt ein Stein mehr darin."
	return ["Der Felsarm", wie + Sprache.f(" Stein: %d von %d.", [s, Ader.STEIN_MAX]) + (Sprache.f(" Angriffe +%d Schaden, Heilung −%d %%.", [s, s * Ader.STEIN_HEIL]) if s > 0 else ""), Color("ffb46a"), "ding/faust"]
func _held_tafeln(l: Array) -> void:
	l.append(_armtafel())
	if droht > 0: l.append([Sprache.f("Es drohen %d", droht), "So viel Leben kostet dich der nächste Gegnerzug, wenn du jetzt aufhörst.", Color("ff9a86"), "zeichen/hieb"])
	if b.h.rauch > 0 and jost != null: l.append(jost.rauchtafel())
	if hedwig != null: l.append(hedwig.solltafel())
	if b.h.deckung > 0: l.append([Sprache.f("%d Deckung", b.h.deckung), Stil.STICHWORT.deckung[1], Stil.BLAU, "zeichen/panzer"])
	if not b.stuetzen.is_empty(): l.append([Sprache.f("%d Stützen", b.stuetzen.size()), Stil.STICHWORT.stuetze[1], Stil.ADER.stuetzen, "ding/stuetze_1"])
	_zustand_tafeln(l, b.h)
func _zustand_tafeln(l: Array, w: Dictionary) -> void:
	for q: Array in Deutung.zustaende(w): if not q[0] in ["stein", "rauch", "abweichung"]: l.append(Deutung.tafel(q, w, k))
## Untereinander gestellte Tafeln aus [Titel, Text, Farbe, Bild]. bis > 0: Unterkante liegt dort
static func tafeln(ci: CanvasItem, p: Vector2, w: float, l: Array, bis := 0.0) -> void:
	var hs := []; var summe := 0.0
	for q: Array in l: var ein := 34.0 if q[3] != "" else 0.0; var h := 14.0 + (21.0 if q[0] != "" else 0.0) + Stil.satzhoehe(q[1], 16, w - 22.0 - ein); hs.append(h); summe += h + 5.0
	var y := p.y if bis == 0.0 else bis - summe
	for i in l.size():
		var q: Array = l[i]; var r := Rect2(p.x, y, w, hs[i]); var ein := 34.0 if q[3] != "" else 0.0; Stil.tafel(ci, r, Color(q[2], 0.55)); if ein > 0.0: Stil.symbol(ci, q[3], r.position + Vector2(24, minf(r.size.y * 0.5, 28)), 30)
		var ty := y + 6.0; if q[0] != "": Stil.zeile(ci, Vector2(p.x + 11 + ein, ty + 15), q[0], 19, q[2], "titel"); ty += 21.0
		Stil.satz(ci, Rect2(p.x + 11 + ein, ty, w - 22 - ein, 0), q[1], 16, Stil.BEIN if q[0] != "" else q[2]); y += hs[i] + 5.0
