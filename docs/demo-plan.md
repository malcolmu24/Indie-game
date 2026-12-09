# Four-week demo plan

**Dec 9, 2026–Jan 5, 2027 · Release buffer Jan 6–9 · Demo due Jan 9, 2027**

**Producer and QA:** Grace Kim · **Target:** Public Steam demo Jan 9 (Windows x64), 3D pixel art · **Fallback:** Internal playable Windows x64 build

## Demo scope

Deliver one complete loop from the [demo GDD](https://github.com/malcolmu24/Indie-game/pull/11): start in the Market, clear rooms in a fixed three-room dungeon, and extract alive to earn Slayer Rank and gold. Unlock Leona Valli's repeatable Clear job at Proven, earn reputation and fresh proof, and use the spinner to negotiate her trade deal. Higher reputation widens the Sign sector. A win posts the deal on a static board; a miss does not block the ending.

Each room spawns two mobs on first entry. Each spawn is an independent 50/50 draw between the two mob types, regardless of contract or player intent. Clear jobs count kills of either type, not specific species.

- **Must ship:** One Market hub, one replayable three-room dungeon with two mob types, one weapon and one tonic, four rank bands, one playable boss (Leona), one rank-gated Clear job, the spinner and static trade notice with one rival reaction, and one local save slot. Ship the starting House Jacket and one paid cosmetic (Margin Coat), with health and items bottom-middle. Death and a missed negotiation must be readable and recoverable.
- **Playable slayer:** A human-like third-person character with a simple character creator. Keep demo customization small: one base mesh and a small set of cosmetic palettes. The House Jacket and the shop's Margin Coat use the same clothing slots; appearance choices persist in the local save.
- **Minimum path: 30–42 minutes.** One four-kill free hunt and two four-kill Clears reach Trusted; resolve a spin (hit or miss) and buy the Margin Coat to see the end card and return to free play. The 60–90 minute first-session target includes retries or optional progression.
- **Stretch:** Start Jun only if the full Leona loop passes and Grace confirms capacity. Cut Jun first if not integrated and tested by the Dec 24 freeze, then decorative hub dressing and portrait animation before touching must-ship scope.
- **Out of scope:** The other bosses beyond Jun, additional job types, simulated territory or product-rights transfers, extra shop inventory, cars or driving, mafia buyouts, and contracts from other slayers. Malcolm confirmed clothing only in the demo; cars come after the demo.

## Approved stack and delivery pipeline

- **Engine and target:** Godot 4 (pin a stable 4.x version), statically typed GDScript, Windows x64.
- **Per-PR CI:** GitHub Actions runs headless import, `gdlint` / `gdformat` checks, gdUnit4 tests, data validation, and a Windows export smoke build.
- **Nightly QA:** Every merge to `main` produces a Windows build artifact for QA.
- **Steam delivery:** Use GodotSteam. A `demo-v*` tag uploads the build to the demo App ID's beta branch; promotion is manual.

## Milestones and sprints

Dates are inclusive. Grace confirms availability in week 1 and keeps holiday gates ahead of Dec 25 and Jan 1; plan no critical work on either holiday or over release weekend.

| Sprint | Milestone and accountable owner | Work and owners |
| --- | --- | --- |
| **1 · Dec 9–15** | **Dec 15: playable dungeon stub and Windows dev build** — Marcus Reyes, Technical Director | Marcus lands the scaffold PR and verifies the per-PR CI gates and Windows x64 artifact on merge to `main`; Ava Chen (Creative Director) locks the demo loop and cut line; Priya Nair (Gameplay) prototypes combat and extraction; Jonah Brooks (Tools & Systems) adds a repeatable spawn seed and build instructions; Lena Okafor (Level Design) blocks out the dungeon; Kai Tanaka (Art Director) defines the pixel-art look and asset limits; Grace Kim (QA & Production) confirms acceptance criteria, hardware, and holiday coverage. |
| **2 · Dec 16–22** | **Dec 22: playable graybox loop from dungeon to shop** — Priya Nair | Priya integrates rank, contract rewards, reputation, spinner and shop; Jonah adds save/load and test fixtures for low/high reputation; Lena tunes random spawns and extraction; Dante Wright (Narrative & Community) writes the boss, contract and negotiation outcomes; Sofia Marquez (Tech Art & Animation) integrates combat feedback and the bottom-middle HUD; Grace runs the first end-to-end and negative-path pass. |
| **3 · Dec 23–29** | **Dec 24: feature/content freeze; Dec 29: integrated beta smoke-tested** — Ava Chen | Kai and Sofia integrate the minimum art and animation pass; Eli Novak (Audio) supplies combat, extraction and spinner cues; Dante polishes boss and contract copy; Marcus identifies the Windows x64 artifact for beta; Grace runs smoke and triages blockers. Ava applies the stretch cut order at freeze; after freeze, accept only fixes and essential integration. |
| **4 · Dec 30–Jan 5** | **Jan 5: release candidate and go/no-go recommendation** — Grace Kim | Marcus packages the Windows x64 candidate and, if the public Steam path remains viable, verifies the `demo-v*` upload to the demo App ID's beta branch; Priya and Jonah fix release-blocking gameplay, persistence and build defects; Lena verifies the dungeon and extraction after fixes; Grace leads clean-install, regression and performance tests and records the verdict; Ava checks the creative acceptance criteria. |

**Jan 6–9 release buffer:** Grace tracks sign-off and communicates the result; Marcus prepares the approved build and delivery instructions. Aim to hand over by Fri Jan 8 for the Jan 9 public launch or internal fallback. Use the buffer only for release blockers and retesting. See the [test plan](test-plan.md) for QA evidence.

### Character sprint work — Priya Nair leads

| Sprint | Character tasks and owners |
| --- | --- |
| 1 · Dec 9–15 | Priya prototypes the third-person controller and camera; Kai blocks out the human-like base mesh and palettes; Sofia defines the rig and clothing/attachment slots; Jonah defines appearance data and how it is saved. |
| 2 · Dec 16–22 | **Graybox character by Dec 22.** Priya integrates the controller, camera and shop equip flow; Kai provides the graybox mesh and palettes; Sofia wires the rig, shared clothing/attachment slots and placeholder animations; Jonah hooks up the character creator and appearance save/load. |
| 3 · Dec 23–29 | **Character art in by the Dec 24 freeze.** Kai delivers the final base mesh and demo palettes; Sofia finalizes the rig, animations and shop clothing fit; Priya integrates the art and Grace smoke-tests the creator and outfits. |
| 4 · Dec 30–Jan 5 | Grace verifies camera, controls, clothing fit and appearance persistence on the release candidate; Priya coordinates release-blocking fixes with Kai, Sofia and Jonah. |

## Steam launch gates

| When | Gate and owner |
| --- | --- |
| App ID pending; check at the Dec 15 milestone | Marcus reports the demo App ID as soon as it arrives, then drafts the store page with Dante (copy) and Kai (capsule art). Grace checks whether the remaining dates still support Jan 9. |
| By ~Dec 26 (approx.) | Marcus gets the **Coming Soon** page live early enough for a full two weeks before the Jan 9 launch. |
| ~Dec 30–Jan 2 (approx.) | Marcus submits the demo build for Steam review, aiming for the early end of the window to allow several business days. |
| Jan 5 | Grace makes the public vs. internal go/no-go recommendation using QA results and Marcus's confirmed Steam status. Switch to the internal Windows x64 build if a missed or unconfirmed gate puts Jan 9 out of reach. |
| ~Jan 8 (approx.); Jan 9 | The 30-day new-partner wait is expected to end around Jan 8. Marcus confirms it has ended, the store visibility and review gates are met, and QA and public release are signed off before manually promoting for Jan 9. If a gate slips after Jan 5, deliver the tested internal build instead. |

## Dependencies, risks and spending

| Risk or dependency | Response and owner |
| --- | --- |
| Week 1 depends on the repo scaffold | Marcus's scaffold PR is in progress: CI, folder layout and autoloads. Marcus owns landing it and verifying the first Windows x64 artifact; Grace tracks any impact on the Dec 15 milestone. |
| Holiday availability and compressed integration time | Grace confirms backups before the first milestone; integrate the loop by Dec 22, cut Jun first at the Dec 24 freeze if not ready, and protect the release buffer. |
| Character work puts pressure on the four-week schedule | Priya cuts extra palette variants and nonessential animation polish first within character scope. Keep the simple creator, persistent appearance, shared clothing slots and readable core controls; preserve the existing demo-wide stretch cut order. |
| Randomized spawns or spinner outcomes hide bugs | Jonah provides repeatable seeds and test fixtures; Grace checks deterministic boundaries as well as unseeded play. |
| Steam review may slow over the holidays | The pending App ID, store-page timing, and reduced review time over the holidays leave little margin. Marcus tracks the gates above; Grace switches to the tested internal Windows x64 build if slippage makes the public Jan 9 target unachievable. |

**Planned spend: $100, paid. Budget envelope: $1,000, flexible by need.** No other spend is approved. Start with existing/free tools and assets. Route additional requests through **Nora (Ops) for Malcolm's approval before committing**. Include cost, reason and remaining budget; Nora tracks approvals and spend.

- **$100 Steamworks fee** — Malcolm paid it Dec 9 around 2 p.m. ET, starting the 30-day new-partner wait.
- **Licensed art/audio, if needed** — Kai or Eli.
- **Extra Windows test hardware/services, if needed** — Grace.

**Share and keep current:** Grace shares this plan and the test plan with the team and Nora, collects owner/availability confirmations at kickoff, and posts milestone decisions and scope changes in the team channel.
