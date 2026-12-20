extends Node3D

@onready var flames = $Flames
@onready var smoke = $Smoke
@onready var flame_light = $FlameLight

func _process(delta: float) -> void:
	deplete(delta)
	if Globals.campfire_health == 0:
		Globals.player_death()

func interact():
	if Globals.wood_count == 0:
		return
	add_fuel()
	Globals.reduce_logs(1)

func add_fuel():
	if Globals.campfire_health >= 95.0:
		Globals.campfire_health = 100.0
	else:
		Globals.campfire_health = min(Globals.campfire_health + 5.0, 100.0)

func deplete(delta: float):
	Globals.campfire_health = max(Globals.campfire_health - (2.0 * delta), 0.0)

	var health_ratio = Globals.campfire_health / 100.0

	flames.amount_ratio = health_ratio
	smoke.amount_ratio = health_ratio
	flame_light.light_energy = health_ratio
