# Slayer demo: gameplay prototype plan

- **Owner:** Priya Nair, Gameplay Programmer
- **Target:** Playable Steam PC demo by ~2027-01-09
- **Status:** Plan from Malcolm’s 2026-12-09 approved brief. No gameplay code until Marcus Reyes picks the engine.

## What the demo should prove

Can a player learn to fight, decide to leave a dungeon alive, and see that survival change what a mafia boss will offer? Driving should then make the gold reward feel tangible, without becoming a separate game.

**Playable route:** Hub → non-contract dungeon run → extract alive and earn Slayer Rank → accept a newly unlocked contract → revisit the dungeon and extract after meeting its kill objective → earn gold and reputation with that mafia → negotiate a small trade contract using the spinner → spend the gold on a drivable car and take it around a short loop.

- One compact dungeon reused across both runs, one enemy archetype, one hub, one playable boss/faction and one car. Malcolm’s five rival bosses remain the game vision; the demo proves the loop with one, not five.
- One item slot, one contract objective and one trade offer. The contract payout funds the demo car even if negotiation fails. Recovering from failure must not require grinding.
- The demo ends at a return to the hub after the drive, not at a territory simulation. Defer boss-specific difficulty, territory and product-rights transfers, clothes shopping, multiple cars, and post-demo buyouts and slayer offers.
- Use session state only. Keep Slayer Rank, reputation by faction, gold, contract completion and car ownership while returning to the hub; no save slots or persistence across application restarts.
- This is a planning baseline. Numbers below are starting values for playtests, not balance commitments.

## 1. Third-person slayer combat — P0, build first

**Question:** Can a first-time player read one monster’s windup, evade it and counter using either PC input device?

### Mechanics and knobs

- Camera-relative movement, over-the-shoulder orbit, one short-range attack, one directional dodge and one healing item. No lock-on dependency for the demo.
- Enemy behavior: notice → approach → telegraph → attack → recover. Use a single melee attack and a clear reaction when the enemy takes damage. Each attack can damage a target at most once.
- A hit requires range and facing during an active attack window, not just a convincing animation. Align contact, damage and feedback; use short recovery windows to make dodge timing meaningful.
- Seed tuning: 100 player HP; 25 damage from an enemy hit; 3 clean player hits to kill; 0.7 s enemy windup, 0.6 s enemy recovery; one item restores 40 HP up to max. Tune camera distance/sensitivity, hit reach and attack arcs, windup/recovery, dodge travel and any dodge protection together.
- Prioritize readable silhouettes, an unobstructed camera and consistent input response before animation polish.

### Controls

| Action | Keyboard/mouse | Gamepad |
| --- | --- | --- |
| Move / look | WASD / mouse | Left / right stick |
| Attack | Left mouse | RT |
| Dodge | Space | B |
| Use item | Q | Y |
| Interact | E | A |
| Pause | Esc | Menu |

### Minimum content and handoffs

- **Lena:** A flat arena, a doorway and a tight corner for camera and boundary tests, inside the dungeon blockout where possible.
- **Sofia / Kai:** One rough slayer and one monster silhouette, proxy sword and clearly timed attack, dodge, windup and hit poses. Use static meshes plus keyed poses if rigs are late; tune with intended 3D pixel-art framing.
- **Eli:** Distinct placeholder windup, impact and player-damage cues; all actionable information must also be visible.
- **Marcus / Jonah:** Controller, collision and input choices after the engine pick; expose tunables without requiring a programmer to rebalance them.
- **Grace:** Exercise the full control set, corners, missed attacks, repeated inputs and zero-health behavior.

### Acceptance and limits

- Across five first-time playtesters (both input devices represented), at least four dodge the telegraphed attack and kill the mob unaided within three encounters. Record misses, damage taken and camera occlusions.
- A whiff deals no damage; one swing never double-hits one target. Using the item at zero count does nothing; a lethal hit leaves combat and enters the run-failure flow once.
- Out: combo trees, stamina, ranged combat, multiple weapons, loot drops, bosses as combat encounters, and fancy finishers.

## 2. Dungeon run / extract — P0, demo spine

**Question:** Do random mob placements vary the route without creating unfair starts, and do players understand that kills are only banked by surviving extraction?

### Mechanics and knobs

- Enter a small authored layout with visible landmarks and one marked exit. Choose spawns randomly from authored, reachable slots. Ignore contract state and what the player is looking for: use the same enemy pool, slots and random rolls, with no target weighting or rerolls.
- Generate a new seed per run; retain the seed and selected slots for replay. Exclude slots too close to entry or the exit interaction zone. Start with two to three mobs per run regardless of contract state and a cap of two active mobs per encounter; vary the selected slots between seeds, not the level geometry.
- Count kills in pending run state. Interact at the exit while alive to end the run and bank Slayer Rank from kills. With an active contract and its kill target met, bank its gold and faction reputation in the same extraction. Allow early extraction without a contract payout; the player can retry the contract. Death returns to the hub without pending rewards and preserves everything already banked.
- Start at Rank 0. For the demo, one extracted kill raises Rank enough to unlock the first contract; that contract requires two kills plus extraction. Any mob counts because there is only one enemy archetype. Set the kill target at or below the dungeon’s minimum spawn count, never the other way around. Cap its payout to one successful completion. The payout covers exactly one demo-car purchase at initial tuning.
- Show eligible contracts in the hub, kill progress during a run, and an end-of-run recap that distinguishes banked Rank, gold and reputation from lost run progress.

### Controls

- Reuse combat movement, look and item controls. **E / A** enters the dungeon, takes a hub contract or uses the marked exit. Keyboard arrows or D-pad navigate hub and recap UI; Enter / A confirms, Esc / B backs out.
- Keep a contextual extract prompt separate from item use; display whether the contract objective is incomplete before the player extracts. On death, replace the extract interaction with a clear return-to-hub action.

### Minimum content and handoffs

- **Lena:** One hub room, a two-to-three-room dungeon, authored spawn slots and a distinct exit; ensure every selected slot can reach the player without blocking the exit.
- **Jonah / Marcus:** Define seed replay, authored-slot workflow and stable handoffs for run results. Priya owns progression rules; Jonah can expose seed, spawn choices, banked rewards and run fixtures to QA.
- **Kai / Sofia:** Entry and exit landmarks readable in the pixel-art treatment; reuse combat enemy kit. **Eli:** Exit available and reward confirmation cue.
- **Grace:** Reproduce failures by seed; cover partial extraction, death before and just after the final kill, retries and duplicate exit input.

### Acceptance and limits

- Check 20 fixed seeds with and without an active contract: the same seed and dungeon configuration must produce identical spawn counts, mob types and slots in both cases. Across seeds, see at least two different valid slot layouts, with no enemies in entry/exit exclusion areas or unreachable slots.
- Test non-contract extraction, extraction below the kill target, successful contract extraction, death and repeat interaction. Only live extraction banks rank; only live extraction with the objective met pays the contract once. Failed runs leave prior banked state unchanged.
- Aim for 3–5 minutes per run. At least four of five first-time players can identify the exit and explain what is lost on death after playing one run.
- Out: procedural layouts, dungeon biomes, endless spawns, drops and consumable economy, multiple contracts, persistent saves, and extraction timers.

## 3. Persuasion spinner — P1, preserve a playable negotiation

**Question:** Does a player understand that completing this mafia’s contracts gives them a visibly bigger chance to land on the requested color?

### Mechanics and knobs

- Pick the boss’s offered trade contract in the hub, show its target segment, and spin once to resolve that attempt. A landing in the target segment agrees the offer; a miss leaves it unagreed. A miss must not block the car purchase or the demo ending.
- Use one contiguous target segment proportional to the success probability for the selected faction. Read that faction’s banked reputation at spin start. Example tuning: 30% at zero reputation, 60% after its demo contract; cap at 80% for tuning beyond the demo. Other factions’ reputation must not change the slice.
- Draw one uniformly random landing angle across the full circle, then animate to it. Score against the same boundaries used to draw the wheel; use one consistent inclusive/exclusive boundary rule. Reject repeat input while spinning and do not roll a second time at animation end.
- Show the zero-reputation wheel in a pre-contract preview; enable spinning on the demo offer after the contract pays out. Label the target with a color and a symbol, show its percentage, and label the result as accepted or refused.
- Tune segment odds, spin duration (start at ~2 s) and deceleration. This baseline tests readability and reputation, not timing skill; no paid retries or spin economy. Use a QA fixture to exercise both results; keep the player-facing outcome random.

### Controls

- Navigate with mouse / keyboard arrows or D-pad. Click / Enter / A starts the spin; Esc / B backs out before the attempt, or exits after the result. Input remains locked for the short resolution so a repeated press cannot start another roll.

### Minimum content and handoffs

- **Dante / Ava:** One boss’s short offer, target product, and accepted/refused lines. **Kai:** One portrait or silhouette, 2D wheel, pointer and contrast-safe target symbol.
- **Jonah / Marcus:** Injectable landing angle for QA and shared segment geometry; select UI/input framework after the engine pick. **Sofia:** Optional portrait motion only after core feedback works.
- **Eli:** Tick, success and failure cues. **Grace:** Check boundary angles, UI focus, reputation isolation and readability without color or sound alone.

### Acceptance and limits

- At zero versus post-contract reputation, verify the target occupies 30% versus 60% at initial tuning and the shown odds match. At fixed target reputation, changing another faction’s fixture data leaves the segment unchanged.
- Force angles inside, outside and on both target boundaries: pointer, result text and recorded trade outcome agree; repeated input records just one result.
- At least four of five players correctly name the target and explain why it grew after they see the before/after states.
- Out: five boss encounters, territory ownership, product-rights markets, extra minigames, dialogue trees, and reflex-based spinner manipulation.

## 4. Car driving — P2, keep the smallest drivable payoff

**Question:** Does spending contract gold on a car feel like a reward, and can a new player drive a short course without fighting the camera or controls?

### Mechanics and knobs

- Buy one parked car at a hub prompt; ownership and gold update once. Enter it, hand control to the car and switch to a chase camera. Provide forward, brake/reverse, speed-sensitive steering, a stuck reset and a stationary exit. Return to the hub from the end of the loop.
- Start with arcade handling. Tune acceleration, top speed, brake distance, steering at high versus low speed, grip, chase-camera lag and collision response against the same course. Prioritize stability over suspension fidelity.
- Scope to a flat, bounded test loop with a straight, tight turn and reset marker. Reset car pose and speed at a safe marker; no purchase or reward changes on reset.

### Controls

| Action | Keyboard/mouse | Gamepad |
| --- | --- | --- |
| Throttle / brake, reverse when stopped | W / S | RT / LT |
| Steer | A / D | Left stick |
| Buy, enter or exit while stopped | E | A |
| Recover car to marker | R | Hold Y |
| Pause | Esc | Menu |

### Minimum content and handoffs

- **Lena:** Short loop, barriers, parking and reset pose. **Kai / Sofia:** One blockout car with a readable front and optional wheel motion; no entry animation required.
- **Marcus / Jonah:** Choose movement model and collision support; expose handling and reset settings plus purchase-state testing. **Priya:** Own driving feel, camera and on-foot/vehicle input transition.
- **Eli:** Placeholder engine loop and collision cue if available. **Grace:** Drive on both devices, buy with insufficient/sufficient gold, test resets and enter/exit state.

### Acceptance and limits

- At least four of five players finish a lap unaided within 90 seconds. Record time, wall contacts and resets; verify the course is completable on both devices.
- Unaffordable purchase changes nothing; affordable interaction deducts gold and records ownership exactly once. An owned car can be entered, steered, braked and reversed. Reset recovers a stuck car; stopping and exiting restores on-foot controls without trapping the player.
- Out: traffic, racing, drifts as a mechanic, tuning garage, vehicle damage, driving combat, multiple cars and an open world.

## Shared HUD, input and QA

- **Bottom middle:** Health indicator and one item icon with remaining count and binding. Keep it visible and legible during on-foot combat; keep health and items together when shown in the car, with item use unavailable there. Modal negotiation/recap can hide it, and closing them restores the relevant HUD and input context.
- Keep objective, extract and vehicle prompts from overlapping health/items. Never rely on color or audio alone. QA checks health, item use and empty states and verifies readable layout at 1280×720 and 1920×1080 with keyboard/mouse and a standard gamepad.
- **Kai / Sofia** set a scale and legibility target for the pixel-art presentation; **Jonah** helps align input prompts and input contexts; **Eli** reinforces confirmed actions; **Grace** runs the packaged PC smoke matrix. Priya owns consistent bindings and context switches.
- Prove the whole route on a packaged PC build using each device. Include death/retry, both negotiation results and vehicle reset. No progression blockers, unreadable required prompts or softlocks; failures must carry build ID, input device, steps and seed/fixture if applicable.
- Use five first-time players where available, spanning both input devices. Capture counts, not statistical claims. If a threshold misses, prioritize blockers and the biggest repeated comprehension failure before changing content volume.

## Marcus’s engine gate

Design, paper tests, control maps, greybox sketches and asset briefs can continue now. No gameplay code or engine-specific implementation before Marcus chooses the engine. Marcus owns project scaffolding once Malcolm approves the engine. Unity, Godot and Unreal are examples, not recommendations.

| Engine-sensitive decision | What changes after the pick |
| --- | --- |
| Character controller and camera | Movement/collision primitives, update timing, grounding and slopes, camera collision and orbit setup. Choose the smallest supported controller before tuning combat. |
| Physics and vehicle | Collision and rigid-body behavior, fixed-step setup, and built-in vehicle support. Compare a simple arcade movement model to a supported vehicle component; favor the quicker stable lap and reset. |
| Navigation and AI | How nav data is authored/baked and how spawn reachability is validated. An authored waypoint route is sufficient if the small dungeon does not need a navmesh. |
| Pixel-art rendering | Texture filtering/mips, render scale and sample strategy, camera jitter/shimmer, HUD composition and packaging. Keep silhouettes and telegraphs readable before adding art effects. |
| Input, tests and packaging | Input backend/Steam Input handling, fixture and seed execution, and the path to a packaged Windows build with consistent device prompts. |

**Questions for Marcus before implementation:**

1. What engine/version and controller, collision, camera and vehicle defaults should we standardize on? What should we use if built-in vehicle handling slows the demo?
2. Which navigation/slot-authoring path should Lena and Jonah use for the dungeon? How do we replay a seed and inject a spinner landing in QA builds?
3. What are the reference PC spec, frame-rate target, render resolution/filtering and asset import conventions with Kai and Sofia?
4. Which keyboard/gamepad backend and Steam Input approach should we use, and who owns the first packaged Windows smoke build? What is the latest date for the engine decision?

## Schedule and cut decisions

| Window | Deliverable and exit check |
| --- | --- |
| Dec 9–15 | Planning only until Marcus confirms the engine and Windows build path (target Dec 11). Then prototype combat and extraction in a playable dungeon stub and smoke-test Marcus’s Windows dev build by **Dec 15**. |
| Dec 16–22 | Integrate rank, contract unlock/objective/payout, recap, faction reputation, spinner and car purchase/driving into the playable graybox loop by **Dec 22** (Priya). Test success and failure paths; flag the car early if it is at risk of missing freeze. |
| Dec 23–29 | **Dec 24: feature/content freeze.** After freeze, accept only fixes and essential integration. Smoke-test the integrated Windows beta by **Dec 29**. |
| Dec 30–Jan 5 | Fix release-blocking gameplay issues and retest the packaged loop for the **Jan 5 release candidate** and go/no-go. |
| Jan 6–9 | Release buffer for blockers and retesting only. Target handoff **Jan 8**, ahead of the Jan 9 due date. |

No critical work on Dec 25 or Jan 1, or over release weekend.

**Priority:** Combat feel and safe extraction → rank/contract/reputation continuity → spinner → short driving payoff. Even if driving is last to integrate, validate the simplest handling path after the engine pick so it cannot surprise the final week.

- **Engine decision slips past Dec 11:** Continue paper/asset/QA prep. Rebaseline with Marcus and Grace immediately; don't start code early. Use one authored room with varied valid spawn slots, a flat spinner UI and a single driving loop before risking the date.
- **Combat readability is poor:** Cut extra poses, props and effects before changing the enemy type or adding lock-on. Favor a predictable camera, strong telegraph and consistent hit timing.
- **Layout randomization breaks fairness:** Reduce slot count and validate the remaining slots; do not cut randomized mob placement or the live-extraction reward rule.
- **Driving costs more than expected:** Cut vehicle physics fidelity, scenery and audiovisual polish first; keep purchase and a short drive. If a requested prototype cannot ship even at minimum scope, raise it to Malcolm with Marcus and Grace rather than silently dropping it.
- **Art or audio slips:** Use team-made blockout assets and simple cues. After the Dec 24 freeze, limit work to fixes and essential integration; Grace confirms staffing and playtest windows around the holidays.

**Budget:** No spending planned. The approved budget context is $1,000, flexible by need; route any paid asset, tool or service through Nora (Ops) for Malcolm’s approval before purchase.
