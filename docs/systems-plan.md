# Core systems and Steam demo plan

**Target:** playable Windows PC demo by ~2027-01-09 · **Owner:** Jonah (systems and pipeline)

This is an engine-agnostic design, not an implementation. Marcus picks the engine before
any game code, engine project files, or build workflows are written. Numbers and
demo cuts below are proposed defaults, not changes to Malcolm's game brief.

## 1. The demo loop

1. Enter a dungeon with or without an active contract.
2. Fight randomly selected mobs and extract alive to earn Slayer Rank progress.
3. Use rank to unlock mafia contracts. Accept one before entering the dungeon.
4. Meet the contract objective and extract alive to earn gold and reputation with
   the issuing mafia.
5. Negotiate a trade contract with a boss using the persuasion spinner.
6. Spend gold on clothes or a drivable car.

**Demo acceptance:** starting from a clean profile, a player can complete the
loop through a first trade deal, buy and equip clothing, buy and drive a car in a
small hub area, then exit and reload with their progress intact. A failed run
must not pay out progression.

## 2. Procedural dungeon and extraction

### Generation

- Build a connected graph from authored 3D room templates with tagged sockets
  and spawn markers rather than generating arbitrary geometry. The demo uses one
  dungeon theme and a small pool of reusable entrance, encounter, and exit rooms.
- Create an entrance-to-exit critical path, then attach optional encounter
  branches within a run's room budget. Use room/connection rules to prevent
  overlaps, mismatched doors, and paths that require unavailable movement abilities.
- Validate entrance-to-exit reachability, usable spawn points, and contract
  feasibility before accepting the layout. Try a bounded number of candidates;
  fall back to a known valid layout if those fail. If even the fallback cannot
  support the active contract, return the player to the hub without consuming it.
- Derive separate layout and encounter RNG streams from the run seed. Iterate
  over candidate rooms, mob definitions, and spawn markers in stable ID order.
  This avoids changing encounter rolls when unrelated systems consume randomness.
- In dev builds record the seed, generator/content versions and active
  contract ID in diagnostics. Replays are only expected to reproduce procedural
  choices on the same compatible build and inputs, not combat simulation.

### Encounter selection

- Use non-negative weights in room/biome spawn tables; apply eligibility tags,
  room capacity, and a difficulty budget before sampling. Keep spawn markers
  away from the entrance and extraction zone.
- Proposed reading of “whatever the player is looking for”: when a kill
  contract is active, upweight its target among eligible mobs but keep other
  mobs in the mix. Contract-free runs use baseline weights.
- Weights alone cannot guarantee a feasible objective. Reserve enough eligible
  target spawns to meet the contract quota, place them in reachable rooms, and
  fill remaining slots randomly. Treat the guarantee and the meaning of
  “looking for” (active contract vs. a manually tracked target) as open design
  questions.
- Generate encounters once on entry; activate them as rooms are entered. Enemies
  do not endlessly respawn so the same kill cannot farm rank or contract credit.

### Run settlement

| Outcome | Persistent result |
| --- | --- |
| Extract alive with credited kills | Bank rank progress for those kills. |
| Extract alive and meet the accepted contract quota | Also complete the contract and bank its gold and faction reputation. |
| Extract alive short of the quota | Bank rank only; keep the accepted contract available for another run. |
| Die or abandon the run (including quit during a run) | Discard unbanked rewards and restart in the hub. |

- For the demo, extraction is a deliberate interaction at a reachable exit;
  merely visiting the exit or clearing the quota never settles the run. Do not
  lock extraction behind the quota. Show progress toward the objective and
  distinguish banked rewards from pending ones.
- Track kills and contract progress in run memory only. Latch the terminal
  outcome once: a dead player cannot extract, and repeated exit events cannot
  trigger duplicate rewards. Save the new hub state before confirming settlement.

## 3. Save and load

### State and ownership

| Location | Candidate contents |
| --- | --- |
| Versioned local profile | Schema version, save revision, rank XP, faction reputation, gold, contract states, signed deals, territory/product rights, owned items/clothes/cars, equipped IDs, and hub resume point. |
| Local settings | Display, input, and accessibility preferences; keep device-specific settings outside Cloud sync. |
| Run memory only | Current layout/seed, health, room/enemy state, pending rewards, and quota progress. |

- Use stable IDs and basic serialized values, not references to engine objects.
  Derive rank tier from saved XP and resolve definitions from the content
  catalog. Keep a schema version independent of the build and content versions.
- One profile slot for the demo with one writer. Save at extraction settlement
  and durable hub transactions (e.g. contract accept, purchase, equip, and
  negotiation result); never rely on a quit callback as the only save point.
- Confirm a spinner result and any associated deal or attempt consumption only
  after saving them together. Likewise save purchases and their gold deduction,
  and extraction and all its rewards, as single transactions. On write failure,
  keep the previous committed state and give the player an error and a retry.

### Durability and compatibility

1. Serialize and validate a candidate profile. Preserve a known-good previous
   save as a backup; never replace that backup with an invalid primary.
2. Write the candidate to a temporary file in the same directory, flush and
   close it, and replace the primary using the platform's atomic replace
   operation. Do not delete the primary first. Clear stale temp files separately.
3. At startup validate the primary and fall back to the backup if the primary is
   missing, corrupted, or invalid. If both are unusable, surface the error;
   don't silently erase progress. Start a new profile only with player consent.
4. Apply explicit migrations in version order, preserving the original until
   migration and validation succeed. Treat a newer unsupported schema as
   incompatible, not corrupt; never overwrite it with an older backup.

### Steam Cloud readiness

- Use a stable user-writable profile directory, independent of the install
  folder. Once the AppID and paths are known, configure Steam Auto-Cloud to
  sync only the canonical profile, not temp files, backups, or device settings.
- Keep local play and save/load working without Steam or a network. Allow
  Steam's conflict UI to resolve divergent saves rather than merging balances
  or inventory. Test sync on two installs, offline recovery, and a conflict
  followed by local save/load. Confirm account isolation on shared PCs.
- Local save durability is a demo gate. Cloud activation depends on Steamworks
  setup and validation; defer activation if it would threaten the demo date.

## 4. Inventory and HUD

| Category | State | Proposed demo interaction |
| --- | --- | --- |
| Usable items | Stable item ID, stack count, quick-slot assignments | Use one item type from a quick slot; validate counts and prevent underflow. |
| Clothes | Owned IDs and equipped ID per supported slot | Buy and equip a cosmetic piece in the hub; no stats or set bonuses. |
| Cars | Owned IDs and selected car ID | Buy one car and drive it in a bounded hub test area; no dungeon driving. |

- Keep immutable item definitions separate from owned quantities and equipped
  or selected IDs. Validate ownership, stack limits, and equipment compatibility
  on load and on every transaction. Do not charge for an invalid or duplicate
  unique-item purchase.
- Snapshot consumables at entry; a successful extraction saves remaining
  quantities, and death/abandonment restores the entry loadout for the demo.
  Keep health in run state and initialize it on dungeon entry.
- Place **health and items at the bottom middle**: current/max health and quick
  slots with item icon, count, and selection. Update from state changes so UI
  never owns authoritative health or inventory. Test readable scaling and
  keyboard interaction at the demo's supported resolutions.

## 5. Progression and persuasion

| Record | Authoritative fields and transitions |
| --- | --- |
| Slayer Rank | Non-negative XP awarded for extracted kills; a threshold table derives the rank tier used to gate contract availability. |
| Mafia reputation | Integer per faction ID, initially zero. A completed contract changes only its issuer's value; proposed range: 0–100. |
| Gold | Non-negative integer awarded by completed contracts; subtract shop prices only on valid purchases. |
| Faction and boss | Five factions/bosses from distinct countries, with stable IDs; boss-specific negotiation profiles differentiate difficulty. |
| Dungeon contract | ID, issuer, minimum rank, target mob, quota, and rewards. Eligibility is derived from rank; persistence tracks accepted/completed status. One active contract per demo profile. |
| Territory and products | Each territory has one controlling faction and a catalog of the distinct products its owner has the right to sell. |
| Trade deal | ID, boss, territory/product in scope, and status. Validate the boss still controls the right before negotiation; do not confuse a trade deal with a dungeon contract. |

- Define ranks, factions, contract targets/rewards, items, prices, territories,
  products, and spinner tunables in engine-neutral tables with stable keys.
  Validate IDs, foreign keys, monotonic rank thresholds, reward/price bounds,
  and feasible quotas for every launchable contract.
- Model faction rivalry as a territory-control change that transfers the
  corresponding product rights, with existing deals tied to their original
  parties. Keep demo ownership static; settle how signed deals behave after a
  transfer before enabling dynamic rivalry.

### Spinner default

- For the selected boss, use **p = min(0.85, base + 0.60 × rep / 100)**, with
  reputation clamped to 0–100 and a tunable boss-specific base (start at 0.20
  for the first boss). At rep 0/50/100 that boss has 20%/50%/80% odds.
- Give the marked success section an angular width of **360° × p**. Choose
  a uniform landing angle once per attempt and animate to that result; use
  the same section boundaries for visuals and evaluation. Mark the target
  with a symbol or label as well as color.
- A proposed retry rule is one attempt per completed contract with that boss
  (spend one attempt on either result; earned attempts can be saved). Track
  earned/spent attempts in the profile. Give testers enough available work
  for at least one retry and tune demo pacing against the first deal.

## 6. Windows build and Steam delivery

### CI after Marcus's decision

1. Pin the editor, build tools, export/runtime dependencies, and runner OS.
   Run headless checks and a Windows x64 build in GitHub Actions; PR jobs may
   validate/build but never receive Steam credentials.
2. Stage only release files and required redistributables. Publish a CI
   artifact with a manifest containing version, commit SHA, engine version,
   build configuration and checksum. Keep debug symbols separately if produced.
3. Smoke-test a clean Windows install: launch without the editor, reach the hub,
   complete and fail a dungeon, restart and reload, then verify packaged inputs
   and HUD. Repeat the launch/save and update checks from the Steam beta build.
4. Upload that exact tested artifact in a protected, manually triggered
   publishing job. Pin/distribute SteamCMD, run SteamPipe with the app/depot
   build descriptors, and record the resulting Steam BuildID alongside the
   version and commit SHA. No rebuild just for upload.

| Marcus's choice | Engine-specific follow-up |
| --- | --- |
| Godot | Pin Godot and matching export templates; validate a headless Windows release export and packaged dependencies. Evaluate a Windows runner if native integrations require it. |
| Unity | Pin Unity editor and Windows build-support modules; confirm CI licensing/activation with Ops and use a batch-mode Windows x64 player build. |

### Steamworks setup and promotion

- Decide whether the release is a Steam demo app linked to the base game.
  For a standalone Steam demo listing, use the demo's own AppID and Windows
  depot, not the parent game's default branch. Until Steam access exists,
  deliver an internal Windows CI artifact for playtesting.
- Configure one Windows content depot and a launch entry. Stage uploads on
  a password-protected beta branch for testers. Keep default untouched until
  sign-off; promote the same Steam BuildID to default via Steamworks, then
  follow Valve's release process for public availability.
- Use a least-privilege Steamworks build account; provision SteamCMD auth and
  Steam Guard securely with Ops. Store any required credentials only as
  protected GitHub environment secrets, never in the repo, packaged artifacts,
  or logs. Do not automate public release from branch pushes.
- Tag release candidates (e.g. `v0.1.0-demo.1`) and log version → commit →
  Steam BuildID. Keep the last known-good build selectable for rollback and
  test save compatibility before rolling back a schema change.
- Budget is **$1,000, flexible by need**. Route every spend through **Nora
  (Ops)** for **Malcolm's approval**, including the Steam Direct **US$100 per
  applicable product** fee and any paid CI, licenses, or assets. Confirm
  onboarding, app setup, review, and applicable Steam waiting periods with
  Nora in week 1; a playable demo build is the deadline even if public release
  eligibility lands later.

## 7. Scope, owners and milestones

- **Demo proposal:** one dungeon theme, a small set of room/mob definitions,
  baseline and contract runs, one full negotiation path, and a small hub
  with clothing and a drivable car. Represent all five factions in data;
  one playable boss deal is the vertical slice, not five finished quest lines.
- **After the demo:** full paths for all five bosses, dynamic territory/product
  rivalry, buying out mafias, and other slayers approaching the player for
  contracts. Expand dungeons, cosmetics and drivable areas after the core
  loop proves itself.

| Week | Milestone and exit evidence |
| --- | --- |
| 1 · Dec 9–15 | Marcus selects engine; settle demo content/interfaces; establish a clean Windows export and start Steam onboarding and approval routing. If engine selection slips, continue design and content planning without writing code. |
| 2 · Dec 16–22 | Play a seeded dungeon from entrance to exit or death; test layout validity, visible HUD and kill/rank settlement. |
| 3 · Dec 23–29 | Complete the contract-to-spinner loop, buy/equip clothes and drive a car, and reload the resulting profile. Produce a versioned Windows CI artifact. |
| 4 · Dec 30–Jan 5 | Cut a release candidate; test clean install, save recovery, and Steam beta install/update/sync where access permits. |
| Jan 6–9 | Fix release blockers; hand off the tested demo artifact and Steam BuildID if available. No new features. |

| Owner / proposed routing | Responsibility |
| --- | --- |
| Jonah | Systems design, save/progression integration, CI and SteamPipe plan, release checklist. |
| Marcus | Engine selection and export/runtime integration decisions. |
| Priya (gameplay routing) | Combat/run event hooks, negotiation feel, interactions, HUD behavior and tuning. |
| Lena (levels routing) | Modular rooms, marker/socket conventions, extraction placement and bounded driving area. |
| Nora → Malcolm | Ops routes access and spending needs; Malcolm approves all spending and scope decisions. |

### Verification priorities

- Generation: deterministic seeds, valid connectivity and reachable quotas
  over a batch of seeds; force invalid generation and check the fallback.
- Transactions: failed and partial runs, duplicate exit events, invalid
  purchases, faction isolation, and a complete contract/negotiation round trip.
- Saves: round trip; simulate failure before replace, corrupt primary with
  valid backup, unsupported schema, and migration when a new schema is added.
- Progression/UI: rank threshold unlocks, spinner bounds and deterministic
  section edge tests, displayed odds matching the wheel, and bottom-middle HUD.

### Open questions

- Marcus: which engine/version and Windows export/runtime dependencies?
- Gameplay: does “looking for” mean an active contract, a tracked target, or
  something else? Should encounter generation guarantee the contract quota?
- Scope: is one negotiable boss with data for the other four enough for the
  demo, and which car/clothing and faction content are approved for the slice?
- Design: do retries require fresh completed contracts? What happens to trade
  deals when a boss loses territory after the demo?
- Release: is the deadline internal delivery or public Steam availability?
  Who owns the Steamworks app/branch access, and which AppID should Cloud use?
