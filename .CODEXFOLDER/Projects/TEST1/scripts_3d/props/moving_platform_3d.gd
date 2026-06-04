extends AnimatableBody3D

@export var travel: Vector3 = Vector3(0.0, 2.8, 0.0)
@export var speed: float = 1.35

var base_position: Vector3
var elapsed_time: float = 0.0


func _ready() -> void:
	base_position = position


func _physics_process(delta: float) -> void:
	elapsed_time += delta
	position = base_position + travel * ((sin(elapsed_time * speed) + 1.0) * 0.5)
