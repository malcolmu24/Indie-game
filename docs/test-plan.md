# Demo test plan

**Owner:** Grace Kim · **Target:** Steam / Windows x64 (pending Malcolm's engine approval) · **Release candidate:** Jan 5, 2027

**Scope:** The one-dungeon, one-faction loop in the [demo plan](demo-plan.md). Add coverage for a second boss only if it ships.

## Approach and system checks

Run deterministic gameplay checks on each integrated build where fixtures are available, then replay the full loop in the packaged Windows build. Use fixed seeds or forced outcomes to reproduce failures and unseeded runs to check normal play. Use Ava's GDD to lock gameplay expectations.

### Build and delivery checks — pending Malcolm's engine approval

- **Stack:** Godot 4 (pinned stable 4.x), statically typed GDScript, Windows x64.
- **Every PR:** Require GitHub Actions checks for headless import, `gdlint` / `gdformat`, gdUnit4 tests, data validation, and a Windows x64 export smoke build.
- **Nightly QA:** Every merge to `main` produces a Windows x64 build artifact. Run the packaged-build smoke test on each artifact and record the source commit and artifact ID.
- **Steam candidate:** With GodotSteam, a `demo-v*` tag uploads the candidate to the demo App ID's beta branch. QA verifies the tagged build from Steam; promote that beta build manually only after sign-off.

| Area | Checks and expected result | Owner |
| --- | --- | --- |
| Dungeon spawns | Mobs spawn randomly regardless of what the player is looking for. Holding the dungeon and other inputs fixed, compare spawn counts by mob type over the same set of seeds with no active contract and with an active contract. Vary the contract target through fixtures and verify the distribution is unchanged. Repeat a seed to verify reproducibility, and check that mobs respect spawn bounds and do not obstruct the only route to extraction. | Lena Okafor / Jonah Brooks |
| Combat, death and extraction | Cover damage, kills, health depletion and extraction; verify kills alone do not pay rank or contract rewards when a player dies. Check the dead player cannot extract and a new run can start. | Priya Nair |
| Slayer Rank and contracts | Test immediately below and at the unlock threshold. Accept a contract; verify wrong mobs, incomplete objectives and death do not complete it. Extract alive after meeting the objective and check gold and the correct faction's reputation are awarded once. Repeat a valid contract and verify it can award again. | Priya Nair |
| Reputation and spinner odds | Use low/high reputation fixtures for the same faction. Inspect the rendered target arc and outcome mapping: a larger arc must create a proportionally larger winning interval, not just change the art. Check angles on either side of boundaries and at wraparound using the agreed tie rule. If another faction ships, verify its contracts do not change this boss's spinner. | Jonah Brooks / Grace Kim |
| Persuasion outcomes | Force a landing in the required colored section and a landing outside it. Only a win secures the trade contract; both results are unambiguous. Check repeat input cannot resolve or grant the same deal twice. | Priya Nair / Grace Kim |
| Gold and clothing shop | Buy an item with sufficient and exactly sufficient gold; debit once and verify the item is owned. Reject an unaffordable purchase without changing the balance or inventory. | Priya Nair |
| HUD | Confirm health and items stay bottom-middle and readable at 1280×720 and 1920×1080, update on damage and inventory changes, and do not obstruct essential prompts. | Sofia Marquez / Grace Kim |
| Save/load | Quit and relaunch after a completed contract and a purchase; verify rank, gold, faction reputation, trade-contract result and clothing ownership at the agreed checkpoints. Verify loading cannot duplicate a payout. Mid-run saves are not required for the demo. | Jonah Brooks |
| Windows and Steam delivery | Clean-install the Windows x64 artifact on a test PC without development tools. Check launch, input, audio, exit and relaunch. For a public candidate, install and launch the tagged build from the demo App ID's beta branch on an authorized Steam test account; record the tag and build/depot ID. | Marcus Reyes / Grace Kim |
| Performance | **Provisional:** On the reference Windows PC Marcus and Grace agree in week 1, record specs and settings. Measure a packaged 1080p run including the busiest encounter: target ≥60 FPS average and ≥30 FPS 1% low, with no crash or sustained input stalls. Record results and confirm thresholds before beta. | Marcus Reyes / Grace Kim |

## Smoke test for every packaged build

Record build ID, Windows version, hardware, seed (if used), tester, and pass/fail:

1. Launch on a fresh profile; verify the bottom-middle HUD, input and audio.
2. Enter the dungeon, kill mobs, extract alive, and verify rank progress. Reach the unlock threshold through play or start the contract check from the agreed fixture.
3. Accept and complete a contract; verify gold and faction reputation. Land on the required color and confirm the trade deal.
4. Buy clothing, then quit and relaunch to verify progress persists.
5. Start another run, die before extraction, and verify no success rewards are granted. Report failures before promoting the build.

## Defect triage

Log build ID, severity, owner, repro steps/seed, expected vs. actual, and evidence (logs or capture). Grace triages new issues each working day and escalates Sev 1 immediately to Marcus and the system owner. The owner supplies a fix build; Grace or a backup reproduces the original case, retests the fix and reruns affected smoke steps before closing.

| Severity | Meaning |
| --- | --- |
| **Sev 1 — Blocker** | Cannot install or launch, repeatable crash, lost progress, or core loop cannot be completed. |
| **Sev 2 — Major** | A core mechanic is wrong or unreliable, e.g. incorrect contract rewards, incorrect spinner odds, or unreadable HUD obscures required information. |
| **Sev 3 — Minor** | Localized defect with a workaround or no material effect on completion. |
| **Sev 4 — Polish** | Cosmetic or copy issue that does not impair play. |

## Release gates

- **Enter release-candidate testing:** Scope locked; all must-ship systems present; exact Windows x64 artifact and install instructions available; reference machine confirmed; smoke passes and fixtures cover unlock, reputation and spinner outcomes. For a public candidate, confirm access to the Steam demo beta branch.
- **Exit / go:** Smoke and all must-ship checks pass on the exact release candidate, including clean install; performance meets the agreed targets; zero open Sev 1 or Sev 2 defects. For public release, verify the tagged Steam beta build and confirm Steam timing and review requirements before manual promotion. If the Steam timeline rules out public release, hand off the tested Windows x64 artifact as the Jan 9 internal playable build; do not promote it publicly. Document remaining Sev 3/4 defects and any scope cuts. Grace records the tested build and evidence and issues the go/no-go recommendation; Marcus confirms delivery readiness and Ava confirms creative acceptance.
