extends RigidBody3D

#var vel_mod : float
#var vel : Vector3
var new_vel : Vector3
var GameMaster : Node3D

@export var launch_strength : float = 40.0
@export var PointsForHitting : int = 100


func _ready() -> void:
	GameMaster = get_tree().root.find_child("GameMaster", true, false)

func _on_body_exited(body: Node) -> void:
	#print("Hit")
	if (body.is_in_group("Ball")):
		#print("Hit by ball")
		
		# Get the launch direction
		var launch_dir : Vector3 = Vector3(body.GetPosition() - self.global_position)
		launch_dir.y = 0
		launch_dir.normalized()
		
		# build the launch vector
		new_vel = (body.GetVelocity() + (launch_dir * launch_strength)
		   + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)))
		
		# check to keep the ball's speed within a reasonable amount
		if (new_vel.length() > 150):
			new_vel = new_vel.normalized() * 150
		
		# Set the ball's new speed
		body.SetVelocity(new_vel)
		#print("Launched")
		
		GameMaster.AddScore(PointsForHitting)
	
	## Old Code (saving just in case)
	#print("Hit")
	#if (body.is_in_group("Ball")):
		#vel = body.GetVelocity()
		#vel_mod = vel.length() * 0.2
		#new_vel = (2 * vel) + (Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * vel_mod)
		#if (new_vel.length() > 150):
			#new_vel = new_vel.normalized() * 150
		#body.SetVelocity(new_vel)
		
		#print("Bounce!")
