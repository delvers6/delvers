# Delvers: Rules and Balance Settings

Companion to `Delvers_Mobs_and_Classes_Sheet.md`. That sheet says what the game is. This file gives the numbers and rules the code will use.

**How to read this file**
- Every number is a **starting value** to playtest, not a final answer. Where the design sheet already decides something, it is copied here and marked *(from sheet)*.
- Where the sheet is silent, I filled in a sensible default and marked it *(suggested)*.
- Everything the server decides is marked **server**. The client only shows results.
- At the end is a list of decisions that only you can make.

---

## 1. Core principles (from the sheet)

1. No race, class or element is a power gap. Choice widens, power does not.
2. Total bonuses stay under the global caps in section 3.
3. Robux buys cosmetics and a capped monthly pass only.
4. The server decides damage, drops, rewards, timers and resets.

## 2. Units

| Unit | Value | Why |
|---|---|---|
| 1 tile | 16 art pixels | Matches the tile art |
| Distances | In tiles | Independent of screen size |
| Base move speed | 4.0 tiles per second | About 2 seconds to cross a 8-tile room *(suggested)* |
| Dodge roll | 3 tiles, 0.35 s, 0.6 s of invulnerability, 1.2 s cooldown | *(suggested)* |
| Time | Seconds, UTC for all resets | *(from sheet)* |

## 3. Global caps (stacking limits)

| Stat | Cap after race + class + gear + buffs |
|---|---|
| Crit chance | 40% |
| Crit damage bonus | +50% on top of the 1.5x base (so 2.0x total) |
| Dodge chance | 25% |
| Move speed bonus | +25% |
| Attack speed bonus | +40% |
| Cooldown reduction | 35% |
| Racial dodge, crit and speed combined | under 5% *(from sheet)* |
| All EXP bonuses combined | 30% *(from sheet, "about 30%")* |
| Drop rate bonuses combined (pass + events) | +25% *(suggested)* |

## 4. Level and experience

- **Level cap:** 50 at launch. The world boss scales up to about level 50 *(from sheet)*. The cap can rise each season.
- **XP to next level:** `100 x level^1.6`, rounded.
- **Kills per level target:** `12 + 0.6 x level`. **XP per normal mob** = XP to next level divided by kills per level.
- Total XP from level 1 to 50 is about **979,417**.

| Level | XP to next | Kills to level | XP per normal mob | Normal mob HP | Elite HP (x4) | Mini-boss HP (x25) | Normal mob hit |
|---|---|---|---|---|---|---|---|
| 1 | 100 | 13 | 8 | 40 | 160 | 1,000 | 8 |
| 5 | 1,313 | 15 | 88 | 67 | 268 | 1,675 | 12 |
| 10 | 3,981 | 18 | 221 | 101 | 404 | 2,525 | 16 |
| 15 | 7,616 | 21 | 363 | 135 | 540 | 3,375 | 20 |
| 20 | 12,068 | 24 | 503 | 169 | 676 | 4,225 | 25 |
| 30 | 23,088 | 30 | 770 | 237 | 948 | 5,925 | 34 |
| 40 | 36,584 | 36 | 1016 | 305 | 1,220 | 7,625 | 42 |
| 50 | 52,282 | 42 | 1245 | 373 | 1,492 | 9,325 | 51 |

*Kills to level are for normal mobs of your own level, ignoring the daily mission and bonuses.*

## 4b. Stats and damage

### 4.1 Stats

| Stat | Meaning |
|---|---|
| HP | Health. Out-of-combat regen 1% of max HP per second after 5 s |
| Energy | Resource for skills (mana for casters). Regens 3% of max per second |
| Attack | Raw damage before skill multipliers. Healers use it for healing |
| Defense | Reduces incoming damage (formula below) |
| Attack speed | Attacks per second |

### 4.2 Damage formula (server)

```
raw      = Attack x skill_multiplier x (1 + element_bonus) x crit_multiplier
taken    = raw x K / (K + Defense)         where K = 50 + 8 x attacker_level
final    = max(1, round(taken))
```

- Basic attack multiplier is 1.0. Skills are 1.4 to 3.0 with a cooldown.
- Crit multiplier is 1.0, or 1.5 + any crit damage bonus on a crit.
- A level 10 Warrior has Defense 20, so incoming damage is cut by about 13%. A level 50 Warrior has Defense 72, cut by about 14%.
- Level difference: each level the target is above the attacker lowers the attacker's damage by 4%, capped at 40%. Each level below raises damage by 2%, capped at 20% *(suggested)*.

### 4.3 Class base stats (the six main classes)

Stat = starting value + growth x (level - 1). Warrior, Ranger and Mage are the core three *(from sheet)*.

| Class | HP L1 | HP L50 | Attack L1 | Attack L50 | Defense L1 | Defense L50 | Energy L1 | Energy L50 | Attacks/sec | Range (tiles) |
|---|---|---|---|---|---|---|---|---|---|---|
| Warrior | 120 | 806 | 10 | 88 | 8 | 72 | 50 | 148 | 1.2 | 1.5 (melee) |
| Ranger | 95 | 585 | 11 | 99 | 5 | 44 | 70 | 217 | 1.3 | 6 |
| Mage | 80 | 521 | 12 | 110 | 4 | 38 | 120 | 365 | 1.0 | 5 |
| Rogue | 90 | 580 | 11 | 99 | 5 | 49 | 80 | 227 | 1.6 | 1.2 (melee) |
| Cleric | 100 | 639 | 8 | 67 | 6 | 55 | 110 | 355 | 1.0 | 4 |
| Artisan | 105 | 693 | 9 | 78 | 6 | 55 | 90 | 286 | 1.2 | 1.5 (melee) |

*Heal power for Clerics is 1.1 x Attack. Artisans get 15% crafting and gathering quality as their class perk. Mages are fragile and Warriors are sturdy, as the roles say.*

### 4.4 Branch rule

A lower or higher branch changes **skills and role focus**, not the stat table above. A higher branch may adjust its stats by at most **plus or minus 10%** in total, trading something for what it gains *(from sheet: sideways, not strictly stronger)*.

## 5. Race traits (from the sheet, as config)

| Race | Trait 1 | Trait 2 |
|---|---|---|
| Human | +6% XP from monster kills | none |
| Elf | +3% move speed | +3% attack speed |
| Sylvan | +5% gather speed | +3% potion and food strength |
| Dwarf | +5% mining speed | +4% carry weight |
| Merfolk | +5% fishing | +3% energy regen |
| Orc | +3% attack power | -5% stun and knockdown duration |
| Halfling | +4% mount speed | +3% dodge-roll distance |
| Goblin | +3% crit chance | -3% skill cooldown |
| Gnome | +5% crafting speed | -5% repair cost |
| Aven | +3% dodge chance | +4% ranged attack speed |
| Wolfkin | Blood drop: 10% chance on hit, 5 s cooldown, halved against players | none |
| Minotaur | +4% max HP | +3% out-of-combat HP regen |

Rules *(from sheet)*: traits never stack with each other, no race gets vision or map information, and no class has a race bonus. Race traits are small on purpose, so the average effect is below 4%.

## 6. Elemental system

- Affinity is random and read at the tomb. It tints a class and does not lock it *(from sheet)*.
- **Opposing pairs:** Fire and Ice, Storm and Stone, Nature and Void *(suggested)*.
- Against a mob of the opposing element: **+10% damage dealt and 10% less damage taken**. Against any other element, or none: no change.
- No affinity is a bad roll, and the numbers are the same for every element *(from sheet)*.
- Corrupted elementals have +15% HP and add a void effect to one attack. The weakness against the opposing element still applies.

## 7. Mobs

### 7.1 Stat formula (by level)

```
mob_hp      = 4 x (10 + 1.7 x (level - 1))        normal mob
mob_damage  = 8% of (100 + 11 x (level - 1))      per normal hit
```

| Tier | HP multiplier | Damage multiplier | Notes |
|---|---|---|---|
| Normal | x1 | x1 | Bulk of farming |
| Tainted normal | x1.25 | x1.15 | Glowing eyes, same sprite with a palette swap |
| Elite | x4 | x1.5 | One special move, a visible marker |
| Mini-boss | x25 | x2 | Area guardian, respawn timer |
| Dungeon boss | By group size (section 12) | x2.5 | Party only |
| World boss | By group size (section 12) | See section 12 | Shared fight |

Fast mobs (bats) get -20% HP, and heavy mobs (boars) get +20% HP, so the whole family stays near the same difficulty.

### 7.2 Wildlife mobs (the five already drawn)

| Mob | Role | HP | Damage | Speed | Attack |
|---|---|---|---|---|---|
| Wolf | Chaser | x1.0 | x1.0 | 4.4 tiles/s | Bite lunge, 1.2 s cooldown |
| Boar | Charger | x1.2 | x1.2 | 3.4 tiles/s | Charge: 4 tiles, then 1.5 s stun if it misses |
| Giant spider | Ranged poke | x0.9 | x0.8 | 3.6 tiles/s | Venom spit, 5 tiles, 3 s of weak poison |
| Bat | Flyer | x0.8 | x0.7 | 5.0 tiles/s | Dive hit, 1.4 s cooldown, erratic path |
| Snake | Ambusher | x0.9 | x1.0 | 3.0 tiles/s | Strike from 2 tiles, 1.5 s cooldown |

All multipliers are applied to the normal mob row above *(suggested)*.

### 7.3 Aggro and leashing

- Aggro range 6 tiles, de-aggro at 10 tiles or after 8 s without contact.
- Mobs return to their spawn if pulled farther than 14 tiles, and heal fully *(suggested)*.

## 8. Tutorial (10 stages, same for every race)

Every race tutorial uses the same stat tables. Only the mob flavor changes *(from sheet)*.

| Stage | Family | Mob level | Mob count | Notes |
|---|---|---|---|---|
| 1 | Wildlife | 1 | 4 | Movement and basic attack |
| 2 | Wildlife | 1 | 5 |  |
| 3 | Wildlife | 2 | 6 | Adds a bat (flyer) |
| 4 | Raiders | 2 | 5 | First ranged enemy |
| 5 | Undead | 3 | 6 | Teaches dodging |
| 6 | Raiders + Undead | 3 | 7 | Mixed wave |
| 7 | Elementals + 1 elite | 4 | 6 | Tests affinity (1 elite) |
| 8 | Elementals + 1 elite | 4 | 7 | Pure and opposing element mixed |
| 9 | Elite wave | 5 | 4 | 2 elites + adds |
| 10 | Mini-boss with hint of corruption | 6 | 1 | Boss HP is the mini-boss value; summons 4 adds at half HP |

- **Lives:** the run ends when HP reaches 0. There is one attempt *(from sheet)*. The player starts each stage at full HP.
- **Stats:** the player uses a fixed tutorial stat block (Level 1 to 6 curve), with racial traits active. The largest trait difference is about 6%.
- **Hidden easter egg:** a very hard one-attempt fight. Rewards are a unique title and +1 level after the tutorial, with no equipment *(from sheet)*.

### 8.1 Tutorial score

| Part | Points |
|---|---|
| Stages reached | 100 x stages cleared (max 1,000) |
| Survival | 300 x (1 - damage taken divided by 1.5 x max HP x stages cleared), clamped 0 to 1 |
| Speed | 200 x clamp((par time - average stage time) / par time, 0, 1), with par = 75 s per stage |
| **Total** | **Max 1,500** |

**Class unlock tier** comes from the stage reached, as the sheet says:

| Tier | Stage reached | Classes unlocked |
|---|---|---|
| Bronze | 1 to 4 | 3 core |
| Silver | 5 to 7 | 3 core + 2 specialist |
| Gold | 8 to 10 | 3 core + 2 specialist + 1 advanced |
| Hidden | Easter egg cleared | Same as Gold, plus the unique title and +1 level |

The score decides **titles and ranking only**, so a lower score never costs power *(suggested)*. A later **Class Trial** lets a player unlock a missed class *(suggested, see section 17)*.

## 9. Drops and loot

| Source | Common material | Uncommon | Class advancement material |
|---|---|---|---|
| Normal mob | 35% | 5% | 0% |
| Tainted normal | 40% | 7% | 0% |
| Elite | 100% (2 to 3) | 20% | 6% (tainted elites 9%) |
| Mini-boss | 100% (4 to 6) | 50% | 15% |
| Dungeon boss | 100% | 100% | 1 guaranteed on first clear, then 30% |
| World boss | Rare cosmetics, titles and rare materials only, no major power items *(from sheet)* | | |

- Advancement materials come only from elites, bosses and dungeons *(from sheet)*. Pass drop bonuses **do not apply** to them *(from sheet)*.
- **Anti-farming (server):** after 30 kills of the same mob type in the same area within 20 minutes, XP and drops fall 10% for each additional 10 kills, down to a 40% floor. They recover over 30 minutes without farming *(suggested)*.
- **Respawn timers:** normal 20 s, elite 5 min, mini-boss 30 min. Multiply by `1 + 0.02 x nearby players` (within 40 tiles), capped at x2 *(from sheet, numbers suggested)*.

## 10. Death and durability

| Where | Penalty |
|---|---|
| Safe zone | None (no mobs) |
| Light safe zone | Durability only: 10% off equipped items *(suggested)* |
| Danger zone | **1 item drops** and **25% durability** off each item *(from sheet)* |
| Tutorial | Run ends |
| Expedition (world boss) | Durability wear only, no item drop *(from sheet default)* |

- Dropped items stay on the ground for 120 seconds, visible to the owner only for the first 30 seconds *(suggested)*.
- **Durability:** an item breaks (stops working, never deleted) at 0. Repair cost is 10% of the item's base price per 25% repaired, reduced by Gnome *(suggested)*.

## 11. Daily mission and chain mission

- Reset at **16:00 UTC** (midnight in the Philippines), decided by the server *(from sheet, suggested)*.
- **Daily reward** (capped, once per day): XP equal to 8% of XP to next level, plus one common material bundle *(suggested)*.
- **Chain mission:** hidden easter egg. The reward is a unique title only *(from sheet)*.

## 12. World boss expedition

| Setting | Value |
|---|---|
| Group size | 5 to 50 *(from sheet)* |
| Window | Friday 16:00 UTC to Saturday 16:00 UTC *(from sheet)* |
| Recommended level | 40 (not a hard minimum) *(from sheet)* |
| Revives | None *(from sheet)* |
| Idle limit | 90 s without action removes a player from the run *(suggested, hidden)* |

**Boss HP (server):** `N x reference_player_dps x 60 x 12 x 0.7`, where N is the group size, the target clear time is 12 minutes, and 0.7 is the group's average efficiency. This keeps the fight length steady at any group size.

**Reference player DPS** at level L is `reference attack x 1.1 attacks per second x 1.3 skill uplift`.

**Arena-wide skill:** telegraph for 3 s, then cover stones appear, then impact. The impact deals 60% of a reference player's max HP if not blocked. Each cover stone blocks once, then breaks. The number of stones is `ceil(N / 4) + 2` *(suggested)*. They never spawn on a player and are removed when the fight ends *(from sheet)*.

**Contribution targets per role:**

| Role | Counts | Target rate |
|---|---|---|
| Damage dealer, mage, assassin | Damage dealt | 100% of reference DPS |
| Tank | Damage taken from attacks aimed at them | 60% of the boss's single-target damage rate |
| Healer | Effective healing (no overheal) | 80% of the damage the tank takes |
| Support | Buffs + damage + assists | 70% of reference DPS equivalent |

- Score = rate per minute alive divided by the role's target, capped at **150%**. The role is locked at the start.
- **Minimum contribution: 25%** of the role target to share the first-clear reward and the boss count *(from sheet)*.
- **Bonus roll (first clear)** *(from sheet)*:

| Rank in the expedition | Chance |
|---|---|
| Top 1 | 50% |
| Rest of top 10% | 35% |
| Top 10% to 20% | 20% |
| Everyone else who met the minimum | 10% |

- **Top 20 clear time:** a flat +5% to the chance, delivered by mail after the window closes *(suggested value)*.
- **Bad-luck protection:** the next roll is guaranteed after 6 misses in a row *(suggested)*.
- **Repeat runs:** 15% of the EXP, no guaranteed drops, small chance of common materials *(from sheet)*.

## 13. Monetization caps *(from sheet)*

| Item | Value |
|---|---|
| Monthly pass | +15% EXP, +10% drop rate, plus cosmetic and convenience perks |
| Total EXP bonus cap | 30% |
| Applies to | PvE only |
| Does not touch | Advancement materials, rare drops, world boss roll, contribution scores, dungeon times, rankings |
| Extra friend slots (pass) | +20 *(suggested)* |
| Extra outfit slots (pass) | +5 *(suggested)* |

Check Roblox's current rules on subscriptions and paid random items before launch *(from sheet)*.

## 14. Social limits

| Setting | Value |
|---|---|
| Friends | 100 *(from sheet)* |
| Party size | 20, no friendly fire *(from sheet)* |
| Guild size | 100 *(suggested)* |
| Guild bank | 60 slots *(suggested)* |
| Guild alliance | 4 guilds *(sheet range is 3 to 5)*, 10 minute cooldown before attacking former allies, 24 hour join delay, reset each season |
| Guild call cooldown | 10 minutes *(suggested)* |
| Invite expiry | 60 seconds *(from sheet, "about 60")* |
| Presence refresh | Every 30 s, expires after 90 s *(suggested)* |

**Chat limits (server):**

| Tab | Limit |
|---|---|
| Global | 1 message per 8 s, burst of 3, 20 per minute, 90 characters |
| Current Map | 1 per 2 s, 120 characters |
| Friends (whisper) | 1 per 1.5 s, 200 characters |
| Party and Guild | 1 per 1 s, 200 characters |

All chat goes through Roblox's text filter *(from sheet)*. Every message has a report option, for abuse and foul words only.

## 15. World and servers *(from sheet)*

| Setting | Value |
|---|---|
| Town channel cap | 50 to 80 (start at 60) |
| Field and danger zone cap | 40 to 60 (start at 50) |
| Instances | Dungeons, tutorial, tomb scene and world boss run as separate reserved servers |
| Roblox private servers | Off, with a server-side backup check that lets owner-less reserved servers through |
| Dungeon party limit | 20 |
| Dungeon entrance seed | Season + UTC time slot, so every server shows the same entrances |
| Dungeon interior seed | Per run |

Caps are estimates to stress-test on your target hardware.

## 16. Server authority and anti-exploit (server)

The client never decides anything that affects gameplay.

| Check | Rule |
|---|---|
| Position | Reject moves faster than max speed x 1.3 over 1 s |
| Attacks | Reject attacks faster than the attack interval x 0.85, or farther than range + 1 tile |
| Skills | Server tracks cooldowns and energy |
| Rewards, drops, XP | Computed on the server only |
| Remote events | Each has a rate limit, type checks and a size check |
| Data saving | Autosave every 60 s, plus on leave and on teleport. Retry on failure |
| Clear times | Server-measured only |

## 17. Decisions only you can make

1. **Level cap 50 at launch?** I assumed yes, from the boss scale.
2. **Is the Class Trial in?** I suggest yes, so a bad tutorial run never locks a class forever.
3. **Tutorial lives:** run ends at 0 HP (my default), or 1 free revive per stage?
4. **Season length** and what carries over (sheet marks it undecided). I suggest a title and cosmetics only.
5. **Final class names and counts** per tier.
6. **Human XP:** 6% or 5%?
7. **Gnome:** confirm it as the replacement for Drakin?
8. **Death in the light safe zone:** the sheet doesn't say. I suggested 10% durability and no item drop.
9. **Guild size cap and bank size.**
10. **Currency name** (I haven't named one; the doc just says "bundle" for now).

## 18. Where these numbers will live in code

One shared file, `Scripts/shared/GameConfig.lua`, holds every number in this document so nothing is hard-coded across scripts. Suggested sections: `Units`, `Caps`, `Leveling`, `Classes`, `Races`, `Elements`, `Mobs`, `Tutorial`, `Drops`, `Death`, `Daily`, `WorldBoss`, `Monetization`, `Social`, `Chat`, `Servers`, `AntiExploit`. When you tell me Kiro should start, I'll write that file's prompt from this document.
