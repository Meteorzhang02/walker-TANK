extends SceneTree
## A10 run 2: the start menu (scenes/menu.tscn). CHANGE-BRIEF.md F5 (focus on Start when the menu opens).
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_menu.gd 30|60|144 300
##
## The menu is opened as the game opens run/main_scene: root.add_child(menu), then current_scene = menu.
## The UI is driven only by Input.parse_input_event of InputEventAction (ui_down, ui_up, ui_accept); focus
## is read with get_viewport().gui_get_focus_owner().
## SETUP: menu.save_path is set before the menu enters the tree (the injectable path, as main.save_path).
##   Case A: a path where no file exists          -> "Best: none yet", and the menu creates no file.
##   Case B: a file {"version": 1, "best_time_s": 74.35} -> "Best: 74.35 s"; focus, keys, Start -> main.tscn;
##           the save file and its .tmp / .corrupt.json side files are byte-identical afterwards.

const MENU := "res://scenes/menu.tscn"
const MAIN := "res://scenes/main.tscn"
const DIR_B := "user://test-saves/menu"
const SAVE_B := DIR_B + "/save.json"
const DIR_A := "user://test-saves/menu-missing"
const SAVE_A := DIR_A + "/save.json"
const SAVE_BYTES := "{\"version\": 1, \"best_time_s\": 74.35}"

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


func _info(text: String) -> void:
	print("INFO  " + text)


func _inject(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)


## Press and release an action, two process frames apart (parse_input_event is buffered).
func _tap(action: String) -> void:
	_inject(action, true)
	await process_frame
	await process_frame
	_inject(action, false)
	await process_frame
	await process_frame


func _focus_name() -> String:
	var f := root.get_viewport().gui_get_focus_owner()
	return "null" if f == null else str(f.name)


func _side_files(save: String) -> Array:
	return [save, save + ".tmp", save.get_base_dir().path_join("save.corrupt.json")]


func _snapshot(save: String) -> Dictionary:
	var snap := {}
	for f in _side_files(save):
		snap[f] = FileAccess.get_file_as_bytes(f) if FileAccess.file_exists(f) else null
	return snap


func _wipe(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	for f in _side_files(dir.path_join("save.json")):
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _open_menu(save: String) -> Node:
	var m = load(MENU).instantiate()
	m.save_path = save                       # SETUP: injected save path, before the menu enters the tree
	root.add_child(m)
	current_scene = m                        # as the engine does for run/main_scene
	return m


func _close_current() -> void:
	var s := current_scene
	if s != null:
		s.queue_free()
	current_scene = null
	await process_frame
	await process_frame


func _run() -> void:
	_info("physics ticks per second = %d, user data dir = %s" % [Engine.physics_ticks_per_second, OS.get_user_data_dir()])
	var probe := Button.new()
	var has_acc := "accessibility_name" in probe
	probe.free()
	_check("accessibility_name is a Control property in this Godot (%s)" % Engine.get_version_info().string, has_acc)

	_wipe(DIR_A)
	_wipe(DIR_B)
	var f := FileAccess.open(SAVE_B, FileAccess.WRITE)
	f.store_string(SAVE_BYTES)
	f.close()
	_info("fixture: %s = %s; %s does not exist" % [SAVE_B, SAVE_BYTES, SAVE_A])
	var before_a := _snapshot(SAVE_A)
	var before_b := _snapshot(SAVE_B)

	# --- Case A: no file.
	var ma = _open_menu(SAVE_A)
	await process_frame
	_check("A: with no save file the label shows \"Best: none yet\"", ma.best_label.text == "Best: none yet",
		"label \"%s\"" % ma.best_label.text)
	_check("A: one frame after the menu opens, focus is on Start", root.get_viewport().gui_get_focus_owner() == ma.start_btn,
		"focus owner %s" % _focus_name())
	await _close_current()
	_check("A: the menu created no save file (save.json, .tmp, .corrupt.json still missing)", _snapshot(SAVE_A) == before_a)

	# --- Case B: a save holding 74.35.
	var m = _open_menu(SAVE_B)
	await process_frame
	_check("B: one frame after the menu opens, focus is on Start (F5)", root.get_viewport().gui_get_focus_owner() == m.start_btn,
		"focus owner %s" % _focus_name())
	_check("B: with a save holding 74.35 the label shows \"Best: 74.35 s\"", m.best_label.text == "Best: 74.35 s",
		"label \"%s\", load status %d" % [m.best_label.text, m.save_status])
	for b in [m.start_btn, m.quit_btn]:
		var acc := str(b.accessibility_name) if has_acc else ""
		_check("B: button %s has a non-empty accessibility_name (\"%s\")" % [b.name, acc], acc != "")
	await _tap("ui_down")
	_check("B: ui_down moves focus from Start to Quit", root.get_viewport().gui_get_focus_owner() == m.quit_btn,
		"focus owner %s" % _focus_name())
	await _tap("ui_up")
	_check("B: ui_up moves focus back to Start", root.get_viewport().gui_get_focus_owner() == m.start_btn,
		"focus owner %s" % _focus_name())

	_inject("ui_accept", true)
	await process_frame
	await process_frame
	_inject("ui_accept", false)
	var loaded := false
	for i in 30:
		await process_frame
		if current_scene != null and current_scene != m and current_scene.scene_file_path == MAIN:
			loaded = true
			break
	_check("B: ui_accept on Start loads scenes/main.tscn as the current scene", loaded,
		"current scene %s" % ("null" if current_scene == null else current_scene.scene_file_path))
	_check("B: the menu node is gone after Start", not is_instance_valid(m))
	_check("B: the tree is not paused after Start", not paused)
	if loaded:
		_check("B: main.tscn starts its round: not won, round_elapsed_s %.4f s small (<= 0.25 s)" % current_scene.round_elapsed_s,
			not current_scene.level_won and current_scene.round_elapsed_s <= 0.25)
		for i in 10:
			await physics_frame
	await _close_current()

	var after_b := _snapshot(SAVE_B)
	for p in _side_files(SAVE_B):
		_check("B: %s byte-identical after the menu and Start (%s)" % [p, "missing" if before_b[p] == null else "%d bytes" % before_b[p].size()],
			after_b[p] == before_b[p], "after: %s" % ("missing" if after_b[p] == null else "%d bytes" % after_b[p].size()))

	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
