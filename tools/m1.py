"""Builds the Monolith's AK-12 from the models of an installed GAMMA.

GAMMA's current AK-12 (the M1, 3DSS version) in green and black with an emblem on its dust cover, the 60-round magazine and
the laser of the old "Monolith's Light" (gamedata/meshes/.../wotm_ak12_hud.ogf, see ak12.py).

nix-shell -p imagemagick 'python3.withPackages(p: [p.numpy p.scipy p.pillow])' --run 'python3 -I tools/m1.py <GAMMA/mods> <gamedata>'
"""
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

mods, out = Path(sys.argv[1]), Path(sys.argv[2])
WEAPONS = "gamedata/meshes/dynamics/weapons"
M1 = mods / "410- 3DSS for GAMMA - Redotix99 & Andtheherois & party50" / WEAPONS / "wpn_ak12_m1"
GRIPPED = mods / "76- Boomsticks and Sharpsticks - Mich" / WEAPONS / "wpn_ak12_custom/wpn_ak12_custom_hud.ogf"
LIGHT = out / "meshes/dynamics/weapons/wotm_ak12/wotm_ak12_hud.ogf"
TEXTURES = mods / "76- Boomsticks and Sharpsticks - Mich/gamedata/textures/wpn"
BODY, PAINTED = "wpn\\wpn_mak12_body", "wpn\\wotm_ak12_m1_body"
CHILDREN, BONES = 9, 13  # OGF chunks
HEADER, TEXTURE, VERTICES, INDICES, DETAIL = 1, 2, 3, 4, 6  # chunks of a child mesh
ONE_BONE = (1, 0x12071980)
VERTEX = np.dtype([("pos", "<f4", 3), ("normal", "<f4", 3), ("tangent", "<f4", 3), ("binormal", "<f4", 3), ("uv", "<f4", 2), ("bone", "<u4")])
SIZE = 4096
GREEN, BONE_WHITE = (.33, .33, .2), (.75, .71, .58)


def chunks(data):
    found, at = [], 0
    while at < len(data):
        kind, size = struct.unpack_from("<II", data, at)
        found.append((kind, data[at + 8:at + 8 + size]))
        at += 8 + size
    return found


def pack(parts):
    return b"".join(struct.pack("<II", kind, len(data)) + data for kind, data in parts)


def load(path):
    model = chunks(path.read_bytes())
    data, names, at = dict(model)[BONES], [], 4
    for _ in range(struct.unpack_from("<I", data)[0]):
        end = data.index(b"\0", at)
        names.append(data[at:end].decode())
        at = data.index(b"\0", end + 1) + 1 + 60
    return model, [dict(chunks(m)) for _, m in chunks(dict(model)[CHILDREN])], names


def texture(mesh):
    return mesh[TEXTURE].split(b"\0")[0].decode()


def one(meshes, name):
    found = [m for m in meshes if texture(m).split("\\")[-1].lower() == name]
    assert len(found) == 1, (name, len(found))
    return found[0]


def points(mesh):
    kind, count = struct.unpack_from("<II", mesh[VERTICES])
    assert kind in ONE_BONE and DETAIL not in mesh, texture(mesh)
    return np.frombuffer(mesh[VERTICES], VERTEX, count, 8).copy()


def faces(mesh):
    return np.frombuffer(mesh[INDICES], "<u2", offset=4).reshape(-1, 3)


def sized(header, at):  # box and sphere around the points
    low, high = at.min(0), at.max(0)
    middle = (low + high) / 2
    return header[:4] + struct.pack("<10f", *low, *high, *middle, np.linalg.norm(at - middle, axis=1).max())


def rebuilt(mesh, v, f):
    used, f = np.unique(f, return_inverse=True)
    v = v[used]
    assert len(v) < 65536
    return {**mesh, HEADER: sized(mesh[HEADER], v["pos"]), VERTICES: mesh[VERTICES][:4] + struct.pack("<I", len(v)) + v.tobytes(),
            INDICES: struct.pack("<I", f.size) + f.astype("<u2").tobytes()}


def moved(mesh, shift, bone=0):
    v = points(mesh)
    v["pos"] += np.asarray(shift, "f4")
    v["bone"] = bone
    return rebuilt(mesh, v, faces(mesh))


def save(path, model, meshes):
    parts = dict(model)
    at = np.concatenate([np.frombuffer(m[HEADER], "<f4", 6, 4).reshape(2, 3) for m in meshes])
    parts[HEADER] = sized(parts[HEADER], at)
    parts[CHILDREN] = pack([(i, pack(m.items())) for i, m in enumerate(meshes)])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(pack([(kind, parts[kind]) for kind, _ in model]))
    print(f"{path.name}: {len(meshes)} meshes, {sum(len(faces(m)) for m in meshes)} triangles")


def repainted(meshes):
    return [{**m, TEXTURE: m[TEXTURE].replace(BODY.encode() + b"\0", PAINTED.encode() + b"\0")} for m in meshes]


def with_magazine(mesh, names, magazine):  # two of ours for the M1's two, its cartridges stay
    v, f = points(mesh), faces(mesh)
    first, second = names.index("magazin"), names.index("magazin1")
    a, b = v[v["bone"] == first], v[v["bone"] == second]
    looks = lambda p: np.c_[p["uv"], p["normal"] * .01]  # a point of the first and its twin in the second
    off, twin = cKDTree(looks(a)).query(looks(b))
    shift = np.median(b["pos"][off < 1e-4] - a["pos"][twin[off < 1e-4]], 0)
    copies = cKDTree(a["pos"] + shift).query(v["pos"])[0] < 5e-4
    is_magazine = (v["bone"] == first) | (v["bone"] == second) & copies
    kept = rebuilt(mesh, v, f[~is_magazine[f].any(1)])
    # its feed lips on the M1's: only shifts, from the top 28 mm
    ours = points(magazine)["pos"]
    top, place = cKDTree(a["pos"][a["pos"][:, 1] > -.03]), np.zeros(3)
    for _ in range(80):
        near = ours[ours[:, 1] + place[1] > -.028] + place
        gap, to = top.query(near)
        good = gap <= np.quantile(gap, .8)
        place += (top.data[to[good]] - near[good]).mean(0)
    print(f"magazine moved {(place * 1000).round(1)} mm, the second one {(shift * 1000).round(1)} mm behind")
    return [kept, moved(magazine, place, first), moved(magazine, place + shift, second)]


def rail(at, low, high, top):  # height of the rail between two depths
    near = at[(at[:, 2] > low) & (at[:, 2] < high) & (np.abs(at[:, 0] - .001) < .012)][:, 1]
    return np.quantile(near, .995 if top else .005)


def emblem():  # the crystal in a ring with rays
    image = Image.new("L", (1024, 1024))
    draw = ImageDraw.Draw(image)
    draw.ellipse((20, 20, 1004, 1004), fill=255)
    draw.ellipse((75, 75, 949, 949), fill=0)
    for i in range(24):
        way = np.array([np.cos(i * np.pi / 12), np.sin(i * np.pi / 12)])
        draw.line([tuple(512 + 300 * way), tuple(512 + (420 if i % 2 else 395) * way)], fill=255, width=20)
    draw.polygon([(504, 180), (612, 330), (632, 700), (552, 840), (442, 830), (377, 690), (402, 340)], fill=255)
    for line in ([(504, 180), (522, 420), (552, 840)], [(402, 340), (522, 420), (612, 330)], [(522, 420), (492, 700), (442, 830)]):
        draw.line(line, fill=0, width=14)
    return np.asarray(image) / 255


def paint(mesh, names):
    v, f = points(mesh), faces(mesh)
    # the mesh falls into loose pieces; the green ones are the receiver, the barrel and the handguard, but nothing that moves
    _, same = np.unique(v["pos"].round(5), axis=0, return_inverse=True)
    e = same.ravel()[f]
    links = coo_matrix((np.ones(2 * len(e)), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 2]])), (e.max() + 1,) * 2)
    piece = connected_components(links, directed=False)[1][e[:, 0]]
    green = np.zeros(len(f), bool)
    for p in np.unique(piece):
        at = v["pos"][f[piece == p].ravel()]
        low, high = at.min(0), at.max(0)
        stock, grip = high[2] < -.035, low[1] < -.05 and high[2] < .05
        muzzle, front_sight = low[2] > .435, low[2] > .38 and high[2] < .44
        still = (v["bone"][f[piece == p]] == names.index("wpn_body")).all()
        green[piece == p] = still and not (stock or grip or muzzle or front_sight)
    # what each point of the texture shows
    place, side, is_green = np.full((SIZE, SIZE, 3), 9, "f4"), np.zeros((SIZE, SIZE), "f4"), np.zeros((SIZE, SIZE), bool)
    for corners, g in zip(f, green):
        at, uv = v["pos"][corners], v["uv"][corners] * SIZE
        x0, y0 = np.floor(uv.min(0)).astype(int).clip(0, SIZE - 1)
        x1, y1 = np.ceil(uv.max(0)).astype(int).clip(0, SIZE - 1) + 1
        x, y = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
        (ax, ay), (bx, by), (cx, cy) = uv
        area = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(area) < 1e-9:
            continue
        a = ((by - cy) * (x - cx) + (cx - bx) * (y - cy)) / area
        b = ((cy - ay) * (x - cx) + (ax - cx) * (y - cy)) / area
        slack = 1.5 / max(np.ptp(uv, 0).max(), 1)  # a little over the edge, or seams show
        inside = (a > -slack) & (b > -slack) & (a + b < 1 + slack)
        box = np.s_[y0:y1, x0:x1]
        place[box][inside] = (a[..., None] * at[0] + b[..., None] * at[1] + (1 - a - b)[..., None] * at[2])[inside]
        side[box][inside] = v["normal"][corners, 0].mean()
        is_green[box][inside] = g
    height, depth = place[..., 1], place[..., 2]
    is_green &= ~((height > .0285) & (depth > -.06) & (depth < .2) & (height < 9))  # the dust cover stays black
    with tempfile.TemporaryDirectory() as tmp:
        plain, done = Path(tmp, "plain.png"), Path(tmp, "done.png")
        subprocess.run(["magick", f"{TEXTURES / 'wpn_mak12_body.dds'}[0]", plain], check=True)
        image = np.asarray(Image.open(plain).convert("RGB")).astype("f4") / 255
        assert image.shape[:2] == (SIZE, SIZE)
        light = image @ np.array([.3, .6, .1], "f4")
        worn = np.clip((light - .16) / .12, 0, 1)  # bare metal stays bare

        def cover(colour, amount):
            return image * (1 - amount) + np.array(colour, "f4") * amount
        amount = (is_green * (1 - .8 * worn))[..., None]
        image = image * (1 - amount) + np.array(GREEN, "f4") * np.clip(.5 + 3 * light, 0, 1.5)[..., None] * amount
        logo, radius = emblem(), .0145
        for way in (1, -1):  # read from both sides
            x, y = ((depth - .05) * way / radius + 1) / 2, (1 - (height - .047) / radius) / 2
            on = (np.sign(side) == way) & (np.abs(side) > .25) & (x >= 0) & (x < 1) & (y >= 0) & (y < 1)
            amount = np.zeros((SIZE, SIZE), "f4")
            amount[on] = logo[(y[on] * 1024).astype(int), (x[on] * 1024).astype(int)]
            image = cover(BONE_WHITE, (amount * (1 - .7 * worn) * .92)[..., None])
        Image.fromarray((image.clip(0, 1) * 255).astype("u1")).save(done, compress_level=1)
        target = out / "textures" / (PAINTED.replace("\\", "/") + ".dds")
        target.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["magick", done, "-define", "dds:compression=dxt1", "-define", "dds:mipmaps=12", target], check=True)
    # tells the game to use GAMMA's bump map of the M1 with it
    target.with_suffix(".thm").write_bytes((mods / "G.A.M.M.A. Large Files/gamedata/textures/wpn/wpn_mak12_body.thm").read_bytes())


rifle, meshes, names = load(M1 / "wpn_ak12_m1_acog_hud.ogf")
_, light, _ = load(LIGHT)
_, gripped, _ = load(GRIPPED)
body = points(one(meshes, "wpn_mak12_body"))["pos"]
paint(one(meshes, "wpn_mak12_body"), names)

old = np.concatenate([points(one(light, f"wpn_ak12_mono_part{i}"))["pos"] for i in (1, 2)])
unit = one(light, "wpn_anpeq16a")
low, high = points(unit)["pos"][:, 2].min(), points(unit)["pos"][:, 2].max()
back = high - .331  # its front ends with the handguard
to_rail = np.array([0, rail(body, low - back, high - back, True) - rail(old, low, high, True), -back])
middle = lambda at: (at.min(0) + at.max(0)) / 2
axis = lambda ms, name: middle(points(one(ms, name))["pos"])[:2]
to_barrel = np.append(axis(meshes, "wpn_silencer_hexagon") - axis(light, "wpn_silencer_hexagon12"), 0)
laser = [moved(unit, to_rail), moved(one(light, "laserbeam_green"), to_rail), moved(one(light, "laserdot_green"), to_barrel)]
print(f"laser moved {(to_rail * 1000).round(1)} mm, its dot {(to_barrel * 1000).round(1)} mm")

grip = one(gripped, "wpn_foregrip_zenit_rk_1_diff")
at = points(grip)["pos"]
low, high = at[:, 2].min(), at[:, 2].max()
to_rail = np.array([0, rail(body, .22, .32, False) - rail(np.concatenate([points(m)["pos"] for m in gripped if "mono_part" in texture(m)]), low, high, False), .27 - (low + high) / 2])

magazine = one(meshes, "wpn_mak12_mag")
rest = [m for m in meshes if m is not magazine]
new = repainted(rest) + with_magazine(magazine, names, one(light, "wpn_mag_60rnd_diff")) + laser
folder = out / "meshes/dynamics/weapons/wotm_ak12_m1"
save(folder / "wotm_ak12_m1_light_hud.ogf", rifle, new)
save(folder / "wotm_ak12_m1_light_grip_hud.ogf", rifle, new + [moved(grip, to_rail)])
