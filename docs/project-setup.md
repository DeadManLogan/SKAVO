# Project setup

Godot 4.6, GDScript only, Compatibility renderer (`gl_compatibility`). All values below are in `project.godot`. Change them in Project > Project Settings, not by hand-editing the file.

## Display

| Setting | Value | Why |
|---|---|---|
| Viewport size | 640x360 | Low base resolution for pixel art, 16:9, scales by whole numbers to 720p (2x), 1080p (3x) and 1440p (4x) |
| Window override | 1280x720 | The editor run window opens at 2x so the game isn't tiny during development |
| Stretch mode | `canvas_items` | 2D is drawn at the window's real resolution with the canvas scaled up, so a regular font is sharp. Positions and sizes stay in 640x360 units. Static pixel art on whole pixels looks the same as in `viewport` mode (see [Text](#text)). Changed from `viewport` in feature 10 |
| Stretch scale mode | `integer` | Only whole-number scales, so no pixel is drawn wider than its neighbor. At window sizes in between, the result is letterboxed instead of blurred or distorted |

**Minimum window size.** `integer` scaling never goes below 1x. In a window smaller than 640x360 the image gets cropped, and clicks no longer line up with what's drawn (they land a row or more off). So `scripts/title_menu.gd`, on the first scene, sets `get_window().min_size = get_window().content_scale_size`, which is the viewport size from the settings above, so nothing is hardcoded twice. This is runtime code because there's no project setting for a minimum window size. It's set once, because it belongs to the window and stays after a scene change. The limit doesn't apply when `main.tscn` is run directly with F6, or when the game runs embedded in the editor (the Game tab or its floating window).

**Game embedding is off** (Editor → Editor Settings → Run → Window Placement → Game Embed Mode = Disabled; search "embed"). F5 then opens a real game window, so window size, integer scaling and click mapping behave the way they will in an exported build. It's an editor-wide setting, not stored in the project, so set it again on a new machine, and **restart the editor** after changing it, or F5 keeps embedding. `Engine.is_embedded_in_editor()` tells you which mode a run is in.

### Text
The project started in `viewport` mode, where text looked soft. The default font is a smooth vector font, drawn at 640x360 with anti-aliased (semi-transparent) edge pixels. The whole frame is then scaled up 2x or more with Nearest, so each grey edge pixel becomes a visible grey block, and the text looks blurry instead of crisp. Turning anti-aliasing off on the default font only makes it jagged, because it isn't designed for 16 px on a pixel grid. There were two fixes:
- **A pixel font** in `viewport` mode, drawn on the pixel grid and used at its native size with **Antialiasing = None**. It's crisp, but small pixel text is harder to read in long blurbs.
- **`canvas_items` stretch mode** with a regular font. Godot then draws 2D at the window's real resolution, scaling the canvas instead of the finished frame, so text is rasterized at its final size and comes out sharp. Sizes and positions stay in 640x360 units, so the layout doesn't change. With **Scale Mode = integer** kept, pixel art at whole-pixel positions comes out exactly as in `viewport` mode, because each art pixel still covers an exact block of screen pixels. What changes: anything at a fractional position, or scaled or rotated, is drawn on the finer screen grid instead of the art grid, so moving or rotating art can look slightly out of step with its own pixels. Screen-space shaders also work in screen pixels, so the popup blur's `spread` has to scale with the window. SKAVO's art is static on whole pixels, so the only visible changes would be sharp text and the blur width.

**Chosen: `canvas_items` with a regular font** (feature 10), because a regular font is easier to read in long blurbs. The only cost here is the blur width. Switch back to `viewport` only if the game gets lots of moving, rotating or scaled art that must stay on the art's pixel grid; text would then need a pixel font.

**Font: Alegreya Regular** (`art/fonts/Alegreya/Alegreya-Regular.ttf`), set as **Project Settings → GUI → Theme → Custom Font**, so every Control uses it unless it overrides the font. It's a calligraphic book serif made for long reading, which suits the history blurbs. The import settings are the defaults (Grayscale antialiasing, Light hinting, no MSDF), and the size is Godot's default, 16. Titles use larger sizes, set in the project theme (see [theme.md](theme.md)). At 16 a line is about 22 px tall, and the lowercase letters are about 15% shorter than the old default font's. To change the size everywhere, set **Default Font Size** in the theme.

It's under the SIL Open Font License: free for any use, including commercial, with no in-game credit required, but the license must ship with the font. `OFL.txt` sits next to it. Godot doesn't export `.txt` files by default, so when exports are set up, add `art/fonts/*/OFL.txt` to **Export → Resources → Filters to export non-resource files**.

## Rendering

| Setting | Value | Why |
|---|---|---|
| Renderer | Compatibility | 2D only, widest hardware support, and it can export to web |
| Default texture filter | Nearest | Pixel art stays crisp instead of being bilinear-blurred when scaled |

## Grid sizing
Tiles are 32x32 px, so the 8x8 grid is 256x256 px. That leaves 360 - 256 = 104 px of vertical room and 384 px of horizontal room in the viewport for the hint, dig counter and title. 32 px is big enough for the dirt and dug-ground art to read clearly.

## Art scale
All art is drawn at the viewport's pixel size and shown at 1x: one art pixel is one viewport pixel. Nothing is scaled by a different factor from the rest, so every pixel on screen is the same size, and there are no mixed pixel sizes ("mixels"). The viewport size sets how big each piece of art can be:
- **Tiles: 32x32.** Eight tiles plus margins and the title have to fit in 360 px. 40 px would leave 40 px for all of that, and 48 px doesn't fit at all.
- **UI:** panels and buttons drawn at 1x. Text uses a regular font, which `canvas_items` draws at screen resolution, so it's the one thing that isn't on the art grid (see [Text](#text)).
- **Indexed PNGs:** the art is drawn in Aseprite's indexed mode and exported as indexed PNGs, with palette slot 0 as transparency (see [art-brief.md](art-brief.md#palette-slot-0-is-transparency)). Godot converts them to RGBA when it imports them, so the palette doesn't exist at runtime: only each pixel's final color and alpha reach the game. A palette change is made in Aseprite and re-exported.
- **Artifacts: 64x64**, shown at 1x in the popup's 64x64 slot. They don't need to match the tile size, because they never appear on the grid. The tile only shows a generic find frame. See [artifacts.md](artifacts.md#sprites) and [art-brief.md](art-brief.md).

**What's expensive to change.** Pixel art can't be resampled, so any change in size means redrawing the art. In code, the tile size is the one constant `Tile.SIZE`, but layout positions (the grid's offset, the side panel, the labels) are in viewport pixels and have to be redone. The viewport size is a single setting, but changing it changes the size of everything on screen, and 640x360 is the largest 16:9 size that scales by a whole number to 720p, 1080p, 1440p and 4K. For example, 1280x720 shows at 1x on a 1080p screen, with wide borders around it.

## Git
- `.gitignore` excludes `.godot/` (the editor's import cache, rebuilt automatically).
- `.gitattributes` normalizes text files to LF.
- `*.uid` files (for example `dig_grid.gd.uid`) **are** committed. Godot 4.4+ uses them to keep references stable when files move.
- Remote: `https://github.com/DeadManLogan/SKAVO.git`, branch `main`. One commit per finished feature (or task), then push.
