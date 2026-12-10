extends SceneTree
## Check E3: the cover point. Runs scenes/e3_cover_point.tscn through the real loop and reads only
## what the scene records: the enemy's `point` (picked on its decision tick), its position, and the
## walls' stage. Walls are broken with take_hit(), as a shell would.
## Layout: the wall nearest the tank is already broken (stage 2); the next nearest stands.
##   1. The point is on the far side of the nearest standing wall: (point - cover) . (player - cover) < 0.
##   2. It is COVER_OFFSET (44 px) from that wall, never from the broken one.
##   3. Within 6 s the tank stops within 16 px of the point, hidden: (tank - cover) . (player - cover) < 0.
##   4. When that wall breaks, the point moves behind the next standing wall within one decision tick.
## Run from the walker-TANK repository root:
##   GODOT_PROJECT=teach/starter bash scripts/run-test.sh check_e3_cover_point.gd 60

const SCENE := "res://scenes/e3_cover_point.tscn"
const COVER_OFFSET := 44.0
const OFFSET_TOL := 0.5          # px
const ARRIVE_DIST := 16.0
const HIDE_TICKS := 360          # 6 s
const REPICK_TICKS := 8          # one decision tick (6 physics ticks) + the deferred shape tick + 1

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


## The standing wall nearest `from` (the test's own reading of the walls, not the learner's code).
func _nearest_standing(walls: Array, from: Vector2):
	var best = null
	for w in walls:
		if w.stage < 2 and (best == null or from.distance_to(w.global_position) < from.distance_to(best.global_position)):
			best = w
	return best


## Checks a recorded point against the wall it should hide behind. If the point sits COVER_OFFSET px
## from a broken wall instead, both messages name that mistake.
func _point_checks(label: String, point: Vector2, cover, walls: Array, player_pos: Vector2) -> void:
	var cp: Vector2 = cover.global_position
	var broken_msg := ""
	for w in walls:
		if w.stage >= 2 and absf(point.distance_to(w.global_position) - COVER_OFFSET) <= OFFSET_TOL:
			broken_msg = "The cover point is behind a broken wall (stage 2) — skip covers with stage == 2 and take the nearest standing one."
	_check(label + ": the point is on the far side of the wall from YunqiZ", (point - cp).dot(player_pos - cp) < 0.0,
		broken_msg if broken_msg != "" else "The cover point is on the player's side of the wall — the offset vector is reversed; it should be cover - player, not player - cover.")
	var near_cover := absf(point.distance_to(cp) - COVER_OFFSET) <= OFFSET_TOL
	_check(label + ": the point is 44 px from the nearest standing wall", near_cover,
		broken_msg if broken_msg != "" else "The cover point is %.1f px from the nearest standing wall, expected %.0f px — step COVER_OFFSET px from the wall along the normalized (cover - player)." % [point.distance_to(cp), COVER_OFFSET])


func _run() -> void:
	print("E3 cover_point: nearest standing wall, far side from YunqiZ")
	var scene = load(SCENE).instantiate()
	root.add_child(scene)
	var enemy = scene.get_node("Enemy")
	var player = scene.get_node("YunqiZ")
	var walls := [scene.get_node("WallBroken"), scene.get_node("WallMiddle"), scene.get_node("WallFar")]
	var broken = walls[0]
	var start: Vector2 = enemy.global_position
	_check("setup: the wall nearest the tank is broken", broken.stage == 2 and _nearest_standing(walls, start) == walls[1],
		"setup: the scene layout changed — WallBroken must be stage 2 and nearest the tank")

	for i in HIDE_TICKS:
		await physics_frame
	var cover = _nearest_standing(walls, start)
	var ppos: Vector2 = player.global_position
	var point: Vector2 = enemy.point
	print("INFO  after 6 s: point %s, tank %s, cover %s" % [str(point), str(enemy.global_position), str(cover.global_position)])
	_point_checks("nearest standing wall", point, cover, walls, ppos)
	var tank_pos: Vector2 = enemy.global_position
	var cp: Vector2 = cover.global_position
	_check("within 6 s the tank stopped within 16 px of the point", tank_pos.distance_to(point) <= ARRIVE_DIST and enemy.move_dir == Vector2.ZERO,
		"The tank is %.1f px from the cover point and still moving=%s — it should drive there and stop within 16 px." % [tank_pos.distance_to(point), str(enemy.move_dir != Vector2.ZERO)])
	_check("the tank hides on the far side: (tank - cover) . (player - cover) < 0", (tank_pos - cp).dot(ppos - cp) < 0.0,
		"The tank stopped on the player's side of the wall — the offset vector is reversed; it should be cover - player, not player - cover.")

	# Break the wall it hides behind, as shells would (4 hits).
	for i in 4:
		cover.take_hit()
	for i in REPICK_TICKS:
		await physics_frame
	var next_cover = _nearest_standing(walls, tank_pos)
	_check("the wall it hid behind is broken (stage 2)", cover.stage == 2, "setup: 4 hits did not break the wall")
	_check("a standing wall is left", next_cover != null and next_cover != cover, "setup: no standing wall left")
	if next_cover != null:
		_point_checks("after the wall broke", enemy.point, next_cover, walls, player.global_position)

	scene.queue_free()
	await process_frame
	print("RESULT: %s (%d failure(s))" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)
