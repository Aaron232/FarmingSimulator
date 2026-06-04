# Codex Movement Sandbox

Copied into `.CODEXFOLDER/Projects/TEST1` for study.

Docs:

- `docs/SCRIPT_REFERENCE.md`: script functions and techniques.
- `docs/UML.md`: Mermaid UML overview.

Launch from the project root:

```sh
godot --path . --scene res://.CODEXFOLDER/Projects/TEST1/codex_sandbox_world.tscn
```

Launch the 3D variant from the project root:

```sh
godot --path . --scene res://.CODEXFOLDER/Projects/TEST1/codex_sandbox_world_3d.tscn
```

The real editable world scene is:

```text
res://.CODEXFOLDER/Projects/TEST1/scenes/world/sandbox_world.tscn
```

The editable 3D world scene is:

```text
res://.CODEXFOLDER/Projects/TEST1/scenes_3d/world/sandbox_world_3d.tscn
```

Asset source:

- Kenney New Platformer Pack 1.1
- Source: `https://kenney.nl/assets/new-platformer-pack`
- License: Creative Commons Zero, CC0
- Local files: `assets/kenney/new-platformer-pack`

Controls:

- `A` / `D`: move left/right
- `W` / `S`: move forward/back in 3D
- `Space`: jump
- `Shift`: sprint
- Mouse: aim
- Middle mouse: lock/unlock mouse in 3D
- Left mouse: shoot
- `R`: reset to spawn
- `R` after reaching the goal: reload the stage

The course includes a runway, true jump-height marker, short-hop target, coyote-time gap,
jump-buffer landing, ramps, stairs, small ledges, hazards, enemy targets, flying ranged enemies,
a goal timer, and a moving platform.

Structure:

- `scenes/world/sandbox_world.tscn`: composed playable test course
- `scenes/player/sandbox_player.tscn`: player body, collision, visuals, camera
- `scenes/props/*.tscn`: reusable platforms, ramps, hazards, markers
- `scenes/enemies/*.tscn`: reusable enemy types
- `scenes/combat/player_projectile.tscn`: player projectile
- `scenes/combat/enemy_projectile.tscn`: enemy projectile
- `scenes/props/goal.tscn`: stage completion trigger
- `assets/kenney/new-platformer-pack`: CC0 sprite assets from Kenney
- `scripts/player/sandbox_player_controller.gd`: movement and jump behavior
- `scripts/enemies/*.gd`: enemy movement and health behavior
- `scripts/combat/player_projectile.gd`: projectile movement and hit behavior
- `scripts/props/*.gd`: reusable prop behavior
- `scripts/world/sandbox_world.gd`: spawn, camera, and fall reset wiring

3D structure:

- `scenes_3d/world/sandbox_world_3d.tscn`: 3D blockout course with generated platforms
- `scenes_3d/player/sandbox_player_3d.tscn`: third-person player, camera, collision, muzzle
- `scenes_3d/props/*.tscn`: reusable 3D goal, hazard, and moving platform
- `scenes_3d/enemies/*.tscn`: reusable 3D enemy types
- `scenes_3d/combat/*.tscn`: player and enemy projectiles
- `scripts_3d/player/sandbox_player_controller_3d.gd`: 3D movement, jump feel, camera, shooting
- `scripts_3d/enemies/*.gd`: 3D enemy movement, health, and ranged behavior
- `scripts_3d/world/sandbox_world_3d.gd`: generated course layout, HUD, reset, and goal wiring
