# Four-week demo plan

**Dec 9, 2026–Jan 5, 2027 · Release buffer Jan 6–9 · Demo due Jan 9, 2027**

**Producer and QA:** Grace Kim · **Target:** Steam (Windows PC), 3D pixel art

## Demo scope

Deliver one complete loop from the [demo GDD](https://github.com/malcolmu24/Indie-game/pull/11): start in the Market, clear rooms in a fixed three-room dungeon, and extract alive to earn Slayer Rank and gold. Unlock Leona Valli's repeatable Clear job at Proven, earn reputation and fresh proof, and use the spinner to negotiate her trade deal. Higher reputation widens the Sign sector. A win posts the deal on a static board; a miss does not block the ending.

Each room spawns two mobs on first entry. Each spawn is an independent 50/50 draw between the two mob types, regardless of contract or player intent. Clear jobs count kills of either type, not specific species.

- **Must ship:** One Market hub, one replayable three-room dungeon with two mob types, one weapon and one tonic, four rank bands, one playable boss (Leona), one rank-gated Clear job, the spinner and static trade notice with one rival reaction, and one local save slot. Ship the starting House Jacket and one paid cosmetic (Margin Coat), with health and items bottom-middle. Death and a missed negotiation must be readable and recoverable.
- **Minimum path: 30–42 minutes.** One four-kill free hunt and two four-kill Clears reach Trusted; resolve a spin (hit or miss) and buy the Margin Coat to see the end card and return to free play. The 60–90 minute first-session target includes retries or optional progression.
- **Stretch:** Start Jun only if the full Leona loop passes and Grace confirms capacity. Cut Jun first if not integrated and tested by the Dec 24 freeze, then decorative hub dressing and portrait animation before touching must-ship scope.
- **Out of scope:** The other bosses beyond Jun, additional job types, simulated territory or product-rights transfers, extra shop inventory, cars or driving, mafia buyouts, and contracts from other slayers. Cars are post-demo, pending Malcolm's call.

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
| **3 · Dec 23–29** | **Dec 24: feature/content freeze; Dec 29: integrated beta smoke-tested** — Ava Chen | Kai and Sofia integrate the minimum art and animation pass; Eli Novak (Audio) supplies combat, extraction and spinner cues; Dante polishes boss and contract copy; Marcus packages a Windows beta; Grace runs smoke and triages blockers. Ava applies the stretch cut order at freeze; after freeze, accept only fixes and essential integration. |
| **4 · Dec 30–Jan 5** | **Jan 5: release candidate and go/no-go recommendation** — Grace Kim | Marcus packages the release candidate and, if the public Steam path remains viable, verifies the tagged upload to the demo beta branch; Priya and Jonah fix release-blocking gameplay, persistence and build defects; Lena verifies the dungeon and extraction after fixes; Grace leads clean-install, regression and performance tests and records the verdict; Ava checks the creative acceptance criteria. |

**Jan 6–9 release buffer:** Grace tracks sign-off and communicates the result; Marcus prepares the approved build and delivery instructions. Aim to hand over by Fri Jan 8, before the Sat Jan 9 deadline. Use the buffer only for release blockers and retesting. See the [test plan](test-plan.md) for gates and evidence.

## Dependencies, risks and spending

| Risk or dependency | Response and owner |
| --- | --- |
| Malcolm's engine approval is pending | Ava's GDD sets the demo scope and gameplay rules. Marcus owns scaffolding once Malcolm approves the engine. |
| Holiday availability and compressed integration time | Grace confirms backups before the first milestone; integrate the loop by Dec 22, cut Jun first at the Dec 24 freeze if not ready, and protect the release buffer. |
| Randomized spawns or spinner outcomes hide bugs | Jonah provides repeatable seeds and test fixtures; Grace checks deterministic boundaries as well as unseeded play. |
| Public Steam release is not approved and may miss Jan 9 | Default to an **internal playable Windows build**. A public Jan 9 demo requires Malcolm's release approval, paying the $100 fee this week (with Malcolm for approval), and meeting all Steam deadlines: 30 days after fee payment for new partners, at least two weeks of **Coming Soon** store visibility, and several business days for build review. Marcus verifies app/depot access and cutoff dates; Grace tracks the decision. |

**Planned spend: $0. Budget envelope: $1,000, flexible by need; no spending is pre-approved.** Start with existing/free tools and assets. Route each request through **Nora (Ops) for Malcolm's approval before committing**. Include cost, reason and remaining budget; Nora tracks approvals and spend.

- **$100 Steam fee** — Marcus; with Malcolm for approval via Nora.
- **Licensed art/audio, if needed** — Kai or Eli.
- **Extra Windows test hardware/services, if needed** — Grace.

**Share and keep current:** Grace shares this plan and the test plan with the team and Nora, collects owner/availability confirmations at kickoff, and posts milestone decisions and scope changes in the team channel.
