# Demo audio direction and licensing

**Target:** Steam (PC), ~2027-01-09 · **Owner:** Eli (audio) · **Budget:** $1,000 across the whole demo. No purchase or paid commitment without Malcolm's approval through Nora (Ops).

## Sound and music

- **Tactile lo-fi, readable mix.** Short, rounded synths and slightly gritty percussion mirror the pixel art; physical Foley gives the 3D space weight. Keep critical transients clean under the texture.
- **Play the danger straight and the deals dry.** Dungeons feel damp and threatening. In negotiations, leave pauses for the spinner and underplay the punchline. Use original motifs specific to each character rather than national anthems, borrowed recordings, or caricatures.
- **Share material, not identities.** Give each of the five bosses an original two-bar motif and one 20–30s room loop. Negotiation starts with a quieter, filtered mix of that boss's loop; the fuller variant keeps the melody over just bass and percussion. A motif tag plays after the universal result cue when time allows. The hub/menu shares a relaxed 90 BPM electric-key and muted-bass loop. Dungeon exploration uses a sparse 80 BPM pulse and drone; combat fades in aligned percussion and bass stems on a beat/bar boundary and backs off after combat settles.

**Proposed countries only:** Ava (Creative) and Dante (Narrative) to confirm countries, characters, and cultural references in week 1. Swap the palette without rebuilding the spinner or music events.

| Boss country (placeholder) | Original motif and palette | Tempo |
| --- | --- | ---: |
| Italy | Descending three-note question with a clipped answer; muted nylon-string plucks, brushed snare, analog bass | 92 BPM |
| Japan | Two spaced notes and an offbeat reply; damped zither-like synth, rim clicks, soft sub | 84 BPM |
| Brazil | Syncopated 3+3+2 phrase with a rising tag; nylon-string harmonics, shaker, soft low drum | 104 BPM |
| Nigeria | Interlocking bass and guitar figures, with a four-note call; clean electric guitar, dry hand percussion, warm synth bass | 108 BPM |
| Mexico | A rising fourth answered by two short low notes; muted brass-like synth, muted guitar, dry toms | 96 BPM |

## Demo cue list

Counts are target audio exports (including variations), not event counts. Car cues are must-have if a drivable car is in the demo; support one car before expanding.

| Area | Must | Should | Later |
| --- | --- | --- | --- |
| Music | **9 files:** five boss loops, shared hub/menu, and three aligned dungeon stems (explore bed, combat drums, combat bass). Reuse each boss loop with filtering and a level drop during negotiation. | **5** stripped-down boss negotiation loops if runtime treatment is not distinct enough. | Dedicated tracks per territory; licensed songs not planned. |
| Dungeon | **7:** one seamless air/drone bed, three sparse positional sweeteners (drip, stone creak, distant scuttle), three footstep variants for the primary surface. | **2:** zone transition and secondary room bed. Avoid monster-like ambient cues that could be mistaken for a real threat. | More biomes and surfaces. |
| Combat and loot | **17:** three attack swings, three hit impacts, two mob vocal/telegraphs and two mob deaths (one pair per initial archetype), two player hurt variants plus one death, two pickups (gold/item), one rank-up and one extraction cue. Route danger cues above music and cap overlapping repeats. | **4:** extra mob and impact variants after testing. | Extra weapon and enemy families. |
| Spinner | **5:** release, two tick variants, clear success and fail landings. Trigger ticks from visible segment crossings (faster spin = faster ticks); cap or coalesce dense repeats. Play the landing cue from the actual outcome, not from the animation or odds. | **5:** one brief boss motif tag per boss after the result. | Extra stings and transitions. |
| Car | **8:** idle/low/high engine loops, start, stop, horn, skid and one door cue. Crossfade RPM layers with modest pitch shifts, rather than stretching one loop through the entire range; scale skid from traction/slip if exposed. | **2:** tire roll and exterior pass-by. | Unique engine families, surface-specific tires and radio. |
| UI/HUD | **6:** focus, confirm, back, contract accepted, contract complete and low-health warning. Use the warning at threshold crossing with a cooldown, not on every hit; reuse pickups for the item HUD. | **2:** purchase and inventory error. | Voice and deeper shop polish. |

**Implementation:** Start engine-native with Music, Ambience, SFX, and UI buses; use the same event map if FMOD or Wwise is selected. Export 48 kHz WAV masters (mono for positional cues; stereo where useful for music and beds). Ask engineering for combat state, attack/hit/death/loot and extraction events, spinner crossing and outcome callbacks, and vehicle RPM/traction plus interaction events. Check loop seams and headroom on headphones and PC speakers; confirm music never masks enemy telegraphs and that success/fail remain distinct at low volume. Visual feedback must still communicate the result with audio off.

## Sourcing and approval

Compose and record in-house first. Use original synth/recorded layers, [Surge XT](https://surge-synth-team.org/surge-xt/faq/) for synthesis, [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) for UI placeholders, and vetted [Sonniss GDC](https://sonniss.com/gameaudiogdc/) / [Freesound](https://freesound.org/help/faq/) clips for ambience, Foley and engine layers. Log each shipped asset's source URL, creator, license/version, retrieval date, edits and required credits. Verify Freesound provenance even for CC0; skip untraceable uploads, noncommercial assets and uncleared music. Keep restricted source audio out of public Git and accessible only as the terms allow; ship only permitted in-game renders/assets. Confirm project rights for any contributed music or recordings.

**Recommendation: approve no spend now ($0 cash total; in-house time not priced).** If the free car pass fails the week-2 loop/provenance check and the car is still in scope, have Nora request **$7.99 + applicable tax** for Vehicle SFX, subject to checkout price and terms. The $25 alternative is a separate approval instead of (not on top of) the first pack. No third-party tool or library is required.

| Item | USD (before tax) | Role and commercial-use terms |
| --- | ---: | --- |
| In-house audio + [Surge XT](https://surge-synth-team.org/surge-xt/faq/) | $0 | **Baseline:** original music and synthesized SFX. GPLv3 applies to the tool, not rendered output; commercial output allowed. |
| [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) / [Freesound CC0 only](https://freesound.org/help/faq/) | $0 | **Optional free sources:** UI, Foley and ambience. CC0 permits commercial use without attribution; verify the uploaded file and retained license. |
| [Sonniss GameAudioGDC](https://sonniss.com/gameaudiogdc/) ([EULA](https://sonniss.com/gdc-bundle-license/)) | $0 | **Optional free source:** ambience, Foley, combat and vehicle layers. Royalty-free commercial use in finished games, no attribution; no standalone redistribution or AI/ML training. Not CC0. |
| Engine-native audio | $0 incremental assumed | **Baseline:** buses, loops, fades and one-shots. Engine and its licensing not yet chosen; verify separately. |
| [Vehicle SFX](https://heyheythere.itch.io/vehicle-sfx) ([checkout](https://heyheythere.itch.io/vehicle-sfx/purchase)) | $7.99 list | **Preferred contingency:** engine loops, starts/stops, skids, horns and handling. Commercial games allowed, no attribution; no resale or redistribution of the sounds themselves. Use the audio files, not the engine-specific add-ons. |
| [Car Engines Sound Pack Vol. 1](https://magicsoundeffects.itch.io/car-engines) ([checkout](https://magicsoundeffects.itch.io/car-engines/purchase)) | $25.00 | **Alternate contingency:** five RPM loop bands plus accelerations/decelerations across 14 vehicles; source door and horn separately from free assets. Royalty-free commercial use and edits in finished projects; no standalone redistribution, including edited files. Verify full license at purchase. |
| [FMOD Indie](https://www.fmod.com/licensing) | $0 if eligible; otherwise $2,000/title in Indie budget band | **Optional middleware:** free with annual developer revenue below $200k and development budget below $600k; commercial project registration and FMOD logo required. Studio revenue not verified; do not budget for paid FMOD. |
| [Wwise Indie](https://www.audiokinetic.com/en/wwise/pricing/) ([commercial terms](https://www.audiokinetic.com/en/wwise/pricing/for-games/), [credits](https://www.audiokinetic.com/en/credits/)) | $0 if eligible | **Optional middleware:** royalty-free commercial Indie plan for a production budget under $250k, unlimited media assets; register the project, confirm regional/platform eligibility and apply credits. Paid-tier quote not verified and not proposed. |

Paid library list prices were checked on the sellers' pages on 2026-12-09; recheck at checkout. Do not count promotional discounts or assume middleware eligibility. If approved separately, the alternate-only total is **$25.00 + applicable tax**.

## Four weeks to playable

| Week | Audio delivery and dependencies |
| --- | --- |
| 1 — Align | Ava/Dante confirm five boss briefs; gameplay confirms weapon, mobs, dungeon layout and whether the car ships. Engineering chooses the audio path and agrees event hooks. Prototype one boss loop, dungeon bed and spinner rhythm. |
| 2 — Prove the loop | Wire one dungeon/combat path and one negotiation; mock the other motifs and audition free engine loops on the first drivable car. If RPM coverage, loop seams or rights fail, send Nora the contingency request for Malcolm. |
| 3 — Fill out | Deliver all five boss themes and must-have SFX; wire remaining events and HUD. Reuse existing stems/variations if event wiring or playtest time slips; cut should-have cues first. |
| 4 — Mix and lock | QA on the PC demo build: combat clarity, spinner timing/results, RPM crossfades and repeat fatigue. Fix showstoppers, freeze assets and audit shipped files, licenses and credits before delivery. |
