extends Node3D

@onready var anim_player = $AnimationPlayer
@onready var hitbox = $Hitbox

var in_use = false
var damage = 3.0

var valid_target_groups = ["trees", "npc"]
var hit_targets = []

func use():
	if in_use:
		return

	in_use = true
	hit_targets.clear()
	anim_player.play("axe_hit")

func enable_damage():
	hitbox.monitoring = true

func disable_damage():
	hitbox.monitoring = false

func _ready():
	hitbox.monitoring = false

func validate_target_group(target):
	for group in valid_target_groups:
		if target.is_in_group(group):
			return true
	return false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "axe_hit":
		in_use = false
		hitbox.monitoring = false

func _on_hitbox_area_entered(area: Area3D) -> void:
	var target = area.get_parent()

	if validate_target_group(target) and not target in hit_targets:
		hit_targets.append(target)
		target.take_damage(damage)
