extends "res://.CODEXFOLDER/Projects/TEST1/scripts/enemies/enemy_base.gd"

@export var scan_speed: float = 2.0

@onready var eye: Node2D = $VisualRoot/Eye

var elapsed_time: float = 0.0


func _physics_process(delta: float) -> void:
	super(delta)
	elapsed_time += delta
	eye.position.x = sin(elapsed_time * scan_speed) * 7.0
	move_and_slide()
	recover_hit_squash(delta)
