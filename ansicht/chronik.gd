class_name Chronikbild
extends Neuigkeitenbild
## Alle Aenderungen als Fenster ueber dem Titelbild, zu oeffnen ueber die Versionsnummer. Blaettern wie bei den Neuigkeiten, ein Klick daneben schliesst
func _ready() -> void:
	top_level = true; schleier(_hinten, 0.42)
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(_grund); add_child(_hinten); _vorn.z_index = 60; add_child(_vorn); get_viewport().size_changed.connect(_richte_ein); _lege_blatt()
func _tafel() -> Rect2: return Rect2(240, 118, 800, 566)
func _baue() -> void: feld("zurueck", Rect2(530, 704, 220, 56), ende, true, {"text": "Schließen"})
func _hinweise() -> Array: return [["zieh", ""], ["ablage", "Blättern"], ["nein", "Schließen"]]
func _zurueck() -> void: ende()
func _unhandled_input(e: InputEvent) -> void:
	if zeit > 0.12 and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not _tafel().has_point(Eingabe.maus_in(self)) and unter(Eingabe.maus_in(self)) < 0: get_viewport().set_input_as_handled(); ende()
	else: super(e)
func _male_hinten(ci: CanvasItem) -> void: male_schleier(ci)
func _male(ci: CanvasItem) -> void:
	ueberschrift(ci, "Neuigkeiten", Sprache.f("Installiert: Version %s", Update.version()), 62); Stil.tafel(ci, _tafel(), Stil.GOLD, Color(0.045, 0.07, 0.10, 0.96), 12.0); knopf(ci, felder[0], felder[0].text, 23)
