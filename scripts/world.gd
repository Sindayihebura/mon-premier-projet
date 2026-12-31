extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")

var player: CharacterBody3D
var mission_label: Label
var rescued := false

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_village()
	_build_player()
	_build_hud()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.68)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	return mat

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	add_child(ground)
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(90, 90)
	var surface := MeshInstance3D.new()
	surface.mesh = mesh
	surface.material_override = _material(Color(0.34, 0.43, 0.27))
	ground.add_child(surface)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(90, 0.5, 90)
	shape.shape = box
	shape.position.y = -0.25
	ground.add_child(shape)

	# Simple distant hills keep the scene light enough for entry-level devices.
	for i in range(9):
		var hill := MeshInstance3D.new()
		var hill_mesh := SphereMesh.new()
		hill_mesh.radius = 8.0 + float(i % 3) * 2.0
		hill_mesh.height = 8.0
		hill.mesh = hill_mesh
		hill.position = Vector3(-38.0 + i * 9.5, 2.0, -34.0 - float(i % 2) * 7.0)
		hill.scale = Vector3(1.8, 0.75, 1.2)
		hill.material_override = _material(Color(0.22, 0.34, 0.22))
		add_child(hill)

func _build_village() -> void:
	var house_colors := [Color(0.55, 0.31, 0.18), Color(0.62, 0.42, 0.25), Color(0.48, 0.29, 0.19)]
	var positions := [Vector3(-9, 1.2, -8), Vector3(8, 1.2, -12), Vector3(13, 1.2, 3), Vector3(-13, 1.2, 7)]
	for i in range(positions.size()):
		var house := Node3D.new()
		house.position = positions[i]
		add_child(house)
		_box(house, Vector3(5, 2.4, 4), Vector3.ZERO, house_colors[i % house_colors.size()])
		var roof := _box(house, Vector3(5.8, 0.35, 4.8), Vector3(0, 1.35, 0), Color(0.25, 0.20, 0.16))
		roof.rotation.z = 0.08
		_box(house, Vector3(1.0, 1.5, 0.12), Vector3(0, -0.45, 2.06), Color(0.18, 0.12, 0.08))

	# Civilian meeting point.
	var marker := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.7
	cylinder.bottom_radius = 0.7
	cylinder.height = 0.12
	marker.mesh = cylinder
	marker.position = Vector3(0, 0.08, -3)
	marker.material_override = _material(Color(0.92, 0.72, 0.18))
	marker.name = "RescueMarker"
	add_child(marker)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 10)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := Control.new()
	hud.set_script(HUD_SCRIPT)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(hud)
	hud.interact_pressed.connect(_try_rescue)
	mission_label = hud.get_node("MissionLabel")
	mission_label.text = "MISSION 01 — REJOINDRE LE POINT DE SECOURS"

func _try_rescue() -> void:
	if rescued:
		mission_label.text = "MISSION ACCOMPLIE — CIVIL ACCOMPAGNÉ"
		return
	if player.global_position.distance_to(Vector3(0, 0, -3)) <= 5.0:
		rescued = true
		mission_label.text = "CIVIL RETROUVÉ — RETOURNEZ AU POINT DE DÉPART"
	else:
		mission_label.text = "APPROCHEZ-VOUS DU POINT DE SECOURS"
