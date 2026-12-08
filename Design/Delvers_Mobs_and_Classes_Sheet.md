# Delvers: Mobs and Classes Sheet

Draft design sheet. Covers the opening story (the soul and the goddess), mob families, tiers, the corruption gradient, the tutorial waves, and the class system that opens after the tutorial.

## Part 0: Opening story (the soul and the goddess)

This is the very first scene of the game. It plays before the race is assigned and before the tutorial.

### The story

- The player begins as a **soul** with no memory. The soul cannot remember who it was or what happened to it.
- It still feels **pain and regret**, even though it does not know why.
- A **goddess** whispers to the soul. She tells it that she bestows **freedom** on it: the chance to start a new life of its own.
- The soul accepts, and a new life begins.

### Where it fits in the player flow

1. **Soul scene:** the memoryless soul and the goddess (this part).
2. **Race assignment:** the goddess gives the soul a new form. This is where the existing random, equal-odds race roll from Part 3 happens, so the race reads as the goddess's gift and not as a player choice or a bloodline.
3. **Tutorial:** the player wakes in their race's homeland and plays the 10 tutorial stages (Part 1).
4. **Tomb:** the forefather of magic's tomb and the dragon statue read the player's elemental affinity (Part 4).

### Fairness rules for this scene

- The soul has no face, race or gender, so the scene works for every player.
- The goddess does not pick, favor or punish any race. The race roll keeps equal odds for every race.
- The scene is a story beat only. It gives no stat, bonus, gear or class advantage.

### Scene design notes (draft, for the art pass)

- **Setting:** a dark void with no ground, in deep purple and blue, with a few single-pixel stars.
- **The soul:** a small floating orb or flame, pale blue-white, with no face.
- **Pain and regret:** the soul flickers and shrinks slightly, with a few dark red embers drifting off it.
- **The goddess:** a tall silhouette made of golden light, partly faded, with no clear face.
- **The gift of freedom:** a whisper line, a pulse of light, then the soul brightens and breaks into particles that form the new character.

### Draft whisper lines (placeholder wording, not final)

1. "You carry a weight you cannot name."
2. "Pain remains, though the memory is gone."
3. "Lay it down. This life belongs to no one but you."
4. "Go. Be free."

### Open questions

- Who is the goddess, and is she tied to Oruun, the three delvers, or the dragon? Undecided. Keep her unnamed for now.
- What caused the soul's pain and regret? Undecided. Keep it blank until a later chapter, or hint at it.
- Is the soul the same kind of being for every player, or does the goddess's gift differ per player? Default: the same for every player.

## Part 1: Mobs

### Core idea: corruption as a gradient

The world is classic fantasy where it is healthy. The old magic's corruption spreads from the forefather of magic's tomb, so mobs get darker and stranger the closer you get to danger and the later you are in the story.

| Zone | Mob feel | Example |
| --- | --- | --- |
| Safe zone surroundings and tutorial | Pure classic fantasy | Normal wolves, bandits, skeletons, golems |
| Light safe zone | Classic, first signs of corruption | A wolf with faintly glowing eyes |
| Danger zone | Classic mobs plus corrupted variants | Normal undead beside tainted versions |
| Deep dungeons and late chapters | Fully corrupted, void-touched | Twisted beasts, aberrations |

### Mob families

| Family | Examples | Where they live |
| --- | --- | --- |
| Wildlife | Boars, wolves, giant spiders, bats, snakes | Forests, fields, caves |
| Undead | Skeletons, ghouls, wraiths, cursed knights | Ruins, graveyards, the tomb area |
| Raiders | Bandits, rogue mercenaries, cultists | Roads, camps, near kingdoms |
| Elementals | Fire, ice, storm, stone and nature spirits | Elemental regions |
| Constructs | Golems, cursed armor, broken war machines | Old delver dungeons |
| Aberrations | Void-touched horrors | Deep dungeons, late story |

Each family gets a **tainted variant** of its base mob (same sprite with a palette and effect change: purple veins, glowing eyes, cracks of void light). This keeps art cost low and makes the corruption readable at a glance.

### Tiers

- **Normal:** bulk of farming, common materials.
- **Elite:** one special move, a visible marker, better drops. Often a tainted variant.
- **Mini-boss:** area guardian with a respawn timer.
- **World boss:** shared danger zone fight, tied to story chapters.
- **Dungeon boss:** party-only, drops class advancement materials.

### Elements on mobs

Mobs can have elements even though races do not. A player's random affinity gives a small advantage against the opposing element, as a counter system and not a power gap. Elementals have a pure version and a corrupted version that behaves differently.

### Tutorial waves (10 stages)

Every race tutorial is balanced to the same difficulty. Only the flavor changes: each uses mobs from its own homeland realm.

- **Stages 1-3:** wildlife only. Teaches movement and basic attacks.
- **Stages 4-6:** raiders and undead. Teaches dodging and ranged threats.
- **Stages 7-9:** elites and elementals. Tests the player's affinity.
- **Stage 10:** mini-boss with a hint of corruption, foreshadowing the main plot.
- **Hidden easter egg:** super hard, one attempt. Reward is a unique title and +1 level after the tutorial, with no equipment.

### Drops and zone rules

- Common materials from normal mobs. Class advancement materials only from elites, bosses and dungeons.
- Safe zone has no mobs. Light safe zone has weak mobs. Danger zone has the strongest mobs and the best drops.
- Dying outside a safe zone drops 1 item and wears 25% durability off each item.
- Anti-farming: diminishing returns on one mob type in one spot, and respawn timers that scale with nearby player count.

### Fairness rules

- Mobs never favor or oppose a player race. No Orc, Goblin, Wolfkin or other player-race mobs. Humanoid enemies are generic raiders, bandits and cultists.
- Corruption is a world mechanic, not a debuff tied to a race.
- Corruption escalates late, so new players see ordinary fantasy first.

## Part 2: Classes after the tutorial

### Design goals

- Not limited to four classes.
- Tutorial performance decides which classes are available, but it should widen **choice**, not raise **power**. A weaker run must still lead to a fully playable class.
- Any race can take any class. Race traits stay small and never decide the class.
- Advancement needs materials from elites, bosses and dungeons.

### Tutorial performance tiers

Scoring uses the stage reached, survival (damage taken and deaths avoided), and clear time. Suggested tiers:

| Tier | Result | Classes unlocked |
| --- | --- | --- |
| Bronze | Reached stage 1-4 | 3 core classes |
| Silver | Reached stage 5-7 | 3 core plus 2 specialist classes |
| Gold | Reached stage 8-10 | 3 core plus 2 specialist plus 1 advanced class |
| Hidden | Easter egg cleared | Same as Gold, plus the unique title and +1 level |

Because the tutorial gives only one attempt, locked classes should not be locked forever. Suggested option: a later in-world **Class Trial** (a dungeon or quest chain) lets any player unlock a class they missed.

### Class tree structure

Each main class has a **lower branch** (tier 1) and a **higher branch** (tier 2). Advancement to the higher branch requires class advancement materials.

| Main class | Role | Lower branches | Higher branches |
| --- | --- | --- | --- |
| Warrior | Frontline melee | Guardian, Berserker | Paladin, Warlord |
| Ranger | Ranged damage | Hunter, Scout | Sharpshooter, Beastwarden |
| Mage | Elemental damage | Elementalist, Arcanist | Archmage, Spellblade |
| Rogue | Burst and mobility | Assassin, Duelist | Shadowblade, Phantom |
| Cleric | Support and healing | Healer, Warden | Saint, Oracle |
| Artisan | Craft and utility fighter | Tinkerer, Alchemist | Engineer, Grand Alchemist |

The first three rows are the core classes available at Bronze. The specialist and advanced classes are suggestions and can be adjusted.

### Elemental affinity and classes

- Affinity is random and detected at the tomb. It tints a class instead of locking it. A fire Mage and an ice Mage play differently, and a fire Warrior gets elemental weapon effects.
- No class is tied to one element, so no affinity is a bad roll.

### Advancement and balance rules

- Higher branches are a sideways or deeper specialization, not strictly stronger. Each should trade something for what it gains.
- Advancement materials come only from elites, bosses and dungeons. Tainted mobs are the main source.
- No class gets a bonus tied to a race.
- Total race plus class plus gear bonuses for dodge, crit and speed stay under the global caps.

### Open questions

- Final class names and counts per tier.
- Whether to add the Class Trial for missed classes.
- Exact scoring formula for the tutorial tiers.

## Part 3: Races and kingdoms (updated)

Races are tied to kingdoms and never to an element. Elemental affinity is random per player and detected at the forefather of magic's tomb. The race is assigned randomly with equal odds for every race, and no race has a bloodline or lineage bias. Drakin was removed for that reason.

| Kingdom / Realm | Race | Trait 1 | Trait 2 |
| --- | --- | --- | --- |
| Kingdom of Aldren | Human | 6% XP from monster kills (5% is an open option) | none |
| Silverwood Court | Elf | 3% move speed | 3% attack speed |
| Mossveil Wilds | Sylvan | 5% gather speed | 3% potion/food strength |
| Ironpeak Hold | Dwarf | 5% mining speed | 4% carry weight |
| Tidehaven League | Merfolk | 5% fishing | 3% energy/mana regen |
| Grimtusk Clans | Orc | 3% attack power | 5% stun/knockdown duration reduction |
| Hearthlands | Halfling | 4% mount speed | 3% dodge-roll distance |
| Gloamroot Warrens | Goblin | 3% crit chance | 3% skill cooldown reduction |
| Cogspire Workshops | Gnome | 5% crafting speed | 5% repair cost reduction |
| Skyreach Aeries | Aven | 3% dodge chance | 4% ranged attack speed |
| Moonfang Pact | Wolfkin | Blood drop (10% chance, 5s cooldown, halved vs players) | none |
| Stonehorn Marches | Minotaur | 4% max HP | 3% out-of-combat HP regen |

Gnome is a proposed replacement for Drakin and is not yet confirmed.

Rules: race bonuses never stack with each other, total racial dodge, crit and speed stay under 5% after gear, and no trait gives vision, detection or map information.

## Part 4: Story

The game starts with the soul and the goddess in Part 0. The notes below cover the tomb, the dragon and the corruption.

- The forefather of magic, Oruun, is one of the four original delvers. The other three delvers all cast him out.
- His tomb is guarded by the true and last dragon. It starts as a stone statue, wakes when the player moves near, reads the player's elemental affinity, then returns to slumber and turns to stone again before the tutorial begins.
- A halfling extracted the dragon's blood and put it on every mob. This is the source of the tainted (corrupted) mob variants.
- This is a story-based mission, not the end of the game. The game has no ending, and the mission can be completed solo or as a team.
- Fairness: the culprit is one named character and not the Halfling people, so players who roll Halfling are not blamed. Open questions: why the halfling took the blood, and whether the culprit is tied to the three delvers.
- No other dragons exist, so there is no dragon family of mobs.

## Part 5: Seasons and quests

- The game is seasonal. The story mission is updated every 2 months of a season.
- The only quests are a daily mission and a hidden chain mission.
- **Daily mission:** resets at one fixed UTC time (16:00 UTC, which is midnight in the Philippines, is suggested). The server decides the reset, never the client. Rewards are small and capped.
- **Chain mission:** a hidden easter egg. Its outcome depends on the player's choices in each NPC interaction. The reward is a unique title only, with no equipment or stat boost.
- Open: what carries over between seasons, whether the chain can be failed permanently, and whether titles show their season.

## Part 6: World layout, servers and dungeons

- **Overworld:** one map (town, light safe zone, danger zone) that runs as multiple channels. Suggested caps: town 50 to 80, fields and danger zones 40 to 60. These are estimates to stress-test.
- **Instances:** dungeons, the tutorial, the tomb scene and the world boss run as separate instances (reserved servers).
- **Roblox private servers:** turned off in the game settings, with a server-side check as backup. The check blocks servers that have an owner, but must let owner-less reserved servers through, because those are the game's own instances.
- **Dungeons:** natural dungeons have fixed entrances built into the map. Generated dungeon entrances use a shared seed based on the season and a UTC time slot, so every server shows the same entrances. Dungeon interiors are generated per run with their own seed.
- Dungeons are private to the player or their party (up to 20). Guild and alliance membership does not let anyone into the same dungeon unless they are in the same party.
- Players use a map ping or a named marker, not coordinates. A dungeon board in town lists available dungeons.
- **Dungeon ranking:** by clear time, based on server-measured time, split by dungeon, group size and level bracket, reset each season. Rewards are titles and cosmetics only.
- **Guild dungeons:** separate content for guild members, with personal loot and a weekly guild goal.

## Part 7: Social systems

### Friends and presence

- Delvers friends are a separate system from Roblox friends, stored in the game's own data. Suggested cap: 100.
- Online presence is stored with a short expiry that is refreshed regularly.
- **Follow to server:** available from the friend list and the guild list. It fails with a message if the server is full or the target is in a private instance.
- **Invite to my server:** works for friends and guildmates. The invite expires after about 60 seconds.
- Players can use "appear offline" or "hide location". Blocked players cannot whisper, invite or follow.
- Whispers work across servers while the friend is online and must pass Roblox's text filter.

### Chat tabs

| Tab | Who sees it |
| --- | --- |
| Global | All players on all servers, with strong spam limits |
| Current Map | Players on the same server and area |
| Friends (whisper) | One friend at a time, across servers |
| Party | Party members |
| Guild | Guild members |

- Invites appear as a message in the matching tab (Friends or Guild) with Accept and Decline buttons, a unique invite sound and an unread indicator.
- Every message has a report option. A report is for foul words or abusive chat only. Killing in the danger zone is normal play.

### Party, guild and alliance

| Layer | What it is | Rules |
| --- | --- | --- |
| Party | Up to 20 players | No friendly fire |
| Guild | Permanent social group with ranks, chat and a bank | Members cannot attack each other. Perks stay cosmetic and convenience |
| Guild alliance | A bond between guilds | Allies cannot attack each other until a player leaves the alliance or the guild |

Suggested alliance limits: 3 to 5 guilds, a short cooldown (5 to 10 minutes) before attacking former allies after leaving, a join delay for new members, and a reset each season. Guild officers can send a guild call (one broadcast invite) with a cooldown.

## Part 8: Weekly world boss expedition

### Access

- A stand in the city lets a player create an expedition group. The host invites friends, guildmates, alliance members or randoms through chat, and can list the group as open to all or invite only.
- **Size:** minimum 5 players, maximum 50. Level 40 is the recommended level for the first world boss and not a hard minimum. Bosses scale up to around level 50 over time.

### Window

- Open for 24 hours on Saturday in the Philippines: Friday 16:00 UTC to Saturday 16:00 UTC. The server uses UTC only.
- A run that started before the close can finish. The UI shows the opening time in each player's local time.

### Rules

- No fixed time limit. Only a hidden idle limit protects the servers.
- No revive. A downed player loses durability, respawns in the city and can watch the run. A player can also forfeit. The run fails when everyone still in it is down or has forfeited.
- A failed run gives no reward and no consolation, and the group can try again while the window is open.
- Rewards (EXP and drops) can be obtained once per boss. Repeat runs are unlimited while the boss is open, but give only 15% of the EXP and no guaranteed drops.
- Only a successful run counts toward the stat. The player stat page shows two numbers: bosses defeated (each boss once) and total kills.

### Boss mechanics

- Each boss has an arena-wide skill with a counter: a telegraph, cover that appears, then the impact.
- Cover stones block the attack once and then break, so they never hinder movement. They never spawn on a player, scale with group size, and are removed if the fight ends. They block only the boss's area attack and not player skills.

### Contribution and rewards

| Role | Contribution score |
| --- | --- |
| Damage dealer, mage, assassin | Damage dealt |
| Tank | Damage taken and absorbed (only from attacks aimed at the tank) |
| Healer | Effective healing (no overhealing) |
| Support | Buffs, damage and assists combined |

- Scores are a rate per minute while alive, divided by the target rate for the role, and capped at about 150%. The role is locked at the start of the run.
- A player who meets the minimum contribution (for example 25% of the role target) shares in the first-clear rewards and the boss count, even if downed. Below it, there is no first-clear reward.
- **Bonus RNG roll (first clear):** by percentile of personal rank in the expedition. Top 1 player 50%, rest of the top 10% 35%, top 10% to 20% 20%, everyone else who met the minimum 10%. If the expedition is in the weekly top 20 by clear time, add a flat bonus to the chance, delivered by mail after the window closes.
- Bad-luck protection guarantees the next roll after several misses in a row. The roll drops rare cosmetics, titles and rare materials, not major power items.
- A clear-time board by group size ranks successful runs.

## Part 9: Monetization

- Robux is used only for cosmetics and a pass that lasts the whole month.
- **Monthly pass:** 15% EXP and 10% drop rate, plus convenience and cosmetic perks (a monthly cosmetic, chat color, badge, extra friend slots, extra outfit slots).
- Limits: all EXP bonuses together are capped (about 30%), the boost applies to PvE only, it does not touch advancement materials or rare drops, and it has no effect on the world boss roll, contribution scores, dungeon times or rankings.
- Check Roblox's current rules on subscriptions and paid random items before launch.

## Part 10: Open items and defaults

| Item | Default used |
| --- | --- |
| Gnome race | Proposed, not confirmed |
| Human XP | 6% (5% is an option) |
| Friend cap | 100 |
| Guildmate location | Visible by default, with a hide option |
| Global chat | All servers, with spam limits |
| Expedition death penalty | Durability wear only, no item drop |
| Repeat run drops | None guaranteed, small chance of common materials |
| Halfling culprit motive and link to the three delvers | Undecided |
| Identity of the goddess and her link to Oruun, the three delvers or the dragon | Undecided, keep her unnamed |
| Cause of the soul's pain and regret | Undecided, keep blank until a later chapter |
| Season carry-over | Undecided |
| Class names and the Class Trial for missed classes | Undecided |

Note: Parts 1 and 2 above were written earlier. Where Part 3 onward differs (races, world layout, dungeons, bosses), the later parts are current.

Note: Part 0 (the opening soul and goddess scene) was added later. It plays first in the player flow, so it sits above Part 1 without renumbering the other parts.
