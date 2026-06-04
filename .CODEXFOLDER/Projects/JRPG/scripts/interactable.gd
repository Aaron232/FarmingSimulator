extends Area2D

signal dialogue_requested(text: String)
signal shop_requested

@export var npc_name: String = "NPC"
@export var dialogue: String = "HELLO"
@export var is_shop: bool = false


func _ready() -> void:
	add_to_group("jrpg_interactable")
	if get_child_count() == 0:
		_build_visuals()


func interact() -> void:
	if is_shop:
		shop_requested.emit()
	else:
		dialogue_requested.emit(dialogue)


func _build_visuals() -> void:
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 24.0
	collision.shape = shape
	add_child(collision)

	var body := ColorRect.new()
	body.position = Vector2(-13, -28)
	body.size = Vector2(26, 40)
	body.color = Color(0.9, 0.72, 0.25)
	add_child(body)

	var head := ColorRect.new()
	head.position = Vector2(-10, -43)
	head.size = Vector2(20, 18)
	head.color = Color(1.0, 0.82, 0.58)
	add_child(head)

	var label := Label.new()
	label.position = Vector2(-52, 16)
	label.size = Vector2(104, 22)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = npc_name
	add_child(label)
