extends Node
## Geraeusche und Musik. Alles stammt aus tools/klang/*.py. Mehrere Fassungen eines Geraeuschs heissen name, name_2, name_3.
const LAUTE := ["auftritt_foerdermaschine", "auftritt_alter_mann", "auftritt_mundloch", "auftritt_turmuhr", "auftritt_buergermeister", "auftritt_letzte_bahn", "auftritt_krake", "auftritt_heimkehr", "auftritt_wal", "auftritt_sonne", "auftritt_himmelsschmied", "brocken", "waechterfall", "korb_ab", "korb_auf", "sohle", "verwerfung", "laden", "lager", "herzschlag", "schlussstein", "besen", "licht_aus", "funke", "balken", "rang", "kiste", "dreh1", "dreh2", "dreh3", "beben", "figur", "glut", "meiler", "aufbruch", "qualm", "insfeuer", "fang", "klopf", "tuer", "stempel", "klopfzeichen", "tick", "ja", "nein", "karte", "spiel", "seite", "schritte", "lohn", "schaerfen", "fund", "ader", "heilen", "hieb", "schwer", "block", "deckung", "riss", "bruch", "stuetze", "splitter", "staub", "verpufft", "licht", "zug", "schmerz", "gegner", "zauber", "tot", "sieg", "fall", "tief", "trinken", "eis", "feuer", "relikt_ping", "hitstop", "combo", "fluch", "vorausschau", "truhe", "toast", "brennend", "amboss"]
## Stueck -> Schicht, die taktgleich darueber liegt: schatten waechst mit der Sohle, brocken gilt im Kampf gegen Brocken, wut unter dem halben Leben eines Waechters
const STUECKE := {"kaue": "", "abstieg": "schatten", "unterhollern": "schatten", "meer": "schatten", "himmel": "schatten", "kampf": "brocken", "kampf_unterhollern": "brocken", "kampf_meer": "brocken", "kampf_himmel": "brocken"}
const SCHATTEN := [STILL, STILL, -16.0, -12.0, -9.0, -6.5, -4.5, -3.0, -2.0]      # Lautstaerke der Schicht je Sohle, ab der achten bleibt sie so
const ANDERS := {"treffer": "hieb"}
const STILL := -50.0
var jetzt := ""                       # Stueck, das gerade laeuft
var _fassungen := {}
var _zuletzt := {}
var _spieler: Array[AudioStreamPlayer] = []
var _naechster := 0
var _stueck := {}                     # Name -> {p: AudioStreamPlayer, sohle, brocken, schicht: dB, zug: Tempo durch Wut}, laeuft angehalten weiter, wenn es zurueckkommt
var _uhr := 0.0
var _dumpf := AudioEffectLowPassFilter.new()
var _hz := 20000.0
var _wut := false                     # Waechter in Wut: die Musik zieht leicht an
var _not := false                     # wenig Leben: sie klingt gedaempft und pulst wie ein Herz

func _enter_tree() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for n: String in ["Laute", "Musik"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	_dumpf.cutoff_hz = _hz; AudioServer.add_bus_effect(AudioServer.get_bus_index("Musik"), _dumpf); AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	for i in 14: var p := AudioStreamPlayer.new(); p.bus = "Laute"; add_child(p); _spieler.append(p)
static func _pfad(n: String, i := 1) -> String: return "res://klang/laute/%s%s.wav" % [n, "" if i == 1 else "_%d" % i]
func _hole(n: String) -> Array:
	if not _fassungen.has(n):
		var l := []; var i := 1
		while ResourceLoader.exists(_pfad(n, i)): l.append(load(_pfad(n, i))); i += 1
		if l.is_empty(): push_error("Geraeusch fehlt: " + n)
		_fassungen[n] = l
	return _fassungen[n]
## hoehe = Tonhoehe, dazu kommt immer eine kleine Schwankung. Dasselbe Geraeusch erklingt hoechstens alle 40 ms
func spiele(n: String, hoehe := 1.0, laut := 0.0) -> void:
	n = ANDERS.get(n, n); var l := _hole(n); var t := Time.get_ticks_msec(); if l.is_empty() or t - int(_zuletzt.get(n, -999)) < 40: return
	_zuletzt[n] = t; var p := _spieler[_naechster]; _naechster = (_naechster + 1) % _spieler.size(); p.stream = l.pick_random(); p.pitch_scale = hoehe * randf_range(0.96, 1.04); p.volume_db = laut; p.play()
## Spannung im Kampf. Ausserhalb steht beides auf false
func setze_spannung(wut: bool, wenig_leben: bool) -> void: _wut = wut; _not = wenig_leben
## Alle Stuecke mit ihrer Schicht, auch die der Waechter
static func stuecke() -> Dictionary:
	var o := STUECKE.duplicate(); for z: String in Zonen.LISTE: for g: Array in Zonen.gruppen(z, "waechter"): o["waechter_" + g[0]] = "wut"
	return o
static func _lied(n: String) -> AudioStreamWAV:
	var s := load("res://klang/musik/%s.wav" % n) as AudioStreamWAV; if s == null: push_error("Musik fehlt: " + n); return null
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = roundi(s.get_length() * s.mix_rate); return s
## sohle = 0 ausserhalb eines Abstiegs. Je tiefer, desto tiefer und mueder klingt alles
func musik(n: String, sohle := 0, brocken := false) -> void:
	if not _stueck.has(n):
		var g := _lied(n); if g == null: return
		var y := AudioStreamSynchronized.new(); var art: String = stuecke().get(n, ""); var dazu := _lied(n + "_" + art) if art != "" else null
		y.stream_count = 1 if dazu == null else 2; y.set_sync_stream(0, g); if dazu: y.set_sync_stream(1, dazu)
		var p := AudioStreamPlayer.new(); p.stream = y; p.bus = "Musik"; p.volume_db = STILL; add_child(p); _stueck[n] = {"p": p, "art": art if dazu else "", "schicht": STILL, "zug": 1.0}
	var q: Dictionary = _stueck[n]; q["sohle"] = sohle; q["brocken"] = brocken; if n == jetzt: return
	jetzt = n; if q.p.volume_db <= STILL: q.schicht = _schicht(q); _mische(q)
	q.p.stream_paused = false; if not q.p.playing: q.p.play()
## Wie laut die Schicht eines Stuecks gerade sein soll
func _schicht(q: Dictionary) -> float:
	match q.art:
		"schatten": return SCHATTEN[clampi(q.sohle, 0, SCHATTEN.size() - 1)]
		"brocken": return 0.0 if q.brocken else STILL
		"wut": return 0.0 if _wut else STILL
	return STILL
func _mische(q: Dictionary) -> void: if q.art != "": (q.p.stream as AudioStreamSynchronized).set_sync_stream_volume(1, q.schicht if q.schicht > STILL else -80.0)
## Tempo und Tonhoehe: je Sohle etwas tiefer, dazu ein leichtes Eiern wie bei einem Grammofon, dem die Feder ausgeht
static func leiern(sohle: int, t: float) -> float: var n := maxi(sohle - 1, 0); return (1.0 - minf(0.008 * n, 0.05)) * (1.0 + minf(0.001 * n, 0.006) * (sin(t * 2.7) + 0.5 * sin(t * 6.9 + 1.0)))
func _process(d: float) -> void:
	d = minf(d, 0.1); _uhr += d
	for n: String in _stueck:
		var q: Dictionary = _stueck[n]; var p: AudioStreamPlayer = q.p; if p.stream_paused: continue
		q.zug = move_toward(q.zug, 1.03 if _wut and n == jetzt else 1.0, d * 0.03); p.pitch_scale = q.zug * leiern(q.sohle, _uhr)
		if n == jetzt:
			p.volume_db = move_toward(maxf(p.volume_db, -24.0), 0.0, d * 18.0); var s := _schicht(q)
			if q.schicht != s: q.schicht = move_toward(maxf(q.schicht, -30.0), s, d * 24.0) if s > STILL else move_toward(q.schicht, STILL, d * 24.0); _mische(q)
		else:
			p.volume_db = move_toward(p.volume_db, STILL, d * (20.0 if p.volume_db > -20.0 else 60.0)); if p.volume_db <= STILL: p.stream_paused = true
	var herz := pow(maxf(sin(Time.get_ticks_msec() * 0.0068), 0.0), 6.0)
	var soll := 700.0 if get_tree().paused else 2200.0 + 5200.0 * herz if _not else 20000.0      # im Pausenmenue klingt alles wie hinter einer Wand
	if not is_equal_approx(_hz, soll): _hz = exp(move_toward(log(_hz), log(soll), d * 9.0)); _dumpf.cutoff_hz = _hz
func _exit_tree() -> void:
	for p: AudioStreamPlayer in _spieler + _stueck.values().map(func(q: Dictionary) -> AudioStreamPlayer: return q.p): p.stop(); p.stream = null
	_fassungen.clear()
func fehlt() -> Array:
	var o := []; for n: String in LAUTE: if not ResourceLoader.exists(_pfad(n)): o.append("klang/" + n)
	var l := stuecke(); for n: String in l: for m: String in [n] + ([n + "_" + l[n]] if l[n] != "" else []): if not ResourceLoader.exists("res://klang/musik/%s.wav" % m): o.append("musik/" + m)
	return o
func stelle(opt: Dictionary) -> void:
	for q: Array in [["Laute", opt.klang], ["Musik", opt.musik]]: var i := AudioServer.get_bus_index(q[0]); AudioServer.set_bus_mute(i, q[1] <= 0); AudioServer.set_bus_volume_db(i, linear_to_db(pow(maxf(q[1], 1.0) / 100.0, 1.6)))
