extends "res://scripts/tank.gd"
## YunqiZ: WASD / arrows to move, mouse or Q / E to aim, left mouse button or Space to fire.
## Aim (A10 run 2b): last input wins. Holding turret_left / turret_right (Q / E) turns the turret at
## KEY_TURN_SPEED from physics delta and puts it under keyboard control; the mouse position is then
## ignored until the mouse moves again (any InputEventMouseMotion gives control back to the mouse).

const KEY_TURN_SPEED := deg_to_rad(180.0)  # rad/s; there was no turret turn speed before (mouse aim snaps)

var controls_enabled := true
var _aim_by_keys := false
## Read-only: true while the turret is under keyboard control (for logs and tests).
var aim_by_keys: bool:
	get:
		return _aim_by_keys
	set(_v):
		push_error("player.aim_by_keys is read-only")


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_aim_by_keys = false


func _think(delta: float) -> void:
	if not controls_enabled:
		move_dir = Vector2.ZERO
		return
	move_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var turn := Input.get_axis("turret_left", "turret_right")
	if turn != 0.0:
		_aim_by_keys = true
		aim_angle = wrapf(aim_angle + turn * KEY_TURN_SPEED * delta, -PI, PI)
	elif not _aim_by_keys:
		aim_angle = (get_global_mouse_position() - (global_position + TURRET_OFFSET)).angle()
	if Input.is_action_pressed("fire"):
		try_fire()
