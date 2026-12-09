# Breakwater Ward · Godot 4 demo hub

Build the demo Market in Breakwater Ward, the hub blockout for the [GDD's Vesper Quay](../demo-gdd.md). Glassworks is the playable northwest blockout; its in-game district is **Switchyard Row**, home of **Leona Valli and The Margin Office**. Use the map for coordinates and routes, and the [territory table](#five-territories) for in-game names and signage.

![Breakwater Ward blockout with the playable northwest block and coat shop, four set-dressing blocks, the central Slayer Desk, and Canal Gate to the south. The legend uses the original blockout labels.](hub-map.png)

## Blockout and routes

- North is up. Hub footprint is **320 m east–west × 240 m north–south**. In Godot, put the southwest corner at the origin, east on +X, and north on −Z; the table uses (east, north) in meters. Aim for 35 seconds or less from the Desk to any HQ façade on foot (4.5 m/s baseline).
- **Slayer Desk** (160, 120) is the neutral spawn and contract-board overview, with signs to Canal Gate and Leona's office. Only Leona at the Kiln Office issues Clear.
- **D1 Canal Gate** (160, 30) is the only dungeon entrance and return, signed from the plaza via the south footpath. On return, watch lamps mark the route back to the Desk.
- Walkable spokes reach all five HQ façades, the coat shop, and Canal Gate. Graybox clear silhouettes: face HQs and storefronts toward footpaths or landmarks, and visibly shutter inactive façades. Use district names and symbols as well as border colors. No hub combat or vehicle traversal in the demo.

## Five territories

**Glassworks is the only playable demo block.** The Kiln Office and coat shop are on the same short walk. The other four districts are walkable set dressing, with no boss interaction, contracts, spinner, or purchases. Match the names and starting product licenses in [Dante's dossiers](../narrative/narrative-premise-and-bosses.md#five-rival-bosses). Map labels and landmarks are graybox references, not final signage.

| Map block | In-game district / demo status | Boss · faction · origin | Starting product license | Blockout landmark / HQ / frontage |
|---|---|---|---|---|
| 01 Glassworks, northwest | Switchyard Row / **playable deal and shop** | Leona Valli · The Margin Office · Italy | Tailored outerwear | Kiln stack / Kiln Office (82, 203) / coat shop (108, 193) |
| 02 Signal Hill, northeast | Coda Court / walkable set dressing | Nadia El Mansouri · The A-Side · Morocco | Portable radios | Relay mast / Relay House (222, 205) / shuttered radio booth (247, 195) |
| 03 Switchyard, east | Spoke Terrace / walkable set dressing | Rui Nascimento · The Switchback Club · Brazil | Performance tires | Gantry crane / Dispatch Office (244, 143) |
| 04 Lantern Court, south | Glass Mile / walkable set dressing | Jun Takeda · First Shift · Japan | Neon signage and shop lamps | Lantern arch / Lamp Hall (205, 44) / shuttered lamp kiosk (229, 33) |
| 05 Patchmarket, west | Quay Locks / walkable set dressing | Tess Mercer · The Last Pour · Canada | Roasted coffee | Patchwork canopy / Canopy Office (78, 137) / shuttered coffee stall (80, 95) |

## Godot scene and interactions

- Keep the `Node3D` root in `res://scenes/Hub.tscn` and the existing `res://src/ui/hub.gd` UI wiring. Put the paths, colliders and façade instances under the hub root; use `Marker3D`s for player placement at the Desk and on Canal Gate return. Reuse the `CharacterBody3D` player conventions and Jolt collision; no hub navmesh is needed for static set dressing.
- Replace the Enter button with an `Interactable` (`Area3D` + `CollisionShape3D`) at Canal Gate. Use the same component at Leona's office and coat shop. Filter by the player body, show prompts only in range, and connect the local `interacted` signals to their owning scene. The gate calls `SceneRouter.enter_dungeon()` with `demo_dungeon.tres` and a run seed; the office opens the Clear/offer UI, and the shop opens the purchase UI. No interaction nodes on the four inactive fronts.
- Keep Marcus's `SceneRouter`, `GameState`, `EventBus` and `SaveManager` boundaries. Use typed GDScript and exported node references or `%UniqueName`. Keep the spinner on the existing `CanvasLayer`, outside Sofia's planned 640×360 world `SubViewport`, with Forward+ and nearest/integer presentation per the [art tech spec](../art-tech-spec.md#approved-godot-4-forward-implementation). Don't fork the viewport or input setup for the hub.

## Leona's deal and shop

1. At **Proven (Rank II)** accept [Clear](dungeon-generation.md#extraction-rank-and-contracts) at the Kiln Office. Use the existing `leona_clear.tres` resource and the `margin_office` faction ID. Take a successful job's fresh proof and at least 20 rep to Leona's offer.
2. Reuse `res://scenes/ui/PersuasionSpinner.tscn` and `res://data/factions/leona_persuasion.tres` (−12 percentage points). The preview shows the GDD's exact chance and labeled Sign/No Deal sectors. A miss consumes proof, not gold; a new successful Clear supplies another attempt. On a signature, post the static Glass Mile lamp-license notice with the rival reaction. Do not change geometry, paths, or live territory ownership.
3. The shop sells one cosmetic **Margin Coat** for **65 gold**, independently of the spin result. Author the item as an `ItemDef` under `data/clothes/`, use `GameState.buy()` for a single debit and ownership, and save the purchase through `SaveManager`. A spin miss never blocks the coat or the demo ending.

## Post-demo

- **Additional deals and shops:** Open up the four other bosses, their own reputation and spinner deals, and their district goods. Keep the five starting product rights distinct.
- **Garage, road loop, and car unlock:** Reserve Spoke Terrace's garage and test bay at (248, 103) for later vehicle work. Keep space for an 8 m two-way road loop on centerlines x=45/275 and y=62/178 and a garage spur. No vehicle, road loop, test bay, or car shop UI ships in the demo.
- **Territory simulation:** Live territory and product-rights transfers are post-demo; the signed notice is the only demo representation. Never remove a walking route or an HQ as a consequence of the notice.

## One-month cut line and review checks

| Week | Deliverable | Exit check |
|---|---|---|
| 1 | Hub graybox and fixed dungeon | Walk Desk → Kiln Office → Canal Gate; open and use the dungeon exit in graybox |
| 2 | Graybox loop from dungeon to shop | Free hunt → Proven → Clear → return → spinner and coat purchase; repeat Clear to demonstrate arc growth |
| 3 | Freeze scope; finish essential signage, art, and audio | Walk all five districts; only Glassworks offers a deal or sale. Verify a failed run and a missed spin give clear outcomes |
| 4 | Regression and release candidate | Replay the loop in the packaged build; test both short and full-quota extraction through the same door |

If time is tight, reduce building dressing and dialogue variants before cutting traversal or the hunt-to-sale loop. Defer buyouts, rival slayer contracts, and any additional dungeon entrances. No paid assets are needed for the graybox.

**Map source:** [`generate_hub_map.py`](generate_hub_map.py). From this directory run `python3 generate_hub_map.py` with Python 3 and Pillow 10.1+ (with its FreeType support).
