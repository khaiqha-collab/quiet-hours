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

### Health & Injury System
- **Health Pool & Injuries:** Both characters use a health and injury system rather than one-hit instant failure. Damage comes from grabs, strikes, or mistimed escapes; injuries affect pacing and tension (e.g., heavier breathing, stamina recovery penalty, or tinnitus flare-ups when badly hurt).
- **Asymmetric Durability:** **The Boy has significantly less health than The Veteran.** Protecting him is a constant tactical consideration—leaving him exposed or unguarded carries much higher risk than taking a glancing hit as the Veteran.
- **Recovery:** Bandages and basic medical supplies found in nurse stations, cabinets, and carts patch injuries and restore health.

### Inventory, Tools & Hearing Aid Maintenance
- **Small, Grounded Inventory:** A compact set of carry slots (2–4 active slots) keeps choices deliberate and avoids RPG clutter.
- **Hearing Aid (Maintained Item):** The Veteran's hearing aid is an active piece of gear the player must maintain—managing battery life with sparse replacement batteries (and potentially knocking it loose/requiring readjustment after hard hits or grabs). Losing audio clarity pushes the player back onto visual cues until it is restored.
- **Distractions & Utility Tools:**
  - *Throwables / Lures:* Keys, kitchen timers, music boxes, and loose hardware to pull residents off patrol routes.
  - *Barricades & Locks:* Wheelchair footrest wedges and door latches to stall pursuers briefly.
  - *Improvised Defense:* Facility gear (e.g., extinguisher bursts, poles, heavy objects) to stagger residents and break contact.

### Veteran ↔ Boy Partnership
- **AI-Directed Partner:** During shared gameplay, the Boy is AI-directed with simple contextual commands (*Follow*, *Stay / Hide*, *Send Through Vent*, *Unlock / Retrieve*).
- **Dedicated Playable Sequence:** The player takes direct control of the Boy only during his dedicated solo sequence(s)—most notably the **Lost Glasses** sequence.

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
