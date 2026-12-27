class_name Gepaeck
extends Schirm
## Uebersicht waehrend des Abstiegs: Relikte, Schlussstein, Verwerfungen
func _ready() -> void: super(); _dunkel = 0.0
func _baue() -> void:
	var l := st.lauf; var alle := ([] if l.schluss == "" else ["ss_" + l.schluss]) + l.relikte
	for i in alle.size(): feld(alle[i], Rect2(150 + (i % 8) * 92, 190 + i / 8 * 92, 84, 84), ende)
	for i in l.verwerfungen.size(): feld("v_" + l.verwerfungen[i], Rect2(150 + (i % 3) * 246, 540 + i / 3 * 56, 236, 48), ende)
	if felder.is_empty(): feld("leer", Rect2(540, 360, 200, 60), ende)
func _zurueck() -> void: ende()
func _takt(_d: float) -> void: if zeit > 0.2 and Eingabe.gedrueckt("ablage"): ende()
func _hinweise() -> Array: return [["nein", "Zurück"]]
func _male_hinten(ci: CanvasItem) -> void: ci.draw_rect(Rect2(-1000, -800, 3300, 2400), Color(0.02, 0.035, 0.05, 0.97))
func _male(ci: CanvasItem) -> void:
	var l := st.lauf; ueberschrift(ci, "Gepäck", "", 100); Stil.zeile(ci, Vector2(150, 168), "Relikte", 24, Stil.BEIN, "titel"); if l.relikte.is_empty() and l.schluss == "": Stil.zeile(ci, Vector2(150, 230), "Noch nichts gefunden. Truhen, Brocken und Funde ändern das.", 19, Stil.MATT, "kursiv")
	if not l.verwerfungen.is_empty(): Stil.zeile(ci, Vector2(150, 522), "Verwerfungen", 24, Color("ff9a86"), "titel")
	for f in felder:
		if f.id == "leer": continue
		var r: Rect2 = f.r; var an := ist(f)
		if f.id.begins_with("v_"): Stil.tafel(ci, r, Color("ff7a5c") if an else Color(0.6, 0.3, 0.25, 0.7)); Stil.zeile(ci, r.get_center() + Vector2(0, 7), Tiefe.VERWERFUNGEN[f.id.substr(2)].name, 19, Stil.BEIN, "titel", 0)
		else: Stil.tafel(ci, r, Stil.GOLD if an else Color(0.4, 0.45, 0.45, 0.5)); Stil.symbol(ci, "relikt/" + f.id, r.get_center(), 76.0 if an else 66.0)
	var id := gewaehlt(); if id in ["", "leer"]: return
	var t: Array = [Tiefe.VERWERFUNGEN[id.substr(2)].name, Tiefe.VERWERFUNGEN[id.substr(2)].text] if id.begins_with("v_") else relikttext(id, l); var r := Rect2(910, 190, 270, 330); Stil.tafel(ci, r); if not id.begins_with("v_"): Stil.symbol(ci, "relikt/" + id, Vector2(1045, 262), 118)
	Stil.zeile(ci, Vector2(1045, 354), t[0], 23, Stil.GOLD, "titel", 0); Stil.satz(ci, Rect2(928, 366, 234, 0), t[1], 18, Stil.BEIN, true)
