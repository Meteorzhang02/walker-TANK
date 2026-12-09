extends SceneTree
## A9 rule R7 (CHANGE-BRIEF.md §4.4, §4.1 priority 0, R2 items 3 and 7): with YunqiZ dead,
## target == null or the level won, the tank stops and does not fire.
## Run: bash scripts/run-test.sh test_ai_r7_stop.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): a fresh scenes/main.tscn per case, ai_seed set before
## it enters the tree, YunqiZ and e0 placed before the first tick; afterwards YunqiZ moves only by
## Input.parse_input_event. Every direct write is labelled "SETUP:". The test reads e0.state, move_dir,
## reload_left, aim_angle, positions and the A7 weapon state (press = _weapon FIRING with _fire_ticks
## == 0, as test_ai_pin.gd).
##
## Six cases: each of the three conditions applied while e0 is in CHASE and while it is in ATTACK.
## The condition is applied at sample k_c, chosen as the first sample (k >= 30) with e0 in the wanted
## state and 0 < reload_left <= 3 ticks: e0 is about to be able to fire, so "does not fire" is not
## vacuous. The conditions are reached through the game:
##   dead  - YunqiZ.take_damage(100000), the game API, as a shell would (brief R5);
##   null  - e0.target = null (as test_pins.gd line 73 and test_ai_pin.gd P1);
##   won   - main.remaining = 1; main._on_enemy_destroyed(null) (brief R2 item 3, test_sound_triggers.gd 84-87).
## The condition is written at the physics_frame that starts tick k_c + 1, before e0's tick runs.
## After it, for 1.5 s (under main.gd's 2 s respawn): move_dir == 0 and position == the position at
## k_c on every tick; no press; a fired signal is allowed only from a press made at or before k_c
## (tank.gd line 165 finishes a committed shot).
##
## CHASE is held by input: YunqiZ drives right while e0 is closer than 360 px, so e0 keeps chasing
## between 300 and 420 px on the open row y = 440.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")
const TankScript := preload("res://scripts/tank.gd")

const SEED := 9107
const ROW_Y := 440.0
const KEEP_DIST := 360.0
const RECORD_S := 1.5

var passed := 0
var failed := 0
var rate := 60
var dperiod := 6
var fire_delay := 2


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", name, (" | " + detail) if detail != "" else ""])
	if ok:
		passed += 1
	else:
		failed += 1


func _info(text: String) -> void:
	print("INFO  " + text)


func _ticks(seconds: float) -> int:
	return roundi(seconds * rate)


func _sname(s: int) -> String:
	return FSM.State.keys()[s]


func _inject(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0
	Input.parse_input_event(ev)


func _release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "fire"]:
		_inject(a, false)


func _ray_first(e: Node, target: Node) -> Object:
	var q := PhysicsRayQueryParameters2D.create(e.global_position, target.global_position, 1 | 2, [e.get_rid()])
	var hit: Dictionary = e.get_world_2d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else hit.collider


func _sample(main: Node, e: Node) -> Dictionary:
	var p = main.player
	var to_t: Vector2 = p.global_position - e.global_position
	var first = _ray_first(e, p)
	return {
		"k": roundi(e._t * rate),
		"state": e.state,
		"pos": e.global_position,
		"move": e.move_dir,
		"ppos": p.global_position,
		"dist": to_t.length(),
		"sees": first == p,
		"press": e._weapon == e.Weapon.FIRING and e._fire_ticks == 0,
		"reload": e.reload_left,
		"off": absf(wrapf(e.aim_angle - to_t.angle(), -PI, PI)),
	}


func _new_main(e0_pos: Vector2, player_pos: Vector2) -> Node:
	var main = load("res://scenes/main.tscn").instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null           # SETUP: e1, e2 are bodies only; the guard holds them still (as test_ai_pin.gd)
	main.player.global_position = player_pos    # SETUP: YunqiZ placed before the first tick (brief §4.3)
	e0.global_position = e0_pos                 # SETUP: e0 placed before the first tick
	e0.arena = Rect2(e0_pos, Vector2.ZERO)      # SETUP (brief R2 item 3): PATROL holds e0 still before the first decision
	return main


func _free(main: Node) -> void:
	_release_all()
	# Let main's respawn coroutine finish before main is freed (as test_ai_pin.gd P2).
	var wait := 0
	while main.player.is_dead and wait < _ticks(4.0):
		await physics_frame
		wait += 1
	main.queue_free()
	await process_frame
	await process_frame


func _case(want_state: int, cond: String) -> void:
	var tag := "R7 %s from %s:" % [cond, _sname(want_state)]
	var chase := want_state == FSM.State.CHASE
	var e0_pos := Vector2(100, ROW_Y) if chase else Vector2(500, ROW_Y)
	var p_pos := Vector2(100 + 380, ROW_Y) if chase else Vector2(700, ROW_Y)
	var main = _new_main(e0_pos, p_pos)
	var e0 = main.enemies[0]
	var fired := []
	e0.fired.connect(func(_tank): fired.append(roundi(e0._t * rate)))
	var s := []
	var holding := false
	var k_c := -1
	var ready_max: float = 3.0 / rate
	# ---- Before the condition: reach the wanted state with the reload nearly done (8 s at most) ----
	for i in _ticks(8.0):
		await physics_frame
		var x := _sample(main, e0)
		s.append(x)
		if chase:
			if x.dist < KEEP_DIST and not holding:
				_inject("move_right", true)
				holding = true
			elif x.dist >= KEEP_DIST and holding:
				_inject("move_right", false)
				holding = false
		if x.k >= 30 and x.state == want_state and x.reload > 0.0 and x.reload <= ready_max:
			k_c = x.k
			break
	if holding:
		_inject("move_right", false)
	_check("%s precondition: e0 in %s with 0 < reload_left <= 3 ticks at some k >= 30" % [tag, _sname(want_state)], k_c >= 0,
		"expected such a tick within 8 s, none (last state %s, reload %.3f)" % [_sname(s[-1].state), s[-1].reload])
	if k_c < 0:
		await _free(main)
		return
	if chase:
		_check("%s precondition: e0 moving at k_c" % tag, s[-1].move != Vector2.ZERO, "expected move_dir != 0, got %s" % str(s[-1].move))
	# ---- The condition, before tick k_c + 1 ----
	match cond:
		"dead":
			main.player.take_damage(100000)     # SETUP: R7 condition through the game API (as a shell would)
		"null":
			e0.target = null                    # SETUP: R7 condition (as test_ai_pin.gd P1)
		"won":
			main.remaining = 1                  # SETUP (brief R2 item 3, as test_sound_triggers.gd lines 84-87): reach level_won
			main._on_enemy_destroyed(null)      # SETUP: same
	var cond_ok: bool
	match cond:
		"dead":
			cond_ok = main.player.is_dead
		"null":
			cond_ok = e0.target == null
		_:
			cond_ok = main.level_won
	_check("%s condition holds before tick k_c + 1 = %d" % [tag, k_c + 1], cond_ok)
	var pos_c: Vector2 = s[-1].pos
	var n_before := s.size()
	# ---- After: 1.5 s ----
	for i in _ticks(RECORD_S):
		await physics_frame
		s.append(_sample(main, e0))
	var after := s.slice(n_before)
	var seq_ok: bool = s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			seq_ok = false
	_check("%s sampler: one sample per physics tick, k = 0..%d" % [tag, s.size() - 1], seq_ok,
		"first k=%d last k=%d" % [s[0].k, s[-1].k])
	var move_bad := []
	var pos_bad := []
	var presses := []
	var ready := 0
	for x in after:
		if x.move != Vector2.ZERO:
			move_bad.append("k=%d %s" % [x.k, str(x.move)])
		if x.pos != pos_c:
			pos_bad.append("k=%d %s" % [x.k, str(x.pos)])
		if x.press:
			presses.append(x.k)
		if x.reload <= 0.0 and x.dist < FSM.FIRE_RANGE and x.off < FSM.AIM_TOLERANCE and x.sees:
			ready += 1
	_check("%s move_dir == 0 on every tick after k_c (%d ticks)" % [tag, after.size()], move_bad.is_empty(),
		"expected ZERO, got %s" % str(move_bad.slice(0, 5)))
	_check("%s position constant at its k_c value %s on every tick after k_c" % [tag, str(pos_c)], pos_bad.is_empty(),
		"expected %s, got %s" % [str(pos_c), str(pos_bad.slice(0, 5))])
	_check("%s no press after k_c" % tag, presses.is_empty(), "expected none, got k=%s" % str(presses))
	var late_fired := []
	for f in fired:
		if f - fire_delay > k_c:
			late_fired.append(f)
	_check("%s no fired signal from a press after k_c" % tag, late_fired.is_empty(),
		"expected fired only from presses <= k_c=%d, got fired k=%s (all fired %s)" % [k_c, str(late_fired), str(fired)])
	_check("%s not vacuous: after k_c there are ticks where only the guard stops a shot (reloaded, < 700 px, aimed, seen)" % tag,
		ready > 0, "expected > 0 such ticks, got %d" % ready)
	_info("%s k_c=%d, ticks after with the other fire conditions met: %d, fired %s" % [tag, k_c, ready, str(fired)])
	await _free(main)


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(FSM.DECISION_TICK * rate)
	fire_delay = roundi(TankScript.SHOOT_ACTIVE_FRAME * rate / TankScript.SHOOT_FPS)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d ticks, fired %d ticks after the press" % [
		rate, Engine.max_fps, dperiod, fire_delay])
	for st in [FSM.State.CHASE, FSM.State.ATTACK]:
		for cond in ["dead", "null", "won"]:
			await _case(st, cond)
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
