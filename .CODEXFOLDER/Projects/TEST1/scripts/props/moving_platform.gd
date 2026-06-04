extends AnimatableBody2D

@export var travel: Vector2 = Vector2(0.0, -86.0)
@export var speed: float = 1.6

var base_position: Vector2
var elapsed_time: float = 0.0


func _ready() -> void:
	base_position = position


func _physics_process(delta: float) -> void:
	elapsed_time += delta
	position = base_position + travel * ((sin(elapsed_time * speed) + 1.0) * 0.5)
