extends RigidBody3D


@export var FlipSpeed : float = 40
@export var DefaultAngle : float
@export var FlipAngle : float = 30

var IsFlipped : bool = false
var FlippedAngle : float
var KeyCode : String

var Convert : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	FlippedAngle = DefaultAngle - FlipAngle
	KeyCode = "flip_left"
	Convert = (PI/180)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (Input.is_action_pressed(KeyCode)):
		IsFlipped = true
	else:
		IsFlipped = false
	#rotation_degrees.y = DefaultAngle + lerpf(DefaultAngle, FlippedAngle, theta)

func _physics_process(delta: float) -> void:
	print(global_rotation_degrees)
	print(global_transform.basis)
	#if (IsFlipped and global_rotation_degrees.z > FlippedAngle):
		#angular_velocity.z = -(FlipSpeed * Convert)
	#elif (!IsFlipped and global_rotation_degrees.z < DefaultAngle):
		#angular_velocity.z = (FlipSpeed * Convert)
	#else:
		#angular_velocity.z = 0
