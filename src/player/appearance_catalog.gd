class_name AppearanceCatalog
extends Resource

@export var body_types: Array[AppearanceOptionDef] = []
@export var skin_tones: Array[PaletteRampDef] = []
@export var head_options: Array[AppearanceOptionDef] = []
@export var face_presets: Array[AppearanceOptionDef] = []
@export var outerwear_options: Array[AppearanceOptionDef] = []
@export var legs_options: Array[AppearanceOptionDef] = []
@export var footwear_options: Array[AppearanceOptionDef] = []
@export var palette_variants: Array[PaletteRampDef] = []


func default_appearance() -> CharacterAppearance:
	var appearance: CharacterAppearance = CharacterAppearance.new()
	for field: StringName in CharacterAppearance.FIELDS:
		var ids: Array[String] = ids_for(field)
		if not ids.is_empty():
			appearance.set(field, ids[0])
	return appearance


func randomize_appearance(rng: RandomNumberGenerator) -> CharacterAppearance:
	var appearance: CharacterAppearance = default_appearance()
	for field: StringName in CharacterAppearance.FIELDS:
		var ids: Array[String] = ids_for(field)
		if not ids.is_empty():
			var index: int = rng.randi_range(0, ids.size() - 1)
			appearance.set(field, ids[index])
	return appearance


func sanitize(appearance: CharacterAppearance) -> CharacterAppearance:
	var fallback: CharacterAppearance = default_appearance()
	if appearance == null:
		return fallback
	var clean: CharacterAppearance = appearance.duplicate_appearance()
	for field: StringName in CharacterAppearance.FIELDS:
		var ids: Array[String] = ids_for(field)
		var value: String = String(clean.get(field))
		if not ids.has(value):
			clean.set(field, fallback.get(field))
	return clean


func is_valid_appearance(appearance: CharacterAppearance) -> bool:
	if appearance == null:
		return false
	return is_valid_appearance_dict(appearance.to_dict())


func is_valid_appearance_dict(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var dict: Dictionary = data
	for field: StringName in CharacterAppearance.FIELDS:
		var key: String = String(field)
		var value: Variant = dict.get(key)
		if not value is String:
			return false
		if not ids_for(field).has(String(value)):
			return false
	return true


func ids_for(field: StringName) -> Array[String]:
	var ids: Array[String] = []
	if _is_ramp_field(field):
		for ramp: PaletteRampDef in _ramps_for(field):
			if ramp != null:
				ids.append(ramp.ramp_id)
	else:
		for option: AppearanceOptionDef in _options_for(field):
			if option != null:
				ids.append(option.option_id)
	return ids


func display_name_for(field: StringName, id: String) -> String:
	if _is_ramp_field(field):
		var ramp: PaletteRampDef = find_ramp(field, id)
		return ramp.display_name if ramp != null else id
	var option: AppearanceOptionDef = find_option(field, id)
	return option.display_name if option != null else id


func find_option(field: StringName, id: String) -> AppearanceOptionDef:
	for option: AppearanceOptionDef in _options_for(field):
		if option != null and option.option_id == id:
			return option
	return null


func find_ramp(field: StringName, id: String) -> PaletteRampDef:
	for ramp: PaletteRampDef in _ramps_for(field):
		if ramp != null and ramp.ramp_id == id:
			return ramp
	return null


func cycle_id(field: StringName, current_id: String, step: int) -> String:
	var ids: Array[String] = ids_for(field)
	if ids.is_empty():
		return current_id
	var index: int = ids.find(current_id)
	if index == -1:
		return ids[0]
	var next_index: int = posmod(index + step, ids.size())
	return ids[next_index]


func hidden_base_parts(appearance: CharacterAppearance) -> Array[StringName]:
	var hidden: Array[StringName] = []
	if appearance == null:
		return hidden
	for field: StringName in [&"head_id", &"outerwear_id", &"legs_id", &"footwear_id"]:
		var option: AppearanceOptionDef = find_option(field, String(appearance.get(field)))
		if option == null:
			continue
		for part: StringName in option.hides_base_parts:
			if not hidden.has(part):
				hidden.append(part)
	return hidden


func _is_ramp_field(field: StringName) -> bool:
	return field == &"skin_tone" or field == &"palette_id"


func _options_for(field: StringName) -> Array[AppearanceOptionDef]:
	var options: Array[AppearanceOptionDef] = []
	match field:
		&"body_type":
			options = body_types
		&"head_id":
			options = head_options
		&"face_preset":
			options = face_presets
		&"outerwear_id":
			options = outerwear_options
		&"legs_id":
			options = legs_options
		&"footwear_id":
			options = footwear_options
	return options


func _ramps_for(field: StringName) -> Array[PaletteRampDef]:
	match field:
		&"skin_tone":
			return skin_tones
		&"palette_id":
			return palette_variants
		_:
			return []
