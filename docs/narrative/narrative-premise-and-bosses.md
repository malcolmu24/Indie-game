# Narrative premise and five boss dossiers

Boss origins, districts, product licenses, and negotiation rules follow Ava Chen’s demo GDD ([PR #11](https://github.com/malcolmu24/Indie-game/pull/11), `docs/demo-gdd.md`). The countries are real places of origin; the factions are fictional and operate in Vesper Quay. The comedy comes from the bosses’ habits and rivalries, not their nationalities or accents.

## Narrative premise

In Vesper Quay, five rival mafia bosses own the city one deed at a time. Control of a district comes with the exclusive right to sell its signature goods. Beneath those districts are dungeons; the monsters that turn up there have no respect for a property line. Whenever a stairwell becomes unusable, workers stop showing up and stock sits undelivered. The bosses can sign all the exclusivity clauses they like. They still need someone who can go downstairs and come back alive.

You’re an independent monster slayer, good with a blade and better at pretending your coat wasn’t bought on credit. You start as hired muscle and set out to become the one person all five bosses will sign a trade contract with. None wants to be the first to give you a good deal. None wants to be the last to find out you got one. The bosses take districts from each other, and the associated sales rights go with the deed. You profit by staying useful on both sides of a feud, but a victory at one table gives the next boss something to bring up.

### How the story plays

1. **Get a reputation for coming back.** Enter a dungeon, kill mobs, and get out alive to earn Slayer Rank. Mobs spawn randomly regardless of what the player is looking for: contracts neither select nor bias the spawns. The job is to kill the mobs that actually appear and survive the run.
2. **Turn rank into work.** Rank unlocks mafia jobs because the bosses want proven slayers. Completing a job earns gold and reputation with the hiring family. Rank gets you the invitation; that family’s reputation determines how much goodwill you bring into the room.
3. **Turn work into a signature.** Bring fresh proof of a completed job to the boss and spin for the deal. Reputation with that boss widens the Sign section, increasing the chance of success. The offer preview explains the boss’s one rule and shows the exact odds before you commit; there’s no timing test. If the deal signs, you broker the transfer of the rival district and its exclusive license together to the signing boss. If it misses, take another job to earn fresh proof. Gold buys clothes, and in the full game, drivable cars: the first things you own in a city that likes to remind you who owns everything else.

### Tone and scope

- **Stylish crime comedy, not grim crime drama.** Neon reflected in wet pixel-art cobbles, immaculate clothes, and a boss more offended by a ruined receipt than by a torn cuff. The joke is how seriously everyone takes their peculiar rules; the danger downstairs is real without gore.
- **Charm and nerve matter as much as swords.** Fighting earns the meeting. Keeping your composure when the boss changes the temperature earns the signature. The slayer is quick-witted, not glib: one sharp line, then let the boss respond.
- **Demo scope (January 9, 2027):** Leona is the only playable boss. She offers her Clear job and negotiates at the Kiln Office in Glassworks. The player reaches Trusted, buys the coat, and resolves a spin with Leona; a miss doesn’t block the ending. A signature posts a static trade notice transferring Glass Mile and its neon signage and shop-lamp license from Jun to Leona, with one rival reaction. Jun, Nadia, Rui, and Tess are playable only after the demo.
- **Demo copy in data:** Leona's Kiln Office lines, Clear job copy, spin outcomes, and the Glass Mile notice with Jun's reaction live as typed Resources in `data/dialogue/`. Edit lines there; `tools/validate_data.gd` rejects empty lines and characters the UI font cannot draw.
- **Post-demo:** The slayer can buy out mafia groups and become the employer other slayers approach for contracts. The city’s punch line reverses: now you have to trust the person who promises to come back up the stairs.

## Five rival bosses

Each boss presents **one** readable challenge. Before Spin, the preview shows the exact odds and the labeled, patterned Sign and No Deal sectors; no rule moves the target afterward. Where a reply affects the odds, it does so only in the offer preview. High-reputation lines acknowledge work already done for that family.

### 1. Leona Valli — The Ledger

- **Country of origin:** Italy.
- **Organization:** The Margin Office.
- **Starting district:** Switchyard Row.
- **Exclusive product license:** Tailored outerwear.
- **Spinner/UI signature:** Amber · square.

**Backstory and personality.** Leona kept accounts for an alterations shop where customers paid in installments. A previous boss claimed the shop’s workers had been paid; Leona showed them the receipts that proved he’d paid himself instead. When they moved their business to her, she took over the district without closing the shop for a day. She still wears the first coat she bought on installment. Dry and exact, she offers tea and waits to see whether you put the cup on her paperwork.

**What makes her hard: precision.** She won’t let an approximate promise pass for a term. Her exacting terms impose a flat 12-percentage-point penalty, shown in the preview as a narrower Sign section. Reputation still widens it; there’s no extra test.

**What she wants and who’s in her way.** She wants the workroom stairs safe enough that cutters can return to their shifts. She wants the Glass Mile deed from Jun to add lamp rights to her portfolio: his workshops supply the lamps her tailors depend on, and she’s tired of his rush surcharge.

**Voice:** Complete sentences; no raised voice. She delivers the funniest word as if reading a subtotal.

- **Opening:** “You said ‘roughly safe.’ Which half of the staircase do you mean?”
- **Success:** “That is a promise I can put in ink. Pass me the good pen.”
- **Failure:** “Close is a measurement, not a signature.”
- **High reputation:** “Every job, a clean handover. For you, I leave the pen uncapped.”

### 2. Jun Takeda — The Rush

- **Country of origin:** Japan.
- **Organization:** First Shift.
- **Starting district:** Glass Mile.
- **Exclusive product license:** Neon signage and shop lamps.
- **Spinner/UI signature:** Cyan · bolt.

**Backstory and personality.** Jun built a one-person sign repair service by answering calls before shops opened. During a citywide blackout the district’s shopkeepers handed him their spare keys; he realized they already trusted him more than their landlord. Now he runs First Shift from the same tiny workshop. He’s generous with tools, cheerfully impatient with speeches, and knows all his apprentices’ names.

**What makes him hard: pace.** Jun interrupts to get to the decision, not to catch you in a lie. In the offer preview, the long preamble costs 10 percentage points; the one-line bottom line avoids the penalty. The preview shows both odds. There’s no timer or faster spin.

**What he wants and who’s in his way.** He needs someone to clear the basement route his crews use between workshops. He wants Coda Court and its radio rights from Nadia so he can sell the radios his crews already carry, instead of buying every replacement from her.

**Voice:** Short, upbeat, often in twos. He’s already reaching for his coat by the end of a line.

- **Opening:** “Price first. Heroic entrance second. Go.”
- **Success:** “Signed. Great. If we leave now, we can still beat the lunch queue.”
- **Failure:** “Missed it. No speech. Try me after shift.”
- **High reputation:** “My crew leaves your key on the hook now. That saves us a whole conversation.”

### 3. Nadia El Mansouri — The Package Deal

- **Country of origin:** Morocco.
- **Organization:** The A-Side.
- **Starting district:** Coda Court.
- **Exclusive product license:** Portable radios.
- **Spinner/UI signature:** Violet · triangle.

**Backstory and personality.** Nadia used to host a late-night call-in show from a room above a radio repair stall. The district’s traders would call her to settle disputes on air; eventually they paid for her time in person. She bought the stall before taking the deed. She’s a warm host who remembers what people actually asked for, even when they don’t.

**What makes her hard: focus.** Nadia offers genuinely attractive extras, hoping you’ll lose track of the one license you came to secure. Naming either labeled extra in the preview costs 8 percentage points; naming the requested license, which stays visible, avoids the penalty. You can change your answer before Spin.

**What she wants and who’s in her way.** She needs a slayer to reopen the service stairs below the repair stalls. She covets Spoke Terrace and its tire rights: Rui’s garage clients use her radios on road calls, and she wants a district to serve them directly rather than his commission on every sale.

**Voice:** The warmth of a radio host, the memory of a shopkeeper. She gives the add-ons more fanfare than the deal until the slayer names what matters.

- **Opening:** “Spoke Terrace’s tire license, a glovebox radio, or a weather report in my own voice. Tell me what you came for, before I start on the weather.”
- **Success:** “One sales agreement, no gift basket. I respect a listener who knows the song they called to hear.”
- **Failure:** “No tire license today. The weather report, I’m afraid, is also bad.”
- **High reputation:** “The repair stalls are open because of you. Tonight, no sales pitch before the terms.”

### 4. Rui Nascimento — The U-Turn

- **Country of origin:** Brazil.
- **Organization:** The Switchback Club.
- **Starting district:** Spoke Terrace.
- **Exclusive product license:** Performance tires.
- **Spinner/UI signature:** Coral · bent arrow.

**Backstory and personality.** Rui ran a garage that stayed open late for drivers on the night shift. When the previous owner called in the district’s debts, Rui bought them instead of closing the garage; now half the district thinks he did them a favor and the other half wants the old creditor back. He’s patient and likes a clean counteroffer more than a compliment.

**What makes him hard: adaptability.** Rui changes one term in the preview and shows the old and new terms side by side. A reply that acknowledges the revision avoids a 14-percentage-point penalty. The revision tests whether you’re listening; it changes neither the transfer nor the economy.

**What he wants and who’s in his way.** Monsters have cut his mechanics off from the inspection pits. He wants the Quay Locks deed and its coffee rights from Tess; a steady product with daily buyers would keep his garages afloat between big orders.

**Voice:** Slow setup, sudden pivot. Amused when someone counters him, quiet when they don’t.

- **Opening:** “I like your offer. Now tell me why I shouldn’t make it to you the other way around.”
- **Success:** “You took the bend without dropping the cargo. All right. We’re partners.”
- **Failure:** “We can agree on the terms. That doesn’t mean the terms agree with us.”
- **High reputation:** “My mechanics heard you coming back up. They cheered before they knew what you’d brought.”

### 5. Tess Mercer — The Walkaway

- **Country of origin:** Canada.
- **Organization:** The Last Pour.
- **Starting district:** Quay Locks.
- **Exclusive product license:** Roasted coffee.
- **Spinner/UI signature:** Mint · hourglass.

**Backstory and personality.** Tess kept a dockside café open between shifts. Her original partner spent a week haggling over a stalled shipment; she sold it cup by cup to the workers waiting beside it, then bought the partner out. Her office still has its original mismatched chairs. She is the least theatrical person at the table, which makes it hard to tell when she’s bluffing.

**What makes her hard: nerve.** Tess leaves a silence for you to fill. Offering a concession in the preview costs 18 percentage points; holding your terms avoids the penalty. Both replies show their odds. There’s no countdown or actual gold debit.

**What she wants and who’s in her way.** She needs the storage cellars back before the next coffee delivery. She wants Switchyard Row from Leona for the outerwear rights; her dock customers already buy their work coats there, and Tess would rather make the sale herself.

**Voice:** Calm and hospitable; lets silence do the pushing. No raised stakes after she’s named them.

- **Opening:** “Cream’s on the table. So’s your offer. Unless you’d like to make me a better one.”
- **Success:** “I’ll sign for the coats. The coffee’s on the house.”
- **Failure:** “No deal today. Finish your coffee. I don’t charge for the chair.”
- **High reputation:** “You kept my crew working. I saved you the chair that doesn’t wobble.”
