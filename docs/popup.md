# Found-artifact popup

When a dig finds an artifact, a window opens in the middle of the screen with the artifact's sprite, name, era and blurb. The game behind it is blurred and darkened and can't be clicked until **Close** is pressed.

## Flow
`DigSite.artifact_found(artifact, cell)` → `Main._on_dig_site_artifact_found` → `ArtifactPopup.show_artifact(artifact, is_new)`, which fills the fields and calls `show()`. Close's `pressed` signal → `_on_close_button_pressed` → plays the click (`Sfx.play_click()`), `hide()`, then emits `closed`. Main waits for `closed` before showing the run summary after a last-dig find (see [run.md](run.md#run-end-summary)). The popup is one reused node: it's hidden in `main.tscn` and never freed.

## Scene (`scenes/artifact_popup.tscn`, `scripts/artifact_popup.gd`)
```
ArtifactPopup (ColorRect)        Full Rect, screen_blur shader, Mouse Filter = Stop, script
└── CenterContainer              Full Rect
    └── Card (PanelContainer)    the visible window, sized by its content
        └── VBoxContainer        separation 8
            ├── Header (HBoxContainer)     separation 12
            │   ├── SpriteSlot (Control)   64x64
            │   │   ├── %SpritePlaceholder (ColorRect)  gold #d4a93a, shown while sprite is null
            │   │   └── %Sprite (TextureRect)           Ignore Size, Keep Aspect Centered
            │   ├── Titles (VBoxContainer)  %NameLabel (WindowTitle), %EraLabel (SecondaryLabel)
            │   └── %NewLabel (Label)       "New!" (NewTag), top-right corner, hidden for duplicates
            ├── %BlurbLabel (Label)        autowrap Word (Smart), min width 424
            └── CloseButton (Button)       Shrink Center
```
- The card, the button and the text styles in brackets come from the [theme](theme.md), including the 12 px around the content.
- `%` nodes have **Access as Unique Name** on, so the script finds them as `%Sprite` and so on, regardless of their path in the scene.
- **The width comes from `BlurbLabel` alone** (424 + 2 × 12 from the panel style = 448 px). An autowrapped Label in a container needs its own minimum width to wrap at (Godot warns otherwise), so it's the single place the width is set. The height follows the text. The longest blurb (`sigillata_sherd`, about 335 characters) wraps to about 7 lines, and the panel stays well inside 360 px.
- **Sprite slot:** 64x64 with Keep Aspect Centered, the same size as the artifact sprites, so they show at 1x. If an artifact has no `sprite`, the gold placeholder shows instead. That only happens while a new artifact is waiting for its art.
- **"New!" tag:** shown the first time an artifact is ever found. Main records the find and passes `is_new`, which is true when `SaveGame.times_found()` is 1 (see [saving.md](saving.md)). The popup only shows what it's told, so it doesn't depend on saving.
- The labels and the blurb in the scene contain test text (denarius, sigillata) for F6 previews. `show_artifact()` overwrites all of it.

## Blocking the dig site
The root `ColorRect` covers the whole screen with Mouse Filter = Stop. GUI gets clicks before `_unhandled_input`, so while the popup is visible, no click reaches `DigSite` and nothing is dug. No "popup open" flag is needed. See [architecture.md](architecture.md) (input). It also means a second find can't happen while the popup is open.

## Placement: `PopupLayer` (CanvasLayer)
The instance lives under `Main/PopupLayer`, not directly under `Main`. Under a `Node2D`, Full Rect resolves to 0x0, and the window ended up hanging off the top-left corner. See [architecture.md](architecture.md#screen-space-ui-goes-on-a-canvaslayer). Layer 1 also draws above the game regardless of tree order.

## Blur backdrop (`shaders/screen_blur.gdshader`)
A `canvas_item` shader on the root reads `hint_screen_texture` (everything drawn before it, which is the whole game on layer 0), box-blurs it and mixes in a tint. The Compatibility renderer doesn't generate mipmaps for the screen texture, so the usual `textureLod()` blur doesn't work. The shader takes explicit samples instead: a (2 × radius + 1)² grid, 49 samples at radius 3, which is cheap at 640x360.

| Uniform | Default | Effect |
|---|---|---|
| `radius` | 3 | Samples per side. More is smoother and costs more. |
| `spread` | 1.5 | Game pixels between samples. Higher is a wider blur for the same cost. |
| `tint` | black, alpha 0.4 | Colour mixed over the blur. Alpha is the strength. |
| `game_pixel_scale` | 1 | Screen pixels per game pixel. Set at runtime, see below. |

They're tuned on the ShaderMaterial in `artifact_popup.tscn` (Inspector → Material).

**Window scale.** With `canvas_items` stretch mode (see [project-setup.md](project-setup.md#text)), the screen texture is at window resolution, not 640x360, so `SCREEN_PIXEL_SIZE` is one window pixel. Without a correction the blur would be half as wide at 2x and a third as wide at 3x. `artifact_popup.gd` sets `game_pixel_scale` from `get_viewport().get_final_transform()`, whose scale is the current stretch factor (2 at 1280x720). It's set in `_ready()` and again on the viewport's `size_changed`, so `spread` always means game pixels. The Inspector value of `game_pixel_scale` is overwritten at runtime, so leave it at 1.

## Reuse: collection
The [collection screen](collection.md) has its own instance of the popup, opened with `is_new` false, so a blurb looks the same there as when it was found.

## Reuse: run summary
The run-end summary ([run.md](run.md#run-end-summary)) uses the same pattern: a full-screen `ColorRect` under `PopupLayer` with Mouse Filter = Stop, the same shader with its own `ShaderMaterial`, and its own copy of `_update_blur_scale()`. Two users don't justify a shared base script yet. If a third blurred screen appears, move the backdrop code into one script both extend.
