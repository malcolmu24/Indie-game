"""Render the starting-state review map with Python 3 and Pillow."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


BG = "#10191f"
PANEL = "#17252d"
INK = "#f4f0e2"
MUTED = "#b6c8cc"
PATH = "#9babb0"
ROAD = "#172027"
ROAD_EDGE = "#6c828a"
ACCENT = "#f1d19b"
DISTRICTS = (
    ("01", "Glassworks", "A", "Cloth coats", "Kiln stack",
     "#e7ad7d", "#513b31", ((0, 240), (151, 240), (151, 167), (0, 167)),
     (14, 227), (82, 203), (108, 193), (60, 193), "C"),
    ("02", "Signal Hill", "B", "Pocket radios", "Relay mast",
     "#89cece", "#28464c", ((169, 240), (320, 240), (320, 167), (169, 167)),
     (185, 227), (222, 205), (247, 195), (263, 205), None),
    ("03", "Switchyard", "C", "Compact cars", "Gantry crane",
     "#e4d387", "#484629", ((220, 166), (320, 166), (320, 55), (220, 55)),
     (224, 158), (244, 143), (248, 103), (294, 139), "G"),
    ("04", "Lantern Court", "D", "Oil lanterns", "Lantern arch",
     "#d2a6e9", "#45354f", ((180, 53), (320, 53), (320, 20), (180, 20)),
     (252, 44), (205, 44), (229, 33), (254, 27), None),
    ("05", "Patchmarket", "E", "Leather boots", "Patchwork canopy",
     "#a1d7aa", "#2e463b", ((0, 166), (105, 166), (105, 55), (0, 55)),
     (54, 157), (78, 137), (80, 95), (24, 102), "B"),
)

image = Image.new("RGB", (1600, 1056), BG)
draw = ImageDraw.Draw(image)


def label(xy, value, size=20, color=INK, anchor="lt"):
    draw.text(xy, value, fill=color, font=ImageFont.load_default(size), anchor=anchor)


def point(xy):
    x, y = xy
    return 48 + 3 * x, 188 + 3 * (240 - y)


def route(vertices, color, width):
    draw.line([point(vertex) for vertex in vertices], fill=color, width=width, joint="curve")


def marker(xy, kind, color, name=""):
    x, y = xy
    if kind == "sight":
        draw.polygon([(x, y - 8), (x + 8, y), (x, y + 8), (x - 8, y)], fill=color)
    elif kind == "gate":
        draw.polygon([(x, y - 15), (x + 15, y + 12), (x - 15, y + 12)],
                     fill=color, outline=BG, width=2)
    elif kind == "display":
        draw.rectangle((x - 9, y - 9, x + 9, y + 9), fill=PANEL, outline=color, width=2)
    elif kind == "desk":
        draw.ellipse((x - 15, y - 15, x + 15, y + 15), fill=color, outline=BG, width=2)
        label((x, y), "S", 19, BG, "mm")
    else:
        corners = (x - 13, y - 13, x + 13, y + 13)
        if kind == "hq":
            draw.ellipse(corners, fill=color, outline=BG, width=2)
        else:
            draw.rectangle(corners, fill=color, outline=BG, width=2)
        label((x, y), name, 17, BG, "mm")


def render():
    label((48, 33), "LEVEL DESIGN   /   DEMO PLAN 01", 19, ACCENT)
    label((48, 66), "BREAKWATER WARD", 58)
    label((50, 134), "Top-down blockout  /  320 x 240 m  /  Starting ownership", 23, MUTED)
    draw.line((48, 169, 1552, 169), fill=ROAD_EDGE)

    draw.rectangle((*point((0, 240)), *point((320, 0))), fill=PANEL)
    draw.rectangle((*point((0, 19)), *point((320, 0))), fill="#183f50")
    for y in (4, 9, 14):
        route(((0, y), (320, y)), "#245468", 2)
    label(point((13, 11)), "BREAKWATER CANAL", 17, MUTED, "lm")
    for _, _, _, _, _, edge, fill, polygon, *_ in DISTRICTS:
        draw.polygon([point(vertex) for vertex in polygon], fill=fill, outline=edge, width=1)

    footpaths = (
        ((160, 30), (160, 217)),
        ((33, 120), (287, 120)),
        ((82, 203), (95, 192), (108, 193), (124, 188), (160, 188)),
        ((160, 188), (185, 188), (222, 205), (247, 195)),
        ((78, 137), (80, 120), (80, 95)),
        ((244, 143), (248, 120), (248, 103)),
        ((160, 50), (191, 50), (205, 44), (229, 33)),
    )
    for vertices in footpaths:
        route(vertices, PATH, 4)

    road = ((100, 178), (266, 178), (275, 169), (275, 71), (266, 62),
            (54, 62), (45, 71), (45, 169), (54, 178), (101, 178))
    spur = ((275, 103), (248, 103))
    for vertices in (road, spur):
        route(vertices, ROAD_EDGE, 28)
    for vertices in (road, spur):
        route(vertices, ROAD, 23)
    route(road, "#a78b65", 2)
    for x, y in ((160, 178), (160, 62), (45, 120), (275, 120)):
        for offset in (-8, -4, 0, 4, 8):
            px, py = point((x, y))
            if x == 160:
                draw.line((px - 8, py + offset, px + 8, py + offset), fill=INK, width=2)
            else:
                draw.line((px + offset, py - 8, px + offset, py + 8), fill=INK, width=2)

    for number, district, boss, _, _, color, _, _, title, hq, shop, sight, shop_id in DISTRICTS:
        label(point(title), f"{number}   {district.upper()}", 15, color, "lm")
        marker(point(hq), "hq", color, boss)
        marker(point(shop), "shop" if shop_id else "display", color, shop_id)
        marker(point(sight), "sight", color)

    for xy, kind, color, name, side in (
        ((160, 120), "desk", INK, "SLAYER DESK", 1),
        ((160, 30), "gate", ACCENT, "D1  CANAL GATE", -1),
    ):
        x, y = point(xy)
        marker((x, y), kind, color)
        # Offset the callouts off the pedestrian axes.
        label((x + side * 22, y - 20 if side > 0 else y), name, 16, color,
              "lb" if side > 0 else "rm")

    label((48, 923), "BLOCKOUT SYMBOLS   /   Locations, not building footprints", 17, MUTED)
    label((50, 971), "0", 15, MUTED)
    draw.line((50, 963, 200, 963), fill=INK, width=2)
    for x in (50, 125, 200):
        draw.line((x, 957, x, 969), fill=INK, width=2)
    label((200, 971), "50 m", 15, MUTED, "rt")
    label((981, 937), "N", 18, ACCENT, "mt")
    draw.polygon([(981, 961), (971, 985), (981, 980), (991, 985)], fill=ACCENT)

    draw.rounded_rectangle((1032, 188, 1552, 1006), radius=16, fill=PANEL)
    label((1061, 220), "TERRITORIES", 26)
    label((1062, 257), "BOSS HQ   /   PRODUCT RIGHT   /   LANDMARK", 15, MUTED)
    for index, (number, district, boss, product, sight, color, *_rest) in enumerate(DISTRICTS):
        y = 291 + index * 77
        draw.line((1062, y, 1522, y), fill="#40555d")
        label((1062, y + 13), number, 23, color)
        label((1108, y + 12), district, 24)
        label((1108, y + 42), f"{boss}  /  {product}  /  {sight}", 18, MUTED)

    label((1061, 694), "KEY", 25)
    for index, (kind, symbol, caption) in enumerate((
        ("hq", "A", "Boss HQ (A-E)"),
        ("sight", "", "Landmark"),
        ("shop", "C", "Coats (C) / boots (B)"),
        ("shop", "G", "Garage / car sales"),
        ("display", "", "Display storefront"),
        ("desk", "", "Neutral Slayer Desk"),
        ("gate", "", "Dungeon entry / return"),
    )):
        x = 1077 + (index % 2) * 226
        y = 744 + (index // 2) * 44
        marker((x, y), kind, ACCENT if kind == "gate" else INK, symbol)
        label((x + 23, y), caption, 16, INK, "lm")

    draw.line((1062, 916, 1522, 916), fill="#40555d")
    draw.line((1064, 953, 1100, 953), fill=ROAD_EDGE, width=13)
    draw.line((1064, 953, 1100, 953), fill=ROAD, width=9)
    draw.line((1064, 953, 1100, 953), fill="#a78b65", width=2)
    label((1111, 953), "Driveable loop", 16, INK, "lm")
    draw.line((1303, 953, 1338, 953), fill=PATH, width=4)
    label((1348, 953), "Pedestrian link", 16, INK, "lm")
    image.save(Path(__file__).with_name("hub-map.png"))


if __name__ == "__main__":
    render()
