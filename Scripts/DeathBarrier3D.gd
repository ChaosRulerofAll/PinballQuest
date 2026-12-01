extends Area3D


var GameMaster : Node3D

func _ready() -> void:
	GameMaster = get_tree().root.find_child("GameMaster", true, false)

func _on_body_entered(body: Node3D) -> void:
	if (body.is_in_group("Ball")):
		GameMaster.SetState(GameMaster.GameState.Sunk)
