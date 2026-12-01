extends Node3D


var GameMaster : Node3D

var AllHaveFallen : bool = false

func _ready() -> void:
	GameMaster = get_tree().root.find_child("GameMaster", true, false)
	
	AllDown()

func TargetDrop() -> void:
	if !AllHaveFallen:
		var FallenCheck : bool = true
		for child in self.get_children():
			if child is RigidBody3D:
				FallenCheck = FallenCheck and child.GetIsFallen()
		#print("All Have Fallen equals: " + str(FallenCheck))
		if FallenCheck:
			GameMaster.BossDefeated()
		AllHaveFallen = FallenCheck

func AllUp() -> void:
	for child in self.get_children():
		if child is RigidBody3D:
			child.SetUp()
	AllHaveFallen = false

# this will need to be checked for multithreading
func AllDown() -> void:
	for child in self.get_children():
		if child is RigidBody3D:
			child.SetDown()
	AllHaveFallen = true
