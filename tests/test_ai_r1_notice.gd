extends SceneTree
## A9 rule R1 (CHANGE-BRIEF.md §4.4): a patrolling tank switches to CHASE within one decision tick
## (0.1 s, plus the input delay) of YunqiZ entering SIGHT_RANGE (420 px) with line of sight.
## Run: bash scripts/run-test.sh test_ai_r1_notice.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): a fresh scenes/main.tscn per case, ai_seed set before
## it enters the tree, YunqiZ and e0 placed before the first tick, and afterwards YunqiZ moves only by
## Input.parse_input_event. Every direct write is labelled "SETUP:". The test reads e0.state and
## positions only; it never calls an AI function. Line of sight is the test's own ray, built like the
## enemy's (mask 1 | 2, the enemy's own RID excluded, true only if the first hit is YunqiZ).
##
## Tick index (as tests/test_ai_pin.gd): k = round(e0._t * physics_ticks_per_second), read at the
## physics_frame that starts tick k + 1, so sample k holds the result of tick k. Physics is 60 Hz at
## every --fixed-fps (brief R2 item 1); the rate is read from Engine, never assumed.
##
## Six cases start YunqiZ 480 px + j ticks of his travel (j = 0..5) to the right of e0 on an open row
## and drive him left, so his entry into 420 px falls on every phase of the 6-tick decision clock.
## Entry tick = first k >= 1 with distance <= 420 and the test ray reaching YunqiZ.
## Tolerance: entry <= switch <= entry + one decision tick + the input delay measured in that case.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const SEED := 9101
const ROW_Y := 440.0                  # open row: no cover box spans y = 440 (as test_ai_pin.gd)
const E0_POS := Vector2(500, ROW_Y)
const START_DIST := 480.0             # beyond SIGHT_RANGE (420)
const CASES := 6

var passed := 0
var failed := 0
var rate := 60
var dperiod := 6                      # physics ticks per decision tick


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
		"move": e.move_dir,
		"ppos": p.global_position,
		"dist": e.global_position.distance_to(p.global_position),
		"sees": first == p,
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
	e0.arena = Rect2(e0_pos, Vector2.ZERO)      # SETUP (brief R2 item 3): PATROL holds e0 still
	return main


## Ends in the process phase of a later frame, so the next case is built outside a physics tick.
func _free(node: Node) -> void:
	_release_all()
	node.queue_free()
	await process_frame
	await process_frame


func _check_sampling(tag: String, s: Array) -> void:
	var ok: bool = s.size() > 0 and s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			ok = false
	_check("%s sampler: one sample per physics tick from k = 0" % tag, ok,
		"first k=%s last k=%s n=%d" % [str(s[0].k) if s.size() > 0 else "-", str(s[-1].k) if s.size() > 0 else "-", s.size()])


func _case(j: int) -> void:
	var tag := "R1 case %d:" % j
	var main = _new_main(E0_POS, Vector2.ZERO)
	var e0 = main.enemies[0]
	var px_per_tick: float = main.player.speed / float(rate)
	var start := E0_POS + Vector2(START_DIST + j * px_per_tick, 0.0)
	main.player.global_position = start         # SETUP: YunqiZ start for this case, before the first tick
	var s := []
	var inj_k := -1
	var delay := -1
	var entry := -1
	var switch_k := -1
	var switch_state := -1
	var release_k := -1
	for i in _ticks(4.0):
		await physics_frame
		var x := _sample(main, e0)
		s.append(x)
		if i == 0:
			_inject("move_left", true)
			inj_k = x.k
		elif delay < 0 and x.ppos != s[-2].ppos:
			delay = x.k - (inj_k + 1)
		if entry < 0 and x.k >= 1 and x.dist <= FSM.SIGHT_RANGE and x.sees:
			entry = x.k
		if switch_k < 0 and x.state != FSM.State.PATROL:
			switch_k = x.k
			switch_state = x.state
			_inject("move_left", false)
			release_k = x.k
		if release_k >= 0 and x.k >= release_k + 6:
			break
	_check_sampling(tag, s)
	_info("%s YunqiZ start %.2f px from e0; input injected at sample k=%d; first move on tick %d" % [tag,
		start.distance_to(E0_POS), inj_k, inj_k + 1 + delay])
	_check("%s input delay measured (YunqiZ moved after the injected move_left)" % tag, delay >= 0,
		"expected YunqiZ to move within 4 s, measured delay=%d" % delay)
	_check("%s entry found (distance <= %.0f px with line of sight)" % [tag, FSM.SIGHT_RANGE], entry >= 0,
		"expected an entry tick within 4 s, none found")
	# Open row: the test ray reaches YunqiZ on every tick k >= 1 (k = 0 is before the first physics step).
	var blocked := []
	for x in s:
		if x.k >= 1 and not x.sees:
			blocked.append(x.k)
	_check("%s precondition: test ray reaches YunqiZ on every tick k >= 1" % tag, blocked.is_empty(),
		"expected no blocked tick, blocked k=%s" % str(blocked))
	var early := []
	for x in s:
		if entry >= 0 and x.k < entry and x.state != FSM.State.PATROL:
			early.append("k=%d %s" % [x.k, _sname(x.state)])
	_check("%s PATROL on every tick before entry" % tag, entry >= 0 and early.is_empty(),
		"expected PATROL, got %s" % str(early))
	if entry < 0 or switch_k < 0 or delay < 0:
		_check("%s switch found" % tag, false, "expected a switch out of PATROL; entry=%d switch=%d delay=%d" % [entry, switch_k, delay])
		await _free(main)
		return
	var tol := dperiod + delay
	_info("%s entry k=%d (dist %.2f), switch k=%d to %s, switch - entry = %d ticks, tolerance %d (decision %d + input delay %d)" % [
		tag, entry, s[entry].dist if entry < s.size() else -1.0, switch_k, _sname(switch_state), switch_k - entry, tol, dperiod, delay])
	_check("%s switch out of PATROL is CHASE" % tag, switch_state == FSM.State.CHASE,
		"expected CHASE, got %s at k=%d" % [_sname(switch_state), switch_k])
	_check("%s entry <= switch <= entry + %d" % [tag, tol], switch_k >= entry and switch_k <= entry + tol,
		"expected switch in [%d, %d], got k=%d" % [entry, entry + tol, switch_k])
	if is_equal_approx(FSM.DECISION_TICK * rate, float(dperiod)):
		_check("%s switch is on a decision tick (k multiple of %d)" % [tag, dperiod], switch_k % dperiod == 0,
			"expected k %% %d == 0, got k=%d" % [dperiod, switch_k])
	await _free(main)


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(FSM.DECISION_TICK * rate)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d physics ticks" % [rate, Engine.max_fps, dperiod])
	for j in CASES:
		await _case(j)
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
