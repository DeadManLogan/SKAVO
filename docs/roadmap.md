# Post-MVP roadmap

The MVP (features 1–12) is done. This is the plan after it, grouped into versions. Each feature is a starting sketch: its scope, open questions and the assets it needs get worked out in detail when the feature starts (`/start-feature`), and the details then move into the feature's handoff in [progress.md](progress.md) and its system doc.

From v0.2 on, the order is a plan, not a commitment. Feedback from the v0.1 public test can reorder it.

## v0.1: public test build

Goal: a build that strangers can play without someone explaining it, that feels good to play, and that tells you what testers think. The game is still one Roman site with 10 artifacts.

### 13. Sound effects and hit flash
- Sounds on: dig (dirt), empty dig, find, run end, button click.
- A short flash on the dug tile. This is the "simple hit flash" CLAUDE.md always allowed.
- A mute toggle, because web players expect one. It's the only audio setting in v0.1.
- Needs: about 5 sound files from you (made in jsfxr or ChipTone, or taken from a CC0 pack).
- Open: where the mute toggle lives before the title menu exists (side panel corner is the likely spot).

### 14. Tile clarity
- Players should see at a glance which cell they're about to dig and where cells begin and end.
- A hover highlight on the cell under the cursor (code).
- Subtle cell edges, and more dirt variants so the field looks less repetitive. New variants are frames appended to `terrain.png`, with no code change (see [grid.md](grid.md)).
- Candidate: the pit walls deferred in feature 10 (see [grid.md](grid.md#pit-walls-after-the-mvp)), if dug areas still read poorly.
- Dig animation: the soil clears off the dug tile over a few frames instead of switching to the dug frame at once. On a find, the artifact's find frame is revealed at the end of the animation.
  - Timed to the dig sound's "out" phase, the crackle that thins out as dirt crumbles off the blade (see [sound-brief.md](sound-brief.md#dig_soilwav)).
  - The find chime and the find popup move from the moment of the dig to the end of the animation, so the reveal is the payoff. Until then (feature 13) they fire at the moment of the dig.
  - The hit flash from feature 13 is removed: the animation already gives instant feedback (see [grid.md](grid.md#dig-animation)).
  - No digging while a tile animates (see [grid.md](grid.md#digging)).
- Needs: highlight and edge art, more dirt frames, the soil-clearing animation frames.

### 15. Custom cursor
- Replace the OS cursor with game cursors: a default (for example a trowel), and a pointing cursor over buttons.
- Possible extra: a different cursor over an already-dug cell, if the hover highlight doesn't already make that clear.
- Open: hardware vs software cursor. A hardware cursor (`Input.set_custom_mouse_cursor()` or the `display/mouse_cursor/*` project settings) has no lag, but it isn't scaled by the game, so it stays the same OS-pixel size at a 2x or 3x window. A software cursor (a sprite following the mouse) scales with the game, but it trails the real mouse by a frame. Browsers also cap cursor image size for the web build.
- Needs: cursor PNGs from you.

### 16. Collection and saving
- A collection screen: the artifacts in a grid. Found ones show their sprite and open their name, era and blurb. Unfound ones show a silhouette or "?".
- Saving: the set of found artifacts persists between sessions, in `user://`. It needs an autoload, because restart reloads `main.tscn`. `Sfx` (feature 13) is the first one and shows the pattern (see [architecture.md](architecture.md#autoloads-only-for-what-outlives-the-scene)). The mute state can be saved alongside, so it survives a relaunch.
- A "New!" tag in the find popup the first time an artifact is found.
- Open: how the player reaches the collection before the title menu exists (feature 17). Likely a temporary button on the run summary.
- Open: count per artifact (found 3 times) or found/not found only.

### 17. Title menu
- A title screen: game name, two lines of how-to-play ("Click to dig. The number is how far away the nearest artifact is."), Play and Collection buttons.
- This is the onboarding for v0.1. A tutorial would be overkill.
- The run summary gets a way back to the menu next to "Dig again".
- Open: Quit button. It's useless in the web build.

### 18. UI art pass
- One Godot `Theme` used by every screen: the find popup, the run summary, the collection and the title menu. Panel art as a 9-slice texture (`StyleBoxTexture`), styled buttons and labels.
- Replaces the current default-theme popup with a drawn window. The blur behind it can stay.
- Done after 16 and 17, so every screen is styled once.
- Needs: panel, button and possibly title art from you.

### 19. Web export and itch.io page
- A web export preset (Compatibility is already WebGL2-ready), with `OFL.txt` added to the export filter (see [project-setup.md](project-setup.md#text)).
- Check in the browser: the blur shader, integer scaling inside the page, saving to `user://` (IndexedDB on the web), the custom cursor above 4x and on high-DPI screens (see [cursor.md](cursor.md#web)).
- Settle the final title first: the save folder is named after the project, so renaming it later loses players' finds (see [saving.md](saving.md#what-breaks-existing-saves)).
- An itch.io page with screenshots, uploaded as a private or restricted page first.
- A feedback link (for example a short form with about 3 questions) on the title menu or the run summary.
- Tip: export one rough web build before feature 13, to catch browser-only problems early.

## v0.2: collection depth

### 20. Rarity
- Each artifact gets a rarity (for example common, uncommon, rare) as a field in its `.tres`. `bury()` switches from `pick_random()` to a weighted pick. It was built for that change (see [grid.md](grid.md)).
- Rarity shows in the popup and the collection.
- Open: does rarity affect the hint? (Probably not: the hint stays about distance.)
- Open: the number of tiers and their weights. Tune by playtest.

### 21. More Roman artifacts
- Content only: each new artifact is one `.tres` and one 64x64 sprite, with no code change (see [artifacts.md](artifacts.md)).
- Spread across the rarity tiers, so the collection has a long tail.
- The collection screen fits 24 artifacts before it needs scrolling (see [collection.md](collection.md)).
- Needs: sprites and blurbs. Blurb voice is in [artifacts.md](artifacts.md).

## v0.3: digging deeper

### 22. Archaeology research and layer/tool design
- A design feature with no code: research how real excavations work (stratigraphy, trowels, brushes, picks, sieving, recording finds), then write the design for layers and tools into a new doc.
- Key idea to test: **layers are time.** In real archaeology, deeper soil is older (stratigraphy), so a site's layers can hold different eras, with the oldest at the bottom. That gives multi-era sites (feature 27) and fossils (feature 25) a natural place, and it teaches real history.
- Open: does the dig limit stay "number of clicks", or become time or stamina, with each tool costing a different amount?
- Open: is the hint still distance-only, or does depth enter it?
- Research can start at any time, alongside v0.1.

### 23. Terrain layers
- Each cell has several layers. A dig removes one layer, and finds sit at a specific depth.
- `DigGrid` changes from dug/undug per cell to a depth per cell.
- Needs: art for each layer and for depth in the tile strip.

### 24. Tools
- Several tools (for example pick, trowel, brush), each better or worse for a situation: fast but risky vs slow but safe, hard vs soft layers, near a find vs far.
- Tool selection in the side panel.
- Open: can a tool damage a find? (That would give the brush a clear purpose.)
- Needs: tool icons, possibly tool cursors (see feature 15).

### 25. Natural finds
- Finds that aren't artifacts, such as fossils, in the deepest layers. Probably the same `Resource` with a category field, labelled honestly in the popup as natural finds.
- Fantasy items: parked. Fake artifacts next to real ones make the real-history blurbs less trustworthy, which works against the game's core goal. If they come back, they should be obvious joke finds.

## v0.4: the world

### 26. Site data
- A `Site` resource: name, region, artifact pool, terrain art, layers and their eras. Adding a site means adding data, like adding an artifact does now.
- The Roman hillside becomes the first `Site`. This is a refactor of existing code: plan it as its own feature, not as part of 27.

### 27. Second site
- A new site with several eras in its layers. Example: a Greek site with Ottoman finds on top, Byzantine below them, then Ancient Greek.
- Needs: terrain art, artifacts and blurbs for every era. This is the most content-heavy feature.

### 28. World map
- A map screen where the player picks a site. Only worth building once there are 2 or more sites.
- Open: locked sites and how they unlock (collection progress?).

### 29. Life around the dig site
- Ambient scenery that matches the site and era: animals, people, weather, small animations around the grid.
- Open: where it goes. The 640x360 screen has little room outside the grid and the side panel.
- Needs: mostly art and animation, per site.

## v0.5: the bag

### 30. Bag design
- A design feature. Each artifact has a shape and size, and the bag has limited space and shape, so the player chooses what to take home.
- Must answer first: why does keeping vs discarding matter? It needs a cost or value, such as a museum score, rarity value, or the bag limiting how long you can dig. With "found once = collected", discarding means nothing.
- Shapes fit the data design: a shape field in each artifact's `.tres`.

### 31. Bag and shaped artifacts
- Build what feature 30 designs: the bag grid, placing and rotating finds, discarding, and only kept finds counting toward the collection.

## Parked
- **Music:** nice for a hobby game, but not needed for the test.
- **Settings menu:** the mute toggle covers v0.1. Revisit when there's more than one setting (for example music volume, or separate SFX and music control). Likely a pause/options panel reachable from the dig site, and the mute toggle moves into it from the side panel. The move is cheap: the mute logic is in `Sfx` (`is_muted()`, `set_muted()`), so only the button and its handler in Main move (see [audio.md](audio.md)).
- **Fantasy items:** see feature 25.
- **Survey string grid:** strings and pegs marking out the cells, like a real excavation. Turned down for the cell edges in feature 14. A version with pegs and string around the outside of the site only could fit feature 18 or 29 (see [grid.md](grid.md#cell-edges)).
