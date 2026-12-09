# Breakwater Ward · demo hub layout

**Review draft · Engine-agnostic.** One compact city block cluster for the Steam PC demo. District and product labels are working names; all boss names are placeholders for Dante. Country is character background, not a cue for temperament, business, or architecture.

![Top-down map of Breakwater Ward: five districts around a signed road loop, a central Slayer Desk, and Canal Gate south of the loop.](hub-map.png)

## Blockout and routes

- North is up. Hub footprint is **320 m east–west × 240 m north–south**. Coordinates below are in meters from the southwest corner. Aim for 35 seconds or less from the Desk to any boss on foot (4.5 m/s baseline).
- **Slayer Desk** (160, 120) is the neutral spawn and post-return waypoint, with a contract-board overview and a tutorial sign to Canal Gate. It does not issue faction contracts; accept those at HQs once Rank 1 unlocks.
- **D1 Canal Gate** (160, 30) is the only playable dungeon entrance and return, signed from the plaza via the south crossing. A footpath descends to the valve-gate landmark. On return, show the watch lamps at the crossing and a route back to the Desk.
- One continuous **8 m two-way road loop**, centerline x=45/275 and y=62/178, with wide, clear corners. Use 3 m sidewalks and raised marked crossings at the four cardinals around the plaza. Pedestrian spokes go to every HQ and active business; do not gate foot access behind vehicle ownership. Park by the garage off the east leg; don't park at the entrances or crossings.
- Start by grayboxing clear silhouettes: HQs face foot paths, storefronts face the road or a landmark, and inactive façades are visibly shuttered. Use district names, border colors, and map symbols together rather than color alone. No combat, traffic simulation, or other drivers in the demo.

## Five territories

Each district has one boss interaction point and one storefront. Contracts share the same any-family kill quotas, and the dungeon rolls its mobs independently of whoever issued the contract. All HQs are accessible on foot before contracts unlock.

| Territory | Boss placeholder & country | Negotiation friction (dialogue only) | Exclusive product right | Landmark / HQ / storefront |
|---|---|---|---|---|
| 01 Glassworks, northwest | Boss A · Portugal | Challenges the evidence that you can deliver | Cloth coats | Glass kiln stack / Kiln Office (82, 203) / kiln-side coat shop (108, 193), playable |
| 02 Signal Hill, northeast | Boss B · South Korea | Presses for a clear deadline | Pocket radios | Relay mast / Relay House (222, 205) / radio booth (247, 195), display only |
| 03 Switchyard, east | Boss C · Canada | Questions the value of the deal | Compact cars | Gantry crane / Dispatch Office (244, 143) / garage and test bay (248, 103), playable |
| 04 Lantern Court, south | Boss D · Senegal | Pushes for a concession before naming terms | Oil lanterns | Lantern arch / Lamp Hall (205, 44) / lantern kiosk (229, 33), display only |
| 05 Patchmarket, west | Boss E · Chile | Asks who will vouch for the player | Leather boots | Patchwork canopy / Canopy Office (78, 137) / boot stall (80, 95), playable |

The **coat shop** and **boot stall** are the clothes shops: one visual item each (20 and 30 gold). The **garage** has one 80-gold compact car. A successful first deal opens sales for that territory's active storefront; other districts still give contracts and rep without a deal, and display-only booths stay non-transactional even after a deal. No separate purchase currencies or inventory systems for radios and lanterns.

The garage offers one free test loop before purchase so driving can be reviewed in a short run. Include enter/exit and return-to-garage recovery; cap speed around 12 m/s. Keep all driveable geometry on the loop and garage spur, with physical boundaries at the plaza and Canal Gate. No traffic, road hazards, car upgrades, or secondary vehicles.

## Deals and the demo territory shift

1. Carry rep separately for each mafia. At its HQ, **1+ rep** unlocks a trade pitch using the same persuasion spinner. Start playtesting the boss's colored success section at **30% at 1 rep**, adding **10 percentage points per rep above 1**, capped at **70%**. Label the success arc in addition to coloring it. Boss friction changes the dialogue, not the input or odds. Retry a missed spin without a fee after another successful contract for that boss.
2. Deal success unlocks the district's active goods and updates its sign. Keep HQs and routes fixed and never revoke owned items. Stage **one optional transfer**: winning the Switchyard deal while at **3+ Switchyard rep** flips the Lantern Court's territory and lantern selling right from Boss D to Boss C. If the deal was won at lower rep, a new pitch at 3+ rep can trigger the transfer. Failed spins never transfer control.
3. After a transfer, recolor Lantern Court's banner and change the lantern kiosk sign and map owner entry together; the lantern right stays attached to the district. Boss D remains at Lamp Hall as a displaced contact for contracts and existing rep, with no Lantern Court sales claim. Existing contract payouts and the Canal Gate route are unchanged. The map above shows the **starting** state; no random or recurring territory simulation.

## One-month cut line and review checks

| Week | Deliverable | Exit check |
|---|---|---|
| 1 | Hub graybox and dungeon spine | Walk Desk → HQ → Canal Gate; clear both exits in graybox |
| 2 | Seeded encounters, quota tracking, and payouts | Practice → Rank 1 → contract → return; either quota is possible on the spine regardless of the random mob mix |
| 3 | Five boss interactions, one shared spinner, shops, and test car | Complete/pin a contract for any boss, see its own rep arc grow, and spend gold on clothes or a car once the matching trade deal is signed |
| 4 | Signage, one staged transfer, QA, and polish | Drive a loop, return on foot from every HQ, and verify banner/shop ownership changes with no blocked routes or lost items |

If time is tight, reduce building dressing and boss dialogue variants before cutting traversal or the hunt-to-sale loop. Defer buyouts, rival slayer contracts, simulated gang wars, and any additional entrances or vehicle content. No paid assets are needed for the graybox.

**Map source:** [`generate_hub_map.py`](generate_hub_map.py). From this directory run `python3 generate_hub_map.py` with Python 3 and Pillow 10.1+ (with its FreeType support).
