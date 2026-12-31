# Rifles

**Spoilers:** what each ending unlocks.

## The Monolith's AK-12s

Two rifles of their own, made from GAMMA's current AK-12 (`wpn_ak12_m1`) with its animations and sounds. Tried in game on 2026-12-28.

| | GAMMA's AK-12 | The Monolith's AK-12 | "Monolith's Light" |
|---|---|---|---|
| Section | `wpn_ak12_m1` | `wpn_wotm_ak12` | `wpn_wotm_ak12_mono_kit` |
| From | | the CNPP raid (quest 2), or the "Monolith" Kit attached to GAMMA's | the Tactical Kit of X-16 (quest 3), attached to it |
| Magazine | 30 | 45 | 60 |
| Shots per minute | 650 | 675 | 700 |
| Spread | 0.35 | 0.33 | 0.30 |
| Recoil | | 7% less | 13% less |
| Damage | 0.50 | 0.50 | 0.51 |
| Laser | no | small, on the right, so the iron sights stay free | on top |
| Foregrip | no | yes | yes; a launcher takes its place |
| Scope (without GOAT) | any | 19 | ACOG, with a thermal sight that 3DSS's magnifier key flips aside; in their place the SpecterDR (`specter`) or the Leupold Mark 8 (`leupold`). Without it they are back, the battery as full as before |
| Canted sights (3DSS) | yes | yes | no, the folded thermal sight stands before them |
| Flashlight | an item | an item | built in, on the right; it shines only with Universal Tactical Light Framework, which GAMMA lacks |
| Grenade launcher | yes | no | yes |
| Look | black | green and black, emblem, name and a blue patch | the camouflage of the Monolith's suits, black furniture, golden emblem, name and a golden patch |

The second way to aim leans both rifles to the other side than GAMMA's, away from the folded thermal sight; the four scopes with
a second sight of their own (SpecterDR, both with an RMR, SpecterDR with a canted dot) keep theirs. Without the GOAT patch,
models, textures and scripts need no mod outside GAMMA.

The "Monolith" Kit (`wotm_ak12_kit`) makes the second from the first, for good, as the Tactical Kit makes the third from the second.
Both look for a rifle called `<rifle>_<kit>`; `wotm_ak12.script` makes `wpn_wotm_ak12` instead, and gives
back a launcher or canted sight on the old one. Without GOAT a scope has to come off first. Played with GOAT on 2026-12-30:
both kits, and the launcher that comes back.
`tools/kit_icon.py` draws its icon from the Tactical Kit's.

All three share GAMMA's upgrades for this rifle; none of them adds a launcher. The settings are in
`mod_system_wotm_ak12_m1.ltx`, the versions with a scope in `mod_system_wotm_ak12_m1_sights.ltx`. `tools/m1.py` builds the models and textures from an installed GAMMA in half a minute, and
`tools/m1_icons.py` draws the inventory pictures from them. `tools/patch.py` draws the lettering on the receiver and
the patch on the magazines. The patch is a thin layer of its own, because the magazine textures are mirrored: painted there,
its word would read backwards on one side. Hiding the foregrip is `wotm_ak12.script`: no bone can be added to
a model without redoing its animations, so the foregrip hangs on one that holds nothing else.

They carry the work of many people. Ask them before a public release: SeDzhiMol (the rifle's animations), Mich (its model, the
45-round magazine and the foregrip), the authors of 3DSS for GAMMA (sights, lasers, flashlight, flip-aside), Kmack (the thermal sight), Burn
(the model on the ground), IENCE (the camouflage) and the author of GOAT (the bones of the patch's two models). The patch is redrawn after a picture from Reddit; whose design it is, is
not known.

```lua
alife_create_item("wpn_wotm_ak12", db.actor)
alife_create_item("wpn_wotm_ak12_mono_kit", db.actor)
alife_create_item("wpn_ak12_m1", db.actor) alife_create_item("wotm_ak12_kit", db.actor)
```

### With GOAT

GAMMA Overhaul for Attachable Tacticoolness (written for its BETA 3.2) removes the versions of GAMMA's AK-12 with a scope, which
ours are made from, and puts rails on it instead. `01 - GOAT Patch` adapts the two rifles:

- The Monolith's AK-12 has the rails of GOAT's AK-12 (`owc_family`) and takes what fits there. Both kits are among GOAT's
  weapon kits. The rifle's two models in the patch have GOAT's bones; `tools/m1.py` builds them when it gets GOAT's folder too.
- The "Monolith's Light" keeps its ACOG and thermal sight, like GOAT's other rifles made by a kit; the SpecterDR and the Leupold do
  not go on it. Its flashlight shines, since GOAT brings Universal Tactical Light Framework.

With GOAT but without the patch, or the other way round, the game stops when a game is started or loaded and says what to install.
Tried in game with GOAT BETA 3.2: both rifles, the Tactical Kit, and on the Monolith's AK-12 red dots, a magnified scope and the
thermal clip-on. In that version the clip-on shows only black over a red dot, on any gun: GOAT hides the clip-on's own image
planes, and a red dot has none.

### Dropped by Monolith soldiers

The reward of the two endings. From then on Monolith soldiers who spawn may carry the rifles, in that save and in every later
playthrough. A soldier fights with his rifle and drops it like any gun in GAMMA, at the condition of his rank.

| Unlocked by | What | Chance | From, as another faction | From, as Monolith |
|---|---|---|---|---|
| either ending | the Monolith's AK-12 | 10% | master | veteran |
| either ending | the "Monolith" Kit, in the pockets | 5% | master | veteran |
| "Against All Odds" | "Monolith's Light" | 5% | legend | master |
| "Against All Odds" | the Tactical Kit, in the pockets | 5% | legend | master |

Only GAMMA's ordinary soldiers (`sim_default_monolith_0` to `_4`) carry them, no snipers, traders or men of this mod's quests. The
unlock is kept in GAMMA's settings (`axr_options.ltx`, section `wotm`), so a new install loses it; a save with the ending brings
it back. `wotm_drops.script` holds the chances, to be tuned in game. Soldiers with both rifles were seen, killed and looted in
game on 2026-12-29.

## The older AK-12 and "Monolith's Light"

GAMMA still has this rifle (`wpn_ak12_custom_mono_kit`), but its scope is broken and the laser settings do nothing. The
mod gives it a repaired first-person model, `00 - Base/gamedata/meshes/dynamics/weapons/wotm_ak12/wotm_ak12_hud.ogf`, and 3DSS's
scope settings in `mod_system_wotm_ak12.ltx`. `tools/ak12.py` builds the model from an installed GAMMA: the old rifle from
Boomsticks and Sharpsticks (Mich), the scope lens and the green laser from 3DSS for GAMMA. Ask both authors before a
public release. The same file removes a running animation that the older AK-12, this rifle and the AM-17 played for every shot while
aiming, which swung the gun off the target.

It also turns on the second aim (alt aim) for every version of the older AK-12, for use with night vision. Its
scopes get 3DSS's small pictures on the rifle's icon, except the three with a red dot on the side, which have icons of the
whole rifle. Its ten magnified scopes had only the old black overlay; they now have 3DSS's lens and zoom, on models of their
own that `tools/ak12.py` builds too. The SUSAT is 3DSS's, since the old one has no twin there. Tried in game on 2026-12-27:
the pictures are centred, the shots land where they aim and the zoom works. The red dots are still the old ones, whose
reticle can't be changed.

Tried in game on 2026-12-27: the scope shows its picture, and the laser takes every setting. Saves from before the new rifles may
still hold these two. To try it, in the Execute box ([development](development.md#try-it-in-game)):

```lua
alife_create_item("wpn_ak12_custom_mono_kit", db.actor)
```
