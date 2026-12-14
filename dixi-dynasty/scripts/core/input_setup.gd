class_name InputSetup
extends RefCounted
## Alle Eingaben laufen über InputMap-Actions. Controller-Belegung kann später
## hier ergänzt werden, ohne Spielcode anzufassen.

const KEYS := {
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"clean": [KEY_E],
	"jump": [KEY_SPACE],
	"sprint": [KEY_SHIFT],
	"crouch": [KEY_CTRL, KEY_C],
	"view": [KEY_V],
	"smoke": [KEY_Q, KEY_1],
	"pee": [KEY_2],
	"poop": [KEY_3],
	"shop": [KEY_TAB, KEY_B],
	"pause": [KEY_ESCAPE, KEY_P],
	"use": [KEY_F],
	"map": [KEY_M],
}


static func ensure_actions() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)
