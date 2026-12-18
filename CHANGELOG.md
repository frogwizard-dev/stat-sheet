# StatSheet

## 0.8.6

Needs FrogLib 1.30.0.

- **Easier to read on Blizzard's look.** Its text was smaller than the rest of Blizzard's character window and had no shadow, so on the window's textured background it could be hard to make out, more so at a small UI scale. It now matches Blizzard's own stats list: names, values and headers at the same size with the same drop shadow, and the small print under them bigger too. EllesmereUI's look is unchanged. Text size under /statsheet > Layout still makes all of it bigger or smaller. Thanks for the report!
- **A scroll bar you can see.** On Blizzard's look, the bar that shows there's more below was a faint thin line. It's now a gold bar on a dark track.
- **Names and numbers never overlap.** A value too long to sit beside its name (on a narrow pane, or with a big text size) goes on a line of its own under it, and a name that runs out of room ends in "..." before its value instead of running under it. The same goes for the "What +10 of each gets you" rows and the graphs, and a long header steps down a size to fit.
- **EllesmereUI's font again on EllesmereUI's look.** EllesmereUI 10.1 renamed its fonts, so StatSheet couldn't find Expressway and drew in the game's font. It now asks EllesmereUI for the new name (a font you picked under /statsheet > Layout before the rename too).
- **Other addons' stats lists stay out of the way too.** 0.8.5 kept Blizzard's stats list from catching the mouse. A stats list another addon puts in the same place now stays out of the way as well, so parts of the panel without a tooltip of their own (the "Where your swings go" bars, say) no longer show that addon's tooltips.

## 0.8.5

- **StatSheet's tabs work on Blizzard's look.** Blizzard's stats list sat invisible under StatSheet's panel and caught the mouse at the top: pointing at the tabs along the top showed Blizzard's stat tooltips, and clicking them did nothing. The list is now out of the way while StatSheet replaces it. With the gamepad interface on it stays, since the pad moves through its rows.

## 0.8.4

- **Fits Blizzard's character window again.** With the stats list replaced (the default), the window and its stats pane grow wider, but the stone strip behind your level and the sidebar buttons stayed at its old width, so the top of the pane looked cut off on Blizzard's own look (EllesmereUI's look hides that strip, so it never showed there). It now widens with the pane. Thanks for the report!

## 0.8.3

- **What's new box**: the first login after an update shows what changed since the version you last played, in a box you close with Escape (one box for every Frog Wizard addon that updated); with the gamepad interface on, one line in chat instead ("StatSheet updated to 0.8.3 - what's new: /statsheet"). The settings have a new What's new page with this version's notes and the two before, and StatSheet's page in Options > AddOns shows this version's. Nothing on a new install, and in a fight it waits until it's over.

## 0.8.2

- **Spell hit counts Shadow Focus, Holy Precision and Divine Precision.** The game's own spell hit leaves out talents that only cover one school, so "Where your spells go" and Resisted showed too many resists for shadow priests and holy casters. They now count the talent and name the school ("Shadow spells · lands 94%"). Thanks for the report!
- **See exactly what's in your hit.** The melee, ranged and spell Hit rows (and Resisted) break your hit down in their tooltips: gear and buffs, each hit talent you have with its rank and amount (Precision 3/3 +3%, Suppression 5/5 +5%, Nature's Reach 2/2...), the game's own number, and any talent StatSheet adds on top, with what a school comes to with it. "Where your spells go" names the talents it counts under the boss bar.

## 0.8.1

Needs FrogLib 1.19.0.

- Threat uses Forever's own numbers: Defensive Stance x1.8, Bear Form x2.15, Defiance only with a shield (by its rank), Righteous Fury x1.33 on everything and x2.23 on Holy (on a line of its own). Feral Instinct, Improved Righteous Fury and Blessing of Salvation no longer show (on Forever they add no threat, or don't exist).
- **Real DPS says when weapon skill holds it down.** With a weapon skill well short of your level's cap, nearly every swing glances for about a tenth of its damage (the game's own numbers), so real DPS can sit at a tenth of paper. The tile now names the skill under it ("21.6 on paper · Staves 38/100") so a low number doesn't look like a typo. Thanks for the report!

## 0.8.0

- **Tank**, a new choice on the switch for warriors, druids and paladins (warriors get the switch for the first time: Auto, Tank, Melee). Auto picks it in Defensive Stance, Bear Form or with Righteous Fury, and the switch fits all five choices (Auto, Tank, Melee, Caster, Healer) for druids and paladins.
  - The Overview's first tile shows your **avoidance** against a raid boss: the share of its swings that miss or that you dodge or parry, with what you block under it.
  - **"What +10 of each gets you"** becomes a tank's, against a raid boss: Stamina, Defense (avoidance, fewer crits, and how much more stops boss crits), Agility (dodge and armor), +100 armor (more with Toughness or in Bear Form), Strength (threat and block value) and block value.
  - On item tooltips, a tank also sees the item's **defense** (and how far short of no boss crits it leaves you), its change to your **avoidance** against a boss, and **block value**; swapping your shield for an off-hand item shows the blocks you'd lose.
  - The switch remembers your pick per class now, so a warrior's Tank doesn't follow you to your druid. A pick from before stays for each class until you change it there.
- **Healer**, a new choice on the switch for priests, druids, paladins and shamans (Auto picks it once your +healing passes your spell damage). The Offense tab becomes the **Healing** tab:
  - Tiles for your **bonus healing** (spell damage and crit under it), **crit on heals** (your heal school's crit plus Tidal Mastery or Holy Specialization, with Holy Power's bigger crits) and **mana regen while casting**, with how much of your resting regen you keep.
  - **Your heals**: each heal you know at its best rank (Chain Heal, Holy Shock, Penance and Holy Nova included), with your bonus healing and healing talents in (Gift of Nature, Purification, Spiritual Healing, Genesis, Twin Disciplines, and Healing Light, Healing Way, Improved Renew and Improved Rejuvenation on their heals): what it heals, its cast and mana, healing a second (for a heal over time, while it lasts), healing per mana, casts from full mana and how long back-to-back casting lasts before you're dry. A lower rank that heals clearly more per mana gets a line, and a party heal shows the whole party's healing too.
  - A **Healing** block: mana, mp5 from gear, regen resting and while casting, and what your talents add to heals.
  - The Overview's first tile shows bonus healing, and **"What +10 of each gets you"** becomes a healer's: +10 healing and +1% crit on your biggest heal, Intellect, Spirit (with what it gives while casting), mp5 and Stamina.
  - On item tooltips, what the item's healing change does to your biggest heal ("Greater Heal +34 a heal").
- Shared code (FrogLib 1.17.0): reading a spell's average from its tooltip, and items' tank stats kept once read.

## 0.7.0

- **Your talents count before you equip.** Item tooltips and "What +10 of each gets you" used to treat +10 Strength on an item as +10 on you. They now count the talents, forms and buffs on your character that change what a stat is worth:
  - A stat raised by a share: Divine Strength and Divine Intellect (paladin), Heart of the Wild (druid: Intellect, Strength in Cat Form, Stamina in Bear Form), Living Spirit (druid), Lightning Reflexes (hunter), Arcane Mind (mage), Mental Strength (priest), Toughness and Ancestral Knowledge (shaman), Demonic Embrace (warlock). Blessing of Kings and Spirit of Zandalar count too.
  - Intellect as attack power: Mental Dexterity (shaman) and Careful Aim (hunter). +10 Intellect then shows the damage a second it adds. Thanks for the suggestion!
  - Intellect or Spirit as spell power: Mental Quickness (shaman), Champion of the Light (paladin), Natural Instinct (druid, healing), Spiritual Guidance (priest).
  - Armor: Toughness (paladin) and Bear, Dire Bear and Moonkin Form raise armor from items; Arcane Resilience (mage) turns Intellect into armor.
  - More health with Survivalist (hunter) and Improved Reincarnation (shaman), more mana with Fel Vitality (warlock).
  - The numbers come from each talent's description at your rank. A "+10" row says what the ten come to on you ("+11 Strength on you").
- **Healing before you equip** counts a "damage and healing" item's healing, so swapping one for a +healing item shows the real change. Spell power and healing round to the nearest point instead of dropping the fraction.
- /statsheet audit saves the talents it found and what they count for.

## 0.6.3

- **Hit counts your gear's hit rating.** Hit Chance in Caps, the Hit rows (melee, ranged and spell) and everything worked out from them (where your swings, shots and spells go, real DPS, what +1% hit gets you) only counted hit from talents and buffs: a paladin with Precision and 3.9% from gear showed 3%, not 6.9%. They now add the two up as the game's own character sheet does. Thanks for the detailed report!
- **Healing on the Overview**: as a caster, the Spell Power tile shows your bonus healing under it when +healing gear takes it past your spell damage, so you don't need the List tab for it.
- Shared code (FrogLib 1.16.0): hit chance counts hit rating.

## 0.6.2

- The audit's chat lines wait for the end of combat when they come during it; "run the audit out of combat" shows on screen at once. Shared code (FrogLib 1.13.0): chat lines that come during combat wait for it to end (a line printed in combat taints the chat history, as EllesmereUI found).

## 0.6.1

- Shared code (FrogLib 1.12.0): see its notes for the rest of what's fixed.

## 0.6.0

- **Tidier tabs**: each block now sits with the stats it belongs to.
  - **Offense** leads with your main kind of attack, then its **Caps** (moved here from the Overview), then where your swings, shots or spells go and where your damage comes from. The other kinds of attack come after.
  - **Defense** starts with your armor, defense skill, dodge, parry and block, then what happens when you're swung at, tanking, armor by enemy level, and what was measured in your fights.
  - **Gear** keeps to your gear: what your items give, ammo, weapon buffs and enchants, what changed since you logged in, then professions. **General** (speed, threat) moved to the Overview.
- **Defense skill** is on the Defense tab now, not in Caps. If you'd pinned it, the pin moves with it.
- **One Melee / Ranged / Caster switch**, in the same place at the top of the Overview and Offense, drawn as one outlined group. "What +10 of each gets you" no longer has a switch of its own.
- On the Offense tab, the plain Hit row makes way for Caps' Hit Chance, which shows the same number against the hit you need (unless Caps is turned off).
- The Overview's General block no longer repeats the rage or energy shown on the tile above, and normal running speed (100%) counts as a zero, so the block only shows up when something's changed.
- A stat that would sit alone on half a row (Crit once Hit has made way, Dodge with no parry or block) takes the whole row instead of leaving an empty half beside it.
- Attributes leave out effects that come to nothing, such as "+0 RAP" on a warrior's Agility.
- **Look**: more room between blocks, a faint stripe on every other row in the EllesmereUI look (as the Blizzard look already had), a thin bar in each big number's colour along the top of its tile, and one decimal on bar legends ("Hit 61.7%").

### Improvements

- **Weakest pieces** on the Gear tab: your empty slots in one card, then the four lowest item level pieces you wear, where an upgrade does the most.
- **Over time** on the Gear tab: line graphs of your real DPS (ranged DPS for hunters shown as ranged, spell power for casters) and effective health, from the first time you log in with this version, kept per character. A point goes in each time one moves by 1% or more, or you level.
- **Pet**: its health, damage and happiness are big numbers under the Pet header, like the other tabs' (happiness's tooltip still has loyalty, training points and food), with its other stats underneath.
- Both new blocks can be hidden in the settings.
- **Weapon skill past the cap** (racials, Edgemaster's Handguards) now counts: fewer misses and dodges, most of all against bosses, following the curve of Forever's own hit table (a 305 sword misses a raid boss 5.4% of the time, not 9%). The weapon skill row says so. From FrogLib 1.11.0.
- **Before you equip, for hunters**: a bow, gun, crossbow or thrown weapon shows the **Ranged DPS** it would give you, and so does any item's Agility or attack power; the melee line is called Melee DPS. A **wand** shows its Wand DPS.
- Before you equip: armor and weapons your class can never use (plate for a mage, axes for a rogue) get no comparison. Mail and plate are still compared for the classes that learn them at 40.
- Before you equip: a druid in cat or bear form doesn't see weapon damage changes, which don't count in a form.
- **Rage**: the rage a minute counts both hands when you dual wield.
- **Measured in your fights** pauses while a bleed (Rend, Deep Wound, Garrote, Rupture, Rake, Rip and creatures' bleeds of those names) is on you, since its ticks look just like swings.
- **+10 Agility** only counts crit up to the white-hit crit cap.
- A druid's Agility row shows "cat AP" only outside Cat Form (in it, the AP line already counts it).
- "Since you logged in": gear swapped in the same moment as a level-up gets its own card.
- /statsheet audit full stops if combat starts partway through.
- Under the hood: the panel ignores other players' pets coming and going, and some leftover code is gone.

### Fixes

- **Measured in your fights** counts your hits taken again. A Forever update hides from add-ons how hard each hit lands, and since then every hit was left out, so Avoided read nearly 100% and Crits taken and Crushing 0%. Hits count again without their size; only the Average hit row stays hidden while the game keeps it to itself. A hit the game shows only as "Block" counts as blocked.
- A druid in cat or bear form sees their energy or rage on the Overview's third tile, not their mana.
- **+10 Spirit** shows what ten more points really add (a quarter of a point of mana a tick for priests and mages, a fifth for everyone else) rather than the average, which counted regen's fixed part too and overstated it. The health line is gone from it.
- **+10 Stamina** and **+10 Intellect** count the first 20 points (1 health or mana each) properly when the ten cross them.
- Spells always have at least 1% to be resisted, so "Resisted" and "Where your spells go" no longer say 0% / lands 100%.
- Wands: no attack power row or "dps from attack power" (wands are spell damage). Casters see their wand on the Offense tab.
- The off hand's tooltip and "Where your damage comes from" count the off hand's half of the attack power bonus.
- Hunters shown as ranged no longer get a melee dual-wield note on Hit Chance.
- Bag space counts only ordinary bags, not quivers, ammo pouches or soul bags.
- Auto picks Caster for paladins and shamans whose +healing is the bigger part, not only spell damage.
- A druid in Cat Form shows its threat (x0.71). From FrogLib 1.11.0.
- "Resist" and "Resisted (boss)" use the same school names and colours.
- **Pins**: rows whose names change (rage or energy, your pet, the ranged weapon or wand, armor by level, weapon skill, the List tab) keep their pin when the name changes, shift-click unpins them instead of adding a second pin, and the same row never shows twice.
- **Since you logged in**: gear with +Defense or +weapon skill no longer also logs a skill-up, moving a ring to the other finger isn't logged as a change, and anything that happens in combat (a level-up on the killing blow, skill-ups) is logged once combat ends, with its full changes.
- Measured mana regen: a fight no longer drags the resting rate down, and a drink or potion doesn't show as the live rate.
- Item tooltips: losing +healing is shown, a second copy of a ring or trinket you wear is compared with the other slot, an item the game hasn't loaded yet isn't shown as all loss, and tooltips the comparison adds nothing to are left alone.
- The panel stays put if one block can't be worked out (the rest of the tab still shows), the scroll position stays in range when a block folds away, and the tabs shrink to fit a narrow panel. The "Show as" label steps aside when there's no room for it.
- With "Replace the stats list", the window isn't widened while the panel still has to sit beside it (before the game's stats list exists).
- /statsheet audit: a row with nothing to show is recorded as "not shown", not as an error.

## 0.5.0

- **Ranged** on the switch, for hunters, and what Auto now picks for them. The Offense tab leads with your ranged weapon's paper DPS, shot speed and real DPS, and shows where your shots go against an enemy of your level and a raid boss. "What +10 of each gets you" weighs Agility, Stamina, Intellect and hit for your shots (Strength gives hunters no ranged attack power, so it's left out).
- As ranged, the Caps section shows your ranged weapon skill and the hit your shots need.
- Hunters no longer see Caster on the switch; Melee is still there.
- The Ranged section shows your ranged hit chance.

## 0.4.2

- Before you equip: a ring or trinket is now compared with both of the ones you wear, a block for each, so you can see which to swap out. To see only the weaker one, as before, turn off "Compare a ring or trinket with both you wear" in the settings.

## 0.4.1

- Before you equip: a one-hand weapon is compared with your main-hand weapon, not your shield or off-hand item (unless you're dual wielding).
- Under the hood: its combat maths now lives in FrogLib, shared with other add-ons.

## 0.4.0

- **Auto** on the Melee / Caster switch, now the default: mages, priests and warlocks see caster numbers, warriors, rogues and hunters melee, a druid follows its form (cat and bear are melee), and a shaman or paladin goes by whether their spell power or attack power is the bigger part. Picking Melee or Caster still sticks, and a choice you'd already made is kept.
- **Pinned**: shift-click any stat row, on any tab, to pin it to the top of the Overview. Shift-click it again to unpin. Pins are kept between sessions.
- **Narrow layout**: with little extra width, or a slim panel beside the window, the big numbers go two to a row and stats that sat side by side get a line each.
- The small line under each big number wraps onto a second line instead of being cut off, and some are shorter.
- A tab's sections no longer repeat what its big numbers above already show (spell power, spell crit and mana regen as a caster, the main hand as melee).
- The small grey lines under stats are brighter and easier to read, in both looks.
- Section headers fold with an arrow before the name, and the whole header row can be clicked.
- A soft fade at the bottom of the panel shows there's more to scroll to, and at the top once you've scrolled down.
- Gains and losses in "Since you logged in" and on item tooltips use the same softer green and red.
- The sheet is lighter on your game in combat: it holds still while you fight and catches up the moment combat ends.
- The Gear tab's weapon buff and ammo timers, and the "4m ago" times, now count down while you watch.
- Before you equip: a two-handed weapon is compared with what's in both your hands, an off-hand weapon counts for half its damage, and a ring or trinket is compared with the weaker of the two you wear.
- "Measured in your fights" on the Defense tab no longer counts falling or lava damage.
- "Replace the game's stats" now takes over properly even if the game's stats list wasn't ready when you logged in.
- Glancing blows now come from the game itself, so they match Forever's live rules rather than the beta's.
- Options > AddOns with the gamepad interface: the Frog Wizard pages no longer upset the game's gamepad navigation (which could bring up errors on opening the settings). From FrogLib 1.5.0.

## 0.3.8

- The **List** tab shows your pet's stats under your own while it's out: the game's own pet stats, its damage per second and attack speed, a hunter's pet's happiness (and the damage it's worth), loyalty, training points, experience and the food it eats, and its resistances.

## 0.3.7

- New **List** tab: every stat the game's own character sheet can show, one per line in groups, with the game's own tooltips (the same list FrogUI can put in the stats pane).
- New on the Defense tab, **Tanking a raid boss** (shield users, warriors, paladins and druids in bear form):
  - **Crushing blows**: how often a boss three levels up lands one, and how much more miss, dodge, parry or block pushes them off the table, including whether Shield Block or Holy Shield covers it while it's up.
  - **Crits from a boss**: its crit chance on you, and the defense that stops it altogether.
  - **Block value**: how much damage each block takes off.
- New on the Offense tab, **Rage** (warriors, druids in bear form): about how much rage each white hit gives and how much a minute your swings make, and the rage from damage taken.
- New in Caps, **Crit cap (boss)**: the most crit your auto-attacks can use against a boss from behind, after its misses, dodges and glancing blows.
- New on the Gear tab, **Ammo & weapon buffs**: your arrows or bullets and how many minutes of shooting they last, and the time left on poisons, imbues, oils and stones.
- **Threat** (with the tanking lines, or with the general stats for anyone else it applies to): your multiplier from stance or form, Defiance or Feral Instinct, Righteous Fury and Blessing of Salvation, part by part.
- **Measured in your fights** on the Defense tab: what enemies' swings really did to you this session, from the game's own combat feedback: how many you avoided, blocked, took as crits or crushing blows, and your average hit taken.
- **Resisted (boss)** in Defense: your average partial resist for each school, against a boss and against your own level.
- **Hit Chance** when dual wielding: the target is for your white hits, and it now says the lower one your special attacks need.
- **Pet** on the Offense tab (hunters, warlocks): its health, damage, attack power, armor, experience and resistances; a hunter's pet's happiness and the damage it's worth, and its loyalty and training points.
- **Ready to go** on the Overview: buffs the classes in your group (you included) can give that you haven't got, and your own class's that you know but haven't put up, plus your free bag space.
- **Enchants** on the Gear tab: gear that could carry an enchant but doesn't. **Professions**: each with its cap, and a note when it's near enough to see a trainer.
- Each new section can be hidden in the settings.

## 0.3.6

- Settings: a dropdown shows the current choice afresh whenever its page opens, and shift-clicking + or - moves ten steps at once. The settings controls now come from FrogLib, shared with Frog Wizard's other add-ons.
- The panel's hairlines (card edges, the tab rule) are one screen pixel thick at any UI scale; they could be two.
- Text no longer has its font set again on every refresh when it hasn't changed.
- With FrogUI's wider character window too, the window now grows by both: the stats panel no longer hangs past the window's edge, over the round tabs beside it.

## 0.3.5

### Under the hood
- Values the game hides from add-ons are checked for first everywhere (the stat audit's shapeshift form, unreadable stats), with FrogLib's checks shared with the other Frog Wizard add-ons.
- The tab row's class colour is FrogLib's: a class colour add-on's colour is used if you have one.

## 0.3.4

### Under the hood
- Shares its options page and its texture and font lists with the other Frog Wizard add-ons (one copy of the code, so a fix reaches them all at once). Nothing changes in how it looks or works.

## 0.3.3

### Options
- Listed with the rest of Frog Wizard's add-ons: under a "Frog Wizard" heading in the AddOn list, and in its own "Frog Wizard" section of Options > AddOns, whose page lists them all with a button to each one's settings.

## 0.3.2

### Changes
- On the Overview, your attributes and what they give you (crit, attack power, health, mana, regen) now come before "What +10 of each gets you".
- On the Offense tab, your stats (Melee, Ranged, Spells) now come before the breakdowns: "Where your damage comes from" and "Where your swings go" as melee, "Where your spells go" and "Casts from full mana" as a caster.

## 0.3.1

### New
- **More room**: the character window and its stats pane are 110 wider, so nothing is cut short. Adjust it with Extra width in the settings (0 puts the window back to its normal size).
- **Melee or Caster changes the Offense tab.** As a caster it shows spell power, spell crit and mana regen; where your spells go (hits, crits, resisted) against your level and a raid boss; and how many casts a full mana bar gives for each of your spells. The Overview's first tile follows the switch too. The switch now also sits at the top of the Offense tab.

### Changes
- "Since you logged in" is a card per change, much easier to read: the item's icon and name in its quality colour, how long ago, what it replaced, the stats that moved, and what they add up to (real DPS, effective health). Skill-ups say what they improved.
- Legend labels under the bars size their columns to fit, so they no longer run into each other.

## 0.3.0

A redesign: four tabs, numbers that tell you something, and the look of whichever character sheet you use.

### New
- **Tabs**: Overview, Offense, Defense and Gear, instead of one long list. The tab you were on is remembered.
- **Real DPS**: what your auto-attacks really do after misses, dodges, glancing blows and crits, next to the paper DPS the game shows.
- **What +10 of each gets you**: how much +10 Strength, Agility, Stamina, Intellect or Spirit would add for you right now (DPS, effective health, mana, regen), with a melee / caster switch.
- **Where your swings go**: a split bar of hits, glancing blows, crits, misses and dodges, against an enemy of your level and a raid boss.
- **When you're swung at**: the same for attacks against you, including crits and crushing blows.
- **Caps**: weapon skill, defense and hit, each with a bar and what being short costs.
- **Since you logged in**: gear swaps, skill-ups and level-ups, with what each changed (including real DPS and effective health).
- **Item tooltips** show what wearing that item instead of yours would change: real DPS, effective health, spell power, mana and regen. Can be turned off in the settings.
- Gear tab: item level, durability, your weapon's own DPS, and what your items add up to.
- The EllesmereUI look uses Expressway; the Forever look uses the game's own fonts (Friz Quadrata, with Arial Narrow for the small print).

### Changes
- The Insights section is gone: its numbers now live in the tiles and bars.

## 0.2.0

### New
- A new look. Four headline numbers on top (health, mana, DPS and how much armor takes off; spell damage instead of DPS for mages, priests and warlocks), thin bars for weapon skill, defense and durability, and details beside each stat's name, or underneath when they don't fit.
- The panel matches the character sheet it's on: EllesmereUI's dark skin (coloured headers between thin lines), or Blizzard's own Forever look (its bronze header bars, shaded rows, gold names and white values). It follows the sheet by itself, or you can pick one in the settings.
- Click a section's header to fold it away; it stays folded.
- General now has your average item level, durability (with your most worn item) and what your equipped items add up to.
- Attributes show what they give, worked out exactly as Forever's own character sheet does: attack power and block value from Strength; crit, attack power, dodge and armor from Agility; health from Stamina; mana and spell crit from Intellect; health and mana regen from Spirit. Turn it off in the settings to go back to two stats to a row.
- Weapon skill, named for your weapon (for example "Two-Handed Maces 40/45", in yellow below the cap), with what being short of the cap costs. Its tooltip shows your hit and crit against your own level and raid bosses, and how often your hits glance on a boss.
- Defense skill, with the chance enemies of each level miss, crit and land crushing blows on you.
- Energy regen while you're in cat form.
- New Insights section: effective health against physical damage, your chance to miss with melee and spells and to be dodged (for enemies up to 3 levels higher, in the tooltips), your chance to avoid melee attacks or be critically hit, and how long your mana takes to fill from empty.
- Mana regen is measured as you play. A tick by Mana Regen means the game's number checked out; if the measurement disagrees, it shows what was measured.
- Armor's tooltip shows the damage it takes off against enemies up to 3 levels above you.
- `/statsheet audit` saves the stats the game reports, for checking the panel's numbers.

### Changes
- Every rule now comes from Forever's own interface code, so the panel agrees with the game's sheet: armor reduction, miss, dodge, glancing and crushing chances, and weapon and defense skill.
- Grey details (what a stat gives, what armor takes off) move to a line of their own when they don't fit beside the value, instead of running over the stat's name.
- Mana regen shows a decimal (37.5 rather than 38); the game's sheet rounds it down to 37.
- The weapon tooltip explains why the game's own sheet can show a slightly lower DPS (it rounds the damage first).

## 0.1.0

First version.

- Replaces the character sheet's stats list with one compact panel that shows every stat at once, two to a row, with no scrolling.
- Weapons show their damage, swing speed and DPS on one line (main hand, off hand, and ranged or wand), with no need to hover.
- Attack power shows how much DPS it adds; mana regen shows both the out-of-casting and while-casting rates.
- Spell damage, healing, crit and hit; dodge, parry, block, armor (with the damage it takes off) and resistances.
- Buffed stats show in green and lowered ones in red. Hover any stat for the breakdown (per-school spell power and crit, base and bonus, and so on).
- Matches EllesmereUI's character sheet colours and font when it's installed.
- Settings (`/statsheet`): put the panel beside the window instead of over the list, font, text size, row spacing, hide zero stats, and which sections show.
