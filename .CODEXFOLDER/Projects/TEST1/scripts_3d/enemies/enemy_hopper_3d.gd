extends "res://.CODEXFOLDER/Projects/TEST1/scripts_3d/enemies/enemy_base_3d.gd"

@export var hop_interval: float = 1.25
@export var hop_velocity: Vector3 = Vector3(4.0, 8.0, 0.0)
@export var patrol_distance: float = 9.0

var hop_timer: float = 0.0
var start_x: float
var direction: float = 1.0


func _ready() -> void:
	super()
	start_x = global_position.x
	hop_timer = hop_interval * 0.5


func _physics_process(delta: float) -> void:
	super(delta)
	hop_timer -= delta

	if absf(global_position.x - start_x) >= patrol_distance:
		direction *= -1.0

	if is_on_floor() and hop_timer <= 0.0:
		velocity = Vector3(hop_velocity.x * direction, hop_velocity.y, hop_velocity.z)
		hop_timer = hop_interval

	move_and_slide()
	recover_hit_squash(delta)
