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

## Provisional (expected to change)
The palette, UI and screen colors aren't decided yet. For now:
- Screen background: `#3b2f2a` (dark brown)
- Undug dirt tiles: about `#a0805a` (tan)
- Dug tiles: `#4a3628` (dark brown)

Make sure each sprite reads on both the dark browns and the tan. Dark bronze and lead objects will likely need an outline or rim light. Working in Aseprite's **indexed color mode** with a shared palette means a later palette change is a palette swap rather than repainting 10 sprites.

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
| 2 and up | 64, 96, ... | Undug dirt variants, at least 3 (4 recommended) |

With 4 dirt variants the strip is 192x32. The game picks a random dirt variant for each tile and works out the number of variants from the strip's width. To add variants later, **append them at the end**. Never reorder the frames.

Export from Aseprite with **File → Export Sprite Sheet**: Sheet Type "Horizontal Strip", no borders, padding or trim, at 1x. The file goes into `art/terrain/` in the game repo.

### Fixed constraints
- **Size:** 32x32 per frame.
- **Fully opaque:** every pixel of every frame is solid. A tile covers its whole cell, and the screen background must never show through.
- **View:** straight top-down, with the light from the top-left like the artifacts.
- **Seamless:** tiles sit edge to edge with no gaps, in any random arrangement. Every frame must tile with every other frame on all four sides. Draw in Aseprite's tiled mode (**View → Tiled Mode**) to check the seams.

### Undug dirt (frames 2 and up)
Dry, sun-baked Mediterranean hillside soil: warm tan to ochre, with a few small stones and maybe the odd blade of dry grass.
- All variants share the same base colors and overall brightness. They differ only in small details, so the grid looks natural with no checkerboard or visible pattern.
- Keep distinct details (stones, tufts) at least 2 px away from the edges, so they're never cut off at a seam. The base texture runs right to the edges and must wrap.
- **Nothing that could pass for a clue.** No sherds, glints, odd-colored spots or disturbed-looking soil. Players read every difference on the grid as a hint about what's buried, and the dirt mustn't lie to them.

### Dug ground (frame 0)
The soil a step down: clearly darker than the dirt, so dug cells stand out at a glance. Real excavations are dug in square units with straight walls, so a hard straight edge at the tile border is authentic.
- It must tile with itself with no visible seam, so neighboring dug cells read as one pit or trench.
- No rim, lip or wall shading inside the frame. Every dug tile would draw it, and it would show up as lines between neighboring dug tiles.

### Find (frame 1)
Frame 0 with a generic find in it: something partly exposed in the soil, such as a pale curved edge or a bit of worn surface catching the light. Everything except the find stays identical to frame 0, so it sits seamlessly among dug tiles.
- **Generic, not one of the 10 artifacts.** The popup reveals what it is, and the same frame is used for every find.
- It's the highest-contrast thing on the grid, so the player can see at a glance which dug cells held something.
- Keep the find at least 6 px from every edge. Pit walls may later be drawn on top of dug tiles (see below), and they cover about 5 px along a side.

### Pit walls (not needed yet)
The MVP uses only `terrain.png`, so pits have no walls. Wall pieces (`edge_n/w/e/s`, corners) may be added later as a separate `terrain_walls.png`, which the game would draw over dug cells next to undug dirt. Keep any wall pieces already drawn in the library. `terrain.png` and its frame order won't change when walls are added.

There's one dug frame for now. Dug cells are at most 12 of the 64, so repetition there barely shows. Keep any extra dug variants in the library.
