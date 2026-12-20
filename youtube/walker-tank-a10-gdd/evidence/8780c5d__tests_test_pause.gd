extends SceneTree
## A10 run 2: the pause menu in scenes/main.tscn (CHANGE-BRIEF.md F3; section 1 "pause menu" and "restart").
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_pause.gd 30|60|144 300
##
## main.tscn is opened as in the game: root.add_child(main), then current_scene = main (Restart and Main menu
## need a current scene). The UI is driven only by Input.parse_input_event of InputEventAction: the game's
## "pause" action, ui_down, ui_accept. YunqiZ moves only by injected move_right (case 2). Focus is read with
## get_viewport().gui_get_focus_owner(). Enemies are read through e.state, e.fsm.sees (CHANGE-BRIEF section 2)
## and positions; shells are the ShellScript children of main.fx_layer.
## Every direct write is labelled SETUP and printed.
##
## Case 1 (F3 freeze): YunqiZ at FIX1, within sight of e0 and e2. Pause; focus on Resume; for 300 physics
##   ticks of paused time every enemy's state and position are unchanged, no new shell, round time unchanged;
##   Resume with ui_accept unpauses.
## Case 2 (LOSE_TIME under pause): A9 rule R4 case A fixture. e0 CHASEs YunqiZ, who outruns it; on the first
##   sample where e0 no longer sees him, pause for 300 ticks (5 s at 60, more than LOSE_TIME 2 s). After Resume
##   e0 is still CHASE/ATTACK, stays engaged >= 1.0 s, and returns to PATROL LOSE_TIME after the loss counted in
##   unpaused ticks only.
## Case 3 (Restart): after 90 ticks of play, pause, ui_down to Restart, ui_accept: a new main.tscn, tree
##   unpaused, every enemy PATROL at its spawn, round time 0.
## Case 4 (Main menu): pause, ui_down twice to Main menu, ui_accept: scenes/menu.tscn, tree unpaused.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")
const MainScript := preload("res://scripts/main.gd")
const ShellScript := preload("res://scripts/shell.gd")
const MAIN := "res://scenes/main.tscn"
const MENU := "res://scenes/menu.tscn"
const SEED := 7310
const FIX1 := Vector2(870, 140)          # 250 px from e0 (1120, 140), 210 px from e2 (660, 130); open row
const PAUSE_TICKS := 300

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


func _sname(s: int) -> String:
	return FSM.State.keys()[s]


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


func _new_main(player_pos) -> Node:
	var main = load(MAIN).instantiate()
	main.ai_seed = SEED                      # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	current_scene = main                     # as the engine does for the scene it runs
	if player_pos != null:
		main.player.global_position = player_pos   # SETUP: YunqiZ placed before the first tick
		_info("SETUP: YunqiZ at %s" % str(player_pos))
	return main


func _close_current() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "fire"]:
		_inject(a, false)
	paused = false
	var s := current_scene
	if s != null:
		s.queue_free()
	current_scene = null
	await process_frame
	await process_frame


func _shells(main: Node) -> Array:
	var out := []
	for c in main.fx_layer.get_children():
		if c.get_script() == ShellScript:
			out.append(c.get_instance_id())
	return out


func _states(main: Node) -> Array:
	var out := []
	for e in main.enemies:
		out.append(e.state)
	return out


func _state_names(main: Node) -> String:
	var n := []
	for e in main.enemies:
		n.append(_sname(e.state))
	return ", ".join(PackedStringArray(n))


## Inject "pause" and wait until the tree is paused. Returns the number of physics ticks it took.
func _open_pause(main: Node) -> int:
	_inject("pause", true)
	var ticks := 0
	while not paused and ticks < 20:
		await physics_frame
		ticks += 1
	_inject("pause", false)
	return ticks


func _wait_new_scene(old: Node, path: String) -> Node:
	for i in 60:
		await physics_frame
		var s := current_scene
		if s != null and s != old and is_instance_valid(s) and s.scene_file_path == path:
			return s
	return null


# ------------------------------------------------------------------ case 1: F3 freeze

func _case_freeze() -> void:
	var main = _new_main(FIX1)
	for i in 60:
		await physics_frame
	var pt := await _open_pause(main)
	_check("1: the pause action pauses the tree (after %d physics ticks)" % pt, paused and main.paused)
	await process_frame
	_check("1: one frame after the pause menu opens, focus is on Resume", _focus() == main.resume_btn, "focus owner %s" % _focus_name())
	_check("1: the pause menu is visible", main.pause_menu.visible)
	for b in [main.resume_btn, main.restart_btn, main.pause_menu_btn]:
		_check("1: button %s has a non-empty accessibility_name (\"%s\")" % [b.name, b.accessibility_name], str(b.accessibility_name) != "")
	var st0 := _states(main)
	var pos0 := []
	for e in main.enemies:
		pos0.append(e.global_position)
	var shells0 := _shells(main)
	var elapsed0: float = main.round_elapsed_s
	var engaged := 0
	for s in st0:
		if s != FSM.State.PATROL:
			engaged += 1
	_info("1: at pause: states [%s], %d shell(s), round_elapsed_s %.4f" % [_state_names(main), shells0.size(), elapsed0])
	_check("1: precondition: at least one enemy is engaged (not PATROL) when the pause starts", engaged > 0,
		"states [%s]" % _state_names(main))
	var bad := []
	var new_shells := 0
	var unpaused_ticks := 0
	for k in PAUSE_TICKS:
		await physics_frame
		if not paused:
			unpaused_ticks += 1
		for i in main.enemies.size():
			var e = main.enemies[i]
			if e.state != st0[i] or e.global_position != pos0[i]:
				bad.append("k=%d e%d %s %s" % [k, i, _sname(e.state), str(e.global_position)])
		for id in _shells(main):
			if not shells0.has(id):
				new_shells += 1
	_check("1: the tree stayed paused for all %d physics ticks" % PAUSE_TICKS, unpaused_ticks == 0, "%d unpaused ticks" % unpaused_ticks)
	_check("1: every enemy's state and position unchanged on every paused tick (F3)", bad.is_empty(), "first changes %s" % str(bad.slice(0, 5)))
	_check("1: no new shell during the pause (F3)", new_shells == 0, "%d new shell sightings" % new_shells)
	_check("1: round time did not run during the pause (%.4f -> %.4f s)" % [elapsed0, main.round_elapsed_s], main.round_elapsed_s == elapsed0)
	await _tap("ui_accept")
	_check("1: ui_accept on Resume unpauses the tree and hides the pause menu", not paused and not main.paused and not main.pause_menu.visible,
		"tree paused %s, main.paused %s, menu visible %s" % [str(paused), str(main.paused), str(main.pause_menu.visible)])
	var moved := false
	for k in 30:
		await physics_frame
	for i in main.enemies.size():
		if main.enemies[i].global_position != pos0[i]:
			moved = true
	_check("1: after Resume the enemies run again (some enemy moved or turned within 30 ticks)", moved or _states(main) != st0)
	await _close_current()


# ------------------------------------------------------------------ case 2: LOSE_TIME frozen by pause

func _case_lose_time() -> void:
	var e0_pos := Vector2(100, 440)
	var main = _new_main(Vector2(490, 440))
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null        # SETUP: e1, e2 are bodies only (as test_ai_r4_lose.gd)
	e0.global_position = e0_pos              # SETUP: e0 placed before the first tick
	e0.arena = Rect2(e0_pos, Vector2.ZERO)   # SETUP (brief R2 item 3): PATROL holds e0 still
	_info("SETUP: e0 at %s, arena zero rect; e1, e2 target = null; YunqiZ drives right (move_right held)" % str(e0_pos))
	_inject("move_right", true)
	var was_engaged := false
	var lost_k := -1
	var k := 0
	while k < 10 * rate:
		await physics_frame
		k += 1
		if e0.state != FSM.State.PATROL:
			was_engaged = true
		if was_engaged and not e0.fsm.sees:
			lost_k = k
			break
	_check("2: precondition: e0 engaged YunqiZ, then lost sight of him (tick %d)" % lost_k, lost_k > 0,
		"state %s, sees %s" % [_sname(e0.state), str(e0.fsm.sees)])
	if lost_k < 0:
		await _close_current()
		return
	var unpaused_since_lost := 0
	_inject("pause", true)
	while not paused and unpaused_since_lost < 20:
		await physics_frame
		unpaused_since_lost += 1
	_inject("pause", false)
	_info("2: sight lost at tick %d in %s; pause requested then, tree paused after %d more unpaused ticks" % [lost_k, _sname(e0.state), unpaused_since_lost])
	_check("2: the pause action paused the tree", paused)
	var st_pause: int = e0.state
	_check("2: e0 is CHASE or ATTACK when the pause starts", st_pause == FSM.State.CHASE or st_pause == FSM.State.ATTACK, _sname(st_pause))
	var changed := 0
	for i in PAUSE_TICKS:
		await physics_frame
		if e0.state != st_pause:
			changed += 1
	_check("2: e0's state unchanged over %d paused ticks (%.2f s, longer than LOSE_TIME %.1f s)" % [PAUSE_TICKS, PAUSE_TICKS / float(rate), FSM.LOSE_TIME],
		changed == 0, "%d ticks with a different state" % changed)
	_check("2: focus on Resume before ui_accept", _focus() == main.resume_btn, "focus owner %s" % _focus_name())
	# Resume. Ticks are counted as unpaused game time from here.
	_inject("ui_accept", true)
	await process_frame
	await process_frame
	_inject("ui_accept", false)
	var first_after := -1
	var patrol_gap := -1
	var engaged_ticks_after := 0
	for i in 6 * rate:
		await physics_frame
		if paused:
			continue
		unpaused_since_lost += 1
		if first_after < 0:
			first_after = e0.state
		if e0.state == FSM.State.PATROL:
			patrol_gap = unpaused_since_lost
			break
		engaged_ticks_after += 1
	_check("2: right after Resume e0 is still CHASE or ATTACK (LOSE_TIME did not run during the pause)",
		first_after == FSM.State.CHASE or first_after == FSM.State.ATTACK, "first state after resume %s" % (_sname(first_after) if first_after >= 0 else "none"))
	_check("2: e0 stays engaged for at least 1.0 s of unpaused time after Resume (%d ticks)" % engaged_ticks_after,
		engaged_ticks_after >= rate)
	var want := roundi(FSM.LOSE_TIME * rate)
	var tol := dperiod + 4
	_info("2: PATROL after %d unpaused ticks since the loss (%.3f s); paused ticks not counted; expected %d +- %d" % [patrol_gap, patrol_gap / float(rate), want, tol])
	_check("2: e0 returns to PATROL LOSE_TIME after the loss, counting unpaused ticks only (+- %d ticks)" % tol,
		patrol_gap > 0 and absi(patrol_gap - want) <= tol, "expected [%d, %d], got %d" % [want - tol, want + tol, patrol_gap])
	await _close_current()


# ------------------------------------------------------------------ case 3: Restart

func _case_restart() -> void:
	var main = _new_main(FIX1)
	for i in 90:
		await physics_frame
	var elapsed_old: float = main.round_elapsed_s
	var moved := 0
	for i in main.enemies.size():
		if main.enemies[i].global_position.distance_to(MainScript.ENEMY_SPAWNS[i]) > 1.0:
			moved += 1
	_info("3: before Restart: states [%s], %d enemies off their spawn, round_elapsed_s %.4f" % [_state_names(main), moved, elapsed_old])
	_check("3: precondition: the round has run (> 1 s) and the enemies are not all at the start",
		elapsed_old > 1.0 and (moved > 0 or _states(main) != [0, 0, 0]))
	await _open_pause(main)
	await process_frame
	_check("3: focus on Resume when the pause menu opens", _focus() == main.resume_btn, "focus owner %s" % _focus_name())
	await _tap("ui_down")
	_check("3: ui_down moves focus to Restart", _focus() == main.restart_btn, "focus owner %s" % _focus_name())
	_inject("ui_accept", true)
	await process_frame
	await process_frame
	_inject("ui_accept", false)
	var nm = await _wait_new_scene(main, MAIN)
	_check("3: ui_accept on Restart loads a new scenes/main.tscn", nm != null)
	if nm == null:
		await _close_current()
		return
	_check("3: the old main is gone", not is_instance_valid(main))
	_check("3: the tree is unpaused after Restart (tree %s, main.paused %s)" % [str(paused), str(nm.paused)], not paused and not nm.paused)
	var tol_px := 70.0 * 2.0 / rate + 0.5
	var bad := []
	for i in nm.enemies.size():
		var e = nm.enemies[i]
		var d: float = e.global_position.distance_to(MainScript.ENEMY_SPAWNS[i])
		if e.state != FSM.State.PATROL or d > tol_px or e.is_dead:
			bad.append("e%d %s %.2f px from spawn dead=%s" % [i, _sname(e.state), d, str(e.is_dead)])
	_check("3: every enemy is PATROL, alive, at its spawn (<= %.2f px)" % tol_px, nm.enemies.size() == 3 and bad.is_empty(), str(bad))
	_check("3: round time restarted: round_elapsed_s %.4f <= 2 ticks, not won" % nm.round_elapsed_s,
		nm.round_elapsed_s <= 2.0 / rate + 1e-6 and not nm.level_won)
	await _close_current()


# ------------------------------------------------------------------ case 4: Main menu

func _case_main_menu() -> void:
	var main = _new_main(null)
	for i in 30:
		await physics_frame
	await _open_pause(main)
	await process_frame
	await _tap("ui_down")
	await _tap("ui_down")
	_check("4: two ui_down move focus to Main menu", _focus() == main.pause_menu_btn, "focus owner %s" % _focus_name())
	_inject("ui_accept", true)
	await process_frame
	await process_frame
	_inject("ui_accept", false)
	var menu = await _wait_new_scene(main, MENU)
	_check("4: ui_accept on Main menu loads scenes/menu.tscn", menu != null)
	_check("4: the tree is unpaused on the menu", not paused)
	if menu != null:
		await process_frame
		_check("4: focus is on Start on the menu", _focus() == menu.start_btn, "focus owner %s" % _focus_name())
	await _close_current()


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(FSM.DECISION_TICK * rate)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d physics ticks" % [rate, Engine.max_fps, dperiod])
	await _case_freeze()
	await _case_lose_time()
	await _case_restart()
	await _case_main_menu()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
