extends SceneTree
## A10 run 2b: a ui_accept press that began before VICTORY / the pause menu opened does not activate a button;
## only a fresh press after the screen opened does. Also the VICTORY time format ("Time: 57.72 s").
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_accept_guard.gd 30|60|144 300
##
## The held press is a real Space key (Space is both "fire" and ui_accept, the playtest case), sent with
## Input.parse_input_event: a key-down before the screen opens, then OS-style key-repeat echo events
## (pressed, echo) every 2 frames while held, then a key-up. The pause menu is opened with the game's "pause"
## action. Activation is read from the buttons' public `pressed` signal and the resulting scene / pause state.
## FIXTURE (as test_victory_keys.gd): after ROUND_TICKS physics ticks every enemy is destroyed through its
## public take_damage(100000), as a shell would. save_path is not set, so nothing is saved (test mode).
##   V: Space held from before VICTORY: 30 ticks -> Play again not activated; release -> still not; a fresh
##      press + release -> activated (new main.tscn). VICTORY text has "Time: ", " s", no "0:".
##   P: (the new main) Space held from before the pause menu: 30 ticks -> Resume not activated, still paused;
##      release -> still paused; a fresh press + release -> Resume activated, unpaused.

const MAIN := "res://scenes/main.tscn"
const SEED := 2620
const ROUND_TICKS := 60
const HOLD_TICKS := 30

var passed := 0
var failed := 0
var rate := 60
var presses := {}
var _phys := 0                           # physics ticks seen by this test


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
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)


func _space(pressed: bool, echo: bool = false) -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_SPACE
	ev.physical_keycode = KEY_SPACE
	ev.pressed = pressed
	ev.echo = echo
	Input.parse_input_event(ev)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


## Keeps Space held for `ticks` physics ticks, with a key-repeat echo every 2 rendered frames.
func _hold_space(ticks: int) -> void:
	var end := _phys + ticks
	var f := 0
	while _phys < end:
		await process_frame
		f += 1
		if f % 2 == 0:
			_space(true, true)


func _on_physics_frame() -> void:
	_phys += 1


func _focus_name() -> String:
	var f := root.get_viewport().gui_get_focus_owner()
	return "null" if f == null else str(f.name)


func _count(b: Button) -> void:
	presses[b.name] = presses.get(b.name, 0) + 1


func _watch(b: Button) -> void:
	presses[b.name] = 0
	b.pressed.connect(_count.bind(b))


func _wait_new_scene(old: Node, path: String) -> Node:
	for i in 60:
		await physics_frame
		var s := current_scene
		if s != null and s != old and is_instance_valid(s) and s.scene_file_path == path:
			return s
	return null


func _new_main() -> Node:
	var main = load(MAIN).instantiate()
	main.ai_seed = SEED                      # SETUP: seeded before main enters the tree
	root.add_child(main)
	current_scene = main                     # as the engine does for the scene it runs
	return main


func _case_victory(main: Node) -> Node:
	_watch(main.again_btn)
	_watch(main.victory_menu_btn)
	for i in ROUND_TICKS:
		await physics_frame
	_space(true)                             # the press that began before VICTORY
	await _frames(4)
	_check("V: Space is held (fire and ui_accept pressed) before VICTORY",
		Input.is_action_pressed("ui_accept") and Input.is_action_pressed("fire") and not main.level_won)
	for e in main.enemies:
		e.take_damage(100000)                # FIXTURE: destroyed through the public API, as a shell would
	await physics_frame
	_check("V: VICTORY reached while Space is held", main.level_won and main.victory_panel.visible and Input.is_action_pressed("ui_accept"))
	await _hold_space(HOLD_TICKS)
	_info("V: after %d held ticks: focus %s, presses %s" % [HOLD_TICKS, _focus_name(), str(presses)])
	_check("V: focus is on Play again (so a press would reach it)", root.get_viewport().gui_get_focus_owner() == main.again_btn,
		"focus %s" % _focus_name())
	_check("V: Space held from before VICTORY for %d ticks does not activate Play again" % HOLD_TICKS,
		presses["PlayAgainButton"] == 0 and presses["VictoryMainMenuButton"] == 0 and current_scene == main, str(presses))
	_space(false)
	await _frames(4)
	await physics_frame
	_check("V: releasing that Space does not activate Play again either",
		presses["PlayAgainButton"] == 0 and current_scene == main and is_instance_valid(main), str(presses))
	var text: String = main.victory_stats.text
	_info("V: victory text: %s" % text.replace("\n", " / "))
	_check("V: VICTORY text has \"Time: \" and \" s\" and no \"0:\"", text.contains("Time: ") and text.contains(" s") and not text.contains("0:"))
	_check("V: VICTORY shows \"Time: %.2f s\" (round_time_s %.4f)" % [main.round_time_s, main.round_time_s],
		text.contains("Time: %.2f s" % main.round_time_s))
	_space(true)                             # a fresh press after VICTORY opened
	await _frames(2)
	_space(false)
	var nm = await _wait_new_scene(main, MAIN)
	_check("V: a fresh Space press + release activates Play again (new main.tscn)", nm != null and presses["PlayAgainButton"] == 1, str(presses))
	return nm


func _case_pause(main: Node) -> void:
	_watch(main.resume_btn)
	_watch(main.restart_btn)
	_watch(main.pause_menu_btn)
	for i in ROUND_TICKS:
		await physics_frame
	_space(true)                             # the press that began before the pause menu
	await _frames(4)
	_check("P: Space is held before pausing", Input.is_action_pressed("ui_accept") and not paused)
	_inject("pause", true)
	var t := 0
	while not paused and t < 20:
		await physics_frame
		t += 1
	_inject("pause", false)
	_check("P: the pause action pauses the tree while Space is held (after %d ticks)" % t, paused and main.pause_menu.visible)
	await _hold_space(HOLD_TICKS)
	_info("P: after %d held ticks: focus %s, presses %s" % [HOLD_TICKS, _focus_name(), str(presses)])
	_check("P: focus is on Resume", root.get_viewport().gui_get_focus_owner() == main.resume_btn, "focus %s" % _focus_name())
	_check("P: Space held from before the pause menu for %d ticks does not activate Resume (still paused)" % HOLD_TICKS,
		paused and main.paused and presses["ResumeButton"] == 0 and presses["RestartButton"] == 0 and presses["MainMenuButton"] == 0, str(presses))
	_space(false)
	await _frames(4)
	await physics_frame
	_check("P: releasing that Space does not activate Resume either (still paused)", paused and presses["ResumeButton"] == 0, str(presses))
	_space(true)                             # a fresh press after the pause menu opened
	await _frames(2)
	_space(false)
	var w := 0
	while paused and w < 30:
		await physics_frame
		w += 1
	_check("P: a fresh Space press + release activates Resume (unpaused, menu hidden)",
		not paused and not main.paused and not main.pause_menu.visible and presses["ResumeButton"] == 1, str(presses))


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d" % rate)
	physics_frame.connect(_on_physics_frame)
	var main := _new_main()
	var nm = await _case_victory(main)
	if nm == null:
		print("RESULT: %d passed, %d failed" % [passed, failed])
		quit(1)
		return
	await _case_pause(nm)
	_space(false)
	paused = false
	var s := current_scene
	if s != null:
		s.queue_free()
	current_scene = null
	await process_frame
	await process_frame
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
