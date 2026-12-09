extends SceneTree
## A9 rule R6 (CHANGE-BRIEF.md §4.4): when the wall a tank hides behind breaks, it picks the next
## standing wall within one decision tick; with none standing it goes to ATTACK / CHASE / PATROL by the
## table. Walls are broken one by one with shells. Scenario S2, scenes/ai_cover_yard.tscn.
## Run: bash scripts/run-test.sh test_ai_r6_wall_loss.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): one yard, ai_seed set before it enters the tree,
## YunqiZ and e0 placed before the first tick; YunqiZ gets no input and stands still. e0 is hurt with
## take_damage(25) twice (brief R5) so it takes cover. Walls are broken only by shells from the game's own
## main.spawn_shell(player, ...) (as test_ai_r2_wall.gd). Every direct write is labelled "SETUP:". The
## test reads e0.state, e0.fsm.cover_point (read-only, brief R2 item 8), move_dir, positions and cover
## stage / hits; it never calls an AI function.
## The brief's numbers (44 px, 16 px, 420 px, 0.1 s decision tick) are literals, never read from
## enemy_fsm.gd. Each wall's far-side point is computed by the test from the brief's formula
## cover + (cover - player).normalized() * 44, so the chosen wall is identified from e0.fsm.cover_point.
##
## Geometry: walls W1 (400, 250), W2 (600, 250), W3 (840, 250); e0 (600, 80); YunqiZ (620, 660).
## YunqiZ is more than 420 px from every point e0 reaches, so e0 never sees him and never fires, and
## once no wall stands the table's answer is PATROL.
## Order: e0 hides behind W2 (nearest). W2 broken -> W1 is the nearest standing wall to e0 (about 207 px
## against 249 px for W3). e0 hides behind W1; W1 broken -> W3 (only one left). e0 hides behind W3;
## W3 broken -> no standing wall -> PATROL.
## Tolerance per break (brief R1 item 4): h = the first sample with stage == 2; the switch must come at
## h <= k <= h + 1 + one decision tick. The AI reads the stage, which changes on the hit itself, so a
## decision on tick h may already see it.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const SEED := 9106
const COVER_OFFSET := 44.0            # brief §4.1
const ARRIVE := 16.0                  # brief R5
const SIGHT := 420.0                  # brief §4.1
const DECISION_TICK := 0.1            # brief §4.2
const HALF_W := 36.3                  # half the cover box width (cover.gd line 28: 72.6)
const SHELL_GAP := 20.0               # shell spawned this far right of the box's right face
const WALLS := [Vector2(400, 250), Vector2(600, 250), Vector2(840, 250)]   # W1, W2, W3
const E0_POS := Vector2(600, 80)
const P_POS := Vector2(620, 660)
const ARRIVE_LIMIT := 10.0            # test limit for reaching each wall (s); W1 -> W3 is about 470 px at 70 px/s

var passed := 0
var failed := 0
var rate := 60
var dperiod := 6
var s := []
var main: Node
var e0: Node
var walls := []                       # cover nodes, in WALLS order
var points := []                      # expected far-side points, in WALLS order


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


func _sname(st: int) -> String:
	return FSM.State.keys()[st]


func _wname(i: int) -> String:
	return "W%d" % (i + 1) if i >= 0 else "none"


func _ray_first(e: Node, target: Node) -> Object:
	var q := PhysicsRayQueryParameters2D.create(e.global_position, target.global_position, 1 | 2, [e.get_rid()])
	var hit: Dictionary = e.get_world_2d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else hit.collider


## Which wall's far-side point e0.fsm.cover_point is (0.5 px), or -1.
func _which(cp: Vector2) -> int:
	for i in points.size():
		if cp.distance_to(points[i]) <= 0.5:
			return i
	return -1


func _step(tag: String) -> Dictionary:
	await physics_frame
	var p = main.player
	var x := {
		"k": roundi(e0._t * rate),
		"tag": tag,
		"state": e0.state,
		"pos": e0.global_position,
		"move": e0.move_dir,
		"cp": e0.fsm.cover_point,
		"which": _which(e0.fsm.cover_point),
		"ppos": p.global_position,
		"pdead": p.is_dead,
		"dist": e0.global_position.distance_to(p.global_position),
		"sees": _ray_first(e0, p) == p,
		"press": e0._weapon == e0.Weapon.FIRING and e0._fire_ticks == 0,
		"stages": [walls[0].stage, walls[1].stage, walls[2].stage],
	}
	s.append(x)
	return x


## Samples until e0 is stopped (move_dir == 0) within 16 px of wall i's far-side point; returns the
## sample, or {} after `limit` seconds.
func _wait_hidden(i: int, limit: float, tag: String) -> Dictionary:
	for t in _ticks(limit):
		var x: Dictionary = await _step(tag)
		if x.state == FSM.State.TAKE_COVER and x.move == Vector2.ZERO and x.pos.distance_to(points[i]) <= ARRIVE:
			return x
	return {}


## Four shells from main.spawn_shell(player, ...) into wall i's right face; returns h, the first sample
## with stage == 2, or -1.
func _break(i: int, tag: String) -> int:
	var w: Node = walls[i]
	var start := Vector2(WALLS[i].x + HALF_W + SHELL_GAP, WALLS[i].y)
	var h := -1
	for n in 4:
		var hits0: int = w.hits
		main.spawn_shell(main.player, start, Vector2.LEFT)
		var landed := false
		for t in _ticks(1.0):
			var x: Dictionary = await _step(tag)
			if h < 0 and x.stages[i] == 2:
				h = x.k
			if w.hits > hits0:
				landed = true
				break
		if not landed:
			return -1
	return h


## Samples one decision tick + 1 + 6 more ticks after h, then checks the pick that followed the break.
func _after_break(i: int, h: int, tag: String) -> void:
	_check("%s setup: 4 shells from main.spawn_shell broke %s (hits == 4, stage == 2)" % [tag, _wname(i)],
		h >= 0 and walls[i].hits == 4 and walls[i].stage == 2,
		"expected hits=4 stage=2, got hits=%d stage=%d h=%d" % [walls[i].hits, walls[i].stage, h])
	while s[-1].k < h + 1 + dperiod + 6:
		await _step(tag)


func _first_change(from_k: int, pred: Callable) -> Dictionary:
	for x in s:
		if x.k >= from_k and pred.call(x):
			return x
	return {}


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(DECISION_TICK * rate)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d physics ticks" % [rate, Engine.max_fps, dperiod])

	main = load("res://scenes/ai_cover_yard.tscn").instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before the yard enters the tree (brief §4.3)
	root.add_child(main)
	e0 = main.enemies[0]
	main.player.global_position = P_POS         # SETUP: YunqiZ placed before the first tick (brief §4.3); no input afterwards
	e0.global_position = E0_POS                 # SETUP: e0 placed before the first tick
	e0.arena = Rect2(E0_POS, Vector2.ZERO)      # SETUP (brief R2 item 3): PATROL holds e0 still
	for w in WALLS:
		var found: Node = null
		for c in get_nodes_in_group("covers"):
			if c.global_position.distance_to(w) < 1.0:
				found = c
		walls.append(found)
		points.append(w + (w - P_POS).normalized() * COVER_OFFSET)
	_check("setup: the yard has one enemy and three intact walls at %s" % str(WALLS),
		main.enemies.size() == 1 and not walls.has(null) and get_nodes_in_group("covers").size() == 3
		and (walls.has(null) or (walls[0].stage == 0 and walls[1].stage == 0 and walls[2].stage == 0)),
		"got %d enemies, walls %s" % [main.enemies.size(), str(walls)])
	if walls.has(null):
		print("RESULT: %d passed, %d failed" % [passed, failed])
		quit(1)
		return
	_info("expected far-side points: W1 %s, W2 %s, W3 %s" % [str(points[0]), str(points[1]), str(points[2])])

	# Hurt e0 below 40 % (two hits, 0.4 s apart: past the 0.3 s invulnerability).
	await _step("hurt")
	e0.take_damage(25)
	for t in _ticks(0.4):
		await _step("hurt")
	e0.take_damage(25)
	_check("setup: e0 health 25/75 (<= 40 %) after two take_damage(25)", e0.health == 25 and e0.max_health == 75,
		"expected 25 of 75, got %d of %d" % [e0.health, e0.max_health])

	# ---- Hidden behind W2 ----
	var at2: Dictionary = await _wait_hidden(1, 6.0, "to W2")
	_check("R6 setup: e0 takes cover behind W2, the nearest wall (stopped within 16 px of its far side within 6 s)",
		not at2.is_empty(), "expected a stop near %s, got e0 at %s, cover point %s" % [str(points[1]), str(s[-1].pos), str(s[-1].cp)])

	# ---- Break W2: next pick must be W1 ----
	var h2: int = await _break(1, "break W2")
	await _after_break(1, h2, "R6 W2:")
	var n2 := _nearest_standing_after(h2)
	var sw2 := _first_change(maxi(h2, 0), func(x): return x.which != 1)
	_info("R6 W2 broken at h=%d; first sample not on W2's point: %s; the test's nearest standing wall then: %s" % [
		h2, _desc(sw2), _wname(n2)])
	_check("R6(a) W2 broken: the nearest standing wall to e0 is W1 (test's own pick)", n2 == 0,
		"expected W1, got %s" % _wname(n2))
	_check("R6(b) W2 broken: e0 switches to W1's far-side point at h <= k <= h + %d, still TAKE_COVER" % (1 + dperiod),
		h2 >= 0 and not sw2.is_empty() and sw2.which == 0 and sw2.state == FSM.State.TAKE_COVER and sw2.k <= h2 + 1 + dperiod,
		"expected W1 / TAKE_COVER in [%d, %d], got %s" % [h2, h2 + 1 + dperiod, _desc(sw2)])

	# ---- Hidden behind W1, break it: next pick must be W3 ----
	var at1: Dictionary = await _wait_hidden(0, ARRIVE_LIMIT, "to W1")
	_check("R6(c) e0 takes cover behind W1 (stopped within 16 px of its far side)", not at1.is_empty(),
		"expected a stop near %s, got e0 at %s, cover point %s" % [str(points[0]), str(s[-1].pos), str(s[-1].cp)])
	var h1: int = await _break(0, "break W1")
	await _after_break(0, h1, "R6 W1:")
	var sw1 := _first_change(maxi(h1, 0), func(x): return x.which != 0)
	_info("R6 W1 broken at h=%d; first sample not on W1's point: %s" % [h1, _desc(sw1)])
	_check("R6(d) W1 broken: e0 switches to W3's far-side point (the only standing wall) at h <= k <= h + %d, still TAKE_COVER" % (1 + dperiod),
		h1 >= 0 and not sw1.is_empty() and sw1.which == 2 and sw1.state == FSM.State.TAKE_COVER and sw1.k <= h1 + 1 + dperiod,
		"expected W3 / TAKE_COVER in [%d, %d], got %s" % [h1, h1 + 1 + dperiod, _desc(sw1)])

	# ---- Hidden behind W3, break it: no wall stands -> the table ----
	var at3: Dictionary = await _wait_hidden(2, ARRIVE_LIMIT, "to W3")
	_check("R6(e) e0 takes cover behind W3 (stopped within 16 px of its far side)", not at3.is_empty(),
		"expected a stop near %s, got e0 at %s, cover point %s" % [str(points[2]), str(s[-1].pos), str(s[-1].cp)])
	var h3: int = await _break(2, "break W3")
	await _after_break(2, h3, "R6 W3:")
	var sw3 := _first_change(maxi(h3, 0), func(x): return x.state != FSM.State.TAKE_COVER)
	_info("R6 W3 broken at h=%d; first sample out of TAKE_COVER: %s" % [h3, _desc(sw3)])
	_check("R6(f) no wall standing: e0 leaves TAKE_COVER at h <= k <= h + %d" % (1 + dperiod),
		h3 >= 0 and not sw3.is_empty() and sw3.k <= h3 + 1 + dperiod,
		"expected a switch in [%d, %d], got %s" % [h3, h3 + 1 + dperiod, _desc(sw3)])
	# "Can see" (brief §4.1) = distance <= the range AND the ray reaches YunqiZ; beyond 420 px it is false
	# whatever the ray does, and e0 is not in CHASE / ATTACK, so the table's answer is PATROL.
	_check("R6(g) by the table: YunqiZ beyond 420 px (so not seen) -> PATROL",
		not sw3.is_empty() and sw3.state == FSM.State.PATROL and sw3.dist > SIGHT,
		"expected PATROL at > 420 px, got %s" % _desc(sw3))

	# ---- Whole run ----
	var seq_ok: bool = s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			seq_ok = false
	_check("R6 sampler: one sample per physics tick, k = 0..%d" % (s.size() - 1), seq_ok,
		"first k=%d last k=%d" % [s[0].k, s[-1].k])
	var p_bad := []
	var near := []
	var presses := []
	for x in s:
		if x.pdead or x.ppos != P_POS:
			p_bad.append("k=%d" % x.k)
		if x.dist <= SIGHT:
			near.append("k=%d %.1f px ray=%s" % [x.k, x.dist, str(x.sees)])
		if x.press:
			presses.append(x.k)
	_check("R6 precondition: YunqiZ alive and at %s on every tick" % str(P_POS), p_bad.is_empty(),
		"expected alive and still, got %s" % str(p_bad.slice(0, 3)))
	_check("R6 precondition: YunqiZ beyond 420 px on every tick, so never seen; and e0 never pressed fire",
		near.is_empty() and presses.is_empty(), "expected none, got %s, presses %s" % [str(near.slice(0, 5)), str(presses)])
	# Never a broken wall: from one decision tick after each break, the point is not that wall's.
	var broken_bad := []
	for x in s:
		if x.state != FSM.State.TAKE_COVER:
			continue
		for i in 3:
			var hi: int = [h1, h2, h3][i]
			if hi >= 0 and x.k > hi + 1 + dperiod and x.which == i:
				broken_bad.append("k=%d on %s" % [x.k, _wname(i)])
	_check("R6(h) never a broken wall: after each break + one decision tick, no TAKE_COVER tick uses that wall's point",
		broken_bad.is_empty(), "expected none, got %s" % str(broken_bad.slice(0, 5)))
	var picks := []
	for x in s:
		if x.state == FSM.State.TAKE_COVER and (picks.is_empty() or picks[-1] != _wname(x.which)):
			picks.append(_wname(x.which))
	_info("cover picks in order: %s" % " > ".join(PackedStringArray(picks)))

	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


## The test's own nearest standing wall to e0 at sample h (stages and position from that sample).
func _nearest_standing_after(h: int) -> int:
	for x in s:
		if x.k == h:
			var best := -1
			var bd := INF
			for i in 3:
				if x.stages[i] < 2 and x.pos.distance_to(WALLS[i]) < bd:
					bd = x.pos.distance_to(WALLS[i])
					best = i
			return best
	return -1


func _desc(x: Dictionary) -> String:
	if x.is_empty():
		return "none"
	return "k=%d %s on %s at %s (%.1f px from YunqiZ, ray reaches him=%s)" % [x.k, _sname(x.state), _wname(x.which), str(x.pos), x.dist, str(x.sees)]
