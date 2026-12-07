extends CharacterBody2D
@export var player_speed: float = 600.0

var last_direction_key_pressed: String = ""
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass 

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("up"):
		last_direction_key_pressed = "up"
	elif Input.is_action_just_pressed("down"):
		last_direction_key_pressed = "down"
	var direction: float = 0.0
	var up_held: bool = Input.is_action_pressed("up")
	var down_held: bool = Input.is_action_pressed("down")
	if up_held and down_held:
		direction = (-1.0 if last_direction_key_pressed == "up" else 1.0)
	elif up_held:
		direction = -1.0
	elif down_held:
		direction = 1.0
	if direction != 0.0:
			velocity.y = direction * player_speed
	else:
			velocity.y = move_toward(velocity.y, 0.0, player_speed)
	move_and_slide()
