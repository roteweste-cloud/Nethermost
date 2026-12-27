class_name Pruefer
extends SceneTree
## Grundlage aller Tests: laeuft ohne Fenster, zaehlt und meldet am Ende "TESTS <Name>: n, Fehler m".
var _n := 0
var _bad := 0
func ok(c: bool, t: String) -> void:
	_n += 1
	if not c: _bad += 1; print("FEHLER  ", t)
func gleich(ist: Variant, soll: Variant, t: String) -> void: ok(str(ist) == str(soll), "%s: ist %s, soll %s" % [t, ist, soll])
func fertig(name: String) -> void: print("TESTS %s: %d, Fehler %d" % [name, _n, _bad]); quit(1 if _bad else 0)
