extends CharacterBody2D
@export var ball_speed: float = 10.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	velocity = Vector2 (-ball_speed, 0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var collision =  move_and_collide(velocity)
	if collision:
		var normal = collision.get_normal()
		velocity = velocity.bounce(normal)
