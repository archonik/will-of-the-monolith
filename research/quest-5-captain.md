# Quest 5 "The captain": Cordon, Darkscape and Kuznetsov

Research of 2026-12-28, read from the files of GAMMA 0.9.5.1. **Tried** and **Played** mark what was seen in game; the rest is from the files. The quest line's design lives in the gamma-toolkit repo, `research/will-of-the-monolith-design.md`. Mods are named by their folder in `GAMMA/mods`, base files are Anomaly 1.5.3's.

## Decided

By the user, 2026-12-27 and 28:

- **The spy** joins in Pripyat, straight from the Prophet; bringing him to Cordon and Darkscape is part of the quest. He goes down but never dies, and fights like Hip does: normally, better with a better gun. In a disguise he attacks nobody until the player does
- **Gifts**: whatever the player gives him is lost, as with other companions who leave at the end of a quest. Swapping stays possible: Useful Idiots opens it on its own
- **The captain** and his escort patrol the southern road of Darkscape between ten spots the user marked, with a normal quest marker. First they walked between Cordon and Darkscape; that worked, but see "Travel"
- **The swap** comes when the player talks to the spy after the last kill, not by itself: so they can take back what they lent him, and finish other enemies or sit out a psi storm first. Then the screen fades
- **How many**: without any aggression in quest 4 (`wotm_convoy_alarm` not set) 8 escorts, 4 masters and 4 veterans; with any, 16: 4 legends, 8 masters, 4 veterans. The captain comes on top
- **During the fade** the spy takes over the captain's knowledge, voice and face, but not his build, and puts on the uniform made for him from quest 4's cases
- **Kuznetsov**: the player takes him to Agroprom in an army, Duty or ecologist disguise; the captain does the talking and disappears after that, he works in the background. The guards of the base are not touched, whatever happened in quest 4. The risk is part of it: gear in top shape, no gun in hand, move with purpose. A blown disguise is not a failure: leave and try again
- Then report to the Prophet. **Pay**: 30,000 RU and 150/150 goodwill with the Monolith and Sin

## The spy

- **Companion**: `tasks_agent_rescue.script` (463- Tasks QoL Pack) does it: friend relation, `axr_companions.companion_squads[squad.id]`, `se_save_var` of `companion` and `companion_cannot_dismiss`, `setup_companion_logic(npc, st, false, true)`. Kept over save, load, level changes and fast travel; takes no companion slot. He needs a squad, unlike the Prophet
- **Never dies**: wrap `CAI_Stalker__BeforeHitCallback(npc, shit, bone_id)`, which the engine asks at every hit; lower his health ourselves with a floor of 5% and return false. The callback `npc_on_before_hit` is not enough: Close Quarter Combat's `grok_bo.script` sets health itself, 0 for the wounded. At 30% `xr_wounded` lays him down, and companions heal 10% every 10 seconds
- **Other deaths**: a psi storm spares story ids, not companions, so the NPC section needs a `story_id`; `sim_offline_combat.task_squads[squad.id] = true` keeps him out of offline fights
- **Faction**: he stays Monolith. "121- He is with me" (enabled) answers `on_enemy_eval`: a companion and somebody who is no enemy of the player ignore each other, so a disguise covers him too, until the player attacks. Two gaps: a disguise makes the player himself an enemy of the Monolith (answer `on_enemy_eval` for the pair, restore his goodwill), and a wounded Monolith may drop a grenade when somebody of an enemy faction is within 1.5 m (`xr_wounded.script`)
- **The swap**: visual, icon and name can be changed on a living NPC, the voice not reliably (sounds are cached at spawn). So a second NPC with the captain's profile replaces him while the screen is black (`fade_in_out.ppe`, as `axr_companions` does when it releases companions). `set_inactivate_input_time` locks the controls and gives them back by itself
- **Looks**: captain `stalker_soldier\stalker_soldier5a_beret` (bare face, voice `human\military_1`), not `_3_beret`, which is Kuznetsov's. Spy before: `stalker_monolith\2_without_hood` (bare face) or `stalker_mo_head1` (mask). Judged by their textures, not seen
- Companions don't make a disguise more suspicious
- **Tried in game** (2026-12-28, Pripyat, log and the user's eyes): four shots laid him down at 5%, a full magazine into him on the ground did not kill him, up after 12 seconds at 25%, no grenade when the player came close. Disguised as army beside four soldiers he had no enemy for 22 seconds; when the player shot at them, disguised or not, he joined at once and stayed a friend. A weapon lent to him could be taken back. He draws a pistol only to finish a wounded enemy. After saving and loading, and after walking from Pripyat to the CNPP, he was still the companion and beside the player

## The captain's squad

- **Travel**: `squad.scripted_target` = name of a smart terrain, on another level too; saved. Offline a squad walks the game graph at about 1.8 m per real second. One squad stays together (formation up to 16 followers); a second one cannot follow the first by id while offline. No `custom_data` for the members: an active `beh` stops the walking. **Played** 2026-12-28: he walked from Darkscape to Cordon and turned back. Dropped because the last stretch in Darkscape is 254 m, a level change starts it anew, and the crossing passes both arrival points (12 m in Cordon, on the spot in Darkscape). The patrol uses GAMMA's `beh` waypoints instead, as quest 1's factory guards do
- **Stops** (of the walk that was dropped): Hill Encampment in Cordon (`esc_smart_terrain_8_10`, 212, 62; campfire, nothing respawns there, 455 m from the rookie village) and Derelict Truck in Darkscape (`ds_ptr4`, -352, -499; dogs, an electric anomaly 23 m away): 946 m, about 9 minutes. Safer than the truck: Resting Area (`ds_ptr2`, 5, -554), 1503 m, about 14 minutes. Bad: `esc_9_10`, 23 m from where the player arrives, and `ds_grverfer2`, 9 m from an anomaly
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

## Played

2026-12-28, one run from the Prophet to his payment, army uniform, 8 escorts, no error from our scripts: the spy's fight in Darkscape, the swap, the captain as a companion over two level changes and in front of Kuznetsov, his exit and the pay. Army goodwill stayed at -40 throughout.

## Still to try in game

1. The patrol: do they keep to the road, and do the men keep up
2. Whether they come after a player who shoots from cover, and go back to the road afterwards
3. The talk with the spy: "Not yet.", taking things back, "Begin."
4. The escort of 16
5. Kuznetsov with a player disguised as Duty or an ecologist
