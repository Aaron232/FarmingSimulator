extends CharacterBody2D

class_name Player

@export var speed: float = 200.0
var direction: Vector2

var playername: String = "Arsch"

@onready var progress_bar: ProgressBar = $ProgressBar

var health: int = 8
var max_health: int = 50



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
	var target = $RayCast2D.get_collider()
	print(target)
	movement()
	move_and_slide()
	facedirection()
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
		self.rotation_degrees = -90
		
	if Input.is_action_just_pressed("Left"):
		self.rotation_degrees = 90
		
	if Input.is_action_just_pressed("Up"):
		self.rotation_degrees = -180
		
	if Input.is_action_just_pressed("Down"):
		self.rotation_degrees = 0
