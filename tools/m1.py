"""Builds the Monolith's two AK-12s from the models of an installed GAMMA: its current AK-12 (the M1, 3DSS version) with a
laser, a foregrip, an emblem, the Monolith's name and its patch. No part comes from a mod that GAMMA lacks, only the bones of the two models for GOAT.

The rifle: green and black, 45 rounds, no launcher, two models per scope, in hand and on the ground. Its laser is a small one on the right side, since the
big one on top stands before the iron sights.
The Monolith's Light: the camouflage of the Monolith's suits, 60 rounds, the laser of the old one (wotm_ak12_hud.ogf, see
ak12.py), a flashlight, an ACOG with a thermal sight that flips aside (3DSS switches the bones mag_on and mag_off), and a model for each other sight it takes. Its foregrip
hangs on the bone muzzle_gl, which holds nothing else, so that wotm_ak12.script can hide it under a launcher.

For the GOAT patch the rifle's two models get the bones of GOAT's AK-12: the same ones and wpn_scope, without which the game
stops when a rifle that takes scopes the engine's way is drawn. Its folder is the last argument; leave it out to build only the rest. They go to "01 - GOAT Patch" beside "00 - Base", the folder of <gamedata>.

nix-shell -p imagemagick fontconfig 'python3.withPackages(p: [p.numpy p.scipy p.pillow])' --run 'python3 -IB tools/m1.py <GAMMA/mods> <gamedata> [<GOAT>]'
"""
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, median_filter
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

sys.path.insert(0, str(Path(__file__).parent))
from patch import SHIELD, SIZE, lettering, patches

mods, out = Path(sys.argv[1]), Path(sys.argv[2])
WEAPONS = "gamedata/meshes/dynamics/weapons"
SIGHTS = mods / "410- 3DSS for GAMMA - Redotix99 & Andtheherois & party50"
M1 = SIGHTS / WEAPONS / "wpn_ak12_m1"
AUG = SIGHTS / "gamedata/meshes/anomaly_weapons/wpn_aug_9mm/wpn_aug_9mm_infiltrator_hud.ogf"
FLASHLIGHT = SIGHTS / WEAPONS / "wpn_usp_tac/wpn_usp_tac_rmr_hud.ogf"
SMALL_LASER = SIGHTS / "gamedata/meshes/anomaly_weapons/wpn_ksg23/wpn_ksg23_vulcan_hud.ogf"
SLEEVES = mods / "23- THAP Rework - IENCE/gamedata/textures/act/act_arm_mono_1.dds"
GRIPPED = mods / "76- Boomsticks and Sharpsticks - Mich" / WEAPONS / "wpn_ak12_custom/wpn_ak12_custom_hud.ogf"
LIGHT = out / "meshes/dynamics/weapons/wotm_ak12/wotm_ak12_hud.ogf"
TEXTURES = mods / "76- Boomsticks and Sharpsticks - Mich/gamedata/textures/wpn"
WORLD_TEXTURE = mods / "Burn's Optimised World Models/gamedata/textures/wpn/wpn_ak12_m1_world_Base.dds"
SCOPES = "acog specter c-more 0kp2 ac10632 leupold e0t2 pn23 gauss rmr susat compm4s marchf kemper trijicon_rmr mark8_rmr spec_alt mepro ekp8_18".split()
LIGHT_SCOPES = "specter", "leupold"  # what the Monolith's Light takes in place of its own
CHILDREN, BONES, REST_POSE, FAR_AWAY = 9, 13, 16, 23  # OGF chunks; the last names the model for far away
HEADER, TEXTURE, VERTICES, INDICES, DETAIL = 1, 2, 3, 4, 6  # chunks of a child mesh
ONE_BONE = (1, 0x12071980)
VERTEX = np.dtype([("pos", "<f4", 3), ("normal", "<f4", 3), ("tangent", "<f4", 3), ("binormal", "<f4", 3), ("uv", "<f4", 2), ("bone", "<u4")])
GREEN, BONE_WHITE, GOLD = (.33, .33, .2), (.75, .71, .58), (.78, .58, .2)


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


def moved(mesh, shift, bone=0, turn=np.eye(3)):
    v = points(mesh)
    for part in ("pos", "normal", "tangent", "binormal"):
        v[part] = v[part] @ np.asarray(turn, "f4").T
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


def at_rest(model, names):  # nothing animates a world model: on the ground all its bones are at 0, and what hangs on them moves along
    data, at = bytearray(dict(model)[REST_POSE]), 0
    for _ in names:
        at = data.index(b"\0", at + 4) + 1 + 188  # the version, the material, the shape, the joint
        data[at:at + 24] = bytes(24)  # rotation and offset
        at += 24 + 16  # the mass and its centre
    assert at == len(data)
    return [(kind, bytes(data) if kind == REST_POSE else part) for kind, part in model]


def repainted(meshes, look, body="wpn_mak12_body"):
    old, new = f"wpn\\{body}\0".encode(), f"wpn\\wotm_ak12_m1_{look}\0".encode()
    assert sum(old in m[TEXTURE] for m in meshes) == 1
    return [{**m, TEXTURE: m[TEXTURE].replace(old, new)} for m in meshes]


def with_magazine(mesh, names, magazine, *its_patch):  # two of ours for the M1's two, its cartridges stay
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
    ours = with_patch(moved(magazine, place, first), *its_patch)
    return [kept, *ours, *[moved(m, shift, second) for m in ours]]


def rail(at, low, high, top):  # height of the rail between two depths
    near = at[(at[:, 2] > low) & (at[:, 2] < high) & (np.abs(at[:, 0] - .001) < .012)][:, 1]
    return np.quantile(near, .995 if top else .005)


def with_patch(magazine, colour, depth, wide, lean):  # the Monolith's patch on both sides, as a thin layer cut out of the magazine's own surface
    v, f = points(magazine), faces(magazine)
    middle, scale = (SHIELD.min(0) + SHIELD.max(0)) / 2, wide / np.ptp(SHIELD[:, 0])
    c, s = np.cos(np.radians(lean)), np.sin(np.radians(lean))
    corners, triangles = [], []
    for way in (1, -1):  # read from both sides
        across, down = (v["pos"][:, 2] - depth) * way, -.048 - v["pos"][:, 1]
        on = np.c_[across * c - down * s * way, across * s * way + down * c] / scale + middle
        flat = v["normal"][f].mean(1)[:, 0] * way > .8
        for face in f[flat]:
            shape = np.c_[on[face], v["pos"][face], v["normal"][face]]
            for a, b in zip(SHIELD, np.roll(SHIELD, -1, 0)):  # cut along each edge of the shield
                inside = (b[0] - a[0]) * (shape[:, 1] - a[1]) - (b[1] - a[1]) * (shape[:, 0] - a[0])
                kept = []
                for i in range(len(shape)):
                    j = (i + 1) % len(shape)
                    if inside[i] >= 0:
                        kept.append(shape[i])
                    if (inside[i] >= 0) != (inside[j] >= 0):
                        kept.append(shape[i] + (shape[j] - shape[i]) * inside[i] / (inside[i] - inside[j]))
                shape = np.array(kept)
                if len(shape) < 3:
                    break
            else:
                first = len(corners)
                corners += [(*p, way) for p in shape]
                triangles += [(first, first + i, first + i + 1) for i in range(1, len(shape) - 1)]
    corners = np.array(corners)
    layer = np.zeros(len(corners), VERTEX)
    way = corners[:, 8]
    layer["uv"], layer["normal"], layer["bone"] = corners[:, :2] / SIZE, corners[:, 5:8], v["bone"][0]
    layer["pos"] = corners[:, 2:5] + np.outer(way * .0002, [1, 0, 0])
    layer["tangent"], layer["binormal"] = np.outer(way, [0, 0, 1]), [0, -1, 0]
    return [magazine, rebuilt({**magazine, TEXTURE: f"wpn\\wotm_patch_{colour}\0models\\model\0".encode()}, layer, np.array(triangles))]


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


def picture(path):
    with tempfile.TemporaryDirectory() as tmp:
        plain = Path(tmp, "plain.png")
        subprocess.run(["magick", f"{path}[0]", "-alpha", "off", plain], check=True)
        return np.asarray(Image.open(plain).convert("RGB")).astype("f4") / 255


def camouflage():  # 200 mm of it, 4 pixels per mm: the black flecks of the Monolith's sleeves on patches of their greys
    sleeve = picture(SLEEVES).mean(-1)
    high, wide = 329, 326.6  # the flecks repeat; the sleeves themselves lie over some of the copies
    copies = [sleeve[y:y + high, round(i * wide):round(i * wide) + 326] for y in (0, 690) for i in range(6)]
    flecks = median_filter(np.median(copies, 0), 9, mode="wrap") < .16
    flecks = np.asarray(Image.fromarray(np.tile(flecks, (3, 3))).resize((800, 800), 0))
    chance = np.random.default_rng(12)
    patches = lambda: (lambda n: n / n.std())(gaussian_filter(chance.standard_normal((800, 800)), (22, 28), mode="wrap"))
    grey = np.full((800, 800), .36)
    grey[patches() > .75] = .2
    grey[patches() > .75] = .56
    grey[flecks] = .05
    return grey[::4, ::4].repeat(4, 0).repeat(4, 1).astype("f4")  # square edges, 1 mm


def pieces(v, f):  # the loose pieces of a mesh: which faces, from where to where
    _, same = np.unique(v["pos"].round(5), axis=0, return_inverse=True)
    e = same.ravel()[f]
    links = coo_matrix((np.ones(2 * len(e)), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 2]])), (e.max() + 1,) * 2)
    piece = connected_components(links, directed=False)[1][e[:, 0]]
    for p in np.unique(piece):
        at = v["pos"][f[piece == p].ravel()]
        yield piece == p, at.min(0), at.max(0)


def surface(mesh, names, size):  # what each point of the texture shows: where it is, which way it faces, whether it gets paint
    v, f = points(mesh), faces(mesh)
    # bare are the stock, the pistol grip, the muzzle, the front sight and all that moves
    coated = np.zeros(len(f), bool)
    for p, low, high in pieces(v, f):
        stock, grip = high[2] < -.035, low[1] < -.05 and high[2] < .05
        muzzle, front_sight = low[2] > .435, low[2] > .38 and high[2] < .44
        still = (v["bone"][f[p]] == names.index("wpn_body")).all()
        coated[p] = still and not (stock or grip or muzzle or front_sight)
    place, facing, painted = np.full((size, size, 3), 9, "f4"), np.zeros((size, size, 3), "f4"), np.zeros((size, size), bool)
    for corners, c in zip(f, coated):
        at, uv = v["pos"][corners], v["uv"][corners] * size
        x0, y0 = np.floor(uv.min(0)).astype(int).clip(0, size - 1)
        x1, y1 = np.ceil(uv.max(0)).astype(int).clip(0, size - 1) + 1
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
        facing[box][inside] = v["normal"][corners].mean(0)
        painted[box][inside] = c
    return place, facing, painted


def write(name, image):
    target = out / f"textures/wpn/wotm_{name}.dds"
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        done = Path(tmp, "done.png")
        image.save(done, compress_level=1)
        subprocess.run(["magick", done, "-define", "dds:compression=dxt1", "-define", "dds:mipmaps=12", target], check=True)


def paint(name, look, plain, place, facing, painted):
    height, depth, side = place[..., 1], place[..., 2], facing[..., 0]
    light = plain @ np.array([.3, .6, .1], "f4")
    worn = np.clip((light - .16) / .12, 0, 1)  # bare metal stays bare
    if look == "green":
        cover = (height > .0285) & (depth > -.06) & (depth < .2)  # the dust cover stays black
        colour, painted, gilt = np.array(GREEN, "f4"), painted & ~cover, BONE_WHITE
    else:
        pattern, mm = camouflage(), np.where(place < 9, place, 0) * 4000
        way = np.abs(facing).argmax(-1)  # laid on from the side, from above or from the front
        across, up = np.where(way == 2, mm[..., 0], mm[..., 2]), np.where(way == 1, mm[..., 0], mm[..., 1])
        colour, gilt = pattern[up.astype(int) % 800, across.astype(int) % 800][..., None], GOLD
    amount = (painted * (1 - .8 * worn))[..., None]
    image = plain * (1 - amount) + colour * np.clip(.5 + 3 * light, 0, 1.5)[..., None] * amount
    logo, radius = emblem(), .0145
    # read from both sides; on the right, before the bolt's slot and above the safety lever
    for way, z, y in ((1, .036, .049), (-1, .05, .047)):
        x, y = ((depth - z) * way / radius + 1) / 2, (1 - (height - y) / radius) / 2
        on = (np.sign(side) == way) & (np.abs(side) > .25) & (x >= 0) & (x < 1) & (y >= 0) & (y < 1)
        amount = np.zeros(plain.shape[:2], "f4")
        amount[on] = logo[(y[on] * 1024).astype(int), (x[on] * 1024).astype(int)]
        if look == "camo":  # on a black disc
            disc = (on & ((x - .5) ** 2 + (y - .5) ** 2 < .25))[..., None]
            image = image * (1 - .93 * disc)
        amount = (amount * (1 - .7 * worn) * .92)[..., None]
        image = image * (1 - amount) + np.array(gilt, "f4") * amount
    # the name on the flat strip before the emblem, black with a golden edge
    word, edge = lettering()
    for way, z, y, wide in ((1, .137, .0375, .052), (-1, .118, .0428, .076)):
        size = wide / word.shape[1]
        x, y = (depth - z) * way / size + word.shape[1] / 2, word.shape[0] / 2 - (height - y) / size
        on = (np.sign(side) == way) & (np.abs(side) > .25) & (x >= 0) & (x < word.shape[1]) & (y >= 0) & (y < word.shape[0])
        for mask, colour in ((edge, GOLD), (word, (.02, .02, .02))):
            amount = np.zeros(plain.shape[:2], "f4")
            amount[on] = mask[y[on].astype(int), x[on].astype(int)]
            amount = (amount * (1 - .7 * worn) * .95)[..., None]
            image = image * (1 - amount) + np.array(colour, "f4") * amount
    write(f"ak12_m1_{name}", Image.fromarray((image.clip(0, 1) * 255).astype("u1")))


for colour, image in patches().items():
    write(f"patch_{colour}", image)
rifle, meshes, names = load(M1 / "wpn_ak12_m1_acog_hud.ogf")
_, light, _ = load(LIGHT)
_, gripped, _ = load(GRIPPED)
body = points(one(meshes, "wpn_mak12_body"))["pos"]
world, (world_mesh,), world_names = load(M1 / "wpn_ak12_m1_world.ogf")
assert world_names == names
for mesh, texture_file, suffix in ((one(meshes, "wpn_mak12_body"), TEXTURES / "wpn_mak12_body.dds", ""), (world_mesh, WORLD_TEXTURE, "_world")):
    plain = picture(texture_file)
    shown = surface(mesh, names, len(plain))
    for look in ("green", "camo"):
        paint(look + suffix, look, plain, *shown)
        if not suffix:  # tells the game to use GAMMA's bump map of the M1 with it
            thm = (mods / "G.A.M.M.A. Large Files/gamedata/textures/wpn/wpn_mak12_body.thm").read_bytes()
            (out / f"textures/wpn/wotm_ak12_m1_{look}.thm").write_bytes(thm)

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
to_rail = np.array([0, rail(body, .22, .32, False) - rail(np.concatenate([points(m)["pos"] for m in gripped if "mono_part" in texture(m)]), low, high, False), .245 - (low + high) / 2])  # .245: in the closed left hand of GAMMA's launcher animations

magazine = one(meshes, "wpn_mak12_mag")
rest = [m for m in meshes if m is not magazine]
folder = out / "meshes/dynamics/weapons/wotm_ak12_m1"

# the thermal sight stands before the AUG's ACOG; the M1's ACOG is a little smaller
_, aug, aug_names = load(AUG)
acog = "wpn_addon_scope_trijicon_acog_4x32"
theirs, ours = points(one(aug, acog))["pos"], points(one(meshes, acog))["pos"]
scale = (np.ptp(ours, 0) / np.ptp(theirs, 0)).mean()
thermal = []
for m in aug:
    if texture(m).endswith("voodoo") or texture(m).endswith("lens_diff") and len(faces(m)) == 90:
        v = points(m)
        v["pos"] = (v["pos"] - middle(theirs)) * scale + middle(ours)
        bones, = np.unique(v["bone"])[None]
        assert len(bones) == 1
        v["bone"] = names.index(aug_names[bones[0]])
        thermal.append(rebuilt(m, v, faces(m)))
assert len(thermal) == 4

# the flashlight lies on the right side of the handguard, its clamp towards it
SIDE = .0135  # the handguard's flat side
flashlight = one(load(FLASHLIGHT)[1], "surefire_x400_laser")
turn = np.array([[0, -1, 0], [1, 0, 0], [0, 0, 1]])
at = points(flashlight)["pos"] @ turn.T
head = at[at[:, 2] > at[:, 2].max() - .004]
lens = np.array([head[:, 0].min() + np.ptp(head[:, 1]) / 2, middle(head)[1], at[:, 2].max()])
to_side = np.array([SIDE - .001 - at[:, 0].min(), .050 - lens[1], .335 - lens[2]])
at_side = [moved(flashlight, to_side, 0, turn)]
print(f"the flashlight's lens (utlf_mount_position) {(lens + to_side).round(4)}")

# the small laser hangs there on the rifle, half a turn from where it is on the KSG; the second ring of its clamp is cut off
_, shotgun, _ = load(SMALL_LASER)
clamp = one(shotgun, "lewd_laser_mount")
turn = np.diag([-1, -1, 1])
at = points(clamp)["pos"] @ turn.T
ring = np.ptp(at[:, 1]) / 2
to_side = np.array([SIDE + .002 + ring - (at[:, 0].max() - ring), .052 - middle(at)[1], .325 - points(one(shotgun, "lewd_laser"))["pos"][:, 2].max()])
clamp = moved(clamp, to_side, 0, turn)
clamp = rebuilt(clamp, points(clamp), faces(clamp)[(points(clamp)["pos"][:, 0] > .008)[faces(clamp)].any(1)])
small_laser = [moved(one(shotgun, "lewd_laser"), to_side, 0, turn), clamp]
beam = [moved(one(shotgun, "laserbeam_green"), to_side, 0, turn), laser[2]]

hidden_grip = moved(grip, to_rail, names.index("muzzle_gl"))
light_magazine = with_magazine(magazine, names, one(light, "wpn_mag_60rnd_diff"), "gold", .127, .036, 14)
save(folder / "wotm_ak12_m1_light_hud.ogf", rifle,
     repainted(rest, "camo") + light_magazine + laser + thermal + at_side + [hidden_grip])

small = with_magazine(magazine, names, one(gripped, "wpn_mag_ak74_45_diff"), "blue", .134, .034, 17)
for scope in ["", *SCOPES]:
    rifle, meshes, its_names = load(M1 / f"wpn_ak12_m1{'_' * bool(scope)}{scope}_hud.ogf")
    assert its_names == names
    kept = [m for m in meshes if texture(m).split("\\")[-1] not in ("wpn_mak12_mag", "wpn_eft_ak74_gl_gp34_diff")]
    assert len(kept) == len(meshes) - 2
    save(folder / f"wotm_ak12_m1{'_' * bool(scope)}{scope}_hud.ogf", rifle, repainted(kept, "green") + small + small_laser + beam + [moved(grip, to_rail)])
    if scope in LIGHT_SCOPES:
        its_rest = [m for m in meshes if not texture(m).endswith("wpn_mak12_mag")]
        save(folder / f"wotm_ak12_m1_light_{scope}_hud.ogf", rifle, repainted(its_rest, "camo") + light_magazine + laser + at_side + [hidden_grip])

# on the ground and in other hands
rifle_parts = {texture(m) for m in load(M1 / "wpn_ak12_m1_hud.ogf")[1]}


def scope_parts(scope):  # without glass and reticle
    found = []
    for m in load(M1 / f"wpn_ak12_m1_{scope}_hud.ogf")[1]:
        shader = m[TEXTURE].split(b"\0")[1]
        solid = shader in (b"models\\model", b"models\\weapons", b"models\\model_alt") and "lens" not in texture(m)
        if solid and texture(m) not in rifle_parts and (points(m)["bone"] == names.index("wpn_body")).all():
            found.append({**m, TEXTURE: m[TEXTURE].replace(b"model_alt\0", b"model\0")})  # model_alt is lit as if in the hand
    assert found, scope
    return found


world = at_rest(world, names)
v, f = points(world_mesh), faces(world_mesh)
its_magazine = np.zeros(len(f), bool)
for p, low, high in pieces(v, f):
    its_magazine |= p & (high[1] < .035 and low[2] > .085 and high[2] < .2)
assert .03 < its_magazine.mean() < .3
bare = rebuilt(world_mesh, v, f[~its_magazine])
bare_light = light_magazine[1:3] + [laser[0]] + at_side
bare_rifle = small[1:3] + small_laser
for name, look, extra in (("", "green", bare_rifle), *[(f"_{s}", "green", bare_rifle + scope_parts(s)) for s in SCOPES],
                          ("_light", "camo", bare_light + scope_parts("acog")), *[(f"_light_{s}", "camo", bare_light + scope_parts(s)) for s in LIGHT_SCOPES],
                          ("_light_bare", "camo", bare_light)):  # the last one only for older saves, which keep the name of the model
    save(folder / f"wotm_ak12_m1{name}_world.ogf", world,
         repainted([bare], f"{look}_world", "wpn_ak12_m1_world_base") + extra + [hidden_grip])

if len(sys.argv) > 3:
    patch = out.resolve().parents[1] / "01 - GOAT Patch/gamedata/meshes/dynamics"
    # without the part FAR_AWAY: it would show GOAT's own rifle in the distance
    for theirs, ours, target in (("weapons/wpn_ak12_m1/wpn_ak12_m1_hud.ogf", "hud", "weapons"), ("owc_world/wpn_ak12_m1/wpn_ak12_m1_world.ogf", "world", "owc_world")):
        skeleton, _, their_names = load(Path(sys.argv[3], "gamedata/meshes/dynamics", theirs))
        assert their_names == [*names, "wpn_scope"]
        save(patch / f"{target}/wotm_ak12_m1/wotm_ak12_m1_{ours}.ogf", [part for part in skeleton if part[0] != FAR_AWAY],
             load(folder / f"wotm_ak12_m1_{ours}.ogf")[1])
