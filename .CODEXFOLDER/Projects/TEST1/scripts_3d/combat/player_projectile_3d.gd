extends Area3D

@export var speed: float = 34.0
@export var lifetime: float = 1.4
@export var damage: int = 1

var direction: Vector3 = Vector3.FORWARD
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


func fire(start_position: Vector3, target_position: Vector3) -> void:
	global_position = start_position
	direction = (target_position - start_position).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3.FORWARD
	look_at(global_position + direction, Vector3.UP)


func on_body_entered(body: Node3D) -> void:
	if body.is_in_group("codex_enemy") and body.has_method("take_damage"):
		body.call("take_damage", damage)
		queue_free()
	elif not body.is_in_group("codex_sandbox_player"):
		queue_free()


func on_area_entered(area: Area3D) -> void:
	if area.is_in_group("codex_enemy") and area.has_method("take_damage"):
		area.call("take_damage", damage)
		queue_free()
