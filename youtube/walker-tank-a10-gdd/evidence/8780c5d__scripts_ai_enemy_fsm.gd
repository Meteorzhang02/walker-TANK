extends RefCounted
## A9: the finite state machine that decides for one enemy tank (CHANGE-BRIEF.md §4.1, §4.2, R1, R2).
## Created by enemy.gd _ready(). enemy.gd _think() runs the priority-0 guard first, on every physics
## tick (brief R2 item 7), and calls tick() only when the guard lets it through.
##
## Clock: perception and transitions run on a 0.1 s decision tick accumulated from the physics delta
## (`_acc -= DECISION_TICK`, never `_acc = 0`). Steering, aiming and firing run on every physics tick.
##
## One authority (brief R9 + R2 item 8): this script writes only its own fields and its tank's
## move_dir, aim_angle and reload_left, and it calls only try_fire(). It reads target, world, health,
## the covers group and its tank's slide collisions, and it casts ray queries. It never writes YunqiZ,
## a cover, world or health.
##
## Blocked (brief R5 item 2, rule R11): move_dir non-zero and moved less than 2 px over the last 0.5 s.
## Read on the decision tick. Blocked in CHASE: detour past the nearer end of the blocking wall (as
## R2 item 5). Blocked in PATROL: a new waypoint.

enum State { PATROL, CHASE, ATTACK, TAKE_COVER }

# Brief §4.1.
const ATTACK_RANGE := 300.0
const ATTACK_RANGE_EXIT := 340.0     # hysteresis: while in ATTACK
const SIGHT_RANGE := 420.0
const SIGHT_RANGE_EXIT := 480.0      # hysteresis: while in CHASE or ATTACK (R1 item 6)
const LOSE_TIME := 2.0
const COVER_HEALTH_RATIO := 0.4
const COVER_OFFSET := 44.0
const ARRIVE_DIST := 16.0
# Brief R2 item 5: detour point, past the nearer end of the wall along its long axis.
const DETOUR_PAST_END := 56.0
# Brief §4.2 and R2 item 2.
const DECISION_TICK := 0.1
const DECISION_EPS := 1e-9
# Today's enemy.gd values (lines 23-33 before A9), kept unchanged.
const WP_REACHED := 12.0
const TURN_RATE := 3.0
const FIRE_RANGE := 700.0
const AIM_TOLERANCE := 0.15
# LOSE_TIME counted in whole decision ticks, so the switch tick does not depend on float rounding.
const LOSE_DECISIONS := 20           # = LOSE_TIME / DECISION_TICK
# Brief R5 item 2: blocked = move_dir non-zero and moved less than BLOCK_DIST over the last BLOCK_WINDOW.
const BLOCK_DIST := 2.0
const BLOCK_WINDOW := 0.5

## Read-only views for the debug draw and tests (brief R2 item 8). Writing them is an error.
var state: State:
	get:
		return _state
	set(_v):
		push_error("enemy_fsm.state is read-only")
## Line of sight to YunqiZ as of the last decision tick (within the current sight range).
var sees: bool:
	get:
		return _sees
	set(_v):
		push_error("enemy_fsm.sees is read-only")
## The cover point picked on the last decision tick; meaningful only while has_cover is true.
var cover_point: Vector2:
	get:
		return _cover_point
	set(_v):
		push_error("enemy_fsm.cover_point is read-only")
var has_cover: bool:
	get:
		return _cover != null
	set(_v):
		push_error("enemy_fsm.has_cover is read-only")

var tank = null                      # the enemy this FSM decides for (enemy.gd)
var _state: State = State.PATROL
var _sees := false
var _acc := 0.0
var _decisions := 0                  # decision ticks run so far
var _last_seen_decision := -1000000  # decision tick YunqiZ was last seen on
var _seen_once := false
var _last_seen_pos := Vector2.ZERO
var _cover = null                    # chosen cover node (stage < 2), or null
var _cover_point := Vector2.ZERO
var _detour := false                 # steering to a wall's end first (TAKE_COVER: R2 item 5; CHASE: R5 item 2)
var _detour_point := Vector2.ZERO
var _wp := Vector2.ZERO              # PATROL waypoint (today's wander)
var _wp_left := 0.0
var _clock := 0.0                    # game time summed from the physics delta passed to tick()
var _trail := []                     # [time, position] once per tick(); the oldest is the newest >= BLOCK_WINDOW old


func _init(owner_tank) -> void:
	tank = owner_tank


## Called by enemy.gd _think() after the guard, every physics tick.
func tick(delta: float) -> void:
	_clock += delta
	_trail.append([_clock, tank.global_position])
	while _trail.size() >= 2 and _clock - _trail[1][0] >= BLOCK_WINDOW - DECISION_EPS:
		_trail.pop_front()
	_acc += delta
	while _acc >= DECISION_TICK - DECISION_EPS:
		_acc -= DECISION_TICK
		_decide()
	_act(delta)


# ---------------------------------------------------------------- decision (0.1 s tick)

func _decide() -> void:
	_decisions += 1
	var me: Vector2 = tank.global_position
	var tp: Vector2 = tank.target.global_position
	var dist := me.distance_to(tp)
	# Perception. "Seen" uses the exit range while in CHASE or ATTACK (R1 item 6).
	var engaged := _state == State.CHASE or _state == State.ATTACK
	var sight_range := SIGHT_RANGE_EXIT if engaged else SIGHT_RANGE
	_sees = dist <= sight_range and tank._has_line_of_sight()
	if _sees:
		_last_seen_decision = _decisions
		_last_seen_pos = tp
		_seen_once = true
	_pick_cover(me, tp)
	# Priority table, first rule that holds wins (brief §4.1; priority 0 is enemy.gd's guard).
	var attack_range := ATTACK_RANGE_EXIT if _state == State.ATTACK else ATTACK_RANGE
	var next: State
	if tank.health <= COVER_HEALTH_RATIO * tank.max_health and _cover != null:
		next = State.TAKE_COVER
	elif _sees and dist <= attack_range:
		next = State.ATTACK
	# Brief R3 item 1: ATTACK that loses sight goes to CHASE (not PATROL), LOSE_TIME running from the
	# last decision tick YunqiZ was seen on, the same hold as CHASE.
	elif _sees or (engaged and _decisions - _last_seen_decision < LOSE_DECISIONS):
		next = State.CHASE
	else:
		next = State.PATROL
	var prev := _state
	_state = next
	# Brief R5 item 2 (rule R11). Blocked is read on the decision tick, like the rest of perception.
	var blocked := _is_blocked()
	match _state:
		State.TAKE_COVER:
			_plan_cover_path(me)
		State.CHASE:
			if prev != State.CHASE:
				_detour = false
			# A blocked tank in CHASE takes the R2 item 5 detour around the wall that blocks it.
			if blocked:
				var wall = _blocking_wall(me, _last_seen_pos)
				if wall != null:
					_set_detour(wall, me)
		State.PATROL:
			_detour = false
			# A blocked tank in PATROL picks a new waypoint (on the next _wander, same seeded RNG).
			if blocked:
				_wp_left = 0.0
		_:
			_detour = false


## Nearest cover with stage < 2 to the tank; the point on its far side from YunqiZ (brief §4.1).
func _pick_cover(me: Vector2, tp: Vector2) -> void:
	_cover = null
	var best := INF
	for c in tank.get_tree().get_nodes_in_group("covers"):
		if not is_instance_valid(c) or c.stage >= 2:
			continue
		var d: float = me.distance_squared_to(c.global_position)
		if d < best:
			best = d
			_cover = c
	if _cover != null:
		var cp: Vector2 = _cover.global_position
		_cover_point = cp + (cp - tp).normalized() * COVER_OFFSET


## Brief R2 item 5: if the straight line to the cover point runs into the chosen wall, steer first to
## the nearer end of the wall, DETOUR_PAST_END px past the end along its long axis (_set_detour).
func _plan_cover_path(me: Vector2) -> void:
	_detour = false
	var q := PhysicsRayQueryParameters2D.create(me, _cover_point, 1, [tank.get_rid()])
	var hit: Dictionary = tank.get_world_2d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit.collider != _cover:
		return
	_set_detour(_cover, me)


## The detour point of brief R2 item 5: the nearer end of `wall`, DETOUR_PAST_END px past the end along
## its long axis. Used by TAKE_COVER (R2 item 5) and by a blocked CHASE (R5 item 2).
func _set_detour(wall, me: Vector2) -> void:
	var size: Vector2 = wall.shape.shape.size
	var axis := Vector2.RIGHT if size.x >= size.y else Vector2.DOWN
	axis = axis.rotated(wall.global_rotation)
	var half_len := maxf(size.x, size.y) * 0.5
	var cp: Vector2 = wall.global_position
	var side := 1.0 if (me - cp).dot(axis) >= 0.0 else -1.0
	_detour_point = cp + axis * side * (half_len + DETOUR_PAST_END)
	_detour = true


## Brief R5 item 2: move_dir is non-zero and the tank moved less than BLOCK_DIST over the last
## BLOCK_WINDOW of game time.
func _is_blocked() -> bool:
	if tank.move_dir == Vector2.ZERO or _trail.is_empty():
		return false
	if _clock - _trail[0][0] < BLOCK_WINDOW - DECISION_EPS:
		return false
	return tank.global_position.distance_to(_trail[0][1]) < BLOCK_DIST


## The standing wall that blocks the tank: the cover it pressed against on its last move (read from the
## tank's own slide collisions), else the first cover on a ray toward `goal`. null if neither is a cover.
func _blocking_wall(me: Vector2, goal: Vector2):
	for i in tank.get_slide_collision_count():
		var c = tank.get_slide_collision(i).get_collider()
		if c != null and c.is_in_group("covers") and c.stage < 2:
			return c
	var q := PhysicsRayQueryParameters2D.create(me, goal, 1, [tank.get_rid()])
	var hit: Dictionary = tank.get_world_2d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and hit.collider != null and hit.collider.is_in_group("covers") and hit.collider.stage < 2:
		return hit.collider
	return null


# ---------------------------------------------------------------- behaviour (every physics tick)

func _act(delta: float) -> void:
	var me: Vector2 = tank.global_position
	var tp: Vector2 = tank.target.global_position
	match _state:
		State.PATROL:
			_wander(delta)
			# R2 item 6: turret toward the movement direction at today's rate; kept while stopped.
			if tank.move_dir != Vector2.ZERO:
				_turn_to(tank.move_dir.angle(), delta)
		State.CHASE:
			# Drive to the last seen position; stop there (R2 item 6). After a block, first to the
			# detour point past the wall's end (R5 item 2), then on.
			if _detour and me.distance_to(_detour_point) <= ARRIVE_DIST:
				_detour = false
			if _detour:
				tank.move_dir = (_detour_point - me).normalized()
			else:
				var to := _last_seen_pos - me
				tank.move_dir = to.normalized() if to.length() > WP_REACHED else Vector2.ZERO
			_aim_at(tp if _sees else _last_seen_pos, delta)
			_fire_rule()
		State.ATTACK:
			tank.move_dir = Vector2.ZERO
			_aim_at(tp, delta)
			_fire_rule()
		State.TAKE_COVER:
			if _detour and me.distance_to(_detour_point) <= ARRIVE_DIST:
				_detour = false
			var goal := _detour_point if _detour else _cover_point
			var to := goal - me
			tank.move_dir = to.normalized() if to.length() > ARRIVE_DIST else Vector2.ZERO
			if _sees:
				_aim_at(tp, delta)
			elif _seen_once:
				_aim_at(_last_seen_pos, delta)
			_fire_rule()


## Today's waypoint wander (enemy.gd lines 22-27 before A9), unchanged, on the tank's (seeded) RNG.
func _wander(delta: float) -> void:
	var arena: Rect2 = tank.arena
	_wp_left -= delta
	if _wp_left <= 0.0 or tank.global_position.distance_to(_wp) < WP_REACHED:
		_wp = Vector2(tank._rng.randf_range(arena.position.x, arena.end.x), tank._rng.randf_range(arena.position.y, arena.end.y))
		_wp_left = tank._rng.randf_range(2.0, 4.0)
	var to_wp: Vector2 = _wp - tank.global_position
	tank.move_dir = to_wp.normalized() if to_wp.length() > WP_REACHED else Vector2.ZERO


func _aim_at(point: Vector2, delta: float) -> void:
	var to: Vector2 = point - tank.global_position
	if to.length_squared() > 1e-6:
		_turn_to(to.angle(), delta)


## Today's turret rate (enemy.gd line 29 before A9).
func _turn_to(angle: float, delta: float) -> void:
	tank.aim_angle = lerp_angle(tank.aim_angle, angle, clampf(delta * TURN_RATE, 0.0, 1.0))


## Today's fire rule (enemy.gd lines 30-33 before A9), unchanged. Not called in PATROL.
func _fire_rule() -> void:
	var to_target: Vector2 = tank.target.global_position - tank.global_position
	var off := absf(wrapf(tank.aim_angle - to_target.angle(), -PI, PI))
	if tank.reload_left <= 0.0 and to_target.length() < FIRE_RANGE and off < AIM_TOLERANCE and tank._has_line_of_sight():
		if tank.try_fire():
			tank.reload_left = tank.reload_time + tank._rng.randf_range(0.0, 1.0)
