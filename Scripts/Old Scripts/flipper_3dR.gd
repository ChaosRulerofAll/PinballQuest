
extends RigidBody3D

## How far the flipper swings from its resting position, in degrees.
## Positive = counter-clockwise (viewed from above the board).
@export var max_rotation_degrees: float = -50.0

## How fast the flipper swings, in degrees per second.
@export var rotation_speed_degrees: float = 1200.0

const FLIP_ACTION := "flip_right"

var _rest_transform: Transform3D
var _current_angle: float = 0.0


func _ready() -> void:
	# Let our code control the flipper, while still letting it hit the ball.
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC

	# Remember the starting position/orientation so we can always return to it.
	_rest_transform = transform


func _physics_process(delta: float) -> void:
	# Pick the target angle based on whether the button is held.
	var target_angle := 0.0
	if Input.is_action_pressed(FLIP_ACTION):
		target_angle = deg_to_rad(max_rotation_degrees)

	# Move toward the target at a steady speed, stopping exactly on it.
	var step := deg_to_rad(rotation_speed_degrees) * delta
	_current_angle = move_toward(_current_angle, target_angle, step)

	# Rotate around the flipper's own local Y axis (its pivot is the origin).
	var rotated_basis := _rest_transform.basis * Basis(Vector3.UP, _current_angle)
	transform = Transform3D(rotated_basis, _rest_transform.origin)
