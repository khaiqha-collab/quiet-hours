# Quiet Hours — Full Storyboard

Act-by-act narrative and gameplay beat sheet for *Quiet Hours*, designed to be read alongside [GAME_DESIGN.md](GAME_DESIGN.md) and [CHARACTERS.md](CHARACTERS.md).

## Design North Star
- **Show, Don't Tell:** Malia's CSAR backstory, Ray's hospice care and secret wealth (silently willed to Malia), and the 5-cupcake outbreak vector are revealed *only* through environment, memorabilia, silhouettes, and brief natural interactions—never exposition dumps.
- **Core Thematic Inversion:** **Malia** (45, wheelchair-using former HH-60 CSAR pilot and wheelchair athlete) is the calm, capable, physically strong protector. **Danny** (12, able-bodied community-service kid) is clumsy, nervous, and prone to freezing up—until he grows into bravery to save her.
- **Body & Chair Continuity:** Most of the game is played in Malia's tuned, smooth everyday wheelchair so players feel it as an extension of her body. Losing it mid-game—forcing a vulnerable **crawl** followed by a heavy, squeaky **loaner chair**—creates a visceral mechanical and emotional dip, contrasting directly with Danny's *chosen* crawl later.
- **Unexplained Outbreak:** Neither Malia nor Danny ever learn what caused the outbreak. Only attentive players connect the mysteriously delivered box of 5 cupcakes to the four infected residents—making the final silent reveal land as both a clue and a chill.
- **Memorabilia (Option C — Hybrid Inspection):** Optional world props are never glowing checklists or lore dumps. Most memorabilia is **purely visual/diegetic**; only select warm, human props trigger a quiet single-line reaction from Malia or Danny. **Ray's will/hospice clues, the blank delivery log, the four cupcake liners, and anything involving the 5th cupcake remain strictly silent.**
- **Danny's Living Backpack:** Danny carries his real inventory (comic book, snack stash, spare lens cloth, community-service log/mom's note, small tools, spare 9mm mags) and **eats snacks from it autonomously** during calm beats—training the player to ignore the zipper and crinkle until the ending spill drops everything onto the dawn concrete.

---

## High-Level Structure

```mermaid
flowchart LR
    A["Act 1: Prologue<br/>('Quiet Hours')"] --> B["Act 2: First Contact<br/>(Gary → Walt, PTSD Beat)"]
    B --> C["Act 3: The Barrier & The Boy<br/>(Forced Crawl, Loaner, Bea, Lost Glasses)"]
    C --> D["Act 4: The Fighter & The Exit<br/>(Ray, Push-and-Reload, Cupcake Twist)"]
```

---

## Act 1 — Prologue: "Quiet Hours" (Pre-Outbreak)

**Tone:** Warm, grounded, late-afternoon/dusk holiday shift. Most residents are away with family.  
**Control:** **Fully playable** as Malia in her smooth, tuned everyday wheelchair (no cutscene montage). **Danny** accompanies her actively on community service hours—awkwardly carrying supplies, bumping doorways, sniffling when nervous, and checking items off a clipboard.

### Beat 1.1 — Shift Opening & Environmental Props
- Players learn smooth everyday-chair movement (tile vs. carpet, silent braking, easy pivots) while rolling through the **Central Nurse's Station & Lobby** with Danny.
- **Show-Don't-Tell Props (Malia's station/locker):** Old HH-60 Pave Hawk squadron photo with a `"Mochi"` callsign patch tucked behind, a wheelchair racing medal, and a folded spam musubi wrapper. No tooltip or monologue explaining them.

### Beat 1.2 — The Mysterious Delivery (5 Cupcakes)
- A plain bakery box of **5 cupcakes** turns up at the front drop-off counter with no return address—just a generic holiday tag.
- Malia and Danny carry the box through the shift and share them out:
  - Malia pauses over the box, catches herself (sweet tooth restraint), and passes (*"Maybe later, Dan."*).
  - Each of the four residents receives one cupcake.
  - No camera zoom, no eerie sting, no mention of the missing 5th slot once the box is set aside.

### Beat 1.3 — Playable Check-Ins (All 4 Residents Alive)
1. **Walt Briggs (Hallway / Dining Edge):** Greets Malia with a big grin and his memorable **strong handshake grip**. Proudly talks about his three kids (eldest's kids, twin daughter's dog, twin son still looking for "the one").
2. **Beatrice "Bea" Caldwell (Dining Hall / Window):** Bluntly critiques the cafeteria food (written so the player quietly agrees), fumbles with her glowing latest-gen smartphone while Malia patiently helps, pauses to listen to birds singing outside, and warmly offers to **teach Danny piano**.
3. **Gary Kowalski (Memory Care Lounge):** Brief lucid flash where he's genuinely nice—lights up talking about hamburgers and old TV reruns—followed by a quiet slip where Malia helps straighten his crooked/misbuttoned shirt and double-checks his meds.
4. **Ray Okafor (His Room):** Dry humor, refuses pity, faint calm *hiss* of his wheeled oxygen tank and quiet rolling IV pole beside his chair. Subtle room details only attentive players catch: a **comfort kit**, a **POLST/DNR folder** on his nightstand, and an old factory/industrial-cooling recognition plaque (no exposition about hospice or his secret wealth/will). Gives Malia a rare quiet nod of respect.

### Beat 1.4 — Outbreak Trigger ("Quiet Hours")
- Dusk settles into quiet hours. A distant clatter and muted cough break the calm—no cheap jump scare.
- Emergency lockdown shutters drop over the front doors; overhead lights cut to flickering backup fluorescents.
- **Comms Cut:** Facility landlines and internet go dead. During the lockdown chaos, **Malia's phone breaks** (and Danny isn't allowed one). She pulls out her **compact flashlight**—useful in the dark wings, though infected residents (except nearly blind Bea) react to the beam.

---

## Act 2 — First Contact (Central Hub, Dining Hall & Memory Care)

**Tone:** Confusion shifting to intimate dread. Still in Malia's **smooth everyday chair**.  
**Core Mechanics Introduced:** Tinnitus & hearing aid system, visual cue reading, stealth/sound discipline, improvised combat, distractions, and tactical escapes.

### Beat 2.1 — Lockdown & Tinnitus Spike
- An early scuffle knocks Malia's hearing aid loose/dead. A high-pitched ringing loop and low-pass filter (`Ambient_SFX`) muffle the facility.
- Players rely on **visual cues**: shadows under doors, dust shaking from vents, flickering fluorescents.
- Restoring the hearing aid snaps crisp spatial audio back—instant relief paired with sudden dread when a sound is *closer* than expected.

### Beat 2.2 — Malia's Light PTSD Beat
- Inside a narrow service corridor, a **loud banging vent** and **spinning emergency shadow** spike her tinnitus—triggering a grounded, 2–5 second echo of the shootdown (shallow breath, white-knuckled push-rims, tight vignette).
- **Danny** awkwardly reaches for her shoulder, snapping her back to the present. Subtle, humane, never melodrama—and the first tiny spark of Danny stepping up.

### Beat 2.3 — First Infected: Gary (The Lurker — Memory Care Lounge)
- Quiet, eerie discovery: **Gary** sits motionless facing a **static-glowing TV** in his crooked, misbuttoned shirt and mismatched slippers. Subtle idle scratching before he reacts.
- If approached too closely, he lunges.
- **Signature Behavior (Chase-Forget):** Mid-pursuit, Gary can suddenly **forget** Malia and Danny—halting, blinking in confusion, and drifting back toward a chair or the TV. Both unsettling and heartbreaking.

### Beat 2.4 — Second Infected: Walt (The Wanderer — Main Corridor & Dining Hall)
- **Walt** patrols the loud tiled corridor on a loop like his old mail route (distinct cap/satchel silhouette and steady gait). Hyper-reactive to squeaks and dropped keys.
- Reaches out with that haunting echo of his **strong handshake grip**.

### Beat 2.5 — Tactical Combat, Distractions & Escapes
- Players aren't helpless: Malia mixes **improvised weapons/tools** (medical gear, dining-hall hardware, fire extinguisher stun/shove) with **stainless-steel distractions** (pulling Walt off-route), door-wedging with footrests, wet-spill wheel drift, and carpet strips to break line of sight.

---

## Act 3 — The Listener, The Barrier & The Boy (PT Wing & Rec Room)

**Tone:** Vulnerability, contrast, and Danny's turning point.

### Beat 3.1 — Malia's Forced Crawl → Squeaky Loaner Chair
- Pushing into the PT Wing / transition corridor, an ambush damages or separates Malia from her everyday wheelchair.
- **Forced Crawl:** Malia must briefly **crawl** using her strong upper body—heavy, slow, physically vulnerable—to reach safety.
- She pulls herself into a **heavy, sluggish, squeaky facility loaner chair**. Every hard turn groans on tile; braking and acceleration feel painfully worse than Acts 1–2, reinforcing how deeply a good chair is an extension of her body.

### Beat 3.2 — The Wheelchair Barrier (Contrast: Forced vs. Chosen Crawl)
- Malia reaches **collapsed stairs / a blocked service elevator**—a hard barrier a wheelchair cannot pass.
- **Danny's Turn:** Directly contrasting Malia's *forced* crawl moments earlier, Danny *chooses* to crawl and squeeze through **overhead vents and a narrow service catwalk** to unlock the bypass/lift from the far side and save her.

### Beat 3.3 — Bea (The Listener — Rec Room & PT Wing)
- Nearly blind (**ignores Malia's flashlight**), head tilted sharply to listen, curled arthritic fingers tapping walls and railings in her torn burgundy/plum or cream cardigan/blouse.
- **Creepy Smartphone AI & Objective:** Faint cool screen glow leaks from her hand/pocket while her hated smartphone chimes cheerful, polite phrases out of context (*"I didn't quite catch that,"* *"Reminder: 3:00 PM"*). Because facility comms are dead, Malia's phone is broken, and Danny isn't allowed one, **Malia must recover Bea's phone** to call for help.
- Tactical counters: lure her away with **kitchen timers, music boxes, or the rec room piano**. She briefly pauses near a window when birds sing outside.

### Beat 3.4 — Danny's Lost Glasses Sequence
- During a tense beat with **Bea**, Danny's clumsy physicality kicks in—uneven footsteps, bumping clutter, sniffling, hold-breath/calm-down beat—and he knocks his **glasses** off.
- Heavy blur shader reduces the room to abstract shapes of light and shadow.
- Danny relies on Bea's polite AI chimes, the faint phone glow, and his **comic-nerd attention to detail** (remembered room layouts, color shapes, and landmark patterns from Act 1) to recover his glasses, evade Bea, and unlock the bypass for Malia.

### Beat 3.5 — Reunion
- Danny opens the bypass from the far side and reunites with Malia—visibly shaken, sniffling less, no longer hiding behind her. (Malia recovers/rejoins her tuned everyday chair before the final push, restoring that hard-won smoothness for the climax.)
- **No Signal Inside:** With Bea's phone secured, Malia checks the screen—**zero bars inside the locked-down facility**. Calling for help means pushing through Act 4 and getting out the basement service exit to reach open air and signal.

---

## Act 4 — The Fighter, Co-op Combat & The Ending Twist

**Tone:** Earned grit, tragic finality, cold-dawn relief, and a silent chill.

### Beat 4.1 — Ray Okafor (The Heavy — Master Keycard Standoff)
- Approaching Ray's wing / service corridor, players hear him before seeing him: the towering jagged **rolling IV pole** slamming doorframes, the erratic low-battery infusion pump *beep... beep...*, and the ragged echoing **oxygen cart** *hiss... clank... scrape*.
- **Direct Standoff:** Ray forces open a lightly barricaded door. Malia uses cover plus a grounded **9mm sidearm** (scarce magazines saved from Acts 1–3, with emergency rounds in the arena to prevent soft-locks) and improvised gear to stagger him while Danny ducks in to free the tangled **master keycard** from his IV pole/cart. Locking the wheelchair brakes (`Space`) braces shots for steady aim; firing unbraked pushes the chair back and widens spread.
- **Hospice Echo (Ray's Death):** Over the course of the fight, **Ray is killed**—letting him finally rest. The infusion pump's uneven *beep* falters out and the oxygen *hiss* fades, a quiet visual/audio nod to the hospice room he refused to let define him. (His secret wealth and will to Malia remain unspoken environmental hints only.)

### Beat 4.2 — Co-op Push-and-Reload Climax (Service Corridor & Lift)
- Using Ray's master keycard to start the **service lift / exit corridor** triggers a final rolling gauntlet toward the exit.
- **Two-Person CSAR Unit:** **Danny pushes Malia's wheelchair** around cover while she aims, braces against recoil, and fires back down the corridor until the service exit door clears. The player **presses a button to call Danny for a reload**, managing timing and cover so he isn't exposed when handing over a fresh mag.

### Beat 4.3 — Escape & The 5th-Cupcake Twist (Backpack Spill)
- Malia and Danny stumble out through the service exit into cold dawn air—no sirens, no cavalry, just quiet exhaustion and survival.
- Neither character knows what caused the outbreak.
- **Final Image (Silent Reveal):** Danny drops his backpack in exhaustion. It tips over and **spills across the concrete**—the familiar dog-eared comic book, crumpled snack wrappers, spare lens cloth, community-service clipboard, empty mag pouch, and… **the 5th cupcake** (still sealed, slightly smushed), sitting right in the middle of the junk he's been digging through all night.
- No zoom. No horror sting. No dialogue. Just wind and stillness.
- **The Casual Pack-Back-In:** Danny crouches down and **puts everything back inside**, one by one—including casually scooping up the cupcake and tossing it right back in with the rest of his snacks before zipping the bag shut. Hard cut to black.

---

## Autonomous Snack Beats (Danny's Backpack Conditioning)
Danny reaches into his backpack and eats snacks on his own during quiet/recovery beats so the player tunes out the zipper and crinkle before Act 4's reveal:
- **Act 1 (Prologue):** Chews nervously while waiting at the front desk or checking off his clipboard.
- **Act 2 (Safe Hub / Post-PTSD Beat):** Unzips the bag after a scare or at the Nurse's Station—rummaging past something unseen and pulling out a crinkling wrapper.
- **Act 3 (Post-Reunion):** Shaking hands, pulling a squashed snack out to ground himself after surviving Bea and recovering his glasses.
- **Act 4 (Calm Breath Before the Lift):** One quick bite right before the push-and-reload climax—same bag he reaches into for Malia's fresh 9mm magazines.

---

## Beat Checklist (Coverage vs. Design Pillars)
- [x] Pre-outbreak playable interactions with all 4 residents + Danny
- [x] Show, don't tell (Malia's CSAR/sweet-tooth memorabilia, Ray's hospice clues & unspoken wealth, unexplained cupcake vector)
- [x] Option C memorabilia (mostly purely visual/diegetic; quiet 1-line reactions on warm human props; Ray's will/hospice and cupcake clues strictly silent)
- [x] Danny's living backpack inventory + autonomous snack beats across Acts 1–4
- [x] Thematic inversion (calm strong veteran ↔ clumsy growing kid)
- [x] Smooth everyday chair → forced crawl → squeaky loaner chair → recovered chair for finale
- [x] Malia's light PTSD beat (vent bang + spinning shadow + Danny grounding her)
- [x] Wheelchair-barrier sequence (Danny's *chosen* crawl contrasting Malia's *forced* crawl)
- [x] Danny's Lost Glasses sequence (blur shader + Bea's AI/glow + comic-nerd memory)
- [x] Distinct infected silhouettes/behaviors (Walt handshake grip, Bea smartphone AI + birds, Ray IV pole/oxygen cart + hospice death, Gary static TV + chase-forget)
- [x] Co-op push-and-reload climax
- [x] Ending twist (backpack spills onto dawn concrete; Danny casually packs the uneaten, sealed, slightly smushed 5th cupcake back in with his snacks)
