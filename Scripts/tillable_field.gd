extends Node2D
class_name TillableField

enum FieldState {
	UNTILLED,
	TILLED,
	WATERED,
	PLANTED
}

@export var current_state: FieldState = FieldState.UNTILLED
@export var crop_item_scene: PackedScene
@export var min_drop_amount: int = 1
@export var max_drop_amount: int = 5

@export var ding: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func react():
	#print("Bitte bitte hören Sie damit auf, danke.")
	pass
	
func update_state():
	match current_state:
		FieldState.UNTILLED:
			$Sprite2D.modulate = Color(0,0,0,0)
			print("Ich bin", current_state)
		FieldState.TILLED:
			$Sprite2D.modulate = Color.BROWN
			print("Ich bin", current_state)
		FieldState.WATERED:
			$Sprite2D.modulate = Color.AQUA
			print("Ich bin", current_state)
		FieldState.PLANTED:
			$Sprite2D.modulate = Color.BLUE_VIOLET
			print("Ich bin", current_state)
			
func set_state(new_state: FieldState) -> void:
	current_state = new_state
	update_state()
	
	if new_state == FieldState.WATERED:
		$Timer.start()
		
	if new_state == FieldState.PLANTED:
		$Timer.start(1)

func _on_timer_timeout() -> void:
	if current_state == FieldState.PLANTED:
		random()
	set_state(FieldState.TILLED)
	print("Hallo :3 Ich bin fedischh")
	
func spawn():
	var item = ding.instantiate()
	var parent = get_parent()
	parent.add_child(item)
	item.position = self.position - Vector2(0, -50)
	print("Is it working? ;-;")
	
func random():
	for i in randi_range(min_drop_amount,max_drop_amount):
		spawn()
		#print(i)
