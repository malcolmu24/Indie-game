# Marketing Plan: Steam Page, Discord, Demo Trailer

Owner: Dante Wright (Narrative & Community). Dates follow Grace's demo plan ([PR #3](https://github.com/malcolmu24/Indie-game/pull/3)): feature freeze Dec 24, RC Jan 5, demo handoff Jan 8, demo live Jan 9.

**Demo scope (playable, Malcolm 2026-12-09):** 1 dungeon, exactly 1 boss: Leona Valli (Italy, tailored outerwear), met at her demo venue, the Kiln Office in Glassworks (Lena's hub layout), a rank-gated contract, the reputation-scaled persuasion spinner, a small clothing shop, bottom-middle HUD. Built in Godot 4.
**Teased only (full game):** Jun (cut from the demo), Nadia, Rui, Tess, drivable cars (cut from the demo per Ava's GDD), territory sim, mafia buyouts. Marketing never presents teased content as playable in the demo.
Bosses come from `docs/narrative/narrative-premise-and-bosses.md` and Ava's demo GDD ([PR #11](https://github.com/malcolmu24/Indie-game/pull/11)). Countries are real origins and the groups are fictional. No national accents or stereotypes in any copy, voice or art.

| Boss | Faction / origin | District → product | Hard to deal with | Marketing status |
|---|---|---|---|---|
| **Leona Valli** | The Margin Office / Italy | Switchyard Row → tailored outerwear; demo venue: Glassworks (Kiln Office) | Precision (amber square) | **Playable in demo.** Face of every demo asset. |
| Jun Takeda | First Shift / Japan | Glass Mile → neon signage and shop lamps | Pace (cyan bolt) | Teased (full game). |
| Nadia El Mansouri | The A-Side / Morocco | Coda Court → portable radios | Focus (violet triangle) | Teased (full game). |
| Rui Nascimento | The Switchback Club / Brazil | Spoke Terrace → performance tires | Adaptability (coral bent arrow) | Teased (full game). |
| Tess Mercer | The Last Pour / Canada | Quay Locks → roasted coffee | Nerve (mint hourglass) | Teased (full game). |


## Positioning

- **One-liner:** A 3D pixel-art monster slayer who fights through the dungeons under Vesper Quay and sweet-talks five rival mafia bosses into trade contracts.
- **Hook:** Combat earns you the right to talk; talking is where you win.
- **Pillars to show in every asset:** dungeon combat, the persuasion spinner, five distinct bosses, gold spent on style (clothes in the demo; drivable cars teased).
- **Tone (Ava):** stylish crime comedy, not grim. Charm and nerve win as much as swords. Each boss is hard to deal with in one clear, readable way. Every Steam line, Discord post and trailer beat is checked against this.
- **Comparable titles (for tags and pitch copy):** action roguelite dungeon crawlers + crime/negotiation games. Confirm final comps with Ava.

## 1. Steam store page

### Setup
| Step | Owner | Due | Notes |
|---|---|---|---|
| Register Steamworks account and pay Steam Direct fee | Malcolm (Nora tracks) | Week 1, by 2026-12-15 | $100, **approved**. Malcolm registers and pays himself; everything below waits on it. |
| Tax/bank info in Steamworks | Malcolm / Nora | 2026-12-15 | Required before the page can publish. |
| Store page draft (copy, tags, assets) | Dante | 2026-12-16 | Copy below; assets from Kai. |
| Submit page for Valve review | Dante | 2026-12-17 | Review takes a few business days. |
| "Coming Soon" page live, wishlists open | Dante | ~2026-12-22 | Page must be public at least 2 weeks before any release. |
| RC build uploaded to the demo app for Valve review | Marcus / Grace | 2027-01-05 | Demo also needs Valve review; submitting the RC leaves buffer. |
| Final handoff build swapped in | Marcus / Grace | 2027-01-08 | |
| Demo live on the store page | Dante | 2027-01-09 | |

### Copy (drafts)
- **Short description (≤300 chars):** "Slay monsters, survive the dungeon, and climb the Slayer Rank until five rival mafia bosses want you on their payroll. Then flatter, bluff and charm your way into their trade empires. Your sword gets you in the room; your nerve closes the deal."
- **Long description sections:** Fight (random mob spawns, Slayer Rank) · Deal (contracts, reputation, the spinner) · Five Bosses (one line each: Leona wants precision, Jun wants pace, Nadia tests your focus, Rui tests adaptability, Tess tests your nerve; Leona marked "in the demo", the rest "full game") · Live the Life (clothes now; drivable cars coming in the full game) · What's in the demo (the playable list above) vs. coming in the full game (the teased list).
- **Tags (pick ≤20, top 5 matter most):** Action, Pixel Graphics, Dungeon Crawler, Crime, Singleplayer, 3D, Roguelite (if runs reset), Character Customization, Driving, Comedy, Dark Humor, Stylized.

### Store assets (Kai, art; Sofia, captures)
| Asset | Size (px) |
|---|---|
| Header capsule | 920 × 430 |
| Small capsule | 462 × 174 |
| Main capsule | 1232 × 706 |
| Vertical capsule | 748 × 896 |
| Library capsule | 600 × 900 |
| Library hero | 3840 × 1240 |
| Library logo | 1280 wide (transparent PNG) |
| Screenshots | 5+ at 1920 × 1080, gameplay only |

Capsule art: the slayer, sword on shoulder and grinning, with Leona Valli in front (amber square motif) and the four rivals as silhouettes with one readable trait each; bright and stylish, not grim; logo readable at small capsule size. Verify current sizes in Steamworks before export.

## 2. Discord community

### Structure
- **Info:** `#welcome` (rules + role pick), `#announcements`, `#devlog`, `#roadmap`.
- **Community:** `#general`, `#screenshots-and-clips`, `#fan-art`, `#pick-your-boss` (lore + faction debate), `#memes`.
- **Voice:** playful, witty crime-comedy; posts read like a smooth talker, not a grim dungeon crawler.
- **Demo:** `#demo-feedback`, `#bug-reports` (template: build, steps, expected, actual), `#suggestions`.
- **Voice:** one hangout channel, one stage channel for dev Q&As.
- **Roles:** Dev Team, Moderator, Playtester, plus five faction roles chosen in `#welcome` (Margin Office, First Shift, A-Side, Switchback Club, Last Pour) — fans pick a side.

### Setup and moderation
- Free tier, no paid bots. Use Discord's built-in onboarding, AutoMod and role selection.
- Mods: Dante (lead) and Grace (QA, owns `#bug-reports` triage into the tracker).
- Rules: no spoilers outside spoiler tags, no piracy, no harassment, bug reports use the template.

### Content cadence
- 2 devlog posts/week (Tue/Fri): rotating dev spotlights (art, audio, combat, a boss reveal).
- Boss reveals: one boss per week leading to the demo (Leona first as the demo boss, then Jun, Nadia, Rui and Tess as "coming in the full game"), each built around their one difficult trait plus a line of dialogue, cross-posted to social.
- Demo week: daily feedback roundups, a stage Q&A with Ava and Marcus.
- Permanent invite link goes on the Steam page, trailer description and social bios.

### Growth targets (demo launch)
- 150 members, 500 wishlists by 2027-01-09. Revisit after launch.

## 3. X (posts and replies)

Account: one studio account, `@` handle matching the game title (claim it Week 1, free). Bio: one-liner + Steam wishlist link + Discord invite. Pinned post: the latest trailer or Steam page link.
Owner: Dante writes, posts and replies. Ava signs off on boss reveals and trailer posts. Grace hands bug reports from X over to the tracker. Free organic posting only, with no paid promotion unless Malcolm approves it.

### Posts
- **Cadence:** 4–5 posts/week, plus quote-posts of the Discord devlog. Post 1–2 pm or 6–8 pm ET on weekdays, when most players are online.
- **Every post** is in the crime-comedy voice and has a visual (GIF or 5–15 s clip from the Godot 4 build, key art, or a screenshot). It carries one call to action at most: wishlist, Discord or demo. Use 1–2 hashtags at most.
- **Content pillars (rotate):**
  | Pillar | Example | Frequency |
  |---|---|---|
  | Gameplay clip | Slayer clears a room, bottom-middle HUD visible | 2/week |
  | Boss reveal | Leona first ("in the demo"), then the 4 rivals as "full game" | 1/week, matches the Discord reveal |
  | Dev spotlight | Kai's pixel shader, Eli's spinner sting, Lena's Glassworks graybox | 1/week |
  | Community | Fan art repost (with credit), "pick your boss" poll, caption-this | 1/week |
- **Weekly hashtag days:** `#ScreenshotSaturday` (Sat) and `#IndieDevHour` (Wed evening). Add `#PixelArt` or `#GodotEngine` when the post fits.
- **Draft posts:**
  - Announce (Steam page live): "Slay monsters. Survive the dungeon. Then sweet-talk five mafia bosses who hate each other. Wishlist now: [Steam link]"
  - Leona reveal: "Meet Leona Valli. She'll pour you tea and audit your contract. Precision is her love language. Playable in the demo, Jan 9."
  - Spinner clip: "Reputation makes the target bigger. Charm does the rest. [clip of the spinner landing]"
  - Rival tease: "Four more bosses. Four more ways to lose an argument. Coming in the full game."
  - Demo launch: "The demo is LIVE. One dungeon, one very exacting boss, and one excellent coat. [Steam link]"
- **Never post:** teased content presented as demo gameplay, unannounced dates, national stereotypes, or bugs shown off as features.

### Replies
- **Speed:** within 24 h on weekdays. On the trailer day and demo week, check every 2–3 h, 9 am–9 pm ET.
- **Voice:** warm and witty, in the game's tone. Reply as the studio, never as a boss character, so nobody mistakes a joke for official info.
- **Reply playbook:**
  | They post | We reply |
  |---|---|
  | Praise / hype | Thank them by name and add one specific detail ("Leona approves. Barely."). Like it and repost the best ones. |
  | Question about release, price or platforms | Give only facts already in the plan: Steam (PC), demo Jan 9. Otherwise: "Not announced yet; wishlist or join the Discord to hear first." |
  | Feature request | "Love it, noted," then log it in Discord `#suggestions`. Promise nothing. |
  | Bug report | Thank them, then ask for their build and steps, or point them to Discord `#bug-reports`. Grace logs it. |
  | Fan art / clips | Reply with thanks, and quote-post with credit after asking permission. |
  | Criticism (art, combat, tone) | Acknowledge it once and politely without arguing ("Fair, thanks for trying it"). Pass recurring themes to Ava. |
  | Trolls, bait, harassment | Don't reply. Mute; block for slurs or harassment. |
  | Press / creator outreach | Move to DMs or email and loop in Malcolm. Don't promise keys or embargoes publicly. |
  | Comments on the demo/full-game split, missing cars, or the bosses | Be clear and honest: "The demo has Leona; the other four and cars come in the full game." |
- **Escalate to Malcolm** before replying to anything about money, legal matters, partnerships, or a controversy.

### Targets (demo launch)
- 300 followers, plus Steam wishlists that X drives (tagged with a UTM-style link), by 2027-01-09.

## 4. Demo trailer

- **Length:** 60–75 s, 1920 × 1080 @ 60 fps; also a 15 s vertical cut for social.
- **Tone:** upbeat, stylish crime comedy; music with swagger (Eli), not grim.
- **Rule:** real gameplay on screen in the first 5 seconds; no long logos.
- **Owners:** Dante (script, edit), Sofia (Godot 4 in-engine captures, camera), Eli (music + SFX mix), Kai (title card, logo), Ava (final sign-off).

### Beat sheet
| Time | Beat | Shot |
|---|---|---|
| 0–5 s | Hook (demo) | Slayer cuts through a mob mid-dungeon. |
| 5–15 s | Dungeon (demo) | Random spawns, HUD at bottom middle, escape with loot. |
| 15–22 s | Rank up (demo) | Slayer Rank climbs; the rank-gated contract unlocks. |
| 22–30 s | Leona (demo) | Leona Valli's full intro: tea, paperwork, her precision shown as the narrower amber window, one dry line delivered like a subtotal. |
| 30–40 s | Rivals (teased) | Jun, Nadia, Rui, Tess as quick key-art flashes with their trait symbol, "Full game" tag on screen. |
| 40–52 s | Persuasion (demo) | Against Leona: slayer's smooth line, spinner spins, colored section widens with reputation, lands. Leona signs; the signed notice posts, with one rival reaction. The comic peak. |
| 52–57 s | Payoff (demo) | Buy a new suit in the clothing shop. |
| 57–62 s | Coming later (teased) | Heist-movie exit in a car, territory map, buyout; "Full game" tag on screen. |
| 62–70 s | CTA | Logo, "Play the demo now / Wishlist the full game", Discord link. |

Teased shots are labelled on screen and use key art, concept renders or work-in-progress footage, never implied as demo gameplay.

### Schedule
| Step | Due |
|---|---|
| Script + shot list final; teased-content key art requested from Kai | 2026-12-18 |
| Capture pass on the Dec 24 freeze build | 2026-12-26 – 2027-01-02 |
| Rough cut | 2027-01-03 |
| Re-capture any changed shots on the RC build | 2027-01-05 |
| Music/SFX + final cut | 2027-01-07 |
| Upload to Steam page, YouTube, Discord | 2027-01-08 (handoff day) |

Risk: capture depends on the freeze build being stable. Fallback: replace unstable shots with key art + an on-screen text line (the demo has no voiced dialogue).

## 5. Launch timeline

| Week | Milestone |
|---|---|
| Week 1: Dec 9–15 | Malcolm registers Steamworks and pays the approved $100 fee (Nora tracks); X handle claimed and bio set; Discord built; positioning signed off by Ava. |
| Week 2: Dec 16–22 | Store page submitted and live (Coming Soon); Discord opens; Leona reveal (Discord + X, Steam announce post pinned on X); trailer script locked. |
| Week 3: Dec 23–29 | Dec 24 feature freeze; trailer capture starts on the freeze build; Jun and Nadia teasers. |
| Week 4: Dec 30–Jan 5 | Capture and rough cut; Rui and Tess teasers; Jan 5 RC uploaded for Valve demo review. |
| Launch: Jan 6–9 | Final trailer cut Jan 7; Jan 8 handoff build and trailer upload; demo live Jan 9. |
| After | Apply for the next Steam Next Fest with the demo (check deadlines in Steamworks). |

## 6. Budget (all spend needs Malcolm's approval via Nora)

| Item | Cost |
|---|---|
| Steam Direct app fee | $100, **approved** (Malcolm pays) |
| Discord, YouTube, X and other social accounts | $0 |
| Stock/licensed music for trailer | $0 (Eli composes) |
| Optional: small paid social boost at demo launch | up to $100, **not approved**; plan assumes $0 |
| **Total** | **$100 approved; $100 more only if Malcolm approves the boost** |
