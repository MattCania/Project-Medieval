extends Node

var wood_count: int = 0
var player_health: float = 100.0
var player_name: String = "Matt"
var campfire_health: float = 100.0

func _process(delta: float) -> void:
	campfire_health -= delta

func add_logs(quantity: int):
	wood_count += quantity

func reduce_logs(quantity: int):
	wood_count -= quantity
