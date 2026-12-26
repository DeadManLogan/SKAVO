# Run

A run is one attempt at the dig site: a fixed number of digs, then the run ends.

## Dig limit
`DigSite.dig_limit` (`@export`, default 12) is passed to `DigGrid.new(width, height, dig_limit)`. `DigGrid` enforces it: `digs_left()` is `dig_limit - _dug.size()`, and `dig()` returns `false` at 0. Deriving the count from the dug cells means there's no second counter to keep in sync, and the rule can be tested without a scene (see [grid.md](grid.md)). `12` appears only as the default of `dig_limit`. Everything else reads `digs_left()`. To test with more digs, change **Dig Limit** on DigSite in `main.tscn`.

## Signals
`DigSite` reports the run state and has no UI code of its own:

| Signal | Emitted | Listener |
|---|---|---|
| `digs_left_changed(digs_left: int)` | At the click of every successful dig, including the last | `Main._on_dig_site_digs_left_changed` |
| `artifact_found(artifact: Artifact, cell: Vector2i)` | When the dig animation ends on a cell with a buried artifact | `Main._on_dig_site_artifact_found` → `ArtifactPopup.show_artifact()` ([popup.md](popup.md)) |
| `hint_changed(distance: int)` | When the dig animation ends, for every successful dig, including the last. `distance` is from the dug cell to the closest unfound artifact, or `DigGrid.NO_ARTIFACT` (-1) | `Main._on_dig_site_hint_changed` |
| `run_ended` | When the animation of the dig that brought `digs_left()` to 0 ends | `Main._on_dig_site_run_ended` → `RunOverLabel`, then the [summary](#run-end-summary) |

All four are emitted in the order of the table. `digs_left_changed` comes from `DigSite._try_dig` at the click, because spending the dig is the instant feedback. The other three are the dig's result: `_try_dig` waits for the tile's `dig_finished` and calls `_reveal()`, which emits them (see [grid.md](grid.md#dig-animation)). `artifact_found` comes before `run_ended`, so a find on the last dig reaches its listeners first. That's why the summary has to wait for the popup (see [Run-end summary](#run-end-summary)). Failed digs (already dug, off-grid, no digs left) emit nothing, so `run_ended` fires exactly once per run. The connections are made in the editor and stored in `main.tscn` (see the signals section in [architecture.md](architecture.md)).

## Side-panel UI (`scripts/main.gd`)
`SidePanel` (PanelContainer) at (340, 52), 248x112, holds the three labels in a `VBoxContainer`. The size is fixed and fits all three, so the panel doesn't grow when "Out of digs" appears. Main finds the labels by unique name (`%DigsLabel`), so they can move inside the panel without a code change, and updates them from DigSite's signals:

- `DigsLabel`: `"Digs left: %d"`. `_ready()` sets the initial text from `_dig_site.grid.digs_left()`. That works because Godot runs `_ready()` on children before their parent, so DigSite's grid already exists. The label's text in the scene is empty.
- `RunOverLabel`, the last line: `"Out of digs"`, hidden in the scene and shown on `run_ended`. It stays visible, blurred, behind the summary.
- `HintLabel`: `"Nearest artifact: N tile(s) away"` ("tile" for 1), or `"Nothing left to find"` for `NO_ARTIFACT`, set on `hint_changed` via `_hint_text()`. It's empty in the scene, so it shows nothing until the first dig. Distance 0 can't happen, because the cell just dug is already dug. How the distance is computed: [grid.md](grid.md#closest-artifact-hint).

Below the panel, on the dark background:
- `MuteButton` at (340, 278), its bottom edge level with the grid's bottom (y 308): a toggle button, "Sound: On" / "Sound: Off", pressed means muted. Focus Mode = None, so it doesn't keep a focus box after a click or toggle on Space. `_ready()` syncs it with `Sfx.is_muted()`, because the mute outlives the reload. How muting works: [audio.md](audio.md#mute).

`SidePanel` and its `VBoxContainer` have Mouse Filter = Ignore, and they don't overlap the grid, so they don't affect clicks. The look of the panel and the button: [theme.md](theme.md).

Finds are shown in the found-artifact popup, not in the side panel. Main forwards `artifact_found` to it. See [popup.md](popup.md).

## Run-end summary (`scenes/run_summary.tscn`, `scripts/run_summary.gd`)
When the run ends, a window opens over the blurred dig site: "The dig is over", a count line and the sprites of the finds.

**Flow:** `run_ended` → `Main._on_dig_site_run_ended` shows `RunOverLabel`, then, if the artifact popup is still open (a find on the last dig), `await _artifact_popup.closed`. It then calls `RunSummary.show_summary(grid.found_artifacts(), grid.buried_count())`, which shows the window and plays the run-end sound, so the closing horn call never overlaps a find's. The `await` pauses only Main's handler. `DigSite`'s `emit()` returns as soon as the handler pauses, so nothing else waits.

**Content:**
- Count line: `"You found N of M artifacts"`, or `"Nothing found this time."` when N is 0. N counts finds, not kinds: a duplicate counts twice, which matches the popups the player saw. M is `buried_count()`, so the player sees how much was left in the ground.
- `%Finds` (`HFlowContainer`): one 64x64 `TextureRect` per find, in dig order, built at runtime, with the artifact's name as its tooltip. It's hidden when there are no finds. A FlowContainer only wraps if it has a width, so `Finds` has a minimum width of 424 (card width 448, the same as the popup). That fits exactly 6 sprites per row (6 × 64 + 5 × 8 separation), so a 12-find run is two rows.
- The icons saved under `Finds` in the scene are previews for F6. `show_summary()` removes them (`remove_child` + `queue_free`, so they don't take part in that frame's layout).

**Scene:** `RunSummary` (ColorRect, Full Rect, screen_blur material, Mouse Filter = Stop) > CenterContainer > Card (PanelContainer) > VBoxContainer (8) > TitleLabel, %CountLabel, %Finds, Buttons (HBoxContainer: DigAgainButton, CollectionButton, MenuButton). It's built like the popup and blocks digging the same way. See [popup.md](popup.md#reuse-run-summary).

**Dig again:** `DigAgainButton`, the first of the three buttons below `%Finds`. Its `pressed` is connected to `RunSummary._on_dig_again_button_pressed()`, which plays the click and emits `dig_again_pressed`. The click keeps playing through the reload because `Sfx` is an autoload. Main listens to that signal and [restarts](#restart). The summary passes the press on as its own signal so Main doesn't connect into the instanced scene's children (that would need Editable Children), the same way `ArtifactPopup` passes on `closed`.

**Collection:** `CollectionButton` works the same way, through `collection_pressed`. Main opens the collection screen on top of the summary, so closing it returns here. This run's finds are already in it, because each one is saved when it's found. See [collection.md](collection.md).

**Menu:** `MenuButton` also works the same way, through `menu_pressed`. Main switches to the title menu, which frees the run. See [title-menu.md](title-menu.md#moving-between-scenes).

## Restart
`Main._on_run_summary_dig_again_pressed()` calls `get_tree().reload_current_scene()`. Godot frees the whole running `main.tscn` and builds it again from the file, as if F5 had just been pressed, so every `_ready()` runs again:

- `DigSite._ready()` creates a new `DigGrid` (no dug cells, full `dig_limit`) and calls `bury()`. The global RNG has no seed, so the cells and the picks are new.
- Each `Tile._ready()` picks a new dirt variant.
- Main's `_ready()` sets "Digs left". `HintLabel` is empty, and `RunOverLabel`, `ArtifactPopup` and `RunSummary` are hidden, because that's how they're saved in the scene.

The artifact definitions (`.tres`) are the pool to draw from, not run state, so they're the same every run. Only the burial is new.

**Why reload instead of resetting each piece:** a reset by hand is a checklist (new grid, re-bury, tiles back to dirt, each label and popup back to its start state), and anything added to the run later needs a line on it. Forgetting one leaks state into the next run, for example a hint shown before the first dig. A reload has no checklist, because the scene file is the starting state. That's also the common engine pattern for restarting a level (`SceneManager.LoadScene` on the current scene in Unity). Games reset in place mainly when a reload is slow or visible, and this scene loads instantly.

**Consequence:** anything that must outlive a run can't live in `main.tscn`. It goes in an autoload, which Godot keeps across scene reloads. Examples are `Sfx` ([audio.md](audio.md)) and `SaveGame` ([saving.md](saving.md)).

## Balance
Two numbers set how generous a run is: `DigSite.dig_limit` (12) and `DigSite.artifacts_per_run` (10, on 64 cells). Both are `@export`, so they can be tuned in the Inspector. Digging at random finds 12 × 10/64 ≈ 1.9 artifacts per run. The goal is that every run finds something and clearing the site is rare.

Playtested with the Chebyshev hint: about 3–4 finds per run with 12 digs, and 2–3 with 10. That's below the 4–6 first estimated, but it felt right, so 12 and 10 stay for the MVP. If runs need to be more generous later, the options in order of how little they change are: raise `dig_limit`, raise `artifacts_per_run`, or switch the hint to Manhattan distance for tighter rings (see [grid.md](grid.md#closest-artifact-hint)).
