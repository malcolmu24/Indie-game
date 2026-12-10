"""Generate the slayer's metre-scale slot meshes and palette atlases (Pillow required)."""

import json
import math
import struct
from pathlib import Path

from PIL import Image, ImageDraw


OUTPUT = Path(__file__).resolve().parents[1] / "assets/models/slayer"
SIZE = 128
MASTER = {
    "N": "10131a 1b2230 2a3443 3d4b5d 58677a 7b8999 abb5bf e3e8e8",
    "R": "28141f 411c2a 602635 86323d af4246 d35c54 f1826d ffc0a3",
    "A": "2d1d16 482d1c 644027 885633 ae743e d69b50 f4c46a ffe6ab",
    "G": "142923 1b3d32 255448 316e57 478969 60aa7d 8dcca0 c9e8bc",
    "T": "10262d 143944 1d505d 266b76 368991 51acae 81cfce c0eae2",
    "B": "161d36 222d50 31416f 415b92 5479b6 7699d4 a2bde9 d5e0f8",
    "V": "261830 3b244a 533568 704687 8e5aa5 ad76bf cd9bd8 ebc9eb",
    "S": "2c201f 48312d 634239 815749 a06f58 c58c6b e0af87 f4d4ac",
}
SWATCHES = {
    f"{ramp}{step}": f"#{color}"
    for ramp, colors in MASTER.items()
    for step, color in enumerate(colors.split(), 1)
}
GROUPS = {
    "skin": ("S4", "S5", "S6", "S7"),
    "hair": ("N1", "N2", "N3", "N4"),
    "coat": ("N2", "N3", "N4", "N5"),
    "legs": ("N1", "N2", "N3", "N4"),
    "boots": ("N1", "N2", "N3", "N4"),
}
FIXED = ("N7", "N6", "A6", "A3", "N2", "N8", "N3", "N4")
# Tailored outerwear keeps its own cobalt cloth, amber lapel trim and dark lining.
TAILORED = ("B2", "B3", "B4", "B5", "A6", "A4", "N2", "A7")
VARIANTS = {
    "atlas_default": {},
    "atlas_skin_deep": {"skin": ("S2", "S3", "S4", "S5")},
    "atlas_skin_light": {"skin": ("S5", "S6", "S7", "S8")},
    "atlas_hair_chestnut": {"hair": ("A1", "A2", "A3", "A4")},
    "atlas_hair_silver": {"hair": ("N4", "N5", "N6", "N7")},
    "atlas_outfit_petrol": {
        "coat": ("T1", "T2", "T3", "T4"),
        "legs": ("B1", "B2", "B3", "B4"),
        "boots": ("T1", "T2", "T3", "T4"),
    },
    "atlas_outfit_ember": {
        "coat": ("R1", "R2", "R3", "R4"),
        "legs": ("V1", "V2", "V3", "V4"),
        "boots": ("A1", "A2", "A3", "A4"),
    },
}
CELLS = {
    f"{group}{step}": (column * 16 + 8.5, row * 16 + 8.5)
    for row, group in enumerate(GROUPS)
    for column, step in enumerate(range(1, 5))
}
CELLS.update(
    {name: (column * 16 + 8.5, 88.5) for column, name in enumerate(
        ("strap", "strap_dark", "clasp", "leather", "eye", "white", "base_dark", "base")
    )}
)
CELLS.update(
    {name: (column * 16 + 8.5, 104.5) for column, name in enumerate(
        ("tail1", "tail2", "tail3", "tail4", "lapel", "lapel_dark", "lining", "pin")
    )}
)


def write_atlases():
    for filename, changes in VARIANTS.items():
        groups = GROUPS | changes
        atlas = Image.new("RGB", (SIZE, SIZE), SWATCHES["N1"])
        draw = ImageDraw.Draw(atlas)
        for row, colors in enumerate((*groups.values(), FIXED, TAILORED)):
            for col, color in enumerate(colors):
                x, y = col * 16, row * 16
                draw.rectangle((x, y, x + 15, y + 15), SWATCHES[color])

        skin = [SWATCHES[color] for color in groups["skin"]]
        face = Image.new("RGB", (32, 32), skin[2])
        paint = ImageDraw.Draw(face)
        paint.rectangle((0, 23, 31, 31), skin[1])
        for x in (4, 21):
            paint.rectangle((x, 10, x + 6, 11), skin[0])
            paint.rectangle((x + 1, 14, x + 5, 16), SWATCHES["N8"])
            paint.rectangle((x + 2, 14, x + 4, 16), SWATCHES["N2"])
        paint.rectangle((14, 15, 17, 19), skin[3])
        paint.rectangle((15, 20, 18, 20), skin[0])
        paint.rectangle((12, 25, 19, 26), skin[0])
        paint.rectangle((13, 27, 18, 27), skin[2])
        atlas.paste(face, (64, 0))
        atlas.save(OUTPUT / f"{filename}.png")


class Mesh:
    def __init__(self, cells=None, size=SIZE):
        self.positions = []
        self.normals = []
        self.uvs = []
        self.cells = CELLS if cells is None else cells
        self.size = size

    def triangle(self, a, b, c, color):
        ab = tuple(y - x for x, y in zip(a, b))
        ac = tuple(y - x for x, y in zip(a, c))
        normal = tuple(
            ab[(i + 1) % 3] * ac[(i + 2) % 3] - ab[(i + 2) % 3] * ac[(i + 1) % 3]
            for i in range(3)
        )
        length = math.hypot(*normal)
        self.positions.extend((a, b, c))
        self.normals.extend([tuple(n / length for n in normal)] * 3)
        for point in (a, b, c):
            u, v = color(point) if callable(color) else self.cells[color]
            self.uvs.append((u / self.size, v / self.size))

    def quad(self, a, b, c, d, color):
        self.triangle(a, b, c, color)
        self.triangle(a, c, d, color)

    def loft(self, sections, sides, colors, *, slant=None, phase=0.0):
        rings = []
        for row, (y, x, z, rx, rz) in enumerate(sections):
            ring = []
            for k in range(sides):
                angle = math.tau * (k + phase) / sides
                cx, sz = math.cos(angle), math.sin(angle)
                dy = slant(row, cx, sz) if slant else 0.0
                ring.append((x + rx * cx, y + dy, z + rz * sz))
            rings.append(ring)
        for row, (lower, upper) in enumerate(zip(rings, rings[1:])):
            for k in range(sides):
                j = (k + 1) % sides
                angle = math.tau * (k + phase + 0.5) / sides
                color = colors(row, math.cos(angle), math.sin(angle)) if callable(colors) else colors
                self.quad(lower[k], upper[k], upper[j], lower[j], color)
        for row, ring in ((0, rings[0]), (len(rings) - 1, rings[-1])):
            center = tuple(sum(p[i] for p in ring) / sides for i in range(3))
            color = colors(row, 0, 0) if callable(colors) else colors
            for k in range(sides):
                a, b = ring[k], ring[(k + 1) % sides]
                self.triangle(center, a, b, color) if row == 0 else self.triangle(center, b, a, color)

    def block(self, x, y, z, width, height, depth, color):
        self.loft(
            [(y + dy * height / 2, x, z, width / math.sqrt(2), depth / math.sqrt(2))
             for dy in (-1, 1)],
            4, color, phase=0.5,
        )

    def write(self, name):
        views, accessors = [], []
        data = bytearray()
        for values in (self.positions, self.normals, self.uvs):
            width = len(values[0])
            chunk = struct.pack(f"<{len(values) * width}f", *(v for point in values for v in point))
            views.append({"buffer": 0, "byteOffset": len(data), "byteLength": len(chunk), "target": 34962})
            data.extend(chunk)
            accessors.append({
                "bufferView": len(views) - 1, "componentType": 5126, "count": len(values),
                "type": f"VEC{width}",
            })
        for key, bound in (("min", min), ("max", max)):
            accessors[0][key] = [bound(axis) for axis in zip(*self.positions)]
        document = {
            "asset": {"version": "2.0", "generator": "generate_slayer_assets.py"},
            "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": name}],
            "meshes": [{"name": name, "primitives": [{"attributes": {
                "POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2,
            }}]}],
            "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(data)}],
        }
        header = json.dumps(document, separators=(",", ":")).encode()
        header += b" " * (-len(header) % 4)
        path = OUTPUT / f"{name}.glb"
        with path.open("wb") as out:
            out.write(struct.pack("<4sII", b"glTF", 2, 28 + len(header) + len(data)))
            out.write(struct.pack("<I4s", len(header), b"JSON"))
            out.write(header)
            out.write(struct.pack("<I4s", len(data), b"BIN\0"))
            out.write(data)
        return len(self.positions) // 3


def surface(group):
    def color(row, _x, z):
        return f"{group}{1 if row == 0 else 2 if z > 0.35 else 3}"
    return color


def face_uv(point):
    x, y, _z = point
    return (
        66 + 28 * min(1, max(0, (x + 0.088) / 0.176)),
        2 + 28 * min(1, max(0, (1.675 - y) / 0.205)),
    )


def head():
    face = Mesh()
    face.loft([
        (1.427, 0, 0.005, 0.052, 0.049),
        (1.475, 0, -0.015, 0.077, 0.069),
        (1.519, 0, -0.009, 0.097, 0.092),
        (1.585, 0, 0.003, 0.113, 0.100),
        (1.651, 0, 0.009, 0.110, 0.099),
        (1.680, 0, 0.014, 0.099, 0.087),
    ], 12, lambda row, _x, z: face_uv if 1 <= row <= 4 and z < -0.68 else "skin3")
    face.loft([(1.330, 0, 0.010, 0.054, 0.055), (1.480, 0, 0.010, 0.062, 0.057)],
              8, "skin2")
    for side in (-1, 1):
        face.loft([
            (1.532, side * 0.106, 0.012, 0.012, 0.016),
            (1.560, side * 0.112, 0.009, 0.020, 0.020),
            (1.594, side * 0.107, 0.014, 0.013, 0.015),
        ], 6, "skin3")

    scalp = Mesh()
    scalp.loft([
        (1.663, 0, 0.011, 0.107, 0.096),
        (1.709, 0, 0.015, 0.086, 0.076),
        (1.750, 0, 0.016, 0.029, 0.032),
    ], 12, "skin3")

    hair = Mesh()
    hair.loft([
        (1.612, 0, 0.012, 0.119, 0.103),
        (1.679, -0.004, 0.014, 0.117, 0.108),
        (1.727, -0.015, 0.017, 0.089, 0.081),
        (1.750, -0.029, 0.009, 0.045, 0.042),
    ], 12, lambda row, x, _z: "hair1" if row == 0 else "hair4" if x < -0.4 else "hair3",
       slant=lambda row, x, z: 0.052 * max(0, -z) - 0.076 * max(0, z) + 0.015 * x if row == 0 else 0)
    return face, scalp, hair


def upper_body(equipped):
    mesh = Mesh()
    mesh.loft([
        (0.847, 0, 0.016, 0.207, 0.120),
        (1.010, 0, 0.009, 0.180, 0.106),
        (1.164, 0, 0.005, 0.209, 0.113),
        (1.315, 0, 0.012, 0.227, 0.109),
        (1.362, 0, 0.012, 0.077, 0.076),
    ] if equipped else [
        (0.895, 0, 0.016, 0.173, 0.098),
        (1.033, 0, 0.009, 0.154, 0.091),
        (1.179, 0, 0.005, 0.186, 0.106),
        (1.301, 0, 0.012, 0.201, 0.093),
        (1.350, 0, 0.012, 0.062, 0.058),
    ], 14 if equipped else 12, surface("coat" if equipped else "skin"),
       slant=lambda row, x, z: 0.040 * x - 0.062 * z if equipped and row == 0 else 0)
    for side in (-1, 1):
        extra = 0.010 if equipped else 0
        mesh.loft([
            (0.902 + extra, side * 0.280, -0.013, 0.041 + extra, 0.039 + extra),
            (0.953, side * 0.271, -0.006, 0.048 + extra, 0.046 + extra),
            (1.074, side * 0.251, 0.008, 0.054 + extra, 0.055 + extra),
            (1.183, side * 0.223, 0.017, 0.063 + extra, 0.066 + extra),
            (1.286 + extra, side * 0.206, 0.017, 0.060 + extra, 0.064 + extra),
            (1.314 + extra, side * 0.190, 0.015, 0.046 + extra, 0.047 + extra),
        ], 10 if equipped else 8, surface("coat" if equipped else "skin"),
           slant=lambda row, _x, _z: 0.036 if equipped and side == 1 and row >= 4 else 0)
    if equipped:
        mesh.loft([
            (1.328, 0, 0.013, 0.078, 0.072),
            (1.387, 0, 0.013, 0.073, 0.069),
        ], 10, "coat3", slant=lambda row, x, z: row * (0.015 * x + 0.014 * z))
        # The strap wraps over one shoulder and is visible from the chase camera.
        for side, run in (
            (-1, [(-0.141, 0.968, -0.095), (-0.071, 1.073, -0.110),
                  (0.010, 1.185, -0.118), (0.092, 1.292, -0.108), (0.122, 1.333, -0.087)]),
            (1, [(-0.141, 0.968, 0.115), (-0.071, 1.073, 0.127),
                 (0.010, 1.185, 0.126), (0.092, 1.292, 0.127), (0.122, 1.333, 0.101)]),
        ):
            for index, (a, b) in enumerate(zip(run, run[1:])):
                def edge(point, offset):
                    x, y, z = point
                    return x + offset, y - offset * 0.5, z
                corners = (edge(a, -0.023), edge(a, 0.023), edge(b, 0.023), edge(b, -0.023))
                mesh.quad(*(corners if side > 0 else corners[::-1]), "strap_dark" if index == 0 else "strap")
        mesh.quad((0.099, 1.345, 0.101), (0.145, 1.322, 0.101),
                  (0.145, 1.322, -0.087), (0.099, 1.345, -0.087), "strap")
        mesh.block(0.008, 1.183, -0.125, 0.056, 0.040, 0.017, "clasp")
        mesh.block(-0.153, 0.978, 0.037, 0.110, 0.123, 0.150, "leather")
        mesh.block(-0.153, 1.023, 0.037, 0.118, 0.038, 0.160, "coat4")
    return mesh


def margin_coat():
    """Leona's tailored long coat: squared shoulders, amber lapels and a hem split at the back."""
    mesh = Mesh()
    mesh.loft([
        (0.847, 0, 0.016, 0.209, 0.121),
        (1.010, 0, 0.009, 0.182, 0.107),
        (1.164, 0, 0.005, 0.211, 0.114),
        (1.318, 0, 0.012, 0.236, 0.110),
        (1.364, 0, 0.012, 0.078, 0.077),
    ], 12, surface("tail"))
    for side in (-1, 1):
        mesh.loft([
            (0.912, side * 0.280, -0.013, 0.051, 0.049),
            (0.953, side * 0.271, -0.006, 0.058, 0.056),
            (1.074, side * 0.251, 0.008, 0.064, 0.065),
            (1.183, side * 0.226, 0.017, 0.073, 0.076),
            (1.300, side * 0.212, 0.017, 0.070, 0.074),
            (1.326, side * 0.196, 0.015, 0.056, 0.057),
        ], 8, surface("tail"))
        # Skirt panels meet in front and leave a split up the back.
        mesh.loft([
            (0.470, side * 0.122, 0.030, 0.118, 0.134),
            (0.870, side * 0.104, 0.016, 0.106, 0.118),
        ], 6, lambda _row, x, z: "lining" if x == 0 and z == 0 else "tail2" if z > 0.35 else "tail3")
        mesh.block(side * 0.064, 1.205, -0.121, 0.046, 0.250, 0.014, "lapel")
    mesh.loft([
        (1.330, 0, 0.013, 0.080, 0.074),
        (1.392, 0, 0.013, 0.075, 0.071),
    ], 8, "tail3")
    for side, run in (
        (-1, [(-0.141, 0.968, -0.096), (-0.071, 1.073, -0.111),
              (0.010, 1.185, -0.127), (0.092, 1.292, -0.110), (0.126, 1.336, -0.088)]),
        (1, [(-0.141, 0.968, 0.116), (-0.071, 1.073, 0.128),
             (0.010, 1.185, 0.127), (0.092, 1.292, 0.128), (0.126, 1.336, 0.102)]),
    ):
        for index, (a, b) in enumerate(zip(run, run[1:])):
            def edge(point, offset):
                x, y, z = point
                return x + offset, y - offset * 0.5, z
            corners = (edge(a, -0.023), edge(a, 0.023), edge(b, 0.023), edge(b, -0.023))
            mesh.quad(*(corners if side > 0 else corners[::-1]), "strap_dark" if index == 0 else "strap")
    mesh.quad((0.103, 1.348, 0.102), (0.149, 1.325, 0.102),
              (0.149, 1.325, -0.088), (0.103, 1.348, -0.088), "strap")
    mesh.block(-0.064, 1.268, -0.131, 0.036, 0.036, 0.012, "pin")
    mesh.block(-0.153, 0.978, 0.037, 0.110, 0.123, 0.150, "leather")
    return mesh


def hands():
    mesh = Mesh()
    for side in (-1, 1):
        mesh.loft([
            (0.757, side * 0.300, -0.025, 0.032, 0.030),
            (0.794, side * 0.303, -0.021, 0.047, 0.036),
            (0.853, side * 0.292, -0.015, 0.046, 0.040),
            (0.921, side * 0.278, -0.012, 0.034, 0.033),
        ], 8, "skin3")
        mesh.loft([
            (0.819, side * 0.260, -0.040, 0.015, 0.019),
            (0.864, side * 0.260, -0.033, 0.019, 0.020),
            (0.887, side * 0.271, -0.030, 0.016, 0.015),
        ], 6, "skin2")
    return mesh


def legs(equipped):
    mesh = Mesh()
    colors = surface("legs") if equipped else "base"
    mesh.loft([
        (0.703, 0, 0.009, 0.159, 0.096),
        (0.810, 0, 0.006, 0.173, 0.102),
        (0.907, 0, 0.006, 0.166, 0.098),
    ], 10, colors)
    for side in (-1, 1):
        extra = 0.014 if equipped else 0
        mesh.loft([
            (0.124, side * 0.119, 0.012, 0.046 + extra, 0.048 + extra),
            (0.278, side * 0.115, 0.019, 0.055 + extra, 0.050 + extra),
            (0.424, side * 0.109, 0.010, 0.059 + extra, 0.061 + extra),
            (0.523, side * 0.102, -0.001, 0.062 + extra, 0.059 + extra),
            (0.666, side * 0.098, 0.009, 0.070 + extra, 0.069 + extra),
            (0.791, side * 0.091, 0.006, 0.077 + extra, 0.084 + extra),
        ], 8, colors)
    return mesh


def footwear(equipped):
    mesh = Mesh()
    for side in (-1, 1):
        x = side * 0.119
        mesh.loft([
            (0, x, -0.059, 0.088, 0.154),
            (0.035, x, -0.059, 0.089, 0.155),
            (0.072, x, -0.057, 0.087, 0.150),
            (0.106, x, -0.041, 0.081, 0.126),
            (0.156, x, 0.006, 0.071, 0.078),
            (0.224, x, 0.012, 0.074, 0.077),
        ] if equipped else [
            (0, x, -0.054, 0.065, 0.114),
            (0.050, x, -0.052, 0.064, 0.111),
            (0.102, x, -0.012, 0.052, 0.076),
            (0.150, x, 0.012, 0.049, 0.051),
        ], 8, surface("boots") if equipped else "skin3", phase=0.5)
    return mesh


def main():
    write_atlases()
    face, scalp, hair = head()
    models = {
        "base_face": face,
        "base_scalp": scalp,
        "base_hands": hands(),
        "base_upper": upper_body(False),
        "base_legs": legs(False),
        "base_feet": footwear(False),
        "head_hair": hair,
        "outerwear_coat": upper_body(True),
        "outerwear_margin_coat": margin_coat(),
        "legs_trousers": legs(True),
        "footwear_boots": footwear(True),
    }
    counts = {name: mesh.write(name) for name, mesh in models.items()}
    for name, count in counts.items():
        print(f"{name}: {count} tris")
    worn = ("base_face", "base_hands", "head_hair", "outerwear_coat", "legs_trousers", "footwear_boots")
    print(f"Default outfit: {sum(counts[name] for name in worn)} tris")
    tailored = sum(counts[name] for name in worn) - counts["outerwear_coat"]
    print(f"Margin Coat outfit: {tailored + counts['outerwear_margin_coat']} tris")


if __name__ == "__main__":
    main()
