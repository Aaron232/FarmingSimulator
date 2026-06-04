extends "res://.CODEXFOLDER/Projects/TEST1/scripts/enemies/enemy_base.gd"

@export var hop_interval: float = 1.25
@export var hop_velocity: Vector2 = Vector2(95.0, -330.0)
@export var patrol_distance: float = 130.0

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
		velocity = Vector2(hop_velocity.x * direction, hop_velocity.y)
		hop_timer = hop_interval

	move_and_slide()
	visual_root.scale.x = direction
	recover_hit_squash(delta)
