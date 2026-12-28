extends SceneTree
## Legt Pruefstaende der jetzigen Fassung an, damit spaetere sie noch oeffnen koennen: staende.gd -- <Ordner> [Aspekt]
## Je Bildschirm und Sohle einer, dazu mitten im Kampf je Gegner mit eigener Regel und je Sohle zwei.
var _o := ""
var _da := {}
var _l: Lauf
var _f := Fortschritt.new()
const STAR := ["haustuer", "leerer_kittel", "grubenpferd", "steiger", "karussell", "buergermeister"]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); _o = a[0]; var start := {"aspekt": a[1]} if a.size() > 1 else {}; var b := Bot.new(); b.art = "gierig"; b.schau = _schau; b.vorliebe = ["risse", "stuetzen"]
	for n in 60: var l := b.run(900 + n, 4, {} if n % 2 == 0 else _f.ausbau(), 99, start.merged({"segen": n % 3 == 0, "probe": n % 5 == 0})); _f.verbuche(l)
	_schreibe("kaue", null, null); print("STAENDE ", _da.size(), " in ", _o); quit()
func _schau(l: Lauf, k: Kampf) -> void:
	if l != null:
		_l = l; if l.phase != "kampf": _schreibe("%s_%d" % [l.phase, l.sohle], l, null)
		return
	if k.zug < 2: return
	for g in k.gegner: if g.id in STAR and g.leben > 0: _schreibe("mitten_%s_%s" % [g.id, g.absicht], _l, k)
	_schreibe("mitten_%s_%d" % [_l.kampfart(), _l.sohle], _l, k); if k.h.stein > 0: _schreibe("mitten_stein_%d" % k.h.stein, _l, k)
func _schreibe(n: String, l: Lauf, k: Kampf) -> void:
	if _da.has(n) or (l != null and l.sohle > 3): return
	_da[n] = true; var s := Stand.new(); s.fort = _f; s.lauf = l; s.kampf = k.sichern() if k != null else {}; Stand.ordner = "%s/%s/" % [_o, n]; s.sichere()
	if FileAccess.file_exists(Stand.ordner + "stand.dat.alt"): DirAccess.remove_absolute(Stand.ordner + "stand.dat.alt")
