# UI theme

One Godot `Theme`, `art/ui/theme.tres`, styles every screen. It's set as **Project Settings → GUI → Theme → Custom**, so a new Panel, Button or Label picks up the look with nothing to assign. The font isn't in it: that's the project's Custom Font (see [project-setup.md](project-setup.md#text)). Why it looks like an excavator's field notes, the colors and the image specs are in [art-brief.md](art-brief.md#ui-panels-and-buttons).

## What it styles

| Item | Style |
|---|---|
| `PanelContainer` | `panel.png` as a 9-slice, 12 px of space around the content |
| `Button` | One frame of `button.png` per state: normal, hover, pressed |
| `Button` keyboard focus | 1 px ink line, 2 px outside the button. Only seen when moving with Tab or the arrow keys |
| `Label` | Ink text |
| Tooltip | Flat parchment box, ink outline and text |

**Label variations.** Set **Theme → Type Variation** on a Label to pick another style, instead of overriding its color or size:

| Variation | Look | Used for |
|---|---|---|
| `ScreenTitle` | 48, light | The game's name in the title menu |
| `WindowTitle` | 22, ink | Window titles, the artifact's name, "Digs left" |
| `SecondaryLabel` | Softer brown | Era, find counts |
| `NewTag` | Terracotta | "New!" in the find popup |
| `LightLabel` | Light | Text straight on the dark background |

A plain Label is ink, which can't be read on the dark brown background. Text belongs on a panel, or needs `LightLabel` or `ScreenTitle`.

## How it works
- **9-slice:** each `StyleBoxTexture` keeps the corners as drawn (16 px for the panel, 8 px for buttons) and repeats the edges and the center (Axis Stretch = Tile), so art pixels never stretch.
- **One button image, three states:** each state's `region_rect` picks its 24x24 frame from the strip.
- **Pressed text moves down 1 px** with the tile: content margins 5 top and 3 bottom instead of 4 and 4, so the button's size doesn't change. `hover_pressed` uses the same style, so the mute button looks the same with the mouse over it while the sound is off.
- **Panels hold their own margin.** The space around the content is in the panel style, so a card needs no `MarginContainer`.

## Changing the look
- **New art:** replace `panel.png` or `button.png` at the same size and layout. Nothing else changes.
- **Colors and sizes:** open `theme.tres` in the editor's Theme panel. Edited as text, it needs `Color(r, g, b, a)` with values from 0 to 1. Hex strings don't load.

**Not in the theme:** the pointing hand over buttons ([cursor.md](cursor.md)), container separations, and the `#3b2f2a` `Background` in the title menu, `main.tscn` and the collection. Those are set on the nodes.
