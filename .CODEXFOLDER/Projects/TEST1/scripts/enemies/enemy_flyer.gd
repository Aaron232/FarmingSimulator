extends "res://.CODEXFOLDER/Projects/TEST1/scripts/enemies/enemy_base.gd"

const EnemyProjectile := preload("res://.CODEXFOLDER/Projects/TEST1/scenes/combat/enemy_projectile.tscn")

enum State { IDLE, HUNT, SEARCH }

@export var aggro_range: float = 250.0
@export var lose_aggro_after: float = 3.0
@export var move_speed: float = 90.0
@export var preferred_distance: float = 92.0
@export var fire_interval: float = 1.1
@export var projectile_container_path: NodePath = ^"../../Projectiles"

@onready var state_label: Label = $StateLabel
@onready var aggro_debug: Polygon2D = $AggroDebug
@onready var muzzle: Marker2D = $Muzzle

var state: State = State.IDLE
var player: Node2D
var out_of_range_timer: float = 0.0
var fire_timer: float = 0.0


func _ready() -> void:
	super()
	affected_by_gravity = false
	aggro_debug.polygon = make_circle_polygon(aggro_range, 48)
	update_state_label()


func _physics_process(delta: float) -> void:
	super(delta)
	find_player()
	update_state(delta)
	update_movement(delta)
	update_shooting(delta)
	update_debug()
	move_and_slide()
	recover_hit_squash(delta)


func find_player() -> void:
	if is_instance_valid(player):
		return

	var players := get_tree().get_nodes_in_group("codex_sandbox_player")
	if not players.is_empty():
		player = players[0]


func update_state(delta: float) -> void:
	if not is_instance_valid(player):
		set_state(State.IDLE)
		return

	var distance := global_position.distance_to(player.global_position)
	if distance <= aggro_range:
		out_of_range_timer = 0.0
		set_state(State.HUNT)
		return

	if state == State.HUNT or state == State.SEARCH:
		out_of_range_timer += delta
		set_state(State.SEARCH)
		if out_of_range_timer >= lose_aggro_after:
			set_state(State.IDLE)


func update_movement(delta: float) -> void:
	if not is_instance_valid(player):
		velocity = velocity.move_toward(Vector2.ZERO, move_speed * delta)
		return

	match state:
		State.IDLE:
			velocity = velocity.move_toward(Vector2.ZERO, move_speed * delta)
		State.HUNT:
			var to_player := player.global_position - global_position
			var target_velocity := to_player.normalized() * move_speed
			if to_player.length() < preferred_distance:
				target_velocity *= -0.35
			velocity = velocity.move_toward(target_velocity, move_speed * 4.0 * delta)
			visual_root.scale.x = 1.0 if to_player.x >= 0.0 else -1.0
		State.SEARCH:
			velocity = velocity.move_toward(Vector2.ZERO, move_speed * 0.75 * delta)


func update_shooting(delta: float) -> void:
	fire_timer = maxf(fire_timer - delta, 0.0)

	if state != State.HUNT or not is_instance_valid(player) or fire_timer > 0.0:
		return

	var projectile := EnemyProjectile.instantiate()
	var projectile_container := get_node_or_null(projectile_container_path)
	if projectile_container:
		projectile_container.add_child(projectile)
	else:
		get_tree().current_scene.add_child(projectile)

	projectile.call("fire", muzzle.global_position, player.global_position)
	fire_timer = fire_interval


func set_state(next_state: State) -> void:
	if state == next_state:
		return

	state = next_state
	update_state_label()


func update_state_label() -> void:
	if not state_label:
		return

	match state:
		State.IDLE:
			state_label.text = "IDLE"
		State.HUNT:
			state_label.text = "HUNT"
		State.SEARCH:
			state_label.text = "SEARCH"


func update_debug() -> void:
	if state == State.HUNT:
		aggro_debug.color = Color(1.0, 0.12, 0.08, 0.18)
	elif state == State.SEARCH:
		aggro_debug.color = Color(1.0, 0.68, 0.10, 0.14)
	else:
		aggro_debug.color = Color(1.0, 0.88, 0.10, 0.10)


func make_circle_polygon(radius: float, point_count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in point_count:
		var angle := TAU * float(index) / float(point_count)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points
