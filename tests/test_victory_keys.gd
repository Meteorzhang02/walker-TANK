extends SceneTree
## A10 run 2: the VICTORY screen can be left from the keyboard (Play again, Main menu).
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_victory_keys.gd 30|60|144 300
##
## main.tscn is opened as in the game: root.add_child(main), then current_scene = main. The UI is driven only
## by Input.parse_input_event of InputEventAction (ui_down, ui_accept); focus is read with
## get_viewport().gui_get_focus_owner().
## FIXTURE (as test_save_isolation.gd): after ROUND_TICKS physics ticks every enemy is destroyed through its
## public take_damage(100000), as a shell would. save_path is not set, so nothing is saved (test mode).
##   Round 1: VICTORY; one frame later focus is on Play again; ui_accept -> a new main.tscn, unpaused, not won,
##            round time 0, every enemy alive and PATROL.
##   Round 2 (that new main): VICTORY; ui_down -> Main menu; ui_accept -> scenes/menu.tscn, unpaused.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")
const MAIN := "res://scenes/main.tscn"
const MENU := "res://scenes/menu.tscn"
const SEED := 5120
const ROUND_TICKS := 60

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
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)


func _tap(action: String) -> void:
	_inject(action, true)
	await process_frame
	await process_frame
	_inject(action, false)
	await process_frame
	await process_frame


func _focus() -> Control:
	return root.get_viewport().gui_get_focus_owner()


func _focus_name() -> String:
	var f := _focus()
	return "null" if f == null else str(f.name)


func _wait_new_scene(old: Node, path: String) -> Node:
	for i in 60:
		await physics_frame
		var s := current_scene
		if s != null and s != old and is_instance_valid(s) and s.scene_file_path == path:
			return s
	return null


## Plays `main` for ROUND_TICKS, destroys the enemies (FIXTURE), waits for VICTORY and one more frame.
func _win(tag: String, main: Node) -> bool:
	for i in ROUND_TICKS:
		await physics_frame
	for e in main.enemies:
		e.take_damage(100000)                # FIXTURE: destroyed through the public API, as a shell would
	await physics_frame
	await process_frame
	_check("%s VICTORY reached (level_won, panel visible)" % tag, main.level_won and main.victory_panel.visible)
	await process_frame
	_info("%s round_time_s %.4f, victory text: %s" % [tag, main.round_time_s, main.victory_stats.text.replace("\n", " / ")])
	return main.level_won


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d" % rate)
	var main = load(MAIN).instantiate()
	main.ai_seed = SEED                      # SETUP: seeded before main enters the tree
	root.add_child(main)
	current_scene = main                     # as the engine does for the scene it runs

	# --- Round 1: Play again.
	if await _win("R1:", main):
		_check("R1: one frame after VICTORY, focus is on Play again", _focus() == main.again_btn, "focus owner %s" % _focus_name())
		for b in [main.again_btn, main.victory_menu_btn]:
			_check("R1: button %s has a non-empty accessibility_name (\"%s\")" % [b.name, b.accessibility_name], str(b.accessibility_name) != "")
	_inject("ui_accept", true)
	await process_frame
	await process_frame
	_inject("ui_accept", false)
	var nm = await _wait_new_scene(main, MAIN)
	_check("R1: ui_accept on Play again loads a new scenes/main.tscn", nm != null)
	if nm == null:
		print("RESULT: %d passed, %d failed" % [passed, failed])
		quit(1)
		return
	_check("R1: the old main is gone", not is_instance_valid(main))
	_check("R1: the new round is unpaused (tree %s, main.paused %s)" % [str(paused), str(nm.paused)], not paused and not nm.paused)
	var bad := []
	for i in nm.enemies.size():
		var e = nm.enemies[i]
		if e.is_dead or e.state != FSM.State.PATROL:
			bad.append("e%d %s dead=%s" % [i, FSM.State.keys()[e.state], str(e.is_dead)])
	_check("R1: the new round is fresh: not won, round_elapsed_s %.4f <= 2 ticks, 3 enemies alive in PATROL" % nm.round_elapsed_s,
		not nm.level_won and nm.round_elapsed_s <= 2.0 / rate + 1e-6 and nm.enemies.size() == 3 and bad.is_empty(), str(bad))

	# --- Round 2: Main menu.
	if await _win("R2:", nm):
		_check("R2: one frame after VICTORY, focus is on Play again", _focus() == nm.again_btn, "focus owner %s" % _focus_name())
	await _tap("ui_down")
	_check("R2: ui_down moves focus to Main menu", _focus() == nm.victory_menu_btn, "focus owner %s" % _focus_name())
	_inject("ui_accept", true)
	await process_frame
	await process_frame
	_inject("ui_accept", false)
	var menu = await _wait_new_scene(nm, MENU)
	_check("R2: ui_accept on Main menu loads scenes/menu.tscn", menu != null)
	_check("R2: the tree is unpaused on the menu", not paused)

	var s := current_scene
	if s != null:
		s.queue_free()
	current_scene = null
	await process_frame
	await process_frame
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
