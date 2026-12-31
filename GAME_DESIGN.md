# Quiet Hours — Game Design Document

**Genre:** Intimate Survival Horror / Dual-Perspective Thriller  
**Engine:** Godot 4 (4.3+, GDScript, Forward+)  
**Target Platform:** PC (Steam)  
**Repository:** `khaiqha-collab/quiet-hours`  
**Character Bible:** See [CHARACTERS.md](CHARACTERS.md) for character names, backstories, voices, relationships, and gameplay hooks.  
**Storyboard:** See [STORYBOARD.md](STORYBOARD.md) for the full act-by-act narrative and gameplay beat sheet.

## Core Pillars
1. **Perspective as Gameplay:** Disability and sensory limits are the lens through which capable characters solve problems—never the monster or the punchline.
2. **Quality Over Quantity:** 4–6 named, unforgettable infected residents replace generic zombie hordes.
3. **Competence Under Pressure:** Tactical preparation, spatial awareness, and sound discipline beat run-and-gun combat.

## Story & Setting
An isolated, mid-sized assisted living facility is locked down after an infection turns the elderly residents. No rescue is coming through the front doors. Inside, a wheelchair-using war veteran refuses to leave a young boy behind and must escort him through the facility's wings to the basement service exit—navigating both the infected residents she used to talk to in the dining hall and the physical realities of her and the boy's senses.

## Playable Perspectives

### The Veteran (Primary Character)
- **Strengths:** Calm under fire, tactically trained, physically strong upper body. Checks sightlines before rolling out, uses wheelchair brakes silently, wedges heavy doors with footrests, improvises traps/distractions from medical gear.
- **Wheelchair Mechanics:**
  - *Surface Physics:* Tile is fast and loud (squeaks on hard pivots); carpet is slow and muffled; wet spills cause wheel drift.
  - *Environmental Constraints:* Stairs are hard barriers, forcing alternate routing, tense elevators, or sending the boy ahead to unlock bypasses.
- **Tinnitus & Hearing Aid System:**
  - High-pitched ringing loop + low-pass audio filter (`Ambient_SFX` ~600 Hz cutoff) muffles distant footsteps and groans.
  - Players lean on visual cues: shadows under doorways, rattling IV poles, dust shaking from vents, flickering fluorescent lights.
  - Restoring the hearing aid snaps crisp spatial audio back—instant relief and sudden dread when something is closer than expected.

### The Young Boy (Co-op Partner & Playable Segments)
- **Strengths:** Small, quick, squeezes through air vents, crawls behind toppled shelving, unlocks barricaded doors from the opposite side, climbs to reach high items.
- **Lost Glasses Sequence:** Heavy Gaussian / depth-of-field blur shader turns hallways into abstract shapes of light and shadow until he recovers his glasses.

## Named Residents (Enemy Roster)
| Resident | Archetype | Sensory Behavior | Tactical Counter |
| --- | --- | --- | --- |
| **The Wanderer** | Retired Mailman | Patrols main hallways on a loop; hyper-reactive to squeaking wheels and dropped keys. | Slow manual pushing on carpet; use supply carts, desks, or doorways to break line of sight. |
| **The Listener** | Former Pianist | Nearly blind; tracks echoes of doors, radios, and fast wheel turns. | Lure away using kitchen timers, music boxes, or the rec room piano. |
| **The Heavy** | Resident (Fighting Cancer, Medical Gear) | Slow but armored/imposing; forces open lightly barricaded doors; holds master keycard. | Distract into a corner or trap inside a locked wing. |
| **The Lurker** | Memory Care Resident | Sits motionless in dining chairs or beds until approached too closely. | Scan rooms carefully from doorways before rolling in. |

## Core Systems & Mechanics

### Combat & Escaping
- **Non-Lethal Until the Finale:** None of the named residents can be killed until the final-phase gunfight with **The Heavy**.
- **Combat to Escape:** Encounters with other residents allow defensive and tactical combat—staggering, shoving, breaking grabs, knocking back, or using improvised medical/facility tools—strictly to create openings to escape or trap them behind doors.
- **Light Resource Conservation:** Weapons, improvised tools, and ammunition exist and reward conservation (ammo saved through the facility pays off in the finale), though resource management is a tension layer rather than the primary focus of the game.
- **Finale Gunfight (vs. The Heavy):**
  - *Realistic Firearm:* A single grounded **9mm semi-auto sidearm** with scarce magazines—fitting an assisted living facility and Malia's CSAR background (e.g., recovered from security lockup or her personal locked keepsake). No arbitrary heavy arsenal.
  - *Wheelchair Recoil & Bracing:* Firing while **unbraked** nudges the chair slightly backward and widens aim; locking the brakes (`Space`) braces the shot for steady accuracy at the cost of mobility.
  - *Active Partner Reload:* The player **presses a button** to call Danny for a reload while keeping him out of Ray's line of fire.
  - *Anti-Softlock Ammo Economy:* Rounds conserved in Acts 1–3 give breathing room and extra stopping power in Act 4, while the finale arena still provides enough emergency rounds so players who spent ammo earlier are never soft-locked.

### Health & Injury System
- **Health Pool & Injuries:** Both characters use a health and injury system rather than one-hit instant failure. Damage comes from grabs, strikes, or mistimed escapes; injuries affect pacing and tension (e.g., heavier breathing, stamina recovery penalty, or tinnitus flare-ups when badly hurt).
- **Asymmetric Durability:** **The Boy has significantly less health than The Veteran.** Protecting him is a constant tactical consideration—leaving him exposed or unguarded carries much higher risk than taking a glancing hit as the Veteran.
- **Recovery:** Bandages and basic medical supplies found in nurse stations, cabinets, and carts patch injuries and restore health.

### Inventory & Tools
- **Small, Grounded Inventory:** A compact set of carry slots (2–4 active slots) keeps choices deliberate and avoids RPG clutter.
- **Hearing Aid (Not a Maintenance Item):** The player does **not** have to maintain, manage batteries for, or worry about the Veteran's hearing aid during gameplay. Any tinnitus/hearing-aid shifts remain narrative or scripted sensory beats rather than upkeep mechanics.
- **Distractions & Utility Tools:**
  - *Throwables / Lures:* Keys, kitchen timers, music boxes, and loose hardware to pull residents off patrol routes.
  - *Barricades & Locks:* Wheelchair footrest wedges and door latches to stall pursuers briefly.
  - *Improvised Defense:* Facility gear (e.g., extinguisher bursts, poles, heavy objects) to stagger residents and break contact.
- **Danny's Living Backpack:** Danny's backpack visibly holds his everyday items (dog-eared comic book, crinkling snack stash, spare glasses case/lens cloth, community-service log & mom's note, small tools) plus spare 9mm mags for Act 4 co-op reloads. He **autonomously eats snacks** out of it during quiet beats across Acts 1–4, making the ending backpack spill deeply jarring when the **5th cupcake** tumbles out with everything else.
- **Optional Lore & Memorabilia (Option C — Hybrid):** Environmental storytelling props scattered through the facility (no glowing checklist or exposition dumps). Most are purely visual/diegetic; select warm human props trigger a quiet single-line reaction from Malia or Danny. Ray's hospice/will clues and all cupcake clues remain strictly silent.

### Veteran ↔ Boy Partnership
- **AI-Directed Partner:** During shared gameplay, the Boy is AI-directed with simple contextual commands (*Follow*, *Stay / Hide*, *Send Through Vent*, *Unlock / Retrieve*).
- **Dedicated Playable Sequence:** The player takes direct control of the Boy only during his dedicated solo sequence(s)—most notably the **Lost Glasses** sequence.

### Saving & Checkpoints (Hybrid)
- **Manual Saves (Safe Hubs):** Save at the **Central Nurse's Station** (and later safe rooms, e.g., before the Basement wing) by interacting with the **shift log / clipboard**.
  - *Unsafe-State Lock:* Manual saving is blocked during active chases, grabs, or when a named resident is inside or at the doorway of the hub.
  - *Save Slots:* 3 manual save slots plus 1 separate rolling autosave slot to prevent a single low-health save from ruining a run.
- **Automatic Checkpoints:** Written automatically at:
  1. First entry into each major wing (Dining Hall, Memory Care, Physical Therapy, Basement).
  2. Start of Danny's **Lost Glasses** solo sequence, and immediately after recovering his glasses.
  3. Immediately before the **Act 4 finale** vs. **The Heavy**.
  4. Key narrative beat transitions (including scripted tinnitus/hearing-aid shifts).
- **Persistent State:** Both characters' health/injury state, active inventory slots (2–4 tools), conserved 9mm ammo, unlocked doors/bypasses, collected key items, trapped or triggered resident states, and active sensory state.
- **Anti-Softlock on Reload:** Reloading resets enemy patrol positions to safe routes away from the spawn point to avoid instant-grab loops, and preserves the Act 4 emergency ammo guarantee.

## Art Direction & Visual Language
- **Visual Style ($0 Budget Realism):** As grounded and realistic as possible with zero-cost tools/assets in Godot 4 Forward+. Relies on free CC0 PBR textures (e.g., ambientCG, Poly Haven), baked `LightmapGI` / `SDFGI`, `ACES` tonemapping, subtle volumetric fog, grime/decal layering, and lived-in facility clutter (handrails, baseboards, scuffs, notices, wet-floor signs) rather than paid custom sculpts.
- **Lighting & Flashlight:** Malia carries a **compact tactical flashlight** for dark-wing readability (Memory Care, Basement) and catching wet-spill reflections, dust, and cover angles. **Infected residents react to the flashlight beam—except Bea (The Listener),** who is nearly blind and tracks sound/echoes instead.
- **Distinct, Colored Infected (Not Drab Zombies):** Movement and audio cues signal *which* resident is nearby before a clean sightline. Residents keep their **normal, torn everyday clothes with readable pops of color**—making them feel painfully human and distinguishable even in low light or Danny's blur shader:
  - **Walt (The Wanderer):** Faded postal-blue uniform shirt/cap + tan leather satchel.
  - **Bea (The Listener):** Vintage burgundy/plum or cream cardigan/blouse + cool smartphone screen glow.
  - **Ray (The Heavy):** Hospital/hospice teal or dark athletic sweats/jacket + towering IV pole & oxygen cart.
  - **Gary (The Lurker):** Soft striped polo / knit sweater / warm flannel, crooked/misbuttoned + mismatched slippers.

## Communications & Phone Plot Point
- **Dead Facility Comms:** During the lockdown, facility landlines and internet go dead.
- **No Working Personal Phones:** **Malia's phone breaks** during the Act 1 outbreak chaos, and **Danny isn't allowed a phone**.
- **Objective — Recover Bea's Phone:** The only working phone in the building is **Bea's (The Listener's)** latest-gen smartphone, telegraphed in the dark by its faint screen glow and polite AI chimes.
- **No Indoor Signal:** Even after recovering Bea's phone, there is **no cell signal inside the locked-down facility**—Malia and Danny still have to push through Act 4 and escape out the basement service exit to get signal and call for help.

## Planned Facility Layout (Interconnected Hub)
1. **Central Nurse's Station & Lobby:** Safe-ish hub with sightlines down three wings and a dry-erase board listing resident names/rooms.
2. **Dining Hall & Kitchen:** Loud tile floors, stainless steel distractions, improvised weapons, locked pantry vents.
3. **Memory Care Wing:** Tight, looping corridors for cat-and-mouse stealth.
4. **Physical Therapy Wing:** Ramps, parallel bars, heavy equipment, wheelchair-friendly cover.
5. **Basement / Boiler Room:** Dark, narrow service exit powered by a loud backup generator.

## Current Build Status — Phase 1 (Vertical Slice)
- Built in Godot 4.3+ (`scenes/main.tscn`) with runtime `NavigationRegion3D` baking (no manual editor baking needed).
- Includes:
  - Carpeted Resident Room, 18m tiled Main Corridor, flickering fluorescent light, **wet spill patch** (wheel drift).
  - **Island Nurse's Station** you can roll all the way around, dry-erase board label, and **Exit Unlock** button on the back.
  - Procedural audio: tinnitus ringing on `Master`, plus fluorescent hum, wheel roll/squeak, and Wanderer footsteps on `Ambient_SFX`.
  - Sensory toggles: `T` (Veteran Tinnitus + low-pass + vignette), `G` (Boy Lost Glasses blur shader).
  - **The Wanderer** AI (`PATROL` / `INVESTIGATE` / `CHASE`) with cap/satchel placeholder silhouette and `F1` debug toggle.
  - Locked Exit Door leading to the Elevator Alcove win trigger.
- **Next step:** User tests Phase 1 locally in Godot 4 and shares feedback for Phase 2 (feel, pacing, lighting, and atmosphere tuning).
