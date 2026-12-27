# Quest 3 "Calibration": X-16 and its reward

Research of 2026-12-27, read from the files of GAMMA 0.9.5.1 (and the ROMEO 1.1 modpack where named). Nothing here has been tried in game. The quest line's design lives in the gamma-toolkit repo, `research/will-of-the-monolith-design.md`.

## The idea

- X-16 (`l08u_brainlab`) is full of ecologists protected by mercenaries, about 1.5 times the Brain Scorcher's garrison, only while the quest is open
- The reward is the Monolith's own AK-12. Finishing the quest also lets the AK-12, the Monolith AK-12 and its kit drop in every later playthrough

## How many enemies

| Place | On arrival | Later |
|---|---|---|
| Brain Scorcher bunker (`l10u_bunker`) | 26 Monolith fighters (`bun_spawn_monolith_ambush.ltx`), 3 bloodsuckers (`bun_krovosos_nest_squad`) | |
| X-16 today | 10 mutants (`labx16\x16_spawner.ltx`) | 11 mutants behind room triggers, 6 at the switches, and squads from the lab's four smart terrains (see "Staying put") |

- 1.5 times the 26 fighters is 39
- The 6 mutants at the switches never come for a Monolith player: their switches count as off from the start
- Neither map has enemies placed directly in it; all of them come from scripts and configs

Proposal: about 14 ecologists and 26 mercenaries spread over the lab's floors, all there on arrival. Floor by floor only if that is too heavy for the game.

## Changing the spawns

- **Mutants on arrival**: a DLTX file `mod_x16_spawner_*.ltx` with another `active` condition. The same spawner places `main_story_3_lab_x16_documents`, which has to stay
- **Mutants behind triggers**: each trigger fires once and remembers it in an info. Setting these when the quest opens keeps them quiet: `yan_test_info`, `x16_zasada_2` to `x16_zasada_4`, `yan_controller_respawn_01`, `brain_snork_respawn_01`
- **An earlier visit**: mutants that already appeared are in the save, so the DLTX file does not remove them
- **Spots**: the lab's own patrol paths give 44 spots at least 5 m apart. If the squads bunch up, they need hand-placed spots
- **Staying put**: X-16's smart terrains (`x162_st_burer`, `x162_st_gigant`, `x162_st_poltergeist`, `x162_st_snork`) wake up once `yan_kill_brain_done` is set. A Monolith player starts without it but gets it on entering the Yantar tunnel (`yantar_tunnel_start.ltx`). From then on they spawn 2, 1, 2 and 3 squads, mostly mutants, so the quest has to hold them back too. Check in game that our own squads stay where they are put
- **Disguise**: X-16's psi field (`yantar_psi_radiotion_75.ltx`) spares the player while they look like Monolith. In another faction's outfit it can kill without a psi helmet

## Precedents

- Mortal Sin's `lttz_ms_protect_miracle_machine` creates three squads of 6 Sin when the task starts: two in X-16 (`x162_st_snork`, `x162_st_burer`) and one at Yantar. It adds them and removes nothing
- Its other choice, `lttz_ms_protect_brain_scorcher`, puts 12 Sin at the antennas on Radar and none in the bunker
- ROMEO's REDone already puts 11 ecologists in X-16 for a Monolith player, 6 more later, through `mod_x16_spawner_redone.ltx`. That file changes the same `active` line and `sr_idle@nil` as ours would, and only one can win, so ROMEO needs its own look. Its Monolith branch does not place the X-16 documents

## The Monolith AK-12

It is already in GAMMA and only kept out of the player's reach.

| What | Section | Where |
|---|---|---|
| AK-12 | `wpn_ak12_custom` | Boomsticks and Sharpsticks (mod 76), config from mod 78 |
| AK-12 "Monolith's Light" | `wpn_ak12_custom_mono_kit` | same; 60 rounds, ACOG, laser, takes a silencer and a grenade launcher |
| Tactical Kit, turns the first into the second | `mono_kit` | same; config in the G.A.M.M.A. Weapon Pack |
| The AK-12 GAMMA uses today | `wpn_ak12_m1` | AK12 Reanimation (mod 354), config from 3DSS for GAMMA (mod 410) |

- Models, textures, texts, repair parts and prices are there for all of them, in ROMEO too. The optional magazine mods have configs for the two old rifles, but those mods are switched off in both installs
- Out of reach because: no NPC loadout, stash or starting loadout names `wpn_ak12_custom`, `mono_kit` is on the loadouts' `scope_blacklist`, Nimble's line for the kit is commented out, and 3DSS for GAMMA hides both rifles from the debug menu's item list. The one way found around it is the Wish Granter's wish for riches, which creates nearly every item with a price and would include some scoped versions of the AK-12
- Another rifle, `wpn_am17`, inherits from `wpn_ak12_custom`: a change to that section changes the AM-17 too
- 3DSS has new models for `wpn_ak12_m1` and none for `wpn_ak12_custom`, so the old rifle's scope will look older than the rest
- **Laser**: the model has an AN/PEQ-16 and a green beam, and the config has `laser_status = true`, the one thing GAMMA's laser script (Laser Settings, mod 465) checks. The script did recognise the rifle on 2026-12-21: `laser_settings_user.ltx` in the overwrite folder holds settings for it, with brightness and size at the maximum. The laser starts switched off, is switched by holding the torch key for half a second, and is hidden while aiming through the main sight (`no_laser_primary_aim`). Whether that is what looked broken is open

Try it in game first: debug menu, "NPC Logic / Execute", the Execute box:

```lua
alife_create_item("wpn_ak12_custom_mono_kit", db.actor)
```

A rebuild from the local SPT install is possible, not needed: SPT has the AK-12 and its parts as Unity bundles. It would mean extracting them, joining the parts in Blender, exporting to the X-Ray format and fitting GAMMA's hand animations, sights and laser again. Those models belong to Battlestate Games, so such a rifle is for private use and must stay out of a public release of this mod. GAMMA's own rifle has no such limit: we only name it.

## An unlock that outlives the playthrough

- GAMMA does this for factions: `game_achievements.script` writes `axr_main.config:w_value("unlocked_factions", "isg", true)` and saves; `ui_mm_faction_select.script` reads it at the next new game. The value sits in `axr_options.ltx`, so it holds per install and is lost with that file. The same call with our own section would carry the unlock
- DLTX cannot depend on it, since configs load the same way every time. The drop has to come from our script, which checks the value
- The loadout script (`xrs_rnd_npc_loadout.script`, mod 437) keeps its table local. A DLTX file for `npc_loadouts.ltx` can add to it, but only for everyone, unlocked or not. `create_item_on_npc` is global, so our script could wrap it; not tried

## Open

1. Do all of X-16's mutants go, or do a few stay on the lowest floor? Recommended: all go, because they would fight the guards before the player arrives, as the snorks did in quest 1
2. Is GAMMA's own Monolith AK-12 good enough once seen in game, or is a rebuild wanted?
3. Who carries the three items after the unlock, and how often? Recommended: the rifles on high-ranking Monolith fighters, the kit in their loot, all rare
4. Does the unlock count for every faction in later playthroughs, or only for the Monolith?
5. What happens to guards still alive when the quest ends? Recommended: they are removed once the player has left X-16, and the smart terrains refill the lab with mutants
