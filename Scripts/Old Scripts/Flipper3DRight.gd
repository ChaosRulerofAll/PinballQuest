extends RigidBody3D


@export var FlipSpeed : float = 40
@export var DefaultAngle : float
#var DefaultAngle : float
@export var FlipAngle : float = 30

var IsFlipped : bool = false
var FlippedAngle : float
var theta : float = 0
var KeyCode : String


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#DefaultAngle = global_rotation_degrees.y
	FlippedAngle = DefaultAngle + FlipAngle
	KeyCode = "flip_right"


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
	
	rotation_degrees.y = DefaultAngle + lerpf(DefaultAngle, FlippedAngle, theta)
	
