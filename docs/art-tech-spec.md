# 3D pixel-art rendering, animation, and VFX spec

**Scope:** Steam PC demo, target ~2027-01-09. **Owner:** Sofia (technical art). This spec defines a visual and asset contract, not an engine choice. Rendering rules come from Kai's [`docs/art-bible.md`](https://github.com/malcolmu24/Indie-game/blob/bd8f0f3fe6b34a4293782d2e71c3260a62d0dfef/docs/art-bible.md) ([PR #7](https://github.com/malcolmu24/Indie-game/pull/7)); performance and asset budgets are provisional. No purchases are assumed; route any spending through Nora (Ops) for Malcolm's approval.

## Rendering

| Area | Demo approach |
| --- | --- |
| Pixel grid | Render the 3D world and world VFX to a 640×360 color target. Present with nearest-neighbor filtering at the largest integer scale that fits: 3× at 1920×1080, 4× at 2560×1440, and 6× at 3840×2160. Center and letterbox or pillarbox rather than stretch. Enforce a minimum drawable area of 640×360; never use a fractional scale. |
| Camera | Start with a fixed-angle orthographic camera. Follow smoothly in simulation, then snap only the render camera's translation along its screen-plane axes to the virtual texel grid (orthographic view height ÷ virtual target height in world units per texel). Keep the projection scale fixed per shot; do not snap gameplay transforms or hitboxes. Check moving silhouettes as well as static scenery: camera snap does not eliminate every alias on animated geometry. |
| Shading and color | Use a small number of diffuse light bands on matte materials; reserve emissive colors for readable cues. Quantize the composited low-res world, including VFX and outlines, with the 64-color master palette LUT. Before lookup, apply screen-grid 4×4 ordered Bayer dithering to masked gradients and fog only. Preserve those masks through compositing so foreground characters, flat textures, outlines, HUD and critical telegraphs stay undithered. Avoid blur, temporal AA and other filtering that softens the grid. |
| Outlines | Draw 1 virtual pixel (1px) colored depth/normal edges at virtual resolution: silhouettes and selected major form edges for characters (including bosses), mobs and cars; silhouettes only for terrain. Use the darkest swatch of the owning surface's palette ramp, not pure black. Keep the stroke on the owning side to avoid doubled edges. Composite before palette lookup and final upscale; keep combat warnings visible. **Pending Marcus (engine):** depth/normal access and render pass implementation after engine approval. |
| UI composition | Composite the bottom-middle health/items HUD, spinner and menus after world upscale. Lay out the HUD and spinner on the same 640×360 grid as the world, within the displayed viewport's safe area. Snap placement to that grid relative to the viewport origin and draw the HUD and spinner, including icons and effects, at the world's integer nearest-neighbor scale. Author the pixel font on the virtual grid and scale its glyphs by the same integer factor to keep text crisp. UI art uses exact palette entries. Snap drawing, not spinner progress or outcome timing. |

**Provisional PC performance gate:** On a minimum-spec test PC to be nominated by Marcus (record CPU, GPU, RAM, OS and build), aim for ≤16.7 ms 95th-percentile frame time at 1080p output (60 FPS target), with ≤2 ms GPU for quantization, outlines and upscale combined. Profile a 60-second worst-case demo fight at the encounter spawn cap with HUD and overlapping effects, then check spinner transitions separately. Count frame times on the nominated machine before calling the minimum spec supported. If over budget, reduce simultaneous decorative particles and optimize the outline pass without changing the specified stroke; reprofile before touching telegraph visibility or gameplay timing.

## Asset pipeline and budgets

| Asset / rule | Provisional demo target |
| --- | --- |
| Meshes | Player ≤6k triangles; mob or boss ≤4k each; car ≤5k; modular prop ≤1k. Budgets include visible accessories. Prioritize readable silhouettes at gameplay distance over details that disappear at virtual resolution. |
| Textures | Player and boss ≤256×256 each for base-color atlas; mobs share a ≤256×256 atlas where practical; props use ≤128×128 tiles or share a sheet. Use nearest filtering for pixel-painted textures. Target 32 texels/m on exposed faces where practical, with deliberate exceptions for faces, hands and readable markings. Preview at gameplay framing and avoid painted details smaller than a virtual pixel at the normal viewing distance. |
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

Marcus's candidate is a pinned stable Godot 4.x release using GDScript and Jolt physics. The mapping below is a proposal, not a commitment to that engine or permission to scaffold.

| Area | Proposed Godot mapping |
| --- | --- |
| World target | Render the world and its VFX into a 640×360 `SubViewport`. Present it full-screen with nearest-neighbor sampling at the largest integer scale that fits; center and bar the remaining area. |
| Camera | Fixed isometric-style orthographic angle; snap the render camera to the virtual texel grid every frame. Prototype sub-texel offset compensation using the difference between desired and snapped positions. Keep it presentation-only: don't feed it back into simulation or let it introduce fractional filtering; compare slow pans with and without it before adopting it. |
| Assets | Low-poly meshes and small palette textures, with `filter_nearest` and no mipmaps as the prototype defaults for pixel-painted textures. Exchange Blender assets as glTF (`.glb`); use Git LFS for binary art assets if this proposal is adopted. Marcus to confirm exact import and repository settings. |
| Shading and outlines | Use stepped toon lighting in the materials. In the low-res post stack, composite 1px colored depth/normal outlines, apply 4×4 Bayer dither only to gradients and fog, then quantize with the 64-color master palette LUT. Confirm depth/normal access and mask support in the chosen renderer. |
| Native UI | Put the HUD, spinner and menus on a native-resolution `CanvasLayer` outside the world viewport. Snap HUD and spinner drawing to the 640×360 grid and use the same integer nearest-neighbor scale as the world: 3× at 1080p, 4× at 1440p and 6× at 4K. Scale the bitmap pixel font by the same integer factor; native resolution does not mean independently sized glyphs. |

Proposed week-1 target after approval: Marcus owns engine scaffolding; Sofia owns the reusable `scenes/render/PixelViewport.tscn` rendering surface that other contributors can drop 3D scenes into.

## Review inputs and four-week plan

| Review input | Owner / handoff |
| --- | --- |
| **Pending Marcus (engine)** | After Malcolm approves the engine, confirm render target and pass support, shader/import details, the minimum-spec test PC, and who owns the runtime event integration. Sofia supplies the reference asset and capture checklist; no engine-specific shader or importer is prescribed here. |

| Week | Output / check |
| --- | --- |
| 1 — Dec 10–16 | Build the reference rig, doorway and test scene against the art bible. After engine approval, confirm implementation details with Marcus, build the reusable world pixel viewport and capture a baseline pixel-grid test. |
| 2 — Dec 17–23 | Integrate the player and first mob set, camera and outlines, combat hit feedback and bottom-middle HUD. Verify a camera pan leaves static textures crisp and dodge/hit timing stays responsive. |
| 3 — Dec 24–30 | Add remaining mobs, five boss sets, minimal vehicle clips and spinner states. Exercise a win, a loss and a reputation increase; compare segment size and landing feedback with gameplay odds. |
| 4 — Dec 31–Jan 9 | At 1080p, 1440p and 4K, verify the world, HUD, spinner and bitmap glyphs share the same integer pixel scale. Check that outlines are 1 virtual pixel wide and only gradients and fog show dithering. Profile on the nominated PC, check reduced effects and legibility in crowded combat, and trim decorative effects to meet the demo gate. |
