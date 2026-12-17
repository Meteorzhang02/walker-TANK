extends SceneTree
## A10 test isolation (CHANGE-BRIEF.md section 3, "Test isolation"): a test-mode session that does not set
## a save path saves nothing. Plays scenes/main.tscn to VICTORY without setting main.save_path and asserts
## that user://save.json (and its .tmp / .corrupt.json side files) are exactly as before.
## Run (agent): bash scripts/with-scratch.sh bash scripts/run-test.sh test_save_isolation.gd 60
## Run (human, against the real folder): bash scripts/run-test.sh test_save_isolation.gd 60
##
## Fixture: after ROUND_TICKS physics ticks the three enemies are destroyed through their public
## take_damage(100000), as a shell would (CLAUDE.md "AI tests"). The test reads level_won, round_time_s
## and the files; nothing else.

const FILES := ["user://save.json", "user://save.json.tmp", "user://save.corrupt.json"]
const ROUND_TICKS := 120
const SEED := 4242

var passed := 0
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", name, (" | " + detail) if detail != "" else ""])
	if ok:
		passed += 1
	else:
		failed += 1


func _snapshot() -> Dictionary:
	var snap := {}
	for f in FILES:
		snap[f] = FileAccess.get_file_as_bytes(f) if FileAccess.file_exists(f) else null
	return snap


func _run() -> void:
	var rate := Engine.physics_ticks_per_second
	var args := OS.get_cmdline_args()
	print("INFO  user data dir: %s" % OS.get_user_data_dir())
	print("INFO  test-mode signal 1: get_script() != null on the SceneTree = %s" % str(get_script() != null))
	print("INFO  test-mode signal 2: OS.get_cmdline_args() = %s; has \"--script\" = %s, has \"-s\" = %s" % [
		str(args), str(args.has("--script")), str(args.has("-s"))])
	var before := _snapshot()
	for f in FILES:
		print("INFO  before: %s %s" % [f, "missing" if before[f] == null else "%d bytes" % before[f].size()])

	var main = load("res://scenes/main.tscn").instantiate()
	main.ai_seed = SEED                     # SETUP: repeatable enemies; save_path is NOT set
	root.add_child(main)
	for i in ROUND_TICKS:
		await physics_frame
	for e in main.enemies:
		e.take_damage(100000)               # FIXTURE: destroyed through the public API, as a shell would
	await physics_frame
	await process_frame

	_check("VICTORY reached (level_won)", main.level_won)
	var lo := float(ROUND_TICKS - 2) / rate
	var hi := float(ROUND_TICKS + 2) / rate
	_check("round_time_s within %d +- 2 physics ticks [%.4f, %.4f] s" % [ROUND_TICKS, lo, hi],
		main.round_time_s >= lo and main.round_time_s <= hi, "round_time_s %.6f (= %.2f ticks)" % [main.round_time_s, main.round_time_s * rate])
	var after := _snapshot()
	for f in FILES:
		_check("%s unchanged (%s)" % [f, "missing" if before[f] == null else "%d bytes" % before[f].size()], after[f] == before[f],
			"after: %s" % ("missing" if after[f] == null else "%d bytes" % after[f].size()))

	main.queue_free()
	await process_frame
	await process_frame
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
