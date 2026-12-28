# Quest 4 "Broken convoy": the Vehicle Graveyard in Garbage

Research of 2026-12-28, read from the files of GAMMA 0.9.5.1. Nothing here has been tried in game. The quest line's design lives in the gamma-toolkit repo, `research/will-of-the-monolith-design.md`.

## The place

`gar_smart_terrain_3_7`, centre at (-77, -2.6, -212) on `l02_garbage`. Positions come from Anomaly's own `all.spawn`; GAMMA's enabled mods replace that file (197), which has not been compared.

| What | Where |
|---|---|
| Exits to Cordon | 122 m and 172 m away, south-west and south-east |
| Exit to Agroprom | 204 m away, west; a second one 305 m, north-west |
| Heat anomalies | 31, between 8 and 43 m from the centre: the Hot Hind Anomaly to the west, the Molten Lada Anomaly to the east |
| Radiation | 6 fields, 5 weak and 1 average, the nearest 8 m from the centre |
| Campfire | 3 m from the centre |
| Stash | `gar_smart_terrain_3_7_box`, 34 m east |

Guards have to stand clear of the anomalies, so their spots are marked by hand in game, as in X-16. GAMMA also moves anomalies around on this map (Dynamic Anomalies Overhaul).

## Who is there already

- GAMMA keeps at most 2 squads there, novice loners and ecologists, and adds new ones once a day (`G.A.M.M.A. NPC Spawns/…/gar_smart_terrain_3_7.ltx`)
- No quest found that uses the place, neither in the enabled mods nor in Anomaly
- X-16's way of holding GAMMA's spawns back while a quest is open (`on_try_respawn`) fits here too

## Rules for the south

- "No Exos in the South" deletes exoskeletons, and Monolith, Sin and UNISG fighters, on Garbage. Both of its scripts stop when the player belongs to one of those three, and also spare squads with a story id, which ours have
- The army stays the enemy to use: quest 2's soldiers (`wotm_raid_veteran`, `wotm_raid_master`, `wotm_raid_legend`) exist with ranks and guns. Their logic runs to the player; guards need a logic of their own, which X-16 has (`keeps_post`)
- Army kills inside our quests cost no army goodwill (design)

## The transport

- Vehicles don't drive by themselves, so it is broken down (lore note)
- The base game has folders with models of the ZIL-130, ZIL-131, GAZ-66, KamAZ, UAZ and BTR (`meshes\dynamics\vehicles`)
- Anomaly places a wrecked helicopter as a plain, fixed object (`[pri_a28_earth_helli_1]:physic_object` with `fixed_bones`). A truck could work the same way. To be tried: whether it stands still, stops bullets, and whether soldiers walk around it
- Without a truck of our own, one of the graveyard's wrecks can play the transport

## The loot

- **Gauss rifle parts**: GAMMA has no such item. The rifle's parts list (`parts.ltx`) names a barrel, trigger, bolt and gas tube that other rifles use too
- Anomaly has unused-looking Gauss documents, `zat_a23_gauss_rifle_docs`, from Call of Pripyat, with dialogs for Zaton and Jupiter. They carry a story id, so a second copy could clash
- **Decided** (user, 2026-12-28): the parts come in one locked, heavy case, like the package of GAMMA's "Drug Runner" task (`simulation_task_45`)
- Models for it: the quest packages' toolbox (`quest_package_1`, 5.42 kg, `dynamics\equipments\quest\box_toolkit_3.ogf`) and Anomaly's Locked Case (`drx_sl_quest_item_2`, 7 kg, `dynamics\equipments\quest\safe_container.ogf`). Both carry a story id, so ours is an item of its own with one of the models, like X-16's case

## Open

1. What the parts are for, and who gets them
2. A truck of our own, or one of the wrecks
3. Where guards, reinforcements and loot go: marks from the user
4. How hard, and what it pays
