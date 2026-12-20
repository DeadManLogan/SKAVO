# SKAVO sound brief

For the sound agent. This brief covers what the game needs from the sound effects. How the game plays them (volume balance, pitch variation, muting) stays in the game repo, in [audio.md](audio.md).

## The game
SKAVO is a small 2D top-down archaeology game set on a **Roman-era Mediterranean hillside**, around the 1st century BC to the 3rd century AD. The player clicks tiles on an 8x8 grid of dirt to dig them, with 12 digs per run, looking for buried artifacts. A run takes about a minute and usually turns up 3–4 finds. Each find opens a window with the artifact and a short real-history blurb, written in the voice of a humorous archaeologist talking to a class.

The mood is a calm, sunny day on a dig, closer to a museum visit than an arcade. The visuals are pixel art and the text uses a book typeface (Alegreya). The game will run in web browsers as well as on desktop.

## Style
- **Warm, soft retro.** Synthesized sounds are fine, but keep them mellow: shaped noise for earth and impacts, sine or triangle tones for anything musical. Avoid harsh square-wave beeps and buzzy 8-bit leads.
- **Small and close.** Like sounds heard at arm's length outdoors: no big reverb, no cinematic boom.
- **One set.** `find.wav` and `run_end.wav` use the same soft mallet tone and key (C major pentatonic), so they sound like they belong together.
- **Built like the dig.** Each sound is described as phases and layers with their levels, the way `dig.wav` v7 was tuned. Use no master drive or saturation on any sound: on the dig it made the sound crunchy and old.

## Fixed constraints (all files)
- **Format:** WAV, 16-bit PCM, **mono**, 44.1 kHz.
- **Start:** the sound begins within about 5 ms of the file start. It may swell in from there, but there's no silence before it, because leading silence makes the sound feel late after the click.
- **End:** fade the tail out to exact silence, so the file doesn't end with a click. No DC offset.
- **Length:** stay within the length given for each sound, tail included.
- **Level:** peak-normalize every file to about **−1 dBFS**. The game balances the sounds against each other with per-sound volume, so loudness differences don't need to be baked in.
- **No pitch variation in the files.** The game randomly varies the pitch of `dig.wav` and `click.wav` by about ±10% each time it plays them, so deliver one clean, neutral take of each.
- **Not looping.** Every sound plays once.

## Sounds
| File | Plays when | Length |
|---|---|---|
| `dig.wav` | Every successful dig (up to 12 per run) | the v7 take's length (TBD) |
| `find.wav` | The artifact is revealed, after the dig | 0.5–0.8 s |
| `run_end.wav` | The run-end summary window opens | 1.0–1.5 s |
| `click.wav` | A button is pressed (Close, Dig again, mute toggle) | under 0.08 s |

### `dig.wav`
**Settled: the "Dig family, soil" v7 take.** It was tuned by ear, so keep it as is. Its design is recorded here as the reference for the other sounds:
- **Two phases, no hit.** A blade pushing into soil, then dirt lifted and crumbling off it.
- **In:** dense crackle that swells in (a slow attack reads as a push, not a hit), a faint metal ring (resonant noise), and a soft brown-noise soil mass that swells in over about 110 ms. The scratch bandpass starts high and moves down, so the sound goes from light to deep.
- **Out:** sparser crackle thinning out.
- **Balance:** the soil mass sits at −11 dB, so the sound stays light. No master drive: it made the sound crunchy and old.

It's the most frequent sound in the game and gets pitch-varied, so it must stay neutral and never tiring.

### `find.wav`
**Find family, reveal. Starting design, to be tuned by ear like dig v1–v7.**
- **Intent:** "something's here!" The payoff of the dig: a planned animation clears the soil off the find, and this plays as the artifact appears. It must work on its own, not as a layer on top of the dig. A run has 3–4 of these, so it's a pleasant moment, not a jackpot fanfare.
- **Two phases, no hit.**
  - **Brush (0–80 ms):** a faint, soft sweep of high-passed noise (roughly above 2 kHz) that swells in and fades, like dust brushed off the find. It links the find to the soil family. It sits about −12 dB under the chime.
  - **Chime:** three rising notes, C5–E5–G5, about 70 ms apart, each left ringing so they overlap. Each note is a soft mallet tone: a sine fundamental with a faint 2nd and 4th harmonic, an attack of 5–10 ms (a touch, not a click), and an exponential decay of 300–400 ms. The top note rings longest.
- **Timbre:** warm and woody, like a mallet on a tuned clay pot or a soft marimba, not a metal bell. It must stay clearly apart from the faint metal ring in `dig.wav`.
- **Balance:** all the energy is above about 400 Hz, because it can still overlap the tail of `dig.wav` (and until the animation exists it plays together with it). The lowest note, C5 at 523 Hz, keeps the chime there. No master drive, no reverb beyond a very short, small-room early reflection.

### `run_end.wav`
**Close family. Starting design, to be tuned by ear.**
- **Intent:** the day's dig is over, like closing a field notebook. Gentle and conclusive, never a failure sound: it also plays when the player found nothing and the summary reads "Nothing found this time." Not sad, not triumphant.
- **Two phases.**
  - **Phrase:** three notes stepping down to the home note, E5–D5–C5, about 200 ms apart, slower than the find chime so it feels calm. The same mallet tone as `find.wav`, the same key, so the two sound like one set.
  - **Settle:** the last C5 rings longest (about 0.8 s), with a soft C4 an octave below at about −10 dB, which adds weight and closure. Under its start, a faint low puff of brown noise (60–100 ms, about −18 dB) like a notebook closing. Optional: drop it if it reads as a thud.
- **Avoid:** minor intervals (they sound sad) and upward leaps at the end (they sound triumphant). No master drive.

### `click.wav`
**Tap family. Starting design, to be tuned by ear.**
- **Intent:** a tiny soft tap, like a fingertip on wood or fired clay. It confirms a button press and gets out of the way.
- **One phase, and a real hit:** unlike the dig, a button should answer at once. An attack of 1–2 ms.
  - **Tap:** a 2–3 ms noise burst through a resonant bandpass at about 1.2–2 kHz (moderate Q, woody rather than glassy), decaying in 30–50 ms.
  - **Body:** a faint sine at about 300–400 Hz for 20 ms, so the tap isn't thin.
- **Balance:** quieter in character than `dig.wav`, so it doesn't compete with it. Nothing above about 6 kHz (no hiss or tick), no metal ring, no digital beep. No master drive. It gets the same ±10% pitch variation as `dig.wav`.

## Delivery
One WAV per sound, named exactly as in the table above. They go into `audio/sfx/` in the game repo. Keep any source or generator files in the sound agent's own repo.
