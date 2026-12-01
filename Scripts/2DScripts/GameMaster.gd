extends Node2D


var SpawnPoint : Node2D
var Sentinals : Node2D

signal state_reset
signal state_launch

# All states
enum GameState {Ready, Playing, Sunk, Lost}
# Current State
var state : GameState = GameState.Ready

var BallsRemaining : int = 3
var Score : int = 0
var LaunchSpeed : float = 3000
var SunkTimer : float = 3


func _ready() -> void:
	Sentinals = get_tree().root.find_child("Sentinals", true, false)
	SpawnPoint = get_tree().root.find_child("Ball Spawn Point", true, false)

func SetState(newState : GameState) -> void:
	state = newState

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Start of the Game State
	if (state == GameState.Ready):
		if (Input.is_action_just_pressed("Launch")):
			state_launch.emit()
			state = GameState.Playing
	
	# Yay pinball!
	elif (state == GameState.Playing):
		for ball in get_tree().get_nodes_in_group("Ball"):
			CheckIfBallInBounds(ball)
	
	# You lost a ball!
	elif (state == GameState.Sunk):
		SunkTimer -= delta
		if (SunkTimer < 0):
			SunkTimer = 3
			if (BallsRemaining > 0):
				BallsRemaining -= 1
				state = GameState.Ready
				state_reset.emit()
			else:
				state = GameState.Lost
	
	# You lost too many balls!
	elif (state == GameState.Lost):
		if (Input.is_action_just_pressed("ui_cancel")):
			get_tree().quit()
		elif (Input.is_action_just_pressed("Add_Coin")):
			BallsRemaining = 3
			state = GameState.Ready
			state_reset.emit()


func GetState() -> GameState:
	return state

func AddScore(score: int) -> void:
	Score += score

func CheckIfBallInBounds(ball: RigidBody2D) -> void:
	if (!Sentinals.IsInBoard(ball.global_position)):
		print("Ball is out of bounds!")
		print(ball.linear_velocity)
		state = GameState.Sunk
