@tool
extends Node3D

@export var atlas_material: StandardMaterial3D


func _ready() -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = atlas_material
