# Title menu

The first screen of the game: its name, two lines of how-to-play, and the Play and Collection buttons. The two lines are all the onboarding v0.1 has.

## Scene (`scenes/title_menu.tscn`, `scripts/title_menu.gd`)
```
TitleMenu (Control)             Full Rect, script, the project's main scene
├── Background (ColorRect)      Full Rect, #3b2f2a
└── CenterContainer             Full Rect
    └── VBoxContainer           separation 16
        ├── TitleLabel          "SKAVO", ScreenTitle style, on the dark background
        └── Card (PanelContainer)
            └── VBoxContainer   separation 12
                ├── HowToPlayLabel      two lines
                └── Buttons (VBoxContainer)   separation 8, Shrink Center
                    ├── PlayButton
                    └── CollectionButton
```
- **The root is a `Control`**, so Full Rect works without a `CanvasLayer`: it has no `Node2D` parent (see [architecture.md](architecture.md#screen-space-ui-goes-on-a-canvaslayer)).
- **The look** comes from the [theme](theme.md). The title is styled text, not art, because the final name is still open.
- **How-to-play text:** it says "how far away the nearest artifact is" to match the hint label in a run. "The number" would be unclear next to "Digs left: N".
- **The game's name** is typed into `TitleLabel`, and also into `Title` in `main.tscn`. Both change with the final title, along with the project name (see [saving.md](saving.md#what-breaks-existing-saves)).
- **No Quit button:** it does nothing useful in a browser, and on desktop the window's X is enough.
- `_ready()` sets the window's minimum size (see [project-setup.md](project-setup.md#display)).

## Moving between scenes
| From | Button | What happens |
|---|---|---|
| Title menu | Play | `change_scene_to_file()` to `main.tscn`, which starts a new run |
| Title menu | Collection | Adds `collection_screen.tscn` on top. Close frees it (see [collection.md](collection.md)) |
| Run summary | Menu | `RunSummary.menu_pressed` → Main → `change_scene_to_file()` to `title_menu.tscn` |
| Run summary | Dig Again | `reload_current_scene()`. The current scene is `main.tscn`, so it skips the menu (see [run.md](run.md#restart)) |

Changing scene frees the old one, so nothing of a run is left behind. Finds and the mute are kept by the autoloads.

**Paths, not preloads.** The menu and `main.tscn` lead to each other. If each preloaded the other, loading one would need the other to be loaded first, a circular reference that can fail to load. `change_scene_to_file()` loads the target only when it's called. The collection can be preloaded, because it doesn't lead back to either scene.

During a run there's no way back to the menu until the summary.
