extends CharacterBody2D
## Greybox tank, shared by every teaching scene. It keeps the game's physics rules (scripts/tank.gd
## in walker-TANK): a circle body of radius 16.6 on collision layer 2, colliding with layers 1 | 2
## (walls and other tanks). Drawn in code: a disc for the hull, a line for the barrel.
##
## A subclass decides by overriding _think(delta), which runs on every physics tick and sets
## move_dir and aim_angle. This base script only moves the body and draws it.

const RADIUS := 16.6

@export var max_health := 100
@export var speed := 110.0
@export var color := Color(0.55, 0.55, 0.58)

var health := 100
var is_dead := false
var move_dir := Vector2.ZERO     # unit vector or zero, written by _think()
var aim_angle := 0.0             # turret angle in radians, written by _think()


func _ready() -> void:
	health = max_health
	collision_layer = 2
	collision_mask = 1 | 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	shape.shape = circle
	add_child(shape)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_think(delta)
	velocity = move_dir * speed
	move_and_slide()
	queue_redraw()


## Overridden by YunqiZ (input) and by each exercise's enemy (AI).
func _think(_delta: float) -> void:
	pass


## The game API a shell uses. Tests call it the same way.
func take_damage(amount: int) -> void:
	if is_dead:
		return
	health = maxi(0, health - amount)
	if health == 0:
		is_dead = true


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, color)
	draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(aim_angle) * 30.0, Color(0.1, 0.1, 0.1), 5.0)
