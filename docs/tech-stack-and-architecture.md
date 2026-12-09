# Tech Stack & Architecture — Monster Slayer / Mafia Demo

## 1. Engine pick: Godot 4 (4.7.2-stable, pinned) with GDScript

**Why:** Godot is free (MIT, no fees, no royalties, no seat licenses), and it is the best fit for a team of 10 Devin Bots working through git and the command line. Scenes (`.tscn`) and data (`.tres`) are plain text, so every bot can read, write, diff and review game content in PRs without a GUI editor; the editor runs headless for tests and exports in CI with no license activation. 3D pixel art (low-res render target + nearest-neighbor upscale + texel-snapped camera + outline/toon shaders) is a well-trodden Godot technique, the engine is small and fast to iterate in, and Steam integration is covered by the free, MIT-licensed GodotSteam extension. For a 4-week, $1,000 demo, it gives the most control at zero engine cost.

**Runner-up: Unity 6 (Personal, free under its revenue cap).** It has the bigger asset store, more tutorials and mature tooling (Steamworks.NET, GameCI). Not picked because: scene/prefab YAML is hard for bots to edit and merge safely, CI needs a Unity license activated in the runner, the editor is heavy for headless agent work, and the company's pricing history (2023 runtime-fee episode, later cancelled) is a long-term risk. **Unreal 5** was ruled out: overkill for pixel art, Blueprints are binary (not diffable), heavy builds, and a 5% royalty above $1M gross.

Malcolm approved Godot and confirmed the $100 Steam fee was paid. The real App ID is pending; App ID 480 stays local for testing. Target an internal Windows x64 build by ~2027-01-09 unless the Steam release gates clear. See the [scaffold quickstart](scaffold-quickstart.md).

## 2. Costs to approve (every item needs Malcolm's sign-off via Nora)

| Item | Cost | Needed? | Notes |
|---|---|---|---|
| Godot engine + export templates | $0 | Yes | MIT. |
| GodotSteam (GDExtension) | $0 | Yes | MIT. |
| **Steamworks app credit fee** | **$100** (per app) | **Paid** | Recoupable at $1,000 gross. The demo uses a separate App ID under the base game at no extra fee. The first public release still depends on receiving the real App ID, the 30-day wait for new partners, store and build reviews, and account onboarding. |
| Blender | $0 | Yes | Low-poly models, rigs, animation. |
| Aseprite | $19.99 (one-time) | Optional | Pixel textures/palettes. Free fallbacks: LibreSprite, or building Aseprite from source. |
| GitHub (private repo, Actions) | $0 on Free plan | Yes | 2,000 Actions min/month on private repos; Windows export runs on Linux runners, so this should be enough. |
| Git LFS overage | $0.07/GiB storage per month; $0.0875/GiB download bandwidth | Only if needed | Verify included quota and get approval before enabling paid overage. |
| Audio tools | $0 | Yes | Godot built-in audio buses; Audacity/LMMS/sfxr-style tools. FMOD/Wwise not needed for the demo. |
| Paid asset packs | $0 planned | Optional | Only if a pack saves days (e.g. low-poly mob models); quote per pack for approval. Suggested cap: $200 of the $1,000. |

**Paid: $100** for the Steam app credit. The scaffold’s Silkscreen pixel font is $0 (SIL OFL).

## 3. Stack

- **Engine:** Godot 4.x stable, exact version pinned in `project.godot` + `.godot-version`; upgrade only by PR.
- **Language:** GDScript with static typing everywhere. No C# (needs the separate .NET build and complicates CI/export for little demo-scale gain).
- **Physics:** Built-in Jolt for combat; investigate `VehicleBody3D` for arcade cars after the demo.
- **Free addons:** gdUnit4 is fetched at a pinned revision under `addons/`. Add GodotSteam and Dialogue Manager in separate PRs as needed; Phantom Camera is optional.
- **Tools:** Blender → glTF (`.glb`) import; Aseprite/LibreSprite for textures; gdtoolkit (`gdformat`, `gdlint`) for code style.
- **Repo:** GitHub `malcolmu24/indie-game`, Git LFS for `*.glb, *.png, *.wav, *.ogg, *.blend, *.aseprite`.
- **Target:** Windows x64 (Steam). Linux/Steam Deck export is near-free later.

## 4. 3D pixel-art rendering pipeline

1. Game world renders into a `SubViewport` at low resolution (e.g. 640×360), displayed full-screen with nearest-neighbor scaling (integer scale where possible).
2. **Orthographic** camera at a fixed isometric-style angle; camera position snapped to the texel grid each frame (render with sub-texel offset to avoid jitter). Ortho keeps pixels stable and simplifies everything for the demo.
3. Low-poly models with small palette textures, `filter_nearest` on all textures, no mipmaps.
4. Post-process shader: depth/normal edge outlines + toon (stepped) lighting + optional palette quantize.
5. UI renders outside the world SubViewport. The HUD and spinner use the 640×360 virtual grid in a CanvasLayer and share the world’s centered integer scale; the scaffold uses Silkscreen at 8 logical pixels. Only presentation is snapped.

Owner: Sofia (tech art) builds this in week 1 as `scenes/render/PixelViewport.tscn`; everyone else just drops 3D scenes in.

## 5. Project architecture

### 5.1 Folder layout

```
indie-game/
  project.godot
  .godot-version
  addons/                 # fetched gdUnit4; future third-party integrations
  assets/                 # raw-ish imported assets (LFS)
    models/  textures/  audio/{music,sfx}/  fonts/  shaders/
  data/                   # designer-editable Resources (.tres), no code
    mobs/  contracts/  factions/  territories/  items/  cars/  clothes/  dungeons/  progression/  dialogue/
  src/
    autoload/             # singletons (see 5.2)
    core/                 # shared components: health, hitbox, hurtbox, state machine, interactable
    player/
    combat/
    mobs/                 # mob scenes + AI
    dungeon/              # room prefabs, generator, spawner, exit
    progression/          # slayer rank
    contracts/
    factions/             # bosses, reputation, territories
    persuasion/           # spinner mini-game
    economy/              # wallet, shops, inventory
    vehicles/
    hub/                  # city/hub scene: bosses, shops, garage
    ui/                   # HUD, menus, shop UI, contract board
    render/               # pixel viewport, post-process
    platform/             # Steam wrapper
  scenes/                 # top-level scenes: Main, Hub, Dungeon, MainMenu
  tests/                  # gdUnit4 tests mirroring src/
  docs/
  tools/                  # scripts: export, lint, data validation
  .github/workflows/
```

Rule: code in `src/`, tunable numbers in `data/` (`.tres` Resources with typed `class_name` scripts), so designers (Lena, Ava, Dante) change balance without touching code.

### 5.2 Autoloads (global services)

| Autoload | Responsibility |
|---|---|
| `EventBus` | Global signals only (`mob_killed`, `dungeon_exited(survived)`, `contract_completed`, `reputation_changed`, `gold_changed`, `rank_changed`). No state. |
| `GameState` | Run-independent player state: gold, Slayer Rank/XP, reputation per faction, owned clothes, active contracts, territory ownership. Vehicle ownership is post-demo. Pure data + typed methods. |
| `SaveManager` | Serializes `GameState` to `user://save.json` (versioned schema); Steam Cloud picks up the file later. |
| `SceneRouter` | Hub ↔ Dungeon ↔ Menu transitions, loading screen, passes `RunConfig` into dungeons. |
| `AudioManager` | Music/SFX buses, pooled one-shots. |
| `SteamService` | Wraps GodotSteam; no-ops when Steam is absent so the game runs in CI/editor. |

### 5.3 Core systems and how they connect

```
Hub ──(pick contract/run)──> SceneRouter ──RunConfig──> Dungeon
                                                     │
 Dungeon: Generator supplies authored room IDs → Spawner picks mobs at random from SpawnTable
          Player ⇄ Combat (Hitbox/Hurtbox/Health) ⇄ Mobs
          Mobs die → EventBus.mob_killed → ContractTracker counts objectives
          Player reaches Exit alive → EventBus.dungeon_exited(true) → RunResult
                                                     │
SceneRouter <────────────── RunResult ───────────────┘
   → Progression: +Slayer XP → rank up → unlocks contracts (ContractDef.min_rank)
   → Contracts: complete → gold (Economy) + reputation (Factions)
   → Factions: reputation per boss → Persuasion spinner target-section size
   → Economy: gold → Shop (clothes = cosmetic swaps)
   → SaveManager.save_game()
```

- **Player:** `CharacterBody3D` + state machine (idle/move/attack/dodge/hurt/dead); input via Input Map actions only (keyboard/mouse + gamepad from day one, Steam Deck-friendly).
- **Combat (components):** `HealthComponent`, `Hitbox`/`Hurtbox` (Area3D), `DamageInfo` resource. Same components on player and mobs.
- **Mobs:** `MobDef` resource (stats, scene, loot, tags). Simple AI state machine (idle/chase/attack) with `NavigationAgent3D`.
- **Dungeon:** fixed authored rooms (Lena owns the layout; the generator exposes their order). `Spawner` spawns mobs purely at random from the dungeon's `SpawnTable` (uniform draws with replacement, seeded by run seed and room ID and only rolled on first entry), independent of the player's active contract or targets; contracts only count what spawns. Exit ends the run; death discards pending rewards and preserves banked progression.
- **Progression:** `SlayerRank` thresholds in `data/progression/ranks.tres`.
- **Contracts:** `ContractDef` (faction, min_rank, objectives: kill N of tag X / survive T seconds, rewards). `ContractTracker` listens to `EventBus` during a run.
- **Factions:** `FactionDef` describes a boss, country, negotiation modifier, and territories. `TerritoryDef` holds product rights. Only Glassworks (Leona Valli) offers a boss interaction, job, spinner, and shop in the demo; the other districts are set dressing. Keep the data model extensible to all five factions after the demo. Territory ownership and product rights stay fixed in the demo.
- **Persuasion spinner:** self-contained UI scene. Input: `PersuasionConfig` (target color, base odds, reputation contribution and boss penalty). Output: `persuasion_finished(success)`. Clamp the target to 1,500–8,000 basis points (15–80%); a uniform bin below the threshold wins. Use its midpoint for landing and a separate RNG from dungeon spawns.
- **Economy:** `Wallet` in GameState; `ShopDef`/`ItemDef`; clothes swap material/mesh on player; cars and driving are post-demo.
- **UI:** HUD bottom-middle (health bar + item slots) bound to signals, never polling; contract board, shop, spinner, pause/settings.
- **Narrative:** Dialogue Manager `.dialogue` files per boss in `data/dialogue/`; dialogue can trigger the spinner.

### 5.4 Demo scope (to fit 4 weeks)

**Locked demo scope:** One playable boss: Leona Valli (Italian, tailored outerwear), boss of Glassworks at the Kiln Office, as shown in the [hub layout](level-design/hub-city-layout.md#glassworks-deal-and-shop). The loop is dungeon hunt and living extraction → rank-gated Glassworks contract → reputation and spinner → one purchasable cosmetic coat. Keep the bottom-middle HUD and one local save.

**Post-demo only:** The other four bosses (Jun is cut; no second boss as stretch), cars and driving, territory simulation, buyouts, and rival slayers. The demo hub is pedestrian and its shop sells clothing only, consistent with the [GDD’s vehicle cut](demo-gdd.md#demo-scope-cuts-and-delivery).

## 6. Code standards

- Static typing on all vars, params and returns; `class_name` on reusable scripts; warnings-as-errors for untyped declarations in project settings.
- Godot style guide naming: `snake_case` files/functions/vars, `PascalCase` classes/nodes, `CONSTANT_CASE` constants, `_private` prefix.
- "Call down, signal up": parents call children; children emit signals; cross-system only via `EventBus` or autoload APIs. No `get_node("../../..")`; use `@export` node refs or `%UniqueName`.
- Composition over inheritance (components as child nodes).
- No magic numbers in code: tunables live in `data/*.tres`.
- One scene = one responsibility; each scene's root script documents its public signals/methods at the top.
- `gdformat` + `gdlint` must pass; tests required for pure logic (rank math, contract tracking, spinner odds, economy, save schema).
- PRs: small, one system per PR, CODEOWNERS review (Marcus for `src/autoload`, `src/core`, `.github`); trunk-based on `main`, short-lived branches, squash merge.
- Commit LFS assets only via LFS; never commit `.godot/` (import cache) or builds.

## 7. Build / CI (GitHub Actions)

- **On every PR:** set up pinned Godot headless (e.g. `chickensoft-games/setup-godot` action or a `barichello/godot-ci` container) → `godot --headless --import` → `gdlint`/`gdformat --check` → gdUnit4 tests → data validation script (all `.tres` load, IDs unique, references resolve) → Windows export smoke build.
- **On merge to `main`:** Windows release export (`godot --headless --export-release "Windows Desktop"`), artifact uploaded with version = git tag/short SHA; Grace (QA) plays the nightly.
- **Future, after approval:** on tag `demo-v*`, upload to Steam with `game-ci/steam-deploy` (steamcmd) to the demo App ID's `beta` branch; promote to `default` by hand in Steamworks. Secrets: Steam builder account username + config VDF (dedicated build account with Steam Guard), stored as repo secrets.
- Export presets (`export_presets.cfg`) committed; no secrets in it.

## 8. Steam integration path

1. **Fee paid:** confirm the partner-onboarding status (identity, tax, bank) and track the new-partner waiting period from payment.
2. **Dev:** GodotSteam GDExtension + `steam_appid.txt` with test App ID 480 (Spacewar) locally only, never in the distributed build; `SteamService` no-ops without Steam. The scaffold does not vendor GodotSteam.
3. **Week 1–2:** get real App ID; create the demo App ID (Steamworks "Demo" under the base app); start the store page (capsules, screenshots, trailer, description — Kai/Dante). The store page must be reviewed and live as "Coming Soon" for at least two weeks before release.
4. **Week 2–3:** first build uploaded via CI to the demo depot; achievements (3–5) and rich presence; submit build for review (allow several business days).
5. **Week 4:** fix review notes; release demo when the waiting period and reviews have cleared. Plan for Steam Next Fest later as the main demo visibility push.
6. Later: Steam Cloud for `user://save.json`, stats, wishlist prompts in the demo end screen.

## 9. Ownership & sequencing

See [the demo plan](demo-plan.md) for milestone dates and owners, and §5.4 for the locked scope. The key risks are Steam approval and review lead time, holiday availability, and expanding beyond the Glassworks loop.
