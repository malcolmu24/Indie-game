# Modular slayer rig

Instance `modular_character.tscn` for the player visual or for a creator preview. The ground
origin is between the feet, and the character faces local −Z. The default 1.75 m outfit binds
the meshes and 128×128 atlas from `assets/models/slayer/` to this skeleton. Alternate slots
and face presets without authored meshes use the rig's graybox pieces. The rig does not own
movement, the chase camera, or saves.

Call `apply_appearance(appearance)` after changing the
`res://src/player/character_appearance.gd` resource. Built-in item IDs:

| Appearance field | IDs |
| --- | --- |
| `head_id` | `head_short_crop`, `head_swept_back`, `head_braids`, `head_courier_cap` |
| `outerwear_id` | `outer_courier_coat`, `outer_margin_coat`, `outer_cropped_jacket` |
| `legs_id` | `legs_field_trousers`, `legs_tailored_slacks`, `legs_utility_pants` |
| `footwear_id` | `foot_squared_boots`, `foot_heavy_treads`, `foot_arcade_loafers` |

An empty or unknown item restores the covered base regions. The `body_type` and
`face_preset` IDs adjust the same rig and its base face. The shader applies the catalog's
`skin_tone` and `palette_id` separately: skin determines the skin ramp, and the selected
palette colors the equipped items without changing fixed accents.

Add custom `CharacterSlot` resources to the rig's exported `equipment` catalog. A mesh must use
the slayer's rest pose and bind order (see `BONES` in `slayer_graybox.gd`), or supply a compatible
`Skin` with named binds. Specify which independent base regions it replaces:
`face`, `scalp`, `torso`, `arms`, `hands`, `legs`, or `feet`. For the shared shader, assign
UVs into the 8×8 swatch grid: column is shade, row is skin (0), fixed neutral (1), head (2),
outerwear (3), legs (4), footwear (5), fixed strap neutral (6), or amber (7).

`outer_margin_coat` uses the authored `outerwear_margin_coat.glb`. Its tailored cloth sits in the
asset atlas's tailored row, so outfit palettes do not recolor it. Skirt panels below the hips
follow the thighs by up to 60%.

The controller can set `set_locomotion(speed_ratio)` (idle 0, walk 0.5, run 1) and call
`play_attack()`, `play_hit()`, or `play_dodge()`. The wrappers interrupt the previous action;
`action_finished` fires for completed clips. The controller eases the blend from actual movement
and the rig scales stride playback separately from the one-shots. The sword strikes when
`attack_hit_window(active)` opens; non-animated visuals use the immediate strike fallback.
