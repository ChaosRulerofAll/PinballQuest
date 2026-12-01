extends Node3D


var SpawnPoint : Node3D
var Sentinals : Node3D
var PointText : RichTextLabel
var BallText : RichTextLabel
var Menagerie : Node3D
var BossTargetManager : Node3D
var Camera : Camera3D
var StartMenuLocation : Marker3D
#var AudioManager : Node

signal state_reset
signal state_launch

# All states
enum GameState {Start, Ready, LaunchPause, Playing, Sunk, Lost}
# Current State
var state : GameState = GameState.Start

var BallsRemaining : int = 3
var Score : int = 0
var UpdateScore : bool = true
var UpdateBalls : bool = true
var LaunchSpeed : float = 150
var SunkTimer : float = 3
var LaunchTimer : float = 0.5
var BallInPipe : bool = true

var BossCountDown : float = 0.0
var BossLaunchInterval : float = 10.0


func _ready() -> void:
	Sentinals = get_tree().root.find_child("Sentinals", true, false)
	SpawnPoint = get_tree().root.find_child("Ball Spawn Point", true, false)
	PointText = get_tree().root.find_child("Points Text", true, false)
	BallText = get_tree().root.find_child("Balls Text", true, false)
	Menagerie = get_tree().root.find_child("Menagerie", true, false)
	BossTargetManager = get_tree().root.find_child("BossTargetManager", true, false)
	Camera = get_tree().root.find_child("Camera3D", true, false)
	StartMenuLocation = get_tree().root.find_child("CameraTitleCardPosition", true, false)
	
	BossCountDown = BossLaunchInterval
	
	Camera.focus_on(StartMenuLocation, 0)
	
	AudioManager.play_music(preload("res://Assets/Sound/Music/Menu Soundtrack.wav"), 0.0)


func SetState(newState : GameState) -> void:
	state = newState

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Start of the Game State
	if (state == GameState.Start):
		if (Input.is_action_just_pressed("ui_cancel")):
			get_tree().quit()
		elif (Input.is_action_just_pressed("Add_Coin")):
			Camera.reset_view()
			BallsRemaining = 4
			Score = 0
			PointText.text = "[font_size={40}]Points: " + str(Score) + "[/font_size]" 
			BallText.text = "[font_size={25}]Balls Remaining: " + str(BallsRemaining) + "[/font_size]" 
			state = GameState.Ready
			state_reset.emit()
	
	# You are ready to play
	elif (state == GameState.Ready):
		if (Input.is_action_just_pressed("Launch")):
			Camera.shake()
			AudioManager.play_sfx(preload("res://Assets/Sound/SFX/Launch Hold.wav"))
		if (Input.is_action_just_released("Launch")):
			AudioManager.stop_all_sfx()
			Camera._stop_shake()
			state_launch.emit()
			LaunchTimer = 0.5
			BossCountDown = BossLaunchInterval
			AudioManager.play_music(preload("res://Assets/Sound/Music/Play Soundtrack.wav"), 0.5)
			state = GameState.LaunchPause
	
	# This is a brief pause put in to keep the launch pipe working correctly
	elif (state == GameState.LaunchPause):
		LaunchTimer -= delta
		if (LaunchTimer < 0 and !BallInPipe):
			state = GameState.Playing
			LaunchTimer = 0.5
		elif (LaunchTimer < 0 and BallInPipe):
			state = GameState.Ready
			state_reset.emit()
	
	# Yay pinball!
	elif (state == GameState.Playing):
		for ball in get_tree().get_nodes_in_group("Ball"):
			CheckIfBallInBounds(ball)
		if UpdateScore:
			PointText.text = "[font_size={40}]Points: " + str(Score) + "[/font_size]" 
			UpdateScore = false
		if UpdateBalls:
			BallText.text = "[font_size={25}]Balls Remaining: " + str(BallsRemaining) + "[/font_size]" 
			UpdateBalls = false
		BossCountDown -= delta
		if BossCountDown < 0:
			Menagerie.TriggerBoss()
			BossCountDown = BossLaunchInterval
	
	# You lost a ball!
	elif (state == GameState.Sunk):
		Menagerie.BallSunk()
		BossTargetManager.AllDown()
		SunkTimer -= delta
		if (SunkTimer < 0):
			SunkTimer = 3
			if (BallsRemaining > 0):
				BallsRemaining -= 1
				UpdateBalls = true
				state = GameState.Ready
				state_reset.emit()
			else:
				BallText.text = "[font_size={25}]Please insert coin[/font_size]"
				state = GameState.Lost
	
	# You lost too many balls!
	elif (state == GameState.Lost):
		Camera.focus_on(StartMenuLocation)
		AudioManager.play_music(preload("res://Assets/Sound/Music/Menu Soundtrack.wav"), 0.5)
		state = GameState.Start
	
	# Hard reset button (in cases of emergency or debugging)
	if (Input.is_action_just_pressed("Hard_Reset")):
		state = GameState.Ready
		state_reset.emit()


func GetState() -> GameState:
	return state

func GetBallCount() -> int:
	return BallsRemaining

func AddScore(score: int) -> void:
	Score += score
	UpdateScore = true

func BossDefeated() -> void:
	Menagerie.BossDefeated()
	BossTargetManager.AllDown()

func BossHasArrived() -> void:
	BossTargetManager.AllUp()

func BossVictorious() -> void:
	BossTargetManager.AllDown()

func BossEndingComplete() -> void:
	BossCountDown = BossLaunchInterval

func CheckIfBallInBounds(ball: RigidBody3D) -> void:
	if (!Sentinals.IsInBoard(ball.global_position)):
		print("Ball is out of bounds!")
		print(ball.linear_velocity)
		state = GameState.Sunk


# This is a check to see if the ball falls back into the starting pipe
func _on_check_for_ball_in_pipe_body_entered(body: Node3D) -> void:
	if (body.is_in_group("Ball") and (state == GameState.Playing or state == GameState.LaunchPause)):
		BallInPipe = true
		state = GameState.Ready
		state_reset.emit()


func _on_check_for_ball_in_pipe_body_exited(body: Node3D) -> void:
	if (body.is_in_group("Ball")):
		BallInPipe = false
