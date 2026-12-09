extends SceneTree
## A9 budget (CHANGE-BRIEF.md §6, revised by R4): <= 0.05 ms of CPU per enemy per physics tick at 12
## enemies, with the debug view off, judged on the WORST case.
## Run: bash scripts/run-test.sh cost_ai.gd 60 300
## The human runs it three times in fresh processes and copies the log between runs.
##
## Measure (brief R4 item 1): the wall time between consecutive physics_frame signals
## (Time.get_ticks_usec()), unpaced headless, i.e. the CPU time of one whole iteration. This decides the
## budget line. Performance.TIME_PHYSICS_PROCESS is still sampled and printed, labelled "monitor, updates
## once per second, not used for the budget" (it read 0 on every tick in logs/cost_ai_run2.log).
##
## Conditions, in this order, in one process; each: WARMUP physics ticks, then TICKS measured ticks.
##   (a) control: an empty Node2D as the only scene.
##   (b) worst case (R4 item 2): scenes/main.tscn, 12 enemies on a ring around YunqiZ, each 200-400 px
##       from him in the open with a clear ray, so every one is in CHASE or ATTACK and casts rays.
##       YunqiZ is kept alive by a labelled SETUP write. The engaged count (state CHASE or ATTACK) is
##       recorded on every measured tick; "WORST CASE NOT REACHED" is printed if fewer than 12 are
##       engaged on more than 5 % of measured ticks.
##   (c) the same 12 and the same setup, every enemy's target = null: enemy.gd's priority-0 guard holds
##       them (no FSM tick, no ray), so (b - c) / 12 is the AI alone.
##   (d) mixed case, as measured in session 9 (logs/cost_ai_run2.log): YunqiZ at main.gd SPAWN, the old
##       LAYOUT (3 enemies in sight, 9 out of sight), no keep-alive, so YunqiZ can die. Reported beside (b).
## (b - a) / 12 is the brief §6 method (empty-scene baseline) and decides the budget line; it also
## contains the rest of main.tscn (YunqiZ, covers, HUD, audio) and the tanks' own physics.
##
## Per-tick bookkeeping inside the timed interval is the same small read in (b), (c), (d): each enemy's
## state into an array. The per-tick lines are printed after the timed loop, so printing is not timed.
##
## Not a PASS/FAIL test: it always quits 0. run-test.sh turns a SCRIPT ERROR into exit 1.
## Cost-only setup writes (not gameplay), each marked "# SETUP:" below: main.ai_seed and
## main.enemy_layout before main enters the tree; YunqiZ's position before the first physics tick;
## YunqiZ's health after every physics tick in (b) and (c); every enemy's target = null in (c).
## The debug view is never toggled (World/AIDebug stays hidden; this test checks and prints it).

const FSM := preload("res://scripts/ai/enemy_fsm.gd")
const SCENE := "res://scenes/main.tscn"
const ENEMIES := 12
const WARMUP := 60
const TICKS := 3000
const SEED := 6100
const BUDGET_MS := 0.05
const NOT_REACHED_FRACTION := 0.05

## Worst case: YunqiZ on open ground of main.tscn; 12 enemies at (angle deg, radius px) around him.
## Angles chosen by hand against main.gd COVERS (72.6 x 22 px walls): every ray to YunqiZ misses every
## wall, every enemy is >= 50 px from a wall and inside the bounds, and neighbours are >= 20 deg apart so
## no tank body (radius 16.6) sits on another's ray. Shells cannot hurt other enemies (no friendly fire).
const WORST_CENTER := Vector2(700, 370)
const WORST_RING := [
	[0.0, 250.0], [20.0, 250.0], [60.0, 250.0], [80.0, 250.0], [105.0, 200.0], [130.0, 250.0],
	[150.0, 250.0], [200.0, 250.0], [230.0, 250.0], [260.0, 250.0], [285.0, 250.0], [335.0, 250.0],
]
## Mixed case (session 9 LAYOUT, unchanged): the first three are within 420 px of YunqiZ's SPAWN
## (150, 610) with a clear line; the other nine start out of sight, today's three ENEMY_SPAWNS among them.
const MIXED_LAYOUT := [
	Vector2(420, 640), Vector2(150, 330), Vector2(460, 560),
	Vector2(1120, 140), Vector2(1090, 580), Vector2(660, 130),
	Vector2(960, 120), Vector2(1180, 640), Vector2(700, 480),
	Vector2(440, 130), Vector2(1180, 260), Vector2(760, 340),
]

const CONDS := ["a_empty", "b_worst", "c_target_null", "d_mixed"]
var _results := {}   # condition -> Dictionary


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("cost_ai: machine OS %s | CPU %s (%d logical cores) | Godot %s" % [OS.get_name(),
		OS.get_processor_name(), OS.get_processor_count(), Engine.get_version_info().string])
	print("cost_ai: physics ticks per second %d, max_fps %d, %d enemies, %d warm-up + %d measured ticks per condition" % [
		Engine.physics_ticks_per_second, Engine.max_fps, ENEMIES, WARMUP, TICKS])

	# (a) control
	var empty := Node2D.new()
	empty.name = "Empty"
	root.add_child(empty)
	print("(a) a_empty: empty Node2D")
	_results["a_empty"] = await _measure(null, false)
	empty.queue_free()
	await process_frame
	await process_frame

	# (b) worst case
	var main_b = _make_main(_worst_layout())
	root.add_child(main_b)
	main_b.player.global_position = WORST_CENTER   # SETUP: YunqiZ on open ground, before the first physics tick
	print("(b) b_worst: 12 enemies engaged, YunqiZ kept alive")
	_report_setup(main_b)
	_results["b_worst"] = await _measure(main_b, true)
	await _free_main(main_b)

	# (c) the same 12, target = null
	var main_c = _make_main(_worst_layout())
	root.add_child(main_c)
	main_c.player.global_position = WORST_CENTER   # SETUP: same placement as (b)
	for e in main_c.enemies:
		e.target = null                  # SETUP: enemy.gd guard holds the tank; the AI does not run
	print("(c) c_target_null: the same 12, target = null")
	_report_setup(main_c)
	_results["c_target_null"] = await _measure(main_c, true)
	await _free_main(main_c)

	# (d) mixed case (session 9)
	var main_d = _make_main(MIXED_LAYOUT)
	root.add_child(main_d)
	print("(d) d_mixed: session-9 layout, YunqiZ at SPAWN, no keep-alive")
	_report_setup(main_d)
	_results["d_mixed"] = await _measure(main_d, false)
	await _free_main(main_d)

	# ---------------------------------------------------------------- results
	print("--- monitor, updates once per second, not used for the budget: Performance.TIME_PHYSICS_PROCESS, ms")
	for c in CONDS:
		var r: Dictionary = _results[c]
		print("MONITOR %s mean %.4f sd %.4f max %.4f (n %d, non-zero %d)  [monitor, updates once per second, not used for the budget]" % [
			c, r.mmean, r.msd, r.mmax, r.n, r.mnonzero])

	print("--- wall time between physics_frame signals, ms per tick (whole iteration, unpaced) — used for the budget")
	for c in CONDS:
		var r: Dictionary = _results[c]
		print("WALL %s mean %.4f sd %.4f max %.4f (n %d, %.3f s)" % [c, r.wmean, r.wsd, r.wmax, r.n, r.secs])
	var a: float = _results.a_empty.wmean
	var b: float = _results.b_worst.wmean
	var c_: float = _results.c_target_null.wmean
	var d: float = _results.d_mixed.wmean
	var ba := (b - a) / ENEMIES
	var bc := (b - c_) / ENEMIES
	print("WALL per enemy (b-a)/%d = %.4f ms   (worst case; brief §6 method: empty-scene baseline)" % [ENEMIES, ba])
	print("WALL per enemy (b-c)/%d = %.4f ms   (worst case; the AI alone: same scene, target = null)" % [ENEMIES, bc])
	print("WALL per enemy (d-a)/%d = %.4f ms, (d-c)/%d = %.4f ms   (mixed case, for comparison only)" % [
		ENEMIES, (d - a) / ENEMIES, ENEMIES, (d - c_) / ENEMIES])

	var rb: Dictionary = _results.b_worst
	var short: int = rb.short_ticks
	var limit := int(floor(NOT_REACHED_FRACTION * TICKS))
	print("worst case: fewer than 12 engaged on %d of %d measured ticks (limit %d = %d %%); min engaged %d" % [
		short, TICKS, limit, int(NOT_REACHED_FRACTION * 100), rb.min_engaged])
	if short > limit:
		print("!!!!!!!! WORST CASE NOT REACHED: fewer than 12 enemies engaged on %d of %d ticks (> %d %%); the budget line below does not measure the worst case !!!!!!!!" % [
			short, TICKS, int(NOT_REACHED_FRACTION * 100)])
	print("budget %.2f ms per enemy per tick (worst case, wall): %s   ((b-a)/%d = %.4f ms)" % [
		BUDGET_MS, "PASS" if ba <= BUDGET_MS else "OVER", ENEMIES, ba])
	quit(0)


func _worst_layout() -> Array:
	var lay := []
	for ar in WORST_RING:
		lay.append(WORST_CENTER + Vector2.from_angle(deg_to_rad(ar[0])) * ar[1])
	return lay


func _make_main(layout: Array):
	var main = load(SCENE).instantiate()
	var lay: Array[Vector2] = []
	for p in layout:
		lay.append(p)
	main.enemy_layout = lay                  # SETUP: 12 enemies via the layout export (brief R2 item 4)
	main.ai_seed = SEED                      # SETUP: repeatable patrol routes (brief §4.3)
	return main


func _report_setup(main) -> void:
	var dbg = main.world.get_node_or_null("AIDebug")
	print("      %d enemies, debug view %s, YunqiZ at %s" % [main.enemies.size(),
		"missing" if dbg == null else ("ON" if dbg.visible else "off"), main.player.global_position])
	var parts := []
	for e in main.enemies:
		parts.append("%.0f" % e.global_position.distance_to(main.player.global_position))
	print("      enemy distances to YunqiZ at start (px): %s" % ", ".join(parts))


## WARMUP + TICKS physics ticks; one sample per physics_frame after the warm-up.
## keep_alive: the SETUP write that keeps YunqiZ alive, right after each physics_frame. It is inside the
## timed interval (a single int write), in (b) and (c) alike.
func _measure(main, keep_alive: bool) -> Dictionary:
	for i in WARMUP:
		await physics_frame
		if keep_alive:
			main.player.health = main.player.max_health   # SETUP: keep YunqiZ alive (worst case, brief R4 item 2)
	var mon := PackedFloat64Array()
	var walls := PackedFloat64Array()
	var states := PackedInt32Array()       # TICKS * ENEMIES, read only
	var ai_ticks := 0
	var n_enemies: int = 0 if main == null else main.enemies.size()
	var t_start := Time.get_ticks_usec()
	var last := t_start
	for i in TICKS:
		await physics_frame
		var now := Time.get_ticks_usec()
		walls.append((now - last) / 1000.0)
		last = now
		mon.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
		if main != null:
			if keep_alive:
				main.player.health = main.player.max_health   # SETUP: keep YunqiZ alive (worst case, brief R4 item 2)
			if main.enemies[0].target != null and not main.player.is_dead and not main.level_won:
				ai_ticks += 1
			for e in main.enemies:
				states.append(e.state)
	var secs := (last - t_start) / 1e6

	var r := {"n": TICKS, "secs": secs, "short_ticks": 0, "min_engaged": 0}
	r.wmean = _mean(walls)
	r.wsd = _sd(walls, r.wmean)
	r.wmax = _max(walls)
	r.mmean = _mean(mon)
	r.msd = _sd(mon, r.mmean)
	r.mmax = _max(mon)
	var nz := 0
	for v in mon:
		if v > 0.0:
			nz += 1
	r.mnonzero = nz
	print("      measured %d ticks in %.3f s of wall time; monitor non-zero on %d ticks; Engine fps %d" % [
		TICKS, secs, nz, Engine.get_frames_per_second()])
	if main == null:
		return r

	# Per-tick engagement and the state mix, printed now (after the timed loop).
	var names: Array = FSM.State.keys()
	var mix := {}
	for k in names:
		mix[k] = 0
	var short := 0
	var min_eng := n_enemies
	var tag: String = "b" if keep_alive and main.enemies[0].target != null else ("c" if keep_alive else "d")
	for i in TICKS:
		var eng := 0
		for j in n_enemies:
			var s := states[i * n_enemies + j]
			mix[names[s]] += 1
			if s == FSM.State.CHASE or s == FSM.State.ATTACK:
				eng += 1
		if eng < n_enemies:
			short += 1
		min_eng = mini(min_eng, eng)
		if tag == "b":
			print("ENGAGED %s tick %d: %d/%d%s" % [tag, i + 1, eng, n_enemies, "" if eng == n_enemies else "  <-- not all engaged"])
	r.short_ticks = short
	r.min_engaged = min_eng
	var parts := []
	for k in mix:
		parts.append("%s %.2f" % [k, float(mix[k]) / TICKS])
	var dead := 0
	for e in main.enemies:
		if e.is_dead:
			dead += 1
	print("      engaged (CHASE or ATTACK): all %d on %d of %d ticks, min %d" % [n_enemies, TICKS - short, TICKS, min_eng])
	print("      AI could run on %d of %d measured ticks; mean enemies per state: %s; dead enemies %d; YunqiZ health %d, dead %s" % [
		ai_ticks, TICKS, ", ".join(parts), dead, main.player.health, main.player.is_dead])
	return r


func _free_main(main) -> void:
	var wait := 0
	while main.player.is_dead and wait < 240:   # let the respawn timer finish before freeing
		await physics_frame
		wait += 1
	main.queue_free()
	await process_frame
	await process_frame


func _mean(a) -> float:
	if a.is_empty():
		return 0.0
	var s := 0.0
	for x in a:
		s += x
	return s / a.size()


func _sd(a, m: float) -> float:
	if a.size() < 2:
		return 0.0
	var s := 0.0
	for x in a:
		s += (x - m) * (x - m)
	return sqrt(s / (a.size() - 1))


func _max(a) -> float:
	var m := -INF
	for x in a:
		m = maxf(m, x)
	return 0.0 if a.is_empty() else m
