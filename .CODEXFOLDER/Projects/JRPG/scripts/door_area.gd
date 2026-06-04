extends Area2D

@export var target_scene: String = "overworld"
@export var label_text: String = "DOOR"
@export var return_offset: Vector2 = Vector2(0, 42)

var locked := false


func _ready() -> void:
	add_to_group("jrpg_door")
	body_entered.connect(_on_body_entered)
	if get_child_count() == 0:
		_build_visuals()


func _on_body_entered(body: Node2D) -> void:
	if locked or not body.is_in_group("jrpg_player"):
		return
	locked = true
	get_parent().call_deferred("request_door", self)


func unlock() -> void:
	locked = false


func _build_visuals() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(54, 28)
	collision.shape = shape
	add_child(collision)

	var rect := ColorRect.new()
	rect.position = Vector2(-27, -14)
	rect.size = Vector2(54, 28)
	rect.color = Color(0.95, 0.82, 0.25, 0.78)
	add_child(rect)

	var label := Label.new()
	label.position = Vector2(-34, -42)
	label.size = Vector2(72, 24)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = label_text
	add_child(label)
