extends SceneTree
## A9 step 1 pin: what scripts/enemy.gd does TODAY, before the state machine replaces _think().
## Plan: prompts/a9/session-2-result.txt section 2, scenarios P1-P9.
## Run: bash scripts/run-test.sh test_ai_pin.gd 30|60|144
##
## How it drives the game: one fresh scenes/main.tscn per scenario (P4: a standalone enemy, no main).
## e0 = main.enemies[0] is the tank under test. Every position and value is written right after
## root.add_child(), before the first physics tick, and each such write is labelled "SETUP:".
## YunqiZ gets no input, so he stands still. No enemy method is called; the test only reads.
##
## Tick index. k = round(e0._t * physics_ticks_per_second): tank.gd adds delta to _t once per physics
## tick (line 161), so k is the number of ticks e0 has run. Sample k is read at the physics_frame
## signal that starts tick k+1, so it holds the result of tick k. Physics is 60 Hz at every
## --fixed-fps (brief R2 item 1); the rate is read from Engine.physics_ticks_per_second, never assumed.
##
## Press tick: the tick try_fire() succeeded = a sample with _weapon == FIRING and _fire_ticks == 0
## (try_fire sets _fire_ticks = 0; the next tick's _weapon_tick makes it 1).
##
## Line of sight is recorded every tick by the test's own ray, built exactly like the query in
## enemy.gd line 37 (mask 1 | 2, the enemy's own RID excluded, true only if the first hit is the target).
## The test never calls the enemy's own line-of-sight function.

const EnemyScript := preload("res://scripts/enemy.gd")
const TankScript := preload("res://scripts/tank.gd")

# Geometry, checked against main.gd COVERS (cover box 72.6 x 22, cover.gd line 28) and the other
# enemies' spawns. Each scenario also asserts its line-of-sight precondition on every tick.
const ROW_Y := 440.0                    # open row: no cover box spans y = 440
const OPEN_E := Vector2(500, ROW_Y)
const OPEN_P := Vector2(700, ROW_Y)     # 200 px right of OPEN_E
const WALL_E := Vector2(560, 270)       # straight above the cover at (560, 370)
const WALL_P := Vector2(560, 470)       # straight below it, 200 px from WALL_E
const FAR_Y := 100.0                    # open row near the top; e2 at (660, 130) is 30 px off the ray
const FAR_P := Vector2(950, FAR_Y)
const E_650 := Vector2(300, FAR_Y)      # 650 px from FAR_P
const E_750 := Vector2(200, FAR_Y)      # 750 px from FAR_P

const AIM_OFF_MAX := 0.15               # enemy.gd line 31
const FIRE_RANGE := 700.0               # enemy.gd line 31

var passed := 0
var failed := 0
var rate := 60
var delta := 1.0 / 60.0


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


## First collider of the same ray query as enemy.gd line 37, or null.
func _ray_first(e: Node, target: Node) -> Object:
	var q := PhysicsRayQueryParameters2D.create(e.global_position, target.global_position, 1 | 2, [e.get_rid()])
	var hit: Dictionary = e.get_world_2d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else hit.collider


## Reads e every physics tick: n + 1 samples, k = 0 (before e's first tick) to k = n.
func _record(e: Node, target: Node, n: int) -> Array:
	var samples := []
	for i in n + 1:
		await physics_frame
		var to_t: Vector2 = target.global_position - e.global_position
		var first = _ray_first(e, target)
		samples.append({
			"k": roundi(e._t * rate),
			"pos": e.global_position,
			"move": e.move_dir,
			"aim": e.aim_angle,
			"reload": e.reload_left,
			"press": e._weapon == e.Weapon.FIRING and e._fire_ticks == 0,
			"dist": to_t.length(),
			"off": absf(wrapf(e.aim_angle - to_t.angle(), -PI, PI)),
			"sees": first == target,
			"first": first,
		})
	return samples


func _press_ticks(s: Array) -> Array:
	var out := []
	for x in s:
		if x.press:
			out.append(x.k)
	return out


func _check_sampling(tag: String, s: Array) -> void:
	var ok: bool = s.size() > 0 and s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			ok = false
	_check("%s sampler: one sample per physics tick, k = 0..%d" % [tag, s.size() - 1], ok,
		"first k=%s last k=%s" % [str(s[0].k) if s.size() > 0 else "-", str(s[-1].k) if s.size() > 0 else "-"])


## Checked from k = 1. Sample k = 0 is read before any physics step has run since the setup moved the
## bodies, and there the ray does not yet see them at their new positions (measured: the k = 0 ray missed
## YunqiZ in P2-P9). It is printed as INFO, not asserted.
func _check_sees_every_tick(tag: String, s: Array, want: bool) -> void:
	var bad := []
	for i in range(1, s.size()):
		if s[i].sees != want:
			bad.append(s[i].k)
	_info("%s ray at k=0 (before the first physics step): sees=%s" % [tag, str(s[0].sees)])
	_check("%s precondition: test ray %s YunqiZ on every tick k >= 1" % [tag, "reaches" if want else "does not reach"],
		bad.is_empty(), "failing k=%s" % str(bad) if not bad.is_empty() else "%d ticks" % (s.size() - 1))


## P1-P4: the guard in enemy.gd lines 19-21. Must not change in A9.
func _check_frozen(tag: String, s: Array, fired: Array, sound_delta: int) -> void:
	var pos0: Vector2 = s[0].pos
	var aim0: float = s[0].aim
	var still := true
	var zero := true
	var aim_same := true
	for x in s:
		if x.pos != pos0:
			still = false
		if x.move != Vector2.ZERO:
			zero = false
		if x.aim != aim0:
			aim_same = false
	var presses := _press_ticks(s)
	_check("%s position constant over %d ticks" % [tag, s.size() - 1], still, "start=%s end=%s" % [str(pos0), str(s[-1].pos)])
	_check("%s move_dir == ZERO on every tick" % tag, zero)
	_check("%s no press (try_fire never succeeded)" % tag, presses.is_empty(), "press ticks=%s" % str(presses))
	_check("%s no fired signal and no enemy_fire sound" % tag, fired.is_empty() and sound_delta == 0,
		"fired=%s enemy_fire delta=%d" % [str(fired), sound_delta])
	_check("%s aim_angle unchanged" % tag, aim_same, "start=%f end=%f" % [aim0, s[-1].aim])


## A fresh main.tscn with e0 and YunqiZ placed before the first tick.
func _new_main(e0_pos: Vector2, player_pos: Vector2, e0_aim: float) -> Node:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null           # SETUP: e1, e2 are bodies only; the guard holds them still (as test_pins.gd line 73)
	main.player.global_position = player_pos    # SETUP: YunqiZ placed before the first tick (brief §4.3); no input afterwards
	e0.global_position = e0_pos                 # SETUP: e0 placed before the first tick
	e0.arena = Rect2(e0_pos, Vector2.ZERO)      # SETUP (brief R2 item 3): every waypoint is e0's own position, so wander gives move_dir = 0
	e0.reload_left = 0.0                        # SETUP: reloaded (as test_hit_flash.gd line 238); overrides the random first reload of enemy.gd line 15
	e0.aim_angle = e0_aim                       # SETUP: starting turret angle
	return main


## Ends in the process phase of a later frame, so the next scenario is built outside a physics tick and
## its first sample (k = 0) is read before that scenario's first tick. (Resuming on physics_frame here
## put the new nodes into the tick already starting, so k = 0 was never sampled.)
func _free(node: Node) -> void:
	node.queue_free()
	await process_frame
	await process_frame


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	delta = 1.0 / float(rate)
	_info("physics ticks per second = %d, max_fps = %d" % [rate, Engine.max_fps])

	# ---- P1: target == null ----
	var main = _new_main(OPEN_E, OPEN_P, 0.0)
	var e0 = main.enemies[0]
	e0.target = null                            # SETUP: P1 condition (guard: target == null)
	var fired := []
	e0.fired.connect(func(_tank): fired.append(roundi(e0._t * rate)))
	var snd0: int = main.audio.count("enemy_fire")
	var s: Array = await _record(e0, main.player, _ticks(2.0))
	_check_sampling("P1", s)
	_check_sees_every_tick("P1", s, true)
	_check_frozen("P1 target == null:", s, fired, main.audio.count("enemy_fire") - snd0)
	await _free(main)

	# ---- P2: YunqiZ dead ----
	main = _new_main(OPEN_E, OPEN_P, 0.0)
	e0 = main.enemies[0]
	main.player.take_damage(100000)            # SETUP: P2 condition, YunqiZ killed through the game API before tick 1
	_check("P2 precondition: YunqiZ is dead before the first tick", main.player.is_dead)
	fired = []
	e0.fired.connect(func(_tank): fired.append(roundi(e0._t * rate)))
	snd0 = main.audio.count("enemy_fire")
	s = await _record(e0, main.player, _ticks(1.5))   # under the 2 s respawn (main.gd line 276)
	_check_sampling("P2", s)
	_check_sees_every_tick("P2", s, true)
	_check_frozen("P2 YunqiZ dead:", s, fired, main.audio.count("enemy_fire") - snd0)
	# Let main's respawn coroutine finish before main is freed.
	var wait := 0
	while main.player.is_dead and wait < _ticks(4.0):
		await physics_frame
		wait += 1
	await _free(main)

	# ---- P3: level won ----
	main = _new_main(OPEN_E, OPEN_P, 0.0)
	e0 = main.enemies[0]
	main.remaining = 1                          # SETUP (brief R2 item 3, as test_sound_triggers.gd lines 84-87): reach level_won
	main._on_enemy_destroyed(null)              # SETUP: same
	_check("P3 precondition: level_won before the first tick", main.level_won)
	fired = []
	e0.fired.connect(func(_tank): fired.append(roundi(e0._t * rate)))
	snd0 = main.audio.count("enemy_fire")
	s = await _record(e0, main.player, _ticks(2.0))
	_check_sampling("P3", s)
	_check_sees_every_tick("P3", s, true)
	_check_frozen("P3 level won:", s, fired, main.audio.count("enemy_fire") - snd0)
	await _free(main)

	# ---- P4: standalone enemy, world == null ----
	var holder := Node2D.new()
	root.add_child(holder)
	var tgt = TankScript.new()
	tgt.team = "player"
	tgt.position = OPEN_P                       # SETUP: a plain tank as the target
	var lone = EnemyScript.new()
	lone.team = "enemy"
	lone.position = OPEN_E                      # SETUP: placed before the first tick
	lone.aim_angle = 0.0                        # SETUP: aimed at the target
	lone.target = tgt                           # SETUP: a live target; world stays null
	holder.add_child(tgt)
	holder.add_child(lone)
	lone.reload_left = 0.0                      # SETUP: reloaded (after _ready's random first reload)
	_check("P4 precondition: world == null and target alive", lone.world == null and not tgt.is_dead)
	fired = []
	lone.fired.connect(func(_tank): fired.append(roundi(lone._t * rate)))
	s = await _record(lone, tgt, _ticks(2.0))
	_check_sampling("P4", s)
	_check_sees_every_tick("P4", s, true)
	_check_frozen("P4 world == null:", s, fired, 0)
	await _free(holder)

	# ---- P5: open ground, 200 px, aimed, reloaded ----
	main = _new_main(OPEN_E, OPEN_P, (OPEN_P - OPEN_E).angle())
	e0 = main.enemies[0]
	fired = []
	e0.fired.connect(func(_tank): fired.append(roundi(e0._t * rate)))
	s = await _record(e0, main.player, _ticks(4.0))
	_check_sampling("P5", s)
	_check_sees_every_tick("P5", s, true)
	var presses := _press_ticks(s)
	_info("P5 press ticks=%s fired ticks=%s" % [str(presses), str(fired)])
	_check("P5 at least 2 presses in 4 s (so (a) and (b) are not vacuous)", presses.size() >= 2, "presses=%d" % presses.size())
	# (a) On every press tick the four conditions of enemy.gd line 31 held.
	var cond_ok := true
	var cond_detail := ""
	for i in range(1, s.size()):
		if not s[i].press:
			continue
		var reloaded: bool = maxf(0.0, s[i - 1].reload - delta) <= 1e-9
		var ok: bool = reloaded and s[i].dist < FIRE_RANGE and s[i].off < AIM_OFF_MAX and s[i].sees
		if not ok:
			cond_ok = false
			cond_detail += "k=%d reloaded=%s dist=%.2f off=%.4f sees=%s; " % [s[i].k, str(reloaded), s[i].dist, s[i].off, str(s[i].sees)]
	_check("P5(a) every press: reloaded, < 700 px, aim off < 0.15 rad, line of sight", cond_ok, cond_detail)
	# (b) The reload written right after each press is reload_time + [0, 1] (enemy.gd line 33).
	var rl_ok := true
	var rl_vals := []
	for x in s:
		if x.press:
			rl_vals.append(snappedf(x.reload, 0.0001))
			if x.reload < e0.reload_time - 1e-6 or x.reload > e0.reload_time + 1.0 + 1e-6:
				rl_ok = false
	_check("P5(b) reload after each press in [reload_time, reload_time + 1] = [%.1f, %.1f]" % [e0.reload_time, e0.reload_time + 1.0],
		rl_ok, "values=%s" % str(rl_vals))
	var p5_zero := true
	for x in s:
		if x.move != Vector2.ZERO:
			p5_zero = false
	_check("P5(c) move_dir == ZERO on every tick", p5_zero)
	# Measured today: the first press is on k = 2, not k = 1 (the plan's guess). On tick 1 e0's own ray
	# runs before any physics step since the setup moved the bodies and misses YunqiZ (the test's own
	# ray at k = 0 misses too, see the INFO line); from tick 2 it sees him. My inference, not traced in
	# the engine source: the physics space picks up the new positions at the step.
	# [RE-PINNED A9] old value: first press on tick k = 2 (the first tick e0's ray can see YunqiZ).
	# Now (brief R3 item 2): the FSM fires only once a decision tick has put e0 in ATTACK, so the first
	# press is on the first decision tick, the first k with k * delta >= DECISION_TICK (6 at 60 Hz).
	var first_decision := ceili((EnemyScript.EnemyFSM.DECISION_TICK - 1e-9) * rate)
	_check("P5(d) first press on the first decision tick k = %d" % first_decision, presses.size() > 0 and presses[0] == first_decision,
		"first press k=%s" % (str(presses[0]) if presses.size() > 0 else "none"))
	await _free(main)

	# ---- P6: intact wall between, 200 px ----
	main = _new_main(WALL_E, WALL_P, 0.0)       # aim 0 = pointing right, pi/2 off the target
	e0 = main.enemies[0]
	s = await _record(e0, main.player, _ticks(3.0))
	_check_sampling("P6", s)
	var wall_ok := true
	for x in s:
		if x.first == null or not x.first.has_method("take_hit") or x.first.stage != 0:
			wall_ok = false
	_check("P6 precondition: the first ray hit is an intact (stage 0) cover on every tick", wall_ok)
	_check("P6 distance 200 px", absf(s[0].dist - 200.0) < 0.01, "dist=%.3f" % s[0].dist)
	presses = _press_ticks(s)
	_check("P6(a) no press over 3 s behind the wall", presses.is_empty(), "press ticks=%s" % str(presses))
	_info("P6 aim off at k=0: %.4f rad, at the end: %.6f rad" % [s[0].off, s[-1].off])
	# [RE-PINNED A9] old value: turret turned toward YunqiZ through the wall, aim off < 0.15 at the end.
	# Now (brief R3 item 2, R2 item 6): in PATROL the turret follows the movement direction and keeps its
	# angle while stopped; it does not track YunqiZ through the wall.
	_check("P6(b) turret does not track YunqiZ through the wall: aim off >= 0.15 at the end", s[-1].off >= AIM_OFF_MAX,
		"off=%.6f" % s[-1].off)
	await _free(main)

	# ---- P7: open row, 650 px ----
	main = _new_main(E_650, FAR_P, (FAR_P - E_650).angle())
	e0 = main.enemies[0]
	s = await _record(e0, main.player, _ticks(3.0))
	_check_sampling("P7", s)
	_check_sees_every_tick("P7", s, true)
	_check("P7 distance 650 px", absf(s[0].dist - 650.0) < 0.01, "dist=%.3f" % s[0].dist)
	presses = _press_ticks(s)
	# [RE-PINNED A9] old value: fires at 650 px with line of sight (at least 1 press in 3 s).
	# Now (brief R3 item 2): 650 px is beyond SIGHT_RANGE (420 px), so the tank stays in PATROL,
	# and PATROL never fires.
	_check("P7 no press at 650 px in 3 s (beyond the sight range, PATROL never fires)", presses.is_empty(),
		"press ticks=%s" % str(presses))
	await _free(main)

	# ---- P8: open row, 750 px ----
	main = _new_main(E_750, FAR_P, (FAR_P - E_750).angle())
	e0 = main.enemies[0]
	s = await _record(e0, main.player, _ticks(3.0))
	_check_sampling("P8", s)
	_check_sees_every_tick("P8", s, true)
	var aimed := true
	for x in s:
		if x.off >= AIM_OFF_MAX:
			aimed = false
	_check("P8 precondition: distance 750 px and aim off < 0.15 on every tick (only range fails)",
		absf(s[0].dist - 750.0) < 0.01 and aimed, "dist=%.3f" % s[0].dist)
	presses = _press_ticks(s)
	_check("P8 no press at 750 px (beyond 700 px)", presses.is_empty(), "press ticks=%s" % str(presses))
	await _free(main)

	# ---- P9: 200 px, aim pi away ----
	main = _new_main(OPEN_E, OPEN_P, (OPEN_P - OPEN_E).angle() + PI)
	e0 = main.enemies[0]
	s = await _record(e0, main.player, _ticks(3.0))
	_check_sampling("P9", s)
	_check_sees_every_tick("P9", s, true)
	_check("P9 precondition: aim off >= 0.15 after tick 1", s.size() > 1 and s[1].off >= AIM_OFF_MAX,
		"off at k=1: %.4f" % (s[1].off if s.size() > 1 else -1.0))
	var inv_ok := true
	var first_aimed := -1
	for i in range(1, s.size()):
		if first_aimed < 0 and s[i].off < AIM_OFF_MAX:
			first_aimed = s[i].k
		if s[i].press and s[i].off >= AIM_OFF_MAX:
			inv_ok = false
	presses = _press_ticks(s)
	_check("P9 invariant: no press on any tick with aim off >= 0.15", inv_ok, "press ticks=%s" % str(presses))
	_check("P9 at least 1 press once aimed (so the invariant is not vacuous)", presses.size() >= 1)
	_info("P9 first tick with aim off < 0.15: k=%d; first press: k=%s" % [first_aimed,
		str(presses[0]) if presses.size() > 0 else "none"])
	await _free(main)

	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
