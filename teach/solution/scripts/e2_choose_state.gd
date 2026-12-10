extends "res://scripts/tank.gd"
## E2: the enemy that decides. It stands still, so you can watch its state (the label above it)
## while you drive YunqiZ around with WASD. On every decision tick (0.1 s) it fills in a
## Perception dictionary with what it knows, then asks choose_state(p) which state to be in.
##
## You write choose_state() at the bottom of this file. Everything above it is given.

## The same states as the game's scripts/ai/enemy_fsm.gd.
enum State { PATROL, CHASE, ATTACK, TAKE_COVER }

# The game's numbers (CHANGE-BRIEF §4.1).
const ATTACK_RANGE := 300.0          # px: enter ATTACK at or inside this
const ATTACK_RANGE_EXIT := 340.0     # px: once in ATTACK, stay until beyond this (hysteresis)
const SIGHT_RANGE := 420.0           # px: YunqiZ can be seen at or inside this
const SIGHT_RANGE_EXIT := 480.0      # px: while in CHASE or ATTACK, he stays seen out to this
const LOSE_TIME := 2.0               # s: CHASE holds this long after YunqiZ was last seen
const COVER_HEALTH_RATIO := 0.4      # take cover at or below 40 % health
const DECISION_TICK := 0.1           # s

@export var player_path := NodePath("../YunqiZ")

var player = null
## The current state, read-only (the label and the check read it).
var state: State:
	get:
		return _state
	set(_v):
		push_error("state is read-only")
var decisions := 0
var _state: State = State.PATROL
var _acc := 0.0
var _last_seen := -1000000           # decision tick YunqiZ was last seen on


func _ready() -> void:
	super._ready()
	color = Color(0.5, 0.5, 0.5)
	player = get_node_or_null(player_path)


func _think(delta: float) -> void:
	move_dir = Vector2.ZERO
	if player == null or player.is_dead:
		return
	_acc += delta
	while _acc >= DECISION_TICK - 1e-9:
		_acc -= DECISION_TICK
		_decision_tick()
	aim_angle = (player.global_position - global_position).angle()


## Perception, then decision. Given code.
func _decision_tick() -> void:
	decisions += 1
	var distance: float = global_position.distance_to(player.global_position)
	var engaged := _state == State.CHASE or _state == State.ATTACK
	# This yard has no wall between the tank and YunqiZ, so line of sight is the range test alone.
	# In the game, this is where E1's can_see() casts its ray.
	var seen := distance <= (SIGHT_RANGE_EXIT if engaged else SIGHT_RANGE)
	if seen:
		_last_seen = decisions
	var cover_available := false
	for c in get_tree().get_nodes_in_group("covers"):
		if c.stage < 2:
			cover_available = true
	var p := {
		"distance": distance,                                  # px from this tank to YunqiZ
		"can_see": seen,                                       # sees YunqiZ within the sight range above
		"health_ratio": float(health) / float(max_health),     # 1.0 = full health
		"cover_available": cover_available,                    # at least one wall with stage < 2
		"state": _state,                                       # the state before this decision
		"seen_ago": (decisions - _last_seen) * DECISION_TICK,  # s since YunqiZ was last seen (0 = now)
	}
	_state = choose_state(p)
	queue_redraw()


func _draw() -> void:
	super._draw()
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(-40, -28), State.keys()[_state], HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	draw_arc(Vector2.ZERO, SIGHT_RANGE, 0.0, TAU, 96, Color(1, 1, 1, 0.25), 1.0)
	draw_arc(Vector2.ZERO, ATTACK_RANGE, 0.0, TAU, 96, Color(1, 0.4, 0.3, 0.3), 1.0)


# ======================================================================== E2: your code
## Return the state for this decision tick. The rules are checked in priority order and the first
## one that holds wins:
##   1. hurt (health_ratio <= 0.4) and a standing wall exists      -> TAKE_COVER
##   2. sees YunqiZ and distance <= 300 px (340 px if already in ATTACK) -> ATTACK
##   3. sees YunqiZ, or was in CHASE/ATTACK and saw him less than 2 s ago -> CHASE
##   4. otherwise                                                   -> PATROL
## A hurt tank must be able to run before it is allowed to fire, so rule 1 comes first.
func choose_state(p: Dictionary) -> State:
	if p.health_ratio <= COVER_HEALTH_RATIO and p.cover_available:
		return State.TAKE_COVER
	# Hysteresis: the exit range is wider than the entry range, so YunqiZ standing near 300 px does
	# not flip the tank between ATTACK and CHASE on every tick.
	var attack_range := ATTACK_RANGE_EXIT if p.state == State.ATTACK else ATTACK_RANGE
	if p.can_see and p.distance <= attack_range:
		return State.ATTACK
	var engaged: bool = p.state == State.CHASE or p.state == State.ATTACK
	if p.can_see or (engaged and p.seen_ago < LOSE_TIME):
		return State.CHASE
	return State.PATROL
