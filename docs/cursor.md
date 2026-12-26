# Mouse cursors

Two drawn cursors replace the system one: a trowel everywhere, and a work glove over buttons. The art specs are in [art-brief.md](art-brief.md#mouse-cursors-cursor_defaultpng-cursor_pointerpng). This doc covers how the game shows them.

## GameCursor autoload (`scripts/game_cursor.gd`)
| Godot cursor shape | Image (`art/ui/`) | Click point, in art pixels |
|---|---|---|
| `CURSOR_ARROW` | `cursor_default.png` | (0, 0), the tip of the blade |
| `CURSOR_POINTING_HAND` | `cursor_pointer.png` | (6, 0), the tip of the index finger |

If the art is redrawn with a different click point, change the matching `*_HOTSPOT` constant.

- **Hardware cursor** (`Input.set_custom_mouse_cursor()`): the OS draws it, so it has no lag. A sprite following the mouse would trail it by a frame, which is noticeable when aiming at tiles.
- **Scaled in code.** The OS draws the image at its own size, outside the game's stretch scaling. So `_update_cursors()` enlarges each image with nearest-neighbor by the window's whole-number scale and multiplies the click point by the same factor. It runs at startup and on every window `size_changed`, so the cursor's pixels stay the same size as the rest of the art.
- **An autoload**, because the resize handling has to work in every scene, including the title menu. No other script calls it.

## Which cursor shows
Godot picks the shape from the Control under the mouse: **Inspector → Control → Mouse → Default Cursor Shape**. Buttons use **Pointing Hand**. Everything else keeps the default, Arrow.

**Every new button needs this set by hand**, because a `Button` defaults to Arrow and a Theme can't change it. Set so far: `MuteButton`, `PlayButton`, `DigAgainButton`, `MenuButton`, `CollectionButton` in the title menu and the summary, and `CloseButton` in the popup and the collection. Collection entries get it in code, only once found.

There's no separate cursor over dug cells, because the [hover highlight](grid.md#hover-highlight) already shows where a click digs.

## Web
Browsers limit cursor images to 128 px, which the 32x32 canvas reaches at 4x. Above that, the browser may show its own cursor. On high-DPI screens the cursor may also come out at the wrong size. Check both in the web build (feature 19).

## Pitfall: a script created outside the editor
Registering `game_cursor.gd` as an autoload first failed at startup with "Failed to instantiate an autoload, can't load from path". Project Settings stores the autoload as a UID, and the new script wasn't in Godot's UID cache yet. **Project → Reload Current Project** fixes it.
