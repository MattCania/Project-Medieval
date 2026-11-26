extends CharacterBody3D

# Parts
@onready var neck_pivot : Node3D = $"NeckPivot"
@onready var camera : Camera3D = $"NeckPivot/Camera3D"
@onready var collision_body : CollisionShape3D = $"BodyCollision"
@onready var mesh : MeshInstance3D = $"MeshInstance3D"
@onready var crouch_raycast : RayCast3D = $BodyCollision/CrouchRaycast

# Movement
var base_speed = 0.0
@export var walk_speed = 5.0
@export var sprint_speed = walk_speed * 2.0
@export var crouch_speed = walk_speed * 0.5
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
var lerp_duration = 10.0

func _ready() -> void:
	base_speed = walk_speed
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	
	pass

func _physics_process(delta: float) -> void:
	var body = null
	if crouch_raycast.is_colliding():
		body = crouch_raycast.get_collider()
		if body.is_in_group("obstacles"):
			is_valid_uncrouch = false
	else:
		is_valid_uncrouch = true
	_handle_character_movement(delta)

func _unhandled_input(event: InputEvent) -> void:
	if is_mouse_visible == false:
		if Input.is_action_just_pressed("key_esc"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			is_mouse_visible = true
	if is_mouse_visible == true:
		if Input.is_action_just_pressed("mouse_left"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			is_mouse_visible = false

	_handle_mouse_movement(event)


func _handle_character_movement(delta: float):
	
	# Handle Movement Speed
	if Input.is_action_pressed("key_shift"):
		is_sprinting = true
	else:
		is_sprinting = false
	if Input.is_action_pressed("key_ctrl"):
		is_crouching = true
		is_sprinting = false
	else:
		if is_valid_uncrouch:
			is_crouching = false
	
	# DEBUG
	if is_sprinting and not is_crouching:
		base_speed = sprint_speed
	else:
		base_speed = walk_speed
	
	if is_crouching and not is_sprinting:
		base_speed = crouch_speed
		collision_body.shape.height = move_toward(collision_body.shape.height, crouch_height, lerp_duration * delta)
		neck_pivot.position.y = move_toward(neck_pivot.position.y, -0.5, lerp_duration * delta)
	else:
		if is_valid_uncrouch:
			collision_body.shape.height = move_toward(collision_body.shape.height, default_height, lerp_duration * delta)
			neck_pivot.position.y = move_toward(neck_pivot.position.y, 0.0, lerp_duration * delta)
			base_speed = walk_speed

	# Handle Jumping
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_strength

	var input_dir := Input.get_vector("key_left", "key_right", "key_forward", "key_backward")
	var direction := (neck_pivot.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * base_speed
		velocity.z = direction.z * base_speed
	else:
		velocity.x = move_toward(velocity.x, 0, base_speed)
		velocity.z = move_toward(velocity.z, 0, base_speed)

	move_and_slide()

func _handle_mouse_movement(event: InputEvent):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		neck_pivot.rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-45), deg_to_rad(60))
		
