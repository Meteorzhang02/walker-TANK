extends "res://scripts/tank.gd"
## YunqiZ, the player, as a simple target: a blue greybox tank moved with WASD or the arrow keys.
## The checks move it the same way, by injecting the move_* actions, never by writing its position
## after the scene has started.

const KEYS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
}


func _ready() -> void:
	super._ready()
	color = Color(0.25, 0.5, 0.95)
	# Each teaching project opens on its own, so it creates its input actions here.
	for action in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


func _think(_delta: float) -> void:
	move_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
