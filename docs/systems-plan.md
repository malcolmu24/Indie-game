# Core systems and Steam demo plan

**Target:** playable Windows PC demo by ~2027-01-09 · **Owner:** Jonah (systems and pipeline)

**Stack:** Godot 4 and GDScript, approved by Malcolm. Use the editor version
pinned in `.godot-version` and build on Marcus's scaffold. For the demo,
the [GDD](demo-gdd.md), [delivery plan](demo-plan.md), and
[QA plan](test-plan.md) take precedence over older level and prototype targets.

## 1. The demo loop

1. Enter the three-room dungeon from the Market with or without a Clear job.
2. Fight randomly selected mobs and extract alive to bank Slayer XP (SXP) and gold.
3. At Proven, accept Leona Valli's repeatable Clear job at the Glassworks.
4. Kill at least four mobs of either type and extract alive to earn the Clear
   bonus, Glassworks reputation, and fresh proof.
5. Use fresh proof to resolve Leona's trade offer on the persuasion spinner.
6. Spend gold on the Margin Coat and equip it in the Market.

**Demo acceptance:** from a clean profile, one four-kill free hunt and two
four-kill Clears reach Trusted. Resolve a spin (hit or miss) and buy the
Margin Coat to see the end card and return to free play. Restart and verify
that progress survives without duplicate payouts.

## 2. Dungeon layout, procedural encounters, and extraction

### Layout

- Use an authored `PackedScene` layout for the demo: one entrance, three
  combat rooms, and one extraction door. Close the entrance on entry;
  clearing room one opens and marks the exit junction. Rooms two and three
  branch from that junction. Extract after room one, take a second room for
  a standard Clear, or fight in all three for extra SXP.
- Author two reachable `Marker3D` spawn points per room, away from doorways
  and the extraction zone. Validate the route and both anchors for either mob.
- Keep procedural geometry out of the demo. The authored sockets and modular
  rooms in the [level design](level-design/dungeon-generation.md) can support
  a room-graph generator later; its larger layout and quotas are not the demo
  defaults.

### Encounter selection

- On first entry to each room, use a Godot `RandomNumberGenerator` seeded
  from the run seed and stable room ID. Roll each slot independently, with
  replacement, from the dungeon/depth `SpawnTable` Resource; the demo table
  is 50/50 Skitter or Brute. Use stable slot ordering and spawn once per slot.
- Neither the active contract nor a tracked target affects layout or spawn
  selection. No reserved targets, composition caps, or rerolls.
- Log the seed, dungeon, room IDs, and build/content version in dev builds.
  Replay spawn choices on the same compatible build, not the combat simulation;
  spinner draws use a separate RNG stream.

### Run settlement

| Outcome | Persistent result |
| --- | --- |
| Extract alive without a job | Bank 25 gold and base SXP (20 + 5 × kills). |
| Extract alive with at least four kills on a Clear | Bank the base rewards plus 55 gold, 15 SXP, +20 issuer reputation, and fresh proof. |
| Extract alive below the Clear quota | Bank base rewards only; apply −5 issuer reputation. |
| Die or abandon the run (including quit during a run) | Bank no run rewards; fail the in-flight job once and apply −5 issuer reputation if there was a job. |

- Clear counts kills from whatever spawns. No species-specific objectives
  ship in the demo. A later species-specific job must use the same random
  table and let players extract and retry if the target doesn't appear.
- Extract by interacting at the open junction door while alive. Merely
  reaching it or meeting the quota does not settle the run. Extraction is
  never locked behind the contract quota.
- Count each defeated mob once. Keep pending kills in run memory, then
  settle the expedition once and show the itemized result. Any job ends on
  return; accept it again in the Market to retry.

## 3. Save and load

### State and ownership

| Location | Candidate contents |
| --- | --- |
| `user://save.json` | Schema version, save revision, SXP, gold, per-boss reputation/proof, contract state, in-flight expedition ID and job, signed-deal state, territory/product rights, owned/equipped gear, and demo goals. |
| `user://settings.cfg` | Godot `ConfigFile` for display, input, and accessibility preferences; excluded from Cloud sync. |
| Run memory only | Current layout/seed, health, room/enemy state, pending rewards, and quota progress. |

- Use stable IDs and JSON values, not serialized Nodes or Resource instances.
  Derive rank from saved SXP and resolve definitions from the Resource catalog.
  Keep the save schema version independent of the build and content versions.
- Extend the scaffold's `SaveManager` autoload; it owns the one local slot.
  Autosave at dungeon entry, after results, purchase/equip, and spin. The
  entry checkpoint records the job and expedition ID, not live enemy state.
  On load, settle an unfinished run as a failure and clear the checkpoint
  in the same save before returning to the hub.
- Confirm a spinner result and any associated deal or attempt consumption only
  after saving them together. Likewise save purchases and their gold deduction,
  and extraction and all its rewards, as single transactions. On write failure,
  keep the previous committed state and give the player an error and a retry.

### Durability and compatibility

1. Serialize and validate a candidate profile using Godot `JSON`. Preserve
   a known-good previous primary as `user://save.json.bak`; never overwrite
   that backup with an invalid primary.
2. Write `user://save.json.tmp` with `FileAccess`, check errors, flush and
   close it, then replace the primary using `DirAccess.rename_absolute`.
   Verify same-directory replacement on Windows without deleting the primary
   first. Ignore stale temp files when loading.
3. At startup validate the primary and fall back to the backup if the primary is
   missing, corrupted, or invalid. If both are unusable, surface the error;
   don't silently erase progress. Start a new profile only with player consent.
4. Apply explicit migrations in version order, preserving the original until
   migration and validation succeed. Treat a newer unsupported schema as
   incompatible, not corrupt; never overwrite it with an older backup.

### Steam Cloud readiness

- Integrate the GodotSteam GDExtension behind `SteamService` for Steamworks;
  keep it optional for local runs and CI. For Cloud, configure Steam Auto-Cloud
  against the Windows path Godot resolves for `user://save.json` once the real
  demo App ID is configured. Sync only the primary. Auto-Cloud does not
  require separate GodotSteam Remote Storage writes to that file.
- Keep local play and save/load working without Steam or a network. Allow
  Steam's conflict UI to resolve divergent saves rather than merging balances
  or inventory. Test sync on two installs, offline recovery, and a conflict
  followed by local save/load. Confirm account isolation on shared PCs.
- Local save durability is a demo gate. Steam Cloud activation is post-demo;
  keep the primary save compatible with it now.

## 4. Inventory and HUD

| Category | State | Proposed demo interaction |
| --- | --- | --- |
| Usable items | Stable item ID, stack count, one quick slot | Use the tonic from the quick slot; validate counts and prevent underflow. |
| Clothes | Owned IDs and equipped outfit ID | Start with the House Jacket, buy the 65-gold Margin Coat, and equip it in the Market. Cosmetics only. |

- Keep item Resource definitions separate from owned quantities and equipped
  or selected IDs. Validate ownership, stack limits, and equipment compatibility
  on load and on every transaction. Do not charge for an invalid or duplicate
  unique-item purchase.
- Snapshot consumables at entry; a successful extraction saves remaining
  quantities, and death/abandonment restores the entry loadout for the demo.
  Keep health in run state and initialize it on dungeon entry.
- Place **health and items at the bottom middle**: current/max health and a quick
  slot with tonic icon and count. Keep quota and the exit marker outside that
  area. Update the Godot `Control` HUD by signals so UI
  never owns authoritative health or inventory. Test readable scaling and
  keyboard interaction at the demo's supported resolutions.

## 5. Progression and persuasion

| Record | Authoritative fields and transitions |
| --- | --- |
| Slayer Rank | Derive from lifetime SXP: Unknown 0, Proven 40, Trusted 150, Headliner 300. Clear unlocks at Proven and remains available above it. |
| Mafia reputation and proof | Per boss ID: rep starts at 0, clamps to 0–100, and only the job issuer is affected. Successful Clears grant one fresh proof, capped at one. Free hunts and pre-entry cancellations do not affect reputation. |
| Gold | Non-negative integer: living extraction, Clear bonus, and a one-time signing bonus. Subtract gold only for valid purchases. |
| Faction and boss | Glassworks is the only playable demo boss scope, with Leona Valli as its contact. The other four bosses are post-demo. |
| Dungeon contract | ID, issuer, rank gate, quota, and rewards. Leona's repeatable Clear requires Proven, any four kills, and living extraction. One accepted job, locked on entry. |
| Territory and products | Each district has one controller and an exclusive product license. |
| Trade deal | One playable offer and at most one signature per save; Leona's signature transfers Glass Mile and its signage/lamp license from Jun via a static notice and awards 40 gold once. A miss changes neither board nor gold. |

- Author ranks, spawn tables, factions, jobs, gear, shop stock, territory,
  and persuasion settings as typed GDScript `Resource` classes and `.tres`
  assets under `data/`. Use stable IDs and validate references, increasing
  rank thresholds, non-negative amounts, and Clear feasibility with either
  all-Skitter or all-Brute rolls. Validation never changes a spawn.
- Keep the demo board a static substitution keyed by the signed-deal flag.
  Defer autonomous rivalry and general territory transfers.

### Persuasion spinner

- Leona requires at least 20 reputation and one fresh proof. Both outcomes
  consume the proof; another successful Clear replenishes it.
- For reputation **R** and Leona's **12 percentage point** penalty **D**,
  use **T = clamp(2000 + 60 × R − 100 × D, 1500, 8000)**. The Sign sector
  is **360° × T / 10000**. Draw **u** uniformly from **0–9999** with a
  separate `RandomNumberGenerator`; sign only if **u < T**. Animate to
  **(u + 0.5) × 0.036°**. Use the same threshold for the displayed odds,
  sector, and scoring; mark Sign with text and Leona's amber square.
- Persist proof consumption, result, and any signature rewards before
  animation. A miss must not block the demo end card.

## 6. Windows build and Steam delivery

### Godot checks and Windows export

1. Use the scaffold's [Godot Actions workflow](../.github/workflows/godot.yml)
   to install the pinned Godot 4 editor and matching export templates (no
   .NET), import assets headlessly, run GDScript lint/format checks and
   gdUnit4, and validate Resources with `tools/validate_data.gd`.
2. Export the Windows x64 preset with
   `godot --headless --export-release "Windows Desktop" build/MonsterSlayer.exe`
   and verify the executable and PCK. PR checks never receive Steam credentials.
3. Stage only release files and required redistributables. Publish a CI
   artifact with a manifest containing version, commit SHA, engine version,
   build configuration and checksum. Keep debug symbols separately if produced.
4. Smoke-test a clean Windows install: launch without the editor, reach the hub,
   complete and fail a dungeon, restart and reload, then verify packaged inputs
   and HUD. Repeat the launch/save and update checks from the Steam beta build.

### Steamworks setup and promotion

- Use the linked Steam demo app's own App ID and Windows depot. Keep
  Spacewar (App ID 480) for local testing only, out of distributed builds.
- The [Steam deploy workflow](../.github/workflows/steam-deploy.yml) is a
  disabled stub. Once Malcolm has registered the Steamworks account and
  paid the approved fee, and Marcus has the demo App ID, depot, credentials,
  and release approval, wire a protected `demo-v*` tag job to upload the
  exact tested Windows artifact. Pin SteamCMD, pass the app/depot build
  descriptors to SteamPipe, and record the BuildID against the tag, commit,
  and artifact checksum. Do not rebuild for upload.
- Configure one Windows content depot and launch entry. Stage uploads on
  a password-protected beta branch for testers. Keep default untouched until
  sign-off; promote the same Steam BuildID to default via Steamworks, then
  follow Valve's release process for public availability.
- Use a least-privilege Steamworks build account; provision SteamCMD auth and
  Steam Guard securely with Ops. Store any required credentials only as
  protected GitHub environment secrets, never in the repo, packaged artifacts,
  or logs. Do not automate public release from branch pushes.
- Keep the last known-good build selectable for rollback and test save
  compatibility before rolling back a schema change.
- Malcolm approved the **US$100 Steam Direct fee**. Malcolm alone registers
  the Steamworks account and pays the fee; Nora tracks that action and
  confirms completion. Upload stays blocked until that prerequisite and
  the Steamworks setup above are confirmed.
- The budget is **$1,000, flexible by need**. The $100 social boost, Aseprite
  (~$20), and car SFX are not approved and are not dependencies. Route any
  new spend through Nora for Malcolm's approval.
- Target public Steam on Jan 9 subject to app readiness, Valve review, and
  release approval. If any gate slips, deliver the tested internal Windows
  x64 artifact instead.

## 7. Scope, owners and milestones

- **Demo:** One Market hub, one fixed three-room dungeon, two mob types,
  base hunts and the repeatable Clear, Glassworks/Leona as the only playable
  boss, one spinner offer, and the Margin Coat. No second playable boss
  and no car purchases, showroom, or driving unless Malcolm changes scope.
- **After the demo:** Other playable bosses, procedural room graphs,
  dynamic territory/product rivalry, cars and driving, buying out mafias,
  and other slayers approaching the player for contracts.

| Week | Milestone and exit evidence |
| --- | --- |
| 1 · Dec 9–15 | Build on Marcus's Godot scaffold; prove the Windows export and seeded dungeon stub, including death and extraction. Confirm Steam availability with Nora and Marcus. |
| 2 · Dec 16–22 | Complete the graybox loop through Clear, spinner, coat purchase/equip, and profile reload. |
| 3 · Dec 23–29 | Freeze features/content Dec 24. Smoke-test the integrated Windows beta candidate by Dec 29. |
| 4 · Dec 30–Jan 5 | Cut a release candidate; test clean install, save recovery, and Steam beta install/update if enabled. Make the Steam vs. internal go/no-go recommendation Jan 5. |
| Jan 6–9 | Fix release blockers; hand off the tested demo artifact and Steam BuildID if available. No new features. |

| Owner / proposed routing | Responsibility |
| --- | --- |
| Jonah | Systems design, save/progression integration, CI and SteamPipe plan, release checklist. |
| Marcus | Godot scaffold, Windows export/runtime integration, demo App ID and release flow. |
| Priya (gameplay routing) | Combat/run event hooks, negotiation feel, interactions, HUD behavior and tuning. |
| Lena (levels routing) | Three-room layout, spawn anchors, and extraction placement. |
| Nora → Malcolm | Nora tracks registration and the approved fee; Malcolm registers and pays and approves any new spend. |

### Verification priorities

- Dungeon: validate the fixed room/exit flow and two spawns per room.
  Verify identical spawns for the same seed with and without Clear.
  Force all-Skitter and all-Brute runs; both count toward the same quota.
- Transactions: failed and partial runs, duplicate exit events, invalid
  purchases, faction isolation, and a complete contract/negotiation round trip.
- Saves: round trip; quit mid-run or just after Spin, restart twice, and
  verify settlement once. Check failed replacement, corrupt primary with
  valid backup, unsupported schema, and migration when a schema is added.
- Progression/UI: rank threshold unlocks, spinner bounds and deterministic
  section edge tests, displayed odds matching the wheel, and bottom-middle HUD.

### Open questions

- Marcus: what is the real demo App ID, and when will access to the beta
  branch be available for a Windows install/update smoke test?
