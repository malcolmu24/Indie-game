class_name PersuasionConfig
extends Resource

@export var target_color: Color = Color("#dba348")
@export var base_bins: int = 2000
@export var bins_per_reputation: int = 60
@export var penalty_points: int = 0
@export_range(0, 10000) var minimum_bins: int = 1500
@export_range(0, 10000) var maximum_bins: int = 8000
