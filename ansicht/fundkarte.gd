class_name Fundkarte
extends Node2D
## Ein Ding aus der Kiste: kommt verdeckt, bebt und dreht sich um. Karten zeigen sich als Kartenbild, Relikte, Traenke und Erz auf einer eigenen Tafel.
## stufe 1 = gewoehnlich, 2 = selten, 3 = kostbar, 4 = legendaer. Davon haengen Farbe, Klang und Wucht ab.
const G := Kartenbild.G
const FARBE := [Color.WHITE, Color("7fd0dc"), Color("c48bff"), Color("ffc94a"), Color("ff8a4a")]
const ART := {"relikte": "Relikt", "traenke": "Trank", "erz": "Erz", "karten": "Karte"}
var was := "karten"
var id := ""
var stufe := 1
var offen := false
var dran := false                     # gerade angewaehlt
var bebt := 0.0
var ort := Vector2.ZERO
var mass := 1.0
var _hinten: Kartenbild
var _vorn: Node2D
var _m := 1.0                         # Groesse, in der die Karte gezeichnet ist
var _an := 0.0                        # weich angewaehlt
var _wende := -1.0                    # laeuft beim Umdrehen von 0 bis 1
var _dauer := 0.25
var _zeit := 0.0
static func neu(was_: String, id_: String, m: float) -> Fundkarte:
	var k := Fundkarte.new(); k.was = was_; k.id = id_; k.mass = m; k._m = m; k._zeit = randf() * 9.0
	k.stufe = {"h": 1, "s": 2, "k": 3, "l": 4}.get(Blatt.daten(id_).rang, 1) if was_ == "karten" else 2 if was_ == "relikte" else 1; return k
func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _hinten = Kartenbild.neu({"id": "verdeckt", "plus": false, "nr": -1}); _hinten.verdeckt = true; _hinten.frei = true; _hinten.masse = _m; add_child(_hinten)
	if was == "karten": var b := Kartenbild.neu({"id": id, "plus": false, "nr": -1}); b.frei = true; b.masse = _m; _vorn = b
	else: _vorn = Node2D.new(); _vorn.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _vorn.draw.connect(_male_vorn)
	add_child(_vorn); _hinten.visible = not offen; _vorn.visible = offen
## Dreht sich um, ohne zu warten. Wer mitspielen will, wartet dauer
func drehe(dauer := 0.25) -> void: offen = true; bebt = 0.0; _dauer = maxf(dauer, 0.01); _wende = 0.0
func zeige() -> void: offen = true; _wende = -1.0; if _vorn: _hinten.visible = false; _vorn.visible = true
func trifft(p: Vector2) -> bool: return Rect2(position - G * 0.5 * mass, G * mass).has_point(p)
func _process(d: float) -> void:
	_zeit += d; _an = move_toward(_an, 1.0 if dran else 0.0, d * 7.0); position = position.lerp(ort, 1.0 - exp(-13.0 * d)); var s := mass / _m * (1.0 + 0.07 * _an); var x := 1.0
	if _wende >= 0.0:
		_wende += d / _dauer; if _wende >= 0.5 and _hinten.visible: _hinten.visible = false; _vorn.visible = true
		x = absf(cos(minf(_wende, 1.0) * PI)); s *= 1.0 + 0.16 * sin(minf(_wende, 1.0) * PI); if _wende >= 1.0: _wende = -1.0
	scale = Vector2(maxf(x, 0.02), 1.0) * s; rotation = sin(_zeit * 57.0) * 0.05 * bebt; for q: Node2D in [_hinten, _vorn]: q.position = Vector2(sin(_zeit * 71.0), cos(_zeit * 63.0)) * 5.0 * bebt
	queue_redraw()
func _draw() -> void:
	var f: Color = FARBE[stufe]; var r := Rect2(-G * 0.5 * _m, G * _m); var w := Effekt.weich()
	if offen and stufe == 3: for i in 9: var a := _zeit * 0.35 + TAU * i / 9.0; var v := Vector2.from_angle(a); var q := v.orthogonal() * 34.0 * _m; var l := (165.0 + 22.0 * sin(_zeit * 2.0 + i * 1.7)) * _m; draw_polygon(PackedVector2Array([Vector2.ZERO, v * l + q, v * l - q]), PackedColorArray([Color(f, 0.55), Color(f, 0.0), Color(f, 0.0)]))
	var stark := (0.16 * stufe + 0.06 * sin(_zeit * 3.0) if offen else 0.0) + 0.5 * _an + 0.75 * bebt; if stark > 0.0: draw_texture_rect(w, r.grow_individual(r.size.x * 0.42, r.size.y * 0.32, r.size.x * 0.42, r.size.y * 0.32), false, Color(f, minf(stark, 0.95)))
func _male_vorn() -> void:
	var c := _vorn; var m := _m; var o := -G * 0.5; var bf := Kartenbild.BILDFELD; var f := Rect2((bf.position + o) * m, bf.size * m); var fa: Color = FARBE[stufe] if was != "traenke" else Color("74f0b4"); if was == "erz": fa = Color("ffb24a")
	c.draw_texture_rect(Stil.bild("karte/schein"), Rect2((o - Vector2(18, 14)) * m, (G + Vector2(40, 40)) * m), false, Color(0, 0, 0, 0.5)); Kartenbild.lage(c, "email_h", Rect2(Vector2.ZERO, G), m, Kartenbild.EMAIL[""][0], Color.WHITE, false); c.draw_rect(f, Color("10232b")); c.draw_texture_rect(Effekt.weich(), f.grow(8 * m), false, Color(fa, 0.55))
	c.draw_texture_rect(Stil.bild("karte/rahmen_%s_x" % ("s" if was == "relikte" else "h")), Rect2(o * m, G * m), false); Stil.symbol(c, "weg/erz" if was == "erz" else ("relikt/" if was == "relikte" else "trank/") + id, f.get_center(), 88 * m)
	var t: Array = [Sprache.f("%s Erz", id), "Für das Geäder und den Ausbau der Kaue."] if was == "erz" else Schirm.relikttext(id, null) if was == "relikte" else Schirm.tranktext(id, null); var gr := 17; while gr > 9 and Stil.breite(t[0], roundi(gr * m), "titel") > 132 * m: gr -= 1
	Stil.zeile(c, (Vector2(78, 28.6 + gr * 0.27) + o) * m, t[0], roundi(gr * m), Color("1a1410"), "titel", 0); var tf := Rect2((Kartenbild.TEXTFELD.position + o) * m, Kartenbild.TEXTFELD.size * m); var tg := 14.0; while tg > 9.5 and Stil.satzhoehe(t[1], roundi(tg * m), tf.size.x) > tf.size.y: tg -= 0.5
	Stil.satz(c, tf, t[1], roundi(tg * m), Stil.BEIN, true, true)
