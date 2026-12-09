extends Node2D
@onready var player_score_zone: Area2D = $game_boundaries/player_score_zone
@onready var ai_score_zone: Area2D = $game_boundaries/ai_score_zone
@onready var ball: CharacterBody2D = $ball
@onready var player_label: Label = $scores/player_score_label
@onready var ai_label: Label = $scores/ai_score_label
@onready var ai_paddle: CharacterBody2D = $ai_paddle
@onready var player_paddle: CharacterBody2D = $player_paddle
@export_range(1.0, 11.0, 0.1) var difficulty: float = 5.0:
	set(value):
		difficulty = value
		if is_node_ready():
			apply_difficulty()

func apply_difficulty() -> void:
	ball.difficulty = difficulty
	ai_paddle.difficulty = difficulty

class Score:
	var player: int = 0
	var ai: int = 0
	func reset() -> void:
		player = 0
		ai = 0

var score := Score.new()
@export var winning_score: int = 4
@export var serve_delay: float = 1.0
@export var reset_delay: float = 0.5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	apply_difficulty()
	player_score_zone.body_entered.connect(player_scores)
	ai_score_zone.body_entered.connect(ai_scores)
	update_scores()
	start_round(-1.0)


func player_scores(body: Node2D) -> void:
	if body != ball:
		return
	score.player += 1
	end_point(1.0)
	
func ai_scores(body: Node2D) -> void:
	if body != ball:
		return
	score.ai += 1
	end_point(-1.0)

func end_point(serve_direction: float) -> void:
	update_scores()
	if check_win():
		score.reset()
		update_scores()
	start_round(serve_direction)

func update_scores() -> void:
	player_label.text = str(score.player)
	ai_label.text = str(score.ai)

func check_win() -> bool:
	if score.player >= winning_score:
		print("player wins") #replace later
		return true
	elif score.ai >= winning_score:
		print("ai wins") #replace later
		return true
	return false

func start_round(direction: float) -> void:
	ball.velocity = Vector2.ZERO
	player_paddle.velocity = Vector2.ZERO
	ai_paddle.velocity = Vector2.ZERO
	await get_tree().create_timer(reset_delay).timeout
	ball.reset()
	player_paddle.reset()
	ai_paddle.reset()
	await get_tree().create_timer(serve_delay).timeout
	ball.serve(direction)
