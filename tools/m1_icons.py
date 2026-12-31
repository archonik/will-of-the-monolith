"""The inventory pictures of the Monolith's two AK-12s, drawn from the models that tools/m1.py builds.

nix-shell -p blender imagemagick --run 'blender -b --factory-startup -P tools/m1_icons.py -- <GAMMA/mods> "00 - Base/gamedata"'

wotm_ak12_icons.dds, 512 x 1024: two inventory icons of 250 x 100 below each other, to the right of the first the Monolith's Light
without its sights and, from 250 down, all six for the upgrade window, 300 x 100. The scopes' own small pictures lie over the
first and the third one, so their scope mount is where GAMMA's AK-12 icon has it. Three scopes
have no such picture: GAMMA draws the whole rifle with them, and so do the last three.
"""
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import bpy

mods, out = map(Path, sys.argv[-2:])
FOLDER = out / "meshes/dynamics/weapons/wotm_ak12_m1"
FINE = 4  # drawn larger, then shrunk
HIDDEN = {"none", "wpn_scope_pso_1m2-1_lens_diff", "acog_lum_centered", "laserbeam_green", "laserdot_green", "wpn_silencer_hexagon", "wpn_eft_ak74_gl_gp34_diff",
          "crosshair_red_dot_simple", "wpn_addon_lens_green"}
ENABLED = [line[1:] for line in (mods.parent / "profiles/G.A.M.M.A/modlist.txt").read_text("utf-8").splitlines() if line[0] == "+"]  # the winner first
LEUPOLD = {"wpn_addon_scope_cqbss", "sp34-fde_d"}


def chunks(data):
    at = 0
    while at < len(data):
        kind, size = struct.unpack_from("<II", data, at)
        yield kind, data[at + 8:at + 8 + size]
        at += 8 + size


def texture_file(name):  # ours first, then the one that wins in MO2
    ours = out / "textures" / (name + ".dds")
    if ours.exists():
        return ours
    found = {f.relative_to(mods).parts[0]: f for f in mods.glob(f"*/gamedata/textures/{name}.dds", case_sensitive=False)}
    return next(found[mod] for mod in ENABLED if mod in found)


def draw(model, target, folder, hidden=()):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    data = dict(chunks((FOLDER / model).read_bytes()))
    for i, mesh in chunks(data[9]):
        mesh = dict(chunks(mesh))
        name = mesh[2].split(b"\0")[0].decode().replace("\\", "/")
        if name.split("/")[-1] in HIDDEN or name.split("/")[-1] in hidden or "scope_reticles" in name:
            continue
        count, = struct.unpack_from("<I", mesh[3], 4)
        points = [struct.unpack_from("<14fI", mesh[3], 8 + 60 * k) for k in range(count)]
        numbers, = struct.unpack_from("<I", mesh[4])
        index = struct.unpack_from(f"<{numbers}H", mesh[4], 4)
        faces = [index[k:k + 3] for k in range(0, numbers, 3)]
        faces = [f for f in faces if points[f[0]][14] not in ASIDE]
        # the gun lies along x, its muzzle to the right as on every icon
        shape = bpy.data.meshes.new(str(i))
        shape.from_pydata([(p[2], -p[0], p[1]) for p in points], [], [f[::-1] for f in faces])
        layer = shape.uv_layers.new()
        for loop in shape.loops:
            u, v = points[loop.vertex_index][12:14]
            layer.data[loop.index].uv = u, 1 - v
        shape.normals_split_custom_set_from_vertices([(p[5], -p[3], p[4]) for p in points])
        png = Path(folder, f"{name.split('/')[-1]}.png")
        if not png.exists():
            subprocess.run(["magick", f"{texture_file(name)}[0]", "-alpha", "off", "-resize", "1024x1024", png], check=True)
        material = bpy.data.materials.new(name)
        material.use_nodes = True
        shader = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        shader.inputs["Roughness"].default_value = .6
        image = material.node_tree.nodes.new("ShaderNodeTexImage")
        image.image = bpy.data.images.load(str(png))
        material.node_tree.links.new(image.outputs["Color"], shader.inputs["Base Color"])
        shape.materials.append(material)
        scene.collection.objects.link(bpy.data.objects.new(str(i), shape))
    camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    camera.data.type, camera.data.ortho_scale = "ORTHO", 250 / 268.6  # 268.6 pixels per metre, 0.87 of GAMMA's
    camera.location = .0506 + (125 - 90) / 268.6, -3, .0708 - (50 - 27) / 268.6  # the scope mount at 90, 27
    camera.rotation_euler = 1.5707963, 0, 0
    scene.collection.objects.link(camera)
    scene.camera = camera
    for turn, energy in (((.6, 0, .4), 5), ((1.3, 0, -.6), 3)):
        lamp = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
        lamp.data.energy, lamp.rotation_euler = energy, turn
        scene.collection.objects.link(lamp)
    scene.world = bpy.data.worlds.new("world")
    scene.world.color = .5, .5, .5
    render = scene.render
    render.engine, scene.cycles.samples, render.film_transparent = "CYCLES", 16, True
    render.resolution_x, render.resolution_y, render.filepath = 250 * FINE, 100 * FINE, str(target)
    scene.view_settings.view_transform = "Standard"
    bpy.ops.render.render(write_still=True)


ASIDE = {20}  # the bone mag_off: the thermal sight's second place
with tempfile.TemporaryDirectory() as tmp:
    small, large = [], []
    for i, (model, place, *hidden) in enumerate((
        ("", "+0+0"), ("light_", "+0+100"), ("light_leupold_", "+250+0", LEUPOLD),
        ("trijicon_rmr_", "+250+100"), ("mark8_rmr_", "+0+850"), ("spec_alt_", "+250+850"))):
        target = Path(tmp, f"icon{i}.png")
        draw(f"wotm_ak12_m1_{model}hud.ogf", target, tmp, *hidden)
        small += ["(", target, "-resize", "250x100", "-unsharp", "0x.6", ")", "-geometry", place, "-composite"]
        large += ["(", target, "-resize", "300x100", "-unsharp", "0x.6", ")", "-geometry", f"+25+{250 + 100 * i}", "-composite"]
    icons = out / "textures/ui/wotm_ak12_icons.dds"
    icons.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["magick", "-size", "512x1024", "xc:none", *small, *large, "-define", "dds:compression=dxt5", "-define", "dds:mipmaps=0", icons], check=True)
