extends Node3D

@onready var leaves = $leaves
@onready var tree_curves = $tree_curves
@onready var static_body = $StaticBody3D
@onready var particles = $GPUParticles3D

var health = 10.0
var destroyed = false
var player_near = false
var force_direction: Vector3

var spawned_logs = []

func take_damage(amount: float):
	if destroyed or !player_near:
		return
	particles.restart()
	health -= amount

	if health <= 0:
		destroyed = true
		tree_fall()

func tree_fall():
	var fallen_tree = preload("res://scenes/objects/rigid_snowy_tree.tscn").instantiate()
	static_body.queue_free()
	add_child(fallen_tree)
	fallen_tree.global_transform = global_transform
	fallen_tree.scale *= 5

	fallen_tree.apply_central_impulse(force_direction * 5)

	leaves.queue_free()
	tree_curves.queue_free()
	
	
	await get_tree().create_timer(3.0).timeout
	fallen_tree.queue_free()
	
	# Despawn drops after 30s
	for n in range(randi_range(1, 5)):
		var pickable_log = preload("res://scenes/objects/rigid_log.tscn").instantiate()
		spawned_logs.append(pickable_log)
		add_child(pickable_log)
		pickable_log.global_transform = global_transform
		pickable_log.global_position.y += 1.0
		pickable_log.apply_central_impulse(force_direction * 1)
	await get_tree().create_timer(60.0).timeout
	
	for sl in spawned_logs:
		if sl.is_picked != true:
			sl.queue_free()
	queue_free()


func _on_player_detection_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_near = true
		force_direction = (global_position - body.global_position).normalized()


func _on_player_detection_body_exited(body: Node3D) -> void:
	player_near = false
	force_direction = global_position.normalized()
