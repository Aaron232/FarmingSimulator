extends Node2D

signal door_requested(target_scene: String, door_position: Vector2, return_offset: Vector2)
signal battle_requested(enemy_id: String, enemy_kinds: Array, source_scene: String)

const Player := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/overworld_player.gd")
const DoorArea := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/door_area.gd")
const NPC := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/interactable.gd")
const Enemy := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/overworld_enemy.gd")
const UI := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/jrpg_ui.gd")

var game: Node
var player: CharacterBody2D
var message_label: Label
var message_panel: PanelContainer
var hint_label: Label
var enemy_nodes: Dictionary = {}


func setup(game_ref: Node, spawn_position: Vector2) -> void:
	game = game_ref
	_build_world()
	player.position = spawn_position
	_apply_enemy_state()


func show_message(text: String) -> void:
	message_label.text = text
	message_panel.show()
	await get_tree().create_timer(1.8).timeout
	if is_instance_valid(message_panel):
		message_panel.hide()


func request_door(door: Area2D) -> void:
	door_requested.emit(door.target_scene, door.global_position, door.return_offset)
	door.call_deferred("unlock")


func _on_player_interact() -> void:
	var nearest: Area2D = null
	var best_distance := 999999.0
	for node in get_tree().get_nodes_in_group("jrpg_interactable"):
		if not node is Area2D:
			continue
		var distance := player.global_position.distance_to(node.global_position)
		if distance < 54.0 and distance < best_distance:
			nearest = node
			best_distance = distance
	if nearest:
		nearest.interact()


func _build_world() -> void:
	RenderingServer.set_default_clear_color(Color(0.08, 0.12, 0.1))
	_build_ground()
	_build_house("SHOP", Vector2(170, 130), "shop")
	_build_house("HOUSE", Vector2(410, 120), "house")
	_build_house("ARENA", Vector2(650, 135), "arena")
	_build_npc("Guide", Vector2(390, 360), "TOUCH ENEMIES TO START BATTLE. ENTER HOUSES THROUGH DOORS.")
	_build_enemy("field_slime", Vector2(190, 395), ["SLIME"])
	_build_enemy("field_pair", Vector2(520, 390), ["SLIME", "BAT"])
	_build_enemy("field_guard", Vector2(710, 330), ["GUARD"])

	player = CharacterBody2D.new()
	player.name = "Player"
	player.set_script(Player)
	player.position = Vector2(110, 430)
	player.interact_pressed.connect(_on_player_interact)
	add_child(player)

	var canvas := CanvasLayer.new()
	add_child(canvas)

	var hint_panel := PanelContainer.new()
	hint_panel.position = Vector2(14, 12)
	hint_panel.size = Vector2(410, 42)
	hint_panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.02, 0.03, 0.07, 0.82), Color(0.32, 0.86, 1.0, 0.72), 1))
	canvas.add_child(hint_panel)

	hint_label = Label.new()
	hint_label.text = "MOVE WASD/ARROWS    INTERACT E/ENTER/SPACE"
	UI.style_label(hint_label, 14, UI.MUTED)
	hint_panel.add_child(hint_label)

	message_panel = PanelContainer.new()
	message_panel.position = Vector2(18, 524)
	message_panel.size = Vector2(864, 60)
	message_panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.025, 0.035, 0.08, 0.95), UI.GOLD, 2))
	message_panel.hide()
	canvas.add_child(message_panel)

	message_label = Label.new()
	message_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.style_label(message_label, 20, UI.TEXT)
	message_panel.add_child(message_label)


func _build_ground() -> void:
	var bg := ColorRect.new()
	bg.position = Vector2.ZERO
	bg.size = Vector2(900, 600)
	bg.color = Color(0.12, 0.36, 0.19)
	add_child(bg)

	var road := ColorRect.new()
	road.position = Vector2(0, 285)
	road.size = Vector2(900, 70)
	road.color = Color(0.45, 0.36, 0.24)
	add_child(road)

	for x in [70, 260, 450, 640, 830]:
		var tree := ColorRect.new()
		tree.position = Vector2(x, 470)
		tree.size = Vector2(38, 52)
		tree.color = Color(0.05, 0.25, 0.08)
		add_child(tree)


func _build_house(title: String, pos: Vector2, target: String) -> void:
	var house := ColorRect.new()
	house.position = pos
	house.size = Vector2(150, 105)
	house.color = Color(0.52, 0.28, 0.18)
	add_child(house)

	var roof := ColorRect.new()
	roof.position = pos + Vector2(-10, -28)
	roof.size = Vector2(170, 34)
	roof.color = Color(0.25, 0.1, 0.09)
	add_child(roof)

	var label := Label.new()
	label.position = pos + Vector2(0, -58)
	label.size = Vector2(150, 28)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 22)
	label.text = title
	add_child(label)

	var door := Area2D.new()
	door.name = "%sDoor" % title
	door.set_script(DoorArea)
	door.target_scene = target
	door.label_text = "ENTER"
	door.position = pos + Vector2(75, 100)
	add_child(door)


func _build_npc(npc_name: String, pos: Vector2, dialogue: String) -> void:
	var npc := Area2D.new()
	npc.name = npc_name
	npc.set_script(NPC)
	npc.npc_name = npc_name
	npc.dialogue = dialogue
	npc.position = pos
	npc.dialogue_requested.connect(show_message)
	add_child(npc)


func _build_enemy(enemy_id: String, pos: Vector2, kinds: Array) -> void:
	var enemy := Area2D.new()
	enemy.name = enemy_id
	enemy.set_script(Enemy)
	enemy.enemy_id = enemy_id
	enemy.enemy_kinds = kinds
	enemy.position = pos
	enemy.battle_requested.connect(_on_enemy_battle_requested)
	enemy_nodes[enemy_id] = enemy
	add_child(enemy)


func _on_enemy_battle_requested(enemy_id: String, enemy_kinds: Array) -> void:
	battle_requested.emit(enemy_id, enemy_kinds, "overworld")


func _apply_enemy_state() -> void:
	if not game:
		return
	for enemy_id in enemy_nodes:
		var enemy = enemy_nodes[enemy_id]
		if game.defeated_enemies.has(enemy_id):
			enemy.set_defeated(true)
		elif game.enemy_cooldowns.has(enemy_id):
			enemy.cooldown_remaining = maxf(float(game.enemy_cooldowns[enemy_id]) - Time.get_ticks_msec() / 1000.0, 0.0)
