extends Area2D


func _ready() -> void:
	body_entered.connect(on_body_entered)


func on_body_entered(body: Node2D) -> void:
	if body.is_in_group("codex_sandbox_player") and body.has_method("respawn"):
		body.call("respawn")
