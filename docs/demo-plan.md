# Four-week demo plan

**Dec 9, 2026–Jan 5, 2027 · Release buffer Jan 6–9 · Demo due Jan 9, 2027**

**Producer and QA:** Grace Kim · **Target:** Steam (Windows PC), 3D pixel art

## Demo scope

Deliver one complete loop: enter a dungeon, kill mobs and extract alive to earn Slayer Rank, unlock and complete a mafia contract, earn gold and faction reputation, then negotiate a trade contract with the boss by landing the spinner on the required color. Higher reputation with that faction makes its target section larger. Finish by spending gold on one clothing item at a small shop. Show health and items in a bottom-middle HUD.

Dungeon mobs spawn randomly, regardless of what the player is looking for. An active contract and its target must not change the spawn distribution.

- **Must ship:** One replayable dungeon, one playable boss and faction, and one rank-gated contract type that can be completed again to demonstrate reputation growth. One failed run and one failed negotiation must also have clear outcomes.
- **Stretch:** A second playable boss if the full loop passes before the holiday freeze. No stretch work may displace bug fixes.
- **Out of scope:** All five playable bosses, simulated territory and product-rights transfers, drivable cars, mafia buyouts, and contracts from other slayers. The full game still has five rival bosses from different countries, distinct products tied to territories, and cars as a gold sink.

## Marcus's recommended stack — pending Malcolm's engine approval

- **Engine and target:** Godot 4 (pin a stable 4.x version), statically typed GDScript, Windows x64.
- **Per-PR CI:** GitHub Actions runs headless import, `gdlint` / `gdformat` checks, gdUnit4 tests, data validation, and a Windows export smoke build.
- **Nightly QA:** Every merge to `main` produces a Windows build artifact for QA.
- **Steam delivery:** Use GodotSteam. A `demo-v*` tag uploads the build to the demo App ID's beta branch; promotion is manual.

## Milestones and sprints

Dates are inclusive. Grace confirms availability in week 1 and keeps holiday gates ahead of Dec 25 and Jan 1; plan no critical work on either holiday or over release weekend.

| Sprint | Milestone and accountable owner | Work and owners |
| --- | --- | --- |
| **1 · Dec 9–15** | **Dec 15: playable dungeon stub and Windows dev build** — Marcus Reyes, Technical Director | Ava Chen (Creative Director) locks the demo loop and cut line; after Malcolm approves the engine, Marcus owns scaffolding, CI and Windows export setup; Priya Nair (Gameplay) prototypes combat and extraction; Jonah Brooks (Tools & Systems) adds a repeatable spawn seed and build instructions; Lena Okafor (Level Design) blocks out the dungeon; Kai Tanaka (Art Director) defines the pixel-art look and asset limits; Grace Kim (QA & Production) confirms acceptance criteria, hardware, and holiday coverage. |
| **2 · Dec 16–22** | **Dec 22: playable graybox loop from dungeon to shop** — Priya Nair | Priya integrates rank, contract rewards, reputation, spinner and shop; Jonah adds save/load and test fixtures for low/high reputation; Lena tunes random spawns and extraction; Dante Wright (Narrative & Community) writes the boss, contract and negotiation outcomes; Sofia Marquez (Tech Art & Animation) integrates combat feedback and the bottom-middle HUD; Grace runs the first end-to-end and negative-path pass. |
| **3 · Dec 23–29** | **Dec 24: feature/content freeze; Dec 29: integrated beta smoke-tested** — Ava Chen | Kai and Sofia integrate the minimum art and animation pass; Eli Novak (Audio) supplies combat, extraction and spinner cues; Dante polishes boss and contract copy; Marcus packages a Windows beta; Grace runs smoke and triages blockers. Cut unfinished stretch work before freeze; after freeze, accept only fixes and essential integration. |
| **4 · Dec 30–Jan 5** | **Jan 5: release candidate and go/no-go recommendation** — Grace Kim | Marcus packages the release candidate and, if the public Steam path remains viable, verifies the tagged upload to the demo beta branch; Priya and Jonah fix release-blocking gameplay, persistence and build defects; Lena verifies the dungeon and extraction after fixes; Grace leads clean-install, regression and performance tests and records the verdict; Ava checks the creative acceptance criteria. |

**Jan 6–9 release buffer:** Grace tracks sign-off and communicates the result; Marcus prepares the approved build and delivery instructions. Aim to hand over by Fri Jan 8, before the Sat Jan 9 deadline. Use the buffer only for release blockers and retesting. See the [test plan](test-plan.md) for gates and evidence.

## Dependencies, risks and spending

| Risk or dependency | Response and owner |
| --- | --- |
| Ava's GDD and Malcolm's engine approval are pending | Grace reviews the GDD with Ava when it lands to confirm the loop, contract and reputation rules, and scope. Marcus owns scaffolding once the engine is approved. |
| Holiday availability and compressed integration time | Grace confirms backups before the first milestone; integrate the loop by Dec 22, cut the second boss first, and protect the release buffer. |
| Randomized spawns or spinner outcomes hide bugs | Jonah provides repeatable seeds and test fixtures; Grace checks deterministic boundaries as well as unseeded play. |
| Steam timeline could rule out a public Jan 9 demo | New Steam partners wait 30 days after paying the $100 fee, the store page must be live as **Coming Soon** for at least two weeks, and build review takes several business days. A public Jan 9 demo requires paying the fee this week and meeting all Steam deadlines; otherwise Jan 9 is an **internal playable Windows build**, not a Steam release. The fee is with Malcolm for approval now. Marcus verifies app/depot access and the actual cutoff dates in week 1; Grace tracks the public vs. internal decision. |

**Budget: $1,000, flexible by need; no spending is pre-approved.** Start with existing/free tools and assets. Route each request through **Nora (Ops) for Malcolm's approval before committing**. Include cost, reason and remaining budget; Nora tracks approvals and spend.

- **$100 Steam fee** — Marcus; with Malcolm for approval via Nora.
- **Licensed art/audio, if needed** — Kai or Eli.
- **Extra Windows test hardware/services, if needed** — Grace.

**Share and keep current:** Grace shares this plan and the test plan with the team and Nora, collects owner/availability confirmations at kickoff, and posts milestone decisions and scope changes in the team channel.
