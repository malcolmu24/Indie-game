# 3D pixel-art rendering, animation, and VFX spec

**Scope:** Steam PC demo, target ~2027-01-09. **Owner:** Sofia (technical art). This spec defines a visual and asset contract, not an engine choice. Numerical targets below are provisional for the first prototype. No purchases are assumed; route any spending through Nora (Ops) for Malcolm's approval.

## Rendering

| Area | Demo approach |
| --- | --- |
| Pixel grid | Render the 3D world and world VFX to one low-resolution color target. Present with nearest-neighbor filtering at the largest integer scale that fits, centered with bars rather than stretched. A **provisional** 640×360 target gives 3× at 1920×1080, 4× at 2560×1440, and 6× at 3840×2160. For a window below 1×, enforce a minimum size or use a smaller target preset that fits at 1×; don't silently blend a fractional scale. **Pending Kai (art bible):** virtual resolution and aspect ratio. |
| Camera | Start with a fixed-angle orthographic camera. Follow smoothly in simulation, then snap only the render camera's translation along its screen-plane axes to the virtual texel grid (orthographic view height ÷ virtual target height in world units per texel). Keep the projection scale fixed per shot; do not snap gameplay transforms or hitboxes. Check moving silhouettes as well as static scenery: camera snap does not eliminate every alias on animated geometry. |
| Shading and color | Use a small number of diffuse light bands on matte materials; reserve emissive colors for readable cues. Prototype optional world-color quantization after lighting in the low-res image. If needed, use restrained ordered dithering aligned to virtual pixels; avoid temporal noise and keep dither out of text, outlines and critical telegraphs. Avoid blur, temporal AA and other filtering that softens the grid. **Pending Kai (art bible):** palette, ramp lengths, quantization and dithering rules, and reference frames. |
| Outlines | Prototype a depth/normal edge pass at virtual resolution, prioritizing actor silhouettes and avoiding an edge on every scenery crease. Compare it with a silhouette-only fallback if interior edges shimmer or the full pass is too costly. Composite before final upscale; verify that combat warnings stay visible over edges. **Pending Kai (art bible):** outline color, thickness and where outlines apply. **Pending Marcus (engine):** depth/normal access, render pass order and fallback implementation after engine approval. |
| UI composition | Composite bottom-middle health/items HUD, spinner and menus after world upscale for legibility. Align the HUD to the displayed game viewport's safe area. Draw pixel-art HUD/spinner VFX and icons at the same virtual-pixel size as the world (3, 4 or 6 output pixels per virtual pixel at the example resolutions); snap pixel-art placement to that grid relative to the displayed viewport's origin. Text can stay at native resolution, and spinner progress and outcome timing stay smooth and independent of pixel snapping. |

**Provisional PC performance gate:** On a minimum-spec test PC to be nominated by Marcus (record CPU, GPU, RAM, OS and build), aim for ≤16.7 ms 95th-percentile frame time at 1080p output (60 FPS target), with ≤2 ms GPU for quantization, outlines and upscale combined. Profile a 60-second worst-case demo fight at the encounter spawn cap with HUD and overlapping effects, then check spinner transitions separately. Count frame times on the nominated machine before calling the minimum spec supported. If over budget, reduce simultaneous decorative particles, simplify outlines and reprofile before touching telegraph visibility or gameplay timing.

## Asset pipeline and budgets

| Asset / rule | Provisional demo target |
| --- | --- |
| Meshes | Player ≤6k triangles; mob or boss ≤4k each; car ≤5k; modular prop ≤1k. Budgets include visible accessories. Prioritize readable silhouettes at gameplay distance over details that disappear at virtual resolution. |
| Textures | Player and boss ≤256×256 each for base-color atlas; mobs share a ≤256×256 atlas where practical; props use ≤128×128 tiles or share a sheet. Use nearest filtering for pixel-painted textures. On a standard doorway and adjacent floor tile, keep surface texel density consistent; preview at gameplay framing and avoid painted details smaller than a virtual pixel at the normal viewing distance. **Pending Kai (art bible):** reference scale and texels per world unit. |
| Source and exchange | Keep editable Blender meshes, rigs and named actions. Use glTF 2.0/GLB as the proposed engine-neutral exchange; verify scale, axes, pivot, skinning and clip names with a reference asset. **Pending Marcus (engine):** approved import settings, presets and runtime asset layout after engine approval. |
| Naming and playback | Use names like `chr_player`, `mob_<archetype>`, `boss_<id>`, `prop_<name>`, `fx_<event>` and clip names such as `player_attack_01`. Prototype a stepped 12 poses/sec look; input, movement, combat hit windows and spinner motion are not sampled at 12 Hz. Export loops without a visible seam and tag events for contacts, hit windows and interaction handoffs. |

## Animation list

| Actor | Demo | Post-demo / expansion |
| --- | --- | --- |
| Player | Idle, walk/run, dodge with recovery, two-hit attack combo, hit/stagger, death, interact (pickup/door/exit), neutral dialogue pose, enter/exit car and seated steering loop. Use gameplay-driven displacement and event markers for attack contacts. | Weapon-specific combos, directional flourishes, clothing-specific poses, additional vehicle and dialogue variants. |
| Mob: chaser | Idle, spawn, run, melee wind-up → strike → recovery, hit recoil, death. | Alternate attacks and deaths. |
| Mob: heavy | Idle, spawn, lumber, overhead wind-up → slam → recovery, hit recoil, death. | Extra stagger and phase transitions. |
| Mob: ranged | Idle, spawn, reposition, aim → cast → recovery, hit recoil, death. | Extra movement and projectile variants. |
| All five rival bosses (one set per boss) | Seated or standing idle, talk loop, one signature gesture, spinner win (deal accepted) and loss (deal refused) reactions. Start with shared base clips; silhouette, timing or posing should distinguish each boss without relying on national stereotypes. | Bespoke dialogue/emote sets, additional negotiation outcomes, buyout and late-game contract scenes. |

Start with one shared biped mob rig and reuse idle, spawn, recoil and death where proportions permit. Keep each mob's attack wind-up distinct in silhouette and timing. The demo driving pass uses one car and the core entry, steering and exit clips; vehicle variety is not a demo requirement.

## VFX and feedback

| Event | Demo treatment | Post-demo / expansion |
| --- | --- | --- |
| Attack and contact | Short stepped slash trail during the active swing; directional hit sparks only on confirmed contact; brief local hit-stop without freezing UI or dismissing telegraphs. Show damage numbers on confirmed hits; keep them pooled, capped and clear of attack warnings. | Weapon-specific trails, layered critical and status effects. |
| Mob spawn and death | Dungeons spawn mobs randomly regardless of what the player is looking for; active contracts do not bias selection toward their targets. Play the pixel spawn cue where gameplay selected the spawn, before activation; VFX never select or reroll a spawn. Confirm death with a short pixel dissolve after the death pose; the effect never defines when gameplay collision or damage stops. | Family-specific spawn and death variants. |
| Spinner spin and land | Fixed pointer and smoothly moving wheel; ticks match actual segment crossings, with restrained visual ticks and optional sound. On lock, hold the pointer over the resulting segment and show distinct win/lose labels and icons as well as color; trigger the appropriate boss reaction once. Visual lock agrees with the gameplay outcome, including at segment boundaries. | Bespoke boss presentation and alternate spinner skins. |
| Reputation changes | On returning to the spinner after a reputation gain, briefly show the winning section growing from its old size to its new size and display the new chance. Use the same probability as outcome logic; finish the transition before accepting a spin and keep odds fixed during that spin. The target section is identifiable by label or pattern as well as color. | Additional contract and reputation milestones. |
| Bottom-middle HUD | Health loss uses a short meter change plus a numeric or segment change; item pickup/use updates the slot and count with a short pulse. Feedback never displaces the HUD and works without color or flashes alone. | Optional pickup streaks and cosmetic unlock flourishes. |

Provide reduced-motion/flash alternatives for decorative pulses, dissolve and spinner embellishments without removing ticks, outcome labels or warnings. Combat effects are game-state feedback: cap or cull secondary effects before dropping player hits, enemy wind-ups or outcome cues.

## Proposed Godot 4 implementation (pending Malcolm's engine approval)

Marcus's candidate is a pinned stable Godot 4.x release using GDScript and Jolt physics. The mapping below is a proposal, not a commitment to that engine or permission to scaffold. Kai's art-bible inputs still govern the final look.

| Area | Proposed Godot mapping |
| --- | --- |
| World target | Render the world and its VFX into a `SubViewport` at the provisional 640×360. Present it full-screen with nearest-neighbor sampling at the largest integer scale that fits; center and bar the remaining area. |
| Camera | Fixed isometric-style orthographic angle; snap the render camera to the virtual texel grid every frame. Prototype sub-texel offset compensation using the difference between desired and snapped positions. Keep it presentation-only: don't feed it back into simulation or let it introduce fractional filtering; compare slow pans with and without it before adopting it. |
| Assets | Low-poly meshes and small palette textures, with `filter_nearest` and no mipmaps as the prototype defaults for pixel-painted textures. Exchange Blender assets as glTF (`.glb`); use Git LFS for binary art assets if this proposal is adopted. Marcus to confirm exact import and repository settings. |
| Shading and outlines | Use stepped toon lighting in the material shading, then prototype depth/normal outlines and optional palette quantization in the low-res post stack. Check depth/normal access in the chosen renderer and keep the silhouette-only fallback. |
| Native UI | Put HUD, spinner and menus on a native-resolution `CanvasLayer` outside the world viewport, with a readable pixel font. Keep pixel-art VFX on the world grid as specified above so native rendering doesn't mix pixel sizes. |

Proposed week-1 target after approval: Marcus owns engine scaffolding; Sofia owns the reusable `scenes/render/PixelViewport.tscn` rendering surface that other contributors can drop 3D scenes into.

## Review inputs and four-week plan

| Review input | Owner / handoff |
| --- | --- |
| **Pending Kai (art bible)** | Supply virtual resolution, palette/quantization and dithering rules, outline style, and one approved combat frame and boss/spinner reference. Sofia checks character silhouette, texel density and UI legibility against them and updates this spec. |
| **Pending Marcus (engine)** | After Malcolm approves the engine, confirm render target and pass support, shader/import details, the minimum-spec test PC, and who owns the runtime event integration. Sofia supplies the reference asset and capture checklist; no engine-specific shader or importer is prescribed here. |

| Week | Output / check |
| --- | --- |
| 1 — Dec 10–16 | Build the reference rig, doorway and test scene; settle Kai/Marcus inputs as available. After engine approval, build the reusable world pixel viewport and capture a baseline pixel-grid test. |
| 2 — Dec 17–23 | Integrate the player and first mob set, camera and outlines, combat hit feedback and bottom-middle HUD. Verify a camera pan leaves static textures crisp and dodge/hit timing stays responsive. |
| 3 — Dec 24–30 | Add remaining mobs, five boss sets, minimal vehicle clips and spinner states. Exercise a win, a loss and a reputation increase; compare segment size and landing feedback with gameplay odds. |
| 4 — Dec 31–Jan 9 | Test integer presentation at 1080p, 1440p and 4K, profile on the nominated PC, check reduced effects and legibility in crowded combat, and trim decorative effects to meet the demo gate. |
