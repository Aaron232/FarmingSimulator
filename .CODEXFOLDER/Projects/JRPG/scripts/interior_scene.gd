extends Node2D

signal return_requested
signal battle_requested(enemy_id: String, enemy_kinds: Array, source_scene: String)
signal shop_requested

const Player := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/overworld_player.gd")
const DoorArea := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/door_area.gd")
const NPC := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/interactable.gd")
const Enemy := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/overworld_enemy.gd")
const UI := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/jrpg_ui.gd")

@export_enum("shop", "house", "arena") var scene_type: String = "house"

var game: Node
var player: CharacterBody2D
var message_label: Label
var message_panel: PanelContainer
var enemy_nodes: Dictionary = {}


func setup(game_ref: Node) -> void:
	game = game_ref
	_build_room()
	_apply_enemy_state()


func show_message(text: String) -> void:
	message_label.text = text
	message_panel.show()


func request_door(door: Area2D) -> void:
	door.unlock()
	return_requested.emit()


func _on_player_interact() -> void:
	var nearest: Area2D = null
	var best_distance := 999999.0
	for node in get_tree().get_nodes_in_group("jrpg_interactable"):
		if not node is Area2D or not is_ancestor_of(node):
			continue
		var distance := player.global_position.distance_to(node.global_position)
		if distance < 58.0 and distance < best_distance:
			nearest = node
			best_distance = distance
	if nearest:
		nearest.interact()


func _build_room() -> void:
	RenderingServer.set_default_clear_color(Color(0.06, 0.06, 0.09))
	var bg := ColorRect.new()
	bg.position = Vector2.ZERO
	bg.size = Vector2(900, 600)
	bg.color = _room_color()
	add_child(bg)

	var title := Label.new()
	title.position = Vector2(0, 24)
	title.size = Vector2(900, 36)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.style_label(title, 30, UI.GOLD)
	title.text = scene_type.to_upper()
	add_child(title)

	var door := Area2D.new()
	door.name = "ExitDoor"
	door.set_script(DoorArea)
	door.target_scene = "overworld"
	door.label_text = "EXIT"
	door.position = Vector2(450, 540)
	add_child(door)

	player = CharacterBody2D.new()
	player.name = "Player"
	player.set_script(Player)
	player.position = Vector2(450, 490)
	player.interact_pressed.connect(_on_player_interact)
	add_child(player)

	if scene_type == "shop":
		_build_shop()
	elif scene_type == "house":
		_build_house()
	else:
		_build_arena()

	var canvas := CanvasLayer.new()
	add_child(canvas)

	message_panel = PanelContainer.new()
	message_panel.position = Vector2(18, 524)
	message_panel.size = Vector2(864, 60)
	message_panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.025, 0.035, 0.08, 0.95), UI.GOLD, 2))
	canvas.add_child(message_panel)

	message_label = Label.new()
	message_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.style_label(message_label, 20, UI.TEXT)
	message_label.text = "INTERACT: E/ENTER/SPACE"
	message_panel.add_child(message_label)


func _room_color() -> Color:
	if scene_type == "shop":
		return Color(0.22, 0.16, 0.11)
	if scene_type == "arena":
		return Color(0.16, 0.08, 0.08)
	return Color(0.16, 0.14, 0.22)


func _build_shop() -> void:
	var counter := ColorRect.new()
	counter.position = Vector2(280, 245)
	counter.size = Vector2(340, 42)
	counter.color = Color(0.42, 0.22, 0.12)
	add_child(counter)
	var npc := _build_npc("Merchant", Vector2(450, 210), "BUY SOMETHING?")
	npc.is_shop = true
	npc.shop_requested.connect(func(): shop_requested.emit())


func _build_house() -> void:
	_build_npc("Dummy", Vector2(450, 245), "I AM A DUMMY")
	var table := ColorRect.new()
	table.position = Vector2(350, 330)
	table.size = Vector2(200, 56)
	table.color = Color(0.33, 0.19, 0.1)
	add_child(table)


func _build_arena() -> void:
	_build_enemy("arena_slime", Vector2(240, 185), ["SLIME", "BAT"])
	_build_enemy("arena_guard", Vector2(455, 175), ["GUARD", "SLIME", "BAT"])
	_build_enemy("arena_beast", Vector2(690, 190), ["ARENA_BEAST", "GUARD", "BAT", "SLIME"])


func _build_npc(npc_name: String, pos: Vector2, dialogue: String) -> Area2D:
	var npc := Area2D.new()
	npc.name = npc_name
	npc.set_script(NPC)
	npc.npc_name = npc_name
	npc.dialogue = dialogue
	npc.position = pos
	npc.dialogue_requested.connect(show_message)
	add_child(npc)
	return npc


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
	battle_requested.emit(enemy_id, enemy_kinds, scene_type)


func _apply_enemy_state() -> void:
	if not game:
		return
	for enemy_id in enemy_nodes:
		var enemy = enemy_nodes[enemy_id]
		if game.defeated_enemies.has(enemy_id):
			enemy.set_defeated(true)
		elif game.enemy_cooldowns.has(enemy_id):
			enemy.cooldown_remaining = maxf(float(game.enemy_cooldowns[enemy_id]) - Time.get_ticks_msec() / 1000.0, 0.0)
