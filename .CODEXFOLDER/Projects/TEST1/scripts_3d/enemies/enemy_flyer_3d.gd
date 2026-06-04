extends "res://.CODEXFOLDER/Projects/TEST1/scripts_3d/enemies/enemy_base_3d.gd"

const EnemyProjectile3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/combat/enemy_projectile_3d.tscn")

enum State { IDLE, HUNT, SEARCH }

@export var aggro_range: float = 18.0
@export var lose_aggro_after: float = 3.0
@export var move_speed: float = 4.0
@export var preferred_distance: float = 7.0
@export var fire_interval: float = 1.15
@export var projectile_container_path: NodePath = ^"../../Projectiles"

@onready var muzzle: Marker3D = $Muzzle
@onready var state_marker: MeshInstance3D = $VisualRoot/StateMarker

var state: State = State.IDLE
var player: Node3D
var out_of_range_timer: float = 0.0
var fire_timer: float = 0.0


func _ready() -> void:
	super()
	affected_by_gravity = false


func _physics_process(delta: float) -> void:
	super(delta)
	find_player()
	update_state(delta)
	update_movement(delta)
	update_shooting(delta)
	update_state_color()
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
		state = State.IDLE
		return

	var distance := global_position.distance_to(player.global_position)
	if distance <= aggro_range:
		out_of_range_timer = 0.0
		state = State.HUNT
		return

	if state == State.HUNT or state == State.SEARCH:
		out_of_range_timer += delta
		state = State.SEARCH
		if out_of_range_timer >= lose_aggro_after:
			state = State.IDLE


func update_movement(delta: float) -> void:
	if not is_instance_valid(player):
		velocity = velocity.move_toward(Vector3.ZERO, move_speed * delta)
		return

	match state:
		State.IDLE:
			velocity = velocity.move_toward(Vector3.ZERO, move_speed * delta)
		State.HUNT:
			var to_player := player.global_position - global_position
			var target_velocity := to_player.normalized() * move_speed
			if to_player.length() < preferred_distance:
				target_velocity *= -0.35
			velocity = velocity.move_toward(target_velocity, move_speed * 4.0 * delta)
			look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
		State.SEARCH:
			velocity = velocity.move_toward(Vector3.ZERO, move_speed * 0.75 * delta)


func update_shooting(delta: float) -> void:
	fire_timer = maxf(fire_timer - delta, 0.0)
	if state != State.HUNT or not is_instance_valid(player) or fire_timer > 0.0:
		return

	var projectile := EnemyProjectile3D.instantiate()
	var projectile_container := get_node_or_null(projectile_container_path)
	if projectile_container:
		projectile_container.add_child(projectile)
	else:
		get_tree().current_scene.add_child(projectile)

	projectile.call("fire", muzzle.global_position, player.global_position + Vector3.UP)
	fire_timer = fire_interval


func update_state_color() -> void:
	match state:
		State.IDLE:
			state_marker.transparency = 0.65
		State.HUNT:
			state_marker.transparency = 0.05
		State.SEARCH:
			state_marker.transparency = 0.35
