extends Area2D

signal reached

var completed: bool = false


func _ready() -> void:
	body_entered.connect(on_body_entered)


func on_body_entered(body: Node2D) -> void:
	if completed:
		return

	if body.is_in_group("codex_sandbox_player"):
		completed = true
		reached.emit()
