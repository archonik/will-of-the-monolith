# The Will of the Monolith

Monolith quest line for STALKER GAMMA 0.9.5.1 (MO2 mod, story-mode Monolith start). In development: quests 0 to 5 and
the finale. The design is in
[gamma-toolkit](https://git.bolicek.cz/stalker/gamma-toolkit/-/blob/main/research/will-of-the-monolith-design.md).

Warfare is not supported: the quests need story mode, and the new-game menu allows only one of the two. Azazel mode is not
supported yet either.

## Quest 0: Seek the Vessel

Charon, in the basement of the Palace of Culture, has a line for a story-mode Monolith player until he has given the
quest. It places the Vessel one floor above him, at the fire, and gives the task. Talking to the Vessel ends it,
without a reward. He stays there until the finale. He was the Prophet at first, and the ids still say so.

The player fled the battle for the Brain Scorcher and left their brothers there, and the quest line is the punishment:
accepting quest 1, the Vessel's first, makes a pact with the Monolith, and the Zone marks them (info portion
`wotm_marked`). Whoever leaves the Monolith with the mark dies within a second, and the pact is why deserting quest 2's
raid kills. Charon takes the mark off after the finale. A player accepts every quest of this line with "For the Monolith!"; only Charon's repeatable jobs are taken in GAMMA's
own words.

`gamedata/scripts/wotm_quests.script` holds the steps and `modxml_wotm.script` adds Charon's line while his file loads.
The file layout follows iTheon's New Tasks. Played in game on 2026-12-27 from Charon to the end of the talk with the
Vessel, saved, and loaded again.

## Quest 1: The Regenerator

1. The Regenerator Plans: the Vessel sends a story-mode Monolith player to the Jupiter factory for two halves of the
   plans. For both he pays 30,000 RU and an Artefacts Melter, which the Battery needs and only ecologists sell, and the player
   knows the recipes from then on.
2. The Regenerator: build the prototype and bring it to him, for 20,000 RU and an "Apocalypse" Helmet.

Each of the two payments, and the one for quest 2, also brings 150 goodwill with the Monolith and 150 with Sin.

| When | What appears |
|---|---|
| the player is on Jupiter | the squads below, one half of the plans on a table in the control center, the other in the development area |
| the player holds both halves, still on Jupiter | 5 mercenaries who patrol the path in front of the factory: 1 master, 2 veterans, 2 experienced |

| Squad | Where | Who |
|---|---|---|
| `dogs`, `pseudodogs` | the path in front | 4 dogs, 2 pseudodogs |
| `dogs2` | the east side | 4 dogs |
| `merc1` to `merc3` | the southeast part | 1 veteran, 2 experienced each |
| `merc4` | between them and the middle | 1 master, 2 experienced |
| `eco1`, `eco2` | the development area | a veteran and a trainee, an experienced and a trainee |
| `eco3`, `eco6` | the southwest, the middle | a veteran and an experienced, a veteran and a trainee |
| `eco4`, `eco5` | the northwest, under the control center | a master and a veteran, an experienced and a trainee |
| `sniper` | upstairs at the control center | a master with a sniper rifle, from those GAMMA gives master mercenaries |

Mercenaries and ecologists hold their posts until they see somebody, are shot at or notice an enemy within 25 m. Whom a squad has
seen it goes after, until GAMMA lets go of him: 3 to 8 minutes without seeing or hearing him, or over 100 m away. The sniper
shoots from where he stands.

Two sides fight as one squad each, from their own posts: `merc1`, `merc2` and `merc4` around the entrance hall (`merc3` upstairs
fights alone), and `eco3` to `eco6` with the sniper in the big hall. Once one of a side, or of any squad, fights the player, the
others learn within a second where he is and come too, except that the sniper stays upstairs. A guard killed before he notices
the player calls nobody. GAMMA lets people crouch and wait once they lose sight of somebody within about 40 m;
the patrol at the way out does not, because in the open that looked like giving up.

The quest is meant for a player with basic tools and some luck with the weapon, or with advanced tools.

Everything appears once. Handing in the plans opens the recipes below; handing the prototype to the Vessel ends the quest,
switches the recipes off and takes what is left of the parts.

Once Charon has called for the Vessel, leaving the Monolith fails the open quest and ends the quest line for good, also
between two quests. A disguise does not count as leaving. Quest items the player drops stay where they are; GAMMA would
otherwise delete them after some hours.

The spots are at the top of `gamedata/scripts/wotm_quests.script`, the squads (`wotm_factory_` and the name above) in
`squad_descr_wotm.ltx`, their posts and the patrol in `gamedata/configs/scripts/wotm_factory.ltx`. A squad stays because it is
its own target; GAMMA would otherwise send it to one of its smart terrains.

Both parts were played in game on 2026-12-27, to the end, and again on 2026-12-30 with the enemies above: the
linked squads come for the player together, also out of the building, the patrol keeps after him, and `merc3` and the sniper hold
their posts.
Leaving the Monolith and dying for it was played on 2026-12-29, and living on after the report to Charon. Still to check in
game: "For the Monolith!", and finding a dropped plan again after some hours.

## Quest 2: The Raid

The Vessel sends the player to the main entrance of the CNPP. One minute after they arrive, the army attacks. The
soldiers run to the player and fight every enemy they see on the way:

| Wave | Soldiers |
|---|---|
| 1 | 16 experienced |
| 2 | 16 veterans |
| 3 | 4 masters, 12 veterans |
| 4 | 4 legends, 12 masters |

Every wave is four squads of four, one at each of four spots in a half circle 125 to 230 m around the entrance. Three
pairs of Monolith guards, each a master and a veteran, hold two posts outside and one inside, besides the ones GAMMA keeps
there; nobody replaces the fallen. The next wave comes 30 seconds after at most 2 soldiers are left. Going more than 200 m from the entrance, or to another
level, for 30 seconds fails the quest and kills the player; losing the guards does not. No emission or psi storm starts during the raid, a disguise comes off,
and the goodwill the army had at its start comes back when it is won. The Vessel pays 20,000 RU, the Monolith's AK-12
(`wpn_wotm_ak12`) and 90 rounds of 5.45x39 FMJ.

The Regenerator stands inside the entrance, from the player's first visit on, and stays after the raid. Within 10 m of it the
player heals at twice the campfire's rate, unless they were hurt in the last 5 seconds: with
[campfire-regen](https://git.bolicek.cz/stalker/campfire-regen) twice its options (health, limbs, psi; not its permanent
pre-heal), without it twice GAMMA's health rate. Until quest 3 has brought
the calibration data, every 30 seconds near it bring a jolt to the head: ringing ears, a short shake and blur, and a little psi
damage that stops at half of the psi health. It is Hideout Furniture's psi-light with a yellow light.

GAMMA's army stops at master, so the script sets the soldiers' ranks (`wotm_rank` in `squad_descr_wotm.ltx`). Their guns come from
GAMMA's army lists, one per rank (`mod_npc_loadouts_wotm.ltx`).
Played in game on 2026-12-27 from the Vessel to his payment, with the healing, the blocked psi storm, the returned goodwill and
both ways of leaving, on foot and through the entrance of the CNPP.

## Repeat raids: Defend CNPP Entrance

After quest 2, Charon offers the raid again as an ordinary task, on the PDA's task board and when asked for work, and
again 5 days after the last one ended. It runs like quest 2, with these differences:

- The attackers are loners, UNISG, mercenaries, Duty or the army, picked at random when the player arrives at the CNPP
- Three waves of 16: 4 masters and 12 veterans, then 4 legends and 12 masters, then 16 legends
- A guard post whose pair fell has a new pair when the player arrives
- Leaving loses the raid and 200 goodwill with the Monolith, but does not kill; cancelling the task between the warning and
  the win costs the same. The goodwill the attackers had at the start comes back either way
- Charon pays 40,000 RU, 2 army medkits and Ibuprofen, and no goodwill

Played in game on 2026-12-28 against loners: once left and lost, once from the task board to the payment.

## Quest 3: Calibration

The Vessel sends the player to Laboratory X-16 (Yantar) for a case with psi-calibration data, and gives them 2 morphine. 38
people guard it and 8 more come once the case is taken, mercenaries and ecologists in scientists' suits. The squads stand where
they were marked in game:

| Squad | Where | Who |
|---|---|---|
| `merc1` | the top | 5 legends |
| `merc3` to `merc5` | the way down | 3 masters and 2 veterans each |
| `merc6` | the way in to the ecologists | 2 legends |
| `eco1` to `eco4` | the hall with the brain | 2 each: a trainee, experienced or veteran mix |
| `eco5` | the control center, with the case | 1 master, 3 experienced |
| `merc7`, `merc8` | the way on to the exit to Yantar | 2 legends each |
| `exit1`, once the case is taken | the way back, in the room with the toilets | 1 legend, 3 masters |
| `exit2`, once the case is taken | the room before the exit to Yantar | 1 master, 3 veterans |

The ecologists and `merc6` to `merc8` keep their posts, all others come at the player. `merc1` climbs down the ladder in the
fight and often dies there; GAMMA's combat type `camper` did not stop it, so nobody waits below. A guard who keeps his post
fights whom he sees, wherever that leads, but he does not go after anyone else who is more than 25 m from his post, nor once he
is more than 10 m from it himself. A hit sends his whole squad after the shooter for 30 seconds. Nobody has to be killed. While
the quest is open X-16 has no mutants, and a disguise comes off there. The Vessel pays 30,000 RU, the Tactical Kit
(`mono_kit`), 200 goodwill with the Monolith and Sin, and the Monolith's AK-12 if the player carries none; the survivors disappear and
X-16's smart terrains bring mutants again.

GAMMA's psi field in the lab killed a Monolith in disguise although the machine is off for them; it now stays off with the
machine (`mod_yantar_psi_radiotion_75_wotm.ltx`). Played in game twice on 2026-12-28, from the Vessel to his payment. First all
the guards ran to the player at once: the elevator was the worst part and the second half almost empty. Then all of them kept
their posts and nobody stood at the elevator, which was far too easy. The mix above, played to the case and `exit2` the same
day, is what the user wants: time to heal after the ladder, then real pressure, and legends who wait at both ends of the hall.

## Quest 4: Broken Convoy

The Monolith has caught a wounded soldier with orders from Kyiv: a captain is on his way to the army's headquarters in
Agroprom, and a transport with uniforms and armour broke down just short of it, in Garbage. The Vessel sends the player for
the two locked cases in it, 9.4 and 8.5 kg, so that the spy who takes the captain's place looks the part. Soldiers, truck
and cases appear when the player comes to Garbage, where they were marked in game, between the southern exit to Agroprom and
the Vehicle Graveyard:

| Squad | Where | Who |
|---|---|---|
| `guard1` | 24 m from the truck | 1 master, 3 veterans |
| `guard2`, `guard3` | on the way to the graveyard, on the way to the exit | the same each |
| `guard4` | the Makeshift Outpost, where GAMMA has loners | the same |
| `help1`, `help2`, once fewer than 3 guards are alive | beside the exit to Agroprom | 1 legend, 3 masters each |

`guard1` keeps his post like the guards in X-16. The other three leave theirs and go after the player once the player has
hit any soldier of the convoy or been hit by one; the help does so right away. Nobody has to be killed: in an army disguise
the player can walk up and take the cases, as long as GAMMA's suspicion meter allows. Other disguises work as in the rest of
GAMMA, which lets Duty and ecologists near the army, until the player takes a case: then they are found out and the squads
come. Emissions and psi storms spare the convoy's soldiers. Until the quest is done, army kills in Garbage cost no goodwill.
The Vessel pays 20,000 RU and 200 goodwill with the Monolith and Sin, and the survivors and the truck disappear.

The truck is the base game's ZIL-131 as a fixed object, like the wrecked helicopter Anomaly places in Pripyat. Played on
2026-12-28: in an army disguise the player left with both cases, no alarm and all 16 guards at their posts; by force
`guard1` stayed near his post, the others and the help came, and all 24 soldiers died. In a wrong disguise the player was
found out on taking the first case and the soldiers attacked at once; that run needed god mode. After the last payout the
truck was gone.

## Quest 5: The Captain

The Vessel hands the player a spy, who comes along as a companion from Pripyat on. He goes down but never dies, takes no
companion slot, and in a disguise he attacks nobody until the player does. Together they kill the captain and his whole
escort, who patrol the southern road of Darkscape between ten spots marked in game, the last one near the exit to Cordon:

| Quest 4 | Escort |
|---|---|
| no aggression | 4 masters, 4 veterans |
| any (`wotm_convoy_alarm`) | 4 legends, 8 masters, 4 veterans |

They start at the eastern end, over 1 km from both ways into the level, and walk while the player is within about 400 m. After
a hit by the player they come after them until 30 seconds after the last one. Kills cost no army goodwill while the squad is
near. Emissions and psi storms spare them. Once all are dead the player talks to the spy, who takes the captain's place while
the screen is dark: another NPC with the captain's face, voice and faction, because a living NPC's voice can't be changed.
What the spy carries then is lost.

The player brings him to Colonel Kuznetsov, on the top floor of the headquarters in Agroprom, in an army, Duty or ecologist
disguise. The captain has to stand within 10 m. The mod remembers a player who came as a guide, in any but the army's
uniform (`wotm_captain_guide`), for the two endings of the finale. Kuznetsov can't die while the quest needs him, a dead one is
brought back at its start, and his storyline against the Monolith is not offered to a story-mode Monolith. The Vessel pays
30,000 RU and 150 goodwill with the Monolith and Sin.

Played on 2026-12-28 from the Vessel to his payment, in an army uniform with 8 escorts, while the captain still walked between
Cordon and Darkscape and the spy changed right after the last kill. The patrol, the talk before the change and the escort of
16 have only run in the automated test.

## The finale: The Will of the Monolith

Offered by the Vessel once quest 5 is paid. He and four Monolith legends come along as companions from Pripyat on, take no
companion slots, and in a disguise attack nobody until the player does. The Vessel goes down but never dies, the four can.

| Where | Army |
|---|---|
| Dark Valley, X-18: a battle for show, 12 Monolith masters against 12 soldiers | begins when the player is within 150 m; each side goes after the other squad by squad, and nobody has to win |
| Dark Valley, before the exit to Darkscape | 2 squads of 1 master, 3 veterans |
| Darkscape, road 1 and 2 | 2 squads of 1 master, 3 veterans each |
| Darkscape, road 3 and 4 | 1 master, 3 veterans and 1 legend, 3 masters each |
| Darkscape, road 5 | 1 legend, 1 master, 2 veterans and 2 legends, 2 masters |
| Darkscape, the crossing | 2 waves of 4 squads of 1 legend, 2 masters, 1 veteran |

Every squad waits at its spot (`wotm_finale.ltx`) until the player comes within 100 m or one of its encounter is hit, then all
squads of the encounter go after them and never stop. On the road the reinforcements come up: once two or fewer of a spot are
left, the two squads of the next one run there, road 2 to road 1 and so on to road 5; those at the crossing stay. The marker
leads from squad to squad, on to the next one once a squad is dead: in Dark Valley and then to the exit, in Darkscape and then
to the crossing, there also as soon as its soldiers attack. Only the crossing has to be won. Its second wave comes 30 seconds
after two or fewer of the first are left, and attacks right away. Kills cost no army goodwill in Dark Valley and Darkscape,
and there are no emissions or psi storms in Darkscape until the crossing is won. The captain from quest 5 stands with the last
soldiers: he fights nobody, nobody fights him, and he can't be killed.

Then the Vessel gives his last commands, his brothers drop dead, and he is gone. What the captain says depends on quest 5:

- The player came to Kuznetsov as a guide (`wotm_captain_guide`): he is a witness, and the captain shoots him. The player
  wakes up in Pripyat with everything they carried; they never really die, because Ironman would delete the save. Charon
  pays, and the achievement "The Will of the Monolith" is earned.
- The player came as a soldier: they put on an army uniform and report to Kuznetsov with the captain, for 20,000 RU, two army
  medkits and 200 goodwill with the army. Charon pays, and "Against All Odds" is earned as well.

Charon pays 50,000 RU and 200 goodwill with the Monolith and Sin in both, and takes the mark of the pact off: from then on
leaving the Monolith kills nobody.

Both achievements get an entry in the PDA's guide and in its statistics once they are earned. Before that nothing shows there,
because nobody should know that there are two endings. `tools/achievements.py` draws their pictures, the patch of the rifles in
the same colours: blue on the Monolith's AK-12 and for "The Will of the Monolith", gold on the "Monolith's Light" and for "Against
All Odds". Until then the rifles are the only hint at two endings; in quest 5 the Vessel and the PDA hint at the two ways
to come to Kuznetsov, not at what follows from them.

The finale was played to both endings on 2026-12-29.

## Charon's other repeatable jobs

Once the plans are handed in, Charon has four more jobs besides the raids, so that nobody is stuck on the Regenerator's ingredients.
They stay open after that quest and after the finale, and end when the player leaves the Monolith:

| Job | What | Pay in RU | Again after, in game time |
|---|---|---|---|
| Hunt: Chimeras | 1 or 2 in CNPP North, at one of three places | 11,700 to 13,500 | 8 hours |
| Hunt: Burers | 1 to 3 in Zaton, at one of three places | 9,900 to 11,700 | 8 hours |
| Hunt: Bloodsuckers | 1 to 3 in Outskirts, at one of three places | 8,100 to 9,900 | 8 hours |
| Dead Drop | documents the Vessel's informants left in a stash on this or a nearby level | 5,400 to 6,300 | 24 hours |

Places and numbers are random, and no text says how many mutants there are. They appear when the player comes to their level, and
drop their parts at GAMMA's chances. The hunt is over once all of them are dead, also when others killed them. Next to the
documents lies a fifth of one ingredient of the Technical Part, picked at random: 2 capacitors, 1 copper wire, 5 scrap or 1 battery
unit.

The player reports to Charon after each. The pay is random within the range, times GAMMA's economy setting, and doesn't depend on
the number of mutants. Each job also brings 50 goodwill with the Monolith and Sin, as GAMMA's own small jobs do for their faction,
and counts towards GAMMA's yellow stash. A failed or cancelled one costs 25 with both, but not when the player leaves the Monolith.
GAMMA's economy setting scales both numbers too. The dead drop is only offered while a stash on this or a nearby level is free. A
cancelled job has to wait as long as a finished one; its mutants stay until the hunt is taken again, its stash stays filled, and
documents from there don't count for the next dead drop.

GAMMA finds these jobs and the raid by the names of their tasks (`lider_monolith_haron_task_…`), offers them in Charon's dialogue
and on its task board in the PDA within the board's range of him, and takes them back one at a time. They count towards GAMMA's
limit of open tasks per person (2 unless changed in its settings), the raid and Charon's own two tasks included. The board's cards show what the
strings `st_taskboard_details_<task>` say. The board also looks for the names of places in there and adds more to its star bonus for
some; CNPP is written so that it doesn't recognise it, because it would pay seven times the usual bonus for the plant.

The nine places were marked in game, one of the chimeras' then moved 48 m onto ground they can walk on. All four jobs were played on
2026-12-29, still as the Vessel's and with two mutants each. Then the dead drop again, from Charon and through the task board. Not yet played: his
hunts with their random numbers.

## Regenerator recipes

In the workshop's Devices tab, once the Vessel has the plans (info portion `wotm_plans_done`) and only while the quest is
active (`wotm_regenerator_active`):

| Recipe | Tool | Ingredients |
|---|---|---|
| Technical Part | Advanced Tools | 10 capacitors, 5 copper wire, 25 metallic scrap, 2 military battery units |
| Artefact Part | Artefacts Melter | Battery, 5 Bloodsucker Hearts, 2 Chimera Hearts, 3 Burer Brains |
| Regenerator Prototype | Advanced Tools | both parts |

The plans are quest items that only look like GAMMA's recipe notes: they can't be read, because GAMMA's own notes drop too
and nobody should mix them up.

`gamedata/scripts/wotm_recipes.script` wraps the workshop's `ListRecipes` and adds
the lines with `workshop_autoinject.add_recipe` from GAMMA's `G.A.M.M.A. Arti Recipes Overhaul`, so the mod needs GAMMA. The
prototype and the Technical Part also use the psi-light model of GAMMA's `245- Hideout Furniture`.

`gamedata/textures/ui/ui_wotm.dds` holds their icons, edited from the psi-light icon of Hideout Furniture (Aoldri) and the
bloodsucker heart icon of New mutants icons parts (TDLemon). Ask both authors before a public release.

## The Monolith's AK-12s

Two rifles of their own, made from GAMMA's current AK-12 (`wpn_ak12_m1`) with its animations and sounds. Tried in game on 2026-12-28.

| | GAMMA's AK-12 | The Monolith's AK-12 | "Monolith's Light" |
|---|---|---|---|
| Section | `wpn_ak12_m1` | `wpn_wotm_ak12` | `wpn_wotm_ak12_mono_kit` |
| From | | the CNPP raid (quest 2), or the "Monolith" Kit attached to GAMMA's | the Tactical Kit of X-16 (quest 3), attached to it |
| Magazine | 30 | 45 | 60 |
| Shots per minute | 650 | 675 | 700 |
| Spread | 0.35 | 0.33 | 0.30 |
| Recoil | | 7% less | 13% less |
| Damage | 0.50 | 0.50 | 0.51 |
| Laser | no | small, on the right, so the iron sights stay free | on top |
| Foregrip | no | yes | yes; a launcher takes its place |
| Scope (without GOAT) | any | 19 | ACOG, with a thermal sight that 3DSS's magnifier key flips aside; in their place the SpecterDR (`specter`) or the Leupold Mark 8 (`leupold`). Without it they are back, the battery as full as before |
| Canted sights (3DSS) | yes | yes | no, the folded thermal sight stands before them |
| Flashlight | an item | an item | built in, on the right; it shines only with Universal Tactical Light Framework, which GAMMA lacks |
| Grenade launcher | yes | no | yes |
| Look | black | green and black, emblem, name and a blue patch | the camouflage of the Monolith's suits, black furniture, golden emblem, name and a golden patch |

The second way to aim leans both rifles to the other side than GAMMA's, away from the folded thermal sight; the four scopes with
a second sight of their own (SpecterDR, both with an RMR, SpecterDR with a canted dot) keep theirs. Without the GOAT patch,
models, textures and scripts need no mod outside GAMMA.

The "Monolith" Kit (`wotm_ak12_kit`) makes the second from the first, for good, as the Tactical Kit makes the third from the second.
Both look for a rifle called `<rifle>_<kit>`; `wotm_ak12.script` makes `wpn_wotm_ak12` instead, and gives
back a launcher or canted sight on the old one. Without GOAT a scope has to come off first. Played with GOAT on 2026-12-30:
both kits, and the launcher that comes back.
`tools/kit_icon.py` draws its icon from the Tactical Kit's.

All three share GAMMA's upgrades for this rifle; none of them adds a launcher. The settings are in
`mod_system_wotm_ak12_m1.ltx`, the versions with a scope in `mod_system_wotm_ak12_m1_sights.ltx`. `tools/m1.py` builds the models and textures from an installed GAMMA in half a minute, and
`tools/m1_icons.py` draws the inventory pictures from them. `tools/patch.py` draws the lettering on the receiver and
the patch on the magazines. The patch is a thin layer of its own, because the magazine textures are mirrored: painted there,
its word would read backwards on one side. Hiding the foregrip is `wotm_ak12.script`: no bone can be added to
a model without redoing its animations, so the foregrip hangs on one that holds nothing else.

They carry the work of many people. Ask them before a public release: SeDzhiMol (the rifle's animations), Mich (its model, the
45-round magazine and the foregrip), the authors of 3DSS for GAMMA (sights, lasers, flashlight, flip-aside), Kmack (the thermal sight), Burn
(the model on the ground), IENCE (the camouflage) and the author of GOAT (the bones of the patch's two models). The patch is redrawn after a picture from Reddit; whose design it is, is
not known.

```lua
alife_create_item("wpn_wotm_ak12", db.actor)
alife_create_item("wpn_wotm_ak12_mono_kit", db.actor)
alife_create_item("wpn_ak12_m1", db.actor) alife_create_item("wotm_ak12_kit", db.actor)
```

### With GOAT

GAMMA Overhaul for Attachable Tacticoolness (written for its BETA 3.2) removes the versions of GAMMA's AK-12 with a scope, which
ours are made from, and puts rails on it instead. `goat-patch` adapts the two rifles:

- The Monolith's AK-12 has the rails of GOAT's AK-12 (`owc_family`) and takes what fits there. Both kits are among GOAT's
  weapon kits. The rifle's two models in the patch have GOAT's bones; `tools/m1.py` builds them when it gets GOAT's folder too.
- The "Monolith's Light" keeps its ACOG and thermal sight, like GOAT's other rifles made by a kit; the SpecterDR and the Leupold do
  not go on it. Its flashlight shines, since GOAT brings Universal Tactical Light Framework.

With GOAT but without the patch, or the other way round, the game stops when a game is started or loaded and says what to install.
Tried in game with GOAT BETA 3.2: both rifles, the Tactical Kit, and on the Monolith's AK-12 red dots, a magnified scope and the
thermal clip-on. In that version the clip-on shows only black over a red dot, on any gun: GOAT hides the clip-on's own image
planes, and a red dot has none.

### Dropped by Monolith soldiers

The reward of the two endings. From then on Monolith soldiers who spawn may carry the rifles, in that save and in every later
playthrough. A soldier fights with his rifle and drops it like any gun in GAMMA, at the condition of his rank.

| Unlocked by | What | Chance | From, as another faction | From, as Monolith |
|---|---|---|---|---|
| either ending | the Monolith's AK-12 | 10% | master | veteran |
| either ending | the "Monolith" Kit, in the pockets | 5% | master | veteran |
| "Against All Odds" | "Monolith's Light" | 5% | legend | master |
| "Against All Odds" | the Tactical Kit, in the pockets | 5% | legend | master |

Only GAMMA's ordinary soldiers (`sim_default_monolith_0` to `_4`) carry them, no snipers, traders or men of this mod's quests. The
unlock is kept in GAMMA's settings (`axr_options.ltx`, section `wotm`), so a new install loses it; a save with the ending brings
it back. `wotm_drops.script` holds the chances, to be tuned in game. Soldiers with both rifles were seen, killed and looted in
game on 2026-12-29.

## The older AK-12 and "Monolith's Light"

GAMMA still has this rifle (`wpn_ak12_custom_mono_kit`), but its scope is broken and the laser settings do nothing. The
mod gives it a repaired first-person model, `gamedata/meshes/dynamics/weapons/wotm_ak12/wotm_ak12_hud.ogf`, and 3DSS's
scope settings in `mod_system_wotm_ak12.ltx`. `tools/ak12.py` builds the model from an installed GAMMA: the old rifle from
Boomsticks and Sharpsticks (Mich), the scope lens and the green laser from 3DSS for GAMMA. Ask both authors before a
public release. The same file removes a running animation that the older AK-12, this rifle and the AM-17 played for every shot while
aiming, which swung the gun off the target.

It also turns on the second aim (alt aim) for every version of the older AK-12, for use with night vision. Its
scopes get 3DSS's small pictures on the rifle's icon, except the three with a red dot on the side, which have icons of the
whole rifle. Its ten magnified scopes had only the old black overlay; they now have 3DSS's lens and zoom, on models of their
own that `tools/ak12.py` builds too. The SUSAT is 3DSS's, since the old one has no twin there. Tried in game on 2026-12-27:
the pictures are centred, the shots land where they aim and the zoom works. The red dots are still the old ones, whose
reticle can't be changed.

Tried in game on 2026-12-27: the scope shows its picture, and the laser takes every setting. Saves from before the new rifles may still hold these two. To try it, in the Execute box:

```lua
alife_create_item("wpn_ak12_custom_mono_kit", db.actor)
```

## Install

Download the zip from https://github.com/archonik/will-of-the-monolith/releases, install it in MO2 and enable it.
The installer asks about the GOAT Patch: tick it if you use GOAT, and only then. MO2 ticks it by itself only when its setting
`use_any_file` (Settings, Plugins, Fomod Installer) is on, which it is not by default. After adding or removing GOAT, install
the mod again.

By hand: copy `gamedata` into `GAMMA/mods/The Will of the Monolith`, and with GOAT `goat-patch/gamedata` over it.

The mod replaces no file of GAMMA or GOAT, so its place in the list does not matter.

## Try it in game

Tested on 2026-12-27 on a new Monolith save: the recipes survive saving and loading, craft, and go when the quest's info
portion is removed. Handing in both plans, which replaced reading them, was played on
2026-12-30: the recipes are there right after, with the money and the goodwill.

To test them without the quest, switch them by hand: debug menu, "NPC Logic / Execute" (key 0), the Execute box, one line at a
time. It needs debug mode (`-dbg`). A change to an existing script needs no restart: loading a save reads it again. The
console command `flush` writes the log to disk while the game runs.

```lua
give_info("wotm_regenerator_active")
give_info("wotm_plans_done")
disable_info("wotm_regenerator_active")
disable_info("wotm_plans_done")
```

The ingredients and the tools:

```lua
wotm.give("itm_advancedkit") wotm.give("itm_artefactskit") wotm.give("batteries_exo", 2) wotm.give("prt_i_scrap", 25)
wotm.give("prt_i_capacitors", 10) wotm.give("prt_i_copper", 5) wotm.give("af_dummy_battery")
wotm.give("mutant_part_heart_bloodsucker", 5) wotm.give("mutant_part_heart_chimera", 2)
wotm.give("mutant_part_brain_burer", 3)
```

### Debug commands

They are in `gamedata/scripts/wotm.script`, for the same Execute box. Each shows its answer on the screen and writes it to the
log, which goes to disk at once, as a line that starts with `WOTM`.

| Command | What it does |
|---|---|
| `wotm.quest(4)` | The Vessel offers this quest next, 1 to 6, where 6 is the finale. It skips what comes before without its rewards. Only for a story-mode Monolith, between two quests, and on a save to throw away: nothing takes it back, and from 2 on it signs the pact |
| `wotm.where("wotm_captain_squad")` | Where a squad or a character is, on any level, how far away on this one, and how many of a squad are alive. The names are the `story_id`s in `squad_descr_wotm.ltx` |
| `wotm.give("medkit_army", 3)` | Items for the player; without a number, one |
| `wotm.mark("burer1")` | Marks a spot for a quest under a name of your choice. Stand on it and look where whoever waits there should look |

More switches for one test:

| Command | What it does |
|---|---|
| `give_info("wotm_captain_guide")` | After quest 5, before the end of the finale: the ending where he posed as a guide; `disable_info` for the soldier's |
| `wotm_drops.RIFLE=100` | Every Monolith soldier who can carry an AK-12 spawns with one, until the next load; also `UPGRADE` (the "Monolith" Kit), `LIGHT` and `KIT`. Only after the ending that unlocks them |
| `t = task_manager.get_task_manager().task_info`, then `t["lider_monolith_haron_task_3"].repeat_timeout = 60` | Charon offers the raid again a minute of game time after the last one. Run it once he has paid, on the same level: loading or travelling puts the five days back |

Commands that work without this mod are in the gamma-toolkit repository, `gamma/common/debug-commands.md`.

## Check

```bash
nix-shell -p luajit --command 'luajit test/check.lua && luajit test/quests.lua && luajit test/rifles.lua && luajit test/drops.lua'
```

## Release

A version tag on GitLab publishes that build on GitHub, with the tag's message as the release notes: `v0.…` as a pre-release for
testers, `v1.0.0` and later as a full release. Merges to main make only a dated release on GitLab.

```bash
git fetch
git tag -a v0.5.0 -m "First test release" origin/main
git push origin v0.5.0
```
