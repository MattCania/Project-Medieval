extends CharacterBody3D

# Parts
@onready var neck_pivot : Node3D = $"NeckPivot"
@onready var camera : Camera3D = $"NeckPivot/Camera3D"
@onready var collision_body : CollisionShape3D = $"BodyCollision"
@onready var mesh : MeshInstance3D = $"MeshInstance3D"

# Movement
var base_speed = 0.0
@export var walk_speed = 5.0
@export var sprint_speed = walk_speed * 1.75
@export var crouch_speed = walk_speed * 0.5
var is_sprinting = false
var is_crouching = false

# Jump
@export var jump_strength = 5
var is_grounded = false # Used later for manual jump rules

# Mouse
@export var mouse_sensitivity = 0.005
var is_mouse_visible = false

func _ready() -> void:
	base_speed = walk_speed
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	
	pass

func _physics_process(delta: float) -> void:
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
		is_crouching = false
	if Input.is_action_just_released("key_shift"):
		is_sprinting = false
	if Input.is_action_pressed("key_ctrl"):
		is_crouching = true
		is_sprinting = false
	if Input.is_action_just_released("key_ctrl"):
		is_crouching = false
		
	if is_sprinting:
		base_speed = sprint_speed
	elif is_crouching:
		base_speed = crouch_speed
	else:
		base_speed = walk_speed

	# Handle Jumping
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta * 1.5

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
		
