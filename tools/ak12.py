"""Builds the repaired AK-12 "Monolith's Light" from three models of an installed GAMMA.

The old rifle keeps everything but its fake scope lens and its laser. The lens of 3DSS's AK-12 fits exactly, since both
carry the same ACOG at two sizes. The laser comes from 3DSS's KSG-23: Laser Settings only drives dots and beams built like it.

nix-shell -p 'python3.withPackages(p: [p.numpy])' --run 'python3 -I tools/ak12.py <GAMMA/mods> <out.ogf>'
"""
import struct
import sys
from pathlib import Path

import numpy as np

mods, out = Path(sys.argv[1]), Path(sys.argv[2])
MESHES = "gamedata/meshes"
DSS = mods / "410- 3DSS for GAMMA - Redotix99 & Andtheherois & party50" / MESHES
RIFLE = mods / "76- Boomsticks and Sharpsticks - Mich" / MESHES / "dynamics/weapons/wpn_ak12_custom/wpn_ak12_custom_mono_kit_hud.ogf"
CHILDREN, BONES = 9, 13  # OGF chunks
HEADER, TEXTURE, VERTICES = 1, 2, 3  # chunks of a child mesh
ONE_BONE = 1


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
    found = [m for m in meshes if texture(m) == name]
    assert len(found) == 1, name
    return found[0]


rifle, meshes = load(RIFLE)
donor, ak12 = load(DSS / "dynamics/weapons/wpn_ak12_m1/wpn_ak12_m1_acog_hud.ogf")
_, ksg = load(DSS / "anomaly_weapons/wpn_ksg23/wpn_ksg23_acog_hud.ogf")
body = bones(rifle).index("wpn_body")

ACOG, OLD_LENS = "wpn\\wpn_addon_scope_trijicon_acog_4x32", "wpn\\wpn_scope_pso_1m2-1_lens_diff"
ours, theirs = vertices(one(meshes, ACOG))["pos"], vertices(one(ak12, ACOG))["pos"]
scale = (np.ptp(ours, 0) / np.ptp(theirs, 0)).mean()
shift = ours.min(0) - scale * theirs.min(0)
off = max(np.linalg.norm(ours - p, axis=1).min() for p in theirs[::50] * scale + shift)
assert off < 1e-5, f"the two ACOGs differ by {off} m"
# without its rear glass, which 3DSS hides while aiming through a bone this rifle does not have
glass = bones(donor).index("lens")
lens = [m for m in ak12 if (texture(m) == OLD_LENS or shader(m).startswith("models\\scope_"))
        and glass not in vertices(m)["bone"]]
assert len(lens) == 4

old_beam = vertices(one(meshes, "wpn\\wpn_pfx_laser_beam_green"))["pos"]
beam, dot = one(ksg, "wpn\\shared_lewd\\laserbeam_green"), one(ksg, "wpn\\shared_lewd\\laserdot_green")
muzzle = vertices(one(meshes, "wpn\\wpn_silencer_hexagon12"))["pos"]

beam_at, dot_at = vertices(beam)["pos"], vertices(dot)["pos"]
to_emitter = np.append((middle(old_beam) - middle(beam_at))[:2], old_beam[:, 2].min() - beam_at[:, 2].min())
to_barrel = np.append((middle(muzzle) - middle(dot_at))[:2], 0)

drop = {OLD_LENS, "wpn\\wpn_crosshair_acog_3d", "wpn\\wpn_dot_green", "wpn\\wpn_pfx_laser_beam_green"}
kept = [m for m in meshes if texture(m) not in drop]
assert len(kept) == len(meshes) - len(drop)
kept += [moved(m, scale, shift) for m in lens]
kept += [moved(beam, 1, to_emitter), moved(dot, 1, to_barrel)]

parts = dict(rifle)
corners = [np.frombuffer(h, "<f4", 6, 4).reshape(2, 3) for h in [parts[HEADER]] + [dict(m)[HEADER] for m in kept]]
parts[HEADER] = resized(parts[HEADER], np.concatenate(corners))
parts[CHILDREN] = pack([(i, pack(m)) for i, m in enumerate(kept)])
out.write_bytes(pack([(kind, parts[kind]) for kind, _ in rifle]))
print(f"{out}: {len(kept)} meshes, scale {scale:.4f}, emitter {to_emitter.round(3)}, barrel {to_barrel.round(3)}")
