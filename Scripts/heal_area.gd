extends Area2D

@export var heal_per_second: int = 15

var player_inside = null

func _process(delta):

	if player_inside:
		player_inside.heal(heal_per_second * delta)

func _on_body_entered(body):

	if body.is_in_group("Player"):
		player_inside = body

func _on_body_exited(body):

	if body == player_inside:
		player_inside = null
