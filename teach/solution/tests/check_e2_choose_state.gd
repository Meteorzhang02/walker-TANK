extends SceneTree
## Check E2: the priority order and attack hysteresis. Runs scenes/e2_choose_state.tscn through the
## real loop and reads only the enemy's `state` on every physics tick. After setup, YunqiZ moves
## only by injected move_left / move_right input; damage is dealt with take_damage(), as a shell would.
##   Case 1: hurt (30 %) and seeing YunqiZ at 250 px -> TAKE_COVER, never ATTACK.
##   Case 2: healthy and seeing YunqiZ at 250 px -> ATTACK.
##   Case 3 (CHANGE-BRIEF R1 item 7): YunqiZ drives in from 460 px to 290 px (ATTACK), then parks
##   at 305 px and at 320 px for 1 s each. Correct: one switch into ATTACK, none after it.
## Run from the walker-TANK repository root:
##   GODOT_PROJECT=teach/starter bash scripts/run-test.sh check_e2_choose_state.gd 60

const SCENE := "res://scenes/e2_choose_state.tscn"
const SETTLE_TICKS := 30         # 0.5 s: several decision ticks
const PARK_TICKS := 60           # 1 s
const DRIVE_LIMIT := 600         # ticks; a drive that takes longer is a broken scene

var State = load("res://scripts/e2_choose_state.gd").State
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, ok: bool, message: String) -> void:
	if ok:
		print("PASS  " + name)
	else:
		failures += 1
		print("FAIL  " + name)
		print("      " + message)


func _name(s: int) -> String:
	return State.keys()[s]


func _inject(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0
	Input.parse_input_event(ev)


func _make(distance: float) -> Node:
	var scene = load(SCENE).instantiate()
	var enemy = scene.get_node("Enemy")
	scene.get_node("YunqiZ").position = enemy.position + Vector2(distance, 0)   # setup
	return scene


func _end(scene: Node) -> void:
	_inject("move_left", false)
	_inject("move_right", false)
	scene.queue_free()
	await process_frame
	await physics_frame


## Case 1 and 2: YunqiZ parked at 250 px; returns the states seen on every tick.
func _parked_case(hurt: bool) -> Array:
	var scene := _make(250.0)
	var enemy = scene.get_node("Enemy")
	root.add_child(scene)
	if hurt:
		enemy.take_damage(70)       # 100 -> 30 health, before the first decision tick
	var seen := []
	for i in SETTLE_TICKS:
		await physics_frame
		seen.append(enemy.state)
	await _end(scene)
	return seen


## Drives YunqiZ with `action` until the distance passes `goal_px`, then releases and parks
## `park_ticks`. Appends [state, distance] of every tick to `out`.
func _drive(scene: Node, action: String, goal_px: float, park_ticks: int, out: Array) -> void:
	var enemy = scene.get_node("Enemy")
	var player = scene.get_node("YunqiZ")
	_inject(action, true)
	for i in DRIVE_LIMIT:
		await physics_frame
		var d: float = enemy.global_position.distance_to(player.global_position)
		out.append([enemy.state, d])
		if (action == "move_left" and d <= goal_px) or (action == "move_right" and d >= goal_px):
			break
	_inject(action, false)
	for i in park_ticks:
		await physics_frame
		out.append([enemy.state, enemy.global_position.distance_to(player.global_position)])


func _run() -> void:
	print("E2 choose_state: priority order, then hysteresis at the attack boundary")

	# Case 1: hurt and seeing.
	var hurt: Array = await _parked_case(true)
	var got: int = hurt[-1]
	_check("hurt (30 %) and seeing YunqiZ at 250 px: TAKE_COVER", got == State.TAKE_COVER,
		"Expected TAKE_COVER, got " + _name(got) + " — TAKE_COVER has to come before ATTACK in the priority order.")
	_check("hurt and seeing YunqiZ at 250 px: never ATTACK", not hurt.has(State.ATTACK),
		"Expected TAKE_COVER, got ATTACK — TAKE_COVER has to come before ATTACK in the priority order.")

	# Case 2: healthy and seeing.
	var healthy: Array = await _parked_case(false)
	got = healthy[-1]
	_check("healthy and seeing YunqiZ at 250 px: ATTACK", got == State.ATTACK,
		"Expected ATTACK, got " + _name(got) + " — a healthy tank that sees YunqiZ within 300 px (ATTACK_RANGE) attacks.")

	# Case 3: drive in to 290 px, back out to 305 px and 320 px.
	var scene := _make(460.0)
	root.add_child(scene)
	var phases := [["290", "move_left", 290.0], ["305", "move_right", 305.0], ["320", "move_right", 320.0]]
	var logs := []
	for ph in phases:
		var phase_log := []
		await _drive(scene, ph[1], ph[2], SETTLE_TICKS if ph[0] == "290" else PARK_TICKS, phase_log)
		logs.append(phase_log)
		print("INFO  phase %s px: parked at %.1f px, state %s" % [ph[0], phase_log[-1][1], _name(phase_log[-1][0])])
	await _end(scene)

	var at_290: int = logs[0][-1][0]
	_check("drove in to 290 px: ATTACK", at_290 == State.ATTACK,
		"Expected ATTACK at 290 px, got " + _name(at_290) + " — a healthy tank that sees YunqiZ within 300 px (ATTACK_RANGE) attacks.")

	# Switches after the first ATTACK, and in which phase they happened.
	var switches := 0
	var into_attack := 0
	var left_at := ""
	var prev: int = State.PATROL
	var in_attack := false
	for i in logs.size():
		for entry in logs[i]:
			var s: int = entry[0]
			if s != prev:
				if s == State.ATTACK:
					into_attack += 1
				if in_attack:
					switches += 1
					if left_at == "":
						left_at = phases[i][0]
				prev = s
			if s == State.ATTACK:
				in_attack = true
	_check("exactly one switch into ATTACK", into_attack == 1,
		"Switched into ATTACK %d time(s) — expected exactly one, on the way in to 290 px." % into_attack)
	_check("no switch after ATTACK while parked at 305 px and 320 px", in_attack and switches == 0,
		("Left ATTACK at " + left_at + " px — once in ATTACK, the tank should stay until YunqiZ is beyond 340 px (ATTACK_RANGE_EXIT).") if in_attack
		else "Never reached ATTACK, so the tank could not stay in it — fix the ATTACK rule first.")

	print("RESULT: %s (%d failure(s))" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)
