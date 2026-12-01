extends Node3D

var _colliders: Array[CollisionShape3D] = []

@export var IsTestOn : bool = false

func _ready() -> void:
	for c in find_children("*", "CollisionShape3D", true, false):
		_colliders.append(c)
	
	if IsTestOn:
		enable_walls()
	else:
		disable_walls()

func _process(delta: float) -> void:
	if (Input.is_action_just_pressed("Toggle_Test_Mode")):
		IsTestOn = !IsTestOn
		if IsTestOn:
			enable_walls()
		else:
			disable_walls()

func enable_walls() -> void:
	visible = true
	for c in _colliders:
		c.set_deferred("disabled", false)

func disable_walls() -> void:
	visible = false
	for c in _colliders:
		c.set_deferred("disabled", true)
