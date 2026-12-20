extends Node

var wood_count: int = 0
var player_health: float = 100.0
var player_name: String = "Matt"
var campfire_health: float = 100.0

func add_logs(quantity: int):
	wood_count += quantity

func reduce_logs(quantity: int):
	wood_count -= quantity

func player_death():
	Engine.set_time_scale(0.1)
	await get_tree().create_timer(0.25).timeout
	Engine.set_time_scale(1.0)
	campfire_health = 100.0
	get_tree().reload_current_scene()
