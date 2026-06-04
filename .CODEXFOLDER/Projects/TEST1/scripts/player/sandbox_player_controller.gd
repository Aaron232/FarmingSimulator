extends CharacterBody2D

signal stats_changed(health: int, max_health: int, ammo: int, max_ammo: int)
signal died

const PlayerProjectile := preload("res://.CODEXFOLDER/Projects/TEST1/scenes/combat/player_projectile.tscn")
const PLAYER_IDLE := preload("res://.CODEXFOLDER/Projects/TEST1/assets/kenney/new-platformer-pack/Sprites/Characters/Default/character_green_idle.png")
const PLAYER_JUMP := preload("res://.CODEXFOLDER/Projects/TEST1/assets/kenney/new-platformer-pack/Sprites/Characters/Default/character_green_jump.png")
const PLAYER_WALK_A := preload("res://.CODEXFOLDER/Projects/TEST1/assets/kenney/new-platformer-pack/Sprites/Characters/Default/character_green_walk_a.png")
const PLAYER_WALK_B := preload("res://.CODEXFOLDER/Projects/TEST1/assets/kenney/new-platformer-pack/Sprites/Characters/Default/character_green_walk_b.png")

@export_group("Horizontal Movement")
@export var speed: float = 190.0
@export var sprint_speed: float = 270.0
@export var acceleration: float = 1500.0
@export var deceleration: float = 1600.0

@export_group("Jump Shape")
@export var jump_height: float = 84.0
@export var jump_time_to_peak: float = 0.38
@export var jump_time_to_fall: float = 0.30
@export var max_fall_speed: float = 720.0

@export_group("Jump Feel")
@export var coyote_time: float = 0.10
@export var jump_buffer_time: float = 0.12
@export_range(0.0, 1.0, 0.05) var jump_cut_multiplier: float = 0.42

@export_group("Shooting")
@export var fire_cooldown: float = 0.14
@export var max_ammo: int = 40
@export var projectile_container_path: NodePath = ^"../../Projectiles"

@export_group("Health")
@export var max_health: int = 5
@export var invulnerability_time: float = 0.65

@export var respawn_position: Vector2 = Vector2.ZERO

@onready var visual_root: Node2D = $VisualRoot
@onready var body: Sprite2D = $VisualRoot/Body
@onready var weapon_root: Node2D = $WeaponRoot
@onready var muzzle: Marker2D = $WeaponRoot/Muzzle
@onready var aim_line: Line2D = $WeaponRoot/AimLine

var direction_x: float = 0.0
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var fire_timer: float = 0.0
var invulnerability_timer: float = 0.0
var health: int = 5
var ammo: int = 40
var jump_velocity: float = -360.0
var jump_gravity: float = 900.0
var fall_gravity: float = 1200.0
var stretch: float = 1.0
var walk_animation_time: float = 0.0


func _ready() -> void:
	add_to_group("codex_sandbox_player")
	recalculate_jump_values()
	health = max_health
	ammo = max_ammo
	emit_stats_changed()


func _physics_process(delta: float) -> void:
	update_jump_timers(delta)
	read_input(delta)
	apply_horizontal_movement(delta)
	apply_gravity(delta)
	update_weapon(delta)
	move_and_slide()
	update_damage_contacts(delta)
	update_visuals(delta)


func respawn() -> void:
	global_position = respawn_position
	velocity = Vector2.ZERO
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	invulnerability_timer = 0.0
	health = max_health
	ammo = max_ammo
	emit_stats_changed()


func set_respawn_position(position: Vector2) -> void:
	respawn_position = position


func read_input(delta: float) -> void:
	direction_x = Input.get_axis("move_left", "move_right")

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		jump()

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier
		stretch = 0.90

	if Input.is_action_pressed("shoot") and fire_timer <= 0.0 and ammo > 0:
		shoot()
		ammo -= 1
		emit_stats_changed()
		fire_timer = fire_cooldown


func update_jump_timers(delta: float) -> void:
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)


func jump() -> void:
	velocity.y = jump_velocity
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	stretch = 1.16


func apply_horizontal_movement(delta: float) -> void:
	var target_speed := speed
	if Input.is_key_pressed(KEY_SHIFT):
		target_speed = sprint_speed

	if direction_x != 0.0:
		velocity.x = move_toward(velocity.x, direction_x * target_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)


func apply_gravity(delta: float) -> void:
	if is_on_floor() and velocity.y >= 0.0:
		velocity.y = 0.0
		return

	var gravity := jump_gravity if velocity.y < 0.0 else fall_gravity
	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)


func update_weapon(delta: float) -> void:
	fire_timer = maxf(fire_timer - delta, 0.0)

	var aim_direction := get_global_mouse_position() - weapon_root.global_position
	if aim_direction == Vector2.ZERO:
		aim_direction = Vector2.RIGHT

	weapon_root.rotation = aim_direction.angle()
	aim_line.default_color = Color(0.72, 0.90, 1.0, 0.55 if fire_timer <= 0.0 else 0.20)


func shoot() -> void:
	var projectile := PlayerProjectile.instantiate()
	var projectile_container := get_node_or_null(projectile_container_path)

	if projectile_container:
		projectile_container.add_child(projectile)
	else:
		get_tree().current_scene.add_child(projectile)

	projectile.call("fire", muzzle.global_position, get_global_mouse_position())


func update_damage_contacts(delta: float) -> void:
	invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)

	for index in get_slide_collision_count():
		var collision := get_slide_collision(index)
		var collider := collision.get_collider()
		if collider is Node and collider.is_in_group("codex_enemy"):
			take_damage(1)
			var push_direction := signf(global_position.x - collider.global_position.x)
			if push_direction == 0.0:
				push_direction = -1.0
			velocity = Vector2(push_direction * 170.0, -220.0)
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
	jump_velocity = -((2.0 * jump_height) / jump_time_to_peak)
	jump_gravity = (2.0 * jump_height) / pow(jump_time_to_peak, 2.0)
	fall_gravity = (2.0 * jump_height) / pow(jump_time_to_fall, 2.0)


func update_visuals(delta: float) -> void:
	stretch = move_toward(stretch, 1.0, delta * 8.0)

	var facing := 1.0
	if direction_x != 0.0:
		facing = signf(direction_x)

	visual_root.scale.x = facing * (2.0 - stretch)
	visual_root.scale.y = stretch
	visual_root.rotation = move_toward(visual_root.rotation, clampf(velocity.x / 900.0, -0.12, 0.12), delta * 8.0)

	if is_on_floor():
		if direction_x != 0.0:
			walk_animation_time += delta * 9.0
			body.texture = PLAYER_WALK_A if int(walk_animation_time) % 2 == 0 else PLAYER_WALK_B
		else:
			body.texture = PLAYER_IDLE
	elif velocity.y < 0.0:
		body.texture = PLAYER_JUMP
	else:
		body.texture = PLAYER_JUMP

	body.modulate = Color(1.0, 0.72, 0.72, 0.65) if invulnerability_timer > 0.0 else Color(1.0, 1.0, 1.0)
