extends SceneTree
## A10 run 3b: the respawn message must not be drawn under "PAUSED" (prompts/a10/prompt-3b-pause-message.txt).
## Human check: evidence/a10/human-check/07-pause-no-respawn-message-overlap.png (both labels in the same place).
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_respawn_message.gd 30|60|144 300
##
## main.tscn is opened as in the game (root.add_child, current_scene), main.ai_seed = SEED before add_child.
## YunqiZ is destroyed only through his public take_damage(100000), as a shell would (SETUP, printed). Pause and
## Resume only by the injected "pause" action. Reads only the public `visible` of main.message and main.pause_label,
## player.is_dead and the tree's paused flag. No private field is read.
##
## Checks: destroyed -> message visible; pause -> message hidden, PAUSED visible; 60 paused ticks -> message hidden on
## every tick, YunqiZ still destroyed; Resume -> message visible again, PAUSED hidden; until the respawn the message
## stays visible; after the respawn -> message hidden.

const MAIN := "res://scenes/main.tscn"
const SEED := 3101
const HOLD := 60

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


func _toggle_pause(want_paused: bool) -> int:
	_inject("pause", true)
	await physics_frame
	_inject("pause", false)
	var w := 1
	while paused != want_paused and w < 20:
		await physics_frame
		w += 1
	return w


func _run() -> void:
	_info("physics ticks per second = %d, seed %d, hold %d paused ticks" % [Engine.physics_ticks_per_second, SEED, HOLD])
	var main = load(MAIN).instantiate()
	main.ai_seed = SEED                          # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	current_scene = main
	for i in 30:
		await physics_frame
	var p = main.player
	var w := 0
	while p.invuln_left > 0.0 and w < 120:
		await physics_frame
		w += 1
	_check("precondition: YunqiZ alive, not won, not paused", not p.is_dead and not main.level_won and not paused)
	p.take_damage(100000)                        # SETUP: YunqiZ destroyed as a shell would
	_info("SETUP YunqiZ destroyed by take_damage(100000) at %s, %d enemies left" % [str(p.global_position), main.remaining])
	_check("destroyed: the respawn message is visible", p.is_dead and main.message.visible,
		"dead %s, message.visible %s, text \"%s\"" % [str(p.is_dead), str(main.message.visible), main.message.text])

	# Pause.
	w = await _toggle_pause(true)
	_info("tree paused after %d physics tick(s)" % w)
	_check("the pause action paused the tree", paused and main.paused)
	_check("paused: the respawn message is hidden", not main.message.visible,
		"message.visible %s, text \"%s\"" % [str(main.message.visible), main.message.text])
	_check("paused: PAUSED is visible", main.pause_label.visible)

	var msg_ticks := 0
	var unpaused_ticks := 0
	var alive_ticks := 0
	for k in HOLD:
		await physics_frame
		if main.message.visible:
			msg_ticks += 1
		if not paused:
			unpaused_ticks += 1
		if not p.is_dead:
			alive_ticks += 1
	_check("the tree stayed paused for %d ticks" % HOLD, unpaused_ticks == 0, "%d unpaused" % unpaused_ticks)
	_check("paused %d ticks: the respawn message is hidden on every tick" % HOLD, msg_ticks == 0,
		"visible on %d of %d ticks" % [msg_ticks, HOLD])
	_check("paused %d ticks: YunqiZ is still destroyed" % HOLD, alive_ticks == 0, "alive on %d ticks" % alive_ticks)

	# Resume.
	w = await _toggle_pause(false)
	_info("tree resumed after %d physics tick(s)" % w)
	_check("the pause action resumed the tree", not paused and not main.paused)
	_check("resumed: YunqiZ is still waiting to respawn", p.is_dead)
	_check("resumed: the respawn message is visible again", main.message.visible,
		"message.visible %s" % str(main.message.visible))
	_check("resumed: PAUSED is hidden", not main.pause_label.visible)

	# Until the respawn the message stays; after it, hidden.
	var hidden_while_dead := 0
	var respawn_tick := -1
	for k in 6 * Engine.physics_ticks_per_second:
		await physics_frame
		if not p.is_dead:
			respawn_tick = k + 1
			break
		if not main.message.visible:
			hidden_while_dead += 1
	_info("respawned %s ticks after Resume" % str(respawn_tick))
	_check("after Resume: the message stays visible until the respawn", respawn_tick > 0 and hidden_while_dead == 0,
		"hidden on %d ticks while dead" % hidden_while_dead)
	_check("after the respawn: the respawn message is hidden", respawn_tick > 0 and not main.message.visible,
		"respawn tick %s, message.visible %s" % [str(respawn_tick), str(main.message.visible)])

	for a in ["move_left", "move_right", "move_up", "move_down", "fire", "pause"]:
		_inject(a, false)
	paused = false
	main.queue_free()
	current_scene = null
	await process_frame
	await process_frame
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
