# Demo test plan

**Owner:** Grace Kim · **Target:** Public Steam demo Jan 9, 2027 (Windows x64) · **Fallback:** Internal Windows x64 build · **Release candidate:** Jan 5

**Scope:** The three-room dungeon and the arc of Leona Valli, the demo's only playable boss, in the [demo plan](demo-plan.md) and [Ava's demo GDD](https://github.com/malcolmu24/Indie-game/pull/11). She is the Italian boss of Glassworks (tailored outerwear) and negotiates at the Kiln Office in Glassworks. Jun is cut. The demo shop is clothing only; cars are confirmed post-demo.

## Approach and system checks

Run deterministic gameplay checks on each integrated build where fixtures are available, then replay the full loop in the packaged Windows build. Use fixed seeds or forced outcomes to reproduce failures and unseeded runs to check normal play.

### Build and delivery checks

- **Approved stack:** Godot 4 (pinned stable 4.x), statically typed GDScript, Windows x64.
- **Week 1 dependency:** Marcus's scaffold PR (CI, folder layout and autoloads) is in progress. By the Dec 15 milestone, verify the per-PR gates and the Windows x64 artifact on merge to `main`.
- **Every PR:** Require GitHub Actions checks for headless import, `gdlint` / `gdformat`, gdUnit4 tests, data validation, and a Windows x64 export smoke build.
- **Nightly QA:** Every merge to `main` produces a Windows x64 build artifact. Run the packaged-build smoke test on each artifact and record the source commit and artifact ID.
- **Steam candidate:** With GodotSteam, a `demo-v*` tag uploads the candidate to the demo App ID's beta branch. The App ID is pending from Marcus. Grace verifies the tagged build from Steam; Marcus promotes it manually only after sign-off and public-release approval.

| Area | Checks and expected result | Owner |
| --- | --- | --- |
| Room flow and spawns | Verify the entrance closes and clearing room 1 opens and marks the exit junction; rooms 2 and 3 branch from it. Cover a two-kill bail, a four-kill Clear and a six-kill run. Check two mobs spawn only on first entry, stay in their room, and cannot reroll on re-entry. Check independent 50/50 draws with replacement across seeds; replay identical seeds with and without Clear or changed rank, reputation or quota, and verify identical draws. Use all-skitter and all-brute fixtures to verify either type counts toward Clear. | Lena Okafor / Jonah Brooks |
| Combat, death and extraction | Check 100 starting HP, one tonic healing 35 up to max, 30-damage sword hits, skitter/brute HP of 60/90, telegraphed hits of 15/25, and dodge invulnerability with a one-second cooldown. Extract by interacting alive; death even after four kills discards unbanked gold/SXP but keeps banked progress. Results separate extraction from job rewards. | Priya Nair |
| Slayer Rank and contracts | Test 39/40, 149/150 and 299/300 lifetime SXP. Verify living extraction banks 20 + 5 SXP per kill and 25 gold; Clear adds 15 SXP and 55 gold once for at least four kills and extraction. Check three-kill extraction gets only base rewards, and death gets none. Only one job may be accepted/cancelled in the Market; lock it inside, clear it on return, and verify a fresh acceptance is required. Clear unlocks at Proven for the next pick; no new job templates at Trusted or Headliner. | Priya Nair |
| Reputation and proof | Reputation with Leona Valli starts at 0, rises by 20 on success or falls by 5 on a short extraction or death, clamped to 0–100. Free hunts/cancellations do not change it. Success grants one fresh proof even at capped reputation; it never stacks, and failed jobs preserve existing proof. Spin requires at least 20 reputation and one issuer proof; preview and backing out are free; either outcome consumes proof and another successful job replenishes it. | Jonah Brooks / Grace Kim |
| Spinner odds and outcomes | Verify `P = clamp(20 + 0.6 × R − D, 15, 80)` percent, the Sign arc spans `3.6 × P` degrees, and Leona Valli applies a visible 12-point penalty (20% at 20 rep, 44% at 60). Cover both clamp endpoints with fixtures. For `T = clamp(2000 + 60 × R − 100 × D, 1500, 8000)`, inject draws at `T−1` (Sign) and `T` (No Deal), and check the wheel lands in the corresponding bin. Check run and spinner RNG are separate and reduced motion preserves the outcome. A signature awards 40 gold once and posts the signed terms for Leona Valli on the static board with one rival reaction; no unrelated rights change. A miss changes neither board, gold nor rep. | Priya Nair / Grace Kim |
| Gold and clothing shop | Buy and equip the cosmetic-only Margin Coat with exactly 65 gold, reject a purchase at 64, and verify no duplicate charge. Confirm the House Jacket is free and no car purchase or driving UI is present. | Priya Nair |
| Third-person character and creator | On a fresh profile, confirm the creator's options are easy to find and apply, and each choice is visible on the human-like slayer in third-person play. Save, reload and restart; verify the chosen appearance and equipped outfit persist. Swap the House Jacket and shop-bought Margin Coat in the Market; verify each uses the intended clothing slots and does not visibly clip or break idle, movement, attack or dodge animations. Check camera-relative movement, orbit and combat/interact controls at doorways and tight corners; the slayer and monster tells should remain visible, and the bottom-middle HUD readable while moving the camera. | Grace Kim / Priya Nair / Sofia Marquez / Jonah Brooks |
| HUD | Confirm health bar, HP number and tonic slot stay bottom-middle at 1280×720 and 1920×1080; quota and exit marker are visible elsewhere. Check rank/gold/rep appear on results and board, and Sign/No Deal and other results do not rely on color alone. | Sofia Marquez / Grace Kim |
| Save/load | Check the one local autosave slot at entry, results, purchase/equip and spin. Quit in the dungeon: return to the hub and apply the job failure only once without banking rewards. Quit mid-spin: reload the committed outcome and consumed proof with no reroll. Verify saved SXP-derived rank, wallet, gear, rep/proof, signed deal and demo goals persist without duplicate payouts. | Jonah Brooks |
| Minimum path | Time a first-time playtest from the Market to the end card: one four-kill free hunt, two four-kill Clears, resolve one spin and buy the coat. Verify Trusted at exactly 150 SXP, 185 gold before purchase/signing bonus, and a 30–42 minute minimum path including hub visits. Cover both spin outcomes: neither a miss nor skipping optional rooms/runs beyond the quota blocks the ending, and free play remains available afterward. | Grace Kim |
| Windows and Steam delivery | Clean-install the Windows x64 artifact on a test PC without development tools. Check launch, input, audio, exit and relaunch. For a public candidate, install and launch the tagged build from the demo App ID's beta branch on an authorized Steam test account; record the tag and build/depot ID. | Marcus Reyes / Grace Kim |
| Performance | **Provisional:** On the reference Windows PC Marcus and Grace agree in week 1, record specs and settings. Measure a packaged 1080p run including the busiest encounter: target ≥60 FPS average and ≥30 FPS 1% low, with no crash or sustained input stalls. Record results and confirm thresholds before beta. | Marcus Reyes / Grace Kim |

## Smoke test for every packaged build

Record build ID, Windows version, hardware, seed (if used), tester, and pass/fail:

1. Launch on a fresh profile; verify the bottom-middle HUD, input and audio.
2. Complete a four-kill free hunt and verify 40 SXP unlocks Leona Valli's Clear job. Use the agreed fixture for the next checks if needed.
3. Complete two four-kill Clears; verify Trusted, gold, reputation and fresh proof. At the Kiln Office in Glassworks, resolve a spin with Leona Valli and confirm its result.
4. Buy and equip the Margin Coat; verify the end card and return to free play. Quit and relaunch to verify progress persists.
5. Start another run, die before extraction, and verify no success rewards are granted. Report failures before promoting the build.

On the same smoke run, apply a creator option before entering the dungeon, verify it in third-person play, and check both the option and equipped coat after relaunch.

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
- **Exit / go (Jan 5):** Smoke and all must-ship checks pass on the exact release candidate, including clean install and minimum-path timing; performance meets the agreed targets; zero open Sev 1 or Sev 2 defects. Document remaining Sev 3/4 defects and any scope cuts. Grace records the tested build and evidence and issues the go/no-go recommendation; Marcus confirms delivery readiness and Ava confirms creative acceptance.
- **Steam readiness:** The $100 fee was paid Dec 9 around 2 p.m. ET; the 30-day wait is expected to end ~Jan 8 (approx.). At the Dec 15 checkpoint, Grace checks feasibility with Marcus. Marcus reports the App ID when it arrives and then drafts the store page with Dante (copy) and Kai (capsule art). For Jan 9, verify the **Coming Soon** page goes live by ~Dec 26 (approx.) with a full two weeks of visibility, and confirm Marcus submits the build for review ~Dec 30–Jan 2 (approx.), allowing several business days and accounting for holiday delays.
- **Public vs. internal (Jan 5):** Grace makes the go/no-go recommendation using QA evidence and Steam status from Marcus. If Steam gates slip and Jan 9 is no longer viable, hand off the tested internal Windows x64 artifact. Before manually promoting on the Jan 9 target, Marcus must confirm the wait has ended, build review has passed, the page has been visible for two weeks, the tagged beta build passed QA, and Malcolm approved public release. If any gate slips after Jan 5, use the internal fallback.
