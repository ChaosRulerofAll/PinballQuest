extends RigidBody2D


@export var Start : Node2D
@export_range(0, 10000) var Speed : float = 3000

var restart : bool = false
var launch : bool = false

func GetVelocity() -> Vector2:
	return linear_velocity

func SetVelocity(NewSpeed: Vector2) -> void:
	linear_velocity = NewSpeed

func Launch() -> void:
	launch = true

func ResetToStart() -> void:
	restart = true

func _ready() -> void:
	var GameMaster = get_tree().root.find_child("GameMaster", true, false)
	GameMaster.state_reset.connect(ResetToStart)
	GameMaster.state_launch.connect(Launch)

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if (restart):
		state.transform = Transform2D(0.0, Start.global_position)
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
		restart = false

func _process(_delta: float) -> void:
	if (launch):
		linear_velocity = Vector2(0, -Speed)
		launch = false
