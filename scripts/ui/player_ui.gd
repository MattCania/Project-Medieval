extends Control

@onready var log_count_lbl = $"Logs/Count"
@onready var campfire_hp = $"Campfire/ProgressBar"

func _ready() -> void:
	log_count_lbl.text = str(Globals.wood_count)
	campfire_hp.value = Globals.campfire_health

func _process(delta: float) -> void:
	update_logs_count()
	update_campfire_hp()

func update_logs_count():
	log_count_lbl.text = str(Globals.wood_count)

func update_campfire_hp():
	campfire_hp.value = Globals.campfire_health
