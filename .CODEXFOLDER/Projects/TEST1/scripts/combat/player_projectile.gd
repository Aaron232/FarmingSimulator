extends Area2D

@export var speed: float = 640.0
@export var lifetime: float = 1.15
@export var damage: int = 1

var direction: Vector2 = Vector2.RIGHT
var elapsed_time: float = 0.0


func _ready() -> void:
	body_entered.connect(on_body_entered)
	area_entered.connect(on_area_entered)


func _physics_process(delta: float) -> void:
	elapsed_time += delta
	if elapsed_time >= lifetime:
		queue_free()
		return

	global_position += direction * speed * delta


func fire(start_position: Vector2, target_position: Vector2) -> void:
	global_position = start_position
	direction = (target_position - start_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	rotation = direction.angle()


func on_body_entered(body: Node2D) -> void:
	if body.is_in_group("codex_enemy") and body.has_method("take_damage"):
		body.call("take_damage", damage)
		queue_free()
	elif not body.is_in_group("codex_sandbox_player"):
		queue_free()


func on_area_entered(area: Area2D) -> void:
	if area.is_in_group("codex_enemy") and area.has_method("take_damage"):
		area.call("take_damage", damage)
		queue_free()
