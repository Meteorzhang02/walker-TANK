extends SceneTree
## A10 run 3: respawn audit (prompts/a10/prompt-3-respawn-audit.txt, CHANGE-BRIEF.md section 6 prediction 1).
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh audit_respawn.gd 30|60|144 300
##
## MEASURES ONLY. It asserts nothing and always exits 0. One "TABLE" line per measurement.
##
## Fixtures: main.tscn opened as in the game (root.add_child, current_scene), main.ai_seed set before add_child
## (enemy i gets rng_seed = ai_seed + i, main.gd), one run per seed in SEEDS. YunqiZ and enemies are destroyed only
## through their public take_damage(100000), as a shell would; the tree is paused / resumed only by the injected
## "pause" action. Every direct write is labelled SETUP and printed. Reads: player.is_dead, positions, e.state,
## e.fsm.sees, main.level_won, main.message.visible, main.victory_panel.visible, signals (destroyed, damaged,
## fired, shells' body_entered). No private field is read.
##
## a) pause:      destroy YunqiZ, request pause on the next tick, hold 300 paused ticks; respawned while paused and
##                at which paused tick; then resume and measure the respawn in unpaused ticks.
## b) round end:  e0, e1 destroyed early; then YunqiZ and e2 on the same tick (two orders), and a third variant with
##                YunqiZ destroyed 30 ticks before e2; 300 ticks after: level_won, respawn after VICTORY, message.
## c) camping:    YunqiZ at FIX_C until some enemy is in ATTACK, destroy him; 600 ticks: state sequences, ticks from
##                respawn to the first ATTACK on him, shell contacts / damage in his first 60 ticks after respawn,
##                each enemy's minimum distance to the spawn point.
## d) overlap:    1800 ticks of play from the normal start (YunqiZ idle at the spawn): minimum distance between any
##                two enemies, ticks with two bodies overlapping (closer than 2 * RADIUS), and also closer than the
##                hull sprite width (what a human sees as overlap). Also YunqiZ's deaths in that normal play, and
##                for each respawn the ticks to the next ATTACK on him and to his next death (spawn camping in play).

const FSM := preload("res://scripts/ai/enemy_fsm.gd")
const MainScript := preload("res://scripts/main.gd")
const ShellScript := preload("res://scripts/shell.gd")
const TankScript := preload("res://scripts/tank.gd")
const MAIN := "res://scenes/main.tscn"
const SEEDS := [3101, 3202, 3303, 3404, 3505]
const FIX_C := Vector2(870, 140)     # 250 px from e0's spawn, 210 px from e2's (as tests/test_pause.gd FIX1)
const PAUSE_TICKS := 300
const AFTER_TICKS := 300
const CAMP_TICKS := 600
const OVERLAP_TICKS := 1800

var rate := 60
var fps_label := "?"
# Signal counters live in members: lambdas capture locals by value.
var _ev := {}


func _initialize() -> void:
	_run.call_deferred()


func _info(text: String) -> void:
	print("INFO  " + text)


func _table(text: String) -> void:
	print("TABLE " + text)


func _sname(s: int) -> String:
	return FSM.State.keys()[s]


func _inject(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)


func _new_main(seed_v: int, player_pos = null) -> Node:
	var main = load(MAIN).instantiate()
	main.ai_seed = seed_v                    # SETUP: seeded before main enters the tree (brief §4.3)
	root.add_child(main)
	current_scene = main
	if player_pos != null:
		main.player.global_position = player_pos   # SETUP: YunqiZ placed before the first tick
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


## Waits (up to 60 ticks) until the tank's invulnerability is over, then take_damage(100000). Returns the ticks waited.
func _kill(t) -> int:
	var w := 0
	while t.invuln_left > 0.0 and w < 60:
		await physics_frame
		w += 1
	t.take_damage(100000)                     # SETUP: destroyed as a shell would (public take_damage)
	return w


## Injects "pause" and waits until the tree's paused flag equals `want`. Returns the physics ticks it took.
func _toggle_pause(want: bool) -> int:
	_inject("pause", true)
	var k := 0
	while paused != want and k < 20:
		await physics_frame
		k += 1
	_inject("pause", false)
	return k


func _watch_shells(main: Node) -> void:
	_ev = {"contacts": [], "damaged": [], "fired": [], "destroyed": [], "tick": 0}
	main.fx_layer.child_entered_tree.connect(func(n):
		if n.get_script() == ShellScript:
			n.body_entered.connect(func(body):
				if body == main.player and n.shooter != null and n.shooter != main.player:
					_ev["contacts"].append(_ev["tick"])))
	main.player.damaged.connect(func(_t, _a): _ev["damaged"].append(_ev["tick"]))
	main.player.destroyed.connect(func(_t): _ev["destroyed"].append(_ev["tick"]))
	for i in main.enemies.size():
		main.enemies[i].fired.connect(func(_t): _ev["fired"].append([_ev["tick"], i]))


# ------------------------------------------------------------------ a) pause

func _audit_pause(seed_v: int) -> void:
	var main = _new_main(seed_v)
	for i in 30:
		await physics_frame
	if main.player.is_dead:
		_table("a seed=%d fps=%s SKIPPED: YunqiZ already dead at tick 30" % [seed_v, fps_label])
		await _close_current()
		return
	await _kill(main.player)
	var dead_at_kill: bool = main.player.is_dead
	_info("a seed=%d: SETUP YunqiZ destroyed by take_damage(100000) (is_dead %s); pause requested on the next tick" % [seed_v, str(dead_at_kill)])
	# Unpaused game ticks since the kill: a tick counts if the tree was unpaused while it ran. The paused flag seen
	# right after physics_frame is the flag for that whole tick (input is flushed before the physics step).
	var prev_paused := false
	var u := 0
	var respawn_u := -1                      # unpaused ticks since the kill when he respawned
	var respawn_paused_tick := -1            # paused tick index (1-based) on which he was seen respawned
	_inject("pause", true)
	var wait := 0
	while not paused and wait < 20:
		await physics_frame
		wait += 1
		if not prev_paused:
			u += 1
		prev_paused = paused
		if respawn_u < 0 and not main.player.is_dead:
			respawn_u = u
	_inject("pause", false)
	var u_before_pause := u
	var msg_at_pause: bool = main.message.visible
	for k in PAUSE_TICKS:
		await physics_frame
		if not prev_paused:
			u += 1
		prev_paused = paused
		if not main.player.is_dead and respawn_u < 0:
			respawn_u = u
			respawn_paused_tick = k + 1
	var still_paused: bool = paused
	var msg_end_pause: bool = main.message.visible
	var dead_end_pause: bool = main.player.is_dead
	await _toggle_pause(false)
	# The flag was last seen false inside _toggle_pause: that tick runs unpaused. (Added after the "before" runs;
	# they never reached this branch, because YunqiZ had already respawned during the pause.)
	prev_paused = paused
	for k in AFTER_TICKS:
		await physics_frame
		if not prev_paused:
			u += 1
		prev_paused = paused
		if not main.player.is_dead and respawn_u < 0:
			respawn_u = u
			break
	_table("a seed=%d fps=%s ticks_to_pause=%d tree_paused_whole_hold=%s respawned_while_paused=%s paused_tick=%s msg_visible_at_pause=%s msg_visible_end_of_pause=%s respawn_after_unpaused_ticks=%s (%.3f s game time)" % [
		seed_v, fps_label, wait, str(still_paused), "YES" if not dead_end_pause else "no",
		str(respawn_paused_tick) if respawn_paused_tick > 0 else "-", str(msg_at_pause), str(msg_end_pause),
		str(respawn_u) if respawn_u >= 0 else "never", respawn_u / float(rate) if respawn_u >= 0 else -1.0])
	_info("a seed=%d: unpaused ticks between the kill and the pause: %d" % [seed_v, u_before_pause])
	await _close_current()


# ------------------------------------------------------------------ b) round end

func _audit_round_end(seed_v: int, variant: String) -> void:
	var main = _new_main(seed_v)
	for i in 10:
		await physics_frame
	await _kill(main.enemies[0])
	await _kill(main.enemies[1])
	for i in 30:
		await physics_frame
	var e2 = main.enemies[2]
	if main.player.is_dead or e2.is_dead:
		_table("b seed=%d fps=%s variant=%s SKIPPED: YunqiZ dead %s, e2 dead %s before the fixture" % [seed_v, fps_label, variant, str(main.player.is_dead), str(e2.is_dead)])
		await _close_current()
		return
	while main.player.invuln_left > 0.0 or e2.invuln_left > 0.0:
		await physics_frame
	match variant:
		"player_first":
			main.player.take_damage(100000)  # SETUP: same tick, YunqiZ first
			e2.take_damage(100000)           # SETUP: then the last enemy
		"enemy_first":
			e2.take_damage(100000)           # SETUP: same tick, the last enemy first
			main.player.take_damage(100000)  # SETUP: then YunqiZ
		"player_30_before":
			main.player.take_damage(100000)  # SETUP: YunqiZ 30 ticks before the last enemy
			for i in 30:
				await physics_frame
			e2.take_damage(100000)           # SETUP: the last enemy
	var won_now: bool = main.level_won
	var respawn_tick := -1
	var msg_ticks := 0
	var both_ticks := 0
	for k in AFTER_TICKS:
		await physics_frame
		if respawn_tick < 0 and not main.player.is_dead:
			respawn_tick = k + 1
		if main.message.visible:
			msg_ticks += 1
			if main.victory_panel.visible:
				both_ticks += 1
	_table("b seed=%d fps=%s variant=%s level_won=%s respawned_after_victory=%s msg_visible_ticks=%d/%d msg_over_victory_ticks=%d msg_visible_at_end=%s victory_visible=%s" % [
		seed_v, fps_label, variant, str(won_now and main.level_won),
		("YES tick %d" % respawn_tick) if respawn_tick > 0 else "no", msg_ticks, AFTER_TICKS, both_ticks,
		str(main.message.visible), str(main.victory_panel.visible)])
	await _close_current()


# ------------------------------------------------------------------ c) spawn camping

func _audit_camping(seed_v: int) -> void:
	var main = _new_main(seed_v, FIX_C)
	_info("c seed=%d: SETUP YunqiZ at %s" % [seed_v, str(FIX_C)])
	_watch_shells(main)
	var attacker := -1
	var k := 0
	while attacker < 0 and k < 600:
		await physics_frame
		k += 1
		_ev["tick"] = -1
		for i in main.enemies.size():
			if main.enemies[i].state == FSM.State.ATTACK and main.enemies[i].fsm.sees:
				attacker = i
				break
	if attacker < 0 or main.player.is_dead:
		_table("c seed=%d fps=%s SKIPPED: attacker %d, YunqiZ dead %s after %d ticks" % [seed_v, fps_label, attacker, str(main.player.is_dead), k])
		await _close_current()
		return
	await _kill(main.player)
	var death_pos: Vector2 = main.player.global_position
	var n: int = main.enemies.size()
	var seqs := []
	var last := []
	var min_d := []
	var pos_at_death := []
	var moved_while_dead := []
	for e in main.enemies:
		seqs.append(["0:" + _sname(e.state)])
		last.append(e.state)
		min_d.append(e.global_position.distance_to(MainScript.SPAWN))
		pos_at_death.append(e.global_position)
		moved_while_dead.append(0.0)
	var respawn_tick := -1
	var first_attack := -1
	var first_attack_by := -1
	var deaths_after := 0
	for t in range(1, CAMP_TICKS + 1):
		_ev["tick"] = t
		await physics_frame
		var alive: bool = not main.player.is_dead
		if respawn_tick < 0 and alive:
			respawn_tick = t
		for i in n:
			var e = main.enemies[i]
			if e.state != last[i]:
				seqs[i].append("%d:%s" % [t, _sname(e.state)])
				last[i] = e.state
			min_d[i] = minf(min_d[i], e.global_position.distance_to(MainScript.SPAWN))
			if respawn_tick < 0:
				moved_while_dead[i] = maxf(moved_while_dead[i], e.global_position.distance_to(pos_at_death[i]))
			if respawn_tick > 0 and first_attack < 0 and alive and e.state == FSM.State.ATTACK and e.fsm.sees \
					and e.global_position.distance_to(main.player.global_position) <= FSM.ATTACK_RANGE_EXIT:
				first_attack = t
				first_attack_by = i
	for d in _ev["destroyed"]:
		if d > respawn_tick and respawn_tick > 0:
			deaths_after += 1
	var contacts60 := 0
	var damage60 := 0
	var fired60 := 0
	if respawn_tick > 0:
		for c in _ev["contacts"]:
			if c >= respawn_tick and c < respawn_tick + rate:
				contacts60 += 1
		for c in _ev["damaged"]:
			if c >= respawn_tick and c < respawn_tick + rate:
				damage60 += 1
		for f in _ev["fired"]:
			if f[0] >= respawn_tick and f[0] < respawn_tick + rate:
				fired60 += 1
	_table("c seed=%d fps=%s attacker_at_death=e%d death_pos=%s respawn_tick=%s ticks_respawn_to_first_attack=%s (by e%d) shell_contacts_first60=%d damage_events_first60=%d enemy_shots_first60=%d yunqiz_deaths_after_respawn=%d" % [
		seed_v, fps_label, attacker, str(death_pos.round()), str(respawn_tick),
		str(first_attack - respawn_tick) if first_attack > 0 else "none", first_attack_by,
		contacts60, damage60, fired60, deaths_after])
	for i in n:
		_table("c seed=%d fps=%s e%d min_dist_to_spawn=%.1f moved_while_yunqiz_dead=%.2f px states=%s" % [
			seed_v, fps_label, i, min_d[i], moved_while_dead[i], " ".join(PackedStringArray(seqs[i]))])
	await _close_current()


# ------------------------------------------------------------------ d) overlap

func _audit_overlap(seed_v: int) -> void:
	var main = _new_main(seed_v)
	_watch_shells(main)
	var body_w: float = 2.0 * TankScript.RADIUS
	var hull: Sprite2D = main.enemies[0].hull
	var sprite_w: float = hull.texture.get_width() * absf(hull.scale.x)
	var n: int = main.enemies.size()
	var min_d := INF
	var min_at := ""
	var body_ticks := 0
	var sprite_ticks := 0
	var longest_body := 0
	var run := 0
	var pair_body := {}
	# YunqiZ (idle at the spawn, no input) in normal play: each respawn tick and the ticks from it to the next
	# ATTACK on him (state ATTACK, sees, within ATTACK_RANGE_EXIT) and to his next death.
	var was_dead := false
	var respawns := []                       # [respawn tick, first attack tick or -1]
	for t in range(1, OVERLAP_TICKS + 1):
		_ev["tick"] = t
		await physics_frame
		var dead_now: bool = main.player.is_dead
		if was_dead and not dead_now:
			respawns.append([t, -1])
		was_dead = dead_now
		if not dead_now and not respawns.is_empty() and respawns[-1][1] < 0:
			for e in main.enemies:
				if e.state == FSM.State.ATTACK and e.fsm.sees and e.global_position.distance_to(main.player.global_position) <= FSM.ATTACK_RANGE_EXIT:
					respawns[-1][1] = t
					break
		var any_body := false
		var any_sprite := false
		for i in n:
			for j in range(i + 1, n):
				var d: float = main.enemies[i].global_position.distance_to(main.enemies[j].global_position)
				if d < min_d:
					min_d = d
					min_at = "tick %d e%d-e%d at %s / %s (%s / %s)" % [t, i, j, str(main.enemies[i].global_position.round()),
						str(main.enemies[j].global_position.round()), _sname(main.enemies[i].state), _sname(main.enemies[j].state)]
				if d < body_w:
					any_body = true
					var key := "e%d-e%d" % [i, j]
					pair_body[key] = pair_body.get(key, 0) + 1
				if d < sprite_w:
					any_sprite = true
		if any_body:
			body_ticks += 1
			run += 1
			longest_body = maxi(longest_body, run)
		else:
			run = 0
		if any_sprite:
			sprite_ticks += 1
	_table("d seed=%d fps=%s ticks=%d min_enemy_dist=%.2f body_width=%.1f body_overlap_ticks=%d longest_run=%d pairs=%s sprite_width=%.1f sprite_overlap_ticks=%d yunqiz_deaths=%d" % [
		seed_v, fps_label, OVERLAP_TICKS, min_d, body_w, body_ticks, longest_body, str(pair_body), sprite_w, sprite_ticks,
		_ev["destroyed"].size()])
	_info("d seed=%d: closest pair at %s" % [seed_v, min_at])
	var rs := []
	for r in respawns:
		var next_death := -1
		for d in _ev["destroyed"]:
			if d > r[0]:
				next_death = d
				break
		rs.append("respawn@%d attack+%s death+%s" % [r[0], str(r[1] - r[0]) if r[1] > 0 else "none",
			str(next_death - r[0]) if next_death > 0 else "none"])
	_table("d seed=%d fps=%s yunqiz_death_ticks=%s respawns=[%s]" % [seed_v, fps_label, str(_ev["destroyed"]), ", ".join(PackedStringArray(rs))])
	await _close_current()


func _run() -> void:
	rate = Engine.physics_ticks_per_second
	# --fixed-fps is consumed by the engine (not in OS.get_cmdline_args), so it is measured: rendered frames per
	# 60 physics ticks over 288 frames.
	_ev = {"phys": 0}
	var cb := func(): _ev["phys"] += 1
	physics_frame.connect(cb)
	for i in 288:
		await process_frame
	physics_frame.disconnect(cb)
	fps_label = str(roundi(288.0 * rate / maxf(1.0, float(_ev["phys"]))))
	_info("AUDIT (measures only, exits 0). physics ticks per second = %d, --fixed-fps %s, seeds %s" % [rate, fps_label, str(SEEDS)])
	_info("respawn invulnerability after reset_full() = 1.0 s (tank.gd); a shell contact then does no damage")
	for s in SEEDS:
		await _audit_pause(s)
	for s in SEEDS:
		for v in ["player_first", "enemy_first", "player_30_before"]:
			await _audit_round_end(s, v)
	for s in SEEDS:
		await _audit_camping(s)
	for s in SEEDS:
		await _audit_overlap(s)
	print("AUDIT DONE")
	quit(0)
