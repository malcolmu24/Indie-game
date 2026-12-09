class_name CharacterAppearance
extends Resource

const FIELDS: Array[StringName] = [
	&"body_type",
	&"skin_tone",
	&"head_id",
	&"face_preset",
	&"outerwear_id",
	&"legs_id",
	&"footwear_id",
	&"palette_id",
]

@export var body_type: String = "body_balanced"
@export var skin_tone: String = "skin_clay_mid"
@export var head_id: String = "head_short_crop"
@export var face_preset: String = "face_steady"
@export var outerwear_id: String = "outer_courier_coat"
@export var legs_id: String = "legs_field_trousers"
@export var footwear_id: String = "foot_squared_boots"
@export var palette_id: String = "palette_slayer_default"


func to_dict() -> Dictionary:
	return {
		"body_type": body_type,
		"skin_tone": skin_tone,
		"head_id": head_id,
		"face_preset": face_preset,
		"outerwear_id": outerwear_id,
		"legs_id": legs_id,
		"footwear_id": footwear_id,
		"palette_id": palette_id,
	}


static func from_dict(data: Dictionary) -> CharacterAppearance:
	var appearance: CharacterAppearance = CharacterAppearance.new()
	for field: StringName in FIELDS:
		var key: String = String(field)
		if data.has(key) and data[key] is String:
			appearance.set(field, data[key])
	return appearance


func duplicate_appearance() -> CharacterAppearance:
	return CharacterAppearance.from_dict(to_dict())


func equals(other: CharacterAppearance) -> bool:
	if other == null:
		return false
	return to_dict() == other.to_dict()
