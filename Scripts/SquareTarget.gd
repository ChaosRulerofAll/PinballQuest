extends RigidBody3D

@export var IsUp : bool = true
#var GameMaster : Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#GameMaster = get_tree().root.find_child("GameMaster", true, false)
	#GameMaster.state_reset.connect(Reset)
	
	# Connect the physics signal to our handler.
	body_entered.connect(_on_body_entered)

#
#func Reset() -> void:
	#if (GameMaster.GetBallCount() == 4):
		#IsUp = true
		#set_fallen(0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func GetIsFallen() -> bool:
	return !IsUp


func _on_body_entered(body: Node) -> void:
	if (body.is_in_group("Ball")):
		if (IsUp):
			IsUp = false
			set_fallen(1.0)
			get_parent().TargetDrop()
			AudioManager.play_sfx(preload("res://Assets/Sound/SFX/Boss Hit.wav"), 21.0)
		else:
			AudioManager.play_sfx(preload("res://Assets/Sound/SFX/Boss Miss.wav"))


func set_fallen(value: float) -> void:
	# value: 0.0 (not applied) to 1.0 (fully applied)
	var mesh: MeshInstance3D = get_first_mesh_instance()
	if (mesh != null):
		#mesh.get_surface_override_mesh(0).set_blend_shape_weight("Target Fallen", value)
		mesh.set_blend_shape_value(0, value)


func get_first_mesh_instance() -> MeshInstance3D:
	for child in self.get_children():
		if child is MeshInstance3D:
			return child
	return null

func SetUp() -> void:
	set_fallen(0)
	IsUp = true

func SetDown() -> void:
	set_fallen(1)
	IsUp = false
