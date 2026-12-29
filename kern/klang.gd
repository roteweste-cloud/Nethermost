extends Node
## Geraeusche und Musik. Alles stammt aus tools/klang/*.py. Mehrere Fassungen eines Geraeuschs heissen name, name_2, name_3.
const LAUTE := ["funke", "balken", "rang", "kiste", "dreh1", "dreh2", "dreh3", "beben", "figur", "glut", "meiler", "aufbruch", "qualm", "insfeuer", "fang", "klopf", "tuer", "stempel", "klopfzeichen", "tick", "ja", "nein", "karte", "spiel", "seite", "schritte", "lohn", "schaerfen", "fund", "ader", "heilen", "hieb", "schwer", "block", "deckung", "riss", "bruch", "stuetze", "splitter", "staub", "verpufft", "licht", "zug", "schmerz", "gegner", "zauber", "tot", "sieg", "fall", "tief", "trinken", "eis", "feuer", "relikt_ping", "hitstop", "combo", "fluch", "vorausschau", "truhe", "toast", "brennend", "amboss"]
const STUECKE := ["kaue", "abstieg", "kampf", "waechter", "unterhollern", "kampf_unterhollern", "meer", "kampf_meer", "himmel", "kampf_himmel"]
const ANDERS := {"treffer": "hieb"}
const STILL := -50.0
var jetzt := ""                       # Stueck, das gerade laeuft
var _fassungen := {}
var _zuletzt := {}
var _spieler: Array[AudioStreamPlayer] = []
var _naechster := 0
var _stueck := {}                     # Name -> AudioStreamPlayer, laeuft angehalten weiter, wenn es zurueckkommt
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
func musik(n: String) -> void:
	if n == jetzt: return
	jetzt = n; if _stueck.has(n): _stueck[n].stream_paused = false; return
	var s := load("res://klang/musik/%s.wav" % n) as AudioStreamWAV; if s == null: push_error("Musik fehlt: " + n); return
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = roundi(s.get_length() * s.mix_rate); var p := AudioStreamPlayer.new(); p.stream = s; p.bus = "Musik"; p.volume_db = STILL; add_child(p); p.play(); _stueck[n] = p
func _process(d: float) -> void:
	d = minf(d, 0.1)
	for n: String in _stueck:
		var p: AudioStreamPlayer = _stueck[n]; if p.stream_paused: continue
		p.pitch_scale = move_toward(p.pitch_scale, 1.03 if _wut and n == jetzt else 1.0, d * 0.03)
		if n == jetzt: p.volume_db = move_toward(maxf(p.volume_db, -24.0), 0.0, d * 18.0)
		else:
			p.volume_db = move_toward(p.volume_db, STILL, d * (20.0 if p.volume_db > -20.0 else 60.0)); if p.volume_db <= STILL: p.stream_paused = true
	var herz := pow(maxf(sin(Time.get_ticks_msec() * 0.0068), 0.0), 6.0)
	var soll := 700.0 if get_tree().paused else 2200.0 + 5200.0 * herz if _not else 20000.0      # im Pausenmenue klingt alles wie hinter einer Wand
	if not is_equal_approx(_hz, soll): _hz = exp(move_toward(log(_hz), log(soll), d * 9.0)); _dumpf.cutoff_hz = _hz
func _exit_tree() -> void:
	for p: AudioStreamPlayer in _spieler + _stueck.values(): p.stop(); p.stream = null
	_fassungen.clear()
func fehlt() -> Array:
	var o := []; for n: String in LAUTE: if not ResourceLoader.exists(_pfad(n)): o.append("klang/" + n)
	for n: String in STUECKE: if not ResourceLoader.exists("res://klang/musik/%s.wav" % n): o.append("musik/" + n)
	return o
func stelle(opt: Dictionary) -> void:
	for q: Array in [["Laute", opt.klang], ["Musik", opt.musik]]: var i := AudioServer.get_bus_index(q[0]); AudioServer.set_bus_mute(i, q[1] <= 0); AudioServer.set_bus_volume_db(i, linear_to_db(pow(maxf(q[1], 1.0) / 100.0, 1.6)))
