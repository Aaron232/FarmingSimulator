extends CharacterBody2D

@export var max_health: int = 2
@export var gravity: float = 1200.0
@export var affected_by_gravity: bool = true
@export var flash_time: float = 0.08

@onready var visual_root: Node2D = $VisualRoot
@onready var body: Sprite2D = $VisualRoot/Body

var health: int
var flash_timer: float = 0.0
var base_modulate: Color = Color.WHITE


func _ready() -> void:
	add_to_group("codex_enemy")
	health = max_health
	base_modulate = body.modulate


func _physics_process(delta: float) -> void:
	if affected_by_gravity and not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 720.0)

	if flash_timer > 0.0:
		flash_timer = maxf(flash_timer - delta, 0.0)
		body.modulate = Color(1.0, 0.95, 0.72)
	else:
		body.modulate = base_modulate


func take_damage(amount: int) -> void:
	health -= amount
	flash_timer = flash_time
	visual_root.scale = Vector2(signf(visual_root.scale.x) * 1.18, 0.86)

	if health <= 0:
		queue_free()


func recover_hit_squash(delta: float) -> void:
	var facing := signf(visual_root.scale.x)
	if facing == 0.0:
		facing = 1.0
	visual_root.scale.x = move_toward(absf(visual_root.scale.x), 1.0, delta * 8.0) * facing
	visual_root.scale.y = move_toward(visual_root.scale.y, 1.0, delta * 8.0)
