extends RigidBody2D


@export var IsLeft : bool = false
@export var DefaultAngle : float
@export var FlipAngle : float = 30
@export var FlipSpeed : float = 40

var IsFlipped : bool = false
var FlippedAngle : float
var theta : float = 0
var KeyCode : String


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (IsLeft):
		FlippedAngle = DefaultAngle - FlipAngle
	else:
		FlippedAngle = DefaultAngle + FlipAngle
	
	if (IsLeft): KeyCode = "flip_left"
	else: KeyCode = "flip_right"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (Input.is_action_pressed(KeyCode)):
		IsFlipped = true
		if (theta < 1): theta += delta * FlipSpeed
		if (theta > 1): theta = 1
	else:
		IsFlipped = false
		if (theta > 0): theta -= delta * FlipSpeed
		if (theta < 0): theta = 0
	
	rotation_degrees = DefaultAngle + lerpf(DefaultAngle, FlippedAngle, theta)
	
