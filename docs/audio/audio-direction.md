# Demo audio direction and licensing

**Target:** Steam (PC), ~2027-01-09 · **Owner:** Eli (audio) · **Engine:** Godot 4 (`4.7.2-stable`, [repo pin](../../.godot-version)). No audio purchases are approved; route any future request to Malcolm through Nora (Ops).

## Sound and music

- **Tactile lo-fi, readable mix.** Short, rounded synths and slightly gritty percussion mirror the pixel art; physical Foley gives the 3D space weight. Keep critical transients clean under the texture.
- **Play the danger straight and the deals dry.** Dungeons feel damp and threatening. In negotiations, leave pauses for the spinner and underplay the punchline. Use original motifs specific to each character rather than national anthems, borrowed recordings, or caricatures.
- **Save space for the deal.** The Breakwater Ward Market and menu share a relaxed 90 BPM electric-key and muted-bass loop. At the Glassworks Kiln Office, Leona gets a 20–30s loop with an original two-bar motif. Her required negotiation variant keeps that motif over just bass and brushed percussion; leave room for the wheel and result cues.
- **Follow the dungeon, not the contract.** From Canal Gate into the fixed three-room dungeon, exploration uses a sparse 80 BPM pulse and drone. Fade in aligned drum and bass layers when combat becomes active; pull them back after it settles, including on retreat to the exit junction. Mob cues follow the actual spawned enemies: the independent random draws are never biased by contract targets or player intent.

Leona is the **only demo boss**. Use character names and origins from the [narrative profiles](../narrative/narrative-premise-and-bosses.md) and demo locations from the [Breakwater Ward layout](../level-design/hub-city-layout.md); palettes are starting points, not national stereotypes.

| Boss and country of origin | Scope | Original motif and palette | Tempo |
| --- | --- | --- | ---: |
| Leona Valli · Italy | Demo | A descending three-note question and clipped answer, as precise as her terms; muted nylon-string plucks, brushed snare, analog bass | 92 BPM |
| Jun Takeda · Japan | Post-demo | Two spaced notes interrupted by an early reply; damped plucked synth, rim clicks, soft sub | 112 BPM |
| Nadia El Mansouri · Morocco | Post-demo | Two short phrases that resolve only together; dry plucks, hand percussion, low electric keys | 88 BPM |
| Rui Nascimento · Brazil | Post-demo | A syncopated 3+3+2 phrase with a rising tag; nylon-string harmonics, shaker, soft low drum | 104 BPM |
| Tess Mercer · Canada | Post-demo | A four-note figure that stops short of home; clean electric guitar, dry kick, warm synth bass | 80 BPM |

## Demo cue list

Counts are target audio exports (including variations), not event counts. No driving or vehicle audio ships in the demo.

| Area | Must | Should | Later |
| --- | --- | --- | --- |
| Music | **6 files:** Leona’s room loop and negotiation variant, shared hub/menu loop, and three aligned dungeon stems (explore bed, combat drums, combat bass). | — | Four other boss themes and negotiation variants; dedicated territory tracks. |
| Dungeon | **7:** one seamless air/drone bed, three sparse positional sweeteners (drip, stone creak, distant scuttle), three footstep variants for the primary surface. | **2:** zone transition and secondary room bed. Avoid monster-like ambient cues that could be mistaken for a real threat. | More biomes and surfaces. |
| Combat and rewards | **17:** three swings, three hit impacts, one telegraph and one death each for Skitter and Brute, two player hurt variants plus one death, one item cue, one banked-gold cue, one rank-up and one extraction cue. No gold drop sound in the dungeon. Keep enemy tells above music and cap overlapping repeats. | **4:** extra mob and impact variants after testing. | Extra weapon and enemy families. |
| Spinner | **5:** release, two tick variants and distinct **Sign** (amber square) / **No Deal** landings. Drive ticks from visible wheel motion (faster spin = faster ticks); cap dense repeats. Play the result cue when the committed outcome is revealed, even with reduced motion; skip travel ticks when animation is skipped. No audio timing test or odds input. | **1:** a short Leona motif tag after the result. | Other bosses’ stings and transitions. |
| Car | — | — | First car: **8** exports (idle/low/high engine loops, start, stop, horn, skid, door). Crossfade RPM layers with modest pitch shifts; scale skid by slip when available. Add exterior passes, more engine types, and radio later. |
| UI/HUD | **6:** focus, confirm, back, contract accepted, contract complete and low-health warning. Use the warning at threshold crossing with a cooldown, not on every hit; reuse pickups for the item HUD. | **2:** purchase and inventory error. | Voice and deeper shop polish. |

**Godot implementation:** Route players to Music, Ambience, SFX, and UI `AudioServer` buses. Use `AudioStreamPlayer` for music, beds and UI; use `AudioStreamPlayer3D` for positional Foley, drips and mob cues. For adaptive dungeon music, start equal-length, loop-aligned stems together with [`AudioStreamSynchronized`](https://docs.godotengine.org/en/4.7/classes/class_audiostreamsynchronized.html) and fade the combat stem levels from gameplay combat state. Export 48 kHz WAV masters (mono for positional cues; stereo for music and beds). Agree event hooks with gameplay for attacks, hits, deaths, extraction and banked rewards, HUD warnings, and spinner motion and outcome reveal. Visual cues must still communicate the result with audio off.

## Sourcing and approval

Compose and record in-house first; use the free sources below if needed. Log each shipped asset's source URL, creator, license/version, retrieval date, edits and required credits. Verify Freesound provenance even for CC0; skip untraceable uploads, noncommercial assets and uncleared music. Keep restricted source audio out of public Git, share only as terms allow, and confirm project rights for contributed recordings.

**Demo audio spend: $0** (in-house time not priced). The approved $100 Steam Direct fee is separate from audio. Deferred vehicle SFX are **not approved**; do not purchase for the demo.

| Item | USD (before tax) | Role and commercial-use terms |
| --- | ---: | --- |
| In-house audio + [Surge XT](https://surge-synth-team.org/surge-xt/faq/) | $0 | **Baseline:** original music and synthesized SFX. GPLv3 applies to the tool, not rendered output; commercial output allowed. |
| [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) / [Freesound CC0 only](https://freesound.org/help/faq/) | $0 | **Optional free sources:** UI, Foley and ambience. CC0 permits commercial use without attribution; verify the uploaded file and retained license. |
| [Sonniss GameAudioGDC](https://sonniss.com/gameaudiogdc/) ([EULA](https://sonniss.com/gdc-bundle-license/)) | $0 | **Optional free source:** ambience, Foley and combat. Royalty-free commercial use in finished games, no attribution; no standalone redistribution or AI/ML training. Not CC0. |
| Godot 4 native audio | $0 incremental | **Baseline:** use built-in buses, streams and players. No extra audio license. |
| [Vehicle SFX](https://heyheythere.itch.io/vehicle-sfx) ([checkout](https://heyheythere.itch.io/vehicle-sfx/purchase)) | $7.99 list | **Post-demo only; not approved.** Engine loops, starts/stops, skids, horns and handling. Commercial games allowed without attribution; no resale or redistribution of the sounds. Recheck the Dec 9 list price and terms before any request. |

## Demo audio milestones

Dates follow [Grace's demo plan](../demo-plan.md). Cut should-have cues before the freeze to protect the playable loop.

| Milestone | Audio delivery and dependencies |
| --- | --- |
| Dec 15 · playable dungeon stub | Align cue hooks with gameplay, level design and UI; prototype the dungeon bed, Leona’s motif and spinner rhythm. |
| Dec 22 · graybox loop | Wire combat, extraction and spinner cues into the dungeon-to-shop path; preview Leona’s room and negotiation variants with Ava and Dante. |
| **Dec 24 · feature/content freeze** | Lock must-ship cues and both Leona tracks; after freeze, fixes and essential integration only. Smoke-test the integrated audio in the Dec 29 beta. |
| **Jan 5 · release candidate** | Check loop seams, combat readability, both spinner results (including reduced motion), and mix headroom on headphones and PC speakers. Audit licenses and credits for Grace’s go/no-go. |
| **Jan 8 · handoff** | Hand off RC-verified audio and the license/credits record with the approved build; buffer is for release blockers and retesting only. |
