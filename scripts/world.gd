extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")

func _ready() -> void:
	_create_environment()
	_create_ground()
	_create_landmarks()
	_create_player()
	_create_hud()

func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#477c9c")
	sky_material.sky_horizon_color = Color("#c5d9d0")
	sky_material.ground_bottom_color = Color("#394e4b")
	sky_material.ground_horizon_color = Color("#9fb9aa")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

func _create_ground() -> void:
	var ground_body := StaticBody3D.new()
	ground_body.name = "Ground"
	add_child(ground_body)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(320, 1, 320)
	collision.shape = shape
	collision.position.y = -0.5
	ground_body.add_child(collision)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(320, 320)
	ground.mesh = plane
	ground.position.y = -0.12
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color("#729b70")
	grass.roughness = 1.0
	ground.material_override = grass
	ground_body.add_child(ground)

	var water := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 15.0
	water_mesh.bottom_radius = 15.0
	water_mesh.height = 0.12
	water_mesh.radial_segments = 64
	water.mesh = water_mesh
	water.position = Vector3(-19, 0.02, -13)
	var water_material := StandardMaterial3D.new()
	water_material.albedo_color = Color("#55b6c4")
	water_material.metallic = 0.18
	water_material.roughness = 0.22
	water.material_override = water_material
	add_child(water)

func _create_landmarks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 84127
	for index in range(90):
		var x := rng.randf_range(-68.0, 68.0)
		var z := rng.randf_range(-68.0, 68.0)
		if Vector2(x + 19.0, z + 13.0).length() < 19.0:
			continue
		_create_tree(Vector3(x, 0, z), rng.randf_range(0.7, 1.35))

	for index in range(22):
		var x := rng.randf_range(-55.0, 55.0)
		var z := rng.randf_range(-55.0, 55.0)
		_create_rock(Vector3(x, 0, z), rng.randf_range(0.45, 1.3))

	for index in range(16):
		var angle := TAU * float(index) / 16.0
		var radius := 88.0
		var height := rng.randf_range(18.0, 34.0)
		var mountain := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = rng.randf_range(8.0, 14.0)
		cone.height = height
		cone.radial_segments = 7
		mountain.mesh = cone
		mountain.position = Vector3(cos(angle) * radius, height * 0.5 - 2.0, sin(angle) * radius)
		mountain.material_override = _material(Color("#819b9a") if index % 2 == 0 else Color("#718c91"))
		add_child(mountain)

	_create_arch(Vector3(0, 0, -18))
	_create_floating_island(Vector3(-28, 24, -35), 1.5)
	_create_floating_island(Vector3(25, 31, -46), 1.1)
	_create_floating_island(Vector3(44, 21, 13), 0.85)

func _create_tree(at: Vector3, scale_value: float) -> void:
	var tree := Node3D.new()
	tree.position = at
	tree.scale = Vector3.ONE * scale_value
	add_child(tree)

	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.2
	trunk_mesh.bottom_radius = 0.34
	trunk_mesh.height = 2.4
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.2
	trunk.material_override = _material(Color("#76533e"))
	tree.add_child(trunk)

	for layer in range(3):
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.05 - layer * 0.13
		crown_mesh.height = crown_mesh.radius * 1.7
		crown.mesh = crown_mesh
		crown.position.y = 2.15 + layer * 0.58
		crown.scale = Vector3(1.0, 0.9, 1.0)
		crown.material_override = _material(Color("#3d866a") if layer != 1 else Color("#579b78"))
		tree.add_child(crown)

func _create_rock(at: Vector3, size_value: float) -> void:
	var rock := MeshInstance3D.new()
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = size_value
	rock_mesh.height = size_value * 1.3
	rock.mesh = rock_mesh
	rock.position = at + Vector3(0, size_value * 0.4, 0)
	rock.scale = Vector3(1.1, 0.8, 0.9)
	rock.rotation = Vector3(randf(), randf(), randf())
	rock.material_override = _material(Color("#849397"))
	add_child(rock)

func _create_arch(at: Vector3) -> void:
	var arch := Node3D.new()
	arch.position = at
	add_child(arch)
	_add_box(arch, Vector3(1.3, 7.0, 1.5), Vector3(-3.5, 3.5, 0), Color("#c4b18e"))
	_add_box(arch, Vector3(1.3, 7.0, 1.5), Vector3(3.5, 3.5, 0), Color("#c4b18e"))
	_add_box(arch, Vector3(8.2, 1.4, 1.7), Vector3(0, 7.0, 0), Color("#d0bf9d"))
	_add_box(arch, Vector3(5.5, 0.35, 1.8), Vector3(0, 5.6, 0.1), Color("#7fbea1"))

func _create_floating_island(at: Vector3, scale_value: float) -> void:
	var island := Node3D.new()
	island.position = at
	island.scale = Vector3.ONE * scale_value
	add_child(island)
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 4.0
	base_mesh.bottom_radius = 1.2
	base_mesh.height = 2.2
	base_mesh.radial_segments = 7
	base.mesh = base_mesh
	base.material_override = _material(Color("#567e69"))
	island.add_child(base)
	var top := MeshInstance3D.new()
	var top_mesh := CylinderMesh.new()
	top_mesh.top_radius = 4.0
	top_mesh.bottom_radius = 4.0
	top_mesh.height = 0.16
	top_mesh.radial_segments = 7
	top.mesh = top_mesh
	top.position.y = 1.1
	top.material_override = _material(Color("#91bd7b"))
	island.add_child(top)

func _create_player() -> void:
	var player := PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.2, 7)
	add_child(player)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var title := Label.new()
	title.text = "WORLDIA   /   YILDIZ ÇAYIRI"
	title.position = Vector2(24, 22)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#e8fff5"))
	layer.add_child(title)

	var controls := Label.new()
	controls.text = "WASD: Hareket   •   SHIFT: Koş   •   SPACE: Zıpla   •   C: Kamera   •   ESC: Fareyi bırak"
	controls.position = Vector2(24, 54)
	controls.add_theme_font_size_override("font_size", 13)
	controls.add_theme_color_override("font_color", Color("#e3edf0"))
	layer.add_child(controls)

	var note := Label.new()
	note.text = "ÖN ALFA 0.2  |  İlk keşif bölgesi"
	note.position = Vector2(24, 84)
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", Color("#a7f0d6"))
	layer.add_child(note)

func _add_box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	instance.mesh = box
	instance.position = at
	instance.material_override = _material(color)
	parent.add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.9
	return result
