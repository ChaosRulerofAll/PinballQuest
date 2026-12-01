extends Node2D


var LL : Node2D
var UR : Node2D

var XMin : float
var XMax : float
var YMin : float
var YMax : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	LL = $LowerLeft
	UR = $UpperRight
	
	XMin = minf(LL.global_position.x, UR.global_position.x)
	XMax = maxf(LL.global_position.x, UR.global_position.x)
	YMin = minf(LL.global_position.y, UR.global_position.y)
	YMax = maxf(LL.global_position.y, UR.global_position.y)

func IsInBoard(local: Vector2) -> bool:
	return (XMin <= local.x and local.x <= XMax
		and YMin <= local.y and local.y <= YMax)
