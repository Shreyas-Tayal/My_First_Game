extends RigidBody2D

func _integrate_forces(state):
	var new_rotation = clamp(rotation, -0.78, 0.78)
	var new_transform = Transform2D(new_rotation, position)
	state.transform = new_transform
