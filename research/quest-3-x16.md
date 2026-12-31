# Quest 3 "Calibration": X-16 and its reward

Research of 2026-12-27, read from the files of GAMMA 0.9.5.1 (and the ROMEO 1.1 modpack where named). In game only what is marked so has been tried. The quest line's design lives in the gamma-toolkit repo, `research/will-of-the-monolith-design.md`.

## The idea

- X-16 (`l08u_brainlab`) is full of ecologists protected by mercenaries, about 1.5 times the Brain Scorcher's garrison, only while the quest is open
- The reward is the Tactical Kit, which turns the AK-12 from the CNPP raid (quest 2) into the "Monolith's Light". Which of the AK-12, the Monolith AK-12 and its kit drop in every later playthrough as a Monolith is decided by the ending of quest 7, no longer by this quest (user, 2026-12-29; "Two endings" in the design)

## How many enemies

| Place | On arrival | Later |
|---|---|---|
| Brain Scorcher bunker (`l10u_bunker`) | 26 Monolith fighters (`bun_spawn_monolith_ambush.ltx`), 3 bloodsuckers (`bun_krovosos_nest_squad`) | |
| X-16 today | 11 mutants (`labx16\x16_spawner.ltx`, from G.A.M.M.A. Miracle Machine Remake) | 11 mutants behind room triggers, 6 at the switches, and squads from the lab's four smart terrains (see "Staying put") |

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
- **Disguise**: X-16's psi field (`yantar_psi_radiotion_75.ltx`) spares the player while they look like Monolith. In a mercenary's outfit it killed the user within seconds (2026-12-28), although a Monolith starts with the machine off: unlike the fields outside in Yantar, it never asks for `yan_labx16_switcher_primary_off`. Ours adds that (`mod_yantar_psi_radiotion_75_wotm.ltx`)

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
- **Tried in game on 2026-12-27**: reloading, sprinting, the silencer and the grenade launcher work. The scope is fully broken and the laser switches on, but its settings do nothing
- **Scope**: the model has an old flat reticle instead of the lens meshes 3DSS draws its scopes with. 3DSS's `wpn_ak12_m1` carries the same ACOG vertex for vertex, 2.7% smaller, so its lens fits
- **Laser**: Laser Settings knows a dot by its texture name and this one (`wpn_dot_green`) is not on its list. The dot also sits at 6.5 m instead of 55 m and the beam is 0.4 m long instead of several metres
- **Shots while aiming**: the gun swung up at every shot, because `anm_shots_aim` of `wpn_ak12_custom_hud` names a running animation. GAMMA removes the line in two files, both hidden by files of the same name in 3DSS and the Weapon Pack
- **Repair**: `tools/ak12.py` builds a model with 3DSS's lens and laser, see `docs/rifles.md`. The scope and the laser with its settings work in game; the laser did not until the model's outer size (box and sphere in the root header) covered it

A rebuild from the local SPT install stays possible: SPT has the AK-12 and its parts as Unity bundles. It would mean extracting them, joining the parts in Blender, exporting to the X-Ray format and fitting GAMMA's hand animations, sights and laser again. Those models belong to Battlestate Games, so such a rifle is for private use and must stay out of a public release of this mod.

### The plain AK-12

`wpn_ak12_custom` was the CNPP raid's reward (user, 2026-12-27; since 2026-12-28 it is `wpn_wotm_ak12`), so its scopes have to work. In game all its magnified scopes showed the old black overlay (user, 2026-12-27): none of the models had a 3DSS lens. `tools/ak12.py` now puts one into each of the ten:

- ACOG, CQBSS, PN23, March F and Gauss sight: 3DSS has the same scope, all but the PN23 at another size
- SpecterDR: the same, with parts reworked, so it is fitted by the points that agree
- CQBSS with red dot: the old model turns the scope in its mount, so the lens is placed by the old glass
- SUSAT: no twin, so it is 3DSS's whole scope

The aim positions are calculated. The red dots of this rifle (16 models) give the gun's place while aiming to within 0.6 mm; the old scope positions tilted it by up to 2.6 degrees, which the overlay hid. The eye's distance follows 3DSS's AK-12 M1, measured from the Monolith's Light's ACOG (58 mm); the Gauss sight is closer (46 mm), because its lens is smaller than the M1's. Tried in game on 2026-12-27: centred, on target, zoom works.

The 16 red dots draw their reticle with an old shader (`lfo_light_dot_weapons`), so it can't be swapped (seen on the EOTech XPS3, always green). 3DSS has the same sight with a swappable one for 11: EOTech 552 and XPS3, C-More, OKP-2, AC10632, Docter, Mepro, Aimpoint T1 (high and low), CompM4s, Kemper. No match by name and shape yet for Aimpoint PRO, EKP-8-18, DeltaPoint, RMR and Rakurs.

### A thermal sight for the Monolith's Light

Read from the files on 2026-12-27, not tried. The AUG has two kits: Spectre flips a 3x magnifier, Infiltrator a Voodoo thermal in front of an ACOG, which is the setup wanted here (`wpn_aug_freedom_infiltrator_tactical_kit`: `s3ds_image_type = 2`, and `0` in its `_off` section). Both flip through `magnifier_switch`, paired in `magnifier_switch_mappings`.

- **Clip-on that flips aside**: the Voodoo thermal of `atacr_voodoo` / `atacr_voodoo_off`. 82 mm long, and the rail has 115 mm free between the ACOG and the laser unit; clamped to the rail (its top is at y 79 mm), its lens is about 26 mm above it and the ACOG's 32 mm, so it needs a 6 mm riser. `[Kmack] SIG LVAW` has it in the one-bone format `tools/ak12.py` reads, in front of the scope and flipped to the right. Needs a second model of the rifle and Kmack's permission, no new base model
- **Settings only**: `s3ds_image_type = 2` with `s3ds_thermal_palettes = off, white_hot, black_hot` on the rifle makes the ACOG itself switch between a normal and a thermal picture. The switch key then steps the palettes instead of the reticle's colours

Editing by hand works too: blender-xray (PavelBlend, 2.47.0) lists import and export for `.ogf` and `.omf`. The bones and their names have to stay as they are, because GAMMA's hand animations use them.

### With GOAT
First check all of this rifle's models and animations again (user, 2026-12-27): GOAT may make the red dots' repair above needless.


GAMMA Overhaul for Attachable Tacticoolness (beta 3.2, read from its files, not tried) puts attachments on rails instead of building them into the model. It fits the kit well:

- It has kits of its own kind: `owc_weapon_kits = mono_kit` on the rifle turns it into `<rifle>_mono_kit` when the kit has `weapon_kit = true` (3DSS sets that already) and the new section is its own parent (it is)
- The kit's rifle then only names its attachments, as GOAT does for the FAL kits: `default_sight = acog`, `default_laser = <laser>`, each with its rail and step
- GOAT has adapted `wpn_ak12_m1` (rails, bare model), not `wpn_ak12_custom`. Either the Monolith rifle becomes a repainted `wpn_ak12_m1` and takes over its rails and aim, or `wpn_ak12_custom` gets rails of its own
- The kit's sections would be a second set of files for GOAT only, since the rail keys mean nothing without it

## An unlock that outlives the playthrough

- GAMMA does this for factions: `game_achievements.script` writes `axr_main.config:w_value("unlocked_factions", "isg", true)` and saves; `ui_mm_faction_select.script` reads it at the next new game. The value sits in `axr_options.ltx`, so it holds per install and is lost with that file. The same call with our own section would carry the unlock
- DLTX cannot depend on it, since configs load the same way every time. The drop has to come from our script, which checks the value
- The loadout script (`xrs_rnd_npc_loadout.script`, mod 437) keeps its table local. A DLTX file for `npc_loadouts.ltx` can add to it, but only for everyone, unlocked or not. `create_item_on_npc` is global, so our script could wrap it; not tried

## Decided

- For now the rifles and the kit come only as quest rewards, with no drops. The unlock follows once the model and every scope that fits it are fixed (user, 2026-12-28)
- All of X-16's mutants go while the quest is open, and the unlock is for Monolith players only (2026-12-27)
- Who stands where, the pay, the morphine and what happens to survivors: see the design (2026-12-28). A player without the raid's rifle gets another plain one with the kit
- The ecologists are `sim_default_ecolog_01`, the only ones who all wear the scientists' suits. Mercenaries and ecologists are neutral to each other (`game_relations.ltx`)
- A disguise is stripped in X-16 while the quest is open, and in the CNPP raids from the announcement to the end (user, 2026-12-28)
- The smart terrains are held back through the callback `on_try_respawn`, so their files stay GAMMA's

## Open

1. With GOAT: a repainted `wpn_ak12_m1`, or rails for the old rifle? The rewards now rest on the old one
2. When the unlock is built: who carries the three items, and how often? Recommended: the rifles on high-ranking Monolith fighters, the kit in their loot, all rare
