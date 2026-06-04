# UML Overview

Mermaid class diagram for the copied scripts.

```mermaid
classDiagram
    class Node2D
    class Node3D
    class CharacterBody2D
    class CharacterBody3D
    class Area2D
    class Area3D
    class AnimatableBody2D
    class AnimatableBody3D

    class SandboxWorld2D {
        +fall_reset_y
        +_ready()
        +_physics_process(delta)
        +update_player_stats()
        +complete_stage()
        +reload_stage()
        +format_time()
    }

    class SandboxPlayer2D {
        +stats_changed
        +died
        +respawn()
        +set_respawn_position()
        +read_input()
        +jump()
        +shoot()
        +take_damage()
        +recalculate_jump_values()
    }

    class EnemyBase2D {
        +max_health
        +gravity
        +take_damage()
        +recover_hit_squash()
    }

    class Patroller2D
    class Hopper2D
    class Turret2D
    class Flyer2D {
        +find_player()
        +update_state()
        +update_movement()
        +update_shooting()
    }

    class PlayerProjectile2D {
        +fire()
        +on_body_entered()
        +on_area_entered()
    }

    class EnemyProjectile2D {
        +fire()
        +on_body_entered()
    }

    class Goal2D {
        +reached
        +on_body_entered()
    }

    class RespawnHazard2D {
        +on_body_entered()
    }

    class MovingPlatform2D {
        +travel
        +speed
    }

    class SandboxWorld3D {
        +build_course()
        +create_platform()
        +create_ramp()
        +create_hazard()
        +create_enemy()
        +make_material()
    }

    class SandboxPlayer3D {
        +stats_changed
        +died
        +_input(event)
        +toggle_mouse_capture()
        +apply_movement()
        +get_aim_point()
        +shoot()
        +take_damage()
    }

    class EnemyBase3D {
        +take_damage()
        +recover_hit_squash()
    }

    class Patroller3D
    class Hopper3D
    class Turret3D
    class Flyer3D {
        +find_player()
        +update_state()
        +update_movement()
        +update_shooting()
    }

    class PlayerProjectile3D {
        +fire()
        +on_body_entered()
        +on_area_entered()
    }

    class EnemyProjectile3D {
        +fire()
        +on_body_entered()
    }

    class Goal3D {
        +reached
        +on_body_entered()
    }

    class RespawnHazard3D {
        +on_body_entered()
    }

    class MovingPlatform3D {
        +travel
        +speed
    }

    Node2D <|-- SandboxWorld2D
    CharacterBody2D <|-- SandboxPlayer2D
    CharacterBody2D <|-- EnemyBase2D
    EnemyBase2D <|-- Patroller2D
    EnemyBase2D <|-- Hopper2D
    EnemyBase2D <|-- Turret2D
    EnemyBase2D <|-- Flyer2D
    Area2D <|-- PlayerProjectile2D
    Area2D <|-- EnemyProjectile2D
    Area2D <|-- Goal2D
    Area2D <|-- RespawnHazard2D
    AnimatableBody2D <|-- MovingPlatform2D

    Node3D <|-- SandboxWorld3D
    CharacterBody3D <|-- SandboxPlayer3D
    CharacterBody3D <|-- EnemyBase3D
    EnemyBase3D <|-- Patroller3D
    EnemyBase3D <|-- Hopper3D
    EnemyBase3D <|-- Turret3D
    EnemyBase3D <|-- Flyer3D
    Area3D <|-- PlayerProjectile3D
    Area3D <|-- EnemyProjectile3D
    Area3D <|-- Goal3D
    Area3D <|-- RespawnHazard3D
    AnimatableBody3D <|-- MovingPlatform3D

    SandboxWorld2D --> SandboxPlayer2D : stats/died
    SandboxWorld2D --> Goal2D : reached
    SandboxPlayer2D --> PlayerProjectile2D : instantiates
    Flyer2D --> EnemyProjectile2D : instantiates

    SandboxWorld3D --> SandboxPlayer3D : stats/died
    SandboxWorld3D --> Goal3D : reached
    SandboxWorld3D --> EnemyBase3D : instantiates
    SandboxWorld3D --> MovingPlatform3D : instantiates
    SandboxPlayer3D --> PlayerProjectile3D : instantiates
    Flyer3D --> EnemyProjectile3D : instantiates
```
