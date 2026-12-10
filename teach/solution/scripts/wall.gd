extends StaticBody2D
## Greybox brick wall with the game's rules (scripts/cover.gd in walker-TANK): collision layer 1,
## a 72.6 x 22 px box, and a `stage`: 0 intact -> 1 cracked after 2 hits -> 2 broken after 4 hits.
## A broken wall is rubble: its shape is disabled, so it blocks neither rays nor tanks, and it is
## no use as cover. Every wall joins the "covers" group, which is how an enemy finds them.

const HITS_TO_CRACK := 2
const HITS_TO_BREAK := 4
const SIZE := Vector2(72.6, 22.0)
const COLORS := [Color(0.7, 0.35, 0.25), Color(0.55, 0.3, 0.22), Color(0.35, 0.3, 0.28, 0.5)]

## Set a start stage in the scene (2 = already broken). After that only take_hit() changes it.
@export var stage := 0
var hits := 0
var shape: CollisionShape2D


func _ready() -> void:
	add_to_group("covers")
	collision_layer = 1
	collision_mask = 0
	shape = CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = SIZE
	shape.shape = box
	add_child(shape)
	hits = HITS_TO_BREAK if stage >= 2 else (HITS_TO_CRACK if stage == 1 else 0)
	shape.disabled = stage >= 2


## What a shell calls when it hits the wall.
func take_hit() -> void:
	if stage >= 2:
		return
	hits += 1
	var new_stage := 2 if hits >= HITS_TO_BREAK else (1 if hits >= HITS_TO_CRACK else 0)
	if new_stage != stage:
		stage = new_stage
		if stage == 2:
			# Deferred, as in the game: a ray on this same physics tick may still hit the wall.
			shape.set_deferred("disabled", true)
		queue_redraw()


func _draw() -> void:
	var size: Vector2 = SIZE if stage < 2 else Vector2(SIZE.x, SIZE.y * 0.4)
	draw_rect(Rect2(-size * 0.5, size), COLORS[stage])
