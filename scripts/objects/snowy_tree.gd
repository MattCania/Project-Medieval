extends RigidBody3D

var health = 10.0
var destroyed = false

func take_damage(amount: float):
	print("Got Hit")
	if destroyed:
		return

	health -= amount

	if health <= 0:
		die()

func die():
	var fallen_tree = preload("res://scenes/objects/rigid_snowy_tree.tscn").instantiate()

	get_parent().add_child(fallen_tree)
	fallen_tree.global_transform = global_transform

	fallen_tree.apply_central_impulse(Vector3(3, 2, 0) * 5)

	queue_free()
