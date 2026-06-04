# JRPG Demo

Self-contained JRPG demo built under `.CODEXFOLDER/Projects/JRPG`.

Launch:

```sh
godot --path . --scene res://.CODEXFOLDER/Projects/JRPG/scenes/main.tscn
```

## Controls

- Move: `WASD` or arrow keys
- Interact / confirm: `E`, `Enter`, `Space`
- Menus: mouse buttons

## Features

- Overworld with 3 buildings: `SHOP`, `HOUSE`, `ARENA`
- Door scene switching with return position
- Interactable NPCs
- Shop NPC sells `POTION` and `GRENADE`
- House NPC says `I AM A DUMMY`
- Overworld and arena enemies trigger separate battle screen on contact
- Enemy contact cooldown prevents instant retrigger
- Battle command bar: `ATTACK`, `SKILL`, `ITEM`, `RUN`
- Skills:
  - `FIREBALL`: single target damage
  - `HEAL`: self heal
  - `METEOR`: all enemy damage
- Combat items:
  - `POTION`: self heal
  - `GRENADE`: all enemy damage
- Rewards: XP, gold, level ups

## Structure

- `scenes/main.tscn`: root launcher
- `scenes/overworld.tscn`: overworld entry
- `scenes/shop.tscn`, `house.tscn`, `arena.tscn`: interiors
- `scenes/battle.tscn`: battle screen
- `scripts/jrpg_game.gd`: state and scene switching
- `scripts/battle_controller.gd`: turn combat and menus
- `scripts/jrpg_data.gd`: stats, skills, items, enemies
- `scripts/overworld_scene.gd`, `interior_scene.gd`: map logic
- `scripts/overworld_player.gd`, `door_area.gd`, `interactable.gd`, `overworld_enemy.gd`: reusable actors

## Validation

```sh
godot --headless --quit --path . --scene res://.CODEXFOLDER/Projects/JRPG/scenes/main.tscn
```
