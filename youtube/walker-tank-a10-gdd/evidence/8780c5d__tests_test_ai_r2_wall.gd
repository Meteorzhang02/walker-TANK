extends SceneTree
## A9 rule R2 (CHANGE-BRIEF.md §4.4, R1 item 4): a tank does not chase YunqiZ within 420 px when an
## intact wall blocks the ray. YunqiZ parked behind a stage-0 wall for 3 s: state stays PATROL. Then the
## wall is broken with 4 shells; CHASE follows within one decision tick, counted from the physics tick
## after the fourth hit (the shape is disabled deferred, cover.gd line 45).
## Run: bash scripts/run-test.sh test_ai_r2_wall.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): one scenes/main.tscn, ai_seed set before it enters the
## tree, YunqiZ and e0 placed before the first tick; YunqiZ gets no input and stands still. The wall is
## broken only by shells from the game's own main.spawn_shell(player, ...) (precedent:
## test_cover_hit_burst_state.gd line 308). Every direct write is labelled "SETUP:". The test reads
## e0.state, positions and cover.stage / cover.hits only. Line of sight is the test's own ray (mask
## 1 | 2, e0's own RID excluded).
##
## Tick index (as tests/test_ai_pin.gd): k = round(e0._t * rate); sample k holds the result of tick k.
## h = the first sample at which the wall reads stage == 2 (the fourth hit has landed).
## Tolerance: h < switch <= h + 1 + one decision tick (brief R1 item 4; plan step 4 "decision tick + 1").
##
## Geometry: the cover at (560, 370) is 72.6 x 22 (cover.gd line 28). e0 at (560, 190), YunqiZ at
## (560, 550): 360 px apart, between ATTACK_RANGE (300) and SIGHT_RANGE (420), so the expected state
## once the wall is gone is CHASE, not ATTACK. No other cover box or tank crosses x = 560 between them.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const SEED := 9102
const WALL_POS := Vector2(560, 370)
const E0_POS := Vector2(560, 190)
const P_POS := Vector2(560, 550)
const HALF_W := 36.3                  # half the cover box width (72.6 / 2)
const SHELL_GAP := 20.0               # shell spawned this far right of the box's right face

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


func _ray_first(e: Node, target: Node) -> Object:
	var q := PhysicsRayQueryParameters2D.create(e.global_position, target.global_position, 1 | 2, [e.get_rid()])
	var hit: Dictionary = e.get_world_2d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else hit.collider


func _sample(main: Node, e: Node, wall: Node) -> Dictionary:
	var p = main.player
	var first = _ray_first(e, p)
	return {
		"k": roundi(e._t * rate),
		"state": e.state,
		"pos": e.global_position,
		"dist": e.global_position.distance_to(p.global_position),
		"sees": first == p,
		"wall_first": first == wall,
		"stage": wall.stage,
		"hits": wall.hits,
	}


func _cover_at(p: Vector2) -> Node:
	for c in get_nodes_in_group("covers"):
		if c.global_position.distance_to(p) < 1.0:
			return c
	return null


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(FSM.DECISION_TICK * rate)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d physics ticks" % [rate, Engine.max_fps, dperiod])

	var main = load("res://scenes/main.tscn").instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null           # SETUP: e1, e2 are bodies only; the guard holds them still (as test_ai_pin.gd)
	main.player.global_position = P_POS         # SETUP: YunqiZ placed before the first tick (brief §4.3); no input afterwards
	e0.global_position = E0_POS                 # SETUP: e0 placed before the first tick
	e0.arena = Rect2(E0_POS, Vector2.ZERO)      # SETUP (brief R2 item 3): PATROL holds e0 still
	var wall := _cover_at(WALL_POS)
	_check("setup: the cover at (560, 370) exists and is intact", wall != null and wall.stage == 0,
		"expected a stage-0 cover at %s, got %s" % [str(WALL_POS), "none" if wall == null else "stage %d" % wall.stage])
	if wall == null:
		print("RESULT: %d passed, %d failed" % [passed, failed])
		quit(1)
		return

	# ---- Phase 1: 3 s parked behind the intact wall ----
	var s := []
	for i in _ticks(3.0) + 1:
		await physics_frame
		s.append(_sample(main, e0, wall))
	var seq_ok: bool = s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			seq_ok = false
	_check("R2 sampler: one sample per physics tick, k = 0..%d" % (s.size() - 1), seq_ok,
		"first k=%d last k=%d" % [s[0].k, s[-1].k])
	var shadow_bad := []
	for x in s:
		if x.k >= 1 and not (x.wall_first and x.stage == 0 and x.dist <= FSM.SIGHT_RANGE):
			shadow_bad.append("k=%d wall_first=%s stage=%d dist=%.2f" % [x.k, str(x.wall_first), x.stage, x.dist])
	_check("R2 precondition: every tick k >= 1, the first ray hit is the stage-0 wall and distance <= %.0f px" % FSM.SIGHT_RANGE,
		shadow_bad.is_empty(), "expected the wall first within range, got %s" % str(shadow_bad.slice(0, 5)))
	_info("R2 distance e0 -> YunqiZ = %.3f px" % s[-1].dist)
	var not_patrol := []
	for x in s:
		if x.state != FSM.State.PATROL:
			not_patrol.append("k=%d %s" % [x.k, _sname(x.state)])
	_check("R2(a) state PATROL on every tick of 3 s behind the intact wall", not_patrol.is_empty(),
		"expected PATROL throughout, got %s" % str(not_patrol.slice(0, 5)))

	# ---- Phase 2: four shells from main.spawn_shell(player, ...) into the wall's right face ----
	var h := -1
	var shells_ok := true
	var shell_start := Vector2(WALL_POS.x + HALF_W + SHELL_GAP, WALL_POS.y)
	for n in 4:
		var hits0: int = wall.hits
		main.spawn_shell(main.player, shell_start, Vector2.LEFT)
		var landed := false
		for t in _ticks(1.0):
			await physics_frame
			var x := _sample(main, e0, wall)
			s.append(x)
			if h < 0 and x.stage == 2:
				h = x.k
			if x.hits > hits0:
				landed = true
				break
		if not landed:
			shells_ok = false
			break
	_check("R2 setup: 4 shells from main.spawn_shell landed on the wall (hits == 4, stage == 2)",
		shells_ok and wall.hits == 4 and wall.stage == 2,
		"expected hits=4 stage=2, got hits=%d stage=%d" % [wall.hits, wall.stage])
	# ---- Phase 3: until e0 leaves PATROL (2 s at most) ----
	var switch_k := -1
	var switch_state := -1
	var clear_k := -1
	for x in s:
		if h >= 0 and x.k > h and x.state != FSM.State.PATROL and switch_k < 0:
			switch_k = x.k
			switch_state = x.state
		if h >= 0 and x.k > h and x.sees and clear_k < 0:
			clear_k = x.k
	var extra := 0
	while switch_k < 0 and extra < _ticks(2.0):
		await physics_frame
		var x := _sample(main, e0, wall)
		s.append(x)
		extra += 1
		if h < 0 and x.stage == 2:
			h = x.k
		if clear_k < 0 and h >= 0 and x.k > h and x.sees:
			clear_k = x.k
		if h >= 0 and x.k > h and x.state != FSM.State.PATROL:
			switch_k = x.k
			switch_state = x.state

	var before_bad := []
	for x in s:
		if h >= 0 and x.k <= h and x.state != FSM.State.PATROL:
			before_bad.append("k=%d %s" % [x.k, _sname(x.state)])
	_check("R2(b) state PATROL on every tick up to the fourth hit (k <= h)", h >= 0 and before_bad.is_empty(),
		"expected PATROL, got %s (h=%d)" % [str(before_bad.slice(0, 5)), h])
	_info("R2 h (first sample with stage 2) = %d; first sample the test ray reaches YunqiZ after h = %d; switch k = %d to %s" % [
		h, clear_k, switch_k, _sname(switch_state) if switch_state >= 0 else "none"])
	_check("R2(c) e0 leaves PATROL after the wall breaks", switch_k >= 0,
		"expected a switch within 2 s of h=%d, none" % h)
	if switch_k >= 0:
		_check("R2(d) the state after the wall breaks is CHASE (360 px: beyond ATTACK_RANGE, within SIGHT_RANGE)",
			switch_state == FSM.State.CHASE, "expected CHASE, got %s at k=%d" % [_sname(switch_state), switch_k])
		var hi := h + 1 + dperiod
		_check("R2(e) h < switch <= h + 1 + %d (one decision tick from the tick after the fourth hit)" % dperiod,
			switch_k > h and switch_k <= hi, "expected switch in [%d, %d], got k=%d" % [h + 1, hi, switch_k])
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
