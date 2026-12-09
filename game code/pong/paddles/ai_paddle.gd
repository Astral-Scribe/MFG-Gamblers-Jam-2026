extends CharacterBody2D

var difficulty: float = 5.0
@export var ball: CharacterBody2D

@export var min_speed: float = 150.0
@export var max_speed: float = 800.0
@export var min_accel: float = 3200.0
@export var max_accel: float = 7000.0
@export var follow_stiffness: float = 10.0
@export var max_aim_error: float = 80.0
@export var slowest_reaction: float = 0.5
@export var extra_hard_speed_mult: float = 2.5

const extra_hard_level: float = 11.0

var target_y: float
var aim_error: float = 0.0
var reaction_timer: float = 0.0	

var start_postion: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_postion = position
	velocity = Vector2.ZERO
	target_y = global_position.y

func reset() -> void: 
	position = start_postion
	velocity = Vector2.ZERO

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var extra_hard:= difficulty >= extra_hard_level
	var t := clampf((difficulty - 1.0) / 9.0, 0.0, 1.0)
	
	reaction_timer -= delta
	if reaction_timer <= 0.0:
		reaction_timer = lerpf(slowest_reaction, 0.0, t)
		target_y = ball.global_position.y
		if not extra_hard:
			aim_error = randf_range(-1.0, 1.0) * max_aim_error * (1.0-t)
		elif extra_hard:
			aim_error = 0
	
	var speed := lerpf(min_speed, max_speed, t)
	var accel := lerpf(min_accel, max_accel, t)
	if extra_hard:
		speed *= extra_hard_speed_mult
		accel *= extra_hard_speed_mult
	
	var distance := (target_y + aim_error) - global_position.y
	var desired_speed := clampf(distance * follow_stiffness, -speed, speed)
	velocity.y = move_toward(velocity.y, desired_speed, accel * delta)
	move_and_slide()
