extends SceneTree
## A9 rule R8 (CHANGE-BRIEF.md §4.3, §4.4, R2 item 10): same ai_seed, same fps -> the same state
## sequence and the same positions (to 0.01 px) after 600 ticks.
## Run: bash scripts/run-test.sh test_ai_r8_determinism.gd 30|60|144
##
## Three runs in one process, each on a fresh scenes/main.tscn built in the process phase of a frame
## (so tick 1 of every run starts at the same point of the frame), ai_seed set before it enters the
## tree, nothing else written: all three enemies run their AI from their spawns, YunqiZ starts at
## main.gd's SPAWN. YunqiZ moves only by Input.parse_input_event, on the same script of sample ticks
## in every run. The first main is freed and all input released before the next run.
##   run 1: SEED, run 2: SEED (must equal run 1), run 3: SEED + 100 (must differ).
## Compared per tick: every enemy's state; every enemy's and YunqiZ's position (max deviation).
## Compared at tick 600: positions within 0.01 px.
## If runs 1 and 2 differ, R2 item 10's fallback (two fresh processes) applies; this test reports it.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")

const SEED := 9108
const OTHER_SEED := 9208
const TICKS := 600
const TOL := 0.01
# Sample tick -> [action, pressed]; injected at the physics_frame that starts the next tick.
const SCRIPT := {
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


func _one_run(run_seed: int, tag: String) -> Dictionary:
	var main = load("res://scenes/main.tscn").instantiate()
	main.ai_seed = run_seed                     # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	var en: Array = main.enemies
	var ks := []
	var states := []                            # per sample: [s0, s1, s2]
	var poses := []                             # per sample: [p0, p1, p2, player]
	var shots := [0]
	for e in en:
		e.fired.connect(func(_tank): shots[0] += 1)
	for i in TICKS + 1:
		await physics_frame
		ks.append(roundi(en[0]._t * rate))
		var st := []
		var ps := []
		for e in en:
			st.append(e.state)
			ps.append(e.global_position)
		ps.append(main.player.global_position)
		states.append(st)
		poses.append(ps)
		if SCRIPT.has(i):
			for a in SCRIPT[i]:
				_inject(a[0], a[1])
	_release_all()
	var visited := {}
	for st in states:
		for v in st:
			visited[_sname(v)] = true
	_info("%s seed %d: k = %d..%d, enemy shots %d, YunqiZ health %d dead=%s, states visited %s, final %s" % [
		tag, run_seed, ks[0], ks[-1], shots[0], main.player.health, str(main.player.is_dead), str(visited.keys()), str(poses[-1])])
	var res := {"ks": ks, "states": states, "poses": poses, "alive": not main.player.is_dead}
	var wait := 0
	while main.player.is_dead and wait < roundi(4.0 * rate):
		await physics_frame
		wait += 1
	main.queue_free()
	await process_frame
	await process_frame
	return res


## Returns [state mismatches, first mismatch sample, max position deviation, final max deviation].
func _compare(a: Dictionary, b: Dictionary) -> Array:
	var mism := 0
	var first := -1
	var maxdev := 0.0
	var n: int = mini(a.states.size(), b.states.size())
	for i in n:
		if a.states[i] != b.states[i]:
			mism += 1
			if first < 0:
				first = i
		for j in a.poses[i].size():
			maxdev = maxf(maxdev, a.poses[i][j].distance_to(b.poses[i][j]))
	var findev := 0.0
	for j in a.poses[n - 1].size():
		findev = maxf(findev, a.poses[n - 1][j].distance_to(b.poses[n - 1][j]))
	return [mism, first, maxdev, findev]


func _check_sampling(tag: String, r: Dictionary) -> void:
	var ks: Array = r.ks
	var ok: bool = ks.size() == TICKS + 1 and ks[0] == 0
	for i in range(1, ks.size()):
		if ks[i] != ks[i - 1] + 1:
			ok = false
	_check("%s sampler: one sample per physics tick, k = 0..%d" % [tag, TICKS], ok,
		"first k=%d last k=%d n=%d" % [ks[0], ks[-1], ks.size()])


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d, max_fps = %d" % [rate, Engine.max_fps])
	var r1: Dictionary = await _one_run(SEED, "run 1")
	var r2: Dictionary = await _one_run(SEED, "run 2")
	var r3: Dictionary = await _one_run(OTHER_SEED, "run 3")
	_check_sampling("R8 run 1", r1)
	_check_sampling("R8 run 2", r2)
	_check_sampling("R8 run 3", r3)
	_info("R8 YunqiZ alive at tick %d: run 1 %s, run 2 %s, run 3 %s" % [TICKS, str(r1.alive), str(r2.alive), str(r3.alive)])
	var c12 := _compare(r1, r2)
	_check("R8(a) same seed: state sequences of all 3 enemies equal on every tick", c12[0] == 0,
		"expected 0 mismatched ticks, got %d (first at sample %d)" % [c12[0], c12[1]])
	_check("R8(b) same seed: positions of all enemies and YunqiZ within %.2f px on every tick" % TOL, c12[2] <= TOL,
		"expected max deviation <= %.2f, got %.6f px" % [TOL, c12[2]])
	_check("R8(c) same seed: positions within %.2f px at tick %d" % [TOL, TICKS], c12[3] <= TOL,
		"expected <= %.2f, got %.6f px" % [TOL, c12[3]])
	var c13 := _compare(r1, r3)
	_info("R8 seed %d vs %d: %d mismatched state ticks, max deviation %.3f px, final %.3f px" % [SEED, OTHER_SEED, c13[0], c13[2], c13[3]])
	_check("R8(d) different seed: the runs differ (a state mismatch or a final position > %.2f px apart)" % TOL,
		c13[0] > 0 or c13[3] > TOL, "expected a difference, got %d mismatches and final deviation %.6f px" % [c13[0], c13[3]])
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
