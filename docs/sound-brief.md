# SKAVO sound brief

For the sound agent. This brief covers what the game needs from the sound effects. How the game plays them (volume balance, pitch variation, muting) stays in the game repo, in [audio.md](audio.md).

## The game
SKAVO is a small 2D top-down archaeology game set on a **Roman-era Mediterranean hillside**, around the 1st century BC to the 3rd century AD. The player clicks tiles on an 8x8 grid of dirt to dig them, with 12 digs per run, looking for buried artifacts. A run takes about a minute and usually turns up 3–4 finds. Each find opens a window with the artifact and a short real-history blurb, written in the voice of a humorous archaeologist talking to a class.

The mood is a calm, sunny day on a dig, closer to a museum visit than an arcade. The visuals are pixel art and the text uses a book typeface (Alegreya). The game will run in web browsers as well as on desktop.

## Style
- **Warm, soft retro.** Synthesized sounds are fine, but keep them mellow: shaped noise for earth and impacts, additive tones (a sine plus falling harmonics) for anything musical. Avoid harsh square-wave beeps, saw waves and buzzy 8-bit leads.
- **Small and close.** Like sounds heard at arm's length outdoors: no big reverb, no cinematic boom.
- **Roman where it can be.** The musical sounds are a cornu, the Roman army's bronze horn, so even the UI rewards sound like the era.
- **One set.** `find.wav` and `run_end.wav` are the same horn in C, playing only its natural harmonics, so they sound like one instrument.
- **Built in phases and layers.** Each sound is described as phases and layers with their levels, and tuned by ear in numbered versions. Use no master drive or saturation on any sound: on the dig it made the sound crunchy and old.

## Fixed constraints (all files)
- **Format:** WAV, 16-bit PCM, **mono**, 44.1 kHz.
- **Start:** the sound begins within about 5 ms of the file start. It may swell in from there, but there's no silence before it, because leading silence makes the sound feel late after the click.
- **End:** fade the tail out to exact silence, so the file doesn't end with a click. No DC offset.
- **Length:** stay within the length given for each sound, tail included.
- **Level:** peak-normalize every file to about **−1 dBFS**. The game balances the sounds against each other with per-sound volume, so loudness differences don't need to be baked in.
- **No pitch variation in the files.** The game randomly varies the pitch of `dig_soil.wav` and `click.wav` by about ±10% each time it plays them, so deliver one clean, neutral take of each.
- **Not looping.** Every sound plays once.

## Sounds
All four are settled: tuned by ear and delivered. Each section records the final design, so a new sound in the same family (another soil type, another horn call) can start from it.

| File | Plays when | Length |
|---|---|---|
| `dig_soil.wav` | Every successful dig (up to 12 per run) | 0.44 s |
| `find.wav` | The artifact is revealed, after the dig | 0.75 s |
| `run_end.wav` | The run-end summary window opens | 1.29 s |
| `click.wav` | A button is pressed (Close, Dig again, mute toggle) | 0.03 s |

### `dig_soil.wav`
**Dig family, soil, v7.** The file name leaves room for other soil types once the dig has terrain layers.
- **Two phases, no hit.** A blade pushing into soil, then dirt lifted and crumbling off it.
- **In:** dense crackle that swells in (a slow attack reads as a push, not a hit), a faint metal ring (resonant noise), and a soft brown-noise soil mass that swells in over about 110 ms. The scratch bandpass starts high and moves down, so the sound goes from light to deep.
- **Out:** sparser crackle thinning out.
- **Balance:** the soil mass sits at −11 dB, so the sound stays light. No master drive: it made the sound crunchy and old.

It's the most frequent sound in the game and gets pitch-varied, so it must stay neutral and never tiring.

### `find.wav`
**Find family, cornu call, v1.** "Something's here!": the payoff of the dig. A planned animation clears the soil off the find, and this plays as the artifact appears. Until the animation exists, it plays together with the dig. A run has 3–4 of these, so it's a signal, not a fanfare.
- **Notes:** a valveless horn in C, so only natural harmonics: C5 → G5 → C6 (harmonics 4, 6, 8; 523, 784, 1047 Hz), short-short-long like a signal call, landing on C.
- **Brass tone, additive** (no saw, no drive): a sine plus harmonics 2–6 falling −3/−6/−10/−14/−18 dB. A lowpass opens as each note sounds (brighter = more blare), capped at 4 kHz to stay warm.
- **Lip scoop:** each note starts about 1 semitone flat and slides up in 25–30 ms, the way a valveless horn speaks. A 12–20 ms attack, no hit.
- **Last note:** a held C6 with a second horn a fourth below (G5, −6 dB), both with slight vibrato at different rates, so it sounds like two players.
- **Balance:** nothing below 523 Hz, so it stays clear of the dig's soil mass when the two overlap.

### `run_end.wav`
**Close family, cornu call, v1.** The day's dig is over: the find horn played as a calm closing call. It also plays when the player found nothing, so it must never sound like failure. Gentle and conclusive, not sad, not triumphant.
- **Notes:** natural harmonics of the same horn in C: G5 → E5 → C5 (harmonics 6, 5, 4; 784, 659, 523 Hz), 220 ms apart and legato (each note overlaps the next a little), stepping down to the home C without a gap.
- **Tone:** the same additive brass as `find.wav`, played softer: harmonics a little lower, the lowpass capped at 3–3.2 kHz instead of 4, and 20–25 ms attacks.
- **Lip scoop:** smaller than the find's, about a semitone on the first two notes and half a semitone on the last, so the ending never sounds like it leaps up.
- **Settle:** C5 held and fading over 0.6 s with a slow, light vibrato, and a second horn on C4 (harmonic 2) swelling in under it for weight and closure. No noise puff: the low horn does that job. No drive.

### `click.wav`
**Tap family, v2.** A tiny soft tap that confirms a button press and gets out of the way.
- **One phase, a real hit:** unlike the dig, a button should answer at once.
- **Tap:** white noise through a bandpass at 1250 Hz (Q 4: woody, not glassy; 1600 Hz read brighter than the dig). A 1.5 ms attack and a 1 ms hold (the 2–3 ms burst), then a curve-4 decay over 35 ms. Tap gain +15 dB, because the narrow band leaves little of the noise.
- **Body:** a faint 350 Hz sine, about 10 dB under the tap as measured, gone in 20 ms, so the tap isn't thin.
- **Balance:** master lowpass at 5 kHz, so nothing above 6 kHz. No drive.

## Delivery
One WAV per sound, named exactly as in the table above. They go into `audio/sfx/` in the game repo. Keep any source or generator files in the sound agent's own repo.
