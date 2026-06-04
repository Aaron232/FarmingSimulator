extends Node3D

const EnemyFlyer3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/enemies/enemy_flyer_3d.tscn")
const EnemyHopper3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/enemies/enemy_hopper_3d.tscn")
const EnemyPatroller3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/enemies/enemy_patroller_3d.tscn")
const EnemyTurret3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/enemies/enemy_turret_3d.tscn")
const MovingPlatform3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/props/moving_platform_3d.tscn")
const RespawnHazard3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/props/respawn_hazard_3d.tscn")

@export var fall_reset_y: float = -18.0

@onready var player: CharacterBody3D = $Actors/SandboxPlayer3D
@onready var spawn_point: Marker3D = $Markers/SpawnPoint
@onready var goal: Area3D = $Goal
@onready var terrain: Node3D = $Terrain
@onready var actors: Node3D = $Actors
@onready var hazards: Node3D = $Hazards
@onready var life_label: Label = $HUD/StatsPanel/VBoxContainer/LifeLabel
@onready var ammo_label: Label = $HUD/StatsPanel/VBoxContainer/AmmoLabel
@onready var timer_label: Label = $HUD/StatsPanel/VBoxContainer/TimerLabel
@onready var completion_panel: PanelContainer = $HUD/CompletionPanel
@onready var completion_label: Label = $HUD/CompletionPanel/CompletionLabel

var elapsed_time: float = 0.0
var timer_running: bool = true


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.045, 0.052, 0.064))
	build_course()
	player.global_position = spawn_point.global_position
	if player.has_method("set_respawn_position"):
		player.call("set_respawn_position", spawn_point.global_position)
	if player.has_signal("stats_changed"):
		player.stats_changed.connect(update_player_stats)
		update_player_stats(player.health, player.max_health, player.ammo, player.max_ammo)
	if player.has_signal("died"):
		player.died.connect(reload_stage)
	if goal.has_signal("reached"):
		goal.reached.connect(complete_stage)
	completion_panel.hide()


func _physics_process(delta: float) -> void:
	if Input.is_key_pressed(KEY_R):
		reload_stage()
		return

	if timer_running:
		elapsed_time += delta
		timer_label.text = "Time: %s" % format_time(elapsed_time)

	if player.global_position.y < fall_reset_y and player.has_method("respawn"):
		player.call("respawn")


func update_player_stats(health: int, max_health: int, ammo: int, max_ammo: int) -> void:
	life_label.text = "Life: %d/%d" % [health, max_health]
	ammo_label.text = "Bullets: %d/%d" % [ammo, max_ammo]


func complete_stage() -> void:
	timer_running = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	completion_label.text = "Complete in %s\nPress R to reload the stage" % format_time(elapsed_time)
	completion_panel.show()


func reload_stage() -> void:
	get_tree().reload_current_scene()


func format_time(time_seconds: float) -> String:
	var total_centiseconds := int(round(time_seconds * 100.0))
	var minutes := total_centiseconds / 6000
	var seconds := (total_centiseconds / 100) % 60
	var centiseconds := total_centiseconds % 100
	return "%02d:%02d.%02d" % [minutes, seconds, centiseconds]


func build_course() -> void:
	create_platform("Runway", Vector3(0, -0.25, 0), Vector3(18, 0.5, 7), Color(0.24, 0.28, 0.33))
	create_platform("JumpHeightMarker", Vector3(7.5, 2.25, -3.2), Vector3(0.2, 4.5, 0.2), Color(0.55, 0.82, 1.0))
	create_platform("ShortHopTarget", Vector3(15, 1.0, 0), Vector3(5, 0.5, 5), Color(0.28, 0.42, 0.36))
	create_platform("CoyoteGapLanding", Vector3(24, 0.55, 0), Vector3(5.2, 0.5, 5), Color(0.32, 0.38, 0.46))
	create_platform("BufferLanding", Vector3(31, -0.25, 0), Vector3(5.2, 0.5, 5), Color(0.27, 0.32, 0.4))
	create_platform("RaisedCombatFloor", Vector3(41, 0.65, 0), Vector3(12, 0.5, 8), Color(0.28, 0.28, 0.34))
	create_platform("UpperEnemyDeck", Vector3(50, 2.35, -1.6), Vector3(7, 0.45, 4), Color(0.34, 0.30, 0.38))
	create_platform("GoalDeck", Vector3(67, 1.2, 0), Vector3(8, 0.5, 7), Color(0.24, 0.37, 0.31))

	create_ramp("RampUp", Vector3(35.3, 0.15, 0), Vector3(6, 0.45, 6), deg_to_rad(12.5), Color(0.32, 0.38, 0.46))
	create_ramp("RampDown", Vector3(55.5, 1.65, 0), Vector3(7, 0.45, 5), deg_to_rad(-13.0), Color(0.32, 0.38, 0.46))

	for index in 5:
		create_platform(
			"Step%d" % index,
			Vector3(58.0 + index * 1.55, 0.1 + index * 0.34, 2.6),
			Vector3(1.25, 0.5, 2.1),
			Color(0.26, 0.36, 0.42)
		)

	create_backstop("StartBackstop", Vector3(-9.2, 1.5, 0), Vector3(0.4, 3.0, 7.0))
	create_hazard(Vector3(19.4, -0.1, 0), Vector3(4.2, 0.35, 4.8))
	create_hazard(Vector3(28.0, -0.8, 0), Vector3(3.8, 0.35, 4.8))
	create_moving_platform(Vector3(59, 1.3, -2.8))

	create_enemy(EnemyPatroller3D, Vector3(42, 1.05, -2.4))
	create_enemy(EnemyHopper3D, Vector3(45.5, 1.05, 2.2))
	create_enemy(EnemyTurret3D, Vector3(50, 2.75, -1.6))
	create_enemy(EnemyFlyer3D, Vector3(54, 5.2, 0.6))

	goal.global_position = Vector3(69.0, 1.45, 0.0)


func create_platform(platform_name: String, platform_position: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = platform_name
	body.position = platform_position
	body.collision_layer = 1
	body.collision_mask = 0
	terrain.add_child(body)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = make_material(color)
	body.add_child(mesh_instance)
	return body


func create_ramp(platform_name: String, platform_position: Vector3, size: Vector3, angle: float, color: Color) -> StaticBody3D:
	var body := create_platform(platform_name, platform_position, size, color)
	body.rotation.z = angle
	return body


func create_backstop(platform_name: String, platform_position: Vector3, size: Vector3) -> void:
	create_platform(platform_name, platform_position, size, Color(0.18, 0.2, 0.24))


func create_hazard(hazard_position: Vector3, hazard_size: Vector3) -> void:
	var hazard := RespawnHazard3D.instantiate()
	hazard.position = hazard_position
	hazards.add_child(hazard)
	hazard.scale = hazard_size / Vector3(5, 0.35, 3)


func create_moving_platform(platform_position: Vector3) -> void:
	var platform := MovingPlatform3D.instantiate()
	platform.position = platform_position
	platform.travel = Vector3(0.0, 3.0, 0.0)
	platform.speed = 1.1
	terrain.add_child(platform)


func create_enemy(enemy_scene: PackedScene, enemy_position: Vector3) -> void:
	var enemy := enemy_scene.instantiate()
	enemy.position = enemy_position
	actors.add_child(enemy)


func make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material
