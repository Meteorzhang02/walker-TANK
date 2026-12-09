extends SceneTree
## A9 rule R3 (CHANGE-BRIEF.md §4.4, R1 item 5 as corrected by R2 item 1): within 300 px with line of
## sight the tank is in ATTACK and stops (move_dir == 0), and every shell it fires leaves while it can
## see YunqiZ. Shells are counted from the tank's fired signal; line of sight is the test's own ray,
## recorded every tick, and read on the press tick = fired tick - _ticks_for_frame(1).
## Run: bash scripts/run-test.sh test_ai_r3_attack.gd 30|60|144
##
## How it drives the game (CLAUDE.md "AI tests"): one scenes/main.tscn, ai_seed set before it enters the
## tree, YunqiZ and e0 placed before the first tick; afterwards YunqiZ moves only by
## Input.parse_input_event. Every direct write is labelled "SETUP:". The test reads e0.state, move_dir,
## reload_left, aim_angle, positions and the A7 weapon state (press tick = _weapon FIRING with
## _fire_ticks == 0, as test_ai_pin.gd); it never calls an AI function.
##
## Phase A: YunqiZ parked in the open, 178 px from e0, until e0 has fired twice (at most 8 s).
## Phase B: YunqiZ drives down, then left behind the cover at (560, 370), and parks there; 5 s.
## So the run has a segment where e0 is engaged (CHASE or ATTACK) and the wall blocks the ray.
##
## Assertions: at least 2 presses and 2 fired (so the invariants are not vacuous); every fired has a
## press FIRE_DELAY ticks earlier; on every press tick the test ray reached YunqiZ and e0 was not in
## PATROL; every ATTACK tick has move_dir == 0; in phase A, ATTACK from the first decision tick on;
## the blocked-and-engaged segment exists (>= 1 s) and has no press.

const FSM := preload("res://scripts/ai/enemy_fsm.gd")
const TankScript := preload("res://scripts/tank.gd")

const SEED := 9103
const E0_POS := Vector2(560, 190)
const P_POS := Vector2(700, 300)      # 178 px from E0_POS; ray clear of every cover box
const HIDE_Y := 470.0                 # phase B: drive down to this y ...
const HIDE_X := 560.0                 # ... then left to this x, straight below the cover at (560, 370)

var passed := 0
var failed := 0
var rate := 60
var dperiod := 6
var fire_delay := 2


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


func _ticks(seconds: float) -> int:
	return roundi(seconds * rate)


func _sname(s: int) -> String:
	return FSM.State.keys()[s]


func _inject(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0
	Input.parse_input_event(ev)


func _release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "fire"]:
		_inject(a, false)


func _ray_first(e: Node, target: Node) -> Object:
	var q := PhysicsRayQueryParameters2D.create(e.global_position, target.global_position, 1 | 2, [e.get_rid()])
	var hit: Dictionary = e.get_world_2d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else hit.collider


func _sample(main: Node, e: Node, phase: String) -> Dictionary:
	var p = main.player
	var to_t: Vector2 = p.global_position - e.global_position
	var first = _ray_first(e, p)
	return {
		"k": roundi(e._t * rate),
		"phase": phase,
		"state": e.state,
		"pos": e.global_position,
		"move": e.move_dir,
		"ppos": p.global_position,
		"pdead": p.is_dead,
		"dist": to_t.length(),
		"sees": first == p,
		"cover_first": first != null and first.is_in_group("covers"),
		"press": e._weapon == e.Weapon.FIRING and e._fire_ticks == 0,
		"reload": e.reload_left,
		"off": absf(wrapf(e.aim_angle - to_t.angle(), -PI, PI)),
	}


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	dperiod = roundi(FSM.DECISION_TICK * rate)
	fire_delay = roundi(TankScript.SHOOT_ACTIVE_FRAME * rate / TankScript.SHOOT_FPS)  # = tank.gd _ticks_for_frame(1)
	_info("physics ticks per second = %d, max_fps = %d, decision tick = %d ticks, fired comes %d ticks after the press" % [
		rate, Engine.max_fps, dperiod, fire_delay])

	var main = load("res://scenes/main.tscn").instantiate()
	main.ai_seed = SEED                         # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	var e0 = main.enemies[0]
	for i in range(1, main.enemies.size()):
		main.enemies[i].target = null           # SETUP: e1, e2 are bodies only; the guard holds them still (as test_ai_pin.gd)
	main.player.global_position = P_POS         # SETUP: YunqiZ placed before the first tick (brief §4.3)
	e0.global_position = E0_POS                 # SETUP: e0 placed before the first tick
	e0.arena = Rect2(E0_POS, Vector2.ZERO)      # SETUP (brief R2 item 3): PATROL holds e0 still before the first decision
	var fired := []
	e0.fired.connect(func(_tank): fired.append(roundi(e0._t * rate)))

	# ---- Phase A: parked in the open until 2 fired (8 s at most) ----
	var s := []
	for i in _ticks(8.0):
		await physics_frame
		s.append(_sample(main, e0, "A"))
		if fired.size() >= 2:
			break
	var a_end: int = s[-1].k
	_info("phase A: k = 0..%d, fired ticks so far %s" % [a_end, str(fired)])

	# ---- Phase B: drive down, then left behind the wall, park; 5 s ----
	_inject("move_down", true)
	var leg := 0                                # 0 = going down, 1 = going left, 2 = parked
	var inj_k: int = a_end
	var delay := -1
	for i in _ticks(5.0):
		await physics_frame
		var x := _sample(main, e0, "B")
		s.append(x)
		if delay < 0 and x.ppos != s[-2].ppos:
			delay = x.k - (inj_k + 1)
		if leg == 0 and x.ppos.y >= HIDE_Y:
			_inject("move_down", false)
			_inject("move_left", true)
			leg = 1
		elif leg == 1 and x.ppos.x <= HIDE_X:
			_inject("move_left", false)
			leg = 2
	_release_all()

	var seq_ok: bool = s[0].k == 0
	for i in range(1, s.size()):
		if s[i].k != s[i - 1].k + 1:
			seq_ok = false
	_check("R3 sampler: one sample per physics tick, k = 0..%d" % (s.size() - 1), seq_ok,
		"first k=%d last k=%d" % [s[0].k, s[-1].k])
	_info("phase B input delay = %d ticks; YunqiZ parked at %s (leg %d)" % [delay, str(s[-1].ppos), leg])
	var dead_k := []
	for x in s:
		if x.pdead:
			dead_k.append(x.k)
	_check("R3 precondition: YunqiZ alive on every tick", dead_k.is_empty(),
		"expected alive, dead at k=%s" % str(dead_k.slice(0, 3)))
	_check("R3 precondition: YunqiZ reached the hiding spot below the wall in phase B", leg == 2,
		"expected leg 2 (parked), got leg %d, YunqiZ at %s" % [leg, str(s[-1].ppos)])

	# Phase A: ATTACK and stopped from the first decision tick on.
	var a_bad := []
	for x in s:
		if x.phase == "A" and x.k >= dperiod and (x.state != FSM.State.ATTACK or x.move != Vector2.ZERO or not x.sees or x.dist > FSM.ATTACK_RANGE):
			a_bad.append("k=%d %s move=%s sees=%s dist=%.1f" % [x.k, _sname(x.state), str(x.move), str(x.sees), x.dist])
	_check("R3(a) phase A, k >= %d: in the open within %.0f px, state ATTACK and move_dir == 0 on every tick" % [dperiod, FSM.ATTACK_RANGE],
		a_bad.is_empty(), "expected ATTACK, stopped, seen, <= 300 px; got %s" % str(a_bad.slice(0, 5)))

	# Every ATTACK tick, both phases: stopped.
	var att_moving := []
	var att_ticks := 0
	for x in s:
		if x.state == FSM.State.ATTACK:
			att_ticks += 1
			if x.move != Vector2.ZERO:
				att_moving.append("k=%d move=%s" % [x.k, str(x.move)])
	_check("R3(b) every tick in ATTACK has move_dir == 0 (%d ATTACK ticks)" % att_ticks, att_ticks > 0 and att_moving.is_empty(),
		"expected ZERO, got %s" % str(att_moving.slice(0, 5)))

	# Presses and fired.
	var presses := []
	for x in s:
		if x.press:
			presses.append(x.k)
	_info("press ticks %s, fired ticks %s" % [str(presses), str(fired)])
	_check("R3(c) at least 2 presses (so the line-of-sight check is not vacuous)", presses.size() >= 2,
		"expected >= 2, got %d" % presses.size())
	_check("R3(d) at least 2 fired signals", fired.size() >= 2, "expected >= 2, got %d" % fired.size())
	var map_bad := []
	for f in fired:
		var p: int = f - fire_delay
		if p < 0 or p >= s.size() or not s[p].press:
			map_bad.append("fired k=%d, no press at k=%d" % [f, p])
	_check("R3(e) every fired signal comes %d ticks after a press" % fire_delay, map_bad.is_empty(),
		"expected a press at fired - %d, got %s" % [fire_delay, str(map_bad)])
	var los_bad := []
	for f in fired:
		var p: int = f - fire_delay
		if p >= 0 and p < s.size() and not s[p].sees:
			los_bad.append("fired k=%d: press k=%d sees=false" % [f, p])
	_check("R3(f) every fired shell: the test ray reached YunqiZ on its press tick", fired.size() > 0 and los_bad.is_empty(),
		"expected line of sight, got %s" % str(los_bad))
	var press_bad := []
	for x in s:
		if x.press and (not x.sees or x.state == FSM.State.PATROL):
			press_bad.append("k=%d sees=%s %s" % [x.k, str(x.sees), _sname(x.state)])
	_check("R3(g) every press tick: line of sight and state not PATROL", presses.size() > 0 and press_bad.is_empty(),
		"expected seen and engaged, got %s" % str(press_bad))

	# Phase B: the segment behind the wall exists and has no press.
	var blocked := 0
	var blocked_press := []
	var blocked_ready := 0
	for x in s:
		if x.phase == "B" and x.cover_first and not x.sees and (x.state == FSM.State.CHASE or x.state == FSM.State.ATTACK):
			blocked += 1
			if x.press:
				blocked_press.append(x.k)
			if x.reload <= 0.0 and x.dist < FSM.FIRE_RANGE and x.off < FSM.AIM_TOLERANCE:
				blocked_ready += 1
	_check("R3(h) phase B has >= %d ticks (1 s) engaged (CHASE/ATTACK) with a wall blocking the ray" % _ticks(1.0),
		blocked >= _ticks(1.0), "expected >= %d, got %d" % [_ticks(1.0), blocked])
	_check("R3(i) no press on any engaged tick behind the wall", blocked_press.is_empty(),
		"expected none, got k=%s" % str(blocked_press))
	_info("phase B engaged-and-blocked ticks where the other three fire conditions held (reloaded, < 700 px, aimed): %d" % blocked_ready)
	var states := []
	for x in s:
		if states.is_empty() or states[-1] != _sname(x.state):
			states.append(_sname(x.state))
	_info("state sequence: %s" % " > ".join(PackedStringArray(states)))

	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
