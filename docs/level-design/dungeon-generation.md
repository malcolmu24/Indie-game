# Dungeon generation · Godot 4 demo

Build one fixed flooded service-tunnel layout in [Marcus's Godot 4 scaffold](../scaffold-quickstart.md). The layout is authored; only the mobs are random. The entry and return point are in the [hub layout](hub-city-layout.md).

## Room kit and scene wiring

- Keep `res://scenes/Dungeon.tscn` as the `Dungeon` (`Node3D`) mounted by `SceneRouter`. Author the room kit as reusable `PackedScene`s under `res://src/dungeon/`: a `Node3D` root, collision on floors/walls, flat 3 m doorway openings, and room-local markers/triggers. Snap instances together in the editor; no runtime `GridMap`, socket solver, room shuffle, or fallback generation.
- Use the fixed route from the [demo GDD](../demo-gdd.md#core-loop-and-dungeon-runs): **Entrance → Room 1 → Exit Junction**, with **Room 2** and optional **Room 3** branching off the junction. Enter once; the entrance closes behind the player. Defeating both Room 1 mobs opens the junction; a single signed extraction door there lets the player bail after two kills, leave with the four-kill Clear, or hunt all six. Entrance and junction have no mob slots.
- Match the IDs `1, 2, 3` in `res://data/dungeons/demo_dungeon.tres` and the `DungeonDef` default of two slots per room. `DungeonGenerator.rooms_for()` returns authored IDs, not geometry. Replace the scaffold's room buttons with a player-filtered `Area3D` entry volume in each combat room. Its `body_entered` signal queues the parent's spawn work with the room ID; defer adding mob bodies until after the physics callback. Use an ordered pair of `Marker3D` spawn points so draw order stays stable.
- Bake one `NavigationRegion3D` for the placed walkable dungeon in the editor. Keep encounter anchors on the navmesh, out of the doorway's first sight line, with clear paths to the room interior. Use `NavigationAgent3D` for both mob types; bound their chase to the encounter room even if the navmesh connects to the junction. Check Jolt collision and navmesh clearance separately, especially through doorways and around cover. Use typed GDScript, exported node references or `%UniqueName`, and local signals up to `Dungeon`, as in the [architecture conventions](../tech-stack-and-architecture.md#6-code-standards).

## Mob spawn table

`res://data/dungeons/demo_spawn_table.tres` is the `SpawnTable`; its six entries reference `MobDef` resources. Each of the two markers per room gets an independent uniform draw, with replacement.

| Mob ID | Readable role | Probability per slot |
|---|---|---:|
| `spider` | Sideways weave and pounce | 1/6 |
| `zombie` | Uneven shamble and short grab | 1/6 |
| `skeleton` | Wide strafes and a standing swipe | 1/6 |
| `rat` | Fast zigzag and a quick bite | 1/6 |
| `goblin` | Darts in to stab, then retreats | 1/6 |
| `troll` | Heavy, pulsing strides and an overhead slam | 1/6 |

On first player entry, `Dungeon.enter_room(room_id)` calls `MobSpawner` with the run seed, stable room ID, table and slot count. The spawner seeds a separate RNG per slot and guards against rolling the room twice. Instance each drawn `MobDef.scene` at its corresponding marker (convert from marker world space to the spawn parent's space if needed). Never read the contract, rank, reputation, or player intent to choose a mob; no caps, rerolls, or respawns. Both markers must work for all six types, including a room with two trolls.

## Extraction, rank, and contracts

- At the junction, replace the scaffold's Extract button with the existing `Interactable` (`Area3D` + `CollisionShape3D`). Require the living player in range using the `interact` input action. Overlap only enables the prompt; it never pays rewards. Use the local `interacted` signal to call `Dungeon.finish(true)` once. Reuse `finish(false)` on health depletion. The HUD keeps health and items bottom-middle; put quota progress and the unlocked-exit marker elsewhere.
- Keep kills and the `ContractTracker` in the run. `SceneRouter.enter_dungeon()` passes the selected contract and seed in `RunConfig`; `Dungeon` hands a single `RunResult` to `SceneRouter.return_from_dungeon()`. Use the existing `EventBus` signals for results, `GameState` for banked progress, and `SaveManager` for the return checkpoint. Death discards pending rewards; living extraction banks base rewards even below quota.
- Read tuning from `demo_dungeon.tres`, `data/progression/ranks.tres`, and `data/contracts/leona_clear.tres`: living extraction pays **25 gold and 20 SXP + 5 SXP per kill**. Leona Valli offers **Clear** at **Proven (Rank II, 40 SXP)**; getting four kills of either type and extracting adds **55 gold, 15 SXP, and 20 Margin Office rep**. Issue fresh proof per successful Clear as specified in the [GDD](../demo-gdd.md#contracts-and-reputation); the scaffold does not implement the full proof/failure rules yet. The run clears the active job on return; take it again from [Leona](hub-city-layout.md#glassworks-deal-and-shop).

## Review checks

- In the editor, walk the whole fixed route, verify the junction opens after Room 1, and check all six mob types can reach the player from both markers without blocking the extraction door.
- Replay the same seed with and without Clear; expect identical mob IDs per room/slot, no extra draws on reentry, and a valid quota on all-spider and all-troll fixtures. See `tests/dungeon/test_mob_spawner.gd` for the seeded-spawn baseline.
- Test two-kill extraction, four-kill Clear, one kill short, death after quota, and duplicate interaction. Check base versus contract rewards on return and verify that the printed room ID and seed reproduce encounter bugs.
