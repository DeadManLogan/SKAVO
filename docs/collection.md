# Collection screen

A full screen with every artifact in the game. Found ones show their sprite, with "×N" when found more than once, and clicking one opens its name, era and blurb. The rest are black silhouettes. The counts come from [`SaveGame`](saving.md).

## Flow
It opens from two places, and Close frees it, which uncovers whatever was underneath:
- **Title menu:** `CollectionButton` → `TitleMenu._on_collection_button_pressed()` → `add_child()` of a new `collection_screen.tscn`.
- **Run summary:** `CollectionButton` → `RunSummary.collection_pressed` → `Main._on_run_summary_collection_pressed()` → the same `add_child()`.

The screen is created on each opening instead of being hidden and reused, so `_ready()` always reads the current finds and there's no refresh code. It has no other setup, so any scene can open it with the same line.

## Screen (`scenes/collection_screen.tscn`, `scripts/collection_screen.gd`)
```
CollectionScreen (CanvasLayer)    layer 2, script
├── Background (ColorRect)        Full Rect, #3b2f2a, Mouse Filter = Stop
├── CenterContainer               Full Rect
│   └── Card (PanelContainer)     styled by the theme (see theme.md)
│       └── VBoxContainer         separation 12
│           ├── TitleLabel        "Collection"
│           ├── %FoundLabel       "Found N of M", kinds of artifact, not finds
│           ├── %Entries (GridContainer)  5 columns, separation 16, filled at runtime
│           └── CloseButton
└── ArtifactPopup                 instance, hidden, for the blurbs
```
- `_ready()` adds one entry per artifact from `Artifact.load_all()`, in file-name order. A new `.tres` appears here with no other change.
- **Its own CanvasLayer:** layer 2 covers `PopupLayer` (1), and the popup inside it blurs the collection, because the screen texture is captured per layer.
- **Opaque background, not the blur:** it's a full screen, not a window over the game.
- **Room:** 8 columns of 3 rows fit in 640x360, so 24 artifacts. More than that needs a `ScrollContainer` or pages.

## Entry (`scenes/collection_entry.tscn`, `scripts/collection_entry.gd`)
A 64x64 `TextureButton` with a `%CountLabel` in its bottom-right corner. `show_artifact(artifact, times_found)` sets it up, and must be called after `add_child()`, because the label isn't available before that.

- **Silhouette:** `self_modulate` set to black, which keeps only the sprite's shape. New artifacts get one with no extra art. It isn't `modulate`, because that would tint the label too.
- **Unfound entries** are disabled, with no name tooltip and the normal cursor. Found ones get the pointing hand in code.
- **Clicks:** the screen connects each entry's `pressed` in code, because entries only exist at runtime, and `bind(artifact)` tells the handler which one was clicked.
