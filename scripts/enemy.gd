extends "res://scripts/tank.gd"
## Enemy tank. A9: a finite state machine (scripts/ai/enemy_fsm.gd) decides what it does: patrol,
## chase, attack or take cover (CHANGE-BRIEF.md §4). Uses the YunqiZ sprites tinted grey (code, not a
## separate asset).

const EnemyFSM := preload("res://scripts/ai/enemy_fsm.gd")

var target = null
var arena := Rect2(90, 90, 1100, 540)
var rng_seed := -1                   # -1: randomized (the game); any other value: seeded (tests), brief §4.3
var fsm: EnemyFSM = null
## The FSM state, read-only (for the debug view and tests, brief R2 item 8).
var state: int:
	get:
		return fsm.state if fsm != null else EnemyFSM.State.PATROL
	set(_v):
		push_error("enemy.state is read-only")
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	super._ready()
	if rng_seed == -1:
		_rng.randomize()
	else:
		_rng.seed = rng_seed
	reload_left = _rng.randf_range(1.5, 3.0)
	fsm = EnemyFSM.new(self)


func _think(delta: float) -> void:
	if target == null or target.is_dead or world == null or world.level_won:
		move_dir = Vector2.ZERO
		return
	fsm.tick(delta)


func _has_line_of_sight() -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position, target.global_position, 1 | 2, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	return not hit.is_empty() and hit.collider == target


func _play_fire_sound() -> void:
	world.audio.play("fire", -6.0, 0.85, "enemy_fire")


func _play_hit_sound() -> void:
	world.audio.play("player_hit", -8.0, 0.8, "enemy_hit")
