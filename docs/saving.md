# Saving

`SaveGame` (`scripts/save_game.gd`) remembers what must survive closing the game: how many times each artifact has been found, and whether the sound is muted. It has no UI, and it doesn't decide when something counts as found.

## Why an autoload
"Dig again" reloads `main.tscn`, which frees everything in it (see [run.md](run.md#restart)). An autoload sits outside that scene, so it keeps its data across runs, and any scene can ask it. The file on disk is what keeps the data across launches.

## How it works
1. **Launch:** `_ready()` reads `user://save.cfg` into a `ConfigFile` kept in memory. No file means a first launch, so the data starts empty. It then applies the saved mute with `Sfx.set_muted()`. `SaveGame` pushes the state rather than `Sfx` asking for it, so the order of the two autoloads doesn't matter.
2. **A find:** `Main._on_dig_site_artifact_found()` calls `record_find(artifact)` just before it opens the popup. That adds 1 to that artifact's count in memory and writes the whole file right away.
3. **Anything that needs to know:** `times_found(artifact)` returns the count from memory, 0 if it was never found.
4. **The mute button:** `Main._on_mute_button_toggled()` calls `save_muted(muted)`, which also writes right away.

It writes on every change rather than on quit, because a browser tab can close without the game getting a chance to save. The file is tiny and changes are rare, so the cost doesn't matter.

## The file
`ConfigFile` is Godot's built-in INI-style format:
```
[finds]

denarius=2
oil_lamp=1

[audio]

muted=true
```
Only artifacts found at least once are listed. The blurbs, names and sprites aren't saved: they always come from the `.tres` files, so fixing a blurb also fixes it for existing players.

`user://` is Godot's per-player writable folder. On Windows it's `%APPDATA%\Godot\app_userdata\SKAVO\`, and **Project → Open User Data Folder** opens it. In the web build it's stored in the browser (IndexedDB). Delete `save.cfg` while the game is closed to start over.

## What breaks existing saves
- **Renaming an artifact's `.tres`:** the key is its file name, so its finds are lost. This avoids an ID field that has to be kept unique by hand.
- **Changing the project name:** the `user://` folder is named after it, so old saves are left behind. Settle the final title before the public build.

Adding artifacts is safe: a new one simply has no entry yet.
