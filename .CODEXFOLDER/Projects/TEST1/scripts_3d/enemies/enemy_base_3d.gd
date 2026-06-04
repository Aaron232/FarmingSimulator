extends CharacterBody3D

@export var max_health: int = 2
@export var gravity: float = 28.0
@export var affected_by_gravity: bool = true
@export var flash_time: float = 0.08

@onready var visual_root: Node3D = $VisualRoot
@onready var body: MeshInstance3D = $VisualRoot/Body

var health: int
var flash_timer: float = 0.0
var body_material: StandardMaterial3D
var base_color: Color = Color.WHITE


func _ready() -> void:
	add_to_group("codex_enemy")
	health = max_health
	if body.material_override is StandardMaterial3D:
		body_material = body.material_override
		base_color = body_material.albedo_color


func _physics_process(delta: float) -> void:
	if affected_by_gravity and not is_on_floor():
		velocity.y = maxf(velocity.y - gravity * delta, -28.0)

	if flash_timer > 0.0:
		flash_timer = maxf(flash_timer - delta, 0.0)
		if body_material:
			body_material.albedo_color = Color(1.0, 0.92, 0.55)
	elif body_material:
		body_material.albedo_color = base_color


func take_damage(amount: int) -> void:
	health -= amount
	flash_timer = flash_time
	visual_root.scale = Vector3(1.18, 0.86, 1.18)

	if health <= 0:
		queue_free()


func recover_hit_squash(delta: float) -> void:
	visual_root.scale.x = move_toward(visual_root.scale.x, 1.0, delta * 8.0)
	visual_root.scale.y = move_toward(visual_root.scale.y, 1.0, delta * 8.0)
	visual_root.scale.z = move_toward(visual_root.scale.z, 1.0, delta * 8.0)
