extends Area2D

signal battle_requested(enemy_id: String, enemy_kinds: Array)

@export var enemy_id: String = "enemy"
@export var enemy_kinds: Array = ["SLIME"]
@export var cooldown_seconds: float = 3.0
@export var defeated: bool = false

var cooldown_remaining := 0.0
var player_inside := false
var drift_origin := Vector2.ZERO
var drift_phase := 0.0


func _ready() -> void:
	add_to_group("jrpg_enemy")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	drift_origin = position
	drift_phase = randf() * TAU
	if get_child_count() == 0:
		_build_visuals()
	_apply_defeated()


func _process(delta: float) -> void:
	if defeated:
		return
	cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	drift_phase += delta
	position = drift_origin + Vector2(sin(drift_phase) * 8.0, cos(drift_phase * 0.7) * 5.0)
	if player_inside and cooldown_remaining <= 0.0:
		_start_battle()


func start_cooldown() -> void:
	cooldown_remaining = cooldown_seconds


func set_defeated(value: bool) -> void:
	defeated = value
	_apply_defeated()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jrpg_player"):
		player_inside = true
		if cooldown_remaining <= 0.0 and not defeated:
			_start_battle()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("jrpg_player"):
		player_inside = false


func _start_battle() -> void:
	start_cooldown()
	battle_requested.emit(enemy_id, enemy_kinds)


func _apply_defeated() -> void:
	visible = not defeated
	monitoring = not defeated


func _build_visuals() -> void:
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 17.0
	collision.shape = shape
	add_child(collision)

	var body := ColorRect.new()
	body.position = Vector2(-17, -17)
	body.size = Vector2(34, 34)
	body.color = Color(0.9, 0.2, 0.24)
	add_child(body)

	var label := Label.new()
	label.position = Vector2(-48, 20)
	label.size = Vector2(96, 22)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = "ENEMY"
	add_child(label)
