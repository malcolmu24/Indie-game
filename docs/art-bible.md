# 3D pixel-art bible

**Draft for art and tech art · Steam (PC) · Playable demo target: ~2027-01-09**

## Art pillars

1. **Silhouette before detail.** A slayer, a boss, a car and a charging mob should read from their shapes alone. Model the big forms in 3D; paint seams, decals and wear into chunky pixel clusters.
2. **Danger below, style above.** Dungeons are muted so attacks and exits stand out. Negotiation rooms use theatrical lighting, tailored shapes and strong material accents. The slayer's clothes and car show what the gold earned.
3. **Five factions, five visual languages.** Separate them by shape, signage, materials and product displays as well as hue. The bosses are fictional individuals; their nationality is not the source of their personality or a costume shorthand.

## Rendering and camera

- Render world and HUD on the same **640 × 360 virtual pixel grid**. Present at the largest fitting integer scale with nearest-neighbor filtering: 3× at 1080p, 4× at 1440p, 6× at 4K. Center and letterbox/pillarbox other aspect ratios; validate 640 × 360 as the minimum drawable area.
- Light and composite the world, including VFX and outlines, at virtual resolution. Quantize the final frame to the **64-color master palette** with a palette LUT post-process. Only gradient/fog material masks may enable screen-grid **4 × 4 ordered Bayer dithering** before lookup; never dither characters, HUD, flat textures or outlines. Keep masks available through compositing so foreground characters don't inherit fog dithering. HUD art uses exact palette entries so the final lookup leaves it unchanged.
- Use **1 virtual pixel colored outlines** from depth + normal edges: characters (including bosses), mobs and cars get silhouette and selected major form edges; terrain gets silhouette edges only. Write the darkest swatch of the edge-owning surface's ramp, never pure black. Keep edges on the owning surface side so adjacent surfaces don't gain a two-pixel stroke. Don't outline triangle edges or baked decals.
- Use flat-shaded low-poly forms, one broad key and one fill, with a few deliberate emissive accents. Keep specular broad and stepped; no bloom, temporal AA, motion blur or filtering on the final upscale. Author UVs at **32 texels/m** on exposed faces where practical; reserve deliberate exceptions for faces, hands and readable markings. Point-sample pixel textures; if distant surfaces shimmer, try palette-safe authored mips rather than blurring the whole image.
- Start with a third-person perspective dungeon camera at **55° vertical FOV**, **4.5 m** back and pitched **25°** down. Keep the ground ahead and the slayer's feet visible; fade occluding walls rather than hiding the player. Reframe to an eye-level three-quarter shot for negotiation; pull back for driving. Quantize projected HUD/world markers to the virtual grid, not the player's movement. Tune framing with Tech Art once the graybox is playable.

## Master palette

Eight ramps of eight distinct sRGB swatches, dark to light. Refer to swatches as ramp initial + step (e.g., **G6** = Jade 6). Ramp step 1 is the outline color. Use steps 2–5 for most surfaces; save steps 6–8 for focal details, status marks and VFX.

| Ramp | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N · Neutral | `#10131A` | `#1B2230` | `#2A3443` | `#3D4B5D` | `#58677A` | `#7B8999` | `#ABB5BF` | `#E3E8E8` |
| R · Ember | `#28141F` | `#411C2A` | `#602635` | `#86323D` | `#AF4246` | `#D35C54` | `#F1826D` | `#FFC0A3` |
| A · Amber | `#2D1D16` | `#482D1C` | `#644027` | `#885633` | `#AE743E` | `#D69B50` | `#F4C46A` | `#FFE6AB` |
| G · Jade | `#142923` | `#1B3D32` | `#255448` | `#316E57` | `#478969` | `#60AA7D` | `#8DCCA0` | `#C9E8BC` |
| T · Petrol | `#10262D` | `#143944` | `#1D505D` | `#266B76` | `#368991` | `#51ACAE` | `#81CFCE` | `#C0EAE2` |
| B · Cobalt | `#161D36` | `#222D50` | `#31416F` | `#415B92` | `#5479B6` | `#7699D4` | `#A2BDE9` | `#D5E0F8` |
| V · Plum | `#261830` | `#3B244A` | `#533568` | `#704687` | `#8E5AA5` | `#AD76BF` | `#CD9BD8` | `#EBC9EB` |
| S · Clay | `#2C201F` | `#48312D` | `#634239` | `#815749` | `#A06F58` | `#C58C6B` | `#E0AF87` | `#F4D4AC` |

| Use | Swatches and non-color cue |
| --- | --- |
| Dungeon field | N2–N4 masonry, T2 shadows and A3 timber; A7 exit signage with chevrons |
| Mob families | T4 skitterer with two eye slits, A4 bulwark with block crest, V5 wisp with diamond core |
| Threat and feedback | R6 hostile telegraph with broken chevrons and a timing pulse; N8 impact tick; G7 safe/extraction with a solid rising ring and exit glyph |
| HUD | N2 panel, N5 inactive border, N8 text, A7 selected border plus corner brackets, R6 health fill accompanied by current/max text |
| Loot/clothes tiers | Common N6 / one notch; tailored B6 / two notches; signature V6 / three notches. Gold/currency uses A7 plus a coin glyph, not a tier border. |

## Scale and proportions

Use metres in Blender and a **0.25 m** placement snap. Character origins are at ground level between the feet; vehicles at ground level between the axles. Measure clearances with the collision bounds, not the decorative mesh.

| Asset | Starting dimensions |
| --- | --- |
| Slayer | 1.75 m high, ~0.55 m shoulder width, about 5½ heads tall; slightly enlarged hands and boots |
| Bosses | 1.60–2.00 m high, 5–6 heads tall; vary width, hems and posture, not just height |
| Dungeon kit | 2 × 2 m floor tile; walls 3 m high; corridors at least 3 m clear; small encounter bay 8 × 8 m |
| Doors | 1.25 m wide × 2.25 m high clear opening; vehicle gate 3.5 m wide × 3 m high |
| Cars | Compact 3.6 × 1.65 × 1.5 m; cruiser 4.8 × 1.9 × 1.45 m; utility 4.3 × 1.85 × 1.9 m (length × width × height) |

## The slayer

A practical courier-hunter first: short asymmetrical coat with one high shoulder, squared boots, pale diagonal strap and a simple belt pouch. Use N2–N5 for the body, S4–S7 for the default skin ramp and an A6 clasp as the focal pixel cluster. Keep the face customizable later without making a specific complexion a gameplay cue. The primary identifying shapes are the swept coat hem and the diagonal strap, not gear or color. Keep the hands and front of the torso clear in aiming, hit and item-use poses so combat reads from the chase camera.

## Bosses and territories

The roster, places and products below are art proposals. A territory confers the right to sell its listed product; labels and storefront signage belong to the territory, while a separate crest plaque or flag shows the current owner. Swap that crest when control changes, rather than repainting the environment or changing the product.

| Boss · country · negotiation friction | Signature silhouette and color | Territory accents, landmark and product rights |
| --- | --- | --- |
| Giulia Serra · Italy · **Literalist**: pauses on ambiguous wording and asks for exact terms | Knife-straight shoulder line, split long coat, square ledger tucked under one arm; Ember R5 lapel, bar crest | **Red Arcade**: R3/R6, S3 plaster, A5 brass. Repeating archways frame a tall sample rack. Sells **tailored outerwear**. |
| Min Seo-jin · South Korea · **Skeptic**: wants proof of completed work before entertaining a promise | Compact inverted triangle, cropped rectangular jacket, clipboard and low center of gravity; Petrol T6 zipper, stepped crest | **Switchyard**: T3/T6, N4 metal, B5 glass. Stacked repair bays flank a gantry hoist. Sells **vehicle parts**. |
| Tomás Vale · Brazil · **Counterofferer**: returns a different trade every time a term is conceded | Tall narrow coat, wide cuffs, forward lean, folding sample fan; Jade G6 cuffs, leaf crest | **Glass Market**: G3/G6, T5 glazing, A5 timber. An angular greenhouse canopy tops boxed planters. Sells **medicinal herbs**. |
| Zofia Nowak · Poland · **Procedural**: won't accept terms presented out of sequence | Broad squared vest, short sleeves, upright stance, stacked rectangular document cases; Cobalt B6 vest, double-line crest | **Relay Quarter**: B3/B6, N3 concrete, T4 steel. A tiled signal tower sits above coiled cables and test benches. Sells **portable radios**. |
| Ama Mensah · Ghana · **Long-view planner**: rejects attractive short-term prices without a dependable schedule | Rounded capelet over a tapered suit, grounded wide stance, pocket watch held at waist; Plum V6 capelet, dial crest | **Lantern Row**: V3/V6, A5–A7 lights, N3 paving. Tall light pylons lead to a glass-front showroom. Sells **portable lanterns**. |

Give each boss a bespoke idle pose and one hand/prop gesture. Use a shared seated/standing rig where possible. The personality beats guide performance and staging; they don't add negotiation rules.

## Dungeon mobs

| Family | Read before color | Combat/VFX priority |
| --- | --- | --- |
| Skitterer | Low, four-legged wedge with antennae and slit eyes | Rear legs compress before a lunge; short dust streak along the floor |
| Bulwark | Wide body with a flat armored crest and two heavy limbs | Plants both feet, raises one limb; strong floor chevrons keep the windup readable |
| Wisp | Floating diamond in a broken ring, no ground contact | Ring pulls tight before release; show a clear contact shadow and brief ground marker |

- Use three visual tiers: **standard** base silhouette; **veteran** one attached plate or ring plus two light ticks; **elite** a bigger outer shape and three ticks. Preserve the family motion and telegraph at each tier. Demo: base versions of all three, one veteran recolor with an attachment only if on schedule.
- Dungeon mobs spawn randomly, regardless of what the player is looking for; never bias spawns toward contract targets. Use the same broken ground ring and 3–5 rising pixel clusters for all spawns, then fill in the silhouette. Don't mark a spawn as contract-specific. Keep the effect distinct from extraction's solid ring and avoid covering an active attack tell.
- Animate anticipation, action and recovery as separate poses. Coverage for the demo: slayer idle, locomotion, attack, hit, item use and defeat; mobs idle/move, windup/attack, hit and defeat; boss idle and gesture, with a shared reaction where practical. Time combat and spinner effects from gameplay events, not fixed animation assumptions.

## Clothes and cars

**Clothes.** Use head, outerwear, legs and footwear slots. Hats/hair and boots swap meshes; trousers replace the leg surface; coats replace the upper-body shell and use its rig. Hide covered base geometry instead of stacking it. Common uses a base silhouette and palette swap, tailored adds a trim or hem piece, signature adds one recognizable motif or accessory. Keep the slayer's strap or shoulder read under all combinations. Demo target: default outfit, one purchasable jacket, plus one inexpensive palette variant if time allows; don't build a full wardrobe screen for the variant.

**Cars.** Use wedge-like low-poly bodies, painted headlamp pixels, flat glass and chunky wheel wells. The compact's short nose, cruiser's long low hood and utility's squared cargo back distinguish them without color. Reuse steering and wheel pivots, wheels, seat anchor and input-facing orientation across classes. Budget **1,200 triangles** and one **128 × 128** atlas per car (including wheels; use a shared wheel atlas region). The compact is the demo driver; cruiser and utility remain art targets, not launch commitments.

## Bottom-middle HUD and persuasion spinner

At 640 × 360, center a **212 × 60 px** panel at **x=214, y=288** (12 px bottom margin). Place a **196 × 12 px** health bar with current/max label on the top row, and four **32 × 32 px** item slots beneath it, centered with 4 px gaps. Slot counts and bindings shown here are a layout proposal, not new gameplay rules.

```text
               ┌──────────────────────────────┐
               │ HP  72 / 100  [███████···]  │
               │   [1 ▰] [2 ◇] [3 ·] [4 ·]  │
               └──────────────────────────────┘
                         bottom center
```

Use [Silkscreen](https://fonts.google.com/specimen/Silkscreen) for short labels at a starting size of 12 virtual px. Bake and inspect a bitmap atlas on the virtual grid; check numerals and key legends against their backgrounds. Use a readable larger label for negotiation prompts. Empty slots use an inset dash; the selected slot adds corner brackets, and critical health adds a text cue. Preserve contrast on light and dark backgrounds, and don't convey status by color alone.

**Spinner.** Use a centered **112 px** wheel with a fixed pointed marker and a clearly labeled, colored target wedge with a solid border and small repeating marks. Non-target wedges use a darker ramp and different marks; keep the target legend visible outside the wheel even when its arc is narrow. Feed the wedge size from the faction reputation's gameplay value; the presentation must not inflate the chance or change it while the wheel is in motion. Show the faction crest, reputation and target cue before spin; show a text result and distinct icon after the stop. Briefly accent the landed wedge, not the entire screen. The negotiation overlay replaces the combat HUD visually; its edges, type and motion use the same virtual grid.

## Asset budgets and handoff

| Asset | Triangle target | Texture target |
| --- | ---: | --- |
| Slayer including default outfit | 1,500 | 128 × 128 |
| Boss including signature prop | 1,500 each | 128 × 128 each |
| Mob | 400–800 | 64 × 64 each |
| Modular dungeon tile or wall segment | 60–200 | Shared 128 × 128 kit atlas |
| Territory prop / landmark piece | 100–400 | Shared 128 × 128 prop atlas per territory |
| HUD and spinner sprites | Quads or simple wedge meshes | Shared 256 × 256 sprite atlas plus font atlas |

Author in Blender at metre scale. Apply rotation and scale before engine export; keep source files with the rig and named actions. Export a **glTF 2.0 binary (`.glb`)** and lossless palette-mapped PNG textures; confirm the engine's forward axis on a single test import before batch production. Reserve 1–2 texels of atlas padding and inspect seams at game distance. Use IDs such as `chr_slayer_base`, `boss_serra`, `mob_skitterer_base`, `env_dungeon_wall_a`, `veh_compact_a`, `ui_health_fill` and actions such as `mob_skitterer_attack`. Keep palettes and licenses beside their sources once imported. Accept an asset when it reads at the real game camera, stays on palette, and its pivot and bounds work in the test scene.

## One-month demo art checklist

| Week | Target and acceptance check |
| --- | --- |
| 1 | Graybox dungeon, chase camera, LUT/outlines at 640 × 360 and the HUD blockout. Check door, tile and character dimensions; verify clean 1080p upscale before committing to full asset production. |
| 2 | Finish slayer base, modular dungeon kit, three standard mob families and spawn/combat/extraction cues. Play one run from entry to safe exit and check tell readability. |
| 3 | Finish one boss contract/negotiation room, spinner, one shop jacket and one drivable compact. Show all five bosses via distinct portrait/crest cards and territory/product signage; reserve four full boss models and four additional explorable territories for later unless capacity allows. |
| 4 | Check the full demo loop: extraction and rank → unlocked contract → reputation/gold → spinner → clothes/car. Verify wheel target/value agreement, HUD legibility and selected/empty slots at integer scales, silhouettes and test imports. Cut alternate clothes and the veteran mob first if the ~January 9 target is at risk. |

Mafia buyouts and other slayers seeking contracts are post-demo. Additional car classes and full territory sets are not required for the playable art slice.

## Paid assets for approval

No purchases made. All spending requires **Malcolm's approval via Nora (Ops)** before purchase. Approximate US prices; Nora should verify current price, taxes and license terms before routing any request. Buying the editor is optional and not a dependency for the demo.

| Item | Intended use | Approx. USD | Source / terms to check |
| --- | --- | ---: | --- |
| Aseprite (one seat, optional) | Edit pixel textures and HUD sprites | $19.99 | [Steam store](https://store.steampowered.com/app/431730/Aseprite/); verify seat needs and current regional price |
| Blender | Modeling, UVs, animation and texture authoring; no paid seat needed | $0 | [Blender license](https://www.blender.org/about/license/) |
| Silkscreen | HUD labels and numbers | $0 | [SIL Open Font License 1.1](https://github.com/google/fonts/blob/main/ofl/silkscreen/OFL.txt); include license when distributing font files |
| **Total proposed spend before tax** | No external model or texture packs proposed | **$19.99** | Below the flexible $1,000 budget; no unapproved spend |
