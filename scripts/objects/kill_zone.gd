extends Area3D

# Collision
@onready var collision3d : CollisionShape3D = $Collision

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node3D) -> void:
	print("Entered")
	print(body)
	print(body.is_in_group("entity"))
	if body.is_in_group("entity"):
		print("Player Detected")
		Engine.set_time_scale(0.1)
		await get_tree().create_timer(0.25).timeout
		Engine.set_time_scale(1.0)
		get_tree().reload_current_scene()
