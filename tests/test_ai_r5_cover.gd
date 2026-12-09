extends SceneTree
## A9 rule R5 (CHANGE-BRIEF.md §4.4): at <= 40 % health the tank enters TAKE_COVER within one decision
## tick, and within 6 s stops within 16 px of the far side of the nearest standing wall:
## (tank - cover) . (player - cover) < 0. Run in scenes/ai_cover_yard.tscn (S2) and scenes/main.tscn (S1).
## Run: bash scripts/run-test.sh test_ai_r5_cover.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): a fresh scene per case, ai_seed set before it enters
## the tree, YunqiZ and e0 placed before the first tick; YunqiZ gets no input and stands still. Damage is
## dealt with e0.take_damage(25), the game API a shell uses (brief R5). Every direct write is labelled
## "SETUP:". The test reads e0.state, e0.fsm.cover_point (read-only, brief R2 item 8), move_dir, health
## and positions; it never calls an AI function. Line of sight is the test's own ray.
## The brief's numbers (40 %, 44 px, 16 px, 6 s, 0.1 s decision tick) are literals here, never read
## from enemy_fsm.gd, so a mutated constant cannot move the expectation. The expected cover point is
## computed by the test from the brief's formula: cover + (cover - player).normalized() * 44.
##
## Sequence: tick 0, take_damage(25) -> 50/75 (67 %, must not take cover); 0.4 s later (past the 0.3 s
## invulnerability) take_damage(25) -> 25/75 (33 % <= 40 %). The damage is a direct call, not input, so
## the tolerance is one decision tick: h < switch <= h + 6, h = the sample after which the call was made.
##
## Geometry. YunqiZ stays more than 420 px away or behind the chosen wall, so e0 never sees him and
## never fires; the run tests cover, not combat.
##   Yard: walls (400, 250), (600, 250), (840, 250); e0 (600, 80); YunqiZ (620, 660). Nearest wall to e0
##   all the way down: (600, 250). Expected point (597.9, 206.1), clear of the wall box.
##   Main: e0 (560, 190); YunqiZ (600, 560), hidden from e0 by the cover at (560, 370), which is the
##   nearest to e0 (180 px; next 263 px). Expected point (550.9, 326.9), clear of the wall box.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const SEED := 9105
const HURT_RATIO := 0.4               # brief §4.1
const COVER_OFFSET := 44.0            # brief §4.1
const ARRIVE := 16.0                  # brief R5
const DEADLINE := 6.0                 # brief R5, seconds
const DECISION_TICK := 0.1            # brief §4.2
const HOLD := 1.0                     # stays stopped this long after arriving (no jitter)
const YARD_COVERS := [Vector2(400, 250), Vector2(600, 250), Vector2(840, 250)]
const YARD_E0 := Vector2(600, 80)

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


func _sample(main: Node, e: Node) -> Dictionary:
	var p = main.player
	return {
		"k": roundi(e._t * rate),
		"state": e.state,
		"pos": e.global_position,
		"move": e.move_dir,
		"health": e.health,
		"cp": e.fsm.cover_point,
		"ppos": p.global_position,
		"pdead": p.is_dead,
		"sees": _ray_first(e, p) == p,
		"press": e._weapon == e.Weapon.FIRING and e._fire_ticks == 0,
	}


func _expected_point(cover: Vector2, player: Vector2) -> Vector2:
	return cover + (cover - player).normalized() * COVER_OFFSET


func _cover_at(p: Vector2) -> Node:
	for c in get_nodes_in_group("covers"):
		if c.global_position.distance_to(p) < 1.0:
			return c
	return null


## The test's own pick: nearest cover with stage < 2 to `from`.
func _nearest_standing(from: Vector2) -> Node:
	var best: Node = null
	var bd := INF
	for c in get_nodes_in_group("covers"):
		if c.stage < 2 and from.distance_to(c.global_position) < bd:
			bd = from.distance_to(c.global_position)
			best = c
	return best


func _free(node: Node) -> void:
	node.queue_free()
	await process_frame
	await process_frame


func _case(tag: String, scene: String, e0_pos: Vector2, p_pos: Vector2, wall_pos: Vector2, yard: bool) -> void:
	var main = load(scene).instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before the scene enters the tree (brief §4.3)
	root.add_child(main)
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null           # SETUP: other enemies are bodies only; the guard holds them still
	main.player.global_position = p_pos         # SETUP: YunqiZ placed before the first tick (brief §4.3); no input afterwards
	e0.global_position = e0_pos                 # SETUP: e0 placed before the first tick
	e0.arena = Rect2(e0_pos, Vector2.ZERO)      # SETUP (brief R2 item 3): PATROL holds e0 still before the damage
	if yard:
		var at := []
		for c in get_nodes_in_group("covers"):
			at.append(c.global_position)
		var layout_ok: bool = main.enemies.size() == 1 and at.size() == 3
		for w in YARD_COVERS:
			if not at.has(w):
				layout_ok = false
		_check("%s scene: one enemy and three walls at %s" % [tag, str(YARD_COVERS)], layout_ok,
			"expected 1 enemy and walls %s, got %d enemies, walls %s" % [str(YARD_COVERS), main.enemies.size(), str(at)])
	var wall := _cover_at(wall_pos)
	var want := _expected_point(wall_pos, p_pos)
	_check("%s setup: the wall at %s exists and is intact" % [tag, str(wall_pos)], wall != null and wall.stage == 0,
		"expected a stage-0 cover, got %s" % ("none" if wall == null else "stage %d" % wall.stage))
	if wall == null:
		await _free(main)
		return

	var s := []
	await physics_frame
	s.append(_sample(main, e0))
	e0.take_damage(25)                          # first hit: 50 / 75, above 40 %
	var h1: int = s[-1].k
	var hp1: int = e0.health
	for i in _ticks(0.4):
		await physics_frame
		s.append(_sample(main, e0))
	e0.take_damage(25)                          # second hit: 25 / 75, at or below 40 %
	var h: int = s[-1].k
	var hp2: int = e0.health
	for i in _ticks(DEADLINE + HOLD + 0.5):
		await physics_frame
		s.append(_sample(main, e0))

	var seq_ok: bool = s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			seq_ok = false
	_check("%s sampler: one sample per physics tick, k = 0..%d" % [tag, s.size() - 1], seq_ok,
		"first k=%d last k=%d" % [s[0].k, s[-1].k])
	var mx: int = e0.max_health
	_check("%s precondition: health 50/75 after the first hit (> 40 %%), 25/75 after the second (<= 40 %%)" % tag,
		hp1 == 50 and hp2 == 25 and mx == 75 and float(hp1) > HURT_RATIO * mx and float(hp2) <= HURT_RATIO * mx,
		"expected 50 and 25 of 75, got %d and %d of %d" % [hp1, hp2, mx])
	var p_bad := []
	var seen := []
	var presses := []
	for x in s:
		if x.pdead or x.ppos != p_pos:
			p_bad.append("k=%d dead=%s at %s" % [x.k, str(x.pdead), str(x.ppos)])
		if x.sees:
			seen.append(x.k)
		if x.press:
			presses.append(x.k)
	_check("%s precondition: YunqiZ alive and at %s on every tick" % [tag, str(p_pos)], p_bad.is_empty(),
		"expected alive and still, got %s" % str(p_bad.slice(0, 3)))
	_info("%s ticks the test ray reached YunqiZ: %d; e0 presses: %s" % [tag, seen.size(), str(presses)])

	# R5(a): not hurt enough -> no cover.
	var early := []
	for x in s:
		if x.k <= h and x.state == FSM.State.TAKE_COVER:
			early.append("k=%d" % x.k)
	_check("%s R5(a) no TAKE_COVER at 50/75 health (ticks %d..%d)" % [tag, h1, h], early.is_empty(),
		"expected not TAKE_COVER, got %s" % str(early.slice(0, 5)))

	# R5(b): TAKE_COVER within one decision tick of the second hit.
	var sw := -1
	for x in s:
		if x.k > h and x.state == FSM.State.TAKE_COVER:
			sw = x.k
			break
	_info("%s second hit after sample h=%d; TAKE_COVER first at k=%d" % [tag, h, sw])
	_check("%s R5(b) TAKE_COVER at h < k <= h + %d (one decision tick of 0.1 s)" % [tag, dperiod],
		sw > h and sw <= h + dperiod, "expected switch in [%d, %d], got k=%d" % [h + 1, h + dperiod, sw])
	if sw < 0:
		await _free(main)
		return
	var left := []
	for x in s:
		if x.k >= sw and x.state != FSM.State.TAKE_COVER:
			left.append("k=%d %s" % [x.k, _sname(x.state)])
	_check("%s R5(c) TAKE_COVER on every tick after the switch" % tag, left.is_empty(),
		"expected TAKE_COVER, got %s" % str(left.slice(0, 5)))

	# R5(d): the chosen point is the far side of the wall, from the brief's formula.
	var cp_bad := []
	for x in s:
		if x.k >= sw and x.state == FSM.State.TAKE_COVER and x.cp.distance_to(want) > 0.5:
			cp_bad.append("k=%d cp=%s" % [x.k, str(x.cp)])
	_check("%s R5(d) cover point = wall + (wall - YunqiZ).normalized() * 44 = %s on every TAKE_COVER tick (0.5 px)" % [tag, str(want)],
		cp_bad.is_empty(), "expected %s, got %s" % [str(want), str(cp_bad.slice(0, 5))])

	# R5(e): stopped within 16 px of the far side within 6 s.
	var stop_i := -1
	for i in s.size():
		var x: Dictionary = s[i]
		if x.k >= sw and x.k <= sw + _ticks(DEADLINE) and x.move == Vector2.ZERO and x.pos.distance_to(want) <= ARRIVE:
			stop_i = i
			break
	var last: Dictionary = s[-1]
	_check("%s R5(e) within 6 s of the switch, move_dir == 0 and within 16 px of the far-side point" % tag, stop_i >= 0,
		("stopped at k=%d" % s[stop_i].k) if stop_i >= 0 else "expected a stop by k=%d, got none; at k=%d e0 at %s, %.1f px from %s, move %s" % [
		sw + _ticks(DEADLINE), last.k, str(last.pos), last.pos.distance_to(want), str(want), str(last.move)])
	if stop_i < 0:
		await _free(main)
		return
	var st: Dictionary = s[stop_i]
	_info("%s stopped at k=%d (%.2f s after the switch) at %s, %.2f px from the far-side point" % [
		tag, st.k, float(st.k - sw) / rate, str(st.pos), st.pos.distance_to(want)])
	var near := _nearest_standing(st.pos)
	_check("%s R5(f) the wall hidden behind is the nearest standing wall to the stopped tank" % tag, near == wall,
		"expected the wall at %s, got %s" % [str(wall_pos), "none" if near == null else str(near.global_position)])
	var dot: float = (st.pos - wall_pos).dot(p_pos - wall_pos)
	_check("%s R5(g) far side: (tank - cover) . (player - cover) < 0" % tag, dot < 0.0,
		"expected < 0, got %.1f (tank %s, cover %s, player %s)%s" % [dot, str(st.pos), str(wall_pos), str(p_pos),
		"" if dot < 0.0 else " - the tank is on YunqiZ's side of the wall"])
	var hold_bad := []
	for i in range(stop_i, mini(stop_i + _ticks(HOLD) + 1, s.size())):
		var x: Dictionary = s[i]
		if x.move != Vector2.ZERO or x.pos.distance_to(want) > ARRIVE or x.pos.distance_to(st.pos) > 0.01:
			hold_bad.append("k=%d move=%s at %s" % [x.k, str(x.move), str(x.pos)])
	_check("%s R5(h) stays stopped at that spot for 1 s after arriving" % tag,
		stop_i + _ticks(HOLD) < s.size() and hold_bad.is_empty(),
		"expected still, got %s" % str(hold_bad.slice(0, 5)))
	await _free(main)


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(DECISION_TICK * rate)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d physics ticks" % [rate, Engine.max_fps, dperiod])
	await _case("R5 yard:", "res://scenes/ai_cover_yard.tscn", YARD_E0, Vector2(620, 660), Vector2(600, 250), true)
	await _case("R5 main:", "res://scenes/main.tscn", Vector2(560, 190), Vector2(600, 560), Vector2(560, 370), false)
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
