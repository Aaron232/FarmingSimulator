extends Control

signal battle_finished(result: String, enemy_id: String, source_scene: String, defeated: bool, reward_xp: int, reward_gold: int, messages: Array)

const Data := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/jrpg_data.gd")
const UI := preload("res://.CODEXFOLDER/Projects/JRPG/scripts/jrpg_ui.gd")

var player: Dictionary
var inventory: Dictionary
var enemy_id := ""
var source_scene := "overworld"
var enemies: Array[Dictionary] = []

var root_box: VBoxContainer
var enemy_row: HBoxContainer
var info_label: Label
var stats_label: Label
var hp_bar: ProgressBar
var mp_bar: ProgressBar
var gold_label: Label
var menu_row: HBoxContainer
var target_row: HBoxContainer

var pending_action := ""
var pending_skill := ""


func setup(game_ref: Node, player_state: Dictionary, inventory_state: Dictionary, battle_enemy_id: String, enemy_kinds: Array, battle_source: String) -> void:
	player = player_state
	inventory = inventory_state
	enemy_id = battle_enemy_id
	source_scene = battle_source
	enemies.clear()
	for index in enemy_kinds.size():
		enemies.append(Data.make_enemy(enemy_kinds[index], index + 1))
	_build_ui()
	_show_commands("A WILD GROUP APPEARED!")


func _build_ui() -> void:
	for child in get_children():
		child.queue_free()
	set_anchors_preset(Control.PRESET_FULL_RECT)

	UI.add_backdrop(self)

	root_box = VBoxContainer.new()
	root_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_box.offset_left = 18
	root_box.offset_top = 16
	root_box.offset_right = -18
	root_box.offset_bottom = -16
	root_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_theme_constant_override("separation", 12)
	add_child(root_box)

	var battlefield := PanelContainer.new()
	battlefield.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battlefield.size_flags_vertical = Control.SIZE_EXPAND_FILL
	battlefield.add_theme_stylebox_override("panel", UI.panel_style(Color(0.04, 0.055, 0.12, 0.68), Color(0.32, 0.86, 1.0, 0.78), 2))
	root_box.add_child(battlefield)

	var field_box := VBoxContainer.new()
	field_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field_box.add_theme_constant_override("separation", 16)
	battlefield.add_child(field_box)

	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field_box.add_child(header)

	var title := Label.new()
	title.text = "AETHER BATTLE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UI.style_label(title, 24, UI.GOLD)
	header.add_child(title)

	var turn_tag := UI.make_tag("PLAYER TURN", UI.CYAN)
	header.add_child(turn_tag)

	enemy_row = HBoxContainer.new()
	enemy_row.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	enemy_row.add_theme_constant_override("separation", 14)
	field_box.add_child(enemy_row)

	var player_row := HBoxContainer.new()
	player_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	player_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_row.custom_minimum_size = Vector2(0, 104)
	player_row.add_theme_constant_override("separation", 12)
	field_box.add_child(player_row)

	var portrait := PanelContainer.new()
	portrait.custom_minimum_size = Vector2(92, 92)
	portrait.add_theme_stylebox_override("panel", UI.panel_style(Color(0.07, 0.12, 0.24, 0.95), UI.GOLD, 2))
	player_row.add_child(portrait)

	var portrait_box := VBoxContainer.new()
	portrait_box.alignment = BoxContainer.ALIGNMENT_CENTER
	portrait.add_child(portrait_box)

	var sigil := Label.new()
	sigil.text = "HERO"
	sigil.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.style_label(sigil, 18, UI.GOLD)
	portrait_box.add_child(sigil)

	var job := Label.new()
	job.text = "Arc Blade"
	job.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.style_label(job, 13, UI.MUTED)
	portrait_box.add_child(job)

	var stat_panel := PanelContainer.new()
	stat_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stat_panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.025, 0.035, 0.075, 0.82), Color(0.42, 0.56, 0.95, 0.8), 2))
	player_row.add_child(stat_panel)

	var stat_box := VBoxContainer.new()
	stat_box.add_theme_constant_override("separation", 5)
	stat_panel.add_child(stat_box)

	stats_label = Label.new()
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UI.style_label(stats_label, 16, UI.TEXT)
	stat_box.add_child(stats_label)

	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 18)
	UI.style_bar(hp_bar, Color(0.88, 0.22, 0.30, 0.95))
	stat_box.add_child(hp_bar)

	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size = Vector2(0, 18)
	UI.style_bar(mp_bar, Color(0.22, 0.56, 1.0, 0.95))
	stat_box.add_child(mp_bar)

	gold_label = Label.new()
	UI.style_label(gold_label, 14, UI.GOLD)
	stat_box.add_child(gold_label)

	var lower := PanelContainer.new()
	lower.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lower.custom_minimum_size = Vector2(0, 198)
	lower.add_theme_stylebox_override("panel", UI.panel_style(Color(0.035, 0.045, 0.095, 0.94), UI.GOLD, 2))
	root_box.add_child(lower)

	var lower_box := VBoxContainer.new()
	lower_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lower_box.add_theme_constant_override("separation", 10)
	lower.add_child(lower_box)

	info_label = Label.new()
	info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_label.custom_minimum_size = Vector2(0, 58)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.style_label(info_label, 19, UI.TEXT)
	lower_box.add_child(info_label)

	menu_row = HBoxContainer.new()
	menu_row.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_row.add_theme_constant_override("separation", 8)
	lower_box.add_child(menu_row)

	target_row = HBoxContainer.new()
	target_row.alignment = BoxContainer.ALIGNMENT_CENTER
	target_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	target_row.add_theme_constant_override("separation", 8)
	lower_box.add_child(target_row)

	_refresh_enemy_row()
	_refresh_stats()


func _show_commands(message: String = "") -> void:
	pending_action = ""
	pending_skill = ""
	_set_log(message if message != "" else "CHOOSE AN ACTION.")
	_clear_buttons()
	_add_button(menu_row, "ATTACK", _begin_attack)
	_add_button(menu_row, "SKILL", _show_skills)
	_add_button(menu_row, "ITEM", _show_items)
	_add_button(menu_row, "RUN", _run)


func _show_skills() -> void:
	_set_log("CHOOSE A SKILL.")
	_clear_buttons()
	_add_button(menu_row, "FIREBALL", func(): _use_skill("FIREBALL"))
	_add_button(menu_row, "HEAL", func(): _use_skill("HEAL"))
	_add_button(menu_row, "METEOR", func(): _use_skill("METEOR"))
	_add_button(menu_row, "BACK", _show_commands)


func _show_items() -> void:
	_set_log("CHOOSE AN ITEM.")
	_clear_buttons()
	var added := false
	for item_name in inventory.keys():
		if int(inventory[item_name]) <= 0:
			continue
		var item: Dictionary = Data.ITEMS.get(item_name, {})
		if not bool(item.get("combat", false)):
			continue
		added = true
		_add_button(menu_row, "%s x%d" % [item_name, inventory[item_name]], func(name: String = item_name): _use_item(name))
	if not added:
		_set_log("NO COMBAT ITEMS.")
	_add_button(menu_row, "BACK", _show_commands)


func _begin_attack() -> void:
	pending_action = "attack"
	_show_targets("CHOOSE ATTACK TARGET.")


func _use_skill(skill_name: String) -> void:
	var skill: Dictionary = Data.SKILLS[skill_name]
	if int(player["mp"]) < int(skill["mp"]):
		_show_commands("NOT ENOUGH MP.")
		return
	player["mp"] -= skill["mp"]
	if skill["target"] == "self":
		var amount: int = int(player["magic"]) + int(skill["power"])
		player["hp"] = mini(int(player["max_hp"]), int(player["hp"]) + amount)
		_player_action_done("HEAL RESTORED %d HP." % amount)
	elif skill["target"] == "all":
		var damage: int = int(player["magic"]) + int(skill["power"])
		for enemy in enemies:
			if enemy["hp"] > 0:
				enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
		_player_action_done("METEOR HIT ALL ENEMIES FOR %d." % damage)
	else:
		pending_action = "skill"
		pending_skill = skill_name
		_show_targets("CHOOSE FIREBALL TARGET.")


func _use_item(item_name: String) -> void:
	if int(inventory.get(item_name, 0)) <= 0:
		_show_commands("NONE LEFT.")
		return
	inventory[item_name] -= 1
	var item: Dictionary = Data.ITEMS[item_name]
	if item["kind"] == "heal":
		player["hp"] = mini(int(player["max_hp"]), int(player["hp"]) + int(item["power"]))
		_player_action_done("POTION RESTORED %d HP." % int(item["power"]))
	else:
		for enemy in enemies:
			if enemy["hp"] > 0:
				enemy["hp"] = maxi(0, int(enemy["hp"]) - int(item["power"]))
		_player_action_done("GRENADE HIT ALL ENEMIES FOR %d." % int(item["power"]))


func _show_targets(message: String) -> void:
	_set_log(message)
	_clear_buttons()
	for index in enemies.size():
		var enemy := enemies[index]
		if int(enemy["hp"]) <= 0:
			continue
		_add_button(target_row, "%s HP %d" % [enemy["name"], enemy["hp"]], func(i := index): _target_enemy(i))
	_add_button(menu_row, "BACK", _show_commands)


func _target_enemy(index: int) -> void:
	if index < 0 or index >= enemies.size() or int(enemies[index]["hp"]) <= 0:
		_show_commands("TARGET INVALID.")
		return
	if pending_action == "attack":
		var damage: int = int(player["attack"])
		enemies[index]["hp"] = maxi(0, int(enemies[index]["hp"]) - damage)
		_player_action_done("ATTACK DEALT %d TO %s." % [damage, enemies[index]["name"]])
	elif pending_action == "skill":
		var skill: Dictionary = Data.SKILLS[pending_skill]
		var damage: int = int(player["magic"]) + int(skill["power"])
		enemies[index]["hp"] = maxi(0, int(enemies[index]["hp"]) - damage)
		_player_action_done("%s DEALT %d TO %s." % [pending_skill, damage, enemies[index]["name"]])


func _player_action_done(message: String) -> void:
	_refresh_enemy_row()
	_refresh_stats()
	if _living_enemies().is_empty():
		_victory(message)
	else:
		_enemy_turn(message)


func _enemy_turn(previous_message: String) -> void:
	var total_damage := 0
	for enemy in _living_enemies():
		total_damage += int(enemy["attack"])
	player["hp"] = maxi(0, int(player["hp"]) - total_damage)
	_refresh_stats()
	if int(player["hp"]) <= 0:
		_set_log("%s\nENEMIES DEALT %d. YOU WERE DEFEATED." % [previous_message, total_damage])
		await get_tree().create_timer(1.1).timeout
		battle_finished.emit("defeat", enemy_id, source_scene, false, 0, 0, ["DEFEATED"])
	else:
		_show_commands("%s\nENEMIES DEALT %d." % [previous_message, total_damage])


func _victory(previous_message: String) -> void:
	var reward_xp := 0
	var reward_gold := 0
	for enemy in enemies:
		reward_xp += int(enemy["xp"])
		reward_gold += int(enemy["gold"])
	var messages: Array[String] = ["VICTORY!", "GAINED %d XP AND %d GOLD." % [reward_xp, reward_gold]]
	_set_log("%s\n%s" % [previous_message, "\n".join(messages)])
	_clear_buttons()
	await get_tree().create_timer(1.2).timeout
	battle_finished.emit("victory", enemy_id, source_scene, true, reward_xp, reward_gold, messages)


func _run() -> void:
	_clear_buttons()
	_set_log("RAN AWAY")
	battle_finished.emit("run", enemy_id, source_scene, false, 0, 0, ["RAN AWAY"])


func _living_enemies() -> Array[Dictionary]:
	var living: Array[Dictionary] = []
	for enemy in enemies:
		if int(enemy["hp"]) > 0:
			living.append(enemy)
	return living


func _refresh_enemy_row() -> void:
	for child in enemy_row.get_children():
		child.queue_free()
	for enemy in enemies:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(136, 148)
		var accent: Color = enemy["color"] if int(enemy["hp"]) > 0 else Color(0.28, 0.28, 0.32)
		card.add_theme_stylebox_override("panel", UI.panel_style(Color(0.03, 0.035, 0.075, 0.86), accent, 2))
		enemy_row.add_child(card)

		var box := VBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 6)
		card.add_child(box)

		var sprite := ColorRect.new()
		sprite.custom_minimum_size = Vector2(78, 54)
		sprite.color = accent
		box.add_child(sprite)

		var hp := ProgressBar.new()
		hp.custom_minimum_size = Vector2(102, 14)
		hp.max_value = int(enemy["max_hp"])
		hp.value = int(enemy["hp"])
		UI.style_bar(hp, accent)
		box.add_child(hp)

		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.text = "%s\nHP %d/%d" % [enemy["name"].to_upper(), enemy["hp"], enemy["max_hp"]]
		UI.style_label(label, 15, UI.TEXT if int(enemy["hp"]) > 0 else UI.MUTED)
		box.add_child(label)


func _refresh_stats() -> void:
	stats_label.text = "LV %d   XP %d\nATK %d   MAG %d" % [
		player["level"],
		player["xp"],
		player["attack"],
		player["magic"],
	]
	hp_bar.max_value = int(player["max_hp"])
	hp_bar.value = int(player["hp"])
	mp_bar.max_value = int(player["max_mp"])
	mp_bar.value = int(player["mp"])
	gold_label.text = "HP %d/%d    MP %d/%d    GOLD %d" % [
		player["hp"],
		player["max_hp"],
		player["mp"],
		player["max_mp"],
		player["gold"],
	]


func _set_log(text: String) -> void:
	info_label.text = text


func _clear_buttons() -> void:
	for child in menu_row.get_children():
		child.queue_free()
	for child in target_row.get_children():
		child.queue_free()


func _add_button(parent: Control, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(112, 42)
	UI.style_button(button, UI.CYAN if text != "RUN" and text != "BACK" else UI.ROSE)
	button.pressed.connect(callback)
	parent.add_child(button)
