# Level Transition System UML

This design fits the current project shape:

- Main level scene: `scenes/world/subway_world.tscn`
- World controller: `scenes/world/subway_world.gd`
- Player scene: `scenes/player/player.tscn`
- Player scripts: `scenes/player/player.gd` or `scenes/player/player_state_machine.gd`
- Scene groups live under `Entities` and `Bullets`

## Class Diagram

```mermaid
classDiagram
	direction LR

	class LevelManager {
		-current_level: Node
		-current_level_path: String
		-player: Player
		+change_level(target: LevelTransitionData) void
		-load_level(scene_path: String) Node
		-place_player(spawn_id: String) void
		-clear_runtime_nodes() void
	}

	class LevelTransitionArea {
		+target_scene: PackedScene
		+target_scene_path: String
		+target_spawn_id: String
		+transition_id: String
		+enabled: bool
		+body_entered(body: Node) void
		-transition_requested(data: LevelTransitionData)
	}

	class LevelTransitionData {
		+scene_path: String
		+spawn_id: String
		+transition_id: String
	}

	class SpawnPoint {
		+spawn_id: String
		+facing_direction: Vector2
		+get_spawn_position() Vector2
	}

	class LevelRoot {
		+Entities: Node
		+Bullets: Node
		+SpawnPoints: Node
		+Transitions: Node
		+get_spawn_point(spawn_id: String) SpawnPoint
	}

	class Player {
		+global_position: Vector2
		+velocity: Vector2
		+set_spawn_state(direction: Vector2) void
	}

	LevelTransitionArea --> LevelTransitionData : creates
	LevelTransitionArea --> Player : detects
	LevelTransitionArea ..> LevelManager : emits transition_requested
	LevelManager --> LevelRoot : loads/replaces
	LevelManager --> SpawnPoint : finds by spawn_id
	LevelManager --> Player : repositions
	LevelRoot o-- SpawnPoint
	LevelRoot o-- LevelTransitionArea
```

## Sequence Diagram

```mermaid
sequenceDiagram
	actor Player
	participant Transition as LevelTransitionArea
	participant Manager as LevelManager
	participant Tree as SceneTree
	participant Level as New LevelRoot
	participant Spawn as SpawnPoint

	Player->>Transition: enters Area2D
	Transition->>Transition: validate body is Player
	Transition->>Manager: transition_requested(data)
	Manager->>Player: disable input / freeze motion
	Manager->>Manager: clear_runtime_nodes()
	Manager->>Tree: load target scene
	Tree-->>Manager: new LevelRoot
	Manager->>Manager: remove old level
	Manager->>Tree: add new LevelRoot
	Manager->>Level: get_spawn_point(data.spawn_id)
	Level-->>Manager: SpawnPoint
	Manager->>Spawn: get_spawn_position()
	Spawn-->>Manager: Vector2
	Manager->>Player: set global_position
	Manager->>Player: reset velocity / facing
	Manager->>Player: enable input
```

## State Diagram

```mermaid
stateDiagram-v2
	[*] --> Ready
	Ready --> TransitionRequested: Player enters LevelTransitionArea
	TransitionRequested --> FadeOut: request accepted
	FadeOut --> UnloadCurrentLevel: fade finished
	UnloadCurrentLevel --> LoadNextLevel
	LoadNextLevel --> PlacePlayer
	PlacePlayer --> FadeIn
	FadeIn --> Ready

	TransitionRequested --> Ready: invalid body or disabled area
	LoadNextLevel --> Error: scene load failed
	PlacePlayer --> Error: spawn_id missing
	Error --> Ready: fallback handled
```

## Suggested Scene Shape

Each level should have the same top-level structure:

```text
LevelRoot
├── Layers
├── Entities
│   └── Player
├── Bullets
├── SpawnPoints
│   ├── Spawn_Start
│   └── Spawn_SubwayExit
└── Transitions
    ├── Door_To_Subway
    └── Door_To_Street
```

## Build Notes

Use `LevelTransitionArea` as an `Area2D` with a `CollisionShape2D`. Export the target scene path and target spawn id:

```gdscript
@export_file("*.tscn") var target_scene_path: String
@export var target_spawn_id: String
```

Use `SpawnPoint` as a `Marker2D`:

```gdscript
@export var spawn_id: String
@export var facing_direction := Vector2.RIGHT
```

The `LevelManager` can be an autoload singleton, or it can live on the root world scene. For this project, an autoload is cleaner once you have more than one level.

Important behavior:

- Only `Player` should trigger level transitions.
- Transition areas should emit a signal instead of changing scenes directly.
- The manager owns scene loading, player placement, and cleanup.
- Clear transient nodes like bullets/explosions during transition.
- Use `spawn_id`, not hardcoded positions, so both levels can choose where the player appears.
