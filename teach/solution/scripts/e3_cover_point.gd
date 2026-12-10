extends "res://scripts/tank.gd"
## E3: the enemy that hides. This tank is always in TAKE_COVER. On every decision tick (0.1 s) it
## asks cover_point(self, player, covers) where to hide, stores the answer in `point`, and every
## physics tick it drives toward that point and stops within ARRIVE_DIST of it. The point is picked
## again on every decision tick, so it follows YunqiZ and drops a wall the moment it breaks.
##
## You write cover_point() at the bottom of this file. Everything above it is given.

const COVER_OFFSET := 44.0       # px from the wall's centre to the hiding point (CHANGE-BRIEF §4.1)
const ARRIVE_DIST := 16.0        # px: close enough, stop
const DECISION_TICK := 0.1       # s

@export var player_path := NodePath("../YunqiZ")

var player = null
var point := Vector2.ZERO        # the cover point of the last decision tick (read it, do not write it)
var decisions := 0
var _acc := 0.0


func _ready() -> void:
	super._ready()
	color = Color(0.5, 0.5, 0.5)
	player = get_node_or_null(player_path)


func _think(delta: float) -> void:
	move_dir = Vector2.ZERO
	if player == null:
		return
	_acc += delta
	while _acc >= DECISION_TICK - 1e-9:
		_acc -= DECISION_TICK
		decisions += 1
		# Every wall in the scene. Each has a global_position and a stage (2 = broken).
		var covers := get_tree().get_nodes_in_group("covers")
		point = cover_point(self, player, covers)
	var to := point - global_position
	if to.length() > ARRIVE_DIST:
		move_dir = to.normalized()
	aim_angle = (player.global_position - global_position).angle()


func _draw() -> void:
	super._draw()
	# The chosen point as a cross.
	var p := to_local(point)
	var c := Color(1, 0.9, 0.2)
	draw_line(p + Vector2(-8, -8), p + Vector2(8, 8), c, 2.0)
	draw_line(p + Vector2(-8, 8), p + Vector2(8, -8), c, 2.0)


# ======================================================================== E3: your code
## The point to hide at: behind the nearest wall that is still standing, on the side away from the
## player.
## 1. Among the covers with stage < 2, take the one nearest the tank. Skip broken walls (stage 2):
##    they no longer stop a shell.
## 2. From that wall, step COVER_OFFSET px further along the direction from the player to the wall,
##    i.e. along (cover - player), not (player - cover).
func cover_point(tank, player, covers) -> Vector2:
	var best = null
	var best_d := INF
	for c in covers:
		if c.stage >= 2:
			continue
		var d: float = tank.global_position.distance_squared_to(c.global_position)
		if d < best_d:
			best_d = d
			best = c
	if best == null:
		return tank.global_position   # nowhere to hide: stay where you are
	var cp: Vector2 = best.global_position
	return cp + (cp - player.global_position).normalized() * COVER_OFFSET
