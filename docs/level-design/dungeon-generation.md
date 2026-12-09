# Dungeon generation · playable demo

**Review draft · Engine-agnostic.** Targets below are starting values for playtests, not content promises. The city entry and return points are in the [hub layout](hub-city-layout.md).

## Run loop

1. At the neutral Slayer Desk, review the practice hunt; enter without a contract to practice or free hunt. Once contracts unlock, accept one at a boss HQ and pin it before entering. Every hunt uses **D1 Canal Gate** and the same underground kit. Show the issuing boss and required kills before entry; freeze the run objective until the run ends. No enemy family is selected before or during a run.
2. Fight through the main route, with one optional branch. Kills count provisionally. Use the clearly marked final extraction to bank them, or the early exit to cut a run short.
3. Return to Canal Gate. Any live extraction banks rank progress from confirmed kills; a contract grants gold and rep only if its quota was met in that run. Death banks nothing from the run and does not revoke prior rank, gold, or rep.

Aim for **5–8 minutes** from entrance to final extraction; use no run timer. Keep health and items bottom-center; put the target tally and exit prompt outside that HUD area.

## Room kit and assembly

One flooded service-tunnel art kit: reusable portals, dry walkable floors, shallow-water dressing, cover, and one hatch prop. Make one footprint per role first; props and optional mirroring supply variety. Use compatible flat, 3 m-wide door sockets with 2 m of clear approach on either side. Seal unused sockets with the same wall cap.

| Role | Count | Layout purpose | Encounter slots |
|---|---:|---|---:|
| Entry landing | 1 | Spawn facing route sign; no enemies or extraction | 0 |
| Hall | 2 | Short lane, offset cover, route marker at junction | 2 each |
| Arena | 2 | Wider loop around cover; leave portal sight lines clear | 3 each |
| Service bay | 1 | Clearly marked optional dead end; turn-around space | 2 |
| Checkpoint | 1 | Safe early-return hatch and the onward sign | 0 |
| Extraction room | 1 | Safe final hatch visible from its doorway | 0 |

- Build the spine **Entry → Hall A → Arena A → Checkpoint → Hall B → Arena B → Extraction**. Attach the Service Bay to Hall A or Hall B; it never gates the main path. No locks, mandatory backtracking, secret exits, or scripted miniboss in the demo.
- Pick footprint transforms and non-blocking prop variants from the run seed. Use separate deterministic streams for layout and encounters; log seed, contract tier if any, and chosen templates for QA. Rotate only when sockets still align and walkable bounds fit.
- Validate that rooms do not overlap except at their intended portals, all spine nodes are reachable, the branch is reachable and returns to its parent, and unused portals are capped. Also check floor/sockets, clearance to both hatches, and playable spawn anchors. Retry layout up to five times, then use a hand-validated fallback in a straight line with the bay off Hall A. The fallback uses the same encounter rules.

## Mob spawn tables

Three fictional enemy families with one readable role each. Every encounter slot independently rolls one family at equal odds, with replacement. The spawn table is identical for practice, free hunts, and every faction and contract tier.

| Family | Role | Probability per slot |
|---|---|---:|
| Tunnel Gnawer | Chase and short melee lunge | 1/3 |
| Gutter Spitter | Telegraph then fire from range | 1/3 |
| Vault Brute | Slow armored frontline; long wind-up | 1/3 |

1. Roll each slot from the table using the run seed and the stable room/slot ID. The spawn picker never reads a contract, faction, rank, or what the player is looking for. No reserved slots, composition caps, or rerolls.
2. Assign slots to distinct, prevalidated anchors away from doors and hatches (at least 3 m from room entry, with no direct spawn-point view from the threshold). Every anchor supports every family. Provide room to circle armored enemies and break ranged line of sight; playtest all-Brute and all-Spitter rooms without changing their odds. If a layout variant cannot support its full slot count, use the validated fallback layout rather than rerolling families.
3. Place the rolled occupants once on first room entry; no respawns, enemy pursuit through portals, or surprise reinforcements. Use sight-line breaks and audio tells so the player sees the approach before taking damage. Keep the spawn budget at **10 spine + 2 optional** across all tiers.

## Extraction, rank, and contracts

| Exit | Position | Interaction |
|---|---|---|
| Early return | Checkpoint, after Arena A | Same triangle marker and light as the final hatch; shows current quota and warns when a contract will not pay out |
| Final return | After Arena B | Sign at Arena B's exit points directly to it; the main route has enough mobs for either quota |

Both hatches are always enabled. Hold interact for 2 seconds in range; releasing the button, leaving range, or taking damage cancels the hold. Safe rooms have no spawns or cross-room pursuit. An early return pays an eligible contract in full if the quota is already met. The return screen itemizes banked kills, rank progress, gold, and rep so survival and quota are distinct.

| Tier | First available | Success requirement | Demo reward tuning |
|---|---|---|---|
| Practice / free hunt | Immediately | Extract alive | +1 Slayer XP per kill banked, as on any hunt |
| Contract I | Rank 1: 2 cumulative Slayer XP | Kill 3 mobs of any family and extract alive | 40 gold, +1 issuing faction rep |
| Contract II | Rank 2: 8 cumulative Slayer XP | Kill 6 mobs of any family and extract alive | 80 gold, +2 issuing faction rep |

Repeatable offers share these two templates. Difficulty rises through the kill count, not through spawn mix, room count, or enemy stats. Any family counts so no contract depends on a lucky roll. The first half has 5 spine mobs: enough for Contract I, but Contract II requires continuing onward unless the branch is before the checkpoint and the player clears it. One pinned contract per run; failing it leaves it available to retry. Report rank, gold, and issuing-faction rep once on extraction, with the pinned objective checked before returning to the city. Rep feeds the [boss spinner](hub-city-layout.md#deals-and-the-demo-territory-shift).

## QA and demo cut line

- Check a fixed set of at least 30 seeds with no contract and both contract tiers, plus forced layout fallback. Assert valid rooms/portals, legal anchors, slot counts, deterministic replay, both exit routes, and spine-only quota completion. With a fixed seed, changing the contract, faction, or rank must leave the room/slot families unchanged. Over many seeds, compare slot frequencies with the one-third odds.
- Play the first practice hunt, bank two kills at the early exit, and verify Contract I unlocks. Test failed quota at each exit, full quota at each reachable exit, interrupted hold, death after quota, and no duplicate payout on resuming after extraction.
- Graybox the spine and both exits first; then add the bay, three families, seed variations, and polish. If art slips, keep one footprint per role and limit dressing swaps. Defer more biomes, procedural locks, minibosses, and multiplayer.
