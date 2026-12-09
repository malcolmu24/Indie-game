# Slayer demo: gameplay prototype plan

- **Owner:** Priya Nair, Gameplay Programmer
- **Target:** Windows x64 demo, Jan 8 handoff ahead of the Jan 9, 2027 deadline
- **Stack:** Godot 4 approved; use Marcus’s [merged scaffold](scaffold-quickstart.md) and the pinned Godot version.

## Playable route

Start at the Slayer Desk in the Market hub ([Breakwater Ward blockout](level-design/hub-city-layout.md)) → enter the Canal Gate dungeon on a free hunt → extract with four kills to reach Proven → take Leona Valli’s repeatable **Clear** job at the Glassworks Kiln Office → complete two Clears to reach Trusted → resolve Leona’s spinner → buy the **Margin Coat** at the kiln-side shop → see the end card and return to free play. A miss never blocks the purchase or the ending. A player can spin before reaching Trusted if eligible.

Ship one pedestrian hub, one fixed three-room dungeon, two mob types, one sword and tonic slot, one playable boss (Leona at Glassworks), one trade offer and one paid cosmetic. Other bosses are not playable in this demo. Follow the [demo GDD](demo-gdd.md) for gameplay rules and [Grace’s delivery plan](demo-plan.md) for gates. Target **30–42 minutes** for the minimum path; retries and optional progression can extend the first session.

## 1. Third-person combat

**Question:** Can a first-time player read both enemy tells, dodge and counter without fighting the controls?

- Use the scaffold’s `CharacterBody3D` player with Jolt physics and a fixed-angle orthographic follow camera. Keep movement and hit detection on simulation transforms; the art pipeline snaps only the render camera. Prototype responsive movement, sword facing and recovery, directional dodge and one healing item; no lock-on, combos or gear stats.
- Start each run at **100 HP**, with one **35 HP** tonic that does not carry over. Sword hits deal **30**; a **60 HP Skitter** telegraphs a fast **15-damage lunge**, and a **90 HP Brute** telegraphs a slower **25-damage slam**. Dodge avoids damage during the roll with a **1-second cooldown**. Tune telegraph, reach, hit and recovery windows in playtests.
- Use the scaffold’s InputMap. Move: **WASD / left stick**; attack: **left-click or F / X**; dodge: **Space / B**; interact: **E / A**; tonic: **Q / Y**; pause: **Esc / Menu**. Keep on-foot and modal inputs separate.
- **Lena and Jonah:** Provide room bounds, spawn anchors and simple authored paths where needed; validate reachability around cover. **Sofia, Kai and Eli:** Supply blockout silhouettes, readable tell/contact poses and distinct impact cues. **Grace:** Check both devices, corners, misses and lethal damage.
- **Acceptance:** A whiff deals no damage, one swing never double-hits the same mob, dodge avoids a correctly timed hit, and death ends the run once. Aim for four of five first-time players to dodge a tell and land a counter unaided within three encounters.

## 2. Dungeon extraction and repeatable Clear

**Question:** Do varied encounters give players a reason to replay without making extraction or a contract depend on a lucky draw?

- Use one fixed layout with three combat rooms, two mobs per room, one entrance and one exit. Clear room one to open the exit junction; rooms two and three branch from it. Players can leave after two kills, stay for four or attempt all six. Use **E / A** at the exit while alive. Target **7–10 minutes** for a first-time run including briefing and results.
- On first room entry, draw each occupied slot independently **50/50 Skitter or Brute**, with replacement. Use the run seed and room/spawn IDs; do not reroll on re-entry. Contract state, quota, rank, reputation and what the player is looking for never affect the draw. Use reachable authored slots away from entry and extraction.
- Bank **20 + 5 × kills** Slayer XP (SXP) and **25 gold** on living extraction. A successful Clear adds **15 SXP**, **55 gold**, **+20** Glassworks reputation and one fresh proof token (cap one). Short extraction grants only the base rewards; death grants none. A failed active Clear applies **−5** issuer reputation, clamped to **0–100**, and does not consume banked proof.
- Rank is derived from lifetime SXP: **Unknown 0**, **Proven 40**, **Trusted 150**, **Headliner 300**. At Proven, accept or cancel one Clear before entering; lock its issuer and quota in the dungeon. **Any four mobs** plus living extraction complete it. Clear the active job on return and offer it again. Pay at most once per successful expedition, not once per contract type.
- **Jonah and Lena:** Expose seed replay and the validated fixed layout. **Priya:** Own combat-to-run results, rank, objective and reward updates. **Grace:** Test threshold boundaries, early extraction, short quota, death after filling quota, repeated exit input and a second completed Clear. Recap base and contract rewards separately.
- **Acceptance:** Across 20 fixed seeds, holding dungeon inputs fixed, counts, types and slots match with and without Clear; across seeds, draws vary. All-Skitter and all-Brute fixtures both support the quota. A four-kill free hunt gives **40 SXP**; two four-kill Clears add **55 SXP** each, reaching Trusted at **150** and **40** Glassworks reputation if no jobs failed.

## 3. Leona’s persuasion spinner

**Question:** Can the player see how more successful work gives them a better shot at signing?

- Offer preview shows the district and product license, exact odds and Leona’s **−12 percentage-point** precision penalty. The wheel uses an amber square labeled **Sign** and a distinct patterned **No Deal** section. Keep the wheel’s math independent of animation and any other faction’s reputation.
- Require **20+** Glassworks reputation and one fresh proof. With reputation `R` and penalty `D`, use the [GDD rule](demo-gdd.md#persuasion-spinner-and-trade-rights): `T = clamp(2000 + 60 × R − 100 × D, 1500, 8000)`. Draw a uniform integer `u` from 0–9999 on a separate spinner RNG stream; `u < T` signs. Draw the Sign arc at `T / 10000` of the circle and animate to the drawn bin midpoint over about two seconds. For Leona, the first and second Clears give **20%** and **32%** odds if neither was followed by a failed job.
- Confirm with click or **Space / A** after selecting the offer; backing out of preview spends nothing. Commit proof consumption and outcome together on Spin, before animation. Ignore repeat input; reduced motion can skip animation, not the result. A miss spends proof but not gold or reputation. A fresh Clear enables another attempt and updates the next preview.
- A signature grants **40 gold once** and posts a static notice that Jun’s Glass Mile and its neon signage and shop-lamp license pass to Leona, with one rival reaction. No simulated territory economy or new district interactions.
- **Dante, Kai and Eli:** Supply Leona’s terms, outcome copy, labeled wheel and feedback cues. **Jonah and Grace:** Inject draws at `T−1` and `T`, cover clamp endpoints, a quit mid-spin, both outcomes and repeated input. Verify pointer, label and persisted result agree; at least four of five playtesters should be able to explain why the Sign arc grows.

## 4. Coat shop and checkpoint saves

- Sell one paid cosmetic, the **65-gold Margin Coat**; the **House Jacket** is the starting look. The shop stays open regardless of the spinner outcome. Use the hub’s interact action and a labeled purchase confirmation. Equip in the Market; the coat changes no stats or hitboxes.
- **Shop acceptance:** Sufficient or exact gold buys it and debits **65** once. Insufficient gold changes neither balance nor ownership; repeat input or relaunch cannot buy it again. The first free hunt plus one Clear covers the price without a signing bonus.
- **Jonah / Priya:** Wire gameplay to the scaffold’s `GameState` and `SaveManager`. Use one local slot; autosave at run entry and after results, purchase/equip and spin outcome. Persist SXP (derive rank), gold, faction reputation and proof, trade result, clothing ownership/equipped look and demo-goal flags. The entry checkpoint records the active job and expedition ID, not a playable mid-run save.
- **Save acceptance:** On relaunch after a completed Clear, spin or purchase, banked progress and the recorded outcome persist. Loading never pays out again. Relaunch after closing an unfinished dungeon returns to the hub and applies that expedition’s failure once, with no pending rewards. An interrupted spin cannot be rerolled.

## Godot integration and shared QA

- Build on the checked-in scaffold rather than waiting for another engine decision. Use the pinned Godot 4 version, typed GDScript, InputMap and authored scene/resource data. Keep seeded spawn, rank and spinner fixture checks in the existing gdUnit4 workflow.
- Use Forward+ and Sofia’s [640×360 virtual grid](art-tech-spec.md): render the world in a `SubViewport`, scale by nearest-neighbor at integer multiples and composite the HUD/UI outside the world target. Keep health bar, health number and tonic slot **bottom middle**; put quota and extract prompts elsewhere. Check 1280×720 and 1920×1080, both input devices, and feedback that does not rely on color or sound alone.
- **Grace:** Smoke the full loop on the packaged Windows x64 build; exercise failed runs and spins, repeated Clear, coat purchase and relaunch. Record build ID, device, expected result and seed/fixture when applicable. Use Marcus’s GodotSteam path only for approved Steam delivery; an internal Windows build needs no Steam session and does not prove Steam delivery.

## Schedule and cut decisions

| Window | Deliverable and exit check |
| --- | --- |
| Dec 9–15 | Build from Marcus’s Godot scaffold; prototype combat and extraction. Smoke a playable dungeon stub in the **Dec 15 Windows dev build**. |
| Dec 16–22 | Priya integrates rank, repeatable Clear, updated spinner odds and coat shop. Jonah hooks up checkpoint saves and QA fixtures. Prove the **Dec 22 graybox loop** from dungeon to shop with both outcome paths. |
| Dec 23–29 | **Dec 24 feature/content freeze.** Only fixes and essential integration after freeze. Smoke the Windows beta by **Dec 29**. |
| Dec 30–Jan 5 | Fix release-blocking gameplay and persistence defects and retest the packaged loop for the **Jan 5 release candidate** and go/no-go. |
| Jan 6–9 | Release buffer for blockers and retests only, with **Jan 8 handoff** ahead of the Jan 9 deadline. |

No critical work on Dec 25, Jan 1 or over release weekend. Keep the full Glassworks loop and negative paths; if integration slips, cut decorative hub dressing and portrait animation before core functions. Use blockout assets and simple, readable cues if art or audio is late.

## Post-demo: car driving

Cars are out of the January demo: no showroom, purchase UI or driving course. Later, prototype the Market Compact on a closed loop with arcade acceleration, steering, brake/reverse, garage entry/exit and a stuck reset. Start with one chassis and a simple chase camera; defer traffic, racing, tuning and vehicle combat.

**Spending:** The only approved expense is the **$100 Steam Direct fee**; Malcolm owns Steamworks registration and payment, tracked by Nora (Ops). Gameplay uses existing or free tools and placeholder assets. Do not assume paid Aseprite, car SFX or a social boost; route any additional spending through Nora for Malcolm’s approval.
