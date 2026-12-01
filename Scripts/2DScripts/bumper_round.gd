extends RigidBody2D

var vel_mod : float
var vel : Vector2
var new_vel : Vector2


func _on_body_exited(body: Node) -> void:
	if (body.is_in_group("Ball")):
		vel = body.GetVelocity()
		vel_mod = vel.length() * 0.2
		new_vel = (2 * vel) + (Vector2(randf_range(-1, 1), randf_range(-1, 1)) * vel_mod)
		if (new_vel.length() > 100):
			new_vel = new_vel.normalized() * 3000
		body.SetVelocity(new_vel)
