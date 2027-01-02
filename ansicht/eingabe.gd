extends Node
## Eingaben fuer Controller, Tastatur, Maus und Touch. Aktionen heissen e_<name>.
const AKTION := {
	"links": [KEY_LEFT, KEY_A, JOY_BUTTON_DPAD_LEFT, "LX-"], "rechts": [KEY_RIGHT, KEY_D, JOY_BUTTON_DPAD_RIGHT, "LX+"], "hoch": [KEY_UP, KEY_W, JOY_BUTTON_DPAD_UP, "LY-"], "runter": [KEY_DOWN, KEY_S, JOY_BUTTON_DPAD_DOWN, "LY+"],
	"ja": [KEY_ENTER, KEY_SPACE, KEY_KP_ENTER, JOY_BUTTON_A], "nein": [KEY_ESCAPE, KEY_BACKSPACE, JOY_BUTTON_B], "behalten": [KEY_X, JOY_BUTTON_X], "ende": [KEY_E, "RT"],
	"zieh": [KEY_Q, JOY_BUTTON_LEFT_SHOULDER], "ablage": [KEY_R, JOY_BUTTON_RIGHT_SHOULDER], "menue": [KEY_F1, JOY_BUTTON_START], "trank": [KEY_T, "LT"], "arm": [KEY_F, JOY_BUTTON_Y], "vogel": [KEY_V, JOY_BUTTON_LEFT_STICK],
	"k1": [KEY_1], "k2": [KEY_2], "k3": [KEY_3], "k4": [KEY_4], "k5": [KEY_5], "k6": [KEY_6], "k7": [KEY_7], "k8": [KEY_8], "k9": [KEY_9], "k0": [KEY_0],      # Handkarten im Kampf
}
const PAD := {"ja": "A", "nein": "B", "behalten": "X", "ende": "R2", "zieh": "L1", "ablage": "R1", "menue": "☰", "trank": "L2", "arm": "Y", "vogel": "L3"}
const TASTE := {"ja": "Eingabe", "nein": "Esc", "behalten": "X", "ende": "E", "zieh": "Q", "ablage": "R", "menue": "F1", "trank": "T", "arm": "F", "vogel": "V"}
signal geraet_gewechselt
var pad := false             # zuletzt Controller benutzt
var maus := true             # zuletzt Maus oder Finger benutzt
var ort := Vector2.ZERO        # Zeiger in Bildkoordinaten, aus den Ereignissen gelesen (gilt so auch fuer Finger und Tests)
var _pad_zeit := -9999
var _halte := {}             # Richtung -> Zeit bis zur naechsten Wiederholung

func _enter_tree() -> void:
	process_mode = PROCESS_MODE_ALWAYS; process_priority = -100
	for a: String in AKTION:
		InputMap.add_action("e_" + a, 0.5)
		for b: Variant in AKTION[a]: InputMap.action_add_event("e_" + a, _ereignis(b))
	if not Input.get_connected_joypads().is_empty(): pad = true; maus = false
func _ereignis(b: Variant) -> InputEvent:
	if b is String:
		var j := InputEventJoypadMotion.new(); j.axis = {"LX": JOY_AXIS_LEFT_X, "LY": JOY_AXIS_LEFT_Y, "RT": JOY_AXIS_TRIGGER_RIGHT, "LT": JOY_AXIS_TRIGGER_LEFT}[b.left(2)]; j.axis_value = -1.0 if b.ends_with("-") else 1.0; return j
	if int(b) >= KEY_SPACE: var k := InputEventKey.new(); k.physical_keycode = b; return k
	var q := InputEventJoypadButton.new(); q.button_index = b; return q
func _input(e: InputEvent) -> void:
	var p := pad; var m := maus; if e is InputEventMouse: ort = e.position
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5): pad = true; maus = false; _pad_zeit = Time.get_ticks_msec()
	elif e is InputEventKey: pad = false; if not (e.physical_keycode >= KEY_0 and e.physical_keycode <= KEY_9): maus = false      # Ziffern gehoeren auch zur Maus
	elif e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 2.0 and Time.get_ticks_msec() - _pad_zeit > 900): pad = false; maus = true
	if p != pad or m != maus: geraet_gewechselt.emit()
func maus_in(n: CanvasItem) -> Vector2: return n.get_global_transform_with_canvas().affine_inverse() * ort
func gedrueckt(a: String) -> bool: return Input.is_action_just_pressed("e_" + a)
func haelt(a: String) -> bool: return Input.is_action_pressed("e_" + a)
## Richtung mit Wiederholung beim Halten
func schritt(a: String) -> bool:
	if gedrueckt(a): _halte[a] = 0.34; return true
	if not haelt(a): _halte.erase(a); return false
	_halte[a] = _halte.get(a, 0.34) - get_process_delta_time()
	if _halte[a] <= 0.0: _halte[a] = 0.11; return true
	return false
func name_von(a: String) -> String: return PAD[a] if pad else Sprache.t(TASTE[a])
