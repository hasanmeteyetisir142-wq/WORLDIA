extends CharacterBody3D

signal camera_mode_changed(first_person: bool)

@export var walk_speed: float = 7.0
@export var sprint_speed: float = 11.0
@export var jump_velocity: float = 8.0
@export var mouse_sensitivity: float = 0.0025

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

var yaw: float = 0.0
var pitch: float = -0.12
var first_person: bool = false
var visual_root: Node3D
var arm_pivots: Array[Node3D] = []
var leg_pivots: Array[Node3D] = []
var walk_clock: float = 0.0

func _ready() -> void:
	_build_character()
	_update_camera()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * mouse_sensitivity
		pitch = clampf(pitch - event.relative.y * mouse_sensitivity, -0.85, 0.55)
		_update_camera()
	if event.is_action_pressed("camera_toggle"):
		first_person = not first_person
		_update_camera()
		camera_mode_changed.emit(first_person)

func _physics_process(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var direction := Basis(Vector3.UP, yaw) * local_direction
	if direction.length() > 1.0:
		direction = direction.normalized()

	var current_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
	velocity.x = move_toward(velocity.x, direction.x * current_speed, 28.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * current_speed, 28.0 * delta)

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	move_and_slide()

	var moving := Vector2(velocity.x, velocity.z).length() > 0.7
	if moving:
		walk_clock += delta * (13.0 if current_speed > walk_speed else 9.0)
		if not first_person and direction.length() > 0.1:
			visual_root.look_at(global_position + direction, Vector3.UP)
	else:
		walk_clock = 0.0

	var swing := sin(walk_clock) * (0.55 if moving else 0.0)
	for index in range(leg_pivots.size()):
		leg_pivots[index].rotation.x = swing if index == 0 else -swing
	for index in range(arm_pivots.size()):
		arm_pivots[index].rotation.x = -swing * 0.7 if index == 0 else swing * 0.7
	visual_root.position.y = absf(sin(walk_clock * 2.0)) * 0.045 if moving else 0.0

func _update_camera() -> void:
	camera_pivot.rotation.y = yaw
	camera.rotation.x = pitch
	if first_person:
		camera.position = Vector3(0.0, 0.12, 0.0)
		visual_root.visible = false if is_instance_valid(visual_root) else false
	else:
		camera.position = Vector3(0.0, 1.0, 6.2)
		camera.rotation.x = pitch + 0.12
		if is_instance_valid(visual_root):
			visual_root.visible = true

func _build_character() -> void:
	visual_root = Node3D.new()
	visual_root.name = "CharacterVisual"
	add_child(visual_root)

	var coat := _material(Color("#287b83"))
	var dark_coat := _material(Color("#194c63"))
	var skin := _material(Color("#efc7a5"))
	var hair := _material(Color("#26364b"))
	var hair_light := _material(Color("#45627a"))
	var gold := _material(Color("#e9c77d"))
	var trousers := _material(Color("#35475f"))
	var boots := _material(Color("#202f43"))
	var cape := _material(Color("#d58a69"))

	_add_capsule(visual_root, 0.38, 1.0, Vector3(0, 1.02, 0), coat)
	_add_sphere(visual_root, 0.34, Vector3(0, 1.91, 0), skin)
	_add_sphere(visual_root, 0.365, Vector3(0, 2.03, 0.015), hair, Vector3(1.0, 0.72, 0.98))
	_add_box(visual_root, Vector3(0.42, 0.66, 0.07), Vector3(0, 1.12, -0.34), dark_coat)
	_add_box(visual_root, Vector3(0.12, 0.92, 0.08), Vector3(0.15, 1.16, -0.39), gold, Vector3(0, 0, -0.25))
	_add_capsule(visual_root, 0.10, 0.58, Vector3(0, 1.48, 0.28), cape, Vector3(0.18, 0, 0))

	for index in range(5):
		var bang := _add_cone(visual_root, 0.11, 0.42, Vector3(-0.22 + index * 0.11, 1.91, -0.27), hair if index % 2 == 0 else hair_light)
		bang.rotation.x = -0.25
	for side in [-1.0, 1.0]:
		_add_sphere(visual_root, 0.045, Vector3(side * 0.13, 1.92, -0.315), _material(Color("#263747")))
		_add_capsule(visual_root, 0.075, 0.42, Vector3(side * 0.29, 1.78, 0.02), hair)
		_add_sphere(visual_root, 0.12, Vector3(side * 0.34, 1.88, 0), skin)

		var arm_pivot := Node3D.new()
		arm_pivot.position = Vector3(side * 0.43, 1.48, 0)
		visual_root.add_child(arm_pivot)
		arm_pivots.append(arm_pivot)
		_add_capsule(arm_pivot, 0.14, 0.58, Vector3(0, -0.28, 0), coat)
		_add_sphere(arm_pivot, 0.13, Vector3(0, -0.61, 0), skin)
		_add_box(arm_pivot, Vector3(0.28, 0.1, 0.28), Vector3(0, -0.04, 0), gold)

		var leg_pivot := Node3D.new()
		leg_pivot.position = Vector3(side * 0.19, 0.65, 0)
		visual_root.add_child(leg_pivot)
		leg_pivots.append(leg_pivot)
		_add_capsule(leg_pivot, 0.16, 0.56, Vector3(0, -0.25, 0), trousers)
		_add_box(leg_pivot, Vector3(0.29, 0.2, 0.4), Vector3(0, -0.59, -0.07), boots)

	_add_sphere(visual_root, 0.13, Vector3(-0.48, 1.12, 0.12), _material(Color("#d6a45e")))

func _material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.82
	return result

func _add_capsule(parent: Node3D, radius: float, height: float, position: Vector3, material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation = rotation
	parent.add_child(instance)
	return instance

func _add_sphere(parent: Node3D, radius: float, position: Vector3, material: Material, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.scale = scale
	parent.add_child(instance)
	return instance

func _add_box(parent: Node3D, size: Vector3, position: Vector3, material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation = rotation
	parent.add_child(instance)
	return instance

func _add_cone(parent: Node3D, radius: float, height: float, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 7
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	return instance
