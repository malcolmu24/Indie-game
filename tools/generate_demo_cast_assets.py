"""Generate the demo boss graybox mesh and palette atlas (Pillow required).

Each atlas is the 64-color master palette laid out as an 8x8 grid (ramp rows N R A G T B V S,
steps 1-8 left to right), so every texel is on palette and a mesh names its colors by swatch.
Every model is split into rigid parts whose node origins are their pivots; the runtime visual
scripts pose those parts (Leona: idle and ledger gesture).
"""

import json
import math
import struct
from pathlib import Path

from PIL import Image, ImageDraw

from generate_slayer_assets import MASTER, SWATCHES, Mesh

ROOT = Path(__file__).resolve().parents[1] / "assets/models"
GENERATOR = "generate_demo_cast_assets.py"


def palette_cells(size):
    cell = size // 8
    return {
        f"{ramp}{step}": (column * cell + cell / 2, row * cell + cell / 2)
        for row, ramp in enumerate(MASTER)
        for column, step in enumerate(range(1, 9))
    }


def write_palette_atlas(path, size):
    cell = size // 8
    atlas = Image.new("RGB", (size, size))
    draw = ImageDraw.Draw(atlas)
    for row, ramp in enumerate(MASTER):
        for column in range(8):
            x, y = column * cell, row * cell
            draw.rectangle((x, y, x + cell - 1, y + cell - 1), SWATCHES[f"{ramp}{column + 1}"])
    atlas.save(path)


def hexahedron(mesh, corners, color):
    """Six faces over 8 corners (bottom 0-3, top 4-7, same winding); faces point outward."""
    center = tuple(sum(p[i] for p in corners) / 8 for i in range(3))
    for face in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        points = [corners[i] for i in face]
        ab = [points[1][i] - points[0][i] for i in range(3)]
        ac = [points[2][i] - points[0][i] for i in range(3)]
        normal = [ab[(i + 1) % 3] * ac[(i + 2) % 3] - ab[(i + 2) % 3] * ac[(i + 1) % 3] for i in range(3)]
        middle = [sum(p[i] for p in points) / 4 - center[i] for i in range(3)]
        if sum(n * m for n, m in zip(normal, middle)) < 0:
            points.reverse()
        mesh.quad(*points, color)


def box(mesh, center, size, color):
    x, y, z = center
    w, h, d = (s / 2 for s in size)
    hexahedron(mesh, [
        (x - w, y - h, z - d), (x + w, y - h, z - d), (x + w, y - h, z + d), (x - w, y - h, z + d),
        (x - w, y + h, z - d), (x + w, y + h, z - d), (x + w, y + h, z + d), (x - w, y + h, z + d),
    ], color)


def beam(mesh, start, end, width, color, depth=None):
    """A square-section limb from start to end."""
    depth = width if depth is None else depth
    axis = [b - a for a, b in zip(start, end)]
    length = math.hypot(*axis)
    axis = [a / length for a in axis]
    helper = (0.0, 0.0, 1.0) if abs(axis[2]) < 0.9 else (1.0, 0.0, 0.0)
    side = [axis[1] * helper[2] - axis[2] * helper[1],
            axis[2] * helper[0] - axis[0] * helper[2],
            axis[0] * helper[1] - axis[1] * helper[0]]
    norm = math.hypot(*side)
    side = [s / norm for s in side]
    other = [axis[1] * side[2] - axis[2] * side[1],
             axis[2] * side[0] - axis[0] * side[2],
             axis[0] * side[1] - axis[1] * side[0]]
    corners = []
    for point in (start, end):
        for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            corners.append(tuple(point[i] + u * side[i] * width / 2 + v * other[i] * depth / 2
                                 for i in range(3)))
    hexahedron(mesh, corners, color)


def wedge(mesh, bottom, top, color):
    """Hexahedron from a bottom and top rectangle given as (y, front_z, back_z, front_w, back_w)."""
    def ring(y, front_z, back_z, front_w, back_w):
        return [(-front_w, y, front_z), (front_w, y, front_z), (back_w, y, back_z), (-back_w, y, back_z)]
    hexahedron(mesh, ring(*bottom) + ring(*top), color)


def write_parts(path, parts):
    """Write parts [(name, mesh, pivot, parent)] as one glTF node tree; vertices are pivot-local."""
    names = [name for name, *_ in parts]
    pivots = {name: pivot for name, _mesh, pivot, _parent in parts}
    views, accessors, meshes, nodes = [], [], [], []
    data = bytearray()
    for name, mesh, pivot, parent in parts:
        positions = [tuple(p[i] - pivot[i] for i in range(3)) for p in mesh.positions]
        first = len(accessors)
        for values in (positions, mesh.normals, mesh.uvs):
            width = len(values[0])
            chunk = struct.pack(f"<{len(values) * width}f", *(v for point in values for v in point))
            views.append({"buffer": 0, "byteOffset": len(data), "byteLength": len(chunk), "target": 34962})
            data.extend(chunk)
            accessors.append({
                "bufferView": len(views) - 1, "componentType": 5126, "count": len(values),
                "type": f"VEC{width}",
            })
        for key, bound in (("min", min), ("max", max)):
            accessors[first][key] = [bound(axis) for axis in zip(*positions)]
        meshes.append({"name": name, "primitives": [{"attributes": {
            "POSITION": first, "NORMAL": first + 1, "TEXCOORD_0": first + 2,
        }}]})
        origin = pivots[parent] if parent else (0.0, 0.0, 0.0)
        nodes.append({
            "name": name, "mesh": len(meshes) - 1,
            "translation": [pivot[i] - origin[i] for i in range(3)],
        })
    for index, (_name, _mesh, _pivot, parent) in enumerate(parts):
        if parent:
            nodes[names.index(parent)].setdefault("children", []).append(index)
    roots = [index for index, part in enumerate(parts) if not part[3]]
    document = {
        "asset": {"version": "2.0", "generator": GENERATOR},
        "scene": 0, "scenes": [{"nodes": roots}], "nodes": nodes, "meshes": meshes,
        "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(data)}],
    }
    header = json.dumps(document, separators=(",", ":")).encode()
    header += b" " * (-len(header) % 4)
    with path.open("wb") as out:
        out.write(struct.pack("<4sII", b"glTF", 2, 28 + len(header) + len(data)))
        out.write(struct.pack("<I4s", len(header), b"JSON"))
        out.write(header)
        out.write(struct.pack("<I4s", len(data), b"BIN\0"))
        out.write(data)
    return sum(len(mesh.positions) // 3 for _name, mesh, *_ in parts)


def leona():
    """Leona Valli: knife-straight shoulders, split long coat, ledger under one arm,
    amber A6 lapels and the Margin Office square crest. 1.78 m, faces -Z."""
    cells = palette_cells(128)
    body = Mesh(cells, 128)
    for side in (-1, 1):
        beam(body, (side * 0.09, 0.84, 0.0), (side * 0.10, 0.10, 0.0), 0.12, "N2")
        box(body, (side * 0.10, 0.045, -0.04), (0.10, 0.09, 0.24), "A2")
        # The long coat splits from hip to hem down the front.
        body.loft([
            (0.34, side * 0.125, 0.02, 0.112, 0.150),
            (0.86, side * 0.098, 0.0, 0.100, 0.125),
        ], 6, lambda _row, x, z: "N2" if x == 0 and z == 0 else "N3" if z > 0.35 else "N4")
        beam(body, (side * 0.035, 1.04, -0.122), (side * 0.13, 1.385, -0.115), 0.05, "A6", 0.014)
    body.loft([
        (0.82, 0, 0, 0.18, 0.12),
        (1.05, 0, 0, 0.16, 0.11),
        (1.25, 0, 0, 0.195, 0.115),
        (1.395, 0, 0, 0.235, 0.12),
        (1.43, 0, 0, 0.07, 0.065),
    ], 8, lambda row, _x, z: "N3" if row == 0 or z > 0.35 else "N4")
    box(body, (0, 1.405, 0.0), (0.53, 0.045, 0.25), "N5")
    box(body, (0.105, 1.25, -0.131), (0.06, 0.06, 0.015), "A6")
    box(body, (0.105, 1.25, -0.139), (0.03, 0.03, 0.004), "A8")
    body.loft([
        (1.42, 0, 0, 0.055, 0.055),
        (1.50, 0, 0, 0.085, 0.09),
        (1.60, 0, -0.005, 0.098, 0.105),
        (1.70, 0, 0.0, 0.09, 0.098),
        (1.745, 0, 0.0, 0.05, 0.05),
    ], 8, lambda row, _x, z: "S5" if row in (0, 4) else "S6" if z < -0.35 else "S5")
    box(body, (0, 1.66, 0.045), (0.215, 0.17, 0.16), "N2")
    box(body, (0, 1.715, -0.015), (0.205, 0.06, 0.19), "N3")
    box(body, (0, 1.735, 0.115), (0.10, 0.09, 0.09), "N2")
    for side in (-1, 1):
        box(body, (side * 0.038, 1.62, -0.103), (0.036, 0.012, 0.012), "N1")
        box(body, (side * 0.038, 1.634, -0.104), (0.05, 0.008, 0.008), "A6")
    box(body, (0, 1.565, -0.106), (0.04, 0.008, 0.008), "S3")
    parts = [("Body", body, (0.0, 0.0, 0.0), None)]

    ledger_arm = Mesh(cells, 128)
    shoulder = (-0.235, 1.37, 0.0)
    elbow = (-0.33, 1.12, 0.03)
    wrist = (-0.30, 0.99, -0.16)
    beam(ledger_arm, shoulder, elbow, 0.10, "N3")
    beam(ledger_arm, elbow, wrist, 0.09, "N3")
    box(ledger_arm, wrist, (0.075, 0.05, 0.05), "N5")
    box(ledger_arm, (-0.295, 0.975, -0.205), (0.06, 0.07, 0.06), "S5")
    box(ledger_arm, (-0.27, 1.06, -0.05), (0.06, 0.28, 0.28), "A3")
    box(ledger_arm, (-0.27, 1.06, -0.19), (0.045, 0.26, 0.01), "N7")
    box(ledger_arm, (-0.302, 1.06, -0.05), (0.008, 0.09, 0.09), "A6")
    parts.append(("ArmLedger", ledger_arm, shoulder, "Body"))

    free_arm = Mesh(cells, 128)
    shoulder = (0.235, 1.37, 0.0)
    elbow = (0.27, 1.10, 0.02)
    wrist = (0.28, 0.87, -0.02)
    beam(free_arm, shoulder, elbow, 0.10, "N3")
    beam(free_arm, elbow, wrist, 0.09, "N3")
    box(free_arm, wrist, (0.075, 0.05, 0.075), "N5")
    box(free_arm, (0.28, 0.815, -0.02), (0.06, 0.08, 0.07), "S5")
    parts.append(("ArmGesture", free_arm, shoulder, "Body"))
    return parts


def main():
    for name, parts, folder, size in (
        ("boss_leona", leona(), "bosses", 128),
    ):
        output = ROOT / folder
        write_palette_atlas(output / f"{name}_atlas.png", size)
        print(f"{name}: {write_parts(output / f'{name}.glb', parts)} tris")


if __name__ == "__main__":
    main()
