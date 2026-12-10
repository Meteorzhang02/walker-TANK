extends SceneTree
## A9 rule R11 (CHANGE-BRIEF.md R5): a tank is *blocked* when its move_dir is non-zero and it moved less
## than 2 px over the last 0.5 s. R11: in either scenario, no tank stays blocked for more than 1.0 s.
## Run: bash scripts/run-test.sh test_ai_r11_unstick.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): a fresh scene per case (scenes/ai_cover_yard.tscn or
## scenes/main.tscn), ai_seed set before it enters the tree, YunqiZ and e0 placed before the first tick;
## YunqiZ gets no input (he stands still). Every direct write is labelled "SETUP:". The
## test reads state, positions and move_dir only, and casts its own rays; it never calls an AI function.
##
## Blocked (brief R5 item 2), computed by the test every physics tick k for every enemy:
##   move_dir(k) != 0  and  |pos(k) - pos(k - 0.5 s)| < 2 px.
## R11: the longest run of consecutive blocked ticks is <= 1.0 s (rate ticks).
## "A wall ahead" (precondition): the test's own shape query, a circle of the tank's radius 4 px further
## along move_dir (mask 1), overlaps a cover; it shows the wall lies between e0 and where it is steering.
## (A thin ray is not enough: in the CHASE cases the ray to YunqiZ clears the wall's end by 1 px, but the
## tank's 16.6 px body does not.)
##
## Cases (YunqiZ gets no input in any of them; he stands where he was placed):
##   CHASE: e0 directly above a wall's end corner, 1 px outside it; YunqiZ straight below e0, beyond the
##     wall's end, 330-350 px away (beyond ATTACK_RANGE 300, within SIGHT_RANGE 420). e0's ray to YunqiZ
##     passes 1 px beside the corner, so e0 sees him and chases toward his (last seen) position behind
##     the wall's end; its body runs into the corner.
##   PATROL: the game's own patrol area (no arena write). The seed is fixed, so e0's first waypoint is
##     always WP1; e0 starts just in front of a wall, straight above WP1, so the wall lies between e0 and
##     its waypoint. YunqiZ is far away (> 420 px), unseen.
## R11 is checked for every enemy in the scene (the others are held still by target = null).

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const RADIUS := 16.6                  # tank.gd line 13
const AHEAD := 4.0                    # px ahead along move_dir for the "wall ahead" shape query
const BLOCK_DIST := 2.0               # brief R5 item 2
const BLOCK_WINDOW := 0.5             # brief R5 item 2 (s)
const BLOCK_LIMIT := 1.0              # brief R5 item 2, R11 (s)
## With ai_seed 9154, e0's first PATROL waypoint is WP1 (game arena Rect2(90, 90, 1100, 540), enemy.gd
## line 9), with a 3.63 s waypoint timer; found once by running the same RandomNumberGenerator calls
## outside the test. The test does not depend on that prediction: its preconditions observe a wall
## ahead of e0 while it patrols.
const SEED := 9154
const WP1 := Vector2(818.6, 567.5)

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


func _sname(st: int) -> String:
	return FSM.State.keys()[st]


func _ray_first(e: Node, to: Vector2, mask: int) -> Object:
	var q := PhysicsRayQueryParameters2D.create(e.global_position, to, mask, [e.get_rid()])
	var hit: Dictionary = e.get_world_2d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else hit.collider


## The test's own shape query: a circle of the tank's radius, AHEAD px further along move_dir, on mask 1.
## True when it overlaps a cover, i.e. the next few px of e0's path are inside a wall.
func _wall_ahead(e: Node) -> bool:
	if e.move_dir == Vector2.ZERO:
		return false
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = circle
	q.transform = Transform2D(0.0, e.global_position + e.move_dir.normalized() * AHEAD)
	q.collision_mask = 1
	q.exclude = [e.get_rid()]
	for hit in e.get_world_2d().direct_space_state.intersect_shape(q, 8):
		if hit.collider != null and hit.collider.is_in_group("covers"):
			return true
	return false


func _free(node: Node) -> void:
	node.queue_free()
	await process_frame
	await process_frame


## One case. cfg keys: scene, e0, player, hold (true: e0's arena is a zero box at its start, so PATROL
## holds it still until it notices YunqiZ; false: the game's arena, untouched), seconds, want (the state
## in which a wall must be ahead of e0).
func _case(tag: String, cfg: Dictionary) -> void:
	var main = load(cfg.scene).instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null           # SETUP: other enemies are bodies only; the guard holds them still (as test_ai_pin.gd)
	main.player.global_position = cfg.player    # SETUP: YunqiZ placed before the first tick (brief §4.3)
	e0.global_position = cfg.e0                 # SETUP: e0 placed before the first tick
	if cfg.hold:
		e0.arena = Rect2(cfg.e0, Vector2.ZERO)  # SETUP (brief R2 item 3): PATROL holds e0 still before it notices YunqiZ
	var enemies: Array = main.enemies
	var pos := []                               # pos[j] = Array of positions per tick for enemy j
	var blocked := []                           # blocked[j] = Array of bool per tick
	for j in enemies.size():
		pos.append([])
		blocked.append([])
	var s := []                                 # e0 samples
	var win := _ticks(BLOCK_WINDOW)
	for i in _ticks(cfg.seconds):
		await physics_frame
		for j in enemies.size():
			var e = enemies[j]
			pos[j].append(e.global_position)
			var n: int = pos[j].size()
			var b: bool = n > win and e.move_dir != Vector2.ZERO and e.global_position.distance_to(pos[j][n - 1 - win]) < BLOCK_DIST
			blocked[j].append(b)
		var p = main.player
		s.append({
			"k": roundi(e0._t * rate),
			"state": e0.state,
			"pos": e0.global_position,
			"move": e0.move_dir,
			"ahead": _wall_ahead(e0),
			"sees": _ray_first(e0, p.global_position, 1 | 2) == p,
			"dist": e0.global_position.distance_to(p.global_position),
			"pdead": p.is_dead,
		})

	# Trace, every 0.25 s.
	for x in s:
		if x.k % _ticks(0.25) == 0:
			_info("%s k=%d %s pos=(%.1f, %.1f) move=(%.2f, %.2f) ahead=%s sees=%s dist=%.1f blocked=%s" % [
				tag, x.k, _sname(x.state), x.pos.x, x.pos.y, x.move.x, x.move.y, str(x.ahead), str(x.sees), x.dist,
				str(blocked[0][x.k - s[0].k] if x.k - s[0].k < blocked[0].size() else false)])

	var seq_ok: bool = s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			seq_ok = false
	_check("%s sampler: one sample per physics tick, k = 0..%d" % [tag, s.size() - 1], seq_ok,
		"first k=%d last k=%d" % [s[0].k, s[-1].k])
	var dead := false
	for x in s:
		if x.pdead:
			dead = true
	_check("%s precondition: YunqiZ alive on every tick" % tag, not dead)
	var ahead_k := -1
	for x in s:
		if x.state == cfg.want and x.ahead:
			ahead_k = x.k
			break
	_check("%s precondition: in %s with a wall ahead of e0 (between e0 and where it steers)" % [tag, _sname(cfg.want)],
		ahead_k >= 0, "expected a tick in %s with a cover overlapping e0's circle %.0f px along move_dir, none" % [_sname(cfg.want), AHEAD])
	if cfg.want == FSM.State.PATROL:
		var not_patrol := []
		for x in s:
			if x.state != FSM.State.PATROL:
				not_patrol.append("k=%d %s" % [x.k, _sname(x.state)])
		_check("%s precondition: e0 in PATROL on every tick (YunqiZ unseen)" % tag, not_patrol.is_empty(),
			"expected PATROL throughout, got %s" % str(not_patrol.slice(0, 5)))
	else:
		var chase_k := -1
		for x in s:
			if x.state == FSM.State.CHASE:
				chase_k = x.k
				break
		_check("%s precondition: e0 entered CHASE" % tag, chase_k >= 0, "expected CHASE, none")

	# R11, per enemy: longest run of consecutive blocked ticks.
	for j in enemies.size():
		var best := 0
		var best_end := -1
		var run := 0
		for i in blocked[j].size():
			if blocked[j][i]:
				run += 1
				if run > best:
					best = run
					best_end = i
			else:
				run = 0
		var where := ""
		if best > 0:
			var st: Dictionary = s[best_end - best + 1]
			where = " from k=%d to k=%d, e0 state %s at start, pos (%.1f, %.1f)" % [
				best_end - best + 1, best_end, _sname(st.state) if j == 0 else "-", pos[j][best_end].x, pos[j][best_end].y]
		_check("%s R11 enemy %d never blocked for more than %.1f s" % [tag, j, BLOCK_LIMIT], best <= _ticks(BLOCK_LIMIT),
			"expected a longest blocked run <= %d ticks, got %d ticks (%.2f s)%s" % [_ticks(BLOCK_LIMIT), best, best / float(rate), where])
	await _free(main)


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d, max_fps = %d" % [rate, Engine.max_fps])
	var C := FSM.State.CHASE
	var P := FSM.State.PATROL
	var yard := "res://scenes/ai_cover_yard.tscn"
	var lvl := "res://scenes/main.tscn"
	# Yard W2 (600, 250): box x 563.7..636.3, y 239..261 (cover.gd line 28).
	# CHASE: e0 1 px right of W2's right end (x 636.3); YunqiZ 352 px straight below it, beyond the end.
	await _case("R11 yard CHASE:", {"scene": yard, "e0": Vector2(637.3, 200), "player": Vector2(637.3, 552),
		"hold": true, "seconds": 6.0, "want": C})
	# PATROL: e0 straight above W3 (840, 250) (box x 803.7..876.3, y 239..261), at x = its first waypoint's x.
	await _case("R11 yard PATROL:", {"scene": yard, "e0": Vector2(WP1.x, 205), "player": Vector2(150, 610),
		"hold": false, "seconds": 6.0, "want": P})
	# Level cover (560, 370): box x 523.7..596.3, y 359..381. Its left end is used for CHASE, because the
	# cover at (620, 610) lies below the right end and would block the ray to YunqiZ.
	await _case("R11 level CHASE:", {"scene": lvl, "e0": Vector2(522.7, 320), "player": Vector2(522.7, 670),
		"hold": true, "seconds": 6.0, "want": C})
	# PATROL: e0 straight above the cover at (820, 230) (box x 783.7..856.3, y 219..241), at x = WP1.x.
	await _case("R11 level PATROL:", {"scene": lvl, "e0": Vector2(WP1.x, 185), "player": Vector2(150, 610),
		"hold": false, "seconds": 6.0, "want": P})
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
