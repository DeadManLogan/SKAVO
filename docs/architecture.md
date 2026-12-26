# Architecture

## Folder layout
```
res://
├── scenes/          .tscn files (title_menu, main, dig_site, tile, artifact_popup, run_summary, collection_screen, collection_entry, sfx)
├── scripts/         scripts attached to scenes (rendering, input, UI)
│   ├── grid/        plain GDScript logic classes, no Node dependency
│   └── artifacts/   Artifact Resource script and its loader
├── data/artifacts/  one .tres per artifact
├── shaders/         .gdshader files (screen_blur for the popup and summary backdrops)
├── audio/sfx/       sound effects (WAV), specs in sound-brief.md
└── art/             exported art: artifacts/ (64x64 sprites), terrain/ (tile strip, dig animation strip), ui/ (tile highlight, cursors, panel, buttons, theme.tres), fonts/ (Alegreya + OFL.txt)
```
Only folders that contain files are tracked by git.

## Principles

### Logic is separate from rendering
Game rules (bounds, dig state, artifact positions, distances) live in classes under `scripts/grid/` that extend `RefCounted`, not `Node`. Scene scripts own a logic instance, forward input to it, and draw its state.

Why: the rules can be read and tested without running a scene, and rendering can change (it went from placeholder squares to Aseprite sprites in feature 10) without touching them. `RefCounted` frees itself when unreferenced and can't be added to the scene tree by mistake.

### Content is data
Artifacts are a custom `Resource` (`Artifact`: name, era, sprite, blurb) saved as `.tres` files in `data/artifacts/`. `Artifact.load_all()` loads whatever is in that folder, so adding an artifact means adding one file with zero code changes. This is what keeps post-MVP content cheap. See [artifacts.md](artifacts.md).

### Nodes talk through signals
A child emits a signal and its parent (or whoever instanced it) connects to it. Avoid `get_node("../../Something")` style lookups. Parents may call methods on their own children directly. This keeps scenes reusable and their dependencies visible in one place.

Connections are made in the editor (Node dock → Signals) and saved in the parent's scene, as `[connection]` entries in `main.tscn`. The emitter never references the listener: `DigSite` only declares and emits its signals and doesn't know `Main` exists. `emit()` is synchronous. It calls every connected handler right away, in connection order, and returns once they've all run, so the code after `emit()` sees whatever the handlers changed.

### Input: game clicks go through `_unhandled_input`
Godot delivers input in order: `_input`, then GUI (Controls), then `_unhandled_input`. Game clicks (digging) are read in `_unhandled_input`, so any Control under the mouse with **Mouse → Filter = Stop** (the default for `ColorRect`, `Panel`, `Button`) swallows the click first. That's what we want for real UI like the found-artifact popup, which then blocks digging with no extra code. Decorative Controls that cover the grid or the screen (like `Background`) must be set to **Filter = Ignore**, or clicks never reach the game.

### Screen-space UI goes on a CanvasLayer
A Control's anchors are relative to its parent's rect. A `Node2D` parent (like `Main`) has no rect, so anchor presets such as Full Rect resolve to 0x0 at the origin, and a Full Rect child under it ends up with no size. A Control only uses the viewport as its anchor rect when it has no CanvasItem parent, which is the case directly under a `CanvasLayer`. Full-screen UI (the found-artifact popup and the run summary) therefore lives under `PopupLayer` (CanvasLayer, layer 1). A layer above 0 also draws above the game regardless of tree order. `SidePanel`, `MuteButton` and `Background` sit directly under `Main` without anchors, at fixed offsets, so they don't need a layer.

### Tuning values are exported
Gameplay numbers that are worth tweaking while testing (digs per run, artifacts per run) are `@export` vars on the node that owns them, so they can be changed in the Inspector without editing code. A typed value is only committed on Enter or when the field loses focus: pressing F5 while still typing runs with the old value. Values that never change, or that other code depends on (`Tile.SIZE`, `GRID_SIZE` while the layout assumes 256 px), stay `const`. Logic classes in `scripts/grid/` never hard-code these values. They receive them through constructor or method arguments.

### A run is one scene
All run state (the `DigGrid`, tiles, labels, popups) lives in `main.tscn`, and "Dig again" restarts with `get_tree().reload_current_scene()`. The title menu is a separate scene, and Play and Menu switch between the two (see [title-menu.md](title-menu.md#moving-between-scenes)). The scene file is the starting state, so nothing needs reset code. State that must outlive a run can't live in the scene and goes in an autoload. See [run.md](run.md#restart).

### Autoloads: only for what outlives the scene
An autoload is a node Godot adds above the main scene at startup and keeps across scene reloads, reachable from any script by its name. Use one only for something that must survive "Dig again" or be reachable from every scene. Everything else stays in the scene and talks through signals.

- `Sfx` (`scenes/sfx.tscn`): sound effect players and the mute. It must survive the reload so a click isn't cut off, and every scene plays sounds. Scripts call it directly (`Sfx.play_dig()`): it's a service, not a node in the tree, so the signals rule doesn't apply. See [audio.md](audio.md).
- `GameCursor` (`scripts/game_cursor.gd`): the mouse cursors, rescaled with the window in every scene. Nothing calls it. See [cursor.md](cursor.md).
- `SaveGame` (`scripts/save_game.gd`): how often each artifact was found, and the mute, kept in `user://save.cfg`. See [saving.md](saving.md).

Register an autoload before writing code that uses it. A script that references an unregistered autoload doesn't compile, and saving a scene while one of its scripts is broken drops that script's signal connections (see [audio.md](audio.md#pitfall-register-an-autoload-before-code-uses-it)).

### Simplest thing that works
No managers, event buses or state machines until a feature actually needs one, and autoloads only for what must outlive the scene (above). Each feature adds only what it needs.

## Scene tree (current)
The autoloads are always there. Below them is one current scene, either `TitleMenu` or `Main`.
```
Sfx (Node)                  autoload, scenes/sfx.tscn: sound effect players, kept across reloads (see audio.md)
GameCursor (Node)           autoload, scripts/game_cursor.gd: mouse cursors, scaled with the window (see cursor.md)
SaveGame (Node)             autoload, scripts/save_game.gd: finds and mute, saved to user:// (see saving.md)

TitleMenu (Control)         scenes/title_menu.tscn, the project's main scene, scripts/title_menu.gd (min window size, Play, Collection; see title-menu.md)

Main (Node2D)               scenes/main.tscn, a run, scripts/main.gd (side-panel UI, mute button, recording finds, opening the collection, restart, back to the menu)
├── Background (ColorRect)  640x360, #3b2f2a, Mouse Filter = Ignore
├── DigSite (Node2D)        scenes/dig_site.tscn, at (52, 52); signals → Main
│   ├── Highlight (Sprite2D) hover brackets, Z Index 1, hidden until the mouse is over a diggable cell
│   └── Tile x64 (Sprite2D) scenes/tile.tscn, terrain strip frame, spawned at runtime
├── Title (Label)           the game's name, at (52, 16)
├── SidePanel (PanelContainer)  at (340, 52), 248x112, Mouse Filter = Ignore
│   └── VBoxContainer
│       ├── %DigsLabel      "Digs left: N", text set by main.gd
│       ├── %HintLabel      "Nearest artifact: N tiles away", text set by main.gd
│       └── %RunOverLabel   "Out of digs", hidden until run_ended
├── MuteButton (Button)     at (340, 278), toggle, "Sound: On/Off", Focus Mode None; toggled → Main
├── PopupLayer (CanvasLayer)                layer 1, above the game
│   ├── ArtifactPopup (ColorRect)           scenes/artifact_popup.tscn, hidden until a find
│   └── RunSummary (ColorRect)              scenes/run_summary.tscn, hidden until run_ended; dig_again_pressed, collection_pressed, menu_pressed → Main
└── CollectionScreen (CanvasLayer)          layer 2, scenes/collection_screen.tscn, only while open; under TitleMenu when opened there (see collection.md)
```
Children draw in tree order, so Background must stay first. Screen layout: the grid takes x 52–308, and x 308–640 is the side panel (dig counter, run-over message, hint, mute button). See [grid.md](grid.md) and [run.md](run.md). The look of every Control comes from the project theme ([theme.md](theme.md)).
