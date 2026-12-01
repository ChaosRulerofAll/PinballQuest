extends Area2D


var GameMaster : Node2D

func _ready() -> void:
	GameMaster = get_tree().root.find_child("GameMaster", true, false)

func _on_body_entered(body: Node2D) -> void:
	if (body.is_in_group("Ball")):
		GameMaster.SetState(GameMaster.GameState.Sunk)
