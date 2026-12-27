extends SceneTree
## Laedt jedes Skript und meldet Schreibfehler. Godot prueft Skripte beim Import nicht.
func _initialize() -> void:
	var n := 0; var schlecht := 0
	for o: String in ["regeln", "daten", "kern", "ansicht"]: for f: String in DirAccess.get_files_at("res://" + o): if f.ends_with(".gd"):
		n += 1; var s: GDScript = load("res://%s/%s" % [o, f]); if s == null or not s.can_instantiate(): schlecht += 1; print("FEHLER  ", o, "/", f)
	print("TESTS uebersetzt: %d, Fehler %d" % [n, schlecht]); quit(1 if schlecht else 0)
