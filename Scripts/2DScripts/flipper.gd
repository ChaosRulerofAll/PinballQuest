extends StaticBody2D


@export var IsLeft : bool = false
@export var DefaultAngle : float
var IsFlipped : bool = false

var FlippedAngle : float
var FlipSpeed : float = 40
var FlipAngle : float = 30

var theta : float = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (IsLeft):
		FlippedAngle = DefaultAngle - FlipAngle
	else:
		FlippedAngle = DefaultAngle + FlipAngle


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (IsLeft and Input.is_action_pressed("flip_left")
	 or !IsLeft and Input.is_action_pressed("flip_right")):
		IsFlipped = true
		if (theta < 1): theta += delta * FlipSpeed
	else:
		IsFlipped = false
		if (theta > 0): theta -= delta * FlipSpeed
	
	rotation_degrees = DefaultAngle + lerpf(DefaultAngle, FlippedAngle, theta)
	
