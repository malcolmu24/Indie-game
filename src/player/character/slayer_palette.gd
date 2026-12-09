extends RefCounted

const RAMPS := [
	["10131a", "1b2230", "2a3443", "3d4b5d", "58677a", "7b8999", "abb5bf", "e3e8e8"],
	["28141f", "411c2a", "602635", "86323d", "af4246", "d35c54", "f1826d", "ffc0a3"],
	["2d1d16", "482d1c", "644027", "885633", "ae743e", "d69b50", "f4c46a", "ffe6ab"],
	["142923", "1b3d32", "255448", "316e57", "478969", "60aa7d", "8dcca0", "c9e8bc"],
	["10262d", "143944", "1d505d", "266b76", "368991", "51acae", "81cfce", "c0eae2"],
	["161d36", "222d50", "31416f", "415b92", "5479b6", "7699d4", "a2bde9", "d5e0f8"],
	["261830", "3b244a", "533568", "704687", "8e5aa5", "ad76bf", "cd9bd8", "ebc9eb"],
	["2c201f", "48312d", "634239", "815749", "a06f58", "c58c6b", "e0af87", "f4d4ac"],
]
const SHADER := preload("res://src/player/character/slayer_palette.gdshader")
const ASSET_ATLAS := preload("res://assets/models/slayer/atlas_default.png")
const SKIN_OFFSETS := {"skin_clay_deep": -2, "skin_clay_light": 1, "skin_clay_tan": -1}
const OUTFIT_RAMPS := {
	"palette_ember": 1,
	"palette_jade": 3,
	"palette_petrol": 4,
	"palette_cobalt": 5,
	"palette_plum": 6
}

static var _atlas: ImageTexture


static func material() -> ShaderMaterial:
	if _atlas == null:
		var image := Image.create_empty(128, 128, false, Image.FORMAT_RGB8)
		for row: int in RAMPS.size():
			for shade: int in 8:
				var color := Color.html(RAMPS[row][shade])
				image.fill_rect(Rect2i(shade * 16, row * 16, 16, 16), color)
		_atlas = ImageTexture.create_from_image(image)
	var result := ShaderMaterial.new()
	result.shader = SHADER
	result.set_shader_parameter(&"palette_atlas", _atlas)
	result.set_shader_parameter(&"asset_atlas", ASSET_ATLAS)
	return result


static func apply(material_to_update: ShaderMaterial, appearance: CharacterAppearance) -> void:
	var offset: int = SKIN_OFFSETS.get(appearance.skin_tone, 0)
	var skin_ramp := 2 if appearance.skin_tone == "skin_clay_tan" else 7
	var outfit_ramp: int = OUTFIT_RAMPS.get(appearance.palette_id, 0)
	material_to_update.set_shader_parameter(&"skin_offset", offset)
	material_to_update.set_shader_parameter(&"skin_ramp", skin_ramp)
	material_to_update.set_shader_parameter(&"outfit_ramp", outfit_ramp)
