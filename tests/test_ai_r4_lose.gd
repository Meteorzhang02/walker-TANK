extends SceneTree
## A9 rule R4 (CHANGE-BRIEF.md §4.4, R1 item 6, R3 item 1): in CHASE, after LOSE_TIME (2.0 s) without
## line of sight the tank returns to PATROL, at 2.0 s +- one decision tick (plus the input delay).
## Run: bash scripts/run-test.sh test_ai_r4_lose.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): a fresh scenes/main.tscn per case, ai_seed set before
## it enters the tree, YunqiZ and e0 placed before the first tick; afterwards YunqiZ moves only by
## Input.parse_input_event. Every direct write is labelled "SETUP:". The test reads e0.state and
## positions only. Line of sight is the test's own ray (mask 1 | 2, e0's own RID excluded).
##
## "Seen" while engaged (R1 item 6): distance <= SIGHT_RANGE_EXIT (480 px) and the ray reaches YunqiZ.
## last_seen = the last sample before the return to PATROL on which YunqiZ was seen by that rule.
## Tolerance: |patrol_k - last_seen - LOSE_TIME * rate| <= one decision tick + measured input delay.
##
## Case A (range): CHASE at 390 px on an open row; YunqiZ (110 px/s) outruns e0 (70 px/s) beyond 480.
## Case B (wall):  CHASE at 374 px; YunqiZ drives behind the cover at (560, 370) and parks within 480.
## Case C (ATTACK, brief R3 item 1): ATTACK at 291 px; YunqiZ drives behind the same cover. ATTACK that
##   loses sight must go to CHASE, not PATROL, and then to PATROL after LOSE_TIME.
## Each case checks its precondition on every tick from last_seen + 1 to the switch: in A the ray stays
## clear and the distance > 480; in B and C a cover is the first ray hit and the distance <= 480.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const SEED := 9104

var passed := 0
var failed := 0
var rate := 60
var dperiod := 6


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
	var first = _ray_first(e, p)
	return {
		"k": roundi(e._t * rate),
		"state": e.state,
		"pos": e.global_position,
		"ppos": p.global_position,
		"pdead": p.is_dead,
		"dist": e.global_position.distance_to(p.global_position),
		"sees": first == p,
		"cover_first": first != null and first.is_in_group("covers"),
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


func _free(node: Node) -> void:
	_release_all()
	node.queue_free()
	await process_frame
	await process_frame


## One case. YunqiZ is driven by `action` from tick 1; the action is released once his x passes
## `stop_x` (moving left) or never (stop_x = NAN). Runs until 0.5 s after e0 is back in PATROL, 10 s max.
func _case(tag: String, e0_pos: Vector2, p_pos: Vector2, action: String, stop_x: float, by_wall: bool, expect: Array) -> void:
	var main = _new_main(e0_pos, p_pos)
	var e0 = main.enemies[0]
	var s := []
	var inj_k := -1
	var delay := -1
	var held := true
	var engaged := false
	var patrol_k := -1
	for i in _ticks(10.0):
		await physics_frame
		var x := _sample(main, e0)
		s.append(x)
		if i == 0:
			_inject(action, true)
			inj_k = x.k
		elif delay < 0 and x.ppos != s[-2].ppos:
			delay = x.k - (inj_k + 1)
		if held and not is_nan(stop_x) and x.ppos.x <= stop_x:
			_inject(action, false)
			held = false
		if x.state != FSM.State.PATROL:
			engaged = true
		elif engaged and patrol_k < 0:
			patrol_k = x.k
		if patrol_k >= 0 and x.k >= patrol_k + _ticks(0.5):
			break
	_release_all()

	var seq_ok: bool = s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			seq_ok = false
	_check("%s sampler: one sample per physics tick, k = 0..%d" % [tag, s.size() - 1], seq_ok,
		"first k=%d last k=%d" % [s[0].k, s[-1].k])
	_check("%s input delay measured" % tag, delay >= 0, "expected YunqiZ to move after the injected %s, delay=%d" % [action, delay])
	var dead := false
	for x in s:
		if x.pdead:
			dead = true
	_check("%s precondition: YunqiZ alive on every tick" % tag, not dead)

	# Compressed state sequence.
	var seq := []
	var changes := []                           # [k, state] at each change
	for x in s:
		if seq.is_empty() or seq[-1] != x.state:
			seq.append(x.state)
			changes.append([x.k, x.state])
	var seq_names := []
	for st in seq:
		seq_names.append(_sname(st))
	var exp_names := []
	for st in expect:
		exp_names.append(_sname(st))
	_check("%s state sequence is %s" % [tag, " > ".join(PackedStringArray(exp_names))], seq == expect,
		"expected %s, got %s (changes %s)" % [" > ".join(PackedStringArray(exp_names)), " > ".join(PackedStringArray(seq_names)), str(changes)])
	if patrol_k < 0 or delay < 0:
		_check("%s e0 returned to PATROL" % tag, false, "expected PATROL within 10 s, none (delay=%d)" % delay)
		await _free(main)
		return

	# Last seen, by the engaged rule (<= 480 px and the ray reaches YunqiZ), before the return to PATROL.
	var last_seen := -1
	for x in s:
		if x.k < patrol_k and x.k >= 1 and x.sees and x.dist <= FSM.SIGHT_RANGE_EXIT:
			last_seen = x.k
	_check("%s YunqiZ was seen before the return to PATROL" % tag, last_seen >= 0, "expected a seen tick, none")
	if last_seen < 0:
		await _free(main)
		return
	# Precondition between last_seen + 1 and the switch: what stops the sight.
	var pre_bad := []
	for x in s:
		if x.k <= last_seen or x.k >= patrol_k:
			continue
		var ok: bool
		if by_wall:
			ok = x.cover_first and not x.sees and x.dist <= FSM.SIGHT_RANGE_EXIT
		else:
			ok = x.sees and x.dist > FSM.SIGHT_RANGE_EXIT
		if not ok:
			pre_bad.append("k=%d sees=%s cover_first=%s dist=%.1f" % [x.k, str(x.sees), str(x.cover_first), x.dist])
	if by_wall:
		_check("%s precondition: from last_seen + 1 to the switch a cover blocks the ray and distance <= %.0f" % [tag, FSM.SIGHT_RANGE_EXIT],
			pre_bad.is_empty(), "expected blocked within range, got %s" % str(pre_bad.slice(0, 5)))
	else:
		_check("%s precondition: from last_seen + 1 to the switch the ray is clear and distance > %.0f" % [tag, FSM.SIGHT_RANGE_EXIT],
			pre_bad.is_empty(), "expected clear and out of range, got %s" % str(pre_bad.slice(0, 5)))
	# No PATROL between the first engagement and patrol_k (the hold).
	var first_eng := -1
	for x in s:
		if x.state != FSM.State.PATROL:
			first_eng = x.k
			break
	var hold_bad := []
	for x in s:
		if x.k >= first_eng and x.k < patrol_k and x.state == FSM.State.PATROL:
			hold_bad.append(x.k)
	_check("%s no PATROL tick between the first engagement (k=%d) and the return (k=%d)" % [tag, first_eng, patrol_k],
		hold_bad.is_empty(), "expected engaged, PATROL at k=%s" % str(hold_bad.slice(0, 5)))
	var tol := dperiod + delay
	var want := roundi(FSM.LOSE_TIME * rate)
	var got: int = patrol_k - last_seen
	_info("%s last seen k=%d (dist %.1f), PATROL k=%d, gap %d ticks (%.3f s), expected %d +- %d (decision %d + input delay %d)" % [
		tag, last_seen, s[last_seen].dist, patrol_k, got, got / float(rate), want, tol, dperiod, delay])
	_check("%s PATROL %.1f s after YunqiZ was last seen, +- %d ticks" % [tag, FSM.LOSE_TIME, tol], absi(got - want) <= tol,
		"expected gap in [%d, %d] ticks, got %d" % [want - tol, want + tol, got])

	# Case C: the change out of ATTACK goes to CHASE, within one decision tick of losing sight.
	if expect.size() > 2 and expect[1] == FSM.State.ATTACK:
		var leave_k := -1
		var leave_to := -1
		for i in range(1, s.size()):
			if s[i - 1].state == FSM.State.ATTACK and s[i].state != FSM.State.ATTACK:
				leave_k = s[i].k
				leave_to = s[i].state
				break
		_check("%s ATTACK that loses sight goes to CHASE, not PATROL (brief R3 item 1)" % tag, leave_to == FSM.State.CHASE,
			"expected CHASE, got %s at k=%d" % [_sname(leave_to) if leave_to >= 0 else "no change", leave_k])
		var lost := last_seen + 1
		_check("%s ATTACK -> CHASE within one decision tick + input delay of losing sight (k=%d)" % [tag, lost],
			leave_k >= lost and leave_k <= lost + tol, "expected k in [%d, %d], got %d" % [lost, lost + tol, leave_k])
	await _free(main)


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(FSM.DECISION_TICK * rate)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d physics ticks" % [rate, Engine.max_fps, dperiod])
	var P := FSM.State.PATROL
	var C := FSM.State.CHASE
	var A := FSM.State.ATTACK
	# A: open row y = 440 (no cover box spans it); YunqiZ drives right and is not released.
	await _case("R4 case A (range):", Vector2(100, 440), Vector2(490, 440), "move_right", NAN, false, [P, C, P])
	# B: e0 above the cover at (560, 370), YunqiZ right of its shadow; he drives left into it and parks.
	await _case("R4 case B (wall):", Vector2(560, 60), Vector2(660, 420), "move_left", 560.0, true, [P, C, P])
	# C: as B but closer: ATTACK first (291 px), then the wall.
	await _case("R4 case C (ATTACK, then wall):", Vector2(560, 130), Vector2(640, 410), "move_left", 560.0, true, [P, A, C, P])
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
