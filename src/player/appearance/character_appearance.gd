class_name CharacterAppearance
extends Resource

@export var body_type: StringName = &"a"
@export var skin_tone: int = 0
@export var hair_id: StringName = &"short_hair"
@export var head_id: StringName = &""
@export var face_preset: int = 0
@export var slots: Dictionary = {
	&"head": &"", &"outerwear": &"house_jacket", &"legs": &"trousers", &"footwear": &"boots"
}
@export var palettes: Dictionary = {&"head": 0, &"outerwear": 0, &"legs": 0, &"footwear": 0}
