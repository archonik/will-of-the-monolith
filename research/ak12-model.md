# A better AK-12 for the mod

Research of 2026-12-28 for GAMMA 0.9.5.1. The user asked whether we can use a downloaded model, rebuild the rifle as code, or rework one we have, and wants a Monolith texture and logo on it. **Tried** marks what was run here; what was tried in game stands under "Decided and built".

## Recommendation

**Rework GAMMA's current AK-12 (`wpn_ak12_m1`) with a script**: its shape, animations and scopes stay, our script paints it for the Monolith and puts the logo on. A downloaded model is the second choice, for a shape GAMMA does not have. Drawing a whole rifle as code is not worth it; single parts are.

| Route | Result | What is left to do | Weak spot |
|---|---|---|---|
| **1. Rework `wpn_ak12_m1`** | GAMMA's most detailed AK-12, in our colours | Better paint and logo; the texture's name in each scope's model; config sections; moving the rewards over | A public release needs the authors' permission, as today |
| 2. Rework the old rifle (`wpn_ak12_custom`) | The rifle we have, repainted | Paint and logo only | Coarser, older animations, red dots without 3DSS, no GOAT rails |
| 3. A downloaded model | Any shape we like | Split it into moving parts, fit it to the hands, sights, scopes, magazine; pack the textures; world model | Most work; nobody states how much |
| 4. Our own from scratch | Fully ours | All of route 3, plus modelling, unwrapping and painting | Surface painting decides the look, and scripts alone do it poorly |

Routes 1 to 3 run as scripts in headless Blender and Python; the user needs no 3D program.

## Decided and built (2026-12-28)

Route 1, for both rifles; the README's "The Monolith's AK-12s" describes the result. The user's choices:

- **The rifle** (for `wpn_ak12_custom`): 45 rounds, laser, the scopes the old one takes, vertical grip, slightly better than GAMMA's, no launcher even after upgrades; green and black
- **"Monolith's Light"** (for `wpn_ak12_custom_mono_kit`): 60 rounds, laser on top, flashlight on the right, vertical grip that goes when a launcher is attached, a built-in scope with an optional heat sight like the AUG kit's; the camouflage of the Monolith's armour, as on the kit's picture

After the first try in game (2026-12-28):

- **Laser of the rifle**: the big one on top (PEQ-16A) hid the iron sights, so the rifle has a small one from 3DSS's KSG-23 on the right. "Monolith's Light" always has its scope and keeps the big one
- **Leaning aim**: mirrored on both rifles, because the folded thermal sight stood in the view (it and the rifle hid 61% of the middle, now 19%)
- **The left hand on the foregrip**: GAMMA's normal animations hold the handguard, behind the foregrip. No new animations were needed: those for the rifle with a launcher close the hand around the launcher's grip, so both rifles always play them (`[wotm_ak12_grip]`), and the foregrip sits in that hand, 2.5 cm further back than at first
- **Other sights for "Monolith's Light"** (user's choice): only the SpecterDR and the plain Leupold Mark 8, no close-range sights. The section of each is `wpn_wotm_ak12_mono_kit_<item>`. GAMMA and 3DSS don't expect a rifle whose own sight returns: detaching looks for an item name inside the section's name and finds `mono_kit`, and the battery of the thermal sight is dropped when another sight goes on; `wotm_ak12.script` corrects both
- **Only GAMMA's own parts**: checked against an installation with nothing but GAMMA and GOAT. The flashlight was a model of Universal Tactical Light Framework and is now the X400 of 3DSS's USP; its light still needs that framework, GAMMA has nothing for it

Looked up for it:

- **Upgrades**: the old rifle, its kit and the M1 share one tree (recoil, reliability, spread, handling, rate of fire, bullet speed, weight, 5.56x45). Nothing in it adds a launcher; `grenade_launcher_status` decides alone
- **The AUG**: the "Infiltrator" kit has the ACOG with the thermal sight (Voodoo) in front, flipped aside by 3DSS's magnifier key; the "Spectre" kit has the SpecterDR with a 3x magnifier. The M1 already has the bones `mag_on` and `mag_off` for it, so one model holds both places
- **Scopes**: 19 of the old rifle's have a model on the M1. The other seven (`eot`, `d0cter`, `aimpoint`, `aim_low`, `point_aimpro`, `deltapoint`, `rakurs`) 3DSS took off this rifle. 3DSS leaves the SUSAT out too, but its model is there; its aim is worked out from the lens, on which the other scopes agree within 0.3 mm. The big March scope touches the laser a little
- **The launcher of the old kit** (user's decision 2026-12-28: not used, "Monolith's Light" keeps the GP-25): the old rifle and its kit take an item of their own, the "Guard" 30 mm launcher (`wpn_addon_grenade_launcher_monolit`), which fires VOG-30; the M1 and so far our kit take the GP-25 with VOG-25. The Guard has its own pistol grip and a red dot on its left side. Trial: moved 2.2 mm down onto the M1's lower rail it fits, clear of the laser and the flashlight; only 21 of its 17,313 points come within 1 mm of the rifle (`ak12-model-trial/guard-launcher.jpg`)
  - The engine knows one launcher per rifle (`grenade_launcher_name`, compared by name), so it is the Guard **or** the GP-25
  - Both grenades name the same explosion (`wpn_fake_missile`); the Guard weighs 1.0 instead of 1.3 kg and shoots at 77 instead of 76 m/s. Nimble's stock lists both launchers, the Monolith's trader only the GP-25, and random loot (RNG Attach & Kits) leaves the Guard out. Besides the old AK-12 kit, the ISG Vintorez takes it
  - Why not: hard to find, and it would need new parts, a new aim and a check of the reload, while the GP-25 comes with the M1's own model and animations
- **New sections instead of changed ones**: Retrogue's AM-17 inherits `wpn_ak12_custom`

## Tried: routes 1 and 2

Trial in `research/ak12-model-trial/` (2026-12-28), Blender 5.2.3 from `nix-shell -p blender`, about 2 seconds a picture:

- `toobj.py` turns a game model into an OBJ, `uv.py` works out which point of the gun each texel shows, `paint.py` paints by place on the gun and stamps the logo, `view.py` renders it. All files go in one folder, with the textures next to them
- `old-and-m1.jpg`: the old rifle and the M1 as the player sees them. `painted.jpg`: the M1 with green receiver, barrel and an emblem
- **Logo**: the receiver and dust cover share only 3-4% of their texture between left and right, so a logo there is not mirrored. The stock and barrel share 50-100%: whatever is painted there shows on both sides
- **Still crude**: the green areas are boxes and cut through stock and handguard; the real one has to pick whole parts. The emblem is a placeholder. The game's own logo is 64x64 pixels, too small to copy

| | Old (`wpn_ak12_custom`) | M1 (`wpn_ak12_m1`) |
|---|---|---|
| Body | 10,800 triangles, 2 textures of 2048 | 16,600 triangles, texture of 4096 |
| Magazine | 1,400 triangles (45 rounds) | 5,000 triangles for two of 30 rounds and the cartridges |
| Scopes | 10 magnified ones repaired by us, red dots old | 25, made for 3DSS |
| GOAT | not adapted | adapted (rails, bare model) |
| Shape | early AK-12 style | current production AK-12 |

What route 1 needs in the mod:

- 30 model files name the body's texture (31 files, 2-3 MB each). Changing it in GAMMA would repaint everybody's AK-12, so ours need their own copies with another texture name, written by a tool like `tools/ak12.py`
- Own sections that inherit `wpn_ak12_m1` and its scopes; magazines (Mags Reloaded lists rifles by name); the rewards of quests 2 and 3 and the Tactical Kit then point to them
- Rifles already in a save keep the old sections, so those have to stay

### Magazines

The user wants to keep the 45- and 60-round magazines, or to reuse others (2026-12-28). **Tried** as pictures (`magazines.jpg`, `fit.py`): both fit the M1 after moving them about 1 cm and turning them 1 and 3 degrees; the top sits within about 3 mm of the M1's own.

- In the old rifles each magazine is a mesh of its own on the bone `magazin`, so it moves over as it is. The 45's rounds hang on the bone `muzzle` and are not needed
- The M1 carries **two** magazines for its reload (`magazin`, `magazin1`), in one mesh with its cartridges (`bullets`, `gilza`, `pulka`): replace only the two, keep the cartridges, and put ours in twice
- The number of rounds is a line in the config (`ammo_mag_size`: M1 30, old rifle 45, Monolith's Light 60). Mags Reloaded is not enabled in this install
- To check in game: the hand during the reload. The animation holds a 30-round magazine; the 45 is 56 mm longer, the 60 is 34 mm longer and 8 mm wider on each side
- Others in the installed mods, all separate meshes: another 45 (`wpn_mag_5x45_45rnd_black`, fits too), a finer 30 (`ak105_tactical\mag`, 12,850 triangles, Pedritos), the RPK-74M's (`magazine_rpk74m`), a 60 of Gunslinger's (`wpn_mag_5x45_60rnd`) and the RPK-16's 95-round drum, whose place on the gun is not worked out

### Other parts

**Tried** as a picture (`parts.jpg`, `explode.py`), 2026-12-28.

- **M1**: silencer, iron sights, grenade launcher and magazines are meshes of their own. The body is one mesh of 153 loose pieces, which a script can sort: stock, pistol grip, handguard, front sight, muzzle brake, receiver. Each can be painted, left out or replaced alone. This also solves the boxes of the first paint trial
- **Old rifle and Monolith's Light**: separate are the laser unit (`wpn_anpeq16a`), the foregrip (`wpn_foregrip_zenit_rk_1_diff`), the ACOG and its mount, the red dot with its mount, the silencer, the grenade launcher and the magazines. The laser and the foregrip sit on the M1's rails after moving them only (laser 8 mm down and 56 mm back, still a little over the handguard's end, so further back). Beam and dot have to move with the laser
- **Building a part in is not the same as taking it off in the game**. The engine shows and hides three bones on one model: `wpn_scope`, `wpn_silencer`, `wpn_launcher`. Silencer and launcher work that way here. Every scope is a mesh of its own too, but GAMMA has a complete rifle model per scope and swaps the whole rifle, which is why there are 31 files. Laser, foregrip, grip and stock are part of the model for good. A second set of models could switch them, at the price of doubling the files; GOAT attaches such parts to rails in the game and has the M1

### Looks to choose from

`looks.jpg` (`look.py`), 2026-12-28: the M1 with the ACOG, the laser, the foregrip and the 60, painted part by part. Top: green and black, Monolith greys. Bottom: black with gold, light grey with brown. `emblems.png` has the four emblems, all drawn by the script: ring with rays, disc, rays alone, halo on steps. The white mount under the ACOG only lacks its texture in the picture.

## Downloads

From Sketchfab's API and pages, 2026-12-28. A download needs a Sketchfab account.

| Model | Triangles | Textures | Licence |
|---|---|---|---|
| [The user's link, jotao234](https://sketchfab.com/3d-models/ak-12-3df42c6ddf764978afa1089619409577) | 59,535 | **none**, 2 plain materials | CC BY |
| [ICEDICE](https://sketchfab.com/3d-models/ak-12-2773c2d8528241488e8e384cd151c41e) | 37,628 | 28, up to 4096, 7 materials | CC BY |
| [rwroclav](https://sketchfab.com/3d-models/ak-12-f78ad7ae10ad4335b3ad81be3ec15bb0) | 11,845 | 6, 2048 | CC BY |
| [Revver](https://sketchfab.com/3d-models/ak-12-47b96856872b409d90281ae79b2429f0) | 136,851 | 4, 4096 | CC BY |
| [Karosio](https://sketchfab.com/3d-models/ak-12-08c9878dbe184ff2bbc2ba597b7a68a0), parts already separate | 29,821 | 4, 2048 | CC BY-NC-SA |

CC BY only asks for credit, so such a rifle could go into a public release. The licence is only as good as the uploader's right to give it: one candidate says it is put together from other people's models, so check where a model comes from first. ICEDICE's is the best start: complete, textured, and a sensible size.

## What the engine needs from a new model (route 3)

- **Export**: the [Blender X-Ray addon](https://github.com/PavelBlend/blender-xray) (2.47.0, 2026-10-19, Blender up to 5.2) reads and writes `.ogf` and `.omf`, and its own tests run it without a window. From a script pass `fmt_version='cscop'` and `files=[...]`; it reports success even when the export failed, so check the file
- **Size**: 65,536 vertices per material and 64 bones ([engine](https://github.com/themrdemonized/xray-monolith/blob/5bfd2f82bd1f90800c9d40ca5b8e260e83c5cf12/src/Layers/xrRender/FVisual.cpp#L171-L188)). The median first-person gun in this GAMMA has 54,000 triangles, so none of the candidates is too big except Revver's, which is wasteful
- **Animations** can be an existing rifle's: keep its bones' names, count, order and rest position, and replace only the meshes ([bones are matched by name](https://github.com/themrdemonized/xray-monolith/blob/5bfd2f82bd1f90800c9d40ca5b8e260e83c5cf12/src/xrEngine/SkeletonMotions.cpp#L82-L137)). Magazine, bolt, trigger, selector and muzzle have to sit on the old gun's places, or the hands miss them
- **Textures**: the installed Atmospherics shaders have a real metal and roughness mode, turned on by `material = 4.5` in a small `.ltx` next to the texture; 695 textures of Retrogue's and Pedrito's guns use it. The download's maps then only need sorting into the channels of `_bump` (normal, height) and `_bump#` (occlusion, roughness, metal). Without Atmospherics such textures look wrong. The direction of the normal map's green channel is unknown and needs a test
- **World model**: a second, simple model with a collision box on `wpn_body`
- No guide from a downloaded gun to Anomaly was found, nor any figure for the effort

## As code

- **OpenSCAD**: weakest. No 3D fillets, and no export format carries texture coordinates or smooth shading (tried with a rail segment, build 2026.07.20; [UV export was turned down](https://github.com/openscad/openscad/issues/3324))
- **[build123d](https://github.com/gumyr/build123d)** (Python): real fillets, and since 0.15.0 (2026-12-18) OBJ with texture coordinates and normals. The best choice for a mount, a rail or a muzzle device of our own
- **Onshape**: works for parts too, and the user knows it. On the free plan [every document is public and anyone may reuse it](https://www.onshape.com/en/legal/terms-of-use): never import a game or Sketchfab mesh there, not even as a reference
- **Blender by script** joins it together: bevels, unwrapping, baking and painting
- No example of a rifle of this quality made in OpenSCAD or CadQuery was found. Artists who model guns in CAD still bevel, unwrap, bake and paint them elsewhere ([example](https://80.lv/articles/making-a-steampunk-machine-gun-in-fusion-360-substance-3d-painter))

## Open

1. Which route; with route 1, does the M1 replace the old rifle in quests 2 and 3, or only the Monolith's Light?
2. Colours and logo: which parts green, and what the emblem looks like
3. A first test in game: one repainted M1 without a scope, to see the paint, wear and logo under the game's light
