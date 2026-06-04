extends "res://.CODEXFOLDER/Projects/TEST1/scripts_3d/enemies/enemy_base_3d.gd"

@export var scan_speed: float = 2.2

@onready var eye: MeshInstance3D = $VisualRoot/Eye

var elapsed_time: float = 0.0


func _physics_process(delta: float) -> void:
	super(delta)
	elapsed_time += delta
	eye.position.x = sin(elapsed_time * scan_speed) * 0.28
	move_and_slide()
	recover_hit_squash(delta)
