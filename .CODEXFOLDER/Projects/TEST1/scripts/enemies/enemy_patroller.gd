extends "res://.CODEXFOLDER/Projects/TEST1/scripts/enemies/enemy_base.gd"

@export var patrol_distance: float = 96.0
@export var move_speed: float = 48.0

var start_x: float
var direction: float = 1.0


func _ready() -> void:
	super()
	start_x = global_position.x


func _physics_process(delta: float) -> void:
	super(delta)

	if absf(global_position.x - start_x) >= patrol_distance:
		direction *= -1.0

	velocity.x = direction * move_speed
	move_and_slide()
	visual_root.scale.x = direction
	recover_hit_squash(delta)
