class_name MasterPalette
extends RefCounted

## Kai's 64-color master palette (docs/art-bible.md): 8 ramps x 8 steps, dark to light.
## Step 1 of each ramp is that ramp's outline color.

const RAMP_SIZE: int = 8
const RAMP_NAMES: PackedStringArray = [
	"Neutral", "Ember", "Amber", "Jade", "Petrol", "Cobalt", "Plum", "Clay"
]
const HEX: PackedStringArray = [
	"10131A",
	"1B2230",
	"2A3443",
	"3D4B5D",
	"58677A",
	"7B8999",
	"ABB5BF",
	"E3E8E8",
	"28141F",
	"411C2A",
	"602635",
	"86323D",
	"AF4246",
	"D35C54",
	"F1826D",
	"FFC0A3",
	"2D1D16",
	"482D1C",
	"644027",
	"885633",
	"AE743E",
	"D69B50",
	"F4C46A",
	"FFE6AB",
	"142923",
	"1B3D32",
	"255448",
	"316E57",
	"478969",
	"60AA7D",
	"8DCCA0",
	"C9E8BC",
	"10262D",
	"143944",
	"1D505D",
	"266B76",
	"368991",
	"51ACAE",
	"81CFCE",
	"C0EAE2",
	"161D36",
	"222D50",
	"31416F",
	"415B92",
	"5479B6",
	"7699D4",
	"A2BDE9",
	"D5E0F8",
	"261830",
	"3B244A",
	"533568",
	"704687",
	"8E5AA5",
	"AD76BF",
	"CD9BD8",
	"EBC9EB",
	"2C201F",
	"48312D",
	"634239",
	"815749",
	"A06F58",
	"C58C6B",
	"E0AF87",
	"F4D4AC",
]
const LUT_SIZE: int = 32
const LUT_PATH: String = "res://assets/shaders/palette_lut.png"
const PALETTE_PATH: String = "res://assets/shaders/master_palette.png"


static func colors() -> PackedColorArray:
	var result: PackedColorArray = PackedColorArray()
	for hex: String in HEX:
		result.append(Color.html(hex))
	return result


static func swatch(ramp: int, step: int) -> Color:
	return Color.html(HEX[ramp * RAMP_SIZE + step - 1])


static func outline_index(index: int) -> int:
	return index - index % RAMP_SIZE


## Nearest swatch by "redmean" weighted sRGB distance.
static func nearest_index(color: Color, palette: PackedColorArray) -> int:
	var best: int = 0
	var best_distance: float = INF
	for index: int in palette.size():
		var swatch_color: Color = palette[index]
		var mean_red: float = (color.r + swatch_color.r) * 0.5
		var dr: float = color.r - swatch_color.r
		var dg: float = color.g - swatch_color.g
		var db: float = color.b - swatch_color.b
		var distance: float = (
			(2.0 + mean_red) * dr * dr + 4.0 * dg * dg + (3.0 - mean_red) * db * db
		)
		if distance < best_distance:
			best_distance = distance
			best = index
	return best


static func lut_cell_color(r: int, g: int, b: int) -> Color:
	var scale: float = 1.0 / float(LUT_SIZE - 1)
	return Color(r * scale, g * scale, b * scale)


## Pixel for LUT cell (r, g, b) in the (LUT_SIZE^2) x LUT_SIZE strip: x = b * LUT_SIZE + r, y = g.
static func lut_pixel(r: int, g: int, b: int) -> Vector2i:
	return Vector2i(b * LUT_SIZE + r, g)


static func encode_index(index: int) -> Color:
	return Color8(index * 4, 0, 0)


static func decode_index(texel: Color) -> int:
	return roundi(texel.r8 / 4.0)


static func bake_lut() -> Image:
	var palette: PackedColorArray = colors()
	var image: Image = Image.create_empty(LUT_SIZE * LUT_SIZE, LUT_SIZE, false, Image.FORMAT_RGB8)
	for b: int in LUT_SIZE:
		for g: int in LUT_SIZE:
			for r: int in LUT_SIZE:
				var index: int = nearest_index(lut_cell_color(r, g, b), palette)
				image.set_pixelv(lut_pixel(r, g, b), encode_index(index))
	return image


## 8x8 texture, one ramp per row, read by the post-process with texelFetch.
static func palette_image() -> Image:
	var image: Image = Image.create_empty(RAMP_SIZE, RAMP_SIZE, false, Image.FORMAT_RGB8)
	var palette: PackedColorArray = colors()
	for index: int in palette.size():
		image.set_pixel(index % RAMP_SIZE, index / RAMP_SIZE, palette[index])
	return image


## CPU twin of pixel_present.gdshader: snaps every pixel of an sRGB image to the palette.
static func quantize(image: Image) -> Image:
	var lut: Image = (load(LUT_PATH) as Texture2D).get_image()
	var palette: PackedColorArray = colors()
	var result: Image = image.duplicate() as Image
	result.convert(Image.FORMAT_RGB8)
	var top: float = float(LUT_SIZE - 1)
	for y: int in result.get_height():
		for x: int in result.get_width():
			var color: Color = result.get_pixel(x, y)
			var cell: Vector2i = lut_pixel(
				roundi(color.r * top), roundi(color.g * top), roundi(color.b * top)
			)
			result.set_pixel(x, y, palette[decode_index(lut.get_pixelv(cell))])
	return result
