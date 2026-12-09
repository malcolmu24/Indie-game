# Breakwater Ward · demo hub layout

**Review draft · Engine-agnostic.** One compact city block cluster for the Steam PC demo. District and product labels are working names; all boss names are placeholders for Dante. Country is character background, not a cue for temperament, business, or architecture.

![Top-down map of Breakwater Ward: playable Glassworks and its coat shop to the northwest, four walkable set-dressing territories, a central Slayer Desk, and Canal Gate to the south.](hub-map.png)

## Blockout and routes

- North is up. Hub footprint is **320 m east–west × 240 m north–south**. Coordinates below are in meters from the southwest corner. Aim for 35 seconds or less from the Desk to any boss on foot (4.5 m/s baseline).
- **Slayer Desk** (160, 120) is the neutral spawn and post-return waypoint, with a contract-board overview and signs to Canal Gate and Glassworks. Only Boss A at the Kiln Office issues the rank-gated contract.
- **D1 Canal Gate** (160, 30) is the only dungeon entrance and return, signed from the plaza via the south footpath. On return, watch lamps mark the route back to the Desk.
- Walkable spokes reach all five HQ façades, the coat shop, and Canal Gate. Graybox clear silhouettes: face HQs and storefronts toward footpaths or landmarks, and visibly shutter inactive façades. Use district names and symbols as well as border colors. No hub combat or vehicle traversal in the demo.

## Five territories

**Glassworks is the only playable demo faction.** It connects the Kiln Office and coat shop on the same short walk, so the player can go from a deal to a purchase without crossing the hub again. The other four districts are walkable set dressing: their HQs and landmarks are visible, but they offer no boss interaction, contracts, spinner, or purchases. Product rights shown here describe starting ownership, not what can be bought in the demo.

| Territory | Demo status | Boss placeholder & country | Exclusive product right | Landmark / HQ / frontage |
|---|---|---|---|---|
| 01 Glassworks, northwest | **Playable deal and shop** | Boss A · Portugal | Cloth coats | Glass kiln stack / Kiln Office (82, 203) / kiln-side coat shop (108, 193) |
| 02 Signal Hill, northeast | Walkable set dressing | Boss B · South Korea | Pocket radios | Relay mast / Relay House (222, 205) / shuttered radio booth (247, 195) |
| 03 Switchyard, east | Walkable set dressing | Boss C · Canada | Compact cars | Gantry crane / Dispatch Office (244, 143) |
| 04 Lantern Court, south | Walkable set dressing | Boss D · Senegal | Oil lanterns | Lantern arch / Lamp Hall (205, 44) / shuttered lantern kiosk (229, 33) |
| 05 Patchmarket, west | Walkable set dressing | Boss E · Chile | Leather boots | Patchwork canopy / Canopy Office (78, 137) / shuttered boot stall (80, 95) |

## Glassworks deal and shop

1. Boss A challenges whether the player can deliver. At Slayer Rank 1, accept the [repeatable Glassworks contract](dungeon-generation.md#extraction-rank-and-contracts) at the Kiln Office. Complete it and extract alive to earn gold and Glassworks rep.
2. At **1+ Glassworks rep**, pitch a trade deal with the persuasion spinner. Start the colored success arc at **30% at 1 rep**, add **10 percentage points per rep above 1**, and cap it at **70%**. Label the success arc in addition to coloring it. A missed spin leaves the shop locked and grants nothing; another successful Glassworks contract enables a free retry.
3. A win unlocks sales at the kiln-side coat shop. Sell one cosmetic cloth coat for **20 gold**; buying it once debits gold and records ownership. Keep trade rights and territory ownership fixed for the demo.

## Post-demo

- **Additional deals and shops:** Open up the four other bosses, their own reputation and spinner deals, and their district goods. Keep the five starting product rights distinct.
- **Garage, road loop, and car unlock:** Reserve Switchyard's garage and test bay at (248, 103) for a later compact car unlock after a Switchyard trade deal (80 gold as a tuning start). Reserve an 8 m two-way road loop on centerlines x=45/275 and y=62/178, with a garage spur, sidewalks, and marked crossings where it meets the demo footpaths. None of this vehicle infrastructure is needed in the demo.
- **Territory and product-rights transfer:** A later Switchyard deal at 3+ rep could flip Lantern Court and its lantern selling right to Boss C. Change the banner, shop signs, and map owner together; leave HQs, walking routes, completed contracts, and owned items intact. No scripted transfer or territory simulation ships in the demo.

## One-month cut line and review checks

| Week | Deliverable | Exit check |
|---|---|---|
| 1 | Hub graybox and dungeon spine | Walk Desk → Kiln Office → Canal Gate; clear both exits in graybox |
| 2 | Graybox loop from dungeon to shop | Practice → Rank 1 → Glassworks contract → return → spinner → coat purchase; repeat the contract to demonstrate arc growth |
| 3 | Freeze scope; finish essential signage, art, and audio | Walk all five districts; only Glassworks offers a deal or sale. Verify a failed run and a missed spin give clear outcomes |
| 4 | Regression and release candidate | Replay the full loop in the packaged build and verify both extracts still work |

If time is tight, reduce building dressing and dialogue variants before cutting traversal or the hunt-to-sale loop. Defer buyouts, rival slayer contracts, and any additional dungeon entrances. No paid assets are needed for the graybox.

**Map source:** [`generate_hub_map.py`](generate_hub_map.py). From this directory run `python3 generate_hub_map.py` with Python 3 and Pillow 10.1+ (with its FreeType support).
