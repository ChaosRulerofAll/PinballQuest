extends RigidBody3D


@export var Start : Node3D
var Speed : float
@export_range(0, 1000) var LaunchForceScale : float = 150
@export_range(200, 1000) var LaunchForceMax : float = 250
@export_range(0, 200) var LaunchForceMin : float = 70

@export_range(0, 200) var ParticleEmitThreashold : float = 100

var restart : bool = false
var launch : bool = false

var LastHitObject : Node3D = null

func GetVelocity() -> Vector3:
	return linear_velocity

func GetPosition() -> Vector3:
	return global_position

func SetVelocity(NewSpeed: Vector3) -> void:
	linear_velocity = NewSpeed

func Launch() -> void:
	launch = true

func ResetToStart() -> void:
	restart = true

func _ready() -> void:
	var GameMaster = get_tree().root.find_child("GameMaster", true, false)
	GameMaster.state_reset.connect(ResetToStart)
	GameMaster.state_launch.connect(Launch)
	Speed = LaunchForceMin

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if (restart):
		restart = false
		state.transform = Transform3D(global_basis, Start.global_position)
		state.linear_velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO

func _process(delta: float) -> void:
	if (Input.is_action_pressed("Launch") and Speed < LaunchForceMax):
		Speed += (delta * LaunchForceScale)
	if (launch and !restart):
		linear_velocity = Vector3(0, 0, -Speed)
		launch = false
		Speed = LaunchForceMin


func _on_body_entered(body: Node) -> void:
	if (body != LastHitObject and body.is_in_group("Bouncer")):
		AudioManager.play_sfx(preload("res://Assets/Sound/SFX/Ball Impact.wav"))
	elif (body.is_in_group("Paddles") and linear_velocity.length() > ParticleEmitThreashold):
		AudioManager.play_sfx(preload("res://Assets/Sound/SFX/Ball Impact.wav"))
		$BounceParticles.restart()
	LastHitObject = body
