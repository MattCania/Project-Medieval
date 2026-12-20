extends CharacterBody3D

# Parts
@onready var neck_pivot : Node3D = $"NeckPivot"
@onready var camera : Camera3D = $"NeckPivot/Camera3D"
@onready var collision_body : CollisionShape3D = $"BodyCollision"
@onready var mesh : MeshInstance3D = $"MeshInstance3D"
@onready var crouch_raycast : RayCast3D = $BodyCollision/CrouchRaycast
@onready var hands_asset : MeshInstance3D = $NeckPivot/HandPivot/Hands
@onready var debug_flashlight : SpotLight3D = $NeckPivot/HandPivot/DebugFlashLight
@onready var hand_pivot: Node3D = $NeckPivot/HandPivot
@onready var equipped_tools_node = $"NeckPivot/HandPivot/Equipped Tools"
@onready var hand_camera = $"SubViewportContainer/SubViewport/HandCamera"

# Head Bob
@export var headbob_frequency = 2.0
@export var headbob_amplitude = 0.1
var headbob_time = 0.0

# Hand Camera


# Mechanics
var flashlight_on = false

# Movement
var base_speed = 0.0
@export var walk_speed = 5.0
var sprint_speed = walk_speed * 2.0
var crouch_speed = walk_speed * 0.5
var is_moving = false
var is_sprinting = false
var is_crouching = false
var default_height = 2.0
var crouch_height = 1.0
var is_valid_uncrouch = true

# Jump
@export var jump_strength = 5
var is_grounded = false # Used later for manual jump rules

# Mouse
@export var mouse_sensitivity = 0.005
var is_mouse_visible = false

# Global
var general_lerp = 10.0
var movement_lerp = 20.0

func _ready() -> void:
	base_speed = walk_speed
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	if flashlight_on:
		debug_flashlight.light_energy = 5.0
	if !flashlight_on:
		debug_flashlight.light_energy = 0.0
	_handle_interaction()

func _physics_process(delta: float) -> void:
	var body = null
	if crouch_raycast.is_colliding():
		body = crouch_raycast.get_collider()
		# Commented, for future references
		#if body.is_in_group("obstacles"):
			#print("Colliding To Obstacles")
			#is_valid_uncrouch = false
		is_valid_uncrouch = false
	else:
		is_valid_uncrouch = true

	_handle_character_movement(delta)
	if is_moving:
		_handle_bobbing(delta)

func _unhandled_input(event: InputEvent) -> void:
	if is_mouse_visible == false:
		if Input.is_action_just_pressed("key_esc"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			is_mouse_visible = true
	if is_mouse_visible == true:
		if Input.is_action_just_pressed("mouse_left"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			is_mouse_visible = false
	if Input.is_action_just_pressed("key_f"):
		flashlight_on = !flashlight_on
		
	if Input.is_action_just_pressed("mouse_left"):
		if equipped_tools_node.get_child(0):
			equipped_tools_node.get_child(0).use()

	_handle_mouse_movement(event)



func _handle_character_movement(delta: float):
	
	# Handle Movement Speed
	if Input.is_action_pressed("key_shift") and not Input.is_action_just_pressed("key_backward"):
		is_sprinting = true
		is_crouching = false
	else:
		is_sprinting = false
	
	if Input.is_action_pressed("key_ctrl"):
		is_crouching = true
		is_sprinting = false
	else:
		if is_crouching and is_valid_uncrouch:
				is_crouching = false
				
	if is_sprinting:
		base_speed = sprint_speed
	
	if is_crouching:
		base_speed = crouch_speed
		collision_body.shape.height = move_toward(collision_body.shape.height, crouch_height, general_lerp * delta)
		neck_pivot.position.y = move_toward(neck_pivot.position.y, -0.5, general_lerp * delta)
	else:
		if is_valid_uncrouch:
			collision_body.shape.height = move_toward(collision_body.shape.height, default_height, general_lerp * delta)
			neck_pivot.position.y = move_toward(neck_pivot.position.y, 0.0, general_lerp * delta)
		else:
			is_crouching = true
	
	if not is_crouching and not is_sprinting:
		base_speed = walk_speed

	# Handle Jumping
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("key_space") and is_on_floor():
		velocity.y = jump_strength

	var input_dir := Input.get_vector("key_left", "key_right", "key_forward", "key_backward")
	var direction := (neck_pivot.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		is_moving = true
		velocity.x = direction.x * base_speed
		velocity.z = direction.z * base_speed
	else:
		is_moving = false
		velocity.x = move_toward(velocity.x, 0, movement_lerp * delta)
		velocity.z = move_toward(velocity.z, 0, movement_lerp * delta)

	move_and_slide()

func _handle_mouse_movement(event: InputEvent):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		neck_pivot.rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		hand_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
		hand_pivot.rotation.x = clamp(hand_pivot.rotation.x, deg_to_rad(-45), deg_to_rad(60))
		
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-45), deg_to_rad(60))
		
func _handle_bobbing(delta: float):
	var headbob_position = Vector3.ZERO
	headbob_time += delta * velocity.length() * float(is_on_floor())
	headbob_position.y = clamp(sin(headbob_time * headbob_frequency) * headbob_amplitude, 1.0, 2.0)
	headbob_position.x = cos(headbob_time * headbob_frequency / 2) * headbob_amplitude
	
	camera.transform.origin = headbob_position

# Interaction

var detected_object = null
func _handle_interaction():
	if Input.is_action_just_pressed("key_e"):
		if detected_object != null and detected_object.has_method("interact"):
			detected_object.interact()

func _on_interaction_area_entered(area: Area3D) -> void:
	if area.is_in_group("interactable"):
		detected_object = area.get_parent()


func _on_interaction_area_exited(area: Area3D) -> void:
	detected_object = null
