extends "res://scripts/enemy_teach.gd"
## Challenge (not checked): the decision clock. This is the E1 tank with the clock exposed.
##
## The scene sets physics to 45 ticks per second (delta = 0.0222 s), which does not divide 0.1 s.
## With auto_drive on, YunqiZ drives toward the tank from 600 px. The scene prints the physics tick
## on which YunqiZ comes within SIGHT_RANGE and the tick on which the tank first sees him (the
## PATROL -> CHASE switch of rule R1), each with its game time.
##
## Your tasks:
##   1. Change the clock below from `_acc -= decision_tick` to `_acc = 0.0` and compare the switch
##      tick and the average time between decisions.
##   2. Replace the accumulated tick with a per-frame decision (decide in _process, once per
##      rendered frame), run the scene with --fixed-fps 30 and --fixed-fps 144, and explain why the
##      switch tick now depends on the rendered frame rate.

@export var decision_tick := 0.1     # s of game time between decisions
@export var physics_rate := 45       # physics ticks per second for this scene
@export var auto_drive := true       # YunqiZ drives left until the tank sees him

var _tick := 0                       # physics ticks since the scene started
var _entered_tick := -1
var _switch_tick := -1
var _first_decision_time := -1.0
var _last_decision_time := -1.0


func _ready() -> void:
	super._ready()
	Engine.physics_ticks_per_second = physics_rate


func _think(delta: float) -> void:
	_tick += 1
	move_dir = Vector2.ZERO
	if player == null:
		return
	var game_time := _tick * delta
	if auto_drive:
		if _switch_tick < 0:
			Input.action_press("move_left")
		else:
			Input.action_release("move_left")
	if _entered_tick < 0 and global_position.distance_to(player.global_position) <= SIGHT_RANGE:
		_entered_tick = _tick
		print("YunqiZ within %d px at physics tick %d (t = %.4f s)" % [int(SIGHT_RANGE), _tick, game_time])
	# The decision clock.
	_acc += delta
	while _acc >= decision_tick - 1e-9:
		_acc -= decision_tick
		decisions += 1
		if _first_decision_time < 0.0:
			_first_decision_time = game_time
		_last_decision_time = game_time
		sees = can_see(player)
		if sees and _switch_tick < 0:
			_switch_tick = _tick
			print("PATROL -> CHASE at physics tick %d (t = %.4f s), %d ticks after entry; %d decisions, mean interval %.4f s" % [
				_tick, game_time, _tick - _entered_tick, decisions,
				(_last_decision_time - _first_decision_time) / maxf(1.0, decisions - 1)])
	if sees:
		aim_angle = (player.global_position - global_position).angle()


func _draw() -> void:
	super._draw()
	draw_string(ThemeDB.fallback_font, Vector2(-40, -28), "CHASE" if sees else "PATROL", HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
