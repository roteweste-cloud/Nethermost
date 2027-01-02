class_name Fundbild
extends Schirm
## Ein Fund: Bild, kurze Geschichte, zwei oder drei Moeglichkeiten. Danach steht da, was geschehen ist.
var _d := {}
var _id := ""
var _dann := ""
static func neu(st_: Stand) -> Fundbild: var f := Fundbild.new(); f.st = st_; f.kopf = true; return f
func _ready() -> void: _d = st.lauf.fund(); _id = st.lauf.angebot.id; grund("fund/" + _id, 0.66); super()
func _baue() -> void:
	if _dann != "": feld("weiter", Rect2(800, 640, 250, 64), _weiter); return
	var n: int = _d.wahl.size(); for i in n: feld("f%d" % i, Rect2(640, 716 - (n - i) * 92.0, 600, 80), _waehle.bind(i), st.lauf.fund_geht(i))
func _weiter() -> void:
	if st.lauf.phase == "fund" and st.lauf.angebot.get("schritt", "") != "":
		_d = st.lauf.fund(); _dann = ""; _folge = ""; wahl = 0; zeit = 0.0; baue(); return
	ende()
func _waehle(i: int) -> void:
	var vor := [st.lauf.leben, st.lauf.lohn, st.lauf.erz, st.lauf.leben_max]; _dann = st.lauf.waehle_fund(i); var l := st.lauf; var t := []
	if l.leben_max != vor[3]: t.append(Sprache.f("%+d höchstes Leben", (l.leben_max - vor[3])))
	if l.leben != vor[0]: t.append(Sprache.f("%+d Leben", (l.leben - vor[0])))
	if l.lohn != vor[1]: t.append(Sprache.f("%+d Lohn", (l.lohn - vor[1])))
	if l.erz != vor[2]: t.append(Sprache.f("%+d Erz", (l.erz - vor[2])))
	_folge = "     ".join(t).replace("-", "−"); Klang.spiele("treffer" if l.leben < vor[0] else "fund"); wahl = 0; zeit = 0.0; baue(); st.sichere()
var _folge := ""
func _male_hinten(ci: CanvasItem) -> void: staub(ci, zeit if st.opt.ruettel else 0.0, Rect2(li, 0, re - li, 800))
func _male(ci: CanvasItem) -> void:
	var t := Stil.bild("fund/" + _id); var r := Rect2(40, 168, 560, 560.0 * t.get_height() / t.get_width()); r.position.y = 400 - r.size.y * 0.5; ci.draw_texture_rect(Effekt.weich(), r.grow(90), false, Color(0, 0, 0, 0.75)); ci.draw_texture_rect(t, r, false); ci.draw_polyline(_zu(Stil.achteck(r.grow(5), 9)), Color("b98a3c"), 3.0, true)
	Stil.zeile(ci, Vector2(640, 146), Funde.folge(_d.name, st.lauf.held()), 46, Stil.GOLD, "titel", -1, 9); var h := Stil.prosa(ci, Rect2(640, 172, 600, 0), Funde.folge(_d.text if _dann == "" else _dann, st.lauf.held()), 23)
	if _dann != "": Stil.zeile(ci, Vector2(640, 172 + h + 44), _folge, 26, Color("ffd98a"), "zahl", -1, 6); knopf(ci, felder[0], "Weiter"); return
	for i in felder.size():
		var f := felder[i]; var w: Dictionary = _d.wahl[i]; var q: Rect2 = f.r; var an := ist(f); q.position += _versatz(f) + Vector2(8 if an else 0, 0)
		if an: ci.draw_texture_rect(Effekt.weich(), q.grow_individual(60, 34, 60, 34), false, Color(1.0, 0.6, 0.25, 0.32))
		Stil.tafel(ci, q, Stil.GOLD if an else Color(0.6, 0.48, 0.28, 0.5), Color(0.08, 0.13, 0.16, 0.96) if an else Color(0.05, 0.08, 0.10, 0.92)); var mitte: bool = w.folge == ""; var fa := Stil.BEIN if f.an else Color(Stil.MATT, 0.6)
		Stil.zeile(ci, q.position + Vector2(20, 47 if mitte else 32), Funde.folge(w.text, st.lauf.held()), 24, Color("ffe3ae") if an and f.an else fa, "titel"); if not mitte: Stil.satz(ci, Rect2(q.position.x + 20, q.position.y + 42, q.size.x - 40, 0), Funde.folge(w.folge, st.lauf.held()), 18, fa)
