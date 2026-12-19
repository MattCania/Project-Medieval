extends Node3D

@onready var leaves = $leaves
@onready var tree_curves = $tree_curves
@onready var static_body = $StaticBody3D

var health = 10.0
var destroyed = false
var force_direction: Vector3

func take_damage(amount: float):
	if destroyed:
		return

	health -= amount

	if health <= 0:
		destroyed = true
		tree_fall()

func tree_fall():
	var fallen_tree = preload("res://scenes/objects/rigid_snowy_tree.tscn").instantiate()
	var pickable_log = preload("res://scenes/objects/pickable_log.tscn").instantiate()
	static_body.queue_free()
	add_child(fallen_tree)
	fallen_tree.global_transform = global_transform
	fallen_tree.scale *= 5

	fallen_tree.apply_central_impulse(force_direction * 5)

	leaves.queue_free()
	tree_curves.queue_free()
	
	await get_tree().create_timer(5.0).timeout
	get_tree().current_scene.add_child(pickable_log)
	pickable_log.global_transform = global_transform
	queue_free()


func _on_player_detection_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		force_direction = (global_position - body.global_position).normalized()
