# SKAVO docs

How the game is built and why. Code is the source of truth. If a doc disagrees with the code, fix the doc.

| Doc | Covers |
|---|---|
| [progress.md](progress.md) | Roadmap status, open questions, per-feature handoff notes |
| [roadmap.md](roadmap.md) | Post-MVP plan by version: each feature's starting scope, open questions, needed assets, parked ideas |
| [architecture.md](architecture.md) | Folder layout, logic/rendering split, data-driven content, node communication |
| [project-setup.md](project-setup.md) | Display, stretch and rendering settings and why they were chosen |
| [grid.md](grid.md) | `DigGrid`, cell coordinates, artifact burial, closest-artifact hint, tile rendering, dirt variants, dig animation, hover highlight, DigSite settings |
| [run.md](run.md) | Dig limit, run-end signals, side-panel UI, run-end summary and its buttons, restart |
| [title-menu.md](title-menu.md) | Title menu: scene, how-to-play text, moving between the menu and a run |
| [theme.md](theme.md) | The shared UI theme: panels, buttons, label variations, how to change the look |
| [popup.md](popup.md) | Found-artifact popup: scene, blur backdrop, "New!" tag, click blocking, `PopupLayer`, `closed` signal |
| [audio.md](audio.md) | `Sfx` autoload, where each sound plays, pitch variation, mute, the autoload pitfall |
| [cursor.md](cursor.md) | `GameCursor` autoload, cursor scaling and click points, the pointing hand over buttons |
| [collection.md](collection.md) | Collection screen: opening it, entries, silhouettes, room for more artifacts |
| [saving.md](saving.md) | `SaveGame` autoload, the save file, what breaks existing saves |
| [artifacts.md](artifacts.md) | `Artifact` Resource, loading, adding an artifact, sprite pipeline, blurb voice |
| [art-brief.md](art-brief.md) | Specs for the pixel-art agent (separate art repo): artifact sprites and list, terrain tile strip, hover highlight, mouse cursors, UI look, panels and buttons |
| [sound-brief.md](sound-brief.md) | Specs for the sound agent: format, style, and the final design of each sound effect |

New system, new doc: when a feature adds a system that needs explaining (artifacts, hints, run state, audio), add a doc here and a row to this table.

Claude's project instructions are in [../.claude/CLAUDE.md](../.claude/CLAUDE.md), and its workflow skills are in [../.claude/skills/](../.claude/skills/).
