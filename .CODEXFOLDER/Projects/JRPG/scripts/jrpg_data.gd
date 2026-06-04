extends Node

const PLAYER_START := {
	"level": 1,
	"xp": 0,
	"gold": 50,
	"max_hp": 120,
	"hp": 120,
	"max_mp": 30,
	"mp": 30,
	"attack": 18,
	"magic": 24,
}

const LEVELS := {
	2: {"xp": 25, "max_hp": 25, "max_mp": 8, "attack": 5, "magic": 6},
	3: {"xp": 60, "max_hp": 25, "max_mp": 8, "attack": 5, "magic": 6},
	4: {"xp": 110, "max_hp": 25, "max_mp": 8, "attack": 5, "magic": 6},
}

const SKILLS := {
	"FIREBALL": {"mp": 6, "target": "single", "kind": "damage", "power": 20},
	"HEAL": {"mp": 5, "target": "self", "kind": "heal", "power": 25},
	"METEOR": {"mp": 14, "target": "all", "kind": "damage", "power": 10},
}

const ITEMS := {
	"POTION": {"combat": true, "kind": "heal", "power": 50, "price": 20},
	"GRENADE": {"combat": true, "kind": "damage_all", "power": 45, "price": 35},
}

const ENEMIES := {
	"SLIME": {"name": "Slime", "hp": 45, "attack": 8, "xp": 8, "gold": 10, "color": Color(0.35, 0.8, 0.45)},
	"BAT": {"name": "Bat", "hp": 35, "attack": 11, "xp": 10, "gold": 12, "color": Color(0.45, 0.35, 0.75)},
	"GUARD": {"name": "Guard", "hp": 70, "attack": 14, "xp": 18, "gold": 20, "color": Color(0.78, 0.68, 0.35)},
	"ARENA_BEAST": {"name": "Arena Beast", "hp": 95, "attack": 18, "xp": 30, "gold": 35, "color": Color(0.8, 0.28, 0.22)},
}


static func new_player_state() -> Dictionary:
	return PLAYER_START.duplicate(true)


static func new_inventory() -> Dictionary:
	return {"POTION": 2, "GRENADE": 1}


static func make_enemy(kind: String, suffix: int) -> Dictionary:
	var data: Dictionary = ENEMIES.get(kind, ENEMIES["SLIME"])
	return {
		"id": "%s_%d" % [kind, suffix],
		"kind": kind,
		"name": data["name"],
		"max_hp": data["hp"],
		"hp": data["hp"],
		"attack": data["attack"],
		"xp": data["xp"],
		"gold": data["gold"],
		"color": data["color"],
	}


static func apply_level_ups(player: Dictionary) -> Array[String]:
	var messages: Array[String] = []
	var leveled := true
	while leveled:
		leveled = false
		var next_level: int = int(player["level"]) + 1
		if LEVELS.has(next_level) and int(player["xp"]) >= int(LEVELS[next_level]["xp"]):
			var bonus: Dictionary = LEVELS[next_level]
			player["level"] = next_level
			player["max_hp"] += bonus["max_hp"]
			player["max_mp"] += bonus["max_mp"]
			player["attack"] += bonus["attack"]
			player["magic"] += bonus["magic"]
			player["hp"] = player["max_hp"]
			player["mp"] = player["max_mp"]
			messages.append("LEVEL UP! LEVEL %d" % next_level)
			leveled = true
	return messages
