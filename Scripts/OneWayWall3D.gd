extends Area3D


enum State {Open, WaitingForExit, Closed}
var state : State = State.Open
var Barrier : CollisionShape3D

func _ready() -> void:
	Barrier = $StaticBody3D/BarrierShape
	Barrier.set_deferred("disabled", true)
	
	var GameMaster = get_tree().root.find_child("GameMaster", true, false)
	GameMaster.state_reset.connect(Reset)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func Reset() -> void:
	state = State.Open
	Barrier.set_deferred("disabled", true)

func _on_body_entered(_body: Node3D) -> void:
	if (state == State.Open):
		state = State.WaitingForExit

func _on_body_exited(_body: Node3D) -> void:
	if (state == State.WaitingForExit):
		state = State.Closed
	Barrier.set_deferred("disabled", false)
