extends "res://scripts/tank.gd"
## E1: an enemy tank that looks for YunqiZ. It stands still. On every decision tick (0.1 s of game
## time, summed from the physics delta) it asks can_see(player) and stores the answer in `sees`.
## The scene draws the answer: a green line when it sees YunqiZ, a red line when it does not.
##
## You write can_see() at the bottom of this file. Everything above it is given.

const SIGHT_RANGE := 420.0       # px, the game's SIGHT_RANGE (CHANGE-BRIEF §4.1)
const DECISION_TICK := 0.1       # s

@export var player_path := NodePath("../YunqiZ")

var player = null                # YunqiZ
var sees := false                # the answer of the last decision tick (read it, do not write it)
var decisions := 0               # how many decision ticks have run
var _acc := 0.0


func _ready() -> void:
	super._ready()
	color = Color(0.5, 0.5, 0.5)
	player = get_node_or_null(player_path)


func _think(delta: float) -> void:
	move_dir = Vector2.ZERO
	if player == null:
		return
	# The decision clock: keep the leftover time (acc -= tick), never throw it away (acc = 0).
	_acc += delta
	while _acc >= DECISION_TICK - 1e-9:
		_acc -= DECISION_TICK
		decisions += 1
		sees = can_see(player)
	if sees:
		aim_angle = (player.global_position - global_position).angle()


func _draw() -> void:
	super._draw()
	if player != null:
		var line_color := Color(0.2, 0.85, 0.3) if sees else Color(0.9, 0.2, 0.2)
		draw_line(Vector2.ZERO, to_local(player.global_position), line_color, 2.0)
		draw_arc(Vector2.ZERO, SIGHT_RANGE, 0.0, TAU, 96, Color(1, 1, 1, 0.25), 1.0)


# ======================================================================== E1: your code
## True when `target` is within SIGHT_RANGE and nothing stands between this tank and it.
## 1. Distance first: it is cheap, and a target out of range is never seen.
## 2. Then one ray from this tank to the target, on collision mask 1 | 2 (walls and tanks),
##    with this tank's own RID in the exclude list.
## 3. Seen only if the first thing the ray hits is the target itself.
## A Godot 4 ray ignores the body it starts inside (hit_from_inside = false by default), so here
## the exclude list is not what stops it hitting this tank; it is kept for rays that start outside the body (e.g. a muzzle).
func can_see(target) -> bool:
	if global_position.distance_to(target.global_position) > SIGHT_RANGE:
		return false
	# create(from, to, collision_mask, exclude): where the ray starts, where it ends, which layers it
	# can hit, and which bodies (by RID) it must ignore.
	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position, 1 | 2, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	# An empty Dictionary means the ray hit nothing.
	return not hit.is_empty() and hit.collider == target
