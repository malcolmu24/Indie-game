# Modular slayer rig

Instance `modular_character.tscn` for the player visual or for a creator preview. The ground
origin is between the feet, and the character faces local −Z. The default graybox is 1.75 m
tall and uses a single 128×128 atlas. It does not own movement, the chase camera, or saves.

Call `apply_appearance(appearance)` after changing the resource. Built-in item IDs:

| Slot | IDs |
| --- | --- |
| Head | `cap`; empty defers to `hair_id` (`short_hair`, `swept_hair`, or empty for bare scalp) |
| Outerwear | `house_jacket`, `margin_coat` |
| Legs | `trousers` |
| Footwear | `boots` |

An empty or unknown non-head item restores the base region. Body type `b` broadens the same
rig; `head_id = &"angular"` and `face_preset = 1` select the alternate face options.
Skin tone indexes select clay-ramp offsets (default, one step darker, two steps darker, one
step lighter). Slot palette indexes 0–7 select Neutral, Ember, Amber, Jade, Petrol, Cobalt,
Plum, and Clay respectively.

Add custom `CharacterSlot` resources to the rig's exported `equipment` catalog. A mesh must use
the slayer's rest pose and bind order (see `BONES` in `slayer_graybox.gd`), or supply a compatible
`Skin` with named binds. Specify which independent base regions it replaces:
`face`, `scalp`, `torso`, `arms`, `hands`, `legs`, or `feet`. For the shared shader, assign
UVs into the 8×8 swatch grid: column is shade, row is skin (0), fixed neutral (1), head (2),
outerwear (3), legs (4), footwear (5), fixed strap neutral (6), or amber (7).

The controller can set `set_locomotion(speed_ratio)` (idle 0, walk 0.5, run 1) and call
`play_attack()`, `play_hit()`, or `play_dodge()`. The wrappers interrupt the previous action;
`action_finished` fires for completed clips. Use `attack_hit_window(active)` to drive combat
timing in the player controller. Non-animated visuals still use the controller's immediate
sword strike fallback.
