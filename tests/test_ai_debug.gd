extends SceneTree
## A9 debug view (CHANGE-BRIEF.md §4.6): World/AIDebug is hidden at start, an injected debug_ai press
## shows it, a second hides it; and it changes nothing: with the same ai_seed and the same scripted
## input, the state sequence and positions are identical with the view on and off.
## Run: bash scripts/run-test.sh test_ai_debug.gd 30|60|144
##
## Two runs in one process, each on a fresh scenes/main.tscn, ai_seed set before it enters the tree,
## built the same way as test_ai_r8_determinism.gd (which shows two such runs are identical).
## YunqiZ moves only by Input.parse_input_event, on the same movement script in both runs.
##   run "off": no debug_ai input; the view stays hidden for all ticks.
##   run "on":  debug_ai pressed at samples ON_AT, OFF_AT and ON_AGAIN_AT (released one sample later):
##              shown -> hidden -> shown.
## Read only: e.state, positions, AIDebug.visible and AIDebug.draw_count (its own counter). Headless
## draws nothing on screen; draw_count only proves _draw() ran over the real enemy state without error.
## What the view looks like is a human check (R10, TEST-REPORT.md).

const FSM := preload("res://scripts/ai/enemy_fsm.gd")
const DEBUG_SCRIPT := "res://scripts/ai/ai_debug_draw.gd"

const SEED := 9108
const TICKS := 600
const TOL := 0.01
const ON_AT := 0
const OFF_AT := 300
const ON_AGAIN_AT := 450
# Allowed lag from the press sample to visible changing: the input delay (1 tick at 60/144, 2 at 30,
# CLAUDE.md headless facts) plus one tick of slack, because the view reacts in _unhandled_input.
const MAX_LAG := 3
# The same movement script as test_ai_r8_determinism.gd: sample tick -> [action, pressed].
const MOVES := {
	0: [["move_up", true]],
	90: [["move_up", false], ["move_right", true]],
	240: [["move_right", false], ["move_down", true]],
	330: [["move_down", false], ["move_left", true]],
	420: [["move_left", false], ["move_up", true]],
	480: [["move_up", false]],
}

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


func _inject(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0
	Input.parse_input_event(ev)


func _release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "fire", "debug_ai"]:
		_inject(a, false)


func _one_run(with_view: bool, tag: String) -> Dictionary:
	var main = load("res://scenes/main.tscn").instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	var dbg = main.world.get_node_or_null("AIDebug")
	var res := {"dbg_ok": false, "script": "", "vis0": true, "states": [], "poses": [], "vis": [], "draws": [], "ks": []}
	if dbg == null:
		_info("%s: World/AIDebug not found" % tag)
		main.queue_free()
		await process_frame
		return res
	res.dbg_ok = true
	res.script = dbg.get_script().resource_path
	res.vis0 = dbg.visible
	var presses := {}
	if with_view:
		presses = {ON_AT: true, OFF_AT: true, ON_AGAIN_AT: true}
	var en: Array = main.enemies
	for i in TICKS + 1:
		await physics_frame
		res.ks.append(roundi(en[0]._t * rate))
		var st := []
		var ps := []
		for e in en:
			st.append(e.state)
			ps.append(e.global_position)
		ps.append(main.player.global_position)
		res.states.append(st)
		res.poses.append(ps)
		res.vis.append(dbg.visible)
		res.draws.append(dbg.draw_count)
		if MOVES.has(i):
			for a in MOVES[i]:
				_inject(a[0], a[1])
		if presses.has(i):
			_inject("debug_ai", true)
		if presses.has(i - 1):
			_inject("debug_ai", false)
	_release_all()
	var visited := {}
	for st in res.states:
		for v in st:
			visited[FSM.State.keys()[v]] = true
	_info("%s: k = %d..%d, states visited %s, draw_count %d, YunqiZ dead=%s, final %s" % [tag, res.ks[0], res.ks[-1],
		str(visited.keys()), res.draws[-1], str(main.player.is_dead), str(res.poses[-1])])
	var wait := 0
	while main.player.is_dead and wait < roundi(4.0 * rate):
		await physics_frame
		wait += 1
	main.queue_free()
	await process_frame
	await process_frame
	return res


## First sample >= from at which visible == want, or -1.
func _first(vis: Array, from: int, want: bool) -> int:
	for i in range(from, vis.size()):
		if vis[i] == want:
			return i
	return -1


## True if vis[i] == want for every i in [a, b).
func _all(vis: Array, a: int, b: int, want: bool) -> bool:
	for i in range(a, b):
		if vis[i] != want:
			return false
	return true


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d, max_fps = %d" % [rate, Engine.max_fps])
	var off: Dictionary = await _one_run(false, "run off")
	var on: Dictionary = await _one_run(true, "run on")

	_check("node: World/AIDebug exists in both runs", off.dbg_ok and on.dbg_ok)
	if not (off.dbg_ok and on.dbg_ok):
		print("RESULT: %d passed, %d failed" % [passed, failed])
		quit(1)
		return
	_check("node: its script is %s" % DEBUG_SCRIPT, off.script == DEBUG_SCRIPT and on.script == DEBUG_SCRIPT,
		"got '%s' / '%s'" % [off.script, on.script])
	var ks_ok: bool = off.ks.size() == TICKS + 1 and on.ks.size() == TICKS + 1 and off.ks[0] == 0 and on.ks[0] == 0
	for r in [off, on]:
		for i in range(1, r.ks.size()):
			if r.ks[i] != r.ks[i - 1] + 1:
				ks_ok = false
	_check("sampler: one sample per physics tick, k = 0..%d, in both runs" % TICKS, ks_ok)

	# Hidden at start, and hidden throughout without input.
	_check("hidden at start (visible == false right after main enters the tree)", off.vis0 == false and on.vis0 == false,
		"off %s, on %s" % [str(off.vis0), str(on.vis0)])
	_check("run off: hidden on all %d samples" % (TICKS + 1), _all(off.vis, 0, off.vis.size(), false))
	_check("run off: _draw() never ran while hidden", off.draws[-1] == 0, "draw_count %d" % off.draws[-1])

	# First press shows it, second hides it, third shows it again.
	var t_on: int = _first(on.vis, ON_AT, true)
	_check("press 1 at sample %d shows the view within %d samples" % [ON_AT, MAX_LAG], t_on >= 0 and t_on - ON_AT <= MAX_LAG,
		"visible from sample %d" % t_on)
	var t_off: int = _first(on.vis, OFF_AT, false)
	_check("press 2 at sample %d hides it within %d samples" % [OFF_AT, MAX_LAG], t_off >= 0 and t_off - OFF_AT <= MAX_LAG,
		"hidden from sample %d" % t_off)
	_check("shown on every sample between the two presses (one press = one toggle, the release does nothing)",
		t_on >= 0 and _all(on.vis, t_on, OFF_AT + 1, true))
	var t_on2: int = _first(on.vis, ON_AGAIN_AT, true)
	_check("press 3 at sample %d shows it again within %d samples" % [ON_AGAIN_AT, MAX_LAG],
		t_on2 >= 0 and t_on2 - ON_AGAIN_AT <= MAX_LAG and t_off >= 0 and _all(on.vis, t_off, ON_AGAIN_AT + 1, false),
		"hidden %d..%d, visible again from sample %d" % [t_off, ON_AGAIN_AT, t_on2])
	_info("toggle lag in samples: show %d, hide %d, show %d" % [t_on - ON_AT, t_off - OFF_AT, t_on2 - ON_AGAIN_AT])

	# _draw() ran while shown and not while hidden (proves it read the real enemy state without error).
	var d_shown: int = on.draws[OFF_AT] - on.draws[t_on] if t_on >= 0 else 0
	_check("run on: _draw() ran while shown", d_shown > 0, "%d draws over samples %d..%d" % [d_shown, t_on, OFF_AT])
	var hidden_from: int = t_off + 2 if t_off >= 0 else OFF_AT
	var d_hidden: int = on.draws[ON_AGAIN_AT] - on.draws[mini(hidden_from, ON_AGAIN_AT)]
	_check("run on: _draw() did not run while hidden", d_hidden == 0,
		"%d draws over samples %d..%d" % [d_hidden, hidden_from, ON_AGAIN_AT])

	# It changes nothing: same states, same positions.
	var mism := 0
	var first := -1
	var maxdev := 0.0
	for i in TICKS + 1:
		if off.states[i] != on.states[i]:
			mism += 1
			if first < 0:
				first = i
		for j in off.poses[i].size():
			maxdev = maxf(maxdev, off.poses[i][j].distance_to(on.poses[i][j]))
	var findev := 0.0
	for j in off.poses[TICKS].size():
		findev = maxf(findev, off.poses[TICKS][j].distance_to(on.poses[TICKS][j]))
	_check("view on vs off: state sequences of all 3 enemies equal on every tick", mism == 0,
		"expected 0 mismatched ticks, got %d (first at sample %d)" % [mism, first])
	_check("view on vs off: positions of all enemies and YunqiZ within %.2f px on every tick" % TOL, maxdev <= TOL,
		"expected max deviation <= %.2f, got %.6f px" % [TOL, maxdev])
	_check("view on vs off: positions within %.2f px at tick %d" % [TOL, TICKS], findev <= TOL,
		"expected <= %.2f, got %.6f px" % [TOL, findev])
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
