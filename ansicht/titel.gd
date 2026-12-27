extends Control
## Titelbild. Vorlaeufig nur Name und Version, damit sich die Pakete auf allen Geraeten pruefen lassen.
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if "--pruefe" in OS.get_cmdline_user_args(): print("START ok ", ProjectSettings.get_setting("application/config/version"), " ", Engine.get_architecture_name()); get_tree().quit()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.05, 0.07))
	var t: Font = load("res://kunst/schrift/GrenzeGotisch.ttf"); var a: Font = load("res://kunst/schrift/Alegreya.ttf")
	draw_string(t, Vector2(0, size.y * 0.48), "Nethermost", HORIZONTAL_ALIGNMENT_CENTER, size.x, 120, Color(0.96, 0.72, 0.36))
	draw_string(a, Vector2(0, size.y * 0.57), "Version %s" % ProjectSettings.get_setting("application/config/version"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color(0.62, 0.70, 0.76))
