extends Node3D

@onready var collision = $CollisionShape3D
var is_picked = false

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		Globals.add_logs(1)
		is_picked = true
		collision.disabled = true
		visible = false
		
		#queue_free()
