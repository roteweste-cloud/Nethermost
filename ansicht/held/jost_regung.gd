class_name Jostregung
extends Regung
## Jost im Kampf, aus Teilen seiner drei Bilder (tools/bilder/jost_teile.py). Ein Leib fuer alle Haltungen, Arm, Axt, Schild und Rauch wechseln mitten im Schwung.
## Masse in Bildpunkten der 1000 hohen Vorlage
const FUSS := {"s": Vector2(395.3, 985), "h": Vector2(406, 985), "w": Vector2(485, 985)}
const TEILE := [["rauch_s", "s", 1], ["bahn", "h", 2], ["leib", "s", 0], ["axt_s", "s", 0], ["axt_h", "h", 0], ["arm_s", "s", 0], ["arm_h", "h", 0], ["arm_w", "w", 0], ["schulter", "s", 0], ["schild", "s", 0], ["funke", "w", 0]]
const SCHULTER := Vector2(-100, -482)
## Arm: Schulter und Hand im Bild. Axt: Hand und Spitze
const ARM := {"s": [Vector2(300, 500), Vector2(165, 405)], "h": [Vector2(305, 510), Vector2(240, 645)], "w": [Vector2(380, 500), Vector2(238, 630)]}
const AXT := {"s": [Vector2(165, 405), Vector2(410, 215)], "h": [Vector2(240, 645), Vector2(893, 283)]}
## Drei Ecken des Schilds im Stand und in der Abwehr, vom Fusspunkt aus
const SCHILD_S := [Vector2(138, -510), Vector2(212, -27), Vector2(405, -90)]
const SCHILD_W := [Vector2(66, -528), Vector2(152, -10), Vector2(388, -75)]
const ROHR := Vector2(130, -640)
const SCHLAG_TRIFFT := 0.50
const SCHLAG_DAUER := 1.65
const HIEB_TRIFFT := 0.52
const WEHR_DAUER := 1.75
var _m := {}
var _netze := {}
func baue() -> void:
	for q: Array in TEILE:
		var mt := ShaderMaterial.new(); mt.shader = load("res://ansicht/held.gdshader"); mt.set_shader_parameter("teile", 1.0); mt.set_shader_parameter("art", q[2]); var b := MeshInstance2D.new(); b.material = mt; b.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(b); _m[q[0]] = mt; _netze[q[0]] = b
	for n in ["arm_s", "arm_h", "arm_w", "axt_s", "axt_h"]: _m[n].set_shader_parameter("haengt", Vector3(SCHULTER.x, SCHULTER.y, 1))
	_m.rauch_s.set_shader_parameter("haengt", Vector3(ROHR.x, ROHR.y, 1)); for n in ["schild", "bahn", "funke"]: _m[n].set_shader_parameter("fest", 1.0)
	bild("jost", 1)
func alle(n: String, w: Variant) -> void: for k: String in _m: _m[k].set_shader_parameter(n, w)
func bild(_n: String, stufe: int, _fuss := 0.5, _g := Vector2(1000, 1000)) -> void:
	var z := "" if stufe < 2 else "_%d" % stufe
	for q: Array in TEILE:
		var l: Array = Jostlage.D[q[0] + z]; var r := Rect2(l[0], l[1], l[2], l[3]); var b: MeshInstance2D = _netze[q[0]]; b.texture = Stil.bild("regung/jost_" + q[0] + z); _m[q[0]].set_shader_parameter("maske", Stil.bild("regung/jost_" + q[0] + z + "_maske")); _m[q[0]].set_shader_parameter("lage", Vector4(l[0], l[1], l[2], l[3])); b.mesh = netz(r, FUSS[q[1]], ceili(r.size.x / 15.0), ceili(r.size.y / 15.0))
func trifft(was: String) -> float: return SCHLAG_TRIFFT if was == "schlag" else 0.14
func dauer(was: String) -> float: return SCHLAG_DAUER if was == "schlag" else WEHR_DAUER if was == "abwehr" else 0.0
func _setz(n: String, t: Transform2D) -> void: _m[n].set_shader_parameter("ax", t.x); _m[n].set_shader_parameter("ay", t.y); _m[n].set_shader_parameter("o", t.origin)
func _deck(n: String, a: float) -> void: _m[n].set_shader_parameter("deck", a)
## Rahmen aus Anfang, Richtung, Laenge und Breite
static func _rahmen(p: Vector2, w: float, lang: float, breit: float) -> Transform2D: var r := Vector2.from_angle(w); return Transform2D(r * lang, r.orthogonal() * -breit, p)
static func _drei(e: Array) -> Transform2D: return Transform2D(e[1] - e[0], e[2] - e[0], e[0])

func stell(z: float, was := "", s := 0.0, d := 0.0) -> void:
	var w := TAU / 12.8 * z
	# Ruhe: schwerer Atem alle 3,2 Sekunden, das Gewicht wandert alle 6,4, die Axt wippt nach
	var atem := sin(w * 4.0); var sch := sin(w * 4.0 - 0.55); var gew := 11.0 * sin(w * 2.0) + 3.0 * sin(w * 3.0 + 1.0); var leh := 0.008 * sin(w * 2.0 - 0.4); var stau := 3.0 - 3.0 * cos(w * 4.0)
	var arm := 215.1 + 2.4 * sin(w * 4.0 - 0.9) + 1.0 * sin(w * 2.0); var lang := 165.0; var axt := -37.8 - 3.4 * sin(w * 4.0 - 1.7) + 1.2 * sin(w * 9.0); var axl := 310.0; var axb := 1.0
	var form := "s"; var axtform := "s"; var wehr := 0.0; var stoss := 0.0; var schw := 6.0 * cos(w * 2.0); var glut := 1.0; var auf := 0.0; var zu := 0.0; var zieh := 0.0; var fu := 0.0; var mit := 0.0; var ruhig := 1.0
	if was == "schlag" and s >= 0.0 and s < SCHLAG_DAUER:
		var T := SCHLAG_TRIFFT; ruhig = lauf(s, [[0.0, 1.0], [0.25, 0.0], [1.15, 0.0], [SCHLAG_DAUER, 1.0]])
		gew = gew * ruhig + lauf(s, [[0.0, 0.0], [0.33, -15.0, "raus"], [0.37, -16.0], [T, 24.0, "rein"], [0.74, 18.0], [1.26, 0.0]]); leh = leh * ruhig + lauf(s, [[0.0, 0.0], [0.33, -0.046, "raus"], [0.37, -0.048], [T, 0.066, "rein"], [0.78, 0.045], [1.28, 0.0]]) + nach(s - T, 0.012, 17.0, 6.0)
		mit = lauf(s, [[0.0, 0.0], [0.33, -16.0, "raus"], [0.37, -17.0], [T, 6.0, "rein"], [0.8, 3.0], [1.26, 0.0]])
		stau = stau * ruhig + lauf(s, [[0.0, 0.0], [0.31, -5.0], [0.38, -4.0], [T + 0.02, 22.0, "rein"], [0.82, 13.0], [1.26, 0.0]]); atem = atem * ruhig + lauf(s, [[0.0, 0.0], [0.33, 1.2], [T, -0.9, "rein"], [0.9, -0.3], [1.4, 0.0]]); sch = sch * ruhig + lauf(s, [[0.0, 0.0], [0.33, 1.3], [T, -0.8, "rein"], [1.3, 0.0]])
		arm = lerpf(215.1, arm, ruhig) + lauf(s, [[0.0, 0.0], [0.33, 24.0, "raus"], [0.365, 25.0], [T, -98.5, "rein"], [0.80, -98.5], [1.22, 0.0], [1.36, 3.0], [1.58, 0.0]])
		axt = lerpf(-37.8, axt, ruhig) + lauf(s, [[0.0, 0.0], [0.34, -78.0, "raus"], [0.37, -80.0], [T, 13.0, "rein"], [0.56, 9.0], [0.80, 9.0], [1.02, -26.0], [1.26, 0.0], [1.36, 4.0], [1.50, -1.5], [1.62, 0.0]]) + nach(s - T, 4.5, 24.0, 7.5) * float(s < 0.85)
		lang = lauf(s, [[0.0, 165.0], [0.33, 172.0], [T, 149.8, "rein"], [0.80, 149.8], [1.22, 165.0]]); axl = lauf(s, [[0.0, 310.0], [0.40, 330.0], [T, 746.6, "rein"], [0.80, 746.6], [1.02, 330.0], [1.18, 310.0]])
		if s > 0.43 and s < 0.91: form = "h"; axtform = "h"
		schw += lauf(s, [[0.0, 0.0], [0.33, -16.0], [T + 0.04, 44.0, "rein"], [0.88, -8.0], [1.35, 0.0]]); glut = lauf(s, [[0.0, 1.0], [0.36, 0.6], [T, 2.6, "rein"], [1.1, 1.0]])
		auf = lauf(s, [[0.45, 0.0], [T + 0.05, 1.15, "="]]); zu = lauf(s, [[T + 0.08, -0.3], [0.90, 1.4, "="]]); zieh = lauf(s, [[0.05, 0.0], [0.35, 45.0], [0.41, 40.0], [0.70, -290.0, "raus"], [0.95, -250.0], [1.62, 0.0]])
	elif was == "abwehr" and s >= 0.0 and s < WEHR_DAUER:
		var T := HIEB_TRIFFT; ruhig = lauf(s, [[0.0, 1.0], [0.22, 0.0], [1.3, 0.0], [WEHR_DAUER, 1.0]]); wehr = lauf(s, [[0.0, 0.0], [0.27, 1.06], [0.36, 1.0], [1.08, 1.0], [1.48, 0.0]])
		stoss = lauf(s, [[T, 0.0], [T + 0.05, -26.0, "raus"], [T + 0.12, -23.0], [T + 0.34, 5.0], [T + 0.46, 0.0]])
		gew = gew * ruhig + lauf(s, [[0.0, 0.0], [0.27, 14.0], [T, 16.0], [T + 0.30, 14.0], [1.08, 12.0], [1.50, 0.0]]) + stoss * 1.15; leh = leh * ruhig + lauf(s, [[0.0, 0.0], [0.28, 0.040], [T, 0.046], [T + 0.06, -0.022, "raus"], [T + 0.32, 0.044], [1.08, 0.030], [1.48, 0.0]])
		stau = stau * ruhig + lauf(s, [[0.0, 0.0], [0.28, 20.0], [T, 22.0], [T + 0.06, 32.0, "raus"], [T + 0.36, 18.0], [1.08, 15.0], [1.42, -5.0], [1.65, 0.0]]); atem = atem * ruhig + lauf(s, [[0.0, 0.0], [0.28, 0.8], [T, 0.8], [T + 0.07, -0.9], [1.4, 1.0], [1.7, 0.0]]); sch = sch * ruhig + lauf(s, [[0.0, 0.0], [T, 0.4], [T + 0.08, 1.3], [1.05, 0.0], [1.42, 0.9], [1.7, 0.0]])
		arm = lerpf(215.1, arm, ruhig) + lauf(s, [[0.0, 0.0], [0.29, -80.0], [0.38, -77.6], [1.08, -77.6], [1.48, 0.0], [1.58, 2.5], [1.72, 0.0]]) + nach(s - T, 5.0, 19.0, 6.0) * float(s < 1.08)
		axt = lerpf(-37.8, axt, ruhig) + lauf(s, [[0.0, 0.0], [0.32, -182.0], [0.42, -175.6], [1.07, -175.6], [1.50, 0.0], [1.60, 4.0], [1.73, 0.0]]) - nach(s - T, 8.0, 16.0, 5.0) * float(s < 1.07)
		lang = lauf(s, [[0.0, 165.0], [0.28, 192.4], [1.08, 192.4], [1.48, 165.0]]); axl = lauf(s, [[0.0, 310.0], [0.3, 285.0], [1.08, 285.0], [1.48, 310.0]])
		schw += lauf(s, [[0.0, 0.0], [0.18, 22.0], [0.42, 0.0], [T + 0.06, -26.0, "raus"], [T + 0.3, 12.0], [1.1, 0.0], [1.35, -8.0], [1.7, 0.0]]); glut = lauf(s, [[0.0, 1.0], [T, 1.0], [T + 0.03, 3.0], [T + 0.4, 1.2], [1.5, 1.0]])
		zieh = lauf(s, [[0.05, 0.0], [0.40, -110.0], [T, -90.0], [T + 0.10, 70.0, "raus"], [T + 0.45, -60.0], [1.2, -20.0], [1.7, 0.0]]); fu = lauf(s, [[T - 0.001, 0.0], [T, 1.0, "="], [T + 0.10, 1.0], [T + 0.24, 0.0]])
	var v := glatt([atem, sch, gew, leh, stau, schw, glut, arm, axt, lang, axl, wehr, stoss, mit, zieh], d); atem = v[0]; sch = v[1]; gew = v[2]; leh = v[3]; stau = v[4]; schw = v[5]; glut = v[6]; arm = v[7]; axt = v[8]; lang = v[9]; axl = v[10]; wehr = v[11]; stoss = v[12]; mit = v[13]; zieh = v[14]
	if form != "h" and arm < 176.0: form = "w"
	for q: Array in [["zeit", z], ["atem", atem], ["schultern", sch], ["gewicht", gew], ["leib_lehnen", leh], ["leib_stauchen", stau], ["schwung", schw], ["glutkraft", glut]]: alle(q[0], q[1])
	var hand := SCHULTER + Vector2.from_angle(deg_to_rad(arm)) * lang
	for f: String in ARM:
		var a: Vector2 = ARM[f][0] - FUSS[f]; var b: Vector2 = ARM[f][1] - FUSS[f]; var l := lang / a.distance_to(b)
		_setz("arm_" + f, _rahmen(SCHULTER, deg_to_rad(arm), l, lerpf(1.0, l, 0.5)) * _rahmen(a, (b - a).angle(), 1.0, 1.0).affine_inverse()); _deck("arm_" + f, float(form == f))
	for f: String in AXT:
		var a: Vector2 = AXT[f][0] - FUSS[f]; var b: Vector2 = AXT[f][1] - FUSS[f]
		_setz("axt_" + f, _rahmen(hand, deg_to_rad(axt), axl / a.distance_to(b), axb) * _rahmen(a, (b - a).angle(), 1.0, 1.0).affine_inverse()); _deck("axt_" + f, float(axtform == f))
	var e := []; for i in 3: e.append((SCHILD_S[i] as Vector2).lerp(SCHILD_W[i], wehr) + Vector2((stoss + mit) * [1.0, 0.0, 0.25][i], 0.0))
	_setz("schild", _drei(e) * _drei(SCHILD_S).affine_inverse())
	_m.rauch_s.set_shader_parameter("ziehen", zieh); _deck("bahn", float(auf > 0.0 and zu < 1.39)); _m.bahn.set_shader_parameter("auf", auf); _m.bahn.set_shader_parameter("zu", zu); _deck("funke", fu); _setz("funke", Transform2D(0.0, Vector2(stoss * 0.6, 0)))
