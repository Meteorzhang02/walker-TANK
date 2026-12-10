extends SceneTree
## Check E1: line of sight. Runs scenes/e1_can_see.tscn through the real loop and reads only what
## the scene records: the enemy's `sees`, set on its own decision tick (every 0.1 s).
## Three cases, each a fresh scene with YunqiZ placed before the first physics tick:
##   open ground at 200 px -> sees; behind an intact wall at 200 px -> does not; open at 500 px -> does not.
## Run from the walker-TANK repository root:
##   GODOT_PROJECT=teach/starter bash scripts/run-test.sh check_e1_can_see.gd 60

const SCENE := "res://scenes/e1_can_see.tscn"
const RUN_TICKS := 15            # 0.25 s: at least two decision ticks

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


## Instances the scene with YunqiZ at `offset` from the enemy, runs it, returns [sees, decisions, wall stage].
func _run_case(offset: Vector2) -> Array:
	var scene = load(SCENE).instantiate()
	var enemy = scene.get_node("Enemy")
	var player = scene.get_node("YunqiZ")
	player.position = enemy.position + offset      # setup, before the scene enters the tree
	root.add_child(scene)
	for i in RUN_TICKS:
		await physics_frame
	var result := [enemy.sees, enemy.decisions, scene.get_node("Wall").stage]
	scene.queue_free()
	await process_frame
	return result


func _run() -> void:
	print("E1 can_see: open 200 px, behind a wall 200 px, open 500 px")

	var open_near: Array = await _run_case(Vector2(200, 0))
	_check("scene ran its decision tick (open, 200 px)", open_near[1] > 0,
		"the enemy made no decision in %d physics ticks — the scene is not running its clock" % RUN_TICKS)
	_check("open ground at 200 px: the tank sees YunqiZ", open_near[0] == true,
		"can_see returned false at 200 px in the open — the ray is most likely hitting the tank itself; check whether the exclude list contains get_rid().")

	var walled: Array = await _run_case(Vector2(0, 200))
	_check("the wall between them is intact (stage 0)", walled[2] == 0, "setup: the wall is not at stage 0")
	_check("intact wall between them at 200 px: the tank does not see YunqiZ", walled[0] == false,
		"can_see returned true with an intact wall in the way — return true only when the first thing the ray hits is YunqiZ, and keep walls (layer 1) in the mask.")

	var open_far: Array = await _run_case(Vector2(500, 0))
	_check("open ground at 500 px: the tank does not see YunqiZ", open_far[0] == false,
		"can_see returned true at 500 px — check the distance against SIGHT_RANGE (420 px) before casting the ray.")

	print("RESULT: %s (%d failure(s))" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)
