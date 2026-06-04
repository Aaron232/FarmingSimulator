extends Node2D

@export var fall_reset_y: float = 520.0

@onready var player: CharacterBody2D = $Actors/SandboxPlayer
@onready var spawn_point: Marker2D = $Markers/SpawnPoint
@onready var camera: Camera2D = $Actors/SandboxPlayer/Camera2D
@onready var goal: Area2D = $Goal
@onready var life_label: Label = $HUD/StatsPanel/LifeLabel
@onready var ammo_label: Label = $HUD/StatsPanel/AmmoLabel
@onready var timer_label: Label = $HUD/StatsPanel/TimerLabel
@onready var completion_panel: Panel = $HUD/CompletionPanel
@onready var completion_label: Label = $HUD/CompletionPanel/CompletionLabel

var elapsed_time: float = 0.0
var timer_running: bool = true


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.055, 0.065, 0.082))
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
	camera.make_current()
	completion_panel.hide()


func _physics_process(delta: float) -> void:
	if Input.is_key_pressed(KEY_R):
		reload_stage()
		return

	if timer_running:
		elapsed_time += delta
		timer_label.text = "Time: %s" % format_time(elapsed_time)

	if player.global_position.y > fall_reset_y and player.has_method("respawn"):
		player.call("respawn")


func update_player_stats(health: int, max_health: int, ammo: int, max_ammo: int) -> void:
	life_label.text = "Life: %d/%d" % [health, max_health]
	ammo_label.text = "Bullets: %d/%d" % [ammo, max_ammo]


func complete_stage() -> void:
	timer_running = false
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
