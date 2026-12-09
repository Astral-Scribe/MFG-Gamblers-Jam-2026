extends CharacterBody2D
@export var start_speed_range: Vector2 = Vector2(400.0, 1000.0)
@export var speed_gain_range: Vector2 = Vector2(20.0, 80.0) 
@export var max_speed_range: Vector2 = Vector2(600.0, 1000.0)
@export var min_speed_range: Vector2 = Vector2(200.0, 450.0)
@export var max_bounce_angle: float = 60.0 #degrees
@export var variance_range: Vector2 = Vector2(0.01, 0.12) #min/max speed mult
@export var extra_hard_speed_mult: float = 2
@export var extra_hard_variance_mult: float = 3

const extra_hard_level: float = 11.0

var difficulty: float = 5.0
var start_postion: Vector2
var current_speed: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_postion = position
	velocity = Vector2.ZERO

func _level() -> float:
	return clampf((difficulty - 1.0) / 9.0, 0.0, 1.0)

func _is_extra_hard() -> bool:
	return difficulty >= extra_hard_level

func reset() -> void: 
	position = start_postion
	velocity = Vector2.ZERO

func serve(direction: float) -> void:
	current_speed = lerpf(start_speed_range.x, start_speed_range.y, _level())
	if _is_extra_hard():
		current_speed *= extra_hard_speed_mult
	var angle := deg_to_rad(randf_range(-25.0, 25.0))
	velocity = Vector2(direction, 0).rotated(angle) * current_speed

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var collision =  move_and_collide(velocity * delta)
	if not collision:
		return
	var collider = collision.get_collider() as Node2D
	if collider.is_in_group("paddle"):
		bounce_off_paddle(collider)
	else:
		velocity = velocity.bounce(collision.get_normal())

func bounce_off_paddle(paddle: Node2D) -> void:
	var shape_node := paddle.get_node("CollisionShape2D") as CollisionShape2D
	var half_height := (shape_node.shape as RectangleShape2D).size.y * 0.5 * shape_node.global_scale.y
	#-1 (top edge) to 1 (bottom edge)
	var offset := clampf((global_position.y - paddle.global_position.y) / half_height, -1.0, 1.0)
	var angle := deg_to_rad(offset * max_bounce_angle)
	
	var dir_x := -signf(velocity.x)
	var direction := Vector2(dir_x, 0).rotated(angle * dir_x)
	
	var t := _level()
	var gain := lerpf(speed_gain_range.x, speed_gain_range.y, t)
	var top_speed := lerpf(max_speed_range.x, max_speed_range.y, t)
	var floor_speed := lerpf(min_speed_range.x, min_speed_range.y, t)
	var variance := lerpf(variance_range.x, variance_range.y, t)
	if _is_extra_hard():
		gain *= extra_hard_speed_mult
		top_speed *= extra_hard_speed_mult
		floor_speed *= extra_hard_speed_mult
		variance *= extra_hard_variance_mult

	current_speed += gain
	current_speed *= 1.0 + clampf(randf_range(-variance, variance), -(variance / 2), variance)
	current_speed = clampf(current_speed, floor_speed, top_speed)
	velocity = direction * current_speed
