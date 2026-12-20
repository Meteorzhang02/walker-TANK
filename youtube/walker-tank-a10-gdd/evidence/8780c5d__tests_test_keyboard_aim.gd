extends SceneTree
## A10 run 2b: keyboard aim (turret_left / turret_right on Q / E), last input wins, fire along the turret.
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_keyboard_aim.gd 30|60|144 300
##
## Input only through Input.parse_input_event (InputEventAction turret_left / turret_right / fire, and
## InputEventMouseMotion at the window point that shows a world point, as test_cover_hit_burst_state.gd).
## Reads only public properties: player.aim_angle, player.aim_by_keys, player.KEY_TURN_SPEED, shell.dir.
## SETUP (printed): ai_seed; the three enemies are frozen (KEEP_ACTIVE + PROCESS_MODE_DISABLED, as
## test_cover_hit_burst_state.gd) so nothing shoots YunqiZ; YunqiZ stays at the spawn point.
##
## Steps (each turn is measured by summing angle_difference over every physics tick, so wrap at +-PI does
## not matter; press and release are injected HOLD_TICKS physics ticks apart, so both carry the same input delay):
##   1. mouse motion to A (straight up, far away) -> aim follows A.
##   2. turret_right held 1.0 s -> +KEY_TURN_SPEED * 1.0 (clockwise on screen) within 2 degrees.
##   3. turret_left held 1.0 s -> -KEY_TURN_SPEED * 1.0 within 2 degrees.
##   4. turret_right held 0.5 s -> the turret points about 90 degrees away from A; then 30 ticks with no
##      input: aim unchanged (the mouse at A is ignored), aim_by_keys true.
##   5. mouse motion to B -> aim follows B, aim_by_keys false.
##   6. turret_right held 20 ticks, then fire -> the new shell's dir is within 5 degrees of the turret.

const ShellScript := preload("res://scripts/shell.gd")
const MAIN := "res://scenes/main.tscn"
const SEED := 2610
const HOLD_TICKS := 60                   # 1.0 s of physics time at 60 ticks per second
const TURN_TOL_DEG := 2.0
const FOLLOW_TOL := 0.01                 # rad, as test_cover_hit_burst_state.gd
const SHOT_TOL_DEG := 5.0

var passed := 0
var failed := 0
var rate := 60
var main: Node
var p: Node
var shells := []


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


## Real mouse input: a motion event at the window point that shows `world_pos`.
func _mouse_to(world_pos: Vector2) -> void:
	var vp: Viewport = main.get_viewport()
	var screen: Vector2 = vp.get_final_transform() * (vp.get_canvas_transform() * world_pos)
	var ev := InputEventMouseMotion.new()
	ev.position = screen
	ev.global_position = screen
	Input.parse_input_event(ev)


func _ticks(n: int) -> void:
	for i in n:
		await physics_frame


func _pivot() -> Vector2:
	return p.global_position + p.TURRET_OFFSET


## Holds `action` for `hold` physics ticks (press and release injected `hold` ticks apart), then waits
## `settle` ticks for the release to land. Returns [signed turn in rad, ticks in which the aim changed].
func _turn(action: String, hold: int, settle: int = 6) -> Array:
	var total := 0.0
	var moving := 0
	var prev: float = p.aim_angle
	_inject(action, true)
	for i in hold + settle:
		if i == hold:
			_inject(action, false)
		await physics_frame
		var d := angle_difference(prev, p.aim_angle)
		if absf(d) > 1e-6:
			moving += 1
		total += d
		prev = p.aim_angle
	return [total, moving]


func _on_fx_child(n: Node) -> void:
	if n.get_script() == ShellScript and n.shooter == p:
		shells.append({"dir": n.dir})        # read when the shell enters the tree (it may hit cover and free itself)


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	_info("physics ticks per second = %d" % rate)
	_check("turret_left / turret_right are not bound before main loads (no project.godot change)",
		not InputMap.has_action("turret_left") and not InputMap.has_action("turret_right"))
	main = load(MAIN).instantiate()
	main.ai_seed = SEED                      # SETUP: seeded before main enters the tree
	root.add_child(main)
	current_scene = main
	p = main.player
	for e in main.enemies:                   # SETUP: freeze the enemies (no shots at YunqiZ)
		e.disable_mode = CollisionObject2D.DISABLE_MODE_KEEP_ACTIVE
		e.process_mode = Node.PROCESS_MODE_DISABLED
	_info("SETUP: ai_seed %d; enemies frozen; YunqiZ at %s" % [SEED, str(p.global_position)])
	main.fx_layer.child_entered_tree.connect(_on_fx_child)
	var keys := []
	for a in ["turret_left", "turret_right"]:
		var names := []
		for ev in InputMap.action_get_events(a):
			names.append(OS.get_keycode_string(ev.physical_keycode) if ev is InputEventKey else ev.as_text())
		keys.append("%s=%s" % [a, str(names)])
	_info("bindings: %s" % ", ".join(PackedStringArray(keys)))
	_check("turret_left is Q only, turret_right is E only",
		InputMap.action_get_events("turret_left").size() == 1 and InputMap.action_get_events("turret_left")[0].physical_keycode == KEY_Q
		and InputMap.action_get_events("turret_right").size() == 1 and InputMap.action_get_events("turret_right")[0].physical_keycode == KEY_E)
	var speed: float = p.KEY_TURN_SPEED
	_info("KEY_TURN_SPEED = %.6f rad/s (%.2f deg/s)" % [speed, rad_to_deg(speed)])
	await _ticks(10)

	# 1. Mouse aim.
	var a_pos: Vector2 = _pivot() + Vector2(0, -400)
	var a_ang := -PI / 2
	_mouse_to(a_pos)
	await _ticks(4)
	_check("1: mouse motion to A (up) aims the turret at A (aim %.4f, want %.4f)" % [p.aim_angle, a_ang],
		absf(angle_difference(p.aim_angle, a_ang)) < FOLLOW_TOL and not p.aim_by_keys)

	# 2. turret_right 1.0 s.
	var r: Array = await _turn("turret_right", HOLD_TICKS)
	var want := speed * float(HOLD_TICKS) / float(rate)
	_info("2: turret_right turned %.3f deg in %d ticks (aim now %.4f)" % [rad_to_deg(r[0]), r[1], p.aim_angle])
	_check("2: turret_right held 1.0 s turns clockwise by %.1f deg (got %.3f, tol %.1f)" % [rad_to_deg(want), rad_to_deg(r[0]), TURN_TOL_DEG],
		absf(rad_to_deg(r[0] - want)) <= TURN_TOL_DEG)
	_check("2: the turret is under keyboard control", p.aim_by_keys)

	# 3. turret_left 1.0 s.
	r = await _turn("turret_left", HOLD_TICKS)
	_info("3: turret_left turned %.3f deg in %d ticks (aim now %.4f)" % [rad_to_deg(r[0]), r[1], p.aim_angle])
	_check("3: turret_left held 1.0 s turns counter-clockwise by %.1f deg (got %.3f, tol %.1f)" % [rad_to_deg(-want), rad_to_deg(r[0]), TURN_TOL_DEG],
		absf(rad_to_deg(r[0] + want)) <= TURN_TOL_DEG)

	# 4. Away from A, then idle: the mouse at A is ignored.
	r = await _turn("turret_right", HOLD_TICKS / 2)
	var held: float = p.aim_angle
	_info("4: turret_right 0.5 s turned %.3f deg; aim %.4f, %.1f deg from A" % [rad_to_deg(r[0]), held, rad_to_deg(absf(angle_difference(held, a_ang)))])
	await _ticks(30)
	_check("4: 30 ticks with the mouse still at A and no motion: aim unchanged (%.4f -> %.4f), A is %.1f deg away" % [held, p.aim_angle, rad_to_deg(absf(angle_difference(held, a_ang)))],
		absf(angle_difference(p.aim_angle, held)) < 1e-6 and absf(angle_difference(held, a_ang)) > deg_to_rad(45.0) and p.aim_by_keys)

	# 5. Mouse motion gives control back.
	var b_pos: Vector2 = _pivot() + Vector2(300, -400)
	var b_ang := (b_pos - _pivot()).angle()
	_mouse_to(b_pos)
	await _ticks(4)
	_check("5: a mouse motion event to B gives control back: aim follows B (aim %.4f, want %.4f), aim_by_keys false" % [p.aim_angle, b_ang],
		absf(angle_difference(p.aim_angle, b_ang)) < FOLLOW_TOL and not p.aim_by_keys)

	# 6. Keyboard aim, then fire.
	r = await _turn("turret_right", 20)
	var aim_before: float = p.aim_angle
	_info("6: turret_right 20 ticks turned %.3f deg; aim %.4f" % [rad_to_deg(r[0]), aim_before])
	var n0 := shells.size()
	_inject("fire", true)
	for i in 20:
		await physics_frame
		if shells.size() > n0:
			break
	_inject("fire", false)
	await _ticks(4)
	_check("6: the fire action after keyboard aim spawns a shell", shells.size() > n0, "shells %d -> %d" % [n0, shells.size()])
	if shells.size() > n0:
		var sdir: Vector2 = shells[n0].dir
		var dev := rad_to_deg(absf(angle_difference(sdir.angle(), aim_before)))
		_check("6: the shell travels along the turret (dir %.4f rad, turret %.4f rad, off %.3f deg, tol %.1f)" % [sdir.angle(), aim_before, dev, SHOT_TOL_DEG],
			dev <= SHOT_TOL_DEG)
	_check("6: the turret did not move while firing (%.4f -> %.4f)" % [aim_before, p.aim_angle], absf(angle_difference(p.aim_angle, aim_before)) < 1e-6)

	main.queue_free()
	current_scene = null
	await process_frame
	await process_frame
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
