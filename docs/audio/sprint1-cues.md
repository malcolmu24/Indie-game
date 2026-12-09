# Sprint 1 demo cues

The masters in `assets/audio/sfx/sprint1/` are original one-shots. Run
`python3 tools/generate_sprint1_audio.py` to render them, or pass `--check`
to verify the checked-in WAVs against the generator. No downloads, paid tools,
credits or third-party asset licenses are required: the Sprint 1 repo
contribution synthesizes every layer directly, with no retrieved sources or edits
to outside material.

All masters are mono 48 kHz, 16-bit PCM WAV. The levels below are digital peak
targets, not loudness measurements. The engine-native Music, Ambience, SFX and
UI buses send to Master; Music starts at −8 dB for room under combat cues.

| Cue(s) | Bus | Peak | Trigger |
| --- | --- | ---: | --- |
| `combat_hit_01`–`03` | SFX | −10 dBFS | `HealthComponent.damage()` on accepted positive damage only; variants rotate, one audible impact at a time. |
| `tonic_use` | SFX | −13 dBFS | **Hook only:** call `AudioManager.play_tonic_use()` after the future tonic handler commits consumption. No inventory/use code exists yet. |
| `dungeon_extraction` | SFX | −11 dBFS | `EventBus.dungeon_exited(true)`; keeps playing across the return to the hub. Death does not play it. |
| `spinner_release` | UI | −16 dBFS | Once an accepted spin starts. |
| `spinner_tick_01`–`02` | UI | −19 dBFS | As the visible Sign/No Deal boundaries pass the pointer. Variants alternate; multiple crossings in one update coalesce, and busy tick playback drops repeats. |
| `spinner_success`, `spinner_fail` | UI | −13 dBFS | The same resolved result as the outcome label and `persuasion_finished` signal. The landing stops the tick. |

For a listening check, hit a mob in the dungeon (a missed swing should stay
silent), extract to the hub, then spin. Try both outcomes across separate hub
visits. Check that impact and landing stay clear at low volume and that the
spinner's text still communicates the outcome with audio muted. The tonic hook
can be checked by calling it directly until tonic gameplay lands.
