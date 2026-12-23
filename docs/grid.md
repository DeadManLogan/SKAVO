# Grid

## Cells
A cell is a `Vector2i(x, y)`, with `(0, 0)` at the top-left, `x` to the right and `y` down, the same as Godot's 2D axes. The same type is used everywhere: grid logic, click-to-cell conversion and, later, artifact positions. That avoids converting between representations.

## DigGrid (`scripts/grid/dig_grid.gd`)
The logic side of the grid. `class_name DigGrid`, `extends RefCounted`, no Node or scene dependency.

```gdscript
var grid := DigGrid.new(8, 8, 12)  # width, height, dig limit
grid.is_in_bounds(Vector2i(8, 0))  # false
grid.dig(Vector2i(0, 0))           # true
grid.dig(Vector2i(0, 0))           # false, already dug
grid.is_dug(Vector2i(0, 0))        # true
grid.digs_left()                   # 11
grid.bury(Artifact.load_all(), 10) # 10 random undug cells, each with a random artifact
grid.artifact_at(Vector2i(3, 5))   # an Artifact, or null
grid.closest_unfound_distance(Vector2i(0, 0))  # e.g. 2, or DigGrid.NO_ARTIFACT (-1)
grid.buried_count()                # 10
grid.found_artifacts()             # finds in dig order, e.g. [denarius, lamp, denarius]
```

- `width`, `height`: grid size in cells.
- `dig_limit`: how many digs the run allows. See [run.md](run.md).
- `is_in_bounds(cell)`: whether a cell is inside the grid.
- `is_dug(cell)`: whether the cell has been dug.
- `digs_left() -> int`: `dig_limit - _dug.size()`. Every dug cell used exactly one dig, so there's no separate counter.
- `dig(cell) -> bool`: marks the cell dug. It returns `false` and changes nothing if no digs are left or the cell is out of bounds or already dug, so callers only react to real digs, and off-grid clicks need no separate check.

- `bury(artifacts: Array[Artifact], count: int)`: buries artifacts at run start. See [Burial](#burial).
- `artifact_at(cell) -> Artifact`: the artifact buried in that cell, or `null`.
- `closest_unfound_distance(from) -> int`: distance from `from` to the nearest buried cell that isn't dug, or `NO_ARTIFACT` (-1) if none are left. See [Closest-artifact hint](#closest-artifact-hint).
- `buried_count() -> int`: how many cells have an artifact this run.
- `found_artifacts() -> Array[Artifact]`: one entry per dug cell with an artifact, in dig order. `_dug` is a Dictionary, and Godot Dictionaries keep insertion order, so dig order needs no extra state. A duplicate find appears once per cell. Used by the run-end summary ([run.md](run.md#run-end-summary)).

Dug cells are stored in `_dug: Dictionary[Vector2i, bool]`, used as a set: a cell is dug if it's a key. Burials are stored in `_buried: Dictionary[Vector2i, Artifact]`, keyed by the same `Vector2i`. `DigGrid` is the source of truth for dug state and burials. `class_name` registers it globally, so no `preload` is needed.

### Burial
`bury()` lists the undug cells, shuffles them with `Array.shuffle()`, and puts an artifact in each of the first `count` cells. Each cell gets its own `artifacts.pick_random()` from the full pool, so the same artifact can be buried in several cells. Every pick has an equal chance for each artifact in the pool.

- Cells are distinct: one artifact per cell at most. Shuffling and taking the first `count` never needs a retry, unlike picking random cells until a free one turns up.
- Duplicates are a design choice: a run of 10 picks from a pool of 10 averages about 6.5 different kinds. Rarity tiers (post-MVP) would replace `pick_random()` with a weighted pick, and nothing outside `bury()` changes.
- `count` is a parameter, not a `DigGrid` field. The caller decides how many artifacts a run gets, and the grid logic doesn't assume the pool size.
- If `count` is more than the free cells, it buries as many as fit and calls `push_warning()`. An empty pool buries nothing, also with a warning. Warnings show in the Debugger → Errors tab.
- It uses the global RNG, which Godot 4 seeds randomly at startup, so every run differs. No seed is passed in, because nothing needs reproducible layouts yet.
- It's separate from `_init`, so a grid can be created without artifacts.
- The `.tres` resources are shared instances (see [artifacts.md](artifacts.md)). `_buried` only holds references to them, and run state like "found" is never written into them.

### Closest-artifact hint
`closest_unfound_distance(from)` loops over the keys of `_buried`, skips the dug ones, and returns the smallest distance. Unfound artifacts are derived (buried and not dug), so there's no found set to keep in sync. A loop over at most 64 cells per dig needs no spatial structure.

The distance is **Chebyshev**, `max(|dx|, |dy|)`, in `_chebyshev_distance()`. Diagonals count as 1, so distance N is the square ring of 8N cells around `from`, and 1 means touching. Square rings are easy to picture on a grid. **Manhattan** (`|dx| + |dy|`) would give diamond rings of 4N cells, so each hint would say more but be harder to read. If playtesting ever shows the hint is too vague, swapping the metric only changes `_chebyshev_distance()`.

The distance is measured from the tile just dug, not from all dug tiles, so the player can link each number to one tile. `NO_ARTIFACT` is returned once everything is found, and the UI decides what to show for it.

## Tile (`scripts/tile.gd`, `scenes/tile.tscn`)
A `Sprite2D` whose texture is the terrain strip, `art/terrain/terrain.png`. **Centered** is off, so the node's position is the tile's top-left corner, the same as `DigSite.cell_to_local()`.

The strip is a row of `SIZE` x `SIZE` frames. The fixed frames come first, then any number of dirt variants (see the [art brief](art-brief.md#terrain-tiles)):

| Frame | Constant | Shows |
|---|---|---|
| 0 | `DUG_FRAME` | Dug ground |
| 1 | `FIND_FRAME` | Dug ground with a generic find |
| 2 and up | `FIRST_DIRT_FRAME` | Undug dirt variants |

- `_ready()` sets `hframes` from the texture's width (`width / SIZE`), then picks a random dirt frame. Adding a dirt variant only means re-exporting the PNG with an extra frame at the end. No code or scene change is needed. The `hframes` saved in `tile.tscn` is only for the editor preview.
- `set_dug(has_find: bool)` switches to the find or dug frame and plays the hit flash. The frame only controls the look. `DigGrid` holds the real state.
- `@warning_ignore("integer_division")` silences GDScript's warning for `int / int`. The division is meant to drop the remainder, and the strip's width is always a multiple of 32 anyway.
- Neighboring dug tiles merge into one pit, because the dug frame is plain and seamless. Pit walls are planned for later (see [Pit walls](#pit-walls-after-the-mvp)).

The tile on the grid shows a generic find frame, not the found artifact's sprite. Artifact sprites are 64x64 (see [artifacts.md](artifacts.md#sprites)) and don't fit a 32 px tile without downscaling, which pixel art can't take. The popup is where the artifact itself is shown.

`Tile.SIZE` is the single source of truth for tile size.

### Hit flash (`shaders/tile_flash.gdshader`)
Every dug tile flashes white and fades back over `flash_duration` (`@export` on Tile, 0.2 s in `tile.tscn`). The shader blends the tile toward white by `flash_amount` (0 = normal, 1 = solid white), and `_flash()` sets it to 1 and tweens it to 0.

- A shader, not `modulate`: `modulate` multiplies the colors, so it can only darken. It can't turn the dark dug frame white.
- The ShaderMaterial in `tile.tscn` has **Local To Scene** on, so each of the 64 instances gets its own copy and only the dug tile flashes. Without it, all tiles share one material and the whole grid flashes. Canvas shaders have no per-instance uniforms, so a material per tile is the way to do it, and 64 materials cost nothing here.
- On a find, the popup opens at once, so the flash happens under the blur. The planned dig animation (roadmap feature 14) decides whether the flash stays.

## DigSite (`scripts/dig_site.gd`, `scenes/dig_site.tscn`)
A `Node2D` that owns a `DigGrid` and spawns one Tile per cell in `_ready()`. The tiles exist only at runtime: the saved scene is just the root node, and you can see the tiles in the Remote scene tree while the game runs.

`_ready()` creates the grid, buries `Artifact.load_all()` with `artifacts_per_run`, and spawns the tiles.

| Setting | Kind | Default | Why |
|---|---|---|---|
| `dig_limit` | `@export` | 12 | Tuning, change it in the Inspector to test. See [run.md](run.md). |
| `artifacts_per_run` | `@export` | 10 | Tuning, see [run.md](run.md#balance). |
| `GRID_SIZE` | `const` | 8x8 | The layout in `main.tscn` (grid position, side panel at x 308) assumes a 256 px grid, so changing it isn't a simple tweak. |

To change an exported value, select **DigSite** in `main.tscn` and edit it in the Inspector. The value is saved as an override in `main.tscn`, the script keeps the default, and the revert arrow restores it. Exported values are applied before `_ready()`, so the grid uses the Inspector value.

To test finds quickly, raise **Artifacts Per Run** (up to 64) in the Inspector, then revert it.

- `cell_to_local(cell) -> Vector2`: `cell * Tile.SIZE`, in DigSite's local space.
- `local_to_cell(pos) -> Vector2i`: the inverse, using `floor` so positions above or left of the grid give negative cells, which `is_in_bounds` rejects.
- `_tiles: Dictionary[Vector2i, Tile]`: filled in `_spawn_tiles()`, so the clicked cell's tile can be updated.

The helpers work in local space, not global, because DigSite is offset in Main. Moving DigSite doesn't affect them.

### Digging
`_unhandled_input` takes left mouse **presses** (not releases, so a click can't be dragged onto another tile). It converts the click with `local_to_cell(make_input_local(event).position)` and calls `_try_dig(cell)`. When `grid.dig(cell)` returns `true`, `_try_dig` looks up `grid.artifact_at(cell)`, calls `set_dug(artifact != null)` on the tile and plays `Sfx.play_dig()`, plus `Sfx.play_find()` on a find (see [audio.md](audio.md)). It emits `artifact_found(artifact, cell)` if there was one, then `digs_left_changed(digs_left)`, then `hint_changed(grid.closest_unfound_distance(cell))`, then `run_ended` if that was the last dig (see [run.md](run.md) for why that order). A failed dig emits nothing.

A find isn't stored anywhere: it's a cell that's both buried and dug, the same way `digs_left()` is derived from `_dug`. Unfound artifacts are the buried cells that aren't dug.

- `make_input_local(event)` transforms the event's own position into DigSite space, including the viewport stretch. It's preferred over polling `get_local_mouse_position()` inside an input handler.
- `_unhandled_input` runs after GUI, so any Control under the mouse with Mouse Filter = Stop takes the click and nothing gets dug. That's intended for blocking UI like the popup. Decorative Controls must be set to Ignore (see [architecture.md](architecture.md)).
- Clicks only line up with the grid at 1x scale or more. `scripts/main.gd` stops the window from shrinking below 640x360 (see [project-setup.md](project-setup.md)).

In `main.tscn`, DigSite sits at (52, 52): the 256 px grid is centered vertically in the 360 px viewport, with the same 52 px margin on the left. x 308–640 is reserved for the side panel.

## Per-tile nodes vs `TileMapLayer`
Tiles are one node each, not cells in a `TileMapLayer`. Both can use the same Aseprite sprite sheet, so this is about structure, not art.

| | Per-tile nodes (chosen) | `TileMapLayer` |
|---|---|---|
| Per-tile effects (hit flash, tweens) | Change `modulate` or tween that node | Awkward: cells aren't nodes, so it needs alternative tiles or overlay nodes |
| Changing a tile's state | Set `frame` on its Sprite2D | `set_cell()` with other atlas coordinates |
| Painting a layout in the editor | No, tiles are spawned in code | Yes, but useless for a generated 8x8 grid |
| Autotiled edges (dug holes blending into the dirt around them) | Manual | Built in with terrain sets |
| Performance | Fine up to thousands of nodes | Batched, scales to huge maps |

The MVP needs per-tile effects and has 64 tiles, so nodes win. **Reconsider only if** the art pass wants autotiled dug-hole edges, or the grid grows a lot. Switching is cheap: only `tile.gd` and `DigSite._spawn_tiles()` touch rendering, and the grid logic doesn't change.

## Terrain art
Exported from Aseprite with **File → Export Sprite Sheet**, sheet type "Horizontal Strip", no padding. Specs: [art-brief.md](art-brief.md#terrain-tiles).

### Pit walls (after the MVP)
The dug frame is plain and seamless, so neighboring dug cells merge into one pit with no walls. Walls can't be baked into the dug frame: every dug tile would draw its own, and a 2x2 pit would show as four boxes. Baking every combination of neighbors would take 16 dug frames and still need a neighbor check.

The plan for later: a separate `terrain_walls.png` with see-through wall pieces, drawn over a dug cell on each side that touches undug dirt. Each Tile would get wall sprites that DigSite turns on and off after a dig, for the dug cell and its 4 neighbors. That needs:
- **Corner pieces** where two walls meet, plus checking the diagonal neighbors for the small dirt corner that pokes into an L-shaped pit. That's close to autotiling, so compare it with `TileMapLayer` terrain sets first (see [Per-tile nodes vs `TileMapLayer`](#per-tile-nodes-vs-tilemaplayer)).
- **A grid-border rule:** whether cells outside the 8x8 grid count as undug dirt, which would put walls along the outer edge.

It's deferred because the MVP works without it, and deferring costs nothing: `terrain.png` and its frame order don't change, and the find in frame 1 already sits at least 6 px from the edges, so walls won't cover it.
