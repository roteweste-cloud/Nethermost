class_name Titelbild
extends Schirm
var _held: Figur
static func neu(st_: Stand) -> Titelbild: var t := Titelbild.new(); t.st = st_; return t
func _ready() -> void: grund("ort/wende", 0.18); super(); _held = Figur.neu(st.lauf.held() if st.lauf else st.fort.held, 1.42); _held.ort = Vector2(330, 720); add_child(_held); move_child(_held, 2); _klopfe()
## Das Zeichen von unten: dreimal kurz, einmal lang. Wer hier steht, antwortet mit einem Leuchten. Nur beim ersten Mal nach dem Start
static var _geklopft := false
func _klopfe() -> void:
	if _geklopft: return
	_geklopft = true; await get_tree().create_timer(0.7).timeout; if not is_inside_tree(): return
	Klang.spiele("klopfzeichen")
	for o: float in [0.0, 0.26, 0.26, 0.46]:
		if o > 0.0: await get_tree().create_timer(o).timeout
		if not is_inside_tree(): return
		_held.leuchte(Color("ff9a3c"), 0.5 if o > 0.4 else 0.25)
func _baue() -> void:
	var l := []; var lauf := st.lauf != null
	if lauf: l.append(["weiter", "Weiter", ende.bind("weiter")])
	l.append(["kaue", "In die Kaue" if st.fort.wert("runs") > 0 or lauf else "Beginnen", ende.bind("kaue")]); l.append(["neuigkeiten", Neuigkeitenbild.aufschrift(), ende.bind("neuigkeiten")]); l.append(["menue", "Einstellungen", func() -> void: st.menue.emit()]); l.append(["beenden", "Beenden", ende.bind("beenden")])
	for i in l.size(): feld(l[i][0], Rect2(765, 446 + i * 64, 310, 57), l[i][2], true, {"text": l[i][1]})
func _hinweise() -> Array: return [["ja", "Wählen"]]
func _takt(_d: float) -> void: for f in felder: if f.id == "neuigkeiten": f.text = Neuigkeitenbild.aufschrift()
func _male_hinten(ci: CanvasItem) -> void: verlauf(ci, Rect2(li, ob, re - li, 420 - ob), Color(0.02, 0.03, 0.06, 0.72), Color(0.02, 0.03, 0.06, 0.0)); verlauf(ci, Rect2(li, 420, re - li, 380), Color(0.02, 0.03, 0.06, 0), Color(0.02, 0.03, 0.06, 0.8))
func _male(ci: CanvasItem) -> void:
	Stil.zeile(ci, Vector2(920, 270), "Nethermost", 142, Stil.GOLD, "titel", 0, 18); Stil.zeile(ci, Vector2(920, 322), "Unter der letzten Sohle ist noch eine.", 27, Stil.BEIN, "kursiv", 0, 8)
	if st.lauf: Stil.zeile(ci, Vector2(920, 424), "%s wartet auf Sohle %d, %d Leben" % [Helden.D[st.lauf.held()].name, st.lauf.sohle, st.lauf.leben], 20, Color("ffe3ae"), "text", 0, 6)
	elif st.kaputt: Stil.zeile(ci, Vector2(920, 424), "Dein alter Spielstand ließ sich nicht lesen. Er liegt noch im Speicherordner.", 18, Stil.ROT, "text", 0, 6)
	for f in felder:
		knopf(ci, f, f.text); var neu: bool = f.id == "neuigkeiten" and (Update.zustand == Update.NEUES or (st.opt.gesehen != Update.version() and st.fort.wert("runs") > 0)); if neu: ci.draw_circle(f.r.position + Vector2(f.r.size.x - 12, 8), 11, Color("d8402f")); Stil.zeile(ci, f.r.position + Vector2(f.r.size.x - 12, 14), "!", 18, Color.WHITE, "zahl", 0)
	Stil.zeile(ci, Vector2(li + 18, 786), "Version " + Update.version(), 15, Stil.MATT, "text", -1, 4)
