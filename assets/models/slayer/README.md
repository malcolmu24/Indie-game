# Slayer visual kit

Instance [`slayer_visual.tscn`](slayer_visual.tscn) below the player or creator preview. It is a static placeholder with no collision, rig, animations, or game dependencies. The origin is on the ground between the feet, Y is up, and the face points along **−Z**. The dressed figure is 1.75 m tall with an approximately 0.55 m shoulder span.

| Scene paths | Base GLB | Equipped GLB | Triangles (base / equipped) |
| --- | --- | --- | ---: |
| `Face`, `Hands` (always visible) | `base_face`, `base_hands` | — | 248 + 200 |
| `Head/Base`, `Head/Equipped` | `base_scalp` | `head_hair` | 72 / 96 |
| `Outerwear/Base`, `Outerwear/Equipped` | `base_upper` | `outerwear_coat` | 312 / 486 |
| `Legs/Base`, `Legs/Equipped` | `base_legs` | `legs_trousers` | 252 / 252 |
| `Footwear/Base`, `Footwear/Equipped` | `base_feet` | `footwear_boots` | 128 / 192 |

The scene ships equipped (**1,474 visible triangles**). Keep only one of `Base` and `Equipped` visible within each slot. The scalp mesh is separate from the face and neck so the hair can replace it; footwear can replace the base feet without hiding the legs. The base legs have simple shorts coloring. New variants can instance a GLB at the slot origin with no offsets. Use [`atlas_material.tres`](atlas_material.tres) on the imported mesh; the assembled scene applies it to all of its meshes on ready.

## Palette atlases

All `atlas_*.png` files are lossless 128 × 128 textures using the art bible's master swatches. They share UVs and are sampled nearest. Coordinates are in pixels from the top left, inclusive:

| Region | x | y |
| --- | ---: | ---: |
| Skin ramp (default S4–S7) | 0–63 | 0–15 |
| Hair ramp | 0–63 | 16–31 |
| Coat ramp (default N2–N5) | 0–63 | 32–47 |
| Trousers ramp | 0–63 | 48–63 |
| Boots ramp | 0–63 | 64–79 |
| Fixed accents / base garment colors | 0–127 | 80–95 |
| Tailored row (Margin Coat) | 0–127 | 96–111 |
| Painted face (2 px UV inset) | 64–95 | 0–31 |

Each four-step ramp has four 16 px cells, darkest first. The fixed row has eight cells: strap, strap shadow, clasp, leather, eye dark, eye light, base shadow and base cloth. The tailored row holds the Margin Coat's fixed cobalt cloth (B2–B5), amber lapel (A6), lapel shadow (A4), lining (N2) and crest pin (A7). The remaining space is unused.

`outerwear_margin_coat.glb` (474 tris) is the Margin Coat for the modular rig's shared `outerwear` slot: squared shoulders, amber lapels, crest pin and a long hem split at the back, keeping the strap and belt pouch. With it the default outfit is 1462 tris.

- `atlas_default.png`: default complexion, dark hair and neutral courier outfit.
- `atlas_skin_deep.png`, `atlas_skin_light.png`: change the skin ramp and painted face together. Apply the selected skin atlas to `Face`, `Hands`, `Head/Base`, `Outerwear/Base` and `Footwear/Base` mesh instances.
- `atlas_hair_chestnut.png`, `atlas_hair_silver.png`: apply to `Head/Equipped`.
- `atlas_outfit_petrol.png`, `atlas_outfit_ember.png`: apply to any of the equipped clothing slots independently.

For independent variants, duplicate the scene's `atlas_material` for each group that needs a different texture, set its `albedo_texture`, and assign it as `material_override` on the imported `MeshInstance3D` after the visual is ready. This keeps variants from changing other parts or character instances. One atlas can also be shared by the whole figure for a preset look.

The meshes and textures are original procedural placeholder assets. Regenerate them from the repo root with `python3 tools/generate_slayer_assets.py` (requires Pillow).
