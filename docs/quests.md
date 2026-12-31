# Quests

**Spoilers:** everything the quest line does, both endings included. The design is in the author's gamma-toolkit repository, which
is not public.

## Quest 0: Seek the Vessel

Charon, in the basement of the Palace of Culture, has a line for a story-mode Monolith player until he has given the
quest. It places the Vessel one floor above him, at the fire, and gives the task. Talking to the Vessel ends it,
without a reward. He stays there until the finale. He was the Prophet at first, and the ids still say so.

The player fled the battle for the Brain Scorcher and left their brothers there, and the quest line is the punishment:
accepting quest 1, the Vessel's first, makes a pact with the Monolith, and the Zone marks them (info portion
`wotm_marked`). Whoever leaves the Monolith with the mark dies within a second, and the pact is why deserting quest 2's
raid kills. Charon takes the mark off after the finale. A player accepts every quest of this line with "For the Monolith!"; only Charon's repeatable jobs are taken in GAMMA's
own words.

`00 - Base/gamedata/scripts/wotm_quests.script` holds the steps and `modxml_wotm.script` adds Charon's line while his file loads.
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

The spots are at the top of `00 - Base/gamedata/scripts/wotm_quests.script`, the squads (`wotm_factory_` and the name above) in
`squad_descr_wotm.ltx`, their posts and the patrol in `00 - Base/gamedata/configs/scripts/wotm_factory.ltx`. A squad stays because it is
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
the author's campfire-regen (not public) twice its options (health, limbs, psi; not its permanent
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

Both achievements get an entry in the PDA's guide and in its statistics once they are earned. Before that nothing shows there, and
nothing in the game says what decides the ending. `tools/achievements.py` draws their pictures, the patch of the rifles in the
same colours: blue on the Monolith's AK-12 and for "The Will of the Monolith", gold on the "Monolith's Light" and for "Against All
Odds". In the game the rifles are the only hint at two endings until then; in quest 5 the Vessel and the PDA hint at the two ways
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

`00 - Base/gamedata/scripts/wotm_recipes.script` wraps the workshop's `ListRecipes` and adds
the lines with `workshop_autoinject.add_recipe` from GAMMA's `G.A.M.M.A. Arti Recipes Overhaul`, so the mod needs GAMMA. The
prototype and the Technical Part also use the psi-light model of GAMMA's `245- Hideout Furniture`.

`00 - Base/gamedata/textures/ui/ui_wotm.dds` holds their icons, edited from the psi-light icon of Hideout Furniture (Aoldri) and the
bloodsucker heart icon of New mutants icons parts (TDLemon). Ask both authors before a public release.
