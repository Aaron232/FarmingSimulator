extends CharacterBody3D

signal stats_changed(health: int, max_health: int, ammo: int, max_ammo: int)
signal died

const PlayerProjectile3D := preload("res://.CODEXFOLDER/Projects/TEST1/scenes_3d/combat/player_projectile_3d.tscn")

@export_group("Movement")
@export var walk_speed: float = 7.0
@export var sprint_speed: float = 10.5
@export var acceleration: float = 32.0
@export var deceleration: float = 38.0
@export var air_control: float = 0.45

@export_group("Jump Shape")
@export var jump_height: float = 2.25
@export var jump_time_to_peak: float = 0.42
@export var jump_time_to_fall: float = 0.34
@export var max_fall_speed: float = 28.0

@export_group("Jump Feel")
@export var coyote_time: float = 0.10
@export var jump_buffer_time: float = 0.12
@export_range(0.0, 1.0, 0.05) var jump_cut_multiplier: float = 0.45

@export_group("Camera")
@export var mouse_sensitivity: float = 0.0025
@export var min_pitch: float = -0.68
@export var max_pitch: float = 0.45
@export var aim_distance: float = 80.0

@export_group("Shooting")
@export var fire_cooldown: float = 0.16
@export var max_ammo: int = 48
@export var projectile_container_path: NodePath = ^"../../Projectiles"

@export_group("Health")
@export var max_health: int = 6
@export var invulnerability_time: float = 0.7

@onready var yaw_root: Node3D = $YawRoot
@onready var pitch_root: Node3D = $YawRoot/PitchRoot
@onready var camera: Camera3D = $YawRoot/PitchRoot/SpringArm3D/Camera3D
@onready var visual_root: Node3D = $VisualRoot
@onready var body_mesh: MeshInstance3D = $VisualRoot/Body
@onready var muzzle: Marker3D = $YawRoot/PitchRoot/Muzzle

var respawn_position: Vector3 = Vector3.ZERO
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var fire_timer: float = 0.0
var invulnerability_timer: float = 0.0
var health: int = 6
var ammo: int = 48
var jump_velocity: float = 10.0
var jump_gravity: float = 24.0
var fall_gravity: float = 30.0
var yaw: float = 0.0
var pitch: float = -0.18
var visual_stretch: float = 1.0
var mouse_locked: bool = false


func _ready() -> void:
	add_to_group("codex_sandbox_player")
	recalculate_jump_values()
	health = max_health
	ammo = max_ammo
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	emit_stats_changed()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_MIDDLE:
		toggle_mouse_capture()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel"):
		release_mouse_capture()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion and mouse_locked:
		yaw -= event.relative.x * mouse_sensitivity
		pitch = clampf(pitch - event.relative.y * mouse_sensitivity, min_pitch, max_pitch)


func _physics_process(delta: float) -> void:
	update_jump_timers(delta)
	read_input(delta)
	update_camera_roots()
	apply_movement(delta)
	apply_gravity(delta)
	update_weapon(delta)
	move_and_slide()
	update_damage_contacts(delta)
	update_visuals(delta)


func set_respawn_position(position: Vector3) -> void:
	respawn_position = position


func respawn() -> void:
	global_position = respawn_position
	velocity = Vector3.ZERO
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	invulnerability_timer = 0.0
	health = max_health
	ammo = max_ammo
	emit_stats_changed()


func read_input(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		jump()

	if Input.is_action_just_released("jump") and velocity.y > 0.0:
		velocity.y *= jump_cut_multiplier
		visual_stretch = 0.90

	if Input.is_action_pressed("shoot") and fire_timer <= 0.0 and ammo > 0:
		shoot()
		ammo -= 1
		fire_timer = fire_cooldown
		emit_stats_changed()


func update_jump_timers(delta: float) -> void:
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)


func jump() -> void:
	velocity.y = jump_velocity
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	visual_stretch = 1.14


func update_camera_roots() -> void:
	yaw_root.rotation.y = yaw
	pitch_root.rotation.x = pitch


func toggle_mouse_capture() -> void:
	if mouse_locked:
		release_mouse_capture()
	else:
		capture_mouse()


func capture_mouse() -> void:
	mouse_locked = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func release_mouse_capture() -> void:
	mouse_locked = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func apply_movement(delta: float) -> void:
	var input_vector := Vector2.ZERO
	input_vector.x = Input.get_axis("move_left", "move_right")
	input_vector.y = float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S))
	input_vector = input_vector.limit_length(1.0)

	var forward := -yaw_root.global_transform.basis.z
	var right := yaw_root.global_transform.basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var target_velocity := Vector3.ZERO
	if input_vector != Vector2.ZERO:
		var target_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
		target_velocity = (right * input_vector.x + forward * input_vector.y).normalized() * target_speed

	var control := 1.0 if is_on_floor() else air_control
	var rate := acceleration if input_vector != Vector2.ZERO else deceleration
	velocity.x = move_toward(velocity.x, target_velocity.x, rate * control * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * control * delta)


func apply_gravity(delta: float) -> void:
	if is_on_floor() and velocity.y <= 0.0:
		velocity.y = -0.05
		return

	var gravity := jump_gravity if velocity.y > 0.0 else fall_gravity
	velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)


func update_weapon(delta: float) -> void:
	fire_timer = maxf(fire_timer - delta, 0.0)


func shoot() -> void:
	var projectile := PlayerProjectile3D.instantiate()
	var projectile_container := get_node_or_null(projectile_container_path)
	if projectile_container:
		projectile_container.add_child(projectile)
	else:
		get_tree().current_scene.add_child(projectile)

	projectile.call("fire", muzzle.global_position, get_aim_point())


func get_aim_point() -> Vector3:
	var viewport_center := get_viewport().get_visible_rect().size * 0.5
	var origin := camera.project_ray_origin(viewport_center)
	var direction := camera.project_ray_normal(viewport_center)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * aim_distance)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.has("position"):
		return hit.position
	return origin + direction * aim_distance


func update_damage_contacts(delta: float) -> void:
	invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)

	for index in get_slide_collision_count():
		var collision := get_slide_collision(index)
		var collider := collision.get_collider()
		if collider is Node and collider.is_in_group("codex_enemy"):
			take_damage(1)
			var push: Vector3 = global_position - collider.global_position
			push.y = 0.0
			if push.length_squared() == 0.0:
				push = Vector3.BACK
			velocity = push.normalized() * 7.0 + Vector3.UP * 5.0
			break


func take_damage(amount: int) -> void:
	if invulnerability_timer > 0.0:
		return

	health = max(health - amount, 0)
	invulnerability_timer = invulnerability_time
	emit_stats_changed()

	if health <= 0:
		died.emit()


func emit_stats_changed() -> void:
	stats_changed.emit(health, max_health, ammo, max_ammo)


func recalculate_jump_values() -> void:
	jump_time_to_peak = maxf(jump_time_to_peak, 0.01)
	jump_time_to_fall = maxf(jump_time_to_fall, 0.01)
	jump_velocity = (2.0 * jump_height) / jump_time_to_peak
	jump_gravity = (2.0 * jump_height) / pow(jump_time_to_peak, 2.0)
	fall_gravity = (2.0 * jump_height) / pow(jump_time_to_fall, 2.0)


func update_visuals(delta: float) -> void:
	visual_stretch = move_toward(visual_stretch, 1.0, delta * 8.0)
	visual_root.scale = Vector3(2.0 - visual_stretch, visual_stretch, 2.0 - visual_stretch)
	body_mesh.transparency = 0.32 if invulnerability_timer > 0.0 else 0.0
