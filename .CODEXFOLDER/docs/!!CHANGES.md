# !!CHANGES

## Timeline

### 2026-05-24
- Moved unused scripts `scenes/test.gd` and `scenes/player_script.gd` into `to_be_deleted/`.
- Reorganized active files into domain folders: `scenes/player/`, `scenes/ui/`, `scenes/projectiles/`, `scenes/world/`, `scenes/debug/`, and `resources/debug/`.
- Added `.CODEXFOLDER/docs/LevelTransitionUML.md` with class, sequence, and state diagrams for a build-it-yourself level transition system.

### 2026-05-23
- Added `scenes/test_state_machine.gd`, a copied rewrite of `scenes/test.gd` using IDLE/RUN/JUMP/DASH states.
- Hooked `scenes/test_state_machine.gd` to update `Player.tscn`'s `DEBUG/State_Machine` label with the current state.

### 2026-05-18
- Added root `AGENTS.md` with repo-agent rules.
- Created `.CODEXFOLDER/` for agent notes and playground work.
- Added `.CODEXFOLDER/!!Memories.md`.
- Added `.CODEXFOLDER/README.md`.
- Added this timeline at `.CODEXFOLDER/docs/!!CHANGES.md`.
- Copied `made-with-codex/` into `.CODEXFOLDER/Projects/TEST1/`.
- Added TEST1 docs: script reference and Mermaid UML overview.
- Retargeted TEST1 `.gd`, `.tscn`, and docs from `res://made-with-codex` to `res://.CODEXFOLDER/Projects/TEST1`.
- Renamed agent folder convention from `x_CODEXFOLDER/` to hidden `.CODEXFOLDER/`.
- Added `.CODEXFOLDER/docs/SnacksHotkeys.md` for LazyVim/Snacks shortcuts.
- Added `.CODEXFOLDER/Projects/JRPG/`, a self-contained JRPG demo with overworld, interiors, NPCs, shop, arena enemies, and battle screen.
- Made JRPG battle UI responsive and enabled resizable canvas stretch in `project.godot`.
- Fixed JRPG RUN flow by removing delayed emit and loosening battle result message array typing.
- Reworked JRPG UI styling with shared framed panels, animated shader backdrops, HP/MP bars, styled command buttons, and themed shop/message prompts.
