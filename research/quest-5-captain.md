# Quest 5 "The captain": Cordon, Darkscape and Kuznetsov

Research of 2026-12-28, read from the files of GAMMA 0.9.5.1. Nothing here has been tried in game. The quest line's design lives in the gamma-toolkit repo, `research/will-of-the-monolith-design.md`. Mods are named by their folder in `GAMMA/mods`, base files are Anomaly 1.5.3's.

## Decided

By the user, 2026-12-27 and 28:

- The spy is the player's companion. He can go down but never dies
- The captain and his escort move between Cordon and Darkscape, with a normal quest marker. At least 8 escorts, at least 4 of them master or legend, the rest veteran or better; all must die
- During a fade the spy takes over the captain's knowledge, voice and face, but not his build, and puts on the uniform made for him from quest 4's cases
- The player takes him to Kuznetsov in Agroprom, disguised; the captain does the talking and stays. Then report to the Prophet
- Without any aggression in quest 4 (`wotm_convoy_alarm` not set) it is easier; with any, there are more guards of higher rank
- A blown disguise is not a failure: leave and try again

## The spy

- **Companion**: `tasks_agent_rescue.script` (463- Tasks QoL Pack) does it: friend relation, `axr_companions.companion_squads[squad.id]`, `se_save_var` of `companion` and `companion_cannot_dismiss`, `setup_companion_logic(npc, st, false, true)`. Kept over save, load, level changes and fast travel; takes no companion slot. He needs a squad, unlike the Prophet
- **Menu**: dismissing is blocked by `npcx_beh_cannot_dismiss`, swapping items is not: wrap `start_trade`, `give_all_to_companion` and `take_all_from_companion` of `axr_companions`, and Useful Idiots' direct call of `ui_companion_inv.start`
- **Never dies**: wrap `CAI_Stalker__BeforeHitCallback(npc, shit, bone_id)`, which the engine asks at every hit; lower his health ourselves with a floor of 5% and return false. The callback `npc_on_before_hit` is not enough: Close Quarter Combat's `grok_bo.script` sets health itself, 0 for the wounded. At 30% `xr_wounded` lays him down, and companions heal 10% every 10 seconds
- **Other deaths**: a psi storm spares story ids, not companions, so the NPC section needs a `story_id`; `sim_offline_combat.task_squads[squad.id] = true` keeps him out of offline fights
- **Faction**: Monolith is shot by army, Duty and ecologists; army is shot by Monolith; `trader` is neutral to all of them (`game_relations.ltx`, G.A.M.M.A. Economy). But No NPC Friendly Fire cancels hits between factions that are not hostile, so he can hurt the escort only as Monolith. Plan: `trader` on the way, `monolith` in the captain's fight, `army` after the swap. `set_character_community` is saved
- **The swap**: visual, icon and name can be changed on a living NPC, the voice not reliably (sounds are cached at spawn). So a second NPC with the captain's profile replaces him while the screen is black (`fade_in_out.ppe`, as `axr_companions` does when it releases companions), and gets what the player gave him. `set_inactivate_input_time` locks the controls and gives them back by itself
- **Looks**: captain `stalker_soldier\stalker_soldier5a_beret` (bare face, voice `human\military_1`), not `_3_beret`, which is Kuznetsov's. Spy before: `stalker_monolith\2_without_hood` (bare face) or `stalker_mo_head1` (mask). Judged by their textures, not seen
- Companions don't make a disguise more suspicious

## The captain's squad

- **Travel**: `squad.scripted_target` = name of a smart terrain, on another level too; saved. Offline a squad walks the game graph at about 1.8 m per real second. One squad stays together (formation up to 16 followers); a second one cannot follow the first by id while offline. No `custom_data` for the members: an active `beh` stops the walking
- **Stops**: Hill Encampment in Cordon (`esc_8_10`, 212, 62; campfire, nothing respawns there, 455 m from the rookie village) and Derelict Truck in Darkscape (`ds_ptr4`, -352, -499; dogs, an electric anomaly 23 m away): 946 m, about 9 minutes. Safer than the truck: Resting Area (`ds_ptr2`, 5, -554), 1503 m, about 14 minutes. Bad: `esc_9_10`, 23 m from where the player arrives, and `ds_grverfer2`, 9 m from an anomaly
- **Off screen**: `task_squads` as above, a `story_id`, and the new sections in `surge_manager_ignore_npc.ignore_npc`. Not covered: fights with loners, bandits, mercenaries and mutants while he is online before the player reaches him
- **Meeting him**: online within 405 m, offline beyond 495 m. At the edge of a level the engine moves the whole squad on, also in a fight: hold him with `scripted_target = tostring(squad.id)` once he is online and near the player or hit
- **Marker**: the squad's id works offline and across levels
- `place_squads` works only on the player's level (`level.vertex_*`); spawn from the smart terrain's own position and vertices

## Kuznetsov

- **Where**: top floor of the headquarters, `agr_smart_terrain_1_6_near_2`, (-149.1, 10.0, -200.9), level vertex 66997, game vertex 977. Talks to anyone who is no enemy, within 2.5 m
- **Disguises**: army 300, Duty 0, ecologist 0; loners, Freedom, bandits and mercenaries are enemies of the army. The two BTRs fire at an army goodwill of -1000 or less, whatever the disguise; they don't react to a blown one
- **Suspicion**, calculated from the user's settings (held item, outfit condition, distance under 9 m): empty hands and a perfect outfit are safe at any range, a 50% outfit is exposed at about 2.5 m, a drawn weapon at about 1 m
- **He can die** once the player is his enemy or in his `remark@1` scene: set `invulnerable` in `[logic@agr_military_colonel_kovalski]` through a DLTX file next to mod 197's, and `grok_bo.invincible_npcs_sections`
- **Dialogue**: insert ours as for Charon; the winning `character_desc_agroprom.xml` is Grok's and Darkasleif's Armor Exchange. Block `est_work_kuznecov`, which has no faction check: its fourth step is the attack on the CNPP. His ordinary army tasks can stay
- **The captain's place**: (-146.298, 10.0, -204.383), level vertex 69244, game vertex 977, looking at (-146.294, 10.0, -203.008), 4.5 m from Kuznetsov, from 197's Hidden Threat. As an NPC without a squad, like the Prophet, no smart terrain moves him
- **Alert**: extra squads at the gates, probably (-98.6, 0, -185.4) level vertex 110835 and (-193.9, 0, -124.7) level vertex 33527. Suspicion has no setter, but `calculate_npc_suspicion` is global and can be wrapped

## To try in game first

1. The spy as `trader`: nobody shoots him on the way; switching to Monolith in the middle of a fight
2. Going down and getting up; whether enemies keep shooting him
3. The captain's NPC stays a companion after the swap, over save and level change, and climbs to the top floor
4. The captain's squad crossing the edge of a level while the player is near
5. The faces, and when the fade is fully black
