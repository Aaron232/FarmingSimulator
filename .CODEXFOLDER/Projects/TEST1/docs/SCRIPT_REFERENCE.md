# Script Reference

Scope: copied project in `.CODEXFOLDER/Projects/TEST1`.

Note: copied `.gd`, `.tscn`, and docs were retargeted to `res://.CODEXFOLDER/Projects/TEST1/...`.
The 3D static scene is code-free, but the copied runtime-generation script is still documented because it exists in `scripts_3d/world/`.

## Core Techniques
- `@export`: exposes tuning values in the Godot Inspector.
- `@export_group`: groups Inspector properties.
- Signals: `stats_changed`, `died`, `reached` decouple player/world/goal behavior.
- `_ready`: initialization after node enters tree.
- `_input`: direct input events, used by 3D mouse capture.
- `_physics_process`: fixed-step movement, timers, collision, projectiles.
- `CharacterBody2D/3D.move_and_slide`: player/enemy kinematic movement.
- `Area2D/3D.body_entered` and `area_entered`: hit, goal, and hazard triggers.
- `preload` + `instantiate`: projectile, enemy, hazard, and platform spawning.
- `NodePath` + `get_node_or_null`: configurable projectile container lookup.
- Groups: player/enemy/projectile lookup and damage targeting.
- Coyote time and jump buffer: forgiving jump timing.
- Variable gravity: separate ascent/fall gravity for jump feel.
- Timers via float countdowns: fire rate, invulnerability, projectile lifetime.
- Collision layers/masks: separate terrain, player, enemies, projectiles.
- Procedural construction: 3D world script creates platforms/ramps/materials at runtime.
- Raycast aiming: 3D player projects a camera ray to find shot target.
- Simple FSM: flyer enemies switch between `IDLE`, `CHASE`, and `ATTACK`.

## 2D Scripts

### `scripts/player/sandbox_player_controller.gd`
Extends `CharacterBody2D`.

Signals:
- `stats_changed(health, max_health, ammo, max_ammo)`: HUD update.
- `died`: world reload/respawn hook.

Main functions:
- `_ready`: joins player group, computes jump values, initializes health/ammo.
- `_physics_process`: calls jump, movement, gravity, weapon, damage, visual updates.
- `respawn`: resets position, velocity, timers, health, ammo.
- `set_respawn_position`: stores spawn point.
- `read_input`: reads movement, jump buffer, jump cut, and shooting.
- `update_jump_timers`: manages coyote timer.
- `jump`: applies jump velocity and stretch.
- `apply_horizontal_movement`: acceleration/deceleration and sprint.
- `apply_gravity`: ascent/fall gravity and max fall speed.
- `update_weapon`: fire cooldown.
- `shoot`: instantiates projectile and sends muzzle/target.
- `update_damage_contacts`: detects enemy slide collisions.
- `take_damage`: health, invulnerability, death signal.
- `emit_stats_changed`: emits HUD values.
- `recalculate_jump_values`: derives velocity/gravity from jump height/time.
- `update_visuals`: sprite texture, squash/stretch, invulnerability flash.

### `scripts/world/sandbox_world.gd`
Extends `Node2D`.

Functions:
- `_ready`: wires player, goal, HUD, spawn, completion panel.
- `_physics_process`: reset key, timer, fall reset.
- `update_player_stats`: writes life/ammo labels.
- `complete_stage`: stops timer and shows completion UI.
- `reload_stage`: reloads current scene.
- `format_time`: centisecond timer formatting.

### `scripts/props/moving_platform.gd`
Extends `AnimatableBody2D`.

Functions:
- `_ready`: stores base position.
- `_physics_process`: moves platform along `travel` using sine easing.

### `scripts/props/respawn_hazard.gd`
Extends `Area2D`.

Functions:
- `_ready`: connects `body_entered`.
- `on_body_entered`: calls `respawn` on bodies that support it.

### `scripts/props/goal.gd`
Extends `Area2D`.

Signal:
- `reached`: emitted once when player reaches goal.

Functions:
- `_ready`: connects `body_entered`.
- `on_body_entered`: checks `codex_sandbox_player`, emits `reached` once.

### `scripts/combat/player_projectile.gd`
Extends `Area2D`.

Functions:
- `_ready`: connects body/area hit signals.
- `_physics_process`: moves projectile and expires lifetime.
- `fire`: sets start position, normalized direction, rotation.
- `on_body_entered`: damages enemies or frees on terrain.
- `on_area_entered`: damages enemy areas if possible.

### `scripts/combat/enemy_projectile.gd`
Extends `Area2D`.

Functions:
- `_ready`: connects body hits.
- `_physics_process`: moves and expires.
- `fire`: sets start position, normalized direction, rotation.
- `on_body_entered`: damages player or frees on terrain.

### `scripts/enemies/enemy_base.gd`
Extends `CharacterBody2D`.

Functions:
- `_ready`: initializes health, group, base color.
- `_physics_process`: applies gravity, movement, hit recovery.
- `take_damage`: reduces health, flashes/squashes, frees on death.
- `recover_hit_squash`: returns sprite scale/color toward normal.

### `scripts/enemies/enemy_patroller.gd`
Extends `enemy_base.gd`.

Functions:
- `_ready`: stores start position.
- `_physics_process`: patrols left/right inside patrol distance.

### `scripts/enemies/enemy_hopper.gd`
Extends `enemy_base.gd`.

Functions:
- `_ready`: stores start position and timer.
- `_physics_process`: hops on floor, flips direction at patrol bounds.

### `scripts/enemies/enemy_turret.gd`
Extends `enemy_base.gd`.

Functions:
- `_physics_process`: rotates/scans by sine wave.

### `scripts/enemies/enemy_flyer.gd`
Extends `enemy_base.gd`.

Functions:
- `_ready`: disables gravity, stores debug visuals, finds player.
- `_physics_process`: player lookup, FSM, movement, shooting, debug update.
- `find_player`: finds first `codex_sandbox_player`.
- `update_state`: transitions between idle/chase/attack.
- `update_movement`: follows/backs away to preferred distance.
- `update_shooting`: instantiates enemy projectile on interval.
- `set_state`: updates state.
- `update_state_label`: writes debug label.
- `update_debug`: updates aggro rings.
- `make_circle_polygon`: builds debug circle points.

## 3D Scripts

### `scripts_3d/player/sandbox_player_controller_3d.gd`
Extends `CharacterBody3D`.

Signals:
- `stats_changed(health, max_health, ammo, max_ammo)`.
- `died`.

Functions:
- `_ready`: group setup, jump values, health/ammo, visible mouse.
- `_input`: middle mouse capture toggle, escape release, mouse-look.
- `_physics_process`: input, camera, movement, gravity, weapon, damage, visuals.
- `set_respawn_position`: stores spawn.
- `respawn`: resets player state.
- `read_input`: jump buffer/cut and shooting.
- `update_jump_timers`: coyote timer.
- `jump`: applies upward velocity.
- `update_camera_roots`: applies yaw/pitch.
- `toggle_mouse_capture`: lock/unlock mouse.
- `capture_mouse`: captured mouse mode.
- `release_mouse_capture`: visible mouse mode.
- `apply_movement`: WASD movement relative to yaw, sprint, air control.
- `apply_gravity`: upward/falling gravity.
- `update_weapon`: fire cooldown.
- `shoot`: instantiates projectile.
- `get_aim_point`: camera raycast to target point.
- `update_damage_contacts`: enemy collision damage/knockback.
- `take_damage`: health/invulnerability/death.
- `emit_stats_changed`: HUD signal.
- `recalculate_jump_values`: derives jump values.
- `update_visuals`: squash/stretch and damage transparency.

### `scripts_3d/world/sandbox_world_3d.gd`
Extends `Node3D`.

Functions:
- `_ready`: clear color, build course, wire player/goal/HUD.
- `_physics_process`: reset key, timer, fall respawn.
- `update_player_stats`: HUD labels.
- `complete_stage`: stop timer, release mouse, show completion.
- `reload_stage`: reload current scene.
- `format_time`: centisecond timer formatting.
- `build_course`: procedural course setup.
- `create_platform`: builds `StaticBody3D`, collision, mesh, material.
- `create_ramp`: platform with Z rotation.
- `create_backstop`: simple wall platform.
- `create_hazard`: instantiates hazard and scales it.
- `create_moving_platform`: instantiates moving platform and configures travel.
- `create_enemy`: instantiates enemy scene.
- `make_material`: creates `StandardMaterial3D`.

### `scripts_3d/props/moving_platform_3d.gd`
Extends `AnimatableBody3D`.

Functions:
- `_ready`: stores base position.
- `_physics_process`: sine movement along `travel`.

### `scripts_3d/props/respawn_hazard_3d.gd`
Extends `Area3D`.

Functions:
- `_ready`: connects `body_entered`.
- `on_body_entered`: calls `respawn` on compatible body.

### `scripts_3d/props/goal_3d.gd`
Extends `Area3D`.

Signal:
- `reached`: emitted once.

Functions:
- `_ready`: connects `body_entered`.
- `on_body_entered`: checks player group and emits `reached`.

### `scripts_3d/combat/player_projectile_3d.gd`
Extends `Area3D`.

Functions:
- `_ready`: connects body/area hits.
- `_physics_process`: moves and expires.
- `fire`: sets position, direction, look-at orientation.
- `on_body_entered`: damages enemy bodies or frees.
- `on_area_entered`: damages enemy areas.

### `scripts_3d/combat/enemy_projectile_3d.gd`
Extends `Area3D`.

Functions:
- `_ready`: connects body hits.
- `_physics_process`: moves and expires.
- `fire`: sets position, direction, look-at orientation.
- `on_body_entered`: damages player or frees.

### `scripts_3d/enemies/enemy_base_3d.gd`
Extends `CharacterBody3D`.

Functions:
- `_ready`: group setup, health, material lookup.
- `_physics_process`: gravity, movement, hit recovery.
- `take_damage`: health, flash/squash, death.
- `recover_hit_squash`: restores scale/material color.

### `scripts_3d/enemies/enemy_patroller_3d.gd`
Extends `enemy_base_3d.gd`.

Functions:
- `_ready`: stores start X.
- `_physics_process`: patrols on X axis.

### `scripts_3d/enemies/enemy_hopper_3d.gd`
Extends `enemy_base_3d.gd`.

Functions:
- `_ready`: stores start X and timer.
- `_physics_process`: hops while patrolling.

### `scripts_3d/enemies/enemy_turret_3d.gd`
Extends `enemy_base_3d.gd`.

Functions:
- `_physics_process`: rotates by sine scan.

### `scripts_3d/enemies/enemy_flyer_3d.gd`
Extends `enemy_base_3d.gd`.

Functions:
- `_ready`: disables gravity, finds player.
- `_physics_process`: state, movement, shooting, color update.
- `find_player`: finds first `codex_sandbox_player`.
- `update_state`: idle/chase/attack transitions.
- `update_movement`: 3D follow/back-away movement.
- `update_shooting`: fires enemy projectile.
- `update_state_color`: material color by state.
