# Quest 4 "Broken convoy": Garbage, near the exit to Agroprom

Research of 2026-12-28, read from the files of GAMMA 0.9.5.1. In game only the truck has been tried. The README has the quest as built. The quest line's design lives in the gamma-toolkit repo, `research/will-of-the-monolith-design.md`.

## Decided

By the user on 2026-12-28:

- **How the Prophet knows**: the Monolith captured an injured soldier who carried the orders from Kyiv, about the captain and this transport. The player is sent to act on them, so the orders are no longer loot
- **Place**: the truck stands between the Vehicle Graveyard and the exit to Agroprom's military headquarters, where the ground is flat enough: 87 m from the exit. The design had it in the graveyard
- **Loot**: two locked cases, one with uniform parts (9.4 kg), one with armour parts (8.5 kg), instead of the design's Gauss rifle parts. They are for the spy: he and the captain have different bodies, and he has to look the part. Quest 4 is the gear-up for planting him
- **Guards**: 4 squads of 1 master and 3 veterans, one more than first agreed, since the user marked four spots. One stays near the truck, the others rush the player once the fight starts
- **Reinforcements**: 2 squads of 1 legend and 3 masters, once fewer than 3 guards are alive. They come from Agroprom and rush too
- **Disguise**: not everything has to be a fight. In a proper army disguise the player can steal the cases; any other works by GAMMA's rules until the player takes a case, then they are found out and fired upon. GAMMA lets Duty and ecologists pass, who are neutral to the army
- **What it changes later**: with the cases taken in disguise quest 5 gets easier; taken by force, the army is on alert and quest 5 has more guards of higher rank. Force means fewer than 60% of the 16 guards left, not all dead: the player can kill half, grab the cases and run for Cordon. The save tells: `wotm_convoy_alarm` (the player hit a soldier, was hit by one or was found out taking a case), `wotm_convoy_losses` (9 guards or fewer left)
- **Pay**: 20,000 RU and 200/200 goodwill with the Monolith and Sin. It is a breather
- **Quest 5**: the spy takes the captain's knowledge, voice and face, not his build, and puts on the uniform made for him during the fade

## The exit to Agroprom

`gar_level_changer_to_agroprom_1` at (-279, -3.4, -182), 204 m west of the graveyard. It leads to the south-east of Agroprom.

- No anomalies within 120 m in Anomaly's `all.spawn`; the nearest are gravitational ones on the way to the graveyard
- The Makeshift Outpost (`gar_smart_terrain_1_7`) is 68 m from the exit: at most one squad of loners there, a new one once a day. Loners and army are enemies, so they may fight before the player comes

## The graveyard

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
- Anomaly places a wrecked helicopter as a plain, fixed object (`[pri_a28_earth_helli_1]:physic_object` with `fixed_bones`). Trucks for a test are built the same way, with every bone fixed: ZIL-131, GAZ-66 and KamAZ. Soldiers walk around such an object unless its section says otherwise (`is_ai_obstacle`, `PhysicObject.cpp`). The user placed the ZIL in game
- The headlights' beams are part of the ZIL's and the GAZ's models, so they shine unless their bones are hidden
- If no truck works there, one of the graveyard's wrecks plays the transport

## The loot

- The cases look like the one of GAMMA's "Drug Runner" task, `drx_sl_quest_item_2`, "Locked Case": 7 kg, 2x2, `dynamics\equipments\quest\safe_container.ogf`. It carries a story id and belongs to that task, so ours are items of their own with the same model, like X-16's case

## Open

1. When the quest is done. Proposed: when the Prophet has both cases, nobody has to be killed, as in X-16; built that way
2. Whether the loners at the Makeshift Outpost get in the way of `guard4`, who stands there
