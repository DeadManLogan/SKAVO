# Audio

Four sound effects and a mute toggle. The sounds themselves (design, format, file specs) are in [sound-brief.md](sound-brief.md). This doc covers how the game plays them.

## Sfx autoload (`scenes/sfx.tscn`, `scripts/sfx.gd`)
`Sfx` is a scene autoload (**Project Settings → Globals → Autoload**, Node Name `Sfx`). It's an autoload because "Dig again" reloads `main.tscn`: a player inside the run scene would be freed mid-sound, so the Dig again click would be cut off. Godot keeps autoloads across scene reloads.

It's a scene rather than a bare script so each sound's settings live on its player in the Inspector. The script only has one-line `play_*()` functions. `sfx.gd` has no `class_name`, because it would clash with the autoload name `Sfx`.

```
Sfx (Node)                 scripts/sfx.gd
├── Dig (AudioStreamPlayer)     AudioStreamRandomizer(dig_soil.wav), random pitch ±1.6 semitones, Max Polyphony 3, −6 dB
├── Find (AudioStreamPlayer)    find.wav, −3 dB
├── RunEnd (AudioStreamPlayer)  run_end.wav, −3 dB
└── Click (AudioStreamPlayer)   AudioStreamRandomizer(click.wav), random pitch ±1.6 semitones, −12 dB
```

- **Plain `AudioStreamPlayer`, not `AudioStreamPlayer2D`.** A 2D player is positional: it pans and attenuates by its distance from the screen center. Under a plain `Node` it sits at (0, 0), so it would sound quieter and panned left. Feedback sounds should be centered and full.
- **Volume** is balanced on the players, not in the files: every file is peak-normalized to about −1 dBFS (see the brief). The dig sits under the cornu calls and the click well under the dig.
- **Pitch variation** comes from an `AudioStreamRandomizer` with **Random Pitch** (the Inspector shows semitones, the `.tscn` stores the ratio: 1.6 semitones is about 1.097). It picks a pitch per playback. Setting `pitch_scale` before `play()` instead would change every voice still playing on that player, so a quick second dig would bend the tail of the first.
- **Max Polyphony 3** on Dig: the file is 0.44 s, so fast digs overlap instead of cutting each other off. The others don't need it: the find popup blocks further digs, and the run end and clicks are one at a time.

## Where each sound plays
Each sound is played by the script that owns its moment, by calling the autoload directly.

| Sound | Called from | Moment |
|---|---|---|
| Dig | `DigSite._try_dig()` | Every successful dig, at the click, with the start of the dig animation |
| Find | `DigSite._reveal()` | A dig with an artifact, when the dig animation ends and the find appears, just before `artifact_found` |
| Run end | `RunSummary.show_summary()` | The summary opens. Not on `run_ended`: on a last-dig find that fires while the find popup is still open, and Main's `await` already makes `show_summary()` the right moment |
| Click | `ArtifactPopup._on_close_button_pressed()`, `RunSummary._on_dig_again_button_pressed()`, `_on_collection_button_pressed()` and `_on_menu_button_pressed()`, `TitleMenu._on_play_button_pressed()` and `_on_collection_button_pressed()`, `CollectionScreen._on_close_button_pressed()` and `_on_entry_pressed()`, `Main._on_mute_button_toggled()` | A button press |

DigSite stays UI-free: sound isn't UI, and keeping the dig sounds next to the dig animation puts all dig feedback in one place. The dig animation lasts as long as the dig sound (0.44 s), so the find horn starts as the dig sound ends and the find appears (see [grid.md](grid.md#dig-animation)).

## Mute
`Sfx.set_muted(muted)` and `Sfx.is_muted()` mute the **Master** bus with `AudioServer.set_bus_mute()`. Every player is on Master, so this silences everything.

- `AudioServer` is global, so the mute survives "Dig again" with no state of its own. Main's `_ready()` reads `Sfx.is_muted()` and sets the new button with `set_pressed_no_signal()`, so a reload doesn't play a click or flip the state.
- It survives quitting through `SaveGame`: Main's handler calls `SaveGame.save_muted()` next to `Sfx.set_muted()`, and `SaveGame._ready()` applies the saved state at launch, before the first sound can play (see [saving.md](saving.md)).
- The button is `MuteButton` in the side panel (see [run.md](run.md#side-panel-ui-scriptsmaingd)). Pressed means muted. Its handler plays the click before muting, so turning sound back on is confirmed by a tap. When muting, the tap is cut off at once, and the button text confirms it.

**Later:** separate music and SFX control means adding `SFX` and `Music` buses that feed into Master, setting each player's **Bus**, and pointing the toggle or sliders at those buses instead of Master. A pause/options panel would then take the mute over from the side panel. Only the button and its handler move, because the logic is in `Sfx` (see the parked settings menu in [roadmap.md](roadmap.md#parked)).

## Web
Browsers only allow audio after a user gesture. The first sound in SKAVO is always the response to a click (a dig or a button), so nothing is blocked. Check this in the web build (feature 19).

## Pitfall: register an autoload before code uses it
A script that references `Sfx` before the autoload is registered fails to compile in the editor. If a scene that connects to that script's signals is saved meanwhile, Godot drops those `[connection]` lines, because the signals don't exist as far as it knows. This happened in feature 13: `main.tscn` lost all four DigSite → Main connections, so the counter, hint, popup and summary all stopped while digging itself still worked. Register the autoload first, and check `git diff` on scenes for lost `[connection]` lines before committing.
