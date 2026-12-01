extends RigidBody3D


@export var launch_strength : float = 40.0

var BallInArea : bool = false

#var vel_mod : float
#var vel : Vector3
var new_vel : Vector3

# checks for if the ball is ont he right side to launch it
func _on_area_3d_body_entered(body: Node3D) -> void:
	if (body.is_in_group("Ball")):
		BallInArea = true

func _on_area_3d_body_exited(body: Node3D) -> void:
	if (body.is_in_group("Ball")):
		BallInArea = false

# launch code
func _on_body_exited(body: Node) -> void:
	if (body.is_in_group("Ball") and BallInArea):
		# Get the launch direction
		AudioManager.play_sfx(preload("res://Assets/Sound/SFX/Ball Impact.wav"))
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
	
	
	## Old Code (saved just in case)
	#if (body.is_in_group("Ball") and BallInArea):
		#vel = body.GetVelocity()
		#vel_mod = vel.length() * 0.2
		#new_vel = (2 * vel) + (Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * vel_mod)
		#if (new_vel.length() > 150):
			#new_vel = new_vel.normalized() * 150
		#body.SetVelocity(new_vel)
