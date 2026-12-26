# Progress log

- [x] 1. Godot project setup
- [x] 2. Grid and dig-site scene
- [x] 3. Tile digging (click to dig)
- [x] 4. Dig limit and run-end state
- [x] 5. Artifact data definition (Resource)
- [x] 6. Artifact placement (random burial)
- [x] 7. Artifact discovery on dig
- [x] 8. Closest-artifact hint
- [x] 9. Found-artifact popup
- [x] 10. Placeholder-to-final art pass
- [x] 11. Run-end summary screen
- [x] 12. Restart / new run

Post-MVP plan, with each feature's starting scope: [roadmap.md](roadmap.md).

**v0.1: public test build**
- [x] 13. Sound effects and hit flash
- [x] 14. Tile clarity
- [x] 15. Custom cursor
- [x] 16. Collection and saving
- [x] 17. Title menu
- [x] 18. UI art pass
- [ ] 19. Web export and itch.io page

**v0.2: collection depth**
- [ ] 20. Rarity
- [ ] 21. More Roman artifacts

**v0.3: digging deeper**
- [ ] 22. Archaeology research and layer/tool design
- [ ] 23. Terrain layers
- [ ] 24. Tools
- [ ] 25. Natural finds

**v0.4: the world**
- [ ] 26. Site data
- [ ] 27. Second site
- [ ] 28. World map
- [ ] 29. Life around the dig site

**v0.5: the bag**
- [ ] 30. Bag design
- [ ] 31. Bag and shaped artifacts

## Open questions
- The game's final title. Needed before the public build (19), because the save folder is named after the project.

## Handoff notes (newest last)

### 1. Godot project setup
**Built:** Godot 4.6 project `SKAVO`, Compatibility renderer, git with Godot `.gitignore` and `.gitattributes`, pushed to `github.com/DeadManLogan/SKAVO` (`main`). The project runs and shows a background and a title label.

**Settings:** viewport 640x360, window override 1280x720, stretch mode `viewport`, scale mode `integer`, default texture filter Nearest. Tile size 32x32, so the 8x8 grid is 256x256 px. Details: [project-setup.md](project-setup.md).

**Structure:**
```
res://
├── scenes/main.tscn   (Main: Node2D > Background: ColorRect, Title: Label)
├── scripts/
├── data/artifacts/
└── art/
```
`main.tscn` is the main scene. Empty folders aren't tracked by git until they contain files.

**Decisions:**
- Layout plan: the grid on the left of the viewport, the hint and dig counter in a side panel later.
- Background color `#3b2f2a` and the Title label are placeholders.

**Next feature needs to know:** use the 32 px tiles and Nearest filter already configured, with placeholder colored squares and no real art. The grid logic class goes in `scripts/` as a plain GDScript class, separate from rendering.

### 2. Grid and dig-site scene
**Built:** F5 shows an 8x8 grid of tan placeholder tiles on the left of the screen, each a slightly different shade, with the "SKAVO" title above it. The grid is backed by `DigGrid`, which has no rendering code. No interaction yet.

**Structure:**
```
scripts/grid/dig_grid.gd   DigGrid (RefCounted): width, height, is_in_bounds(cell)
scripts/tile.gd            Tile (Node2D): SIZE = 32, draws one square in _draw()
scripts/dig_site.gd        DigSite (Node2D): owns a DigGrid, spawns tiles, cell_to_local / local_to_cell
scenes/tile.tscn           Tile
scenes/dig_site.tscn       DigSite (tiles are spawned at runtime, not saved in the scene)
scenes/main.tscn           Main > Background, DigSite (52, 52), Title (52, 16)
```

**Decisions:**
- 32x32 tiles: big enough for artifact sprites to read clearly.
- One node per tile instead of `TileMapLayer`: per-tile effects (dug look, hit flash) become a change on that node, and 64 nodes cost nothing.
- Grid on the left at (52, 52), with equal left, top and bottom margins. x 308–640 (332 px) is reserved for the side panel.
- `Tile.SIZE` is the single source of truth for tile size. DigSite uses it for cell/position conversion.
- The helpers are `cell_to_local` / `local_to_cell` (DigSite-local space), not "world", because DigSite is offset from the origin.

**Next feature needs to know (3, tile digging):**
- Clicks: convert with `local_to_cell(to_local(get_global_mouse_position()))`, then check `grid.is_in_bounds(cell)`. `local_to_cell` uses floor, so clicks above or left of the grid give negative cells and fail the bounds check.
- `DigGrid` has no per-cell state yet. Dug state goes there.
- DigSite doesn't keep references to its tiles by cell yet. Digging will need that lookup to update the clicked tile.
- `Tile` picks its shade once in `_ready()`. Any visual change needs `queue_redraw()`.

### 3. Tile digging (click to dig)
**Built:** Left-clicking an undug tile digs it, and it turns dark brown (`#4a3628`). Clicking a dug tile or off the grid does nothing. The window can't shrink below 640x360.

**Structure:**
```
scripts/grid/dig_grid.gd   + is_dug(cell), dig(cell) -> bool, _dug: Dictionary[Vector2i, bool] (used as a set)
scripts/tile.gd            + dug_color (@export), set_dug(); _draw() picks dirt or dug color
scripts/dig_site.gd        + _tiles: Dictionary[Vector2i, Tile], _unhandled_input, _try_dig(cell)
scripts/main.gd            new, on Main: sets the window's min size to the viewport size
scenes/main.tscn           Main gets main.gd; Background Mouse Filter = Ignore
```

**Decisions:**
- Clicks are read in `DigSite._unhandled_input`, not with an `Area2D` per tile: one handler, and UI with Mouse Filter = Stop (the popup in feature 9) blocks digging automatically.
- The click position comes from `make_input_local(event).position`, the event's own position in DigSite space, rather than polling the mouse.
- `dig()` returns `false` for out-of-bounds or already-dug cells, so DigSite needs no bounds check of its own.
- `Tile._is_dug` only controls the look. `DigGrid` owns the dug state.
- Background is set to Mouse Filter = Ignore. A full-screen `ColorRect` defaults to Stop and swallowed every click.
- Minimum window size of 640x360: below 1x, integer scaling crops the image and clicks land a row off. Game embedding in the editor is disabled, because the embedded window ignores `min_size` (see [project-setup.md](project-setup.md)).
- No `tile_dug` signal yet, because nothing listens for it.

**Next feature needs to know (4, dig limit and run-end):**
- A successful dig happens in `DigSite._try_dig()`, when `grid.dig(cell)` returns `true`. That's where to count digs and emit a signal (for example `tile_dug(cell)`) for the dig counter UI.
- Run-end must stop digging. The simplest way is a guard in `_try_dig` (or `DigGrid` refusing to dig) once the limit is reached.
- Any new UI Control placed over the grid blocks clicks unless its Mouse Filter is Ignore. Side-panel UI (x 308–640) doesn't overlap the grid.

### 4. Dig limit and run-end state
**Built:** Each run gets 12 digs. The side panel shows "Digs left: N", which counts down with each dig. At 0, "Out of digs" appears and clicks on the grid do nothing.

**Structure:**
```
scripts/grid/dig_grid.gd   + dig_limit (3rd _init arg), digs_left(); dig() refuses at 0
scripts/dig_site.gd        + DIG_LIMIT = 12, signals digs_left_changed(digs_left: int), run_ended
scripts/main.gd            + refs to DigSite and labels, signal handlers, _show_digs_left()
scenes/main.tscn           + DigsLabel (340, 52), RunOverLabel (340, 80, hidden); both DigSite signals connected to Main
```

**Decisions:**
- The limit lives in `DigGrid`, and `digs_left()` is `dig_limit - _dug.size()`, so there's no second counter to keep in sync.
- `DigSite` emits signals and `Main` owns the labels, so DigSite stays UI-free. `run_ended` is the hook for the feature 11 summary.
- Main sets the starting counter text in `_ready()` from `grid.digs_left()`, so 12 is only written in `DIG_LIMIT`.
- Signals are connected in the editor and saved in `main.tscn`.
- The run-end display is just a label. Summary is feature 11, restart is feature 12.

**Next feature needs to know (5, artifact data):**
- Feature 5 is independent of the run state: a `Resource` script and `.tres` files in `data/artifacts/`, and no scene changes are needed.
- Later features: `_try_dig` is where a successful dig happens (discovery in 7, hint in 8). Side-panel labels start at x 340, with the counter at y 52 and the run-over message at y 80. Put the hint (8) below those.
- Restart (12) needs a fresh `DigGrid` and tiles reset, plus `RunOverLabel` hidden again.

### 5. Artifact data definition (Resource)
**Built:** an `Artifact` Resource and the 10 Roman-era artifacts as `.tres` files. At F5, the Output panel lists all 10 (name, era, `sprite: false`). There's no on-screen change.

**Structure:**
```
scripts/artifacts/artifact.gd   Artifact (Resource): name, era, sprite: Texture2D, blurb (multiline); DIRECTORY; static load_all() -> Array[Artifact]
data/artifacts/*.tres           10 artifacts: amphora_handle, denarius, fibula, gaming_die, oil_lamp,
                                sigillata_sherd, sling_bullet, strigil, stylus, unguentarium
scripts/main.gd                 + TEMP _print_artifacts() called from _ready()
docs/artifacts.md, art-brief.md new
```

**Decisions:**
- `load_all()` uses `ResourceLoader.list_directory()`, not `DirAccess`, so it keeps working in exports where `.tres` files are remapped. Results are sorted by file name, and anything that isn't an `Artifact` is skipped with a warning.
- A `.tres` is the definition of a kind of find. `load()` caches, so all references share one instance, and per-run state (cell, found) never goes in the Resource.
- `era` is a display `String`. There's no `id`, because the file path is unique. Fields added later load with their default value in existing files.
- Blurb voice: a humorous archaeologist talking to a class, about 300 characters, covering what the object is, how it was used and one fun fact.
- The art is made in a separate art repo from [art-brief.md](art-brief.md), one 32x32 PNG per artifact named the same as its `.tres`, placed in `art/artifacts/`. `sprite` stays `null` until feature 10.
- Denarius was made in the editor. The other 9 were hand-written and have no `uid=` in their header yet. Godot adds one when each is saved in the editor, and nothing references them by UID.

**Next feature needs to know (6, artifact placement):**
- `Artifact.load_all()` returns the 10 artifacts. Call it once per run and bury each in a random undug cell.
- Burial positions are per-run state. Store them in the grid logic (`scripts/grid/`), for example as a `Dictionary[Vector2i, Artifact]` alongside `_dug`. Keep them out of the Resource.
- Remove the TEMP `_print_artifacts()` from `main.gd` once placement uses `load_all()`.
- The MVP has 10 artifacts on 64 cells with 12 digs. Placement must not assume the artifact count, because content will be added later.

### 6. Artifact placement (random burial)
**Built:** Each run buries 10 artifacts in 10 different random cells. Each cell gets an independent random pick, so duplicates can happen. Nothing changes on screen. F5 prints a TEMP burial map (`X`/`.` grid plus `(x, y) name` lines) to the Output panel. Digs per run and artifacts per run can be set in the Inspector on DigSite in `main.tscn`.

**Structure:**
```
scripts/grid/dig_grid.gd   + _buried: Dictionary[Vector2i, Artifact], bury(artifacts, count), artifact_at(cell), _undug_cells()
scripts/dig_site.gd        DIG_LIMIT const -> @export dig_limit (12); + @export artifacts_per_run (10);
                           _ready() buries Artifact.load_all(); + TEMP _print_burial_map()
scripts/main.gd            - TEMP _print_artifacts()
.claude/skills/start-feature/SKILL.md   + rule: export tuning values
```
No scene changes.

**Decisions:**
- Duplicates allowed (`pick_random()` per cell): a design choice, and weighted picks for rarity later only change `bury()`.
- Distinct cells via `shuffle()` + first `count`: no retry loop.
- `count` is an argument, so `DigGrid` doesn't assume the pool size. Too many → bury what fits and `push_warning()`.
- Global RNG, no seed. `bury()` is separate from `_init`.
- Tuning values are `@export` on DigSite. `GRID_SIZE` stays `const` because the layout assumes a 256 px grid.
- Balance (12 digs, 10 artifacts) stays for the MVP, to be tuned after feature 8. See [run.md](run.md#balance).

**Next feature needs to know (7, artifact discovery):**
- After `grid.dig(cell)` returns `true` in `DigSite._try_dig`, `grid.artifact_at(cell)` tells you what was found (`null` for nothing).
- "Found" can be derived: a buried cell that's also dug. No separate found set is needed, the same way `digs_left()` comes from `_dug`. Feature 8's "unfound artifacts" are the buried cells that aren't dug.
- Emit a signal (for example `artifact_found(artifact, cell)`) for the popup in feature 9. Main or a temporary label can show it until then.
- The TEMP `_print_burial_map()` stays until feature 8 is done. Use it to find artifacts to dig while testing.
- Bump **Dig Limit** in the Inspector to test more finds per run.

### 7. Artifact discovery on dig
**Built:** Digging a cell with a buried artifact shows a gold square in the middle of the dug tile, and the side panel shows `Found: <name>` for the latest find. Empty digs look the same as before.

**Structure:**
```
scripts/dig_site.gd   + signal artifact_found(artifact: Artifact, cell: Vector2i), emitted in _try_dig
scripts/tile.gd       set_dug() -> set_dug(has_find: bool); + find_color (@export), MARKER_SIZE, _has_find
scripts/main.gd       + TEMP _found_label, _on_dig_site_artifact_found()
scenes/main.tscn      + FoundLabel (340, 108), empty text; artifact_found connected to Main
```

**Decisions:**
- `DigGrid` didn't change. A find is a cell that's both buried and dug, so there's no found set to keep in sync.
- Signal order in `_try_dig`: `artifact_found`, then `digs_left_changed`, then `run_ended`. A find on the last dig is reported before the run ends.
- The tile marker is a generic gold square, not the artifact's sprite. Current lean for feature 10: a generic "find" frame in the terrain strip (see [grid.md](grid.md#art-plan-feature-10)).
- `FoundLabel` is TEMP, because a visible label is more useful for testing than an Output print.

**Next feature needs to know (8, closest-artifact hint):**
- Unfound artifacts are the keys of `DigGrid._buried` that aren't in `_dug`. The distance calculation belongs in `DigGrid`.
- Compute the hint after each successful dig in `_try_dig`. Emit it the same way as `digs_left_changed`. The hint label goes in the side panel below `FoundLabel` (y 108), for example at y 136.
- Once every artifact is found, there's no closest one. Decide what the hint shows then.
- Remove the TEMP `_print_burial_map()` at the end of feature 8.
- Feature 9 (popup): it listens to `artifact_found`. Remove the `FoundLabel` node and `_found_label` / its handler code in the same step. If only one of them is removed, either `$FoundLabel` fails at load or an orphan label stays.

### 8. Closest-artifact hint
**Built:** After each successful dig, the side panel shows "Nearest artifact: N tile(s) away", the distance from the tile just dug to the closest unfound artifact. Once every artifact is found it shows "Nothing left to find". It's empty before the first dig. The TEMP burial map print is gone.

**Structure:**
```
scripts/grid/dig_grid.gd   + NO_ARTIFACT (-1), closest_unfound_distance(from) -> int, _chebyshev_distance()
scripts/dig_site.gd        + signal hint_changed(distance: int), emitted in _try_dig; - TEMP _print_burial_map()
scripts/main.gd            + _hint_label, _on_dig_site_hint_changed(), _hint_text()
scenes/main.tscn           + HintLabel (340, 136), empty text; hint_changed connected to Main
```

**Decisions:**
- Chebyshev distance (`max(|dx|, |dy|)`): distance N is a square ring, and 1 means touching, diagonals included. That's easy to read on a grid. Manhattan would be tighter (4N cells per ring instead of 8N) and is a one-line swap in `_chebyshev_distance` if hints ever feel too vague.
- Measured from the tile just dug, not from all dug tiles, so the player can link the number to one tile.
- `NO_ARTIFACT` (-1) instead of a second signal for the all-found case. Main turns it into text.
- Signal order in `_try_dig`: `artifact_found`, `digs_left_changed`, `hint_changed`, `run_ended`. The last dig still updates the hint before the run ends. That's harmless and needs no special case.
- Balance kept at 12 digs and 10 artifacts. Playtest with the hint: about 3–4 finds per run (2–3 with 10 digs). That's below the original 4–6 estimate, but it felt right. See [run.md](run.md#balance).

**Next feature needs to know (9, found-artifact popup):**
- Listen to `artifact_found(artifact, cell)`. It's emitted before `hint_changed` and `run_ended`, so on the last dig the popup opens while the hint and "Out of digs" update underneath.
- Remove the TEMP `FoundLabel` node and the `_found_label` code / `_on_dig_site_artifact_found` body in the same step. That leaves a gap at y 108 above `HintLabel` (y 136). Move `HintLabel` up to 108 then, or leave it.
- The popup's root Control needs Mouse Filter = Stop (the default for `Panel`), so clicks on it don't dig the tile underneath. `_unhandled_input` already handles this.
- Without the burial map, use **Artifacts Per Run** in the Inspector (for example 64) to test finds quickly, and revert it afterwards.

### 9. Found-artifact popup
**Built:** A find opens a centered window with a gold sprite placeholder, the name, the era, the blurb and a Close button. The game behind it is blurred and darkened and can't be clicked. Close resumes digging. A find on the last dig opens the popup over "Out of digs". The TEMP `FoundLabel` is gone, and the hint moved up to y 108.

**Structure:**
```
scenes/artifact_popup.tscn    ArtifactPopup (ColorRect, Full Rect) > CenterContainer > Card (PanelContainer) > ... (see popup.md)
scripts/artifact_popup.gd     ArtifactPopup: show_artifact(artifact), _on_close_button_pressed() -> hide()
shaders/screen_blur.gdshader  box blur + tint of the screen texture (radius, spread, tint)
scripts/main.gd               - _found_label; + _artifact_popup ($PopupLayer/ArtifactPopup); artifact_found -> show_artifact()
scenes/main.tscn              - FoundLabel; HintLabel -> (340, 108); + PopupLayer (CanvasLayer) > ArtifactPopup (hidden)
docs/popup.md                 new
```

**Decisions:**
- Modal through a full-screen backdrop with Mouse Filter = Stop: it blocks digging with no flag in DigSite, and a second find can't happen while the popup is open.
- Close button only (centered at the bottom), not click-anywhere, so a quick double click doesn't skip the blurb.
- Blur via an explicit-sample box blur shader, because Compatibility has no screen-texture mipmaps for `textureLod()`.
- The popup lives under a `CanvasLayer`, because under the `Node2D` Main, Full Rect resolves to 0x0 (see [architecture.md](architecture.md#screen-space-ui-goes-on-a-canvaslayer)).
- The panel width is set once, on `BlurbLabel` (424 min width, 448 with margins).
- 64x64 sprite slot with Keep Aspect Centered: works for 32x32 at 2x or 64x64 at 1x, so the sprite-size question stays open for feature 10.
- Text is soft because the default vector font is anti-aliased and then scaled. A pixel font is planned for the art pass (see [project-setup.md](project-setup.md)).

**Next feature needs to know (10, art pass):**
- Assigning `sprite` in each `.tres` is all the popup needs. It hides the gold placeholder automatically. Decide the sprite size (open question) first.
- Add a pixel font with Antialiasing = None as the project's default theme font. It fixes the soft text in the side panel and the popup.
- The popup's look (Card panel style, the default Button) is still the default theme. Restyling it is optional art-pass work.
- Feature 11 (summary): on a last-dig find, `run_ended` fires while the popup is open. The summary must wait for the popup to close, which needs a `closed` signal on `ArtifactPopup`. Reuse `PopupLayer` and the blur shader.

### 10. Placeholder-to-final art pass
**Built:** F5 shows the drawn terrain: 6 mixed dirt variants, dark dug ground that merges into one pit, and a pale crescent "find" frame on dug cells with an artifact. The popup shows each artifact's own 64x64 sprite at 1x. All text is Alegreya and sharp at any whole-number window scale, and the popup blur keeps its width at every scale. The amphora is now a whole jar (`amphora.tres`, "Clay Amphora").

**Structure:**
```
art/terrain/terrain.png         256x32 strip: 0 dug, 1 find, 2-7 dirt
art/artifacts/*.png             10 sprites, 64x64, named like their .tres
art/fonts/Alegreya/             Alegreya-Regular.ttf + OFL.txt
scripts/tile.gd                 Node2D + _draw() -> Sprite2D; DUG_FRAME, FIND_FRAME, FIRST_DIRT_FRAME; hframes from texture width
scenes/tile.tscn                root Node2D -> Sprite2D (terrain.png, centered off, hframes 8 for preview)
data/artifacts/*.tres           + sprite; amphora_handle -> amphora; "Bone Gaming Dice"; sling bullet blurb says FERI
shaders/screen_blur.gdshader    + game_pixel_scale uniform
scripts/artifact_popup.gd       + _ready(), _update_blur_scale() on viewport size_changed
project.godot                   stretch mode viewport -> canvas_items; GUI custom font = Alegreya
```

**Decisions:**
- Artifact sprites 64x64 at 1x: same pixel size as everything else, room for detail. Tiles stay 32x32 because the viewport sets them (see [artifacts.md](artifacts.md#sprites)).
- Generic find frame on the tile, not the artifact sprite: one sheet, and 64 px sprites don't fit a 32 px tile.
- Strip order fixed frames first, so dirt variants are appended and counted from the PNG width with no code or scene change.
- `canvas_items` stretch mode + a regular font (Alegreya, OFL) instead of a pixel font: readable blurbs. Static art on whole pixels looks the same as in `viewport` mode (see [project-setup.md](project-setup.md#text)).
- Blur scaled by `get_viewport().get_final_transform()`, because the screen texture is at window resolution in `canvas_items`.
- Tile is the `Sprite2D` itself, not a parent with a sprite child: no node lookup.
- Pit walls deferred to after the MVP: an overlay file later, `terrain.png` unchanged (see [grid.md](grid.md#pit-walls-after-the-mvp)).
- Palette slot 0 is transparency in every file (see [art-brief.md](art-brief.md#palette-slot-0-is-transparency)).

**Next feature needs to know (11, run-end summary):**
- `run_ended` fires while the popup is still open on a last-dig find. The summary must wait for the popup to close: add a `closed` signal to `ArtifactPopup` and emit it in `_on_close_button_pressed()`.
- Reuse `PopupLayer` and the blur shader. A new ColorRect with the `screen_blur` material needs its own `game_pixel_scale` update, the same way as `artifact_popup.gd`.
- The default theme (Card panel, Button) is unstyled. Text is Alegreya at size 16, about 22 px per line.
- Exports: `OFL.txt` isn't exported by default. Add it to the export filter when exports are set up (see [project-setup.md](project-setup.md#text)).

### 11. Run-end summary screen
**Built:** When the last dig is used, a window opens over the blurred dig site: "The dig is over", "You found N of M artifacts" (or "Nothing found this time.") and the sprites of the finds in dig order, each with its name as a hover tooltip. A find on the last dig shows the artifact popup first, and the summary after Close. The summary has no button yet.

**Structure:**
```
scripts/grid/dig_grid.gd     + buried_count(), found_artifacts() (dig order)
scripts/artifact_popup.gd    + signal closed, emitted in _on_close_button_pressed()
scripts/run_summary.gd       new: RunSummary (ColorRect): show_summary(found, buried_count), own _update_blur_scale()
scenes/run_summary.tscn      RunSummary (blur ColorRect) > CenterContainer > Card > MarginContainer > VBoxContainer
                             > TitleLabel, %CountLabel, %Finds (HFlowContainer, min width 424, 2 preview icons)
scripts/main.gd              + _run_summary; _on_dig_site_run_ended awaits popup.closed if visible, then show_summary()
scenes/main.tscn             + PopupLayer/RunSummary (hidden)
```

**Decisions:**
- Finds listed one per find, in dig order, duplicates included: the count matches the popups the player saw. Dig order comes free from `_dug`'s insertion order.
- Sprites + tooltip, not a list of names: the sprites are the reward, and 12 fit in two rows of 6 on the 448 px card.
- `await _artifact_popup.closed` in Main's handler instead of a flag: only that handler pauses.
- Blur scale code copied into `run_summary.gd`, not shared: two users, and a base script would mean refactoring the popup. Revisit at a third.
- `RunOverLabel` kept. It shows blurred behind the summary.

**Next feature needs to know (12, restart):**
- The "Dig again" button goes on the summary card, below `%Finds`. The summary has no `closed` signal yet.
- Restart has to reset: a new `DigGrid` + `bury()`, all 64 tiles back to dirt (`Tile` has `set_dug()` but no way back yet), `RunOverLabel` and `RunSummary` hidden, `HintLabel` cleared, `DigsLabel` reset. `DigSite._ready()` currently does the grid setup, so that part needs to move into a function that can be called again.
- `show_summary()` already clears the previous run's icons, so it can be called again on the next run.
- Inspector edits only apply after Enter or focus loss. F5 mid-edit runs with the old value.

### 12. Restart / new run
**Built:** The run-end summary has a "Dig again" button. It starts a fresh run: new random burials, all tiles back to dirt (new dirt mix), 12 digs, no hint, no "Out of digs". The MVP loop is complete. DigSite's leftover **Artifacts Per Run** = 64 test override is gone, so runs are back to 10 artifacts.

**Structure:**
```
scripts/run_summary.gd    + signal dig_again_pressed, _on_dig_again_button_pressed()
scripts/main.gd           + _on_run_summary_dig_again_pressed() -> get_tree().reload_current_scene()
scenes/run_summary.tscn   + DigAgainButton (Button, Shrink Center) below %Finds; pressed -> RunSummary
scenes/main.tscn          + RunSummary.dig_again_pressed -> Main; - DigSite artifacts_per_run override
```

**Decisions:**
- Restart reloads the scene instead of resetting each piece: every `_ready()` runs again, so there's no reset checklist to forget a line from. That's the common engine pattern, and the scene loads instantly (see [run.md](run.md#restart)).
- `RunSummary` passes the button press on as `dig_again_pressed`, like `ArtifactPopup.closed`, so Main doesn't connect into an instanced scene's children.
- State that must outlive a run goes in an autoload, not `main.tscn` (see [architecture.md](architecture.md#a-run-is-one-scene)).

**Next feature needs to know:** the MVP roadmap is done. Post-MVP features from CLAUDE.md's out-of-scope list (rarity, terrains, tools, collection, saving, audio, menus, settings) need a new roadmap first. The collection and saving will be the first autoload, because the reload frees everything in `main.tscn`.

### 13. Sound effects and hit flash
**Built:** Every dig plays a soil sound (slightly different pitch each time) and flashes the tile white. A find adds a cornu (Roman horn) call. The summary opens with a closing horn call, and Close, Dig again and the mute button tap. A "Sound: On/Off" button at the bottom of the side panel mutes everything, and the mute stays on across Dig again.

**Structure:**
```
audio/sfx/                      dig_soil.wav, find.wav, run_end.wav, click.wav (+ .import)
scenes/sfx.tscn, scripts/sfx.gd new: Sfx autoload (Node) > Dig, Find, RunEnd, Click (AudioStreamPlayer);
                                play_dig/find/run_end/click(), is_muted(), set_muted(), MASTER_BUS
shaders/tile_flash.gdshader     new: blends toward white by flash_amount
scripts/tile.gd                 + @export flash_duration, _flash() tween in set_dug()
scenes/tile.tscn                + ShaderMaterial (tile_flash, Local To Scene); flash_duration 0.2
scripts/dig_site.gd             + Sfx.play_dig() / play_find() in _try_dig
scripts/artifact_popup.gd       + click on Close
scripts/run_summary.gd          + run-end sound in show_summary(), click on Dig again
scripts/main.gd                 + _mute_button, _on_mute_button_toggled(), _show_mute_state(); _ready() syncs the button
scenes/main.tscn                + MuteButton (340, 278, toggle, Focus Mode None); toggled → Main
project.godot                   + autoload Sfx
docs/audio.md, sound-brief.md   new
```

**Decisions:**
- 4 sounds: an empty dig is the plain dig sound, and a find layers the cornu on top. Sounds come from the user's sound agent via [sound-brief.md](sound-brief.md), which records each final design. The find and run-end sounds are a cornu in C, so the rewards sound like the era.
- `Sfx` is a scene autoload: it survives `reload_current_scene()` (the Dig again click isn't cut off), and volume, pitch and polyphony are set per player in the Inspector. It's the first autoload.
- Pitch variation via `AudioStreamRandomizer`, not `pitch_scale`, which would bend sounds still playing.
- Each sound is played by the script that owns the moment. The run-end sound plays in `show_summary()`, not on `run_ended`, so it never overlaps a last-dig find.
- Mute is `AudioServer.set_bus_mute()` on Master: global, so it survives Dig again with no state of its own. It resets on relaunch until saving (16).
- White flash via a shader, because `modulate` can't lighten. A material per tile (Local To Scene), because canvas shaders have no instance uniforms.
- The dig file is `dig_soil.wav`, leaving room for other soil types with terrain layers (v0.3).
- The dig animation (soil clearing, the find revealed at the end) was added to feature 14. The mute moves to a pause/options panel once there's a second setting (roadmap, Parked).

**Next feature needs to know (14, tile clarity):**
- The dig animation goes in `Tile.set_dug()`. When it lands, move `Sfx.play_find()` and the `artifact_found` emit (which opens the popup) to the end of the animation, and decide whether the hit flash stays. Time the animation to the "out" phase of `dig_soil.wav` (0.44 s).
- `tile.tscn` now has a ShaderMaterial. A hover highlight or edges drawn on the tile itself can extend `tile_flash.gdshader`, or be a separate overlay node.
- Register an autoload before writing code that uses it, and check `git diff` on scenes for lost `[connection]` lines before committing: a scene saved while one of its scripts doesn't compile loses that script's connections (it happened in this feature, see [audio.md](audio.md#pitfall-register-an-autoload-before-code-uses-it)).

### 14. Tile clarity
**Built:** Corner brackets follow the mouse over cells that can be dug. The dirt has 10 variants with a faint edge line, and no variant touches itself. A dig plays a 5-frame soil-clearing animation (0.44 s), and only then come the find frame, the horn, the popup and the hint. The white hit flash from feature 13 is gone.

**Structure:**
```
art/terrain/terrain.png         256x32 -> 384x32: 0 dug, 1 find, 2-11 dirt (with cell edge)
art/terrain/dig_soil.png        new: 160x32, 5 animation frames
art/ui/tile_highlight.png       new: 32x32 corner brackets
scripts/grid/dig_grid.gd        + can_dig(cell), used by dig() and the highlight
scripts/tile.gd                 set_dug() -> play_dig(has_find); + signal dig_finished, @export dig_strip, dig_duration,
                                dirt_variant_count(), set_dirt_variant(); - _flash(), flash_duration
scripts/dig_site.gd             + _highlight, _update_highlight(), _event_cell(), _digging, _reveal(), _pick_dirt_variant()
scenes/dig_site.tscn            + Highlight (Sprite2D, hidden, Z Index 1)
scenes/tile.tscn                + dig_strip; hframes 12; - ShaderMaterial
shaders/tile_flash.gdshader     removed
```

**Decisions:**
- One highlight overlay node, shown only where a click would dig right now. Static, no pulse.
- Cell edges are baked into the dirt frames (1 px, right and bottom, own palette colour). Dug frames have none, so pits still merge. A survey string grid was turned down (see [grid.md](grid.md#cell-edges)).
- The animation is its own strip, because `terrain.png` counts its dirt variants from its width.
- `digs_left_changed` fires at the click. `artifact_found`, `hint_changed` and `run_ended` fire when the animation ends, in that order, so Main didn't change.
- No digging while a tile animates: the next hint only arrives at the end, and two finds can't race for the popup.
- Hit flash removed: the animation gives instant feedback by itself, and the flash washed out its first two frames.
- Still deferred: pit walls, and a spoil spray overlay (`dig_spoil.png`) if digging ever feels flat.

**Next feature needs to know (15, custom cursor):**
- The highlight already shows which cells can be dug, so a separate cursor over dug cells is probably unnecessary.
- `DigSite._digging` is true during the animation, if the cursor should react to a dig.
- The brackets sit at the cell's border. Check that the cursor art reads next to them. The art agent suggested a trowel.

### 15. Custom cursor
**Built:** A trowel replaces the system cursor, and a work glove shows over the mute, Close and Dig again buttons. Both scale with the window, so their pixels match the rest of the art.

**Structure:**
```
art/ui/cursor_default.png, cursor_pointer.png   new: 32x32, click points (0, 0) and (6, 0)
scripts/game_cursor.gd                          new: GameCursor autoload: _update_cursors() on window size_changed, _set_cursor()
project.godot                                   + autoload GameCursor
scenes/main.tscn, artifact_popup.tscn, run_summary.tscn   buttons: Default Cursor Shape = Pointing Hand
docs/cursor.md                                  new
```

**Decisions:**
- Hardware cursor, with the image enlarged in code by the window's whole-number scale: no lag, and the right pixel size.
- 32x32 canvas: 128 px at 4x, the usual browser limit. Larger scales and high-DPI screens are checked in the web export (19).
- An autoload, not `main.gd`: the rescaling has to work in every scene, including the title menu (17).
- No separate cursor over dug cells, because the highlight already shows where a click digs.

**Next feature needs to know (16, collection and saving):**
- Every new button, and anything else clickable (such as collection entries), needs **Mouse → Default Cursor Shape = Pointing Hand** set by hand.
- After registering a new autoload script, run **Project → Reload Current Project** if startup says "can't load from path" (see [cursor.md](cursor.md#pitfall-a-script-created-outside-the-editor)).
- `Sfx` holds the mute through `is_muted()` / `set_muted()`, if the mute is saved along with the collection.
- Two questions to settle first, both in [roadmap.md](roadmap.md): how the player reaches the collection before the title menu exists, and whether to count finds per artifact.

### 16. Collection and saving
**Built:** Every find is saved the moment it's dug up and survives quitting. The find popup shows a gold "New!" tag the first time an artifact is ever found. The run summary has a Collection button that opens a full screen with all 10 artifacts: found ones as sprites (with "×N" for duplicates), the rest as silhouettes. Clicking a found one opens its blurb. The mute also survives quitting.

**Structure:**
```
scripts/save_game.gd              new: SaveGame autoload: record_find(), times_found(), save_muted(); user://save.cfg
scenes/collection_screen.tscn     new: CollectionScreen (CanvasLayer, layer 2) > Background, CenterContainer > ... %Entries, CloseButton; ArtifactPopup
scripts/collection_screen.gd      new: fills %Entries in _ready(), frees itself on Close
scenes/collection_entry.tscn      new: CollectionEntry (TextureButton 64x64) > %CountLabel
scripts/collection_entry.gd       new: show_artifact(artifact, times_found)
scenes/artifact_popup.tscn        + %NewLabel; show_artifact(artifact) -> show_artifact(artifact, is_new)
scenes/run_summary.tscn           + Buttons (HBoxContainer) > DigAgainButton, CollectionButton; + signal collection_pressed
scripts/main.gd                   + records finds, opens the collection, saves the mute
project.godot                     + autoload SaveGame
docs/collection.md, saving.md     new
```

**Decisions (the user may tune these after playing):**
- Saved on every change, not on quit: a browser tab can close without warning.
- A count per artifact, not found/not found: same cost, and it can't be recovered later.
- The save key is the artifact's file name, so there's no ID to maintain. Renaming a `.tres` after release loses its finds.
- Silhouettes are the sprite tinted black in code: no extra art, and new artifacts get one automatically.
- The collection is created on opening and freed on Close, so it's never out of date.
- It has its own CanvasLayer, so it covers the summary and its popup blurs the right thing.
- `SaveGame` pushes the mute to `Sfx` at launch, so autoload order doesn't matter.

**Next feature needs to know (17, title menu):**
- Open the collection from the menu with `add_child(COLLECTION_SCENE.instantiate())`, the same as Main. It needs no setup and frees itself.
- `main.gd` sets the window's minimum size in its `_ready()`. If the menu becomes the main scene, that has to run there too, or move to an autoload.
- The mute is applied at launch by `SaveGame`, before any scene loads. The mute button is only in Main's side panel.
- The way back to the menu goes in the summary's `Buttons` row, with a passed-on signal like the other two.
- Give values read from an autoload an explicit type (`var n: int = SaveGame.times_found(a)`). With `:=`, the editor once refused to compile the script.

### 17. Title menu
**Built:** The game opens on a title menu with its name, two lines of how-to-play, and Play and Collection buttons. The run summary has a Menu button that goes back to it. Dig Again still restarts the run directly.

**Structure:**
```
scenes/title_menu.tscn     new: TitleMenu (Control) > Background, CenterContainer > VBoxContainer > TitleLabel, HowToPlayLabel, Buttons
scripts/title_menu.gd      new: Play, Collection, minimum window size (moved from main.gd)
scenes/run_summary.tscn    + MenuButton in Buttons
scripts/run_summary.gd     + signal menu_pressed
scripts/main.gd            + _on_run_summary_menu_pressed(); - minimum window size
scenes/main.tscn           + RunSummary.menu_pressed -> Main
project.godot              main scene: main.tscn -> title_menu.tscn
docs/title-menu.md         new
```

**Decisions:**
- No Quit button: it does nothing useful in the web build.
- Scenes switch with `change_scene_to_file()` and a path, because two scenes that preload each other are a circular reference.
- How-to-play says "how far away the nearest artifact is" instead of "the number", which could also mean the digs left.
- The minimum window size is set in the menu only: it belongs to the window, so it stays after a scene change.

**Next feature needs to know (18, UI art pass):**
- Every screen now exists, all with the default theme: title menu, side panel (labels and `MuteButton`), find popup, run summary, collection.
- Set by hand on nodes, so a Theme won't change them unless the overrides are removed: `TitleLabel` font size 48 in the menu, container separations and margins, and the `#3b2f2a` `Background` in the menu, `main.tscn` and the collection.
- A Theme can't set the cursor shape. New buttons still need Pointing Hand set by hand.
- F5 opens the menu. F6 on `main.tscn` goes straight to a run, without the minimum window size.
- The game's name is typed in two labels: `TitleLabel` in the menu and `Title` in `main.tscn`. If the title becomes art, both are affected.

### 18. UI art pass
**Built:** Every screen looks like an excavator's field notes: pale parchment panels with a ruled margin and a folded corner, dark ink text, and small clay-tile buttons that lighten under the mouse and turn terracotta when pressed. The title menu, the collection and the side panel now have their own panel. The screen background stays flat dark brown.

**Structure:**
```
art/ui/theme.tres                new: project-wide Theme (Project Settings → GUI → Theme → Custom)
art/ui/panel.png                 new: 48x48 9-slice
art/ui/button.png                new: 72x24 strip: normal, mouse over, pressed
scenes/title_menu.tscn           + Card around HowToPlayLabel and Buttons
scenes/main.tscn                 + SidePanel > VBoxContainer > %DigsLabel, %HintLabel, %RunOverLabel
scenes/collection_screen.tscn    + Card
scenes/artifact_popup.tscn, run_summary.tscn   - MarginContainer (the panel style has the margin)
scripts/main.gd                  side-panel labels found by unique name
docs/theme.md                    new
```

**Decisions:**
- Parchment, not dark panels: the sprites' dark outlines and the silhouettes disappear on dark brown.
- One project-wide theme with Label variations (`WindowTitle`, `SecondaryLabel`...), instead of overrides on each node: the look changes in one place.
- Pressed is terracotta with light text, because a darker ochre looked too much like the normal button. It also has to read as "sound off" while held.
- The title is styled text, no title art, because the final name is still open.
- Pegs and string around the site are left for feature 29: scenery, not UI.

**Next feature needs to know (19, web export):**
- Settle the final title before publishing. It's typed in `TitleLabel` (menu) and `Title` (`main.tscn`), and it's the project name, which names the save folder.
- A feedback link on the menu or the summary: a new Button is styled by the theme, but needs Pointing Hand set by hand. Text straight on the dark background needs the `LightLabel` variation.
- Renaming the project moves the save folder, so your own test finds start from zero.
- Add `art/fonts/*/OFL.txt` to the export filter (see [project-setup.md](project-setup.md#text)).
