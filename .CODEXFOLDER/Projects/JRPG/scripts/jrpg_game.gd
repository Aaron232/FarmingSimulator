extends Node2D

const Data := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/jrpg_data.gd")
const OverworldScene := preload("res://.CODEXFOLDER/Projects/JRPG/scenes/overworld.tscn")
const ShopScene := preload("res://.CODEXFOLDER/Projects/JRPG/scenes/shop.tscn")
const HouseScene := preload("res://.CODEXFOLDER/Projects/JRPG/scenes/house.tscn")
const ArenaScene := preload("res://.CODEXFOLDER/Projects/JRPG/scenes/arena.tscn")
const BattleScene := preload("res://.CODEXFOLDER/Projects/JRPG/scenes/battle.tscn")
const UI := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/jrpg_ui.gd")

var player_state: Dictionary = Data.new_player_state()
var inventory: Dictionary = Data.new_inventory()
var defeated_enemies: Dictionary = {}
var enemy_cooldowns: Dictionary = {}

var current_scene: Node
var current_scene_name := "overworld"
var return_position := Vector2(450, 370)
var last_message := ""
var shop_layer: CanvasLayer


func _ready() -> void:
	show_overworld(Vector2(110, 430))


func show_overworld(spawn_position: Vector2 = return_position) -> void:
	_clear_scene()
	current_scene_name = "overworld"
	var scene := OverworldScene.instantiate()
	current_scene = scene
	add_child(scene)
	scene.door_requested.connect(_on_overworld_door_requested)
	scene.battle_requested.connect(_on_battle_requested)
	scene.setup(self, spawn_position)
	if last_message != "":
		scene.show_message(last_message)
		last_message = ""


func show_interior(scene_name: String) -> void:
	_clear_scene()
	current_scene_name = scene_name
	var packed: PackedScene = HouseScene
	if scene_name == "shop":
		packed = ShopScene
	elif scene_name == "arena":
		packed = ArenaScene
	var scene := packed.instantiate()
	current_scene = scene
	add_child(scene)
	scene.return_requested.connect(_on_return_requested)
	scene.battle_requested.connect(_on_battle_requested)
	scene.shop_requested.connect(_show_shop)
	scene.setup(self)
	if last_message != "":
		scene.show_message(last_message)
		last_message = ""


func start_battle(enemy_id: String, enemy_kinds: Array, source_scene: String) -> void:
	_clear_scene()
	current_scene_name = "battle"
	var battle := BattleScene.instantiate()
	current_scene = battle
	add_child(battle)
	battle.battle_finished.connect(_on_battle_finished)
	battle.setup(self, player_state, inventory, enemy_id, enemy_kinds, source_scene)


func _on_overworld_door_requested(target_scene: String, door_position: Vector2, offset: Vector2) -> void:
	return_position = door_position + offset
	show_interior(target_scene)


func _on_return_requested() -> void:
	show_overworld(return_position)


func _on_battle_requested(enemy_id: String, enemy_kinds: Array, source_scene: String) -> void:
	if source_scene == "overworld" and current_scene and current_scene.get("player"):
		return_position = current_scene.get("player").global_position
	start_battle(enemy_id, enemy_kinds, source_scene)


func _on_battle_finished(result: String, enemy_id: String, source_scene: String, defeated: bool, reward_xp: int, reward_gold: int, messages: Array) -> void:
	enemy_cooldowns[enemy_id] = Time.get_ticks_msec() / 1000.0 + 3.0
	if result == "victory":
		player_state["xp"] += reward_xp
		player_state["gold"] += reward_gold
		var level_messages := Data.apply_level_ups(player_state)
		for message in level_messages:
			messages.append(message)
		if defeated:
			defeated_enemies[enemy_id] = true
	elif result == "defeat":
		player_state["hp"] = player_state["max_hp"]
		player_state["mp"] = player_state["max_mp"]
		return_position = Vector2(110, 430)
	last_message = "\n".join(messages)
	if source_scene == "overworld" or result == "defeat":
		show_overworld(return_position)
	else:
		show_interior(source_scene)


func _show_shop() -> void:
	if shop_layer and is_instance_valid(shop_layer):
		shop_layer.queue_free()
	shop_layer = CanvasLayer.new()
	add_child(shop_layer)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.42)
	shop_layer.add_child(dim)

	var panel := PanelContainer.new()
	panel.position = Vector2(205, 128)
	panel.size = Vector2(490, 344)
	panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.035, 0.045, 0.095, 0.97), UI.GOLD, 2))
	shop_layer.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	UI.style_label(title, 26, UI.GOLD)
	title.text = "AETHER MARKET"
	box.add_child(title)

	var info := Label.new()
	UI.style_label(info, 17, UI.TEXT)
	info.text = "GOLD %d  |  STOCK FOR THE ROAD" % player_state["gold"]
	box.add_child(info)

	_add_shop_button(box, "POTION", info)
	_add_shop_button(box, "GRENADE", info)

	var close := Button.new()
	close.text = "CLOSE"
	close.custom_minimum_size = Vector2(180, 46)
	UI.style_button(close, UI.ROSE)
	close.pressed.connect(func(): shop_layer.queue_free())
	box.add_child(close)


func _add_shop_button(parent: VBoxContainer, item_name: String, info: Label) -> void:
	var item: Dictionary = Data.ITEMS[item_name]
	var button := Button.new()
	button.text = "%s  %d GOLD  OWNED %d" % [item_name, item["price"], inventory.get(item_name, 0)]
	button.custom_minimum_size = Vector2(430, 48)
	UI.style_button(button, UI.CYAN)
	button.pressed.connect(func():
		var price := int(item["price"])
		if int(player_state["gold"]) < price:
			info.text = "NOT ENOUGH GOLD."
			return
		player_state["gold"] -= price
		inventory[item_name] = int(inventory.get(item_name, 0)) + 1
		info.text = "BOUGHT %s.  GOLD %d" % [item_name, player_state["gold"]]
		button.text = "%s  %d GOLD  OWNED %d" % [item_name, item["price"], inventory.get(item_name, 0)]
	)
	parent.add_child(button)


func _clear_scene() -> void:
	if shop_layer and is_instance_valid(shop_layer):
		shop_layer.queue_free()
	if current_scene and is_instance_valid(current_scene):
		current_scene.queue_free()
		current_scene = null
