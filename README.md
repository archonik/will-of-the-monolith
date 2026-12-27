# The Will of the Monolith

Monolith quest line for STALKER GAMMA 0.9.5.1 (MO2 mod, story-mode Monolith start). In development: so far only the
Regenerator recipes, without the quest that will switch them on. The design is in
[gamma-toolkit](https://git.bolicek.cz/stalker/gamma-toolkit/-/blob/main/research/will-of-the-monolith-design.md).

## Regenerator recipes

In the workshop's Devices tab, with Advanced Tools, and only while their info portion is set:

| Info portion | Recipe | Ingredients |
|---|---|---|
| `wotm_regenerator_active` | Technical Part | 10 capacitors, 5 copper wire, 25 metallic scrap, 2 military battery units |
| `wotm_regenerator_plans` | Artifact Part | Battery, Bloodsucker Heart, Chimera Heart, Burer Brain |
| `wotm_regenerator_plans` | Regenerator Prototype | both parts |

`gamedata/scripts/wotm_recipes.script` wraps the workshop's `ListRecipes` and adds the lines with
`workshop_autoinject.add_recipe` from GAMMA's `G.A.M.M.A. Arti Recipes Overhaul`, so the mod needs GAMMA.

## Install

Copy `gamedata` into `GAMMA/mods/The Will of the Monolith` (or install the release zip in MO2) and enable it. It
replaces no file of GAMMA, so its place in the list does not matter.

## Try it in game

Not run in game yet. Until the quest exists, switch the recipes from the debug menu's Execute box:

```lua
give_info("wotm_regenerator_active")
give_info("wotm_regenerator_plans")
disable_info("wotm_regenerator_active") disable_info("wotm_regenerator_plans")
```

All ingredients and the tools at once:

```lua
for s, n in pairs({itm_advancedkit=1, prt_i_capacitors=10, prt_i_copper=5, prt_i_scrap=25, batteries_exo=2, af_dummy_battery=1, mutant_part_heart_bloodsucker=1, mutant_part_heart_chimera=1, mutant_part_brain_burer=1}) do for i = 1, n do alife_create_item(s, db.actor) end end
```

## Check

```bash
nix-shell -p luajit --command 'luajit test/check.lua'
```
