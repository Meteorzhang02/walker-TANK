extends Node
## Scripted-input capture driver for the A9 film (walker-tank-a9-fsm). Lives only in git-archive scratch copies
## (as res://walkthrough/film_driver.gd, autoload), never in the walker-TANK repository.
##
## What it WRITES:
##   - input only, during play: Input.action_press/release on the game's own actions (move_*, fire), one F3 key
##     event (the game's own debug_ai action), and the real mouse cursor (Viewport.warp_mouse) for turret aim;
##   - SETUP before the first physics tick, only in the modes that say so, copying the AI tests' labelled setup
##     lines exactly: main.ai_seed (all A9 modes, as every AI test), start positions and a zero patrol box
##     (modes "stuck", as tests/test_ai_r11_unstick.gd "R11 yard CHASE"; "hyst", as tests/test_ai_f2_hysteresis.gd
##     case A), and target = null on the other two tanks ("hyst", as that test). Each setup write is logged.
##   - its own readout panel (a CanvasLayer Label), which displays values it READS.
## It never sets health, timers, states, collisions, never calls an AI function, never teleports during play.
## Every mode asserts its result; failures quit with exit code 3, timeouts too.
##
## Modes (--mode=): a8 (tag a8 main.tscn), s1 (main.tscn), s2 (ai_cover_yard.tscn), stuck (ai_cover_yard.tscn,
## at c1606ca and at HEAD), hyst (main.tscn).

const SIN_E := 0.8192
const BARREL_LEN := 40.4
const TURRET_OFFSET := Vector2(0.0, -10.85)
const SHELL_SPEED := 460.0
const DIRS8 := [Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0), Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1)]
const NAMES8 := ["right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"]
const STATES := ["PATROL", "CHASE", "ATTACK", "TAKE_COVER"]

var mode := "s1"
var seed_v := -1
var log_path := "user://film-inputs.jsonl"
var main = null
var tick := 0
var phase := "boot"
var phase_tick := 0
var held := {}
var fire_held := false
var aim_world := Vector2(400, 300)
var log_file: FileAccess
var readout: Label
var last_state := {}
var last_sees := {}
var last_hp := {}
var last_stage := {}
var fired := {}
var star = null                      # the enemy this mode follows
var hide_pt := Vector2.ZERO
var hide_cover = null
var cover_wall = null
var wall_broken_tick := -1
var mark := -1
var shots := 0
var last_fire_count := 0
var trail := []                      # [tick, pos] of star, for the moved-in-0.5-s readout
var max_blocked := 0
var blocked_run := 0
var player_fired := 0
var attack_shots := 0                # shots by `star` fired while it was in ATTACK (s1)
var route_i := 0
## Timing (seconds), set per take so the action lands on the narration: --intro (idle before driving),
## --hold (s1: least time from the notice to the hide), --after (s1: time kept after PATROL), --watch (s2: time
## at the cover point before the wall is shot).
var t_intro := 1.0
var t_hold := 0.0
var t_after := 1.25
var t_watch := 0.75
const APPROACH := [Vector2(450, 600), Vector2(700, 440)]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -100
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--log="):
			log_path = a.substr(6)
		elif a.begins_with("--mode="):
			mode = a.substr(7)
		elif a.begins_with("--seed="):
			seed_v = int(a.substr(7))
		elif a.begins_with("--intro="):
			t_intro = float(a.substr(8))
		elif a.begins_with("--hold="):
			t_hold = float(a.substr(7))
		elif a.begins_with("--after="):
			t_after = float(a.substr(8))
		elif a.begins_with("--watch="):
			t_watch = float(a.substr(8))
	log_file = FileAccess.open(log_path, FileAccess.WRITE)
	_log({"ev": "driver_start", "method": "scripted-input", "mode": mode, "seed": seed_v, "intro": t_intro,
		"hold": t_hold, "after": t_after, "watch": t_watch})
	get_tree().node_added.connect(_on_node_added)
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	readout = Label.new()
	var ls := LabelSettings.new()
	ls.font_size = 13
	ls.font_color = Color(1, 1, 1)
	ls.outline_size = 5
	ls.outline_color = Color(0, 0, 0, 0.9)
	readout.label_settings = ls
	readout.position = Vector2(14, 592)
	layer.add_child(readout)


## SETUP: the seed goes in before main's _ready() builds the enemies (as every AI test: main.ai_seed = SEED).
func _on_node_added(n: Node) -> void:
	if seed_v != -1 and n.get_parent() == get_tree().root and "ai_seed" in n:
		n.ai_seed = seed_v
		_log({"ev": "SETUP", "what": "main.ai_seed = %d (before main enters the tree, as the AI tests)" % seed_v})


func _log(d: Dictionary) -> void:
	d["tick"] = tick
	d["frame"] = Engine.get_frames_drawn()
	d["phase"] = phase
	log_file.store_line(JSON.stringify(d))
	log_file.flush()


func _fail(msg: String) -> void:
	_release_all()
	_log({"ev": "FAIL", "msg": msg})
	push_error("CAPTURE FAIL: " + msg)
	get_tree().quit(3)


func _done(ok: bool, extra := {}) -> void:
	_release_all()
	extra["ev"] = "assert_end"
	extra["ok"] = ok
	_log(extra)
	if not ok:
		_fail("end assertion failed")
		return
	_log({"ev": "DONE"})
	get_tree().quit(0)


func _press(action: String) -> void:
	if held.get(action, false):
		return
	held[action] = true
	Input.action_press(action)
	_log({"ev": "press", "action": action})


func _release(action: String) -> void:
	if not held.get(action, false):
		return
	held[action] = false
	Input.action_release(action)
	_log({"ev": "release", "action": action})


func _release_all() -> void:
	for a in held.keys():
		_release(a)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = code
		ev.keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
	_log({"ev": "key_tap", "key": OS.get_keycode_string(code)})


func _move(dir_name: String) -> void:
	var want := {}
	if dir_name != "":
		for part in dir_name.split("_"):
			want["move_" + part] = true
	for a in ["move_up", "move_down", "move_left", "move_right"]:
		if want.get(a, false):
			_press(a)
		else:
			_release(a)


func _dir_name(v: Vector2) -> String:
	var best := ""
	var best_dot := -2.0
	for i in 8:
		var dd: float = (DIRS8[i] as Vector2).normalized().dot(v.normalized())
		if dd > best_dot:
			best_dot = dd
			best = NAMES8[i]
	return best


## Drive toward a point with the 8 movement keys; true when within `tol` px.
func _drive_to(pt: Vector2, tol := 6.0) -> bool:
	var to: Vector2 = pt - main.player.global_position
	if to.length() <= tol:
		_move("")
		return true
	_move(_dir_name(to))
	return false


func _set_fire(on: bool) -> void:
	if on and not fire_held:
		fire_held = true
		_press("fire")
	elif not on and fire_held:
		fire_held = false
		_release("fire")


func _warp_aim() -> void:
	var vp := get_viewport()
	vp.warp_mouse(vp.get_canvas_transform() * aim_world)


## Point the cursor so the shell line (which starts at the muzzle) passes through `target`.
func _aim_at(target: Vector2) -> void:
	var p = main.player
	var ppos: Vector2 = p.global_position
	var pivot: Vector2 = ppos + TURRET_OFFSET
	var d: Vector2 = (target - ppos).normalized()
	for i in 4:
		var ground := Vector2(d.x, d.y / SIN_E).normalized()
		var muzzle: Vector2 = ppos + Vector2(ground.x, ground.y * SIN_E) * BARREL_LEN
		d = (target - muzzle).normalized()
	aim_world = pivot + d * 220.0


func _aimed() -> float:
	var p = main.player
	return absf(wrapf(p.aim_angle - (aim_world - (p.global_position + TURRET_OFFSET)).angle(), -PI, PI))


## Fire one shell when ok; release the button once the game's own fired signal arrives.
func _shoot_when(ok: bool) -> void:
	if fire_held and player_fired > last_fire_count:
		last_fire_count = player_fired
		_set_fire(false)
		return
	_set_fire(ok and not main.player.is_dead and main.player.reload_left <= 0.0)


func _lead(e) -> Vector2:
	var ppos: Vector2 = main.player.global_position
	var pos: Vector2 = e.global_position
	for i in 4:
		pos = e.global_position + e.velocity * (ppos.distance_to(pos) / SHELL_SPEED)
	return pos


func _clear_line(from: Vector2, to: Vector2, target) -> bool:
	# three parallel rays (centre and +-8 px) so a shell grazing a wall's end does not count as clear
	var side: Vector2 = (to - from).normalized().orthogonal() * 8.0
	for off in [Vector2.ZERO, side, -side]:
		var q := PhysicsRayQueryParameters2D.create(from + off, to + off, 1 | 2, [main.player.get_rid()])
		var hit: Dictionary = main.player.get_world_2d().direct_space_state.intersect_ray(q)
		if not (hit.is_empty() or hit.collider == target):
			return false
	return true


func _covers() -> Array:
	var out := []
	for c in main.actors.get_children():
		if c.has_method("take_hit"):
			out.append(c)
	return out


func _go(p: String) -> void:
	_log({"ev": "phase_end", "next": p})
	phase = p
	phase_tick = 0
	_log({"ev": "phase_start"})


func _has_fsm(e) -> bool:
	return "fsm" in e and e.fsm != null


func _st(e) -> String:
	return STATES[e.state] if _has_fsm(e) else "wander"


# ---------------------------------------------------------------- observation (read only) + readout

func _observe() -> void:
	var p = main.player
	for i in main.enemies.size():
		var e = main.enemies[i]
		if e.is_dead:
			continue
		if _has_fsm(e):
			var s := _st(e)
			if s != last_state.get(i, ""):
				_log({"ev": "state", "enemy": i, "state": s, "from": last_state.get(i, ""),
					"dist": e.global_position.distance_to(p.global_position),
					"pos": [e.global_position.x, e.global_position.y], "hp": e.health})
				last_state[i] = s
			var sees: bool = e.fsm.sees
			if sees != last_sees.get(i, null):
				_log({"ev": "sees", "enemy": i, "sees": sees, "dist": e.global_position.distance_to(p.global_position)})
				last_sees[i] = sees
		if e.health != last_hp.get(i, -1):
			_log({"ev": "enemy_health", "enemy": i, "hp": e.health, "pos": [e.global_position.x, e.global_position.y]})
			last_hp[i] = e.health
	for c in _covers():
		var k := str(c.position)
		if c.stage != last_stage.get(k, 0):
			_log({"ev": "cover_stage", "cover": [c.position.x, c.position.y], "stage": c.stage})
			last_stage[k] = c.stage
	_readout()


func _readout() -> void:
	var p = main.player
	var lines := ["film driver readout · reads game state only"]
	for i in main.enemies.size():
		var e = main.enemies[i]
		if e.is_dead:
			lines.append("tank %d: destroyed" % i)
			continue
		var d: float = e.global_position.distance_to(p.global_position)
		if _has_fsm(e):
			var t := "tank %d: %s · %.0f px from YunqiZ · %s" % [i, _st(e), d, "sees YunqiZ" if e.fsm.sees else "does not see YunqiZ"]
			if mode == "s2":
				t += " · health %d/%d" % [e.health, e.max_health]
			if mode == "hyst" and i == 0:
				t = "tank 0: %s · %.1f px from YunqiZ" % [_st(e), d]
			lines.append(t)
		else:
			var to: Vector2 = p.global_position - e.global_position
			var off := rad_to_deg(absf(wrapf(e.aim_angle - to.angle(), -PI, PI)))
			var los: bool = e._has_line_of_sight()
			lines.append("tank %d: wandering · turret %.0f° off YunqiZ · line of sight %s" % [i, off, "clear" if los else "BLOCKED"])
	if mode == "stuck" and star != null:
		var moved := 0.0
		if trail.size() > 0:
			moved = star.global_position.distance_to(trail[0][1])
		lines.append("tank 0 moved %.1f px in the last 0.5 s · longest stuck run %.2f s" % [moved, max_blocked / 60.0])
	readout.text = "\n".join(lines)


func _on_enemy_fired(_t, i: int) -> void:
	var e = main.enemies[i]
	fired[i] += 1
	if e == star and _st(e) == "ATTACK":
		attack_shots += 1
	_log({"ev": "enemy_fired", "enemy": i, "state": _st(e), "dist": e.global_position.distance_to(main.player.global_position)})


# ---------------------------------------------------------------- main loop

func _physics_process(delta: float) -> void:
	if main == null:
		var s = get_tree().current_scene
		if s != null and "player" in s and s.player != null and "enemies" in s:
			main = s
			main.player.fired.connect(func(_t): player_fired += 1)
			for i in main.enemies.size():
				var e = main.enemies[i]
				fired[i] = 0
				e.fired.connect(_on_enemy_fired.bind(i))
			_log({"ev": "attached", "scene": s.scene_file_path, "window": [get_window().size.x, get_window().size.y],
				"physics_tps": Engine.physics_ticks_per_second})
			aim_world = main.player.global_position + Vector2.RIGHT.rotated(-0.6) * 220.0
			_setup()
			_go("intro")
		return
	tick += 1
	phase_tick += 1
	if tick == 2 and mode != "a8":
		_key(KEY_F3)
	_observe()
	if tick > 60 * 90:
		_fail("timeout in phase " + phase)
		return
	match mode:
		"a8":
			_mode_a8()
		"s1":
			_mode_s1()
		"s2":
			_mode_s2()
		"stuck":
			_mode_stuck()
		"hyst":
			_mode_hyst()
	_warp_aim()


func _setup() -> void:
	if mode == "stuck":
		star = main.enemies[0]
		main.player.global_position = Vector2(637.3, 552)
		star.global_position = Vector2(637.3, 200)
		star.arena = Rect2(Vector2(637.3, 200), Vector2.ZERO)
		_log({"ev": "SETUP", "what": "as tests/test_ai_r11_unstick.gd 'R11 yard CHASE': YunqiZ at (637.3, 552), tank 0 at (637.3, 200), tank 0 patrol box Rect2(start, 0)"})
	elif mode == "hyst":
		star = main.enemies[0]
		for i in range(1, main.enemies.size()):
			main.enemies[i].target = null
		main.player.global_position = Vector2(940, 440)
		star.global_position = Vector2(500, 440)
		star.arena = Rect2(Vector2(500, 440), Vector2.ZERO)
		_log({"ev": "SETUP", "what": "as tests/test_ai_f2_hysteresis.gd case A: tank 0 at (500, 440) held by a zero patrol box, YunqiZ at (940, 440), tanks 1 and 2 target = null"})


# ---------------------------------------------------------------- a8: the old enemy

func _mode_a8() -> void:
	var p = main.player
	if p.is_dead:
		_fail("a8: YunqiZ died in phase " + phase)
		return
	aim_world = p.global_position + TURRET_OFFSET + Vector2(220, -120)
	match phase:
		"intro":
			if phase_tick >= 60:
				_go("hide")
		"hide":
			# Drive behind the cover at (320, 480), on its south side, and park there.
			if _drive_to(Vector2(318, 512), 4.0):
				_go("park")
			elif phase_tick > 60 * 8:
				_fail("a8: never reached the wall")
		"park":
			if phase_tick % 60 == 0:
				for i in main.enemies.size():
					var e = main.enemies[i]
					var to: Vector2 = p.global_position - e.global_position
					_log({"ev": "a8_aim", "enemy": i, "off_deg": rad_to_deg(absf(wrapf(e.aim_angle - to.angle(), -PI, PI))),
						"los": e._has_line_of_sight(), "pos": [e.global_position.x, e.global_position.y]})
			if phase_tick >= int(60 * 9.5):
				_done(not p.is_dead, {"player_dead": p.is_dead})


# ---------------------------------------------------------------- s1: notice, chase, attack, hide, give up

func _nearest_enemy():
	var best = null
	for e in main.enemies:
		if not e.is_dead and (best == null or e.global_position.distance_to(main.player.global_position) < best.global_position.distance_to(main.player.global_position)):
			best = e
	return best


func _mode_s1() -> void:
	var p = main.player
	if p.is_dead:
		_fail("s1: YunqiZ died in phase " + phase)
		return
	match phase:
		"intro":
			aim_world = p.global_position + TURRET_OFFSET + Vector2(220, -120)
			if phase_tick >= int(t_intro * 60):
				_go("approach")
		"approach":
			# Drive through open ground (two waypoints clear of every wall) until a tank switches to CHASE.
			var n = _nearest_enemy()
			aim_world = n.global_position
			for e in main.enemies:
				if not e.is_dead and e.state == 1:
					star = e
			if star != null:
				_move("")
				_log({"ev": "notice", "enemy": main.enemies.find(star)})
				_go("wait_attack")
				return
			var wp: Vector2 = APPROACH[mini(route_i, APPROACH.size() - 1)]
			if _drive_to(wp, 6.0) and route_i < APPROACH.size() - 1:
				route_i += 1
			if phase_tick > 60 * 25:
				_fail("s1: no tank noticed YunqiZ")
		"wait_attack":
			aim_world = star.global_position
			_move("")
			if star.state == 2 and attack_shots >= 1 and phase_tick >= int(t_hold * 60):
				if mark < 0:
					mark = phase_tick
				if phase_tick - mark >= 20:
					_pick_hide()
					if hide_cover != null:
						_go("hide")
			elif phase_tick > 60 * 12:
				_fail("s1: the tank never attacked and fired")
		"hide":
			aim_world = star.global_position
			if _drive_to(hide_pt, 5.0):
				_go("hidden")
			elif phase_tick > 60 * 8:
				_fail("s1: never reached the hiding spot")
		"hidden":
			_move("")
			aim_world = star.global_position
			if star.state == 0:
				if mark < 100000:
					mark = 100000 + phase_tick
				if phase_tick - (mark - 100000) >= int(t_after * 60):
					_done(true, {"star": main.enemies.find(star)})
			elif phase_tick > 60 * 10:
				_fail("s1: the tank never went back to PATROL")


## The hiding spot: behind the standing cover that best shields YunqiZ from `star`, on the far side from star.
func _pick_hide() -> void:
	# Candidate spots round every standing wall (16 directions, outside the wall's box); keep a spot if
	# (a) star's line of sight to it is cut by a wall, (b) a tank-sized circle fits there, and (c) YunqiZ can
	# drive to it in a straight line (circle swept on mask 1). Pick the nearest. Reads only.
	var p = main.player
	var best := INF
	hide_cover = null
	var space = p.get_world_2d().direct_space_state
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	for c in _covers():
		if c.stage >= 2:
			continue
		for k in 16:
			var a := TAU * k / 16.0
			var pt: Vector2 = c.global_position + Vector2(cos(a) * 60.0, sin(a) * 36.0)
			var rq := PhysicsRayQueryParameters2D.create(star.global_position, pt, 1, [star.get_rid(), p.get_rid()])
			var hit: Dictionary = space.intersect_ray(rq)
			if hit.is_empty() or not hit.collider.has_method("take_hit"):
				continue
			var sq := PhysicsShapeQueryParameters2D.new()
			sq.shape = circle
			sq.transform = Transform2D(0.0, pt)
			sq.collision_mask = 1
			sq.exclude = [p.get_rid()]
			if not space.intersect_shape(sq, 1).is_empty():
				continue
			var mq := PhysicsShapeQueryParameters2D.new()
			mq.shape = circle
			mq.transform = Transform2D(0.0, p.global_position)
			mq.motion = pt - p.global_position
			mq.collision_mask = 1
			mq.exclude = [p.get_rid()]
			var frac: PackedFloat32Array = space.cast_motion(mq)
			if frac.size() < 1 or frac[0] < 1.0:
				continue
			var cost: float = p.global_position.distance_to(pt)
			if cost < best:
				best = cost
				hide_pt = pt
				hide_cover = c
	if hide_cover == null:
		_fail("s1: no drivable hiding spot")
		return
	_log({"ev": "hide_pick", "cover": [hide_cover.global_position.x, hide_cover.global_position.y], "pt": [hide_pt.x, hide_pt.y]})


# ---------------------------------------------------------------- s2: hit twice, take cover, wall lost

func _mode_s2() -> void:
	var p = main.player
	star = main.enemies[0]
	if p.is_dead:
		_fail("s2: YunqiZ died in phase " + phase)
		return
	match phase:
		"intro":
			aim_world = star.global_position
			if phase_tick >= int(t_intro * 60):
				_go("engage")
		"engage":
			var pt := _lead(star)
			_aim_at(pt)
			var clear := _clear_line(p.muzzle_position(), pt, star) and _clear_line(p.global_position, star.global_position, star)
			var d: float = p.global_position.distance_to(star.global_position)
			if clear and d < 380.0:
				_move("")
			else:
				_move(_dir_name(star.global_position - p.global_position))
			_shoot_when(clear and _aimed() < 0.04 and d < 380.0)
			if star.health <= 0.4 * star.max_health:
				_set_fire(false)
				_go("watch")
			elif phase_tick > 60 * 25:
				_fail("s2: never hit the tank twice")
		"watch":
			_move("")
			_set_fire(false)
			aim_world = star.global_position
			if star.state == 3 and star.fsm.has_cover and star.global_position.distance_to(star.fsm.cover_point) <= 16.0:
				if mark < 0:
					mark = phase_tick
					_log({"ev": "arrived", "pos": [star.global_position.x, star.global_position.y],
						"cover_point": [star.fsm.cover_point.x, star.fsm.cover_point.y]})
				if phase_tick - mark >= int(t_watch * 60):
					cover_wall = null
					var bd := INF
					for c in _covers():
						if c.stage < 2 and c.global_position.distance_to(star.global_position) < bd:
							bd = c.global_position.distance_to(star.global_position)
							cover_wall = c
					mark = -1
					_go("break")
			elif phase_tick > 60 * 10:
				_fail("s2: tank never reached its cover point")
		"break":
			_aim_at(cover_wall.global_position)
			_move("")
			_shoot_when(_aimed() < 0.04 and _clear_line(p.muzzle_position(), cover_wall.global_position, cover_wall))
			if cover_wall.stage >= 2:
				_set_fire(false)
				wall_broken_tick = tick
				_go("next")
			elif phase_tick > 60 * 15:
				_fail("s2: wall never broke")
		"next":
			_move("")
			aim_world = star.global_position
			if phase_tick >= 60 * 6:
				var ok: bool = star.state == 3 and star.fsm.has_cover
				_done(ok, {"state": _st(star), "cover_point": [star.fsm.cover_point.x, star.fsm.cover_point.y]})


# ---------------------------------------------------------------- stuck: the R11 yard CHASE setup, no input

func _mode_stuck() -> void:
	aim_world = main.player.global_position + TURRET_OFFSET + Vector2(0, -220)
	trail.append([tick, star.global_position])
	while trail.size() > 31:
		trail.pop_front()
	var moved: float = star.global_position.distance_to(trail[0][1])
	if star.move_dir != Vector2.ZERO and trail.size() >= 31 and moved < 2.0:
		blocked_run += 1
	else:
		blocked_run = 0
	max_blocked = maxi(max_blocked, blocked_run)
	if tick % 30 == 0:
		_log({"ev": "stuck_sample", "state": _st(star), "pos": [star.global_position.x, star.global_position.y],
			"moved_05s": moved, "blocked_run": blocked_run})
	if tick >= 60 * 13:
		_done(true, {"max_blocked_ticks": max_blocked, "pos": [star.global_position.x, star.global_position.y]})


# ---------------------------------------------------------------- hyst: drive in to 290 px, park at 305 px

func _mode_hyst() -> void:
	var p = main.player
	var d: float = p.global_position.distance_to(star.global_position)
	aim_world = star.global_position
	if p.is_dead:
		_fail("hyst: YunqiZ died")
		return
	match phase:
		"intro":
			if phase_tick >= int(t_intro * 60):
				_go("in")
		"in":
			_move("left")
			if d <= 290.0 and star.state == 2:
				_move("")
				_go("out")
			elif phase_tick > 60 * 8:
				_fail("hyst: never reached ATTACK")
		"out":
			if d >= 305.0:
				_move("")
				_log({"ev": "parked", "dist": d, "state": _st(star)})
				_go("park")
			else:
				_move("right")
		"park":
			_move("")
			if star.state != 2:
				_fail("hyst: left ATTACK at %.1f px" % d)
				return
			if phase_tick >= 60 * 7:
				_done(true, {"dist": d, "state": _st(star)})
