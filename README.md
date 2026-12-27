# The Will of the Monolith

Monolith quest line for STALKER GAMMA 0.9.5.1 (MO2 mod, story-mode Monolith start). In development: so far the first
quest, and the Regenerator recipes without the quest that will switch them on. The design is in
[gamma-toolkit](https://git.bolicek.cz/stalker/gamma-toolkit/-/blob/main/research/will-of-the-monolith-design.md).

## Quest 0: Seek the Prophet

Charon, in the basement of the Palace of Culture, has a line for a story-mode Monolith player until he has given the
quest. It places the Prophet one floor above him, at the fire, and gives the task. Talking to the Prophet ends it,
without a reward. He stays there for the later quests.

`gamedata/scripts/wotm_quests.script` holds the steps and `modxml_wotm.script` adds Charon's line while his file loads.
The file layout follows iTheon's New Tasks. Played in game on 2026-12-27 from Charon to the end of the talk with the
Prophet, and saved; loading that save is not confirmed yet.

## Regenerator recipes

In the workshop's Devices tab, with Advanced Tools, once the plans are read and only while the quest is active (info
portion `wotm_regenerator_active`):

| Plans read | Recipe | Ingredients |
|---|---|---|
| `wotm_plans_technical` | Technical Part | 10 capacitors, 5 copper wire, 25 metallic scrap, 2 military battery units |
| `wotm_plans_artifact` | Artifact Part | Battery, Bloodsucker Heart, Chimera Heart, Burer Brain |
| `wotm_plans_artifact` | Regenerator Prototype | both parts |

The plans are items with a Read action, which uses them up, sets the info portion of the same name and opens GAMMA's
recipe parchment with their recipes.

`gamedata/scripts/wotm_recipes.script` wraps the workshop's `ListRecipes` and the parchment's `LoadRecipes`, and adds
the lines with `workshop_autoinject.add_recipe` from GAMMA's `G.A.M.M.A. Arti Recipes Overhaul`, so the mod needs GAMMA.

## AK-12 "Monolith's Light"

GAMMA still has this rifle (`wpn_ak12_custom_mono_kit`), but its scope is broken and the laser settings do nothing. The
mod gives it a repaired first-person model, `gamedata/meshes/dynamics/weapons/wotm_ak12/wotm_ak12_hud.ogf`, and 3DSS's
scope settings in `mod_system_wotm_ak12.ltx`. `tools/ak12.py` builds the model from an installed GAMMA: the old rifle from
Boomsticks and Sharpsticks (Mich), the scope lens and the green laser from 3DSS for GAMMA. Ask both authors before a
public release. Nothing hands the rifle out yet; it is meant as quest 3's reward. To try it, in the Execute box:

```lua
alife_create_item("wpn_ak12_custom_mono_kit", db.actor)
```

## Install

Copy `gamedata` into `GAMMA/mods/The Will of the Monolith` (or install the release zip in MO2) and enable it. It
replaces no file of GAMMA, so its place in the list does not matter.

## Try it in game

Tested on 2026-12-27 on a new Monolith save: reading the plans (from the menu or by double-click) opens the
parchment and adds the recipes; they survive saving and loading, craft, and go when the quest's info portion is removed.

Until the quest exists, switch them by hand: debug menu, "NPC Logic / Execute" (key 0), the Execute box, one line at a
time. It needs debug mode (`-dbg`). A change to an existing script needs no restart: loading a save reads it again. The
console command `flush` writes the log to disk while the game runs.

```lua
give_info("wotm_regenerator_active")
alife_create_item("wotm_plans_technical", db.actor)
alife_create_item("wotm_plans_artifact", db.actor)
disable_info("wotm_regenerator_active")
```

The ingredients and the tools:

```lua
function wotm_give(s, n) for i = 1, n or 1 do alife_create_item(s, db.actor) end end
wotm_give("itm_advancedkit") wotm_give("batteries_exo", 2) wotm_give("prt_i_scrap", 25)
wotm_give("prt_i_capacitors", 10) wotm_give("prt_i_copper", 5) wotm_give("af_dummy_battery")
wotm_give("mutant_part_heart_bloodsucker") wotm_give("mutant_part_heart_chimera")
wotm_give("mutant_part_brain_burer")
```

## Check

```bash
nix-shell -p luajit --command 'luajit test/check.lua && luajit test/quests.lua'
```
