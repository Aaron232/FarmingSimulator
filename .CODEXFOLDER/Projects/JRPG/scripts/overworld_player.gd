extends CharacterBody2D

signal interact_pressed

@export var speed: float = 165.0


func _ready() -> void:
	add_to_group("jrpg_player")
	if get_child_count() == 0:
		_build_visuals()


func _physics_process(_delta: float) -> void:
	var input := Vector2.ZERO
	input.x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	input.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	velocity = input.normalized() * speed
	move_and_slide()

	if Input.is_key_pressed(KEY_E) or Input.is_action_just_pressed("ui_accept"):
		interact_pressed.emit()


func _build_visuals() -> void:
	var body := Polygon2D.new()
	body.name = "Body"
	body.polygon = PackedVector2Array([Vector2(0, -16), Vector2(12, -5), Vector2(9, 15), Vector2(-9, 15), Vector2(-12, -5)])
	body.color = Color(0.2, 0.55, 1.0)
	add_child(body)

	var face := Polygon2D.new()
	face.name = "Face"
	face.polygon = PackedVector2Array([Vector2(-5, -7), Vector2(5, -7), Vector2(5, 2), Vector2(-5, 2)])
	face.color = Color(1.0, 0.86, 0.62)
	add_child(face)

	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := CircleShape2D.new()
	shape.radius = 11.0
	collision.shape = shape
	add_child(collision)
