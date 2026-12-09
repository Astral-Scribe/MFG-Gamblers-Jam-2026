extends CharacterBody2D
@export var ball_speed: float = 400.0
@export var max_bounce_angle: float = 60.0 #degrees
@export var speed_variance: Vector2 = Vector2(0.95, 1.1) #min/max speed mult
@export var min_speed: float = 300.0
@export var max_speed: float = 800.0

var start_postion: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_postion = position
	velocity = Vector2.ZERO

func reset() -> void: 
	position = start_postion
	velocity = Vector2.ZERO

func serve(direction: float) -> void:
	var angle := deg_to_rad(randf_range(-25.0, 25.0))
	velocity = Vector2(direction, 0).rotated(angle) * ball_speed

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
	
	var new_speed := clampf(velocity.length() * randf_range(speed_variance.x, speed_variance.y), min_speed, max_speed)
	velocity = direction * new_speed
