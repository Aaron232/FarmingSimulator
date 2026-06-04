extends CharacterBody2D

class_name Player

@export var speed: float = 200.0
var direction: Vector2

var playername: String = "Arsch"

@onready var progress_bar: ProgressBar = $ProgressBar

var health: int = 8
var max_health: int = 50

var inventory: Array = []

func hit(damage: int = 1):
	health -= damage
	print("Aua ", health)

func player_namelol(namelol: String):
	print(namelol, " ist scheiße.")

func a(g: int, e: int = 1):
	g += e
	print(g)

func _ready() -> void:
	print(playername, " ist geil.")
	player_namelol("Steven")
	a(5)
	a(10)
	a(55,55)
	#progress_bar.value = 8
	progress_bar.max_value = max_health
	progress_bar.value = health 

func _physics_process(delta: float) -> void:
	
	movement()
	move_and_slide()
	facedirection()
	interact()
	#print(health)

func movement():

	# X = links/rechts
	direction.x = Input.get_axis("Left", "Right")

	# Y = oben/unten
	direction.y = Input.get_axis("Up", "Down")
	
	if Input.is_action_just_pressed("Down"):
		health -= 1
	if Input.is_action_just_pressed("Up"):
		health += 1
	progress_bar.value = health 

	velocity = direction * speed

func facedirection():
	if Input.is_action_just_pressed("Right"):
		$RayCast2D.rotation_degrees = -90
		$Sprite2D.play("face_left")
		$Sprite2D.flip_h = true
		$Sprite2D.flip_v = false
	if Input.is_action_just_pressed("Left"):
		$RayCast2D.rotation_degrees = 90
		$Sprite2D.play("face_left")
		$Sprite2D.flip_v = false
		$Sprite2D.flip_h = false
	if Input.is_action_just_pressed("Up"):
		$RayCast2D.rotation_degrees = -180
		$Sprite2D.play("face_down")
		$Sprite2D.flip_v = true
		$Sprite2D.flip_h = false
	if Input.is_action_just_pressed("Down"):
		$RayCast2D.rotation_degrees = 0
		$Sprite2D.play("face_down")
		$Sprite2D.flip_v = false
		$Sprite2D.flip_h = false
func interact():
	var target = $RayCast2D.get_collider()
	if target is TillableField: 
		if Input.is_action_just_pressed("Untilled"):
			target.set_state(TillableField.FieldState.UNTILLED)
		elif Input.is_action_just_pressed("Tilled"):
			target.set_state(TillableField.FieldState.TILLED)
		elif Input.is_action_just_pressed("Watered"):
			target.set_state(TillableField.FieldState.WATERED)
		elif Input.is_action_just_pressed("Planted"):
			target.set_state(TillableField.FieldState.PLANTED)
		if "react" in target and Input.is_action_just_pressed("Interact"):
			target.react()
			
		if Input.is_action_just_pressed("Debug"):
			print(inventory)
			pass
			#if !target: return
			#target.spawn()
			#print(target)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is RigidBody2D:
		inventory.append(body)
		body.queue_free()
		print(body)
	pass # Replace with function body.
