# Game Design Document — one-month playable demo

**Target:** January 9, 2027 deadline; January 8 handoff · Godot 4 · Steam / Windows x64, internal Windows x64 fallback · 3D pixel art · 60–90 minutes.

You are an independent monster slayer in Vesper Quay who builds a name in the dungeon, then talks five rival mafia bosses into trade deals. The demo plays one complete arc with Leona Valli of the Margin Office at the Glassworks Kiln Office. It proves that reputation makes a better negotiator and shows the signed terms on a static board, not a territory simulation. Build in the approved [Godot 4 stack](tech-stack-and-architecture.md) with statically typed GDScript, Forward+, and Jolt.

## Tone pillars

- **Stylish crime comedy, not grim crime drama.** Sharp silhouettes, dry banter, petty rivalries over absurdly desirable goods, and monster combat without gore. The joke is on the bosses and their egos, not their countries.
- **Charm and nerve win as much as swords.** A sword earns an introduction; reading a rival earns a better chance at signing. Neither raw kill count nor gold buys a signature.
- **One readable hang-up per boss.** A short line and a plainly labeled rule tell the player what this boss cares about, what it costs in odds, and how to address it before spinning.

## Core loop and dungeon runs

1. **Brief in Breakwater Ward.** Start at the neutral Slayer Desk for the job overview, accept Leona's Clear job at the Glassworks Kiln Office if eligible, then take the south footpath to D1 Canal Gate, the dungeon's only hub entrance and return. Free hunts are always available. Monsters block access to the workrooms; slayers get paid to get those stairs open again.
2. **Hunt.** Monsters spawn randomly regardless of what the player is looking for. Neither an accepted contract nor any other player target biases which mobs appear.
3. **Get out alive.** Reaching the extraction door and interacting ends the run. Living extraction banks gold and Slayer XP (SXP); dying banks neither. Slayer Rank earns access to better jobs.
4. **Collect.** If the active contract's quota was filled, surviving also banks its gold and reputation with that boss. The results screen separates extraction from contract rewards.
5. **Negotiate.** Take a fresh job's proof to Leona at the Kiln Office, inspect her terms, and spin. A signature posts the signed deed and its product license; a miss means taking another job.
6. **Show it off.** Buy a coat at the nearby kiln-side shop. Clothing is the only demo purchase; drivable cars are confirmed post-demo. After the demo goals, both the hub and the runs remain available.

**Run shape:** One entrance, three combat rooms and one exit on a fixed layout. Closing the entrance behind the player makes extraction the only living exit. Rooms spawn two mobs each. Clear room one to open the exit junction; rooms two and three branch beyond that junction, and the player can retreat through cleared rooms or disengage to extract. This supports an early two-kill bail, a standard four-kill Clear, and one optional room for extra SXP. The dungeon HUD shows remaining quota and marks the exit junction when it opens. Budget 7–10 minutes for a first-time run including briefing and results, and 3–4 for hub time. Reuse the same room kit throughout.

**Spawn rule:** On room entry, draw each occupied spawn point independently and uniformly from the two demo mob types (50/50 per point, with replacement) using the run's RNG. No rerolls after a draw. Only the run seed and room/spawn IDs determine the result; contract selection, quota, rank, reputation and player intent are not inputs. A room can roll all of one type. QA can inject a seed; players cannot re-enter a room to reroll it.

**Combat baseline:** Keyboard/mouse; movement, aim, sword, dodge, interact and one heal. Start each run at 100 HP with one tonic (heals 35 HP up to max; unused tonics do not bank). Sword hits for 30 HP. A 60-HP skitter closes quickly for a telegraphed 15-damage lunge; a 90-HP brute signals a slower 25-damage slam. Dodging avoids damage during the roll and has a 1-second cooldown. Mobs are limited to their room and only spawned on first entry. No gear stats, difficulty scaling or procedural map generation. Tune timings for readable signals, not for a more complex move set.

## Slayer Rank

On living extraction, bank **SXP = 20 + 5 × kills + 15 if the active contract succeeded**. Kills count once per defeated mob. Death discards all pending SXP and gold and fails the active job; it never takes banked SXP, gold or purchased gear. Rank is cumulative, never decreases and updates immediately on the results screen. The new rank affects the *next* contract pick, not the one just finished.

| Rank | Lifetime SXP | Unlock |
| --- | ---: | --- |
| I — Unknown | 0 | Free hunts and hub services |
| II — Proven | 40 | Repeatable Clear jobs from Leona at the Kiln Office |
| III — Trusted | 150 | Demo goal; Sweep jobs post-demo |
| IV — Headliner | 300 | Milestone only in demo; Full Clear jobs post-demo |

An opening four-kill free hunt grants 40 SXP. Two four-kill Clear jobs then grant 55 SXP each, hitting Trusted at exactly 150. Three more four-kill Clears take the player to Headliner at 315.

## Contracts and reputation

At Proven, Leona offers one reusable Clear job at the Kiln Office. The other bosses are post-demo and do not offer jobs. Higher templates below are planning defaults for after the demo; do not build those jobs or their UI in month one. Accept or cancel the job at the Kiln Office before entering. Once inside, issuer and quota are locked. An unfinished job is cleared on return and can be taken again; no stacked jobs or automatic rollover. Contract targets are kill counts, **not mob species**: anything that spawns counts, and accepting a job never changes the random spawn distribution. Both all-skitter and all-brute runs must support the demo quota.

| Job | Minimum rank | Success condition | Gold bonus | Issuer reputation |
| --- | --- | --- | ---: | ---: |
| Clear (demo) | II | At least 4 kills and living extraction | 55 | +20 |
| Sweep (post-demo) | III | At least 6 kills and living extraction | 70 | +20 |
| Full Clear (post-demo) | IV | At least 8 kills and living extraction; requires a larger dungeon | 85 | +20 |

Each boss has a separate **0–100** reputation meter, starting at 0. The issuer alone gains +20 on success, or loses 5 on death or extraction below quota (clamped to 0–100). A short extraction still banks the base gold and SXP; it grants no job bonus or fresh proof. Free hunts and pre-entry cancellations never affect reputation. Territory transfers never alter reputation or invalidate contracts.

Each successful job gives its issuer one **fresh proof** token, even if reputation is capped; stock is capped at one per boss. Failures do not consume an already banked token. To negotiate, reach at least 20 reputation and spend that boss's fresh proof. Both successful and missed spins consume the token; resolving a miss does not change reputation or gold. A repeat job replenishes the token rather than stacking several spins in a row.

## Persuasion spinner and trade rights

Offer preview shows the rival district, exclusive product license, signature bonus, the boss's single challenge, and exact chance before the player commits. Talking, backing out and revisiting are free. The spinner has one **Sign** sector in the boss's color and symbol (Leona: amber square) and one slate **No Deal** sector, labeled with text and distinct patterns as well as color. The player presses **Spin** once; the wheel animates ~2 seconds under a fixed pointer. There is no timing bonus, paid reroll or stop button. Leona’s precision means a narrower window; repeated work opens it up.

Let **R** be that boss's integer reputation and **D** their current penalty in percentage points (see the boss section). Calculate **P = clamp(20 + 0.6 × R − D, 15, 80)** in percent. The Sign arc starts at 0° and spans **3.6 × P** degrees; the rest is No Deal. For exact boundaries, compute **T = clamp(2000 + 60 × R − 100 × D, 1500, 8000)**; sample a uniform integer **u ∈ [0, 9999]**. A result **u < T** signs; **u = T** misses. Animate to the midpoint of the sampled bin, **(u + 0.5) × 0.036°**, under the pointer. Use separate run and spinner RNG streams. Commit token consumption and result together on Spin and persist before animation; quitting mid-spin cannot turn a miss into a retry. Reduced motion skips the spin animation but not the draw.

| Reputation R | Penalty D | Sign chance P | Sign arc | Signing draw(s) |
| ---: | ---: | ---: | ---: | --- |
| 0 | 12 | 15% (floor; fixture, offer locked) | 54° | 0–1499 |
| 20 | 12 | 20% | 72° | 0–1999 |
| 35 | 12 | 29% | 104.4° | 0–2899 |
| 60 | 12 | 44% | 158.4° | 0–4399 |
| 60 | 0 | 56% | 201.6° | 0–5599 |
| 100 | 0 | 80% (ceiling) | 288° | 0–7999 |

**What gets signed:** The boss signs a trade contract with the player as broker, taking the specified rival district and its exclusive license. In the five-boss design the districts form a ring: each boss targets the next district below (last wraps to first). The receiving boss keeps their current district. District ownership and the right to sell that district's product always move together, never duplicate, and never pass to the player. On a demo success, award **40 gold** once and post a signed notice showing the district and license going from Jun to Leona, with one rival reaction. Use a static board substitution driven by the signed-deal flag, not a generalized transfer system. A miss changes neither the board nor gold.

**Demo cap:** Only Leona's offer is playable. Signing it once closes negotiation for that save but leaves Clear jobs available. The rival's reaction is board text, not a second boss encounter. No autonomous claims, vetoes, retaliation, simulated counteroffers, passive income, or buy-back. A fresh save restores the unsigned board.

## Five bosses — narrative and mechanics briefs

This locks the provisional origin, district and license slots in [Dante's dossiers (PR #10)](https://github.com/malcolmu24/Indie-game/pull/10) using his working values. Countries are origins, not where the fictional factions operate. Do not use national accents or stereotypes as jokes. Dante owns biographies, spoken lines and rival reactions. Only Leona is playable in the demo; the other four are post-demo. These rules replace the optional spinner proposals where they differ: no reflex check, fake target, unannounced reversal, or deadline. No rule can move the target after Spin.

**Demo venue:** Leona Valli is Italian and holds the tailored outerwear right. She occupies the northwest Glassworks venue in [Lena's Breakwater Ward layout](level-design/hub-city-layout.md): Kiln Office at (82, 203), with the kiln-side coat shop at (108, 193). This replaces the Boss A placeholder, not Leona's full-game starting deed below. The other four hub frontages are walkable set dressing with no boss interactions, deals, or sales. Use Lena's layout for routes and venues, and this GDD for the contract, spinner, and shop rules.

| Boss / faction / country | Personality | Starting district → exclusive product | Proposed takeover |
| --- | --- | --- | --- |
| Leona Valli / The Margin Office / Italy | Dry, exact, generous with tea but not approximations. | Switchyard Row → tailored outerwear | Glass Mile / neon signage and shop lamps |
| Jun Takeda / First Shift / Japan | A generous repairman who's already reaching for his coat. | Glass Mile → neon signage and shop lamps | Coda Court / portable radios |
| Nadia El Mansouri / The A-Side / Morocco | A warm host who will happily sell you the extras first. | Coda Court → portable radios | Spoke Terrace / performance tires |
| Rui Nascimento / The Switchback Club / Brazil | A patient garage boss who likes a clean counteroffer. | Spoke Terrace → performance tires | Quay Locks / roasted coffee |
| Tess Mercer / The Last Pour / Canada | A calm café owner who lets silence make her point. | Quay Locks → roasted coffee | Switchyard Row / tailored outerwear |

- **Leona — precision (demo; amber square).** Flat **−12 pp**; the preview explicitly labels her exacting terms and shows the narrower arc. More successful work widens it normally; there is no extra test. Voice: complete sentences, never raised, the punch line delivered like a subtotal. Wants her cutters back at work and wants Jun's lamps without his rush surcharge. Fears promising her staff something she cannot deliver. Depends on Jun's workshops; Tess eyes the outerwear rights her customers already use.
- **Jun — pace (post-demo; cyan bolt).** **−10 pp** unless the player delivers the one-line bottom line instead of the long preamble in the offer preview. Label both choices and their probabilities; no timer or faster animation. Voice: short, upbeat, often in twos. Wants his crews' basement route open and Nadia's radios for those crews. Fears leaving people waiting on his repair calls; Leona objects to his rush surcharge, and Nadia makes him pay retail for replacements.
- **Nadia — focus (post-demo; violet triangle).** **−8 pp** unless the player names the license rather than one of two labeled extras. Keep the requested license visible and let the player change the answer before Spin. Voice: the warmth of a radio host, giving the extras more fanfare than the actual deal. Wants the repair stalls accessible and to sell directly to Rui's garage clients. Fears losing the customer behind the commission; Jun buys her radios, Rui takes a cut on sales to his clients.
- **Rui — adaptability (post-demo; coral bent arrow).** **−14 pp** unless the player selects a reply that acknowledges the one revised term. Show old and new side by side; the revision is flavor in one prompt, not an economy or transfer rule change. Voice: slow setup, sudden pivot, amused by a clean response. Wants his mechanics' inspection pits back and steady coffee sales when garage orders are slow. Fears a bad month closing the doors; Nadia supplies his clients, Tess has the dependable daily trade he lacks.
- **Tess — nerve (post-demo; mint hourglass).** **−18 pp** if the player blinks and offers a concession in the preview; 0 if they hold their terms. Name both choices and their odds; no countdown and no actual gold debit. Voice: calm and hospitable, with room for silence. Wants the storage cellars ready for the next delivery and Leona's outerwear for dock customers. Fears waiting out a deal only to strand that shipment; Rui wants her coffee and Leona sells the coats her regulars already buy.

Each boss applies **only** the listed penalty, never a hidden multiplier or a penalty based on other bosses' standings. For conditional bosses, choices are preview-only and reset on leaving; no token is spent until Spin. Default to the penalized preview before any choice and update it when the choice changes.

## Economy, HUD and persistence

**Gold sources:** 25 per living extraction (even if the contract failed), the job bonus in the contract table, and one 40-gold signing bonus. Start at 0. No gold drops, purchases with real money, spin fees, ammo, repairs, or debt. A death has opportunity cost, not a bill.

| Item | Gold | Mechanical effect |
| --- | ---: | --- |
| House Jacket | 0 | Default look; equip at the wardrobe |
| Margin Coat | 65 | Demo's one paid look; alternate material, cosmetic only |
| Mirror Suit | 95 | Post-demo alternate look; cosmetic only |
| Market Compact | 275 | Post-demo; unlocks driving on a closed Market loop |
| Spoke Coupe | 425 | Post-demo alternate shell on the same chassis; no speed advantage |

Purchases are permanent, unique and paid once; buy and equip the Margin Coat at the kiln-side coat shop. Clothes change no stats, dialogue odds or hitboxes. Post-demo cars drive, brake, steer and can be reset to the garage if stuck; mount and dismount at the garage, one vehicle at a time. No car combat, traffic simulation, fast travel, deliveries or driving rewards in the base driving design. Keep shop and contracts reachable on foot. Malcolm confirmed through Nora that cars are post-demo: no vehicle traversal, showroom, driving loop or car purchase UI in the demo.

**Reference first-session curve** (living runs as listed, no purchases or signing bonus):

| Runs completed | Last run(s) | Cumulative gold |
| ---: | --- | ---: |
| 1 | Four-kill free hunt | 25 |
| 2 | First Clear | 105 |
| 3 | Second Clear | 185 |
| 4 | Third Clear | 265 |
| 5 | Fourth Clear | 345 |
| 6 | Fifth Clear | 425 |

The paid look is affordable after run 2. Buying it leaves 120 gold after run 3 and 360 after run 6, before the signing bonus. The must-play arc is **reach Trusted, resolve a spin and buy the coat**; the end card recaps whether a deal signed and returns to free play. A miss never blocks the end card. Expect 30–42 minutes for the minimum three runs and hub visits; the 60–90 minute first-session target includes retries or optional progress toward Headliner (six living runs in the reference path, plus hub visits and any failed attempts). With one paid item, surplus gold after the coat is intentional; post-demo price points illustrate how cars absorb it later. Do not invent a demo sink just to zero the wallet.

**HUD:** Put health (bar and number) and the item/tonic slot **bottom middle** during play. Put contract quota and exit marker elsewhere (upper right for status); don't bury the quota in a menu. Show rank progress, gold and issuer reputation on the results screen and board, not in the combat HUD. Every success/fail indicator has text or shape as well as color.

**Save:** One local slot, auto-saved at run entry and after results, purchase/equip, and spin outcome. The entry checkpoint includes the in-flight job and expedition ID. If the game is closed in an unfinished dungeon, returning applies that run's failure once and starts in the hub; no pending rewards bank. Save SXP (derive rank from it), wallet, gear, per-boss rep and proof, signed-deal state, and demo-goal flags. Apply result, proof, gold and board changes together; a restart must neither double-pay nor erase banked progress.

## Demo scope, cuts and delivery

**Must ship:** One pedestrian hub in Breakwater Ward; one fixed three-room dungeon; two enemy archetypes; one weapon and one consumable; one playable boss (Leona at Glassworks); one repeatable rank-gated Clear job; four rank bands; one spinner with explicit success, miss and odds growth; one trade notice and rival reaction; two clothing looks including starter; one local save; bottom-middle health/item HUD. Present as low-poly 3D with crisp pixel textures and readable monster tells. The district board can be a static graphic with text; no additional NPCs, voiced dialogue or cinematics. A failed run and a failed negotiation must both be readable and recoverable.

**Dec 24 freeze:** Cut decorative hub dressing and portrait animation before touching the must-ship loop. After the feature/content freeze, admit only fixes and essential integration.

**Out:** All four other playable bosses, simulated territory transfers, trade inventory or market simulation, new job templates, cars/driving, extra shop inventory, procedural geometry, enemy-specific jobs, weapons or skill trees, and multiplayer. Mafia buyouts and becoming the employer other slayers approach for jobs are post-demo. The boss and economy sections specify later design so these cuts do not drop them from the game.

| Week | Build target and owners | Exit check |
| --- | --- | --- |
| Dec 9–15 | **Dec 15: playable dungeon stub and Windows dev build.** Marcus owns the Godot 4 scaffold, validates the Windows x64 export, and tests camera readability; Priya builds combat; Jonah adds the seed fixture; Lena blocks out rooms and exit; Kai and Sofia set visual limits. | Fight, die and extract; identical seeds yield identical draws with and without a job. |
| Dec 16–22 | **Dec 22: graybox loop from dungeon to shop.** Priya builds rank, results, contract, spinner and shop; Jonah adds saves and odds fixtures; Dante drafts Leona's copy; Sofia builds the HUD; Grace tests positive and negative paths. | Rank unlocks work; short-run rewards differ from job success; both spinner outcomes and a paid outfit work end to end. |
| Dec 23–29 | **Dec 24: feature/content freeze; Dec 29: beta smoke-tested.** Ava locks cuts; Kai/Sofia integrate minimum art; Eli adds tells and feedback cues; Dante polishes copy; Marcus packages; Grace smokes and triages. | Only fixes and essential integration after freeze; no reliance on color alone. |
| Dec 30–Jan 5 | **Jan 5: release candidate and go/no-go recommendation.** Marcus packages Windows x64 and verifies Steam readiness if the App ID is available; Grace leads clean-install, regression and performance checks; Priya/Jonah fix blockers. | Must-ship checks pass on the exact candidate, with no open Severity 1 or 2 bugs. |

**Jan 6–9 buffer; Jan 8 handoff.** Grace coordinates sign-off and Marcus hands off the approved build and delivery instructions by Jan 8, before the Jan 9 deadline. Buffer is for blockers and retesting, not feature work. Follow the [demo plan's Steam gates](demo-plan.md#steam-launch-gates): App ID and onboarding, store/build review and timing, QA and public-release sign-off. The Steam Direct fee approval does not authorize publication or set pricing. If Steam gates or sign-off are not clear, hand off the tested internal Windows x64 build; that does not count as Steam delivery.

**QA starting cases:** Walk Slayer Desk → Kiln Office → Canal Gate and confirm no other venue offers a job, spin or purchase. Check SXP at 39/40, 149/150 and 299/300; extract one kill short and die after filling the quota. Use all-skitter and all-brute fixtures with and without Clear: each mob type is valid. Inject draws at `T−1` and `T`, test both clamp endpoints, and quit mid-spin. Verify the signed notice appears under Leona only on a signature and unrelated licenses stay put. Buy and equip the coat at the exact price, then reload.

**Open implementation questions (not review blockers):** Marcus owns camera tuning and remaining stack details within Godot 4, in line with the [art tech spec](art-tech-spec.md); Grace and Priya tune combat windows and measured run lengths from playtests; Dante authors backstories and final dialogue; Kai/Sofia verify pixel readability and boss presentation against the camera. Record tuning changes as follow-up PRs. All repo changes go through PRs; do not push to main.

## Decisions for Malcolm

| Owner decision | Status or working default |
| --- | --- |
| Engine and demo scope | Godot 4 approved. One playable boss at Glassworks; clothes only, with drivable cars confirmed post-demo. |
| Steamworks onboarding and Steam Direct fee | $100 approved. Malcolm owns account registration and pays the fee himself; Nora tracks the action and its status. [Grace's plan](demo-plan.md#dependencies-risks-and-spending) records the fee as paid; the App ID remains pending. |
| Other expenditure or budget changes (via Nora) | No additional spend approved, including the $100 social boost, Aseprite (~$20), and car SFX. The $1,000 budget envelope does not authorize purchases. |
| Public release and pricing | The fee approval does not decide either. Follow Grace's readiness gates and use the internal Windows x64 fallback unless the public build is cleared; no pricing commitment. |
| Public content positioning and ratings submission | Aim for a broad-audience, non-gory crime comedy; promise no formal rating and submit nothing. The creative tone itself is Ava's direction, not a pending owner approval. |
| Public-facing use of real countries | Use five real origins for fictional characters, no real criminal organizations, branding or claims about national traits. No commitment to public marketing copy before release approval. |

## Creative Director calls

- Ava's direction: stylish crime comedy, charm and nerve alongside swordplay, and one readable difficulty per boss. Lock Dante's five characters, rivalries and working country/district/license slots; use visible odds adjustments rather than reflex tests and leave backstory and dialogue to him.
- One hand-built dungeon with unbiased mob draws, additive extraction-based rank, repeatable kill-quota jobs and issuer-specific proof/reputation keep the loop buildable in a month.
- Leona Valli stays Italian with tailored outerwear and is the only playable boss, at Glassworks' Kiln Office. The other four bosses are not playable in the demo. A single signed notice proves the trade premise without simulating the city; a miss never gates the ending.
- One paid cosmetic coat and a local save ship. A shared car chassis and other shop items are post-demo design; no extra spend is assumed.
