extends SceneTree
## A10 run 3: YunqiZ's respawn against pause and the round end (prompts/a10/prompt-3-respawn-audit.txt step 2).
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_respawn_rules.gd 30|60|144 300
##
## main.tscn is opened as in the game (root.add_child, current_scene), main.ai_seed = SEED before add_child.
## YunqiZ and the enemies are destroyed only through their public take_damage(100000), as a shell would (SETUP,
## printed). Pause and Resume only by the injected "pause" action. Reads: player.is_dead, player.health, positions,
## main.level_won, main.message.visible, the tree's paused flag. No private field is read.
##
## Unpaused game time is counted in physics ticks: a tick counts if the tree was unpaused while it ran (the paused
## flag seen right after physics_frame holds for the whole tick). The kill tick itself counts (the kill happens right
## after physics_frame, before the nodes run). RESPAWN_TIME 2.0 s = 120 ticks at 60 Hz physics (every --fixed-fps).
##
## Rule 1: destroyed, pause requested on the next tick, 300 paused ticks: no respawn while paused; after Resume he
##         respawns once 2.0 s of unpaused time has passed since the kill (+- 2 ticks).
## Rule 2: YunqiZ and the last enemy destroyed on the same tick (both orders), and YunqiZ destroyed 30 ticks before
##         the last enemy: level_won is true, YunqiZ stays destroyed for 300 ticks, the respawn message is not
##         visible on any of those ticks.
## Rule 3: destroyed with enemies left: respawns at the spawn point after 2.0 s (+- 2 ticks), full health, message
##         hidden (the existing behaviour stays).

const MainScript := preload("res://scripts/main.gd")
const MAIN := "res://scenes/main.tscn"
const SEED := 3101
const RESPAWN_TIME := 2.0
const TOL := 2
const HOLD := 300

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


func _new_main() -> Node:
	var main = load(MAIN).instantiate()
	main.ai_seed = SEED                      # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	current_scene = main
	return main


func _close_current() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "fire", "pause"]:
		_inject(a, false)
	paused = false
	var s := current_scene
	if s != null:
		s.queue_free()
	current_scene = null
	await process_frame
	await process_frame


func _wait_vulnerable(tanks: Array) -> void:
	var w := 0
	while w < 120:
		var ok := true
		for t in tanks:
			if t.invuln_left > 0.0:
				ok = false
		if ok:
			return
		await physics_frame
		w += 1


# ------------------------------------------------------------------ rule 1: pause

func _rule_pause() -> void:
	var main = _new_main()
	for i in 30:
		await physics_frame
	var p = main.player
	_check("1: precondition: YunqiZ alive after 30 ticks", not p.is_dead)
	await _wait_vulnerable([p])
	p.take_damage(100000)                    # SETUP: YunqiZ destroyed as a shell would
	_info("1: SETUP YunqiZ destroyed by take_damage(100000); pause requested on the next tick")
	_check("1: YunqiZ is destroyed", p.is_dead)
	var u := 1                               # the kill tick runs unpaused
	var respawn_u := -1
	var respawned_paused := -1
	_inject("pause", true)
	await physics_frame
	_inject("pause", false)
	var w := 1
	while not paused and w < 20:
		if not p.is_dead and respawn_u < 0:
			respawn_u = u
		u += 1
		await physics_frame
		w += 1
	_info("1: tree paused after %d physics tick(s); unpaused ticks since the kill: %d" % [w, u])
	_check("1: the pause action paused the tree", paused and main.paused)
	var unpaused_in_hold := 0
	for k in HOLD:
		await physics_frame
		if not paused:
			unpaused_in_hold += 1
		if not p.is_dead and respawned_paused < 0:
			respawned_paused = k + 1
	_check("1: the tree stayed paused for all %d ticks" % HOLD, unpaused_in_hold == 0, "%d unpaused" % unpaused_in_hold)
	_check("1: YunqiZ does not respawn during %d paused ticks (%.1f s)" % [HOLD, HOLD / float(rate)], respawned_paused < 0,
		"respawned on paused tick %d" % respawned_paused)
	# Resume: the pause action again (main is PROCESS_MODE_ALWAYS and toggles pause in _unhandled_input).
	_inject("pause", true)
	await physics_frame
	_inject("pause", false)
	w = 1
	while paused and w < 20:
		await physics_frame
		w += 1
	_check("1: the pause action resumed the tree", not paused and not main.paused)
	# From here every tick runs unpaused; the tick on which the flag was first seen false is unpaused too.
	if respawned_paused < 0:
		for k in 6 * rate:
			if not p.is_dead:
				respawn_u = u
				break
			u += 1
			await physics_frame
	var want := roundi(RESPAWN_TIME * rate)
	_info("1: respawn after %s unpaused ticks since the kill (want %d +- %d)" % [str(respawn_u), want, TOL])
	_check("1: after Resume YunqiZ respawns after %.1f s of unpaused time (%d +- %d ticks)" % [RESPAWN_TIME, want, TOL],
		respawned_paused < 0 and respawn_u > 0 and absi(respawn_u - want) <= TOL, "got %s, respawned while paused: %s" % [str(respawn_u), str(respawned_paused > 0)])
	_check("1: he respawned at the spawn point", not p.is_dead and p.global_position.distance_to(MainScript.SPAWN) < 1.0,
		str(p.global_position))
	await _close_current()


# ------------------------------------------------------------------ rule 2: round end

func _rule_round_end(variant: String) -> void:
	var main = _new_main()
	var p = main.player
	for i in 10:
		await physics_frame
	main.enemies[0].take_damage(100000)      # SETUP: e0 destroyed as a shell would
	main.enemies[1].take_damage(100000)      # SETUP: e1 destroyed as a shell would
	for i in 30:
		await physics_frame
	var e2 = main.enemies[2]
	_check("2 %s: precondition: YunqiZ and e2 alive, not won" % variant, not p.is_dead and not e2.is_dead and not main.level_won)
	await _wait_vulnerable([p, e2])
	match variant:
		"same tick, YunqiZ first":
			p.take_damage(100000)            # SETUP
			e2.take_damage(100000)           # SETUP: the last enemy, same tick
		"same tick, last enemy first":
			e2.take_damage(100000)           # SETUP: the last enemy
			p.take_damage(100000)            # SETUP: YunqiZ, same tick
		"YunqiZ 30 ticks before":
			p.take_damage(100000)            # SETUP
			for i in 30:
				await physics_frame
			e2.take_damage(100000)           # SETUP: the last enemy, 30 ticks later
	_info("2 %s: SETUP done: YunqiZ dead %s, e2 dead %s" % [variant, str(p.is_dead), str(e2.is_dead)])
	_check("2 %s: level_won is true" % variant, main.level_won)
	var alive_ticks := 0
	var msg_ticks := 0
	var first_alive := -1
	for k in HOLD:
		await physics_frame
		if not p.is_dead:
			alive_ticks += 1
			if first_alive < 0:
				first_alive = k + 1
		if main.message.visible:
			msg_ticks += 1
	_check("2 %s: YunqiZ does not respawn within %d ticks after the win" % [variant, HOLD], alive_ticks == 0,
		"alive from tick %d" % first_alive)
	_check("2 %s: the respawn message is not visible on any of the %d ticks" % [variant, HOLD], msg_ticks == 0,
		"visible on %d ticks, text \"%s\"" % [msg_ticks, main.message.text])
	_check("2 %s: VICTORY is shown" % variant, main.victory_panel.visible)
	await _close_current()


# ------------------------------------------------------------------ rule 3: normal respawn

func _rule_normal() -> void:
	var main = _new_main()
	var p = main.player
	for i in 30:
		await physics_frame
	await _wait_vulnerable([p])
	p.global_position = Vector2(300, 640)    # SETUP: moved off the spawn point, so the respawn position is visible
	await physics_frame
	p.take_damage(100000)                    # SETUP: destroyed as a shell would, enemies left
	_info("3: SETUP YunqiZ at (300, 640), destroyed with %d enemies left" % main.remaining)
	_check("3: YunqiZ destroyed, enemies left, not won", p.is_dead and main.remaining > 0 and not main.level_won)
	_check("3: the respawn message is visible while he is destroyed", main.message.visible)
	var u := 1
	var respawn_u := -1
	for k in 6 * rate:
		await physics_frame
		if not p.is_dead:
			respawn_u = u
			break
		u += 1
	var want := roundi(RESPAWN_TIME * rate)
	_info("3: respawn after %s ticks since the kill (want %d +- %d)" % [str(respawn_u), want, TOL])
	_check("3: respawns after %.1f s (%d +- %d ticks)" % [RESPAWN_TIME, want, TOL], respawn_u > 0 and absi(respawn_u - want) <= TOL,
		"got %s" % str(respawn_u))
	_check("3: at the spawn point %s with full health" % str(MainScript.SPAWN),
		p.global_position.distance_to(MainScript.SPAWN) < 1.0 and p.health == p.max_health, "%s, health %d" % [str(p.global_position), p.health])
	_check("3: the respawn message is hidden after the respawn", not main.message.visible)
	await _close_current()


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d, seed %d, RESPAWN_TIME %.1f s = %d ticks, tolerance %d" % [rate, SEED, RESPAWN_TIME, roundi(RESPAWN_TIME * rate), TOL])
	await _rule_pause()
	for v in ["same tick, YunqiZ first", "same tick, last enemy first", "YunqiZ 30 ticks before"]:
		await _rule_round_end(v)
	await _rule_normal()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
