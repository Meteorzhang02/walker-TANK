extends SceneTree
## A9 failure case F2 (CHANGE-BRIEF.md §9) with the check moved to the attack boundary by brief R1 item 7,
## plus the sight boundary of §4.1 / R1 item 6. A tank must not flip state when YunqiZ parks just past
## an entry range: ATTACK is entered inside 300 px and left only beyond 340 px; CHASE is entered inside
## 420 px and (with line of sight) kept up to 480 px.
## Run: bash scripts/run-test.sh test_ai_f2_hysteresis.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): a fresh scenes/main.tscn per case, ai_seed set before
## it enters the tree, YunqiZ and e0 placed before the first tick, and afterwards YunqiZ moves only by
## Input.parse_input_event. Every direct write is labelled "SETUP:". The test reads e0.state, move_dir
## and positions only; it never calls an AI function. Line of sight is the test's own ray, built like the
## enemy's (mask 1 | 2, the enemy's own RID excluded, true only if the first hit is YunqiZ).
## The brief's numbers (290, 300, 305, 320, 340, 420, 450, 480 px; 1 s, 3 s) are literals here, never
## read from enemy_fsm.gd, so a mutated constant cannot move the expectation.
##
## Case A (R1 item 7): YunqiZ starts 440 px right of e0 on an open row and drives in to 290 px, so e0
## goes PATROL > CHASE > ATTACK; then he backs off and parks at >= 305 px for 1 s, then at >= 320 px for
## 1 s (both < 340 px). Expected: exactly one switch into ATTACK and no switch after it.
## Case B (sight boundary): YunqiZ starts at 440 px, drives in to 400 px (CHASE entered inside 420 px),
## backs off and parks at >= 450 px (< 480 px) with line of sight for 3 s. Expected: exactly one switch,
## PATROL > CHASE, and CHASE on every tick after it.
##   SETUP in case B: e0.speed = 0. CHASE drives the tank toward YunqiZ (§4.1), so without it the tank
##   would close the gap and the 450 px park could not exist; the write holds the tank's body still and
##   leaves every AI output (state, move_dir, aim) untouched.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const SEED := 9108
const ROW_Y := 440.0                  # open row: no cover box spans y = 440 (as test_ai_r1_notice.gd)
const E0_POS := Vector2(500, ROW_Y)
const START_DIST := 440.0             # beyond 420 px: e0 starts in PATROL

var passed := 0
var failed := 0
var rate := 60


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


func _sample(main: Node, e: Node, phase: String) -> Dictionary:
	var p = main.player
	var first = _ray_first(e, p)
	return {
		"k": roundi(e._t * rate),
		"phase": phase,
		"state": e.state,
		"pos": e.global_position,
		"move": e.move_dir,
		"ppos": p.global_position,
		"pdead": p.is_dead,
		"dist": e.global_position.distance_to(p.global_position),
		"sees": first == p,
	}


func _new_main(player_pos: Vector2) -> Node:
	var main = load("res://scenes/main.tscn").instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null           # SETUP: e1, e2 are bodies only; the guard holds them still (as test_ai_pin.gd)
	main.player.global_position = player_pos    # SETUP: YunqiZ placed before the first tick (brief §4.3)
	e0.global_position = E0_POS                 # SETUP: e0 placed before the first tick
	e0.arena = Rect2(E0_POS, Vector2.ZERO)      # SETUP (brief R2 item 3): PATROL holds e0 still
	return main


## Ends in the process phase of a later frame, so the next case is built outside a physics tick.
func _free(node: Node) -> void:
	_release_all()
	node.queue_free()
	await process_frame
	await process_frame


## Holds `action` until cond(sample) is true, releases it, and keeps sampling until YunqiZ has stopped
## (two equal positions in a row after the release). Returns true if cond held and YunqiZ stopped.
func _drive(main: Node, e: Node, s: Array, action: String, cond: Callable, max_ticks: int, phase: String) -> bool:
	_inject(action, true)
	var released := false
	for i in max_ticks:
		await physics_frame
		var x := _sample(main, e, phase)
		s.append(x)
		if not released:
			if cond.call(x):
				_inject(action, false)
				released = true
		elif x.ppos == s[-2].ppos:
			return true
	_inject(action, false)
	return false


func _park(main: Node, e: Node, s: Array, n: int, phase: String) -> void:
	for i in n:
		await physics_frame
		s.append(_sample(main, e, phase))


func _wait_state(main: Node, e: Node, s: Array, want: int, max_ticks: int, phase: String) -> void:
	var w := 0
	while s[-1].state != want and w < max_ticks:
		await physics_frame
		s.append(_sample(main, e, phase))
		w += 1


func _transitions(s: Array) -> Array:
	var t := []
	for i in range(1, s.size()):
		if s[i].state != s[i - 1].state:
			t.append({"k": s[i].k, "from": s[i - 1].state, "to": s[i].state, "dist": s[i].dist})
	return t


func _tstr(t: Array) -> String:
	var parts := PackedStringArray()
	for x in t:
		parts.append("k=%d %s>%s at %.1f px" % [x.k, _sname(x.from), _sname(x.to), x.dist])
	return ", ".join(parts) if parts.size() > 0 else "none"


func _common(tag: String, s: Array) -> void:
	var ok: bool = s.size() > 0 and s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			ok = false
	_check("%s sampler: one sample per physics tick from k = 0" % tag, ok,
		"first k=%s last k=%s n=%d" % [str(s[0].k) if s.size() > 0 else "-", str(s[-1].k) if s.size() > 0 else "-", s.size()])
	var dead := []
	var blocked := []
	for x in s:
		if x.pdead:
			dead.append(x.k)
		if x.k >= 1 and not x.sees:
			blocked.append(x.k)
	_check("%s precondition: YunqiZ alive on every tick" % tag, dead.is_empty(),
		"expected alive, dead at k=%s" % str(dead.slice(0, 3)))
	_check("%s precondition: open row, the test ray reaches YunqiZ on every tick k >= 1" % tag, blocked.is_empty(),
		"expected no blocked tick, blocked k=%s" % str(blocked.slice(0, 5)))


func _park_range(tag: String, s: Array, phase: String, lo: float, hi: float, n: int) -> void:
	var cnt := 0
	var bad := []
	for x in s:
		if x.phase == phase:
			cnt += 1
			if x.dist < lo or x.dist >= hi:
				bad.append("k=%d %.2f px" % [x.k, x.dist])
	_check("%s precondition: %d park ticks, YunqiZ at %.0f <= distance < %.0f px on every one" % [tag, n, lo, hi],
		cnt == n and bad.is_empty(), "expected %d ticks in [%.0f, %.0f), got %d ticks, out of range %s" % [n, lo, hi, cnt, str(bad.slice(0, 5))])


func _case_attack() -> void:
	var tag := "F2 case A (attack boundary):"
	var main = _new_main(E0_POS + Vector2(START_DIST, 0.0))
	var e0 = main.enemies[0]
	var s := []
	var in_ok: bool = await _drive(main, e0, s, "move_left", func(x): return x.dist <= 290.0, _ticks(6.0), "in")
	await _wait_state(main, e0, s, FSM.State.ATTACK, _ticks(1.0), "in")
	var out1_ok: bool = await _drive(main, e0, s, "move_right", func(x): return x.dist >= 305.0, _ticks(3.0), "to305")
	await _park(main, e0, s, _ticks(1.0), "park305")
	var out2_ok: bool = await _drive(main, e0, s, "move_right", func(x): return x.dist >= 320.0, _ticks(3.0), "to320")
	await _park(main, e0, s, _ticks(1.0), "park320")

	_common(tag, s)
	_check("%s precondition: YunqiZ drove in to <= 290 px, then out to >= 305 px and >= 320 px, stopping each time" % tag,
		in_ok and out1_ok and out2_ok, "expected all three drives done, got in=%s out305=%s out320=%s" % [str(in_ok), str(out1_ok), str(out2_ok)])
	_park_range(tag, s, "park305", 305.0, 340.0, _ticks(1.0))
	_park_range(tag, s, "park320", 320.0, 340.0, _ticks(1.0))
	var t := _transitions(s)
	_info("%s transitions: %s" % [tag, _tstr(t)])
	var into := []
	for x in t:
		if x.to == FSM.State.ATTACK:
			into.append(x)
	_check("%s F2-A(a) ATTACK entered with YunqiZ within 300 px" % tag, into.size() >= 1 and into[0].dist <= 300.0,
		"expected a switch into ATTACK at <= 300 px, got %s" % _tstr(into))
	_check("%s F2-A(b) exactly one switch into ATTACK" % tag, into.size() == 1,
		"expected 1, got %d: %s" % [into.size(), _tstr(into)])
	var after := []
	if into.size() >= 1:
		for x in t:
			if x.k > into[0].k:
				after.append(x)
	if after.is_empty():
		_check("%s F2-A(c) no switch after entering ATTACK (YunqiZ parked at 305 and 320 px, exit is beyond 340 px)" % tag,
			into.size() >= 1, "expected none after the ATTACK entry, got none (entry found: %s)" % str(into.size() >= 1))
	else:
		_check("%s F2-A(c) no switch after entering ATTACK (YunqiZ parked at 305 and 320 px, exit is beyond 340 px)" % tag, false,
			"Left ATTACK at %.1f px (k=%d, to %s) - once in ATTACK, the tank should stay until YunqiZ is beyond 340 px (ATTACK_RANGE_EXIT); all later switches: %s" % [
			after[0].dist, after[0].k, _sname(after[0].to), _tstr(after)])
	var not_attack := []
	for x in s:
		if (x.phase == "park305" or x.phase == "park320") and x.state != FSM.State.ATTACK:
			not_attack.append("k=%d %s %.1f px" % [x.k, _sname(x.state), x.dist])
	_check("%s F2-A(d) state ATTACK on every tick of both parks" % tag, not_attack.is_empty(),
		"expected ATTACK, got %s" % str(not_attack.slice(0, 5)))
	await _free(main)


func _case_sight() -> void:
	var tag := "F2 case B (sight boundary):"
	var main = _new_main(E0_POS + Vector2(START_DIST, 0.0))
	var e0 = main.enemies[0]
	e0.speed = 0.0                              # SETUP: holds e0's body still so YunqiZ can park at 450 px (header, case B)
	var s := []
	var in_ok: bool = await _drive(main, e0, s, "move_left", func(x): return x.dist <= 400.0, _ticks(3.0), "in")
	await _wait_state(main, e0, s, FSM.State.CHASE, _ticks(1.0), "in")
	var out_ok: bool = await _drive(main, e0, s, "move_right", func(x): return x.dist >= 450.0, _ticks(3.0), "to450")
	await _park(main, e0, s, _ticks(3.0), "park450")

	_common(tag, s)
	_check("%s precondition: YunqiZ drove in to <= 400 px, then out to >= 450 px, stopping each time" % tag,
		in_ok and out_ok, "expected both drives done, got in=%s out450=%s" % [str(in_ok), str(out_ok)])
	_park_range(tag, s, "park450", 450.0, 480.0, _ticks(3.0))
	var moved := []
	for x in s:
		if x.pos.distance_to(E0_POS) > 0.01:
			moved.append(x.k)
	_check("%s precondition: e0's body stayed at its start (speed 0 setup)" % tag, moved.is_empty(),
		"expected no movement, moved at k=%s" % str(moved.slice(0, 3)))
	var t := _transitions(s)
	_info("%s transitions: %s" % [tag, _tstr(t)])
	var entry: Dictionary = t[0] if t.size() > 0 else {}
	_check("%s F2-B(a) CHASE entered from PATROL with YunqiZ within 420 px" % tag,
		t.size() > 0 and entry.from == FSM.State.PATROL and entry.to == FSM.State.CHASE and entry.dist <= 420.0,
		"expected PATROL>CHASE at <= 420 px, got %s" % _tstr(t.slice(0, 1)))
	_check("%s F2-B(b) exactly one switch in the whole run" % tag, t.size() == 1,
		"expected 1 (PATROL>CHASE), got %d: %s" % [t.size(), _tstr(t)])
	var not_chase := []
	if t.size() > 0:
		for x in s:
			if x.k >= entry.k and x.state != FSM.State.CHASE:
				not_chase.append("k=%d %s %.1f px" % [x.k, _sname(x.state), x.dist])
	_check("%s F2-B(c) state CHASE on every tick from the entry to the end of the 3 s park at 450 px" % tag,
		t.size() > 0 and not_chase.is_empty(),
		"Left CHASE with YunqiZ in sight inside 480 px: %s - CHASE should hold until he is beyond 480 px (SIGHT_RANGE_EXIT)" % str(not_chase.slice(0, 5)))
	await _free(main)


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d, max_fps = %d" % [rate, Engine.max_fps])
	await _case_attack()
	await _case_sight()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
