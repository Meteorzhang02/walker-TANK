extends Node
## Scripted-input capture driver for the A10 walkthrough film (walker-tank-a10-walkthrough). Lives only in
## git-archive scratch copies of 8780c5d (as res://walkthrough/film_driver.gd, autoload), never in the
## walker-TANK repository.
##
## What it WRITES: input events only, through Input.parse_input_event, exactly as a keyboard and mouse would send
## them: key presses/releases of W A S D, Q E, Space, Esc, Enter, Up, Down and F3 (InputEventKey), and mouse
## motion (Viewport.warp_mouse plus an InputEventMouseMotion) for turret aim. No setup at all: no seed, no
## position, no health, no state, no timer, no AI call, no collision change, no teleport. The game is started
## from its own main scene (scenes/menu.tscn) with an empty APPDATA folder.
## What it READS (to choose inputs and to log): positions, health, FSM state, cover stage, labels, focus owner.
## It draws nothing on screen.
## Every take ends in its own assertions; any failure quits with exit code 3 (timeouts too).
##
## Modes (--mode=): round (launch -> menu -> whole round -> VICTORY -> Main menu -> Quit), relaunch (a new process:
## the menu shows the saved best -> Quit).

const SIN_E := 0.8192
const BARREL_LEN := 40.4
const TURRET_OFFSET := Vector2(0.0, -10.85)
const SHELL_SPEED := 460.0
const DIRS8 := [Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0), Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1)]
const NAMES8 := ["right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"]
const MOVE_KEYS := {"up": KEY_W, "down": KEY_S, "left": KEY_A, "right": KEY_D}
const STATES := ["PATROL", "CHASE", "ATTACK", "TAKE_COVER"]
const HZ := 60

var mode := "round"
var log_path := "user://film-inputs.jsonl"
var log_file: FileAccess
var tick := 0
var phase := "boot"
var phase_tick := 0
var scene = null
var menu_visits := 0
var main = null
var keys_down := {}                  # Key -> true while held
var tap_release := {}                # Key -> tick to release
var aim_world := Vector2(400, 300)
var last_mouse := Vector2(-1, -1)
var astar: AStarGrid2D
var path: PackedVector2Array = []
var path_goal := Vector2.INF
var path_age := 999
# observation
var last_state := {}
var last_from := {}
var recalm := 0
var last_sees := {}
var last_hp := {}
var last_stage := {}
var last_flags := {}
var player_fired := 0
var star = null
var star_i := -1
var attack_shots := 0
var hide_pt := Vector2.ZERO
var hide_cover = null
var mark := -1
var wall = null
var wall_shots := 0
var deaths := 0
var death_tick := -1
var pause_done := false
var pause_tick := -1
var resume_tick := -1
var dead_phase_return := ""
var cover_arrived := -1
var expect_best := ""
# timing (seconds), so the action lands on the narration
var t_menu := 3.0
var t_hold := 0.4
var t_after := 2.0
var t_gap := 1.2          # menu: between Down, Up and Enter
var t_f3 := 0.0           # after F3, wait (no tank engaged) before driving out
var t_pause := 4.0        # seconds paused
var t_respawn := 0.0      # after the respawn, wait before the last fight
var t_victory := 5.0      # on VICTORY before Down


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -100
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--log="):
			log_path = a.substr(6)
		elif a.begins_with("--mode="):
			mode = a.substr(7)
		elif a.begins_with("--menu="):
			t_menu = float(a.substr(7))
		elif a.begins_with("--hold="):
			t_hold = float(a.substr(7))
		elif a.begins_with("--after="):
			t_after = float(a.substr(8))
		elif a.begins_with("--gap="):
			t_gap = float(a.substr(6))
		elif a.begins_with("--f3wait="):
			t_f3 = float(a.substr(9))
		elif a.begins_with("--pause="):
			t_pause = float(a.substr(8))
		elif a.begins_with("--respawnwait="):
			t_respawn = float(a.substr(14))
		elif a.begins_with("--victory="):
			t_victory = float(a.substr(10))
		elif a.begins_with("--expect="):
			expect_best = a.substr(9).replace("_", " ")
	log_file = FileAccess.open(log_path, FileAccess.WRITE)
	_log({"ev": "driver_start", "method": "scripted-input", "mode": mode, "setup": "none",
		"user_data_dir": OS.get_user_data_dir(), "save_exists_at_start": FileAccess.file_exists("user://save.json")})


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


func _go(p: String) -> void:
	_log({"ev": "phase_end", "next": p})
	phase = p
	phase_tick = 0
	mark = -1
	_log({"ev": "phase_start"})


# ---------------------------------------------------------------- input (events only)

func _key_event(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _hold(code: Key) -> void:
	if keys_down.get(code, false):
		return
	keys_down[code] = true
	_key_event(code, true)
	_log({"ev": "key_down", "key": OS.get_keycode_string(code)})


func _let_go(code: Key) -> void:
	if not keys_down.get(code, false):
		return
	keys_down[code] = false
	_key_event(code, false)
	_log({"ev": "key_up", "key": OS.get_keycode_string(code)})


## A short press: down now, up 4 physics ticks (2 movie frames) later.
func _tap(code: Key) -> void:
	_hold(code)
	tap_release[code] = tick + 4
	_log({"ev": "key_tap", "key": OS.get_keycode_string(code), "focus": _focus_name()})


func _release_all() -> void:
	for k in keys_down.keys():
		_let_go(k)


func _move(dir_name: String) -> void:
	var want := {}
	if dir_name != "":
		for part in dir_name.split("_"):
			want[part] = true
	for n in MOVE_KEYS:
		if want.get(n, false):
			_hold(MOVE_KEYS[n])
		else:
			_let_go(MOVE_KEYS[n])


func _dir_name(v: Vector2) -> String:
	var best := ""
	var best_dot := -2.0
	for i in 8:
		var dd: float = (DIRS8[i] as Vector2).normalized().dot(v.normalized())
		if dd > best_dot:
			best_dot = dd
			best = NAMES8[i]
	return best


## The real cursor: warp it, and send the motion event a moving mouse sends (this is also what gives turret
## control back to the mouse after Q / E, player.gd _input).
func _mouse_to_aim() -> void:
	if main == null or not is_instance_valid(main):
		return
	var vp := get_viewport()
	var screen: Vector2 = vp.get_canvas_transform() * aim_world
	if screen.distance_to(last_mouse) < 0.5:
		return
	var ev := InputEventMouseMotion.new()
	ev.position = screen
	ev.global_position = screen
	ev.relative = screen - last_mouse if last_mouse.x >= 0 else Vector2.ZERO
	vp.warp_mouse(screen)
	Input.parse_input_event(ev)
	last_mouse = screen


func _focus_name() -> String:
	var f = get_viewport().gui_get_focus_owner()
	return "" if f == null else String(f.name)


# ---------------------------------------------------------------- the main loop

func _physics_process(_delta: float) -> void:
	tick += 1
	phase_tick += 1
	for k in tap_release.keys():
		if tick >= tap_release[k]:
			tap_release.erase(k)
			_let_go(k)
	var s = get_tree().current_scene
	if s != scene and s != null:
		scene = s
		_on_scene(s)
	if scene == null:
		return
	if tick > HZ * 400:
		_fail("timeout in phase " + phase)
		return
	if main != null and is_instance_valid(main) and scene == main:
		_observe()
		_game()
		if main != null and is_instance_valid(main):
			_mouse_to_aim()
	elif "start_btn" in scene:
		_menu()


func _on_scene(s) -> void:
	if "start_btn" in s:
		menu_visits += 1
		main = null
		_log({"ev": "scene", "scene": s.scene_file_path, "visit": menu_visits})
		_go("menu%d" % menu_visits)
	elif "player" in s and s.player != null:
		main = s
		_log({"ev": "scene", "scene": s.scene_file_path, "window": [get_window().size.x, get_window().size.y],
			"physics_tps": Engine.physics_ticks_per_second})
		main.player.fired.connect(func(_t): player_fired += 1; _log({"ev": "player_fired", "aim_by_keys": main.player.aim_by_keys}))
		main.player.damaged.connect(func(_t, a): _log({"ev": "player_damaged", "amount": a, "hp": main.player.health}))
		main.player.destroyed.connect(_on_player_destroyed)
		for i in main.enemies.size():
			var e = main.enemies[i]
			e.fired.connect(_on_enemy_fired.bind(i))
			e.destroyed.connect(func(_t): _log({"ev": "enemy_destroyed", "enemy": i, "remaining_label": main.enemies_label.text}))
		astar = AStarGrid2D.new()
		astar.region = Rect2i(0, 0, 80, 45)
		astar.cell_size = Vector2(16, 16)
		astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		astar.update()
		aim_world = main.player.global_position + Vector2.RIGHT.rotated(-0.6) * 220.0
		_go("drive")


# ---------------------------------------------------------------- menus

func _menu() -> void:
	var bl: Label = scene.best_label
	if phase_tick == 1:
		_log({"ev": "menu_shown", "best_label": bl.text, "focus": _focus_name()})
	if mode == "relaunch" or menu_visits >= 2:
		# The saved best is on the menu; then Down to Quit, Enter.
		if phase_tick == int(t_menu * HZ):
			var ok: bool = bl.text.begins_with("Best: ") and bl.text != "Best: none yet" and (expect_best == "" or bl.text == expect_best)
			_log({"ev": "assert_menu_best", "best_label": bl.text, "expect": expect_best, "ok": ok})
			if not ok:
				_fail("menu does not show the saved best")
				return
			_tap(KEY_DOWN)
		elif phase_tick == int(t_menu * HZ) + int(t_gap * HZ):
			if _focus_name() != "QuitButton":
				_fail("Down did not move focus to Quit")
				return
			_log({"ev": "DONE", "msg": "pressing Quit"})
			_tap(KEY_ENTER)
		return
	# First visit (round): "Best: none yet", Down, Up, Enter.
	if phase_tick == 2 and bl.text != "Best: none yet":
		_fail("menu at launch does not say none yet: " + bl.text)
		return
	if phase_tick == int(t_menu * HZ):
		_tap(KEY_DOWN)
	elif phase_tick == int(t_menu * HZ) + int(t_gap * HZ):
		_log({"ev": "focus", "focus": _focus_name()})
		if _focus_name() != "QuitButton":
			_fail("Down did not move focus to Quit")
			return
		_tap(KEY_UP)
	elif phase_tick == int(t_menu * HZ) + 2 * int(t_gap * HZ):
		_log({"ev": "focus", "focus": _focus_name()})
		if _focus_name() != "StartButton":
			_fail("Up did not move focus to Start")
			return
		_tap(KEY_ENTER)


# ---------------------------------------------------------------- observation (read only)

func _st(e) -> String:
	return STATES[e.state]


func _covers() -> Array:
	var out := []
	for c in main.actors.get_children():
		if c.has_method("take_hit"):
			out.append(c)
	return out


func _observe() -> void:
	var p = main.player
	for i in main.enemies.size():
		var e = main.enemies[i]
		if e.is_dead:
			continue
		var s := _st(e)
		if s != last_state.get(i, ""):
			_log({"ev": "state", "enemy": i, "state": s, "from": last_state.get(i, ""),
				"dist": e.global_position.distance_to(p.global_position),
				"pos": [e.global_position.x, e.global_position.y], "hp": e.health})
			last_from[i] = last_state.get(i, "")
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
		if c.stage != last_stage.get(k, 0) or c.hits != last_stage.get(k + "h", 0):
			_log({"ev": "cover", "cover": [c.position.x, c.position.y], "stage": c.stage, "hits": c.hits})
			last_stage[k] = c.stage
			last_stage[k + "h"] = c.hits
	var flags := {"paused": get_tree().paused, "message": main.message.visible, "message_text": main.message.text,
		"pause_label": main.pause_label.visible, "pause_menu": main.pause_menu.visible, "dead": p.is_dead,
		"victory": main.victory_panel.visible, "debug_view": main.get_node("World/AIDebug").visible,
		"enemies_label": main.enemies_label.text, "aim_by_keys": p.aim_by_keys}
	if flags != last_flags:
		var d := flags.duplicate()
		d["ev"] = "flags"
		d["focus"] = _focus_name()
		_log(d)
		last_flags = flags
	if tick % 30 == 0:
		_log({"ev": "pos", "p": [p.global_position.x, p.global_position.y], "hp": p.health, "aim": p.aim_angle,
			"round_s": main.round_elapsed_s})


func _on_enemy_fired(_t, i: int) -> void:
	var e = main.enemies[i]
	if e == star and _st(e) == "ATTACK":
		attack_shots += 1
	_log({"ev": "enemy_fired", "enemy": i, "state": _st(e), "dist": e.global_position.distance_to(main.player.global_position)})


func _on_player_destroyed(_t) -> void:
	deaths += 1
	death_tick = tick
	_log({"ev": "player_destroyed", "n": deaths, "message": main.message.text})


# ---------------------------------------------------------------- aiming, shooting, paths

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


func _ready_to_fire() -> bool:
	var p = main.player
	return not p.is_dead and p.reload_left <= 0.0 and p._weapon == 0 and not tap_release.has(KEY_SPACE)


func _fire() -> void:
	_tap(KEY_SPACE)


func _lead(e) -> Vector2:
	var ppos: Vector2 = main.player.global_position
	var pos: Vector2 = e.global_position
	for i in 4:
		pos = e.global_position + e.velocity * (ppos.distance_to(pos) / SHELL_SPEED)
	return pos


func _clear_line(from: Vector2, to: Vector2, target) -> bool:
	var side: Vector2 = (to - from).normalized().orthogonal() * 8.0
	for off in [Vector2.ZERO, side, -side]:
		var q := PhysicsRayQueryParameters2D.create(from + off, to + off, 1 | 2, [main.player.get_rid()])
		var hit: Dictionary = main.player.get_world_2d().direct_space_state.intersect_ray(q)
		if not (hit.is_empty() or hit.collider == target):
			return false
	return true


func _cell(v: Vector2) -> Vector2i:
	return Vector2i(clampi(int(v.x / 16.0), 0, 79), clampi(int(v.y / 16.0), 0, 44))


func _rebuild_grid(ignore = null) -> void:
	astar.fill_solid_region(astar.region, false)
	for x in 80:
		for y in 45:
			var c := Vector2(x * 16 + 8, y * 16 + 8)
			var solid := c.x < 52 or c.x > 1228 or c.y < 52 or c.y > 668
			if not solid:
				for w in _covers():
					if w.stage < 2 and absf(c.x - w.position.x) < 36.3 + 20.0 and absf(c.y - w.position.y) < 11.0 + 20.0:
						solid = true
						break
			if not solid:
				for e in main.enemies:
					if e != ignore and not e.is_dead and c.distance_to(e.global_position) < 38.0:
						solid = true
						break
			astar.set_point_solid(Vector2i(x, y), solid)


## Drive along a grid path toward `goal`; true when within `tol`.
func _drive_to(goal: Vector2, tol := 8.0, ignore = null) -> bool:
	var ppos: Vector2 = main.player.global_position
	if ppos.distance_to(goal) <= tol:
		_move("")
		return true
	path_age += 1
	if path_age > 12 or goal.distance_to(path_goal) > 12.0 or path.is_empty():
		_rebuild_grid(ignore)
		var a := _cell(ppos)
		var b := _cell(goal)
		astar.set_point_solid(a, false)
		astar.set_point_solid(b, false)
		path = astar.get_point_path(a, b)
		path_goal = goal
		path_age = 0
	while path.size() > 1 and ppos.distance_to(path[0] + Vector2(8, 8)) < 12.0:
		path.remove_at(0)
	var nxt: Vector2 = goal if path.size() <= 1 else path[0] + Vector2(8, 8)
	_move(_dir_name(nxt - ppos))
	return false


func _nearest_enemy():
	var best = null
	for e in main.enemies:
		if not e.is_dead and (best == null or e.global_position.distance_to(main.player.global_position) < best.global_position.distance_to(main.player.global_position)):
			best = e
	return best


var spot := Vector2.INF
var spot_age := 999


## Is `pt` seen by tank `o` (within 480 px, no wall between)? Walls only (mask 1).
func _seen_by(o, pt: Vector2) -> bool:
	if o.global_position.distance_to(pt) > 480.0:
		return false
	var q := PhysicsRayQueryParameters2D.create(o.global_position, pt, 1)
	return main.player.get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _free(pt: Vector2) -> bool:
	if pt.x < 60 or pt.x > 1220 or pt.y < 60 or pt.y > 660:
		return false
	var circle := CircleShape2D.new()
	circle.radius = 19.0
	var sq := PhysicsShapeQueryParameters2D.new()
	sq.shape = circle
	sq.transform = Transform2D(0.0, pt)
	sq.collision_mask = 1 | 2
	sq.exclude = [main.player.get_rid()]
	return main.player.get_world_2d().direct_space_state.intersect_shape(sq, 1).is_empty()


## A firing spot: a clear line to e at 140-330 px, out of sight of the other tanks where possible, near YunqiZ.
func _pick_spot(e) -> void:
	var ppos: Vector2 = main.player.global_position
	var best := INF
	spot = ppos
	var cands := [ppos]
	for r in [40.0, 80.0, 120.0, 170.0, 220.0, 280.0]:
		for k in 16:
			cands.append(ppos + Vector2.RIGHT.rotated(TAU * k / 16.0) * r)
	for c in cands:
		if c != ppos and not _free(c):
			continue
		var d: float = c.distance_to(e.global_position)
		var cost: float = ppos.distance_to(c)
		if d > 330.0 or d < 140.0 or not _clear_line(c, e.global_position, e):
			cost += 2000.0 + d
		for o in main.enemies:
			if o != e and not o.is_dead and _seen_by(o, c):
				cost += 450.0
		if cost < best:
			best = cost
			spot = c
	spot_age = 0


## Close in on e from a covered spot and fire when the line is clear. Returns the distance.
func _fight(e, may_fire := true) -> float:
	var p = main.player
	var pt := _lead(e)
	_aim_at(pt)
	var d: float = p.global_position.distance_to(e.global_position)
	var clear := _clear_line(p.muzzle_position(), pt, e) and _clear_line(p.global_position, e.global_position, e)
	spot_age += 1
	if spot_age > 20 or spot == Vector2.INF:
		_pick_spot(e)
	if p.global_position.distance_to(spot) > 10.0 and not (clear and d < 330.0 and p.global_position.distance_to(spot) < 30.0):
		_drive_to(spot, 8.0, e)
	else:
		_move("")
	if may_fire and clear and d < 360.0 and _aimed() < 0.035 and _ready_to_fire():
		_fire()
	return d


# ---------------------------------------------------------------- the round

func _game() -> void:
	var p = main.player
	if main.level_won:
		_victory()
		return
	# Any death: wait half a second (the message is on screen), Esc at once, stay paused, Resume, wait.
	if p.is_dead or phase.begins_with("dead_"):
		_dead()
		return
	match phase:
		"drive":
			_phase_drive()
		"wall":
			_phase_wall()
		"ai_calm", "ai_approach", "ai_wait_attack", "ai_hide", "ai_hidden":
			_phase_ai()
		"cover_hit", "cover_watch":
			_phase_cover()
		"fight1":
			# the first kill: the nearest tank (the enemy counter goes 3 -> 2); then F3 on for the AI scene
			if star == null or star.is_dead:
				if star != null and star.is_dead:
					if mark < 0:
						mark = phase_tick
					_move("")
					if phase_tick - mark >= HZ * 1.0:
						star = null
						_tap(KEY_F3)
						_go("ai_calm")
					return
				star = _nearest_enemy()
				_log({"ev": "fight1_target", "enemy": main.enemies.find(star)})
			_fight(star)
			if phase_tick > HZ * 40:
				_fail("first kill took too long")
		"kill1":
			if star.is_dead:
				_tap(KEY_F3)   # debug view off for the rest of the round
				_go("die" if deaths == 0 else "finish")
				return
			_fight(star)
		"die":
			_phase_die()
		"respawn_wait":
			_move("")
			aim_world = main.player.global_position + Vector2(220, -120)
			if phase_tick >= int(t_respawn * HZ):
				_go("finish")
		"finish":
			var e = _nearest_enemy()
			if e != null:
				_fight(e)


func _phase_drive() -> void:
	var p = main.player
	var t := phase_tick
	# 0-0.5 s idle; D 0.8 s; W 0.3 s; S 0.3 s; D 0.3 s; mouse sweep 1.2 s; E 0.6 s; Q 0.6 s; then the wall.
	if t < HZ * 0.5:
		_move("")
	elif t < HZ * 1.3:
		_move("right")
	elif t < HZ * 1.6:
		_move("up")
	elif t < HZ * 1.9:
		_move("down")
	elif t < HZ * 2.2:
		_move("right")
	elif t < HZ * 3.4:
		_move("")
		var a: float = -0.6 + 1.0 * sin((t - HZ * 2.2) / (HZ * 1.2) * PI)
		aim_world = p.global_position + TURRET_OFFSET + Vector2.RIGHT.rotated(a) * 220.0
	elif t < HZ * 4.0:
		if t == int(HZ * 3.4):
			_log({"ev": "qe_start", "key": "E", "aim": p.aim_angle})
		_hold(KEY_E)
	elif t < HZ * 4.6:
		if t == int(HZ * 4.0):
			_let_go(KEY_E)
			_log({"ev": "qe_mid", "aim": p.aim_angle, "aim_by_keys": p.aim_by_keys})
		_hold(KEY_Q)
	else:
		_let_go(KEY_Q)
		_log({"ev": "qe_end", "aim": p.aim_angle, "aim_by_keys": p.aim_by_keys})
		# the wall ahead on the bottom row, (620, 610); if it is gone, the nearest intact wall
		var bd := INF
		for c in _covers():
			var dd: float = c.position.distance_to(Vector2(620, 610))
			if c.stage == 0 and dd < bd:
				bd = dd
				wall = c
		_log({"ev": "wall_pick", "cover": [wall.position.x, wall.position.y], "dist": wall.position.distance_to(p.global_position)})
		_go("wall")


func _phase_wall() -> void:
	var p = main.player
	_move("")
	_aim_at(wall.position)
	if wall.stage >= 2:
		if mark < 0:
			mark = phase_tick
			_log({"ev": "wall_broken", "hits": wall.hits})
		if phase_tick - mark >= HZ * 0.6:
			_go("fight1")
		return
	if _aimed() < 0.03 and _ready_to_fire():
		wall_shots += 1
		_fire()
	if phase_tick > HZ * 12:
		_fail("wall never broke")


const APPROACH := [Vector2(450, 600), Vector2(700, 440)]
var route_i := 0
var rehides := 0


func _phase_ai() -> void:
	var p = main.player
	match phase:
		"ai_calm":
			# Hide from every engaged tank until all of them are back in PATROL for 1 s.
			var engaged := []
			for e in main.enemies:
				if not e.is_dead and e.state != 0:
					engaged.append(e)
			var n = _nearest_enemy()
			aim_world = n.global_position
			if engaged.is_empty():
				_move("")
				if mark < 0:
					mark = phase_tick
					_log({"ev": "all_patrol"})
				if phase_tick >= int(t_f3 * HZ) and phase_tick - mark >= HZ * 1.0:
					route_i = 0
					_go("ai_approach")
				return
			mark = -1
			if spot_age > 20 or spot == Vector2.INF:
				star = engaged[0]
				_pick_hide(false)
				star = null
				spot = hide_pt if hide_cover != null else main.player.global_position
				spot_age = 0
			spot_age += 1
			_drive_to(spot, 6.0)
			if phase_tick > HZ * 20:
				_fail("the tanks never all went back to PATROL")
		"ai_approach":
			var n = _nearest_enemy()
			aim_world = n.global_position
			# the scene needs PATROL -> CHASE: a tank that saw him already inside its attack range (PATROL -> ATTACK)
			# does not count; then hide again until every tank is back in PATROL, and approach again
			for i in main.enemies.size():
				var e = main.enemies[i]
				if not e.is_dead and e.state == 1 and last_from.get(i, "") == "PATROL" and star == null:
					star = e
				elif not e.is_dead and e.state == 2 and star == null:
					recalm += 1
					_log({"ev": "attack_first", "enemy": i, "n": recalm})
					if recalm > 3:
						_fail("tanks kept going straight to ATTACK")
						return
					spot = Vector2.INF
					_go("ai_calm")
					return
			if star != null:
				star_i = main.enemies.find(star)
				_move("")
				_log({"ev": "notice", "enemy": star_i, "dist": star.global_position.distance_to(p.global_position)})
				_go("ai_wait_attack")
				return
			# toward a point about 360 px from the nearest tank, so it notices him outside its 300 px attack range
			var goal: Vector2 = n.global_position + (p.global_position - n.global_position).normalized() * 360.0
			if _drive_to(goal, 10.0, n):
				_drive_to(n.global_position, 10.0, n)
			if phase_tick > HZ * 30:
				_fail("no tank noticed YunqiZ")
		"ai_wait_attack":
			aim_world = star.global_position
			_move("")
			if star.state == 2 and attack_shots >= 1:
				if mark < 0:
					mark = phase_tick
				if phase_tick - mark >= int(t_hold * HZ):
					_pick_hide(true)
					if hide_cover == null:
						_pick_hide(false)
					if hide_cover == null:
						_fail("no drivable hiding spot")
						return
					_go("ai_hide")
			elif phase_tick > HZ * 14:
				_fail("the tank never attacked and fired")
		"ai_hide":
			aim_world = star.global_position
			if _drive_to(hide_pt, 6.0, null):
				_go("ai_hidden")
			elif phase_tick > HZ * 9:
				_fail("never reached the hiding spot")
		"ai_hidden":
			_move("")
			aim_world = star.global_position
			# another tank (or the star) can see him here: hide again, away from every engaged tank
			var spotted := false
			for e in main.enemies:
				if not e.is_dead and e.fsm.sees and e.state == 2:
					spotted = true
			if spotted and rehides < 4:
				rehides += 1
				_pick_hide(false)
				if hide_cover != null:
					_log({"ev": "rehide", "n": rehides})
					_go("ai_hide")
					return
			if star.state == 0:
				if mark < 0:
					mark = phase_tick
					_log({"ev": "star_patrol", "enemy": star_i})
				if phase_tick - mark >= int(t_after * HZ):
					_go("cover_hit")
			elif phase_tick > HZ * 12:
				_fail("the tank never went back to PATROL")


## The hiding spot: next to a standing wall, hidden by a wall both from every engaged tank (CHASE / ATTACK, the
## star included) and from where YunqiZ stands now (the star's last-seen point), clear of tanks; nearest wins.
func _pick_hide(strict := true) -> void:
	var p = main.player
	var best := INF
	hide_cover = null
	var space = p.get_world_2d().direct_space_state
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	var eyes := [p.global_position] if strict else []
	for e in main.enemies:
		if not e.is_dead and (e == star or e.state == 1 or e.state == 2):
			eyes.append(e.global_position)
	for c in _covers():
		if c.stage >= 2:
			continue
		for k in 16:
			var a := TAU * k / 16.0
			var pt: Vector2 = c.global_position + Vector2(cos(a) * 60.0, sin(a) * 36.0)
			var hidden := true
			for eye in eyes:
				var rq := PhysicsRayQueryParameters2D.create(eye, pt, 1, [star.get_rid(), p.get_rid()])
				var hit: Dictionary = space.intersect_ray(rq)
				if hit.is_empty() or not hit.collider.has_method("take_hit"):
					hidden = false
					break
			if not hidden:
				continue
			var near := false
			for e in main.enemies:
				if not e.is_dead and e.global_position.distance_to(pt) < 150.0:
					near = true
			if near:
				continue
			var sq := PhysicsShapeQueryParameters2D.new()
			sq.shape = circle
			sq.transform = Transform2D(0.0, pt)
			sq.collision_mask = 1 | 2
			sq.exclude = [p.get_rid()]
			if not space.intersect_shape(sq, 1).is_empty():
				continue
			var cost: float = p.global_position.distance_to(pt)
			if cost < best and cost < (300.0 if strict else 260.0):
				best = cost
				hide_pt = pt
				hide_cover = c
	if hide_cover != null:
		_log({"ev": "hide_pick", "cover": [hide_cover.global_position.x, hide_cover.global_position.y], "pt": [hide_pt.x, hide_pt.y]})


func _phase_cover() -> void:
	match phase:
		"cover_hit":
			# Hit the tank that noticed YunqiZ twice (75 -> 25 health, below 40 %).
			if star.is_dead:
				_fail("star died before taking cover")
				return
			_fight(star, star.health > 25)
			if star.health <= 25:
				spot = Vector2.INF
				_go("cover_watch")
			elif phase_tick > HZ * 30:
				_fail("never hit the tank twice")
		"cover_watch":
			aim_world = star.global_position
			# the other tank attacking him here: drive to a spot it cannot see (the camera shows the whole arena)
			var threat = null
			for e in main.enemies:
				if e != star and not e.is_dead and e.state == 2 and e.fsm.sees:
					threat = e
			if threat != null and (spot_age > 20 or spot == Vector2.INF):
				var keep = star
				star = threat
				_pick_hide(false)
				star = keep
				spot = hide_pt if hide_cover != null else main.player.global_position
				spot_age = 0
				_log({"ev": "watch_dodge", "from": main.enemies.find(threat)})
			spot_age += 1
			if threat != null:
				_drive_to(spot, 6.0)
			else:
				_move("")
			var dcp: float = star.global_position.distance_to(star.fsm.cover_point) if star.fsm.has_cover else -1.0
			if phase_tick % 30 == 0:
				_log({"ev": "cover_track", "state": _st(star), "pos": [star.global_position.x, star.global_position.y],
					"cover_point": [star.fsm.cover_point.x, star.fsm.cover_point.y], "dist": dcp, "has_cover": star.fsm.has_cover})
			# arrived: within 16 px (ARRIVE_DIST), or within 40 px and no longer moving (it stops short of the point)
			var still: bool = star.velocity.length() < 1.0
			if star.state == 3 and star.fsm.has_cover and (dcp <= 16.0 or (dcp <= 40.0 and still and phase_tick > HZ * 2)):
				if cover_arrived < 0:
					cover_arrived = phase_tick
					_log({"ev": "cover_arrived", "enemy": star_i, "pos": [star.global_position.x, star.global_position.y],
						"cover_point": [star.fsm.cover_point.x, star.fsm.cover_point.y]})
				if phase_tick - cover_arrived >= HZ * 3:
					_go("kill1")
			elif phase_tick > HZ * 10:
				_fail("the damaged tank never reached a cover point")


func _phase_die() -> void:
	# Drive into the open toward the nearest tank and stop there without firing, until YunqiZ is destroyed.
	var e = _nearest_enemy()
	if e == null:
		_go("finish")
		return
	aim_world = e.global_position
	var d: float = main.player.global_position.distance_to(e.global_position)
	if d > 230.0 or not e.fsm.sees:
		_drive_to(e.global_position, 8.0, e)
	else:
		_move("")
	if phase_tick > HZ * 40:
		_fail("YunqiZ was never destroyed")


func _dead() -> void:
	var p = main.player
	_move("")
	if pause_done:
		# later deaths: just wait for the respawn
		if not p.is_dead:
			_go("finish")
		return
	if not phase.begins_with("dead_"):
		dead_phase_return = phase
		_go("dead_wait")
	match phase:
		"dead_wait":
			if phase_tick >= int(0.5 * HZ):
				_log({"ev": "before_pause", "message": main.message.visible, "message_text": main.message.text})
				_tap(KEY_ESCAPE)
				pause_tick = tick
				_go("dead_paused")
		"dead_paused":
			if phase_tick >= 6:
				if not get_tree().paused:
					_fail("Esc did not pause")
					return
				if not p.is_dead:
					_fail("respawned while paused")
					return
				if main.message.visible:
					_fail("respawn message visible while paused")
					return
			if phase_tick == int(t_pause * HZ):
				_log({"ev": "resume_press", "focus": _focus_name()})
				if _focus_name() != "ResumeButton":
					_fail("Resume does not have focus")
					return
				_tap(KEY_ENTER)
				resume_tick = tick
				_go("dead_resumed")
		"dead_resumed":
			if not p.is_dead:
				_log({"ev": "respawned", "after_resume_s": float(tick - resume_tick) / HZ,
					"after_death_s": float(tick - death_tick) / HZ, "paused_s": float(resume_tick - pause_tick) / HZ})
				pause_done = true
				var back := dead_phase_return
				if back in ["drive", "wall", "fight1", "ai_calm", "ai_approach", "ai_wait_attack", "ai_hide", "ai_hidden", "cover_hit", "cover_watch"]:
					_fail("YunqiZ died during the AI scene (" + back + ")")
					return
				_go("respawn_wait" if back in ["die", "finish"] else back)
			elif phase_tick > HZ * 4:
				_fail("no respawn after Resume")


func _victory() -> void:
	_move("")
	if not phase.begins_with("won"):
		_log({"ev": "victory", "round_time_s": main.round_time_s, "new_best": main.new_best,
			"stats": main.victory_stats.text, "deaths": deaths})
		expect_best = "Best: %.2f s" % main.round_time_s
		_go("won")
	if phase_tick == 12:
		_log({"ev": "victory_focus", "focus": _focus_name(), "panel": main.victory_panel.visible})
		if _focus_name() != "PlayAgainButton" or not main.new_best or not main.victory_stats.text.contains("NEW BEST!"):
			_fail("VICTORY: no focus on Play again or no NEW BEST")
			return
		if not pause_done:
			_fail("the round ended before the pause scene")
			return
	elif phase_tick == int(t_victory * HZ):
		_tap(KEY_DOWN)
	elif phase_tick == int(t_victory * HZ) + int(t_gap * HZ):
		if _focus_name() != "VictoryMainMenuButton":
			_fail("Down did not reach Main menu")
			return
		_tap(KEY_ENTER)
