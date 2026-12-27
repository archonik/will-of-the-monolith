"""Repairs the AK-12's scopes and the Monolith's Light's laser, from the models of an installed GAMMA.

The old rifle keeps everything but its fake scope lenses and its laser. Each magnified scope gets the lens that 3DSS built for
the same scope on another gun. Only the SUSAT is 3DSS's own model, since the old one has no twin. The laser comes from 3DSS's
KSG-23: Laser Settings only drives dots and beams built like it.

nix-shell -p 'python3.withPackages(p: [p.numpy p.scipy])' --run 'python3 -I tools/ak12.py <GAMMA/mods> <out folder>'
"""
import struct
import sys
from pathlib import Path

import numpy as np
from scipy.spatial import cKDTree

mods, out = Path(sys.argv[1]), Path(sys.argv[2])
MESHES = "gamedata/meshes"
DSS = mods / "410- 3DSS for GAMMA - Redotix99 & Andtheherois & party50" / MESHES
RIFLE = mods / "76- Boomsticks and Sharpsticks - Mich" / MESHES / "dynamics/weapons/wpn_ak12_custom"
M1 = "wpn_ak12_m1_"
CHILDREN, BONES = 9, 13  # OGF chunks
HEADER, TEXTURE, VERTICES = 1, 2, 3  # chunks of a child mesh
ONE_BONE, TWO_BONES = 1, 2
OLD_LENS = "wpn\\wpn_scope_pso_1m2-1_lens_diff"
ACOG, SPECTER, CQBSS = "wpn_addon_scope_trijicon_acog_4x32", "wpn_addon_scope_specterdr", "wpn_addon_scope_cqbss"
SCOPES = {  # our model: 3DSS's model, the scope's texture in ours and in theirs
    "acog": (M1 + "acog", ACOG, ACOG),
    "trijicon_rmr": (M1 + "acog", ACOG, ACOG),
    "specter": (M1 + "specter", SPECTER, SPECTER),
    "spec_alt": (M1 + "specter", SPECTER, SPECTER),
    "leupold": (M1 + "leupold", CQBSS, CQBSS),
    "marchf": (M1 + "marchf", "wpn_scope_march_diff", "wpn_scope_march_diff"),
    "pn23": ("wpn_akm_alfa_pn23", "wpn_scope_pn23", "wpn_scope_pn23"),
    "gauss": ("wpn_gauss", "wpn_gauss_comp", "wpn_gauss_comp_orig"),
}


def chunks(data):
    found, at = [], 0
    while at < len(data):
        kind, size = struct.unpack_from("<II", data, at)
        found.append((kind, data[at + 8:at + 8 + size]))
        at += 8 + size
    return found


def pack(parts):
    return b"".join(struct.pack("<II", kind, len(data)) + data for kind, data in parts)


def texture(mesh):
    return dict(mesh)[TEXTURE].split(b"\0")[0].decode()


def shader(mesh):
    return dict(mesh)[TEXTURE].split(b"\0")[1].decode()


def bones(model):
    data, names = dict(model)[BONES], []
    at = 4
    for _ in range(struct.unpack_from("<I", data)[0]):
        end = data.index(b"\0", at)
        names.append(data[at:end].decode())
        at = data.index(b"\0", end + 1) + 1 + 60
    return names


def vertices(mesh):
    data = dict(mesh)[VERTICES]
    assert struct.unpack_from("<I", data)[0] == ONE_BONE, texture(mesh)
    return np.frombuffer(data, [("pos", "<f4", 3), ("rest", "V44"), ("bone", "<u4")], offset=8).copy()


def positions(mesh):
    data = dict(mesh)[VERTICES]
    start, size = {ONE_BONE: (0, 60), TWO_BONES: (4, 64)}[struct.unpack_from("<I", data)[0]]
    layout = np.dtype({"names": ["pos"], "formats": [("<f4", 3)], "offsets": [start], "itemsize": size})
    return np.frombuffer(data, layout, offset=8)["pos"]


def middle(points):
    return (points.min(0) + points.max(0)) / 2


def resized(header, points):  # the box and the sphere that the game culls by
    radius = np.linalg.norm(points - middle(points), axis=1).max()
    return header[:4] + struct.pack("<10f", *points.min(0), *points.max(0), *middle(points), radius)


def moved(mesh, scale, shift):
    v = vertices(mesh)
    v["pos"] = v["pos"] * scale + shift
    v["bone"] = body
    parts = dict(mesh)
    parts[HEADER] = resized(parts[HEADER], v["pos"])
    parts[VERTICES] = parts[VERTICES][:8] + v.tobytes()
    return [(kind, parts[kind]) for kind, _ in mesh]


def load(path):
    model = chunks(path.read_bytes())
    return model, [chunks(m) for _, m in chunks(dict(model)[CHILDREN])]


def one(meshes, name):
    found = [m for m in meshes if texture(m).split("\\")[-1].lower() == name]
    assert len(found) == 1, name
    return found[0]


def fit(ours, theirs):  # the scale and shift that lay their scope over ours
    scale = (np.ptp(ours, 0) / np.ptp(theirs, 0)).mean()
    shift = ours.min(0) - scale * theirs.min(0)
    tree = cKDTree(ours)
    if tree.query(theirs * scale + shift)[0].max() < 1e-5:
        return scale, shift
    # 3DSS reworked parts of some scopes, so their outlines differ: go by the points that agree
    scale = np.median(np.ptp(ours, 0) / np.ptp(theirs, 0))
    shift = np.median(ours, 0) - scale * np.median(theirs, 0)
    for _ in range(100):
        off, near = tree.query(theirs * scale + shift)
        same = off <= np.quantile(off, 0.6)
        x, y = theirs[same].astype(float), ours[near[same]].astype(float)
        dx, dy = x - x.mean(0), y - y.mean(0)
        scale = (dx * dy).sum() / (dx * dx).sum()
        shift = y.mean(0) - scale * x.mean(0)
    off = np.median(tree.query(theirs * scale + shift)[0])
    assert off < 5e-5, f"the two scopes differ by {off} m"
    return scale, shift


def donated(name):  # 3DSS's meshes, and among them the lens
    [path] = DSS.glob(f"**/{name}_hud.ogf")
    model, meshes = load(path)
    # without its rear glass, which 3DSS hides while aiming through a bone this rifle does not have
    names = bones(model)
    glass = names.index("lens") if "lens" in names else None
    lens = [m for m in meshes if (texture(m) == OLD_LENS or shader(m).startswith("models\\scope_"))
            and glass not in vertices(m)["bone"]]
    assert sum(shader(m).startswith("models\\scope_") for m in lens) == 3, path
    return meshes, lens


def save(name, rifle, kept):
    parts = dict(rifle)
    corners = [np.frombuffer(h, "<f4", 6, 4).reshape(2, 3) for h in [parts[HEADER]] + [dict(m)[HEADER] for m in kept]]
    parts[HEADER] = resized(parts[HEADER], np.concatenate(corners))
    parts[CHILDREN] = pack([(i, pack(m)) for i, m in enumerate(kept)])
    (out / name).write_bytes(pack([(kind, parts[kind]) for kind, _ in rifle]))
    reticle = [middle(positions(m)) for m in kept if shader(m).startswith("models\\scope_reticle")]
    print(f"{name}: {len(kept)} meshes, lens at {(reticle[0] * 1000).round(2)} mm")


def old_glass(meshes):  # the front and rear lens in one mesh
    return positions(max((m for m in meshes if texture(m) == OLD_LENS), key=lambda m: len(positions(m))))


def without_lens(meshes):
    fake = [m for m in meshes if texture(m) in (OLD_LENS, "wpn\\wpn_lenses")
            or texture(m).startswith("wpn\\wpn_crosshair_") and texture(m).endswith("_3d")]
    assert fake
    return [m for m in meshes if m not in fake]


for name, (donor, our_texture, their_texture) in SCOPES.items():
    rifle, meshes = load(RIFLE / f"wpn_ak12_custom_{name}_hud.ogf")
    body = bones(rifle).index("wpn_body")
    theirs, lens = donated(donor)
    scale, shift = fit(positions(one(meshes, our_texture)), positions(one(theirs, their_texture)))
    save(f"wotm_ak12_{name}_hud.ogf", rifle, without_lens(meshes) + [moved(m, scale, shift) for m in lens])

theirs, lens = donated(M1 + "leupold")
_, plain = load(RIFLE / "wpn_ak12_custom_leupold_hud.ogf")
rifle, meshes = load(RIFLE / "wpn_ak12_custom_mark8_rmr_hud.ogf")
body = bones(rifle).index("wpn_body")
assert np.allclose(np.ptp(old_glass(meshes), 0), np.ptp(old_glass(plain), 0), atol=1e-4)
scale, shift = fit(positions(one(plain, CQBSS)), positions(one(theirs, CQBSS)))
shift = shift + middle(old_glass(meshes)) - middle(old_glass(plain))  # the same scope, turned in its mount
save("wotm_ak12_mark8_rmr_hud.ogf", rifle, without_lens(meshes) + [moved(m, scale, shift) for m in lens])

theirs, lens = donated(M1 + "acog")
rifle, meshes = load(RIFLE / "wpn_ak12_custom_acog_hud.ogf")
scale, shift = fit(positions(one(meshes, ACOG)), positions(one(theirs, ACOG)))  # from the M1's rail to ours

rifle, meshes = load(RIFLE / "wpn_ak12_custom_susat_hud.ogf")
body = bones(rifle).index("wpn_body")
new, new_lens = donated(M1 + "susat")
old = [one(meshes, "wpn_scope_susat"), one(meshes, "wpn_addon_scope_acog_mount")]
scope = [one(new, "scope_susat_new"), one(new, "specterdr_black_diff")] + new_lens
save("wotm_ak12_susat_hud.ogf", rifle,
     [m for m in without_lens(meshes) if m not in old] + [moved(m, scale, shift) for m in scope])

rifle, meshes = load(RIFLE / "wpn_ak12_custom_mono_kit_hud.ogf")
body = bones(rifle).index("wpn_body")
scale, shift = fit(positions(one(meshes, ACOG)), positions(one(theirs, ACOG)))
_, ksg = load(DSS / "anomaly_weapons/wpn_ksg23/wpn_ksg23_acog_hud.ogf")
old_beam = vertices(one(meshes, "wpn_pfx_laser_beam_green"))["pos"]
beam, dot = one(ksg, "laserbeam_green"), one(ksg, "laserdot_green")
muzzle = vertices(one(meshes, "wpn_silencer_hexagon12"))["pos"]
beam_at, dot_at = vertices(beam)["pos"], vertices(dot)["pos"]
to_emitter = np.append((middle(old_beam) - middle(beam_at))[:2], old_beam[:, 2].min() - beam_at[:, 2].min())
to_barrel = np.append((middle(muzzle) - middle(dot_at))[:2], 0)
kept = [m for m in without_lens(meshes) if texture(m) not in ("wpn\\wpn_dot_green", "wpn\\wpn_pfx_laser_beam_green")]
save("wotm_ak12_hud.ogf", rifle, kept + [moved(m, scale, shift) for m in lens]
     + [moved(beam, 1, to_emitter), moved(dot, 1, to_barrel)])
