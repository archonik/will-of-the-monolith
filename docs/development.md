# Development

**Spoilers** in the debug commands.

## Install by hand

Copy `00 - Base/gamedata` into `GAMMA/mods/The Will of the Monolith`, and with GOAT `01 - GOAT Patch/gamedata` over it.

MO2 ticks the GOAT Patch by itself only when its setting `use_any_file` (Settings, Plugins, Fomod Installer) is on, which it is
not by default.

## Try it in game

Tested on 2026-12-27 on a new Monolith save: the [Regenerator recipes](quests.md#regenerator-recipes) survive saving and loading,
craft, and go when the quest's info portion is removed. Handing in both plans, which replaced reading them, was played on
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

They are in `00 - Base/gamedata/scripts/wotm.script`, for the same Execute box. Each shows its answer on the screen and writes it to the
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

Commands that work without this mod are in the author's gamma-toolkit repository (not public), `gamma/common/debug-commands.md`.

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

Once the release is on GitHub, point the download link in the README to its zip.
