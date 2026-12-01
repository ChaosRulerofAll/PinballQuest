extends Node3D


var LBL : Node3D
var UFR : Node3D

var XMin : float
var XMax : float
var YMin : float
var YMax : float
var ZMin : float
var ZMax : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	LBL = $LowerBackLeft
	UFR = $UpperFrontRight
	
	XMin = minf(LBL.global_position.x, UFR.global_position.x)
	XMax = maxf(LBL.global_position.x, UFR.global_position.x)
	YMin = minf(LBL.global_position.y, UFR.global_position.y)
	YMax = maxf(LBL.global_position.y, UFR.global_position.y)
	ZMin = minf(LBL.global_position.z, UFR.global_position.z)
	ZMax = maxf(LBL.global_position.z, UFR.global_position.z)

func IsInBoard(local: Vector3) -> bool:
	return (XMin <= local.x and local.x <= XMax
		and YMin <= local.y and local.y <= YMax 
		and ZMin <= local.z and local.z <= ZMax)
