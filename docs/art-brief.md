# SKAVO art brief

For the pixel-art agent. This brief covers what the game needs from the art. Everything about how it's built stays in the game repo.

## The game
SKAVO is a small 2D top-down archaeology game set on a **Roman-era Mediterranean hillside**, around the 1st century BC to the 3rd century AD. The player digs tiles on an 8x8 grid of dirt to find 10 buried artifacts. When one is found, a popup shows its sprite with its name, era and a short real-history blurb. The aim is to make players curious enough to look up the era afterward, so the objects should feel real, used and old, not like fantasy loot.

## Artifact sprites: fixed constraints (expensive to change later)
- **Canvas:** 64x64 px per artifact. That's twice the size of a grid tile, because artifacts are only shown in the popup, never on the grid.
- **Background:** transparent. Bake in no background, ground or drop shadow.
- **Alpha:** fully opaque or fully transparent pixels only. Show translucency (glass) with color, not with partial alpha.
- **Edges:** no anti-aliasing against a background color. The game's colors will change, and a halo blended into today's colors would show later.
- **Export:** PNG at 1x (100%). Don't export upscaled: the game scales with nearest-neighbor filtering at whole-number multiples, so every source pixel shows. The popup shows sprites at 1x, so their pixels are the same size as the terrain's.
- **Files:** one PNG per artifact, named exactly as listed below. A sprite sheet is fine as a working file, but deliver the separate PNGs as well. They go into `art/artifacts/` in the game repo.
- **Framing:** fill roughly 48–56 px of the canvas, with a small margin. Each object fills the frame whatever its real size, the way icons do, so a coin and a whole amphora read at the same size.
- **Consistency:** the same light direction (top-left), outline rule and level of detail across all 10. Show each object from its most recognizable side, either flat-on or a slight 3/4 view, the way it would appear in a museum catalog.

## Colors
All the art shares one palette of 21 colors: the original 18, plus three UI colors added **at the end** (2026-12-26), so the older slots didn't move: the parchment `#e6d3a8`, the mouse-over button `#e0ab5e` and the screen background `#3b2f2a`. Work in Aseprite's **indexed color mode** with that palette, so a later change is a palette swap rather than a repaint.

Where sprites are seen:
- **Artifacts** sit on pale parchment (`#e6d3a8`) in the find popup, the run summary and the collection.
- **The screen background** is flat dark brown (`#3b2f2a`).

Keep the dark outline on every sprite. It's what separates pale objects (the dice, the coin, the glass) from the parchment.

The UI's own colors are in [UI panels and buttons](#ui-panels-and-buttons).

### Palette slot 0 is transparency
In indexed mode, Aseprite treats one palette index as "no pixel": the sprite's **transparent color**, index 0 by default (**Sprite → Properties**). A PNG export marks that index as fully transparent, so anything painted with it becomes a hole in the image.
- **Never paint with slot 0.** Real colors start at slot 1. Slot 0's RGB value doesn't matter, because it never shows.
- Watch out for outlines: many default palettes put black in slot 0. Black outlines drawn with it disappear on export, so use another slot for black.
- Artifacts need slot 0 as their transparent background. The terrain must be fully opaque, so it must not use slot 0 at all. A stray slot-0 pixel shows up as a hole in the ground.
- Every file shares one palette with the same slot 0, so a palette swap works across all of them.

## Artifact list
| File | Artifact | What it looks like |
|---|---|---|
| `denarius.png` | Silver denarius | Small silver coin with a laureate emperor's head in profile. Worn, with a slightly irregular edge and dark grey toning in the recesses. |
| `oil_lamp.png` | Terracotta oil lamp | Mold-made orange-red clay lamp: a round body with a decorated, slightly sunken top and a filling hole, a nozzle with a wick hole at the front and a small handle at the back. |
| `amphora.png` | Clay amphora | A whole transport jar, standing upright: a tall, slender buff or pale-orange clay body, a narrow neck with a thick rim, two handles running from the neck down to the shoulder, and a body tapering to a solid pointed foot. A few chips and some earthy crust, but complete. Tall and narrow, so let it fill the canvas height. |
| `fibula.png` | Bronze fibula | Bow-shaped brooch that works like a safety pin: an arched bow, a coiled spring at one end, the pin, and a catch plate. Green-brown patina with a few bronze highlights. |
| `strigil.png` | Strigil | Bronze bathhouse scraper: a straight handle joined to a curved, spoon-like blade with a concave channel, roughly a J shape. Patina with worn bright edges. |
| `stylus.png` | Bronze stylus | Thin writing pen for wax tablets: a sharp point at one end and a flat spatula-shaped eraser at the other. Long and thin, so lay it diagonally. |
| `sigillata_sherd.png` | Terra sigillata sherd | Broken piece of a glossy, bright red-orange bowl, possibly with molded relief decoration such as an egg-and-dart border. The broken edges show the paler clay inside. |
| `sling_bullet.png` | Lead sling bullet | Almond-shaped lead slug, dull grey, sometimes with a raised inscription or symbol such as a thunderbolt. Low contrast, so it needs a rim light. |
| `unguentarium.png` | Glass unguentarium | Small perfume or oil bottle with a long narrow neck and a bulbous body. Pale blue-green glass with iridescent weathering patches. |
| `gaming_die.png` | Bone gaming dice | A pair of off-white to yellowish bone cubes, slightly irregular, with ring-and-dot pips. Opposite faces usually add up to seven. |

## Terrain tiles
The ground of the dig site. The 8x8 grid is 256x256 px and the player sees all 64 tiles at once, so any repeat or odd tile stands out. Each tile shows one of three states: undug dirt, dug ground, or dug ground with a find in it.

### Frames
One PNG, `terrain.png`, as a horizontal strip of 32x32 frames in **exactly this order**:

| Frame | x offset | Content |
|---|---|---|
| 0 | 0 | Dug ground |
| 1 | 32 | Dug ground with a find |
| 2 and up | 64, 96, ... | Undug dirt variants, 8–10 |

The strip has 10 dirt variants (384x32). The game picks a random dirt variant for each tile and works out the number of variants from the strip's width. To add variants later, **append them at the end**. Never reorder the frames.

Export from Aseprite with **File → Export Sprite Sheet**: Sheet Type "Horizontal Strip", no borders, padding or trim, at 1x. The file goes into `art/terrain/` in the game repo.

### Fixed constraints
- **Size:** 32x32 per frame.
- **Fully opaque:** every pixel of every frame is solid. A tile covers its whole cell, and the screen background must never show through.
- **View:** straight top-down, with the light from the top-left like the artifacts.
- **Seamless:** tiles sit edge to edge with no gaps, in any random arrangement. Every frame must tile with every other frame on all four sides. Draw in Aseprite's tiled mode (**View → Tiled Mode**) to check the seams. The one intended exception is the cell edge on the dirt frames (see below).

### Undug dirt (frames 2 and up)
Dry, sun-baked Mediterranean hillside soil: warm tan to ochre, with a few small stones and maybe the odd blade of dry grass.
- All variants share the same base colors and overall brightness. They differ only in small details, so the grid looks natural with no checkerboard or visible pattern.
- Keep distinct details (stones, tufts) at least 2 px away from the edges, so they're never cut off at a seam. The base texture runs right to the edges and must wrap.
- **Nothing that could pass for a clue.** No sherds, glints, odd-colored spots or disturbed-looking soil. Players read every difference on the grid as a hint about what's buried, and the dirt mustn't lie to them.
- **More variants hide the repeat.** With 64 tiles on screen, 6 variants still show the same stone more than 10 times. Aim for 8–10, each with a different small detail (stone position, crack, tuft, a slightly lighter patch), all equally plain.
- **The game never puts the same variant next to itself**, diagonals included, so no variant needs to be designed to repeat beside itself. The rule needs at least 5 variants.

#### Cell edge
A subtle line on every dirt frame, so the player can see where cells begin and end.
- **A 1 px shadow along the right and bottom edges only**, in its own palette colour: a dirt shade at about luma 125–130. Not terracotta, the pebble outline colour, which would make the line read as a drawn grid. The same colour can serve the clods in the dig animation. Each seam then shows a single 1 px line: the shadow of the tile on its left or above. Shadows on the right and bottom match the top-left light.
- **Subtle:** it should read as a groove between square units, not as a drawn grid. If it's the first thing you notice on the screen, it's too strong.
- **Identical on every variant:** the same pixels in the same place, so the edge never differs from tile to tile and can't be read as a clue. A slightly broken, irregular line is fine, as long as it's the same on all variants.
- The base texture still wraps inside the line, and details stay at least 2 px away from the edges, so the line is never broken by a stone.
- Frames 0 and 1 (dug) get **no** edge, so neighboring dug cells keep merging into one pit. Where dirt meets a dug cell, the dirt's own shadow and the darker dug ground are enough.

### Dug ground (frame 0)
The soil a step down: clearly darker than the dirt, so dug cells stand out at a glance. Real excavations are dug in square units with straight walls, so a hard straight edge at the tile border is authentic.
- It must tile with itself with no visible seam, so neighboring dug cells read as one pit or trench.
- No rim, lip or wall shading inside the frame. Every dug tile would draw it, and it would show up as lines between neighboring dug tiles.

### Find (frame 1)
Frame 0 with a generic find in it: something partly exposed in the soil, such as a pale curved edge or a bit of worn surface catching the light. Everything except the find stays identical to frame 0, so it sits seamlessly among dug tiles.
- **Generic, not one of the 10 artifacts.** The popup reveals what it is, and the same frame is used for every find.
- It's the highest-contrast thing on the grid, so the player can see at a glance which dug cells held something.
- Keep the find at least 6 px from every edge. Pit walls may later be drawn on top of dug tiles (see below), and they cover about 5 px along a side.

### Dig animation (`dig_soil.png`)
When the player digs a tile, the soil clears off it over a few frames before the tile switches to dug ground (frame 0) or the find (frame 1). The find is revealed at that switch, and the find horn plays with it, so the reveal is the payoff of the dig.

- **File:** `dig_soil.png` in `art/terrain/`, a horizontal strip of 32x32 frames, exported the same way as `terrain.png`. Named after the soil type, like the dig sound `dig_soil.wav`, so other soils can get their own strip later.
- **Frames:** 5, played in order at an even pace over about 0.44 s (the length of the dig sound), so about 10 fps. The game counts the frames from the strip's width, so the count can change without code changes. The speed is tuned in the game.
- **Fully opaque**, like the terrain. Edges don't need to tile with the neighbors while it plays, because it's on screen for half a second.
- **Story, matching the sound** (a blade pushing into the soil, then dirt lifted and crumbling off it), one line per frame:
  1. A straight blade slot across the tile with cracks branching off. A straight cut reads as a tool. Random cracks risk a "spider" look.
  2. The cracks widen and slabs tilt up, with dark ground showing in the gaps.
  3. The slabs break into clods. The clods get lighter on top and their shadow moves bottom-right, which is how "lifted" reads from straight above. About 50% dug ground shows.
  4. The clods crumble to crumbs, about 80% dug ground.
  5. Dug ground with a few crumbs left, so the switch to frame 0 or frame 1 is a small final step.
- **First frame:** a plain dirt variant with the cell edge under the slot and cracks. The tile's own pebbles disappear when this frame replaces its dirt variant and nothing covers that cut, so the slot has to be strong enough to draw the eye.
- **No find in any frame.** The same strip plays for every dig, empty or not. A find showing up early would spoil the reveal, and a different animation for finds would be a giveaway.
- **Spoil spray, not now:** clods thrown off to one side would have to leave the cell, so they can't be in this opaque strip. If the dig still feels flat with the strip, a later transparent `dig_spoil.png` (64x64 centred on the cell, 3–4 clods arcing to one side) can be drawn above the neighbouring tiles.

### Pit walls (not needed yet)
The game uses only `terrain.png` and `dig_soil.png` for the ground, so pits have no walls. Wall pieces (`edge_n/w/e/s`, corners) may be added later as a separate `terrain_walls.png`, which the game would draw over dug cells next to undug dirt. Keep any wall pieces already drawn in the library. `terrain.png` and its frame order won't change when walls are added.

There's one dug frame for now. Dug cells are at most 12 of the 64, so repetition there barely shows. Keep any extra dug variants in the library.

## Hover highlight (`tile_highlight.png`)
Drawn over the undug cell under the mouse, so the player can see which cell a click will dig. It only shows on cells that can be dug, never on dug ones.

- **File:** `tile_highlight.png` in `art/ui/`, 32x32, transparent background (palette slot 0), drawn exactly over the cell.
- **No fill.** Fully opaque or fully transparent pixels only, so the dirt has to show through: use an outline or corner brackets of 1–2 px, inside the 32x32.
- **Reads on every dirt variant** at a glance, and covers the cell edge line where they overlap. A pale warm color fits the palette.
- **Not like the find.** The find is a pale shape in the middle of a dug cell, so keep the highlight at the cell's border and out of the middle.
- **Static, one frame.** It already moves with the mouse, and a pulse on a 1 px border reads as jitter at 2x or 3x. The existing corner brackets fit: retune them against the new edge line and variants.

## Mouse cursors (`cursor_default.png`, `cursor_pointer.png`)
These replace the system mouse cursor everywhere in the game: over the dirt, the dug ground, the dark screen background and the parchment panels.

**Status:** both drawn (2026-12-24), in `art/ui/`.

| File | Shown | Content | Click point (x, y) | Drawn size |
|---|---|---|---|---|
| `cursor_default.png` | Everywhere by default | An archaeologist's pointing trowel, lying diagonally: the tip of the blade at the top left, the handle toward the bottom right | **(0, 0)** | 24x24 px |
| `cursor_pointer.png` | Over buttons | A gloved right hand seen from the back, index finger pointing up: a golden suede work glove with a blue wrist band | **(6, 0)** | 20x22 px |

The click points are in 1x pixels. When the game scales a cursor up, multiply its click point by the same factor: at 3x, (6, 0) becomes (18, 0).

- **Files:** two separate PNGs in `art/ui/`, each on a 32x32 canvas with a transparent background (palette slot 0), at 1x. The game scales them up to match the rest of the art, so don't export them larger. Keep the canvas at 32x32: browsers reject cursor images over 128 px, which is this size at 4x.
- **Size of the drawing:** about 20–24 px, against the top-left of the canvas. Any bigger and it hides too much of the 32 px tile being aimed at.
- **The click point is one exact pixel.** On the trowel it's the tip of the blade, which must be an opaque pixel at **(0, 0)**, the canvas's top-left corner. On the glove it's the top of the index fingertip, an opaque pixel at **(6, 0)**. If the glove is ever redrawn, update that number here and in the game. In both cursors the click point is a pixel of the dark outline.
- **Fully opaque or fully transparent pixels only**, with no drop shadow.
- **Reads on light and dark:** the cursor passes over tan dirt, dark brown pits and the dark UI. Use a closed 1 px dark outline around lighter fills: a pale steel blade and a warm wooden handle for the trowel, golden suede for the glove. The glove is close to the dirt in color, which is fine because it only shows over buttons. The outline still separates it from a tan button.
- **Reads next to the hover highlight:** pale corner brackets sit at the border of the tile under the mouse. The dark outline keeps the blade separate from them, and the blade is blue-grey steel rather than the brackets' off-white. The trowel can cover the bottom-right bracket, and the other three stay visible.
- **Blue marks the player's tools:** the trowel's steel and the glove's wrist band share the same blues, which ties the two together and sets them apart from the warm ancient finds.
- **One set:** both cursors share the same outline, light from the top left, and similar visual weight, so switching between them doesn't look like a jump in size.
- **Static, one frame each.** No pressed or digging version.

## UI panels and buttons
**Status:** the style is chosen, and both images are drawn (2026-12-26): `art/ui/panel.png` and `art/ui/button.png`.

### The look
**An excavator's field notes:** pale parchment panels with dark ink text, lying on a dark brown background. The find popup is the reference. Every other screen (run summary, collection, title menu, side panel) should look like it belongs to that window.

- **Parchment, because of the artifacts.** Their dark outlines disappear on dark brown and show clearly on parchment. So do the black silhouettes of artifacts not found yet.
- **The artifact is the star.** The panel frames the sprite and the history text, so it stays quieter than both.
- **The background stays flat dark brown**, so the parchment stands out.
- **The title is plain text for now.** The game's final name isn't settled, so there's no logo or title lettering to draw yet.
- **No scenery in the UI.** Pegs, string and tools around the site are a separate, later idea.
- **Text is a font, never drawn into the art:** Alegreya, a calligraphic book serif. It's drawn at screen resolution, so its edges are smoother than the pixel art around it.

### Colors in use
"New" colors are the three added to the shared palette on 2026-12-26 (see [Colors](#colors)). The rest are already in it.

| Use | Color | In the palette |
|---|---|---|
| Panel fill (parchment) | `#e6d3a8` | New |
| Main text, all borders (ink) | `#39202e` | Yes |
| Secondary text (era, counts) | `#593a31` | Yes |
| "New!" tag | `#83443e` | Yes |
| Text on the dark background | `#f5efe8` | Yes |
| Button | `#c98d3f` | Yes |
| Button, mouse over | `#e0ab5e` | New |
| Button, pressed (terracotta) | `#83443e` | Yes |
| Text on a pressed button | `#f5efe8` | Yes |
| Screen background | `#3b2f2a` | New |

Text needs a contrast ratio of at least 4.5:1 with whatever is behind it. Ink is 10:1 on the parchment and 5.2:1 on the button, and the light text is 6.4:1 on the pressed button.

- **The parchment isn't `#dac282`**, the nearest older color. That's the lit face of the dice, so they would partly blend into the panel, and the "New!" tag would drop below 4.5:1.
- **The pressed button is terracotta with light text**, not a darker ochre. A darker ochre looked too much like the normal button, and a lighter one even more so.

### How a 9-slice works here
Panels and buttons come in many sizes, so each is one small image cut into a 3x3 grid. The four corners are drawn as they are, the four edges repeat along their side, and the center fills the rest. This gives three rules:
- **Corners** hold all the special detail (a fold, a worn corner, a pin).
- **Edges** repeat, and can be cut off at any pixel where they meet a corner. A plain line always works. A pattern has to look fine when cut anywhere.
- **The center** repeats under the text, so keep it flat, or nearly flat. A visible stain or fibre would show up as a grid.

For both files: 1x scale, transparent background (palette slot 0), fully opaque or fully transparent pixels only, light from the top left, no drop shadow. Irregular or torn outer edges are fine, using transparent pixels.

### Panel (`panel.png`)
- **File:** `art/ui/panel.png`, 48x48, with 16x16 corners, 16 px edge pieces and a 16x16 center.
- **Text starts 12 px in from each side**, so keep the border and its detail within the outer 12 px.
- **Used on every screen, at very different sizes.** It should look right at all of them:

| Where | Size (px) |
|---|---|
| Find popup | 448 wide, 262–288 tall |
| Run summary | 448 wide, up to 269 tall |
| Collection | 408x289 |
| Title menu | 414x155 |
| Side panel, next to the dig site | 248x112 |

- **The outer ink line barely shows on the dark brown background**, so anything that should be noticed goes on the parchment, inside that line.

**The border, as drawn:** a sheet from an excavator's notebook.
- A 1 px ink outline with small clipped corners. Inside it, a pale edge at the top and left and a slightly darker one at the bottom and right, so the sheet reads as paper on the dark background.
- A solid 1 px ruled margin in `#b0743e`, 5 px in from the outside. The lines run 2 px past each other at the corners, like hand-ruled lines or the grid crosses on a site plan.
- One dog-eared corner, bottom right, 11x11 px.
- **The margin is solid, not broken.** A dashed line leaves a stub of a dash wherever the edge is cut. Every edge piece is the same along its whole length, so it can be cut at any pixel.
- The center, and everything more than 12 px in, is flat `#e6d3a8`. The smooth text needs no help on it: a paper texture would only repeat as a grid behind the words.

### Buttons (`button.png`)
- **File:** `art/ui/button.png`, a 72x24 horizontal strip of three 24x24 frames in this order: **normal, mouse over, pressed**. Each frame is its own 9-slice with 8x8 corners.
- **Size on screen:** 31 px tall and 56–89 px wide, around one line of text. The text starts 10 px in from the left and right, and 4 px in from the top and bottom, so keep the edges and bevel within the outer 4 px.
- **Reads as clickable at a glance**, on both the parchment and the dark brown background.
- **A lighter top-left edge inside the outline.** The ink outline can't be seen against the dark brown background (1.15:1), so this edge is what makes the button look raised there.
- **A stronger light edge on mouse over.** Its fill is only slightly lighter than the normal one (1.38:1), so the edge has to carry part of the change.
- **The three states have the same outline**, so the button doesn't appear to change size. Mouse over is lighter, and pressed is terracotta and looks pushed in.
- **Pressed also means "on".** The sound button stays pressed while the sound is off, so that state has to look right when it's held, not just for a moment.
- **It may be close to the dirt in color.** Buttons never sit on the dig site itself.

**The button, as drawn:** a small clay tile lying on the notebook page. Paper is for reading, and clay is for pressing.
- **Shape:** the same 1 px ink outline and clipped corners in all three states.
- **Normal:** a pale edge (`#dac282`) at the top and left, a darker one (`#b0743e`) on the right, and a 2 px front face (`#b0583a`) at the bottom that gives the tile its thickness.
- **Mouse over:** the same tile in stronger light. The top and left edge turns off-white (`#f5efe8`).
- **Pressed:** the front face disappears, the top and left edges fall into shadow (`#593a31`), and a thin lit line (`#b0583a`) shows at the bottom and right.
- **In the game,** the text moves down 1 px while the button is pressed, so it goes down with the tile. The bottom 3 px are the edge and nothing else, so there's no detail in the way.
