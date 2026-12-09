class_name PixelViewport
extends Node

## Reusable 3D pixel-art render surface: renders `world_scene` (or nodes added with add_world)
## into a 640x360 SubViewport and presents it at the HUD's integer nearest-neighbor scale.

@export var world_scene: PackedScene

@onready var world: SubViewport = %World
@onready var content: Node3D = %Content
@onready var camera: PixelCamera = %PixelCamera
@onready var post_process: MeshInstance3D = %PostProcess
@onready var presenter: TextureRect = %Presenter


func _ready() -> void:
	world.size = PixelGridCanvas.LOGICAL_SIZE
	presenter.texture = world.get_texture()
	if world_scene != null:
		add_world(world_scene.instantiate() as Node3D)


func add_world(node: Node3D) -> void:
	content.add_child(node)


func post_material() -> ShaderMaterial:
	return post_process.material_override as ShaderMaterial


## The 640x360 frame after post-processing, before upscale.
func capture() -> Image:
	return world.get_texture().get_image()
