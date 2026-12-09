class_name PixelViewport
extends Node

## Reusable 3D pixel-art render surface: renders `world_scene` (or nodes added with add_world)
## into a SubViewport and presents a 640x360 window of it at the HUD's integer nearest-neighbor
## scale. The SubViewport has OVERSCAN texels on each side so the presenter can be shifted by
## whole output pixels to cancel the camera's sub-texel snap residual without exposing an edge.

const OVERSCAN: int = 1

@export var world_scene: PackedScene
@export var world_environment: Environment
## Shift the presenter by the camera's sub-texel residual (in whole output pixels) so slow pans
## glide at scales above 1x instead of stepping one texel at a time.
@export var residual_compensation: bool = true

@onready var world: SubViewport = %World
@onready var content: Node3D = %Content
@onready var camera: PixelCamera = %PixelCamera
@onready var post_process: MeshInstance3D = %PostProcess
@onready var frame: Control = %Frame
@onready var presenter: TextureRect = %Presenter


func _ready() -> void:
	world.size = PixelGridCanvas.LOGICAL_SIZE + Vector2i.ONE * OVERSCAN * 2
	camera.virtual_height = world.size.y
	process_priority = camera.process_priority + 1
	frame.size = Vector2(PixelGridCanvas.LOGICAL_SIZE)
	presenter.material = presenter.material.duplicate()
	presenter.texture = world.get_texture()
	presenter.size = Vector2(world.size)
	if world_scene != null:
		add_world(world_scene.instantiate() as Node3D)
	if world_environment != null:
		$World/WorldEnvironment.environment = world_environment
	var active_camera: Camera3D = world.get_camera_3d()
	if active_camera != null and active_camera != camera:
		post_process.reparent(active_camera, false)
		camera.set_process(false)
	presenter.position = -Vector2.ONE * OVERSCAN
	place_presenter()


func _process(_delta: float) -> void:
	place_presenter()


func _unhandled_input(event: InputEvent) -> void:
	var outer: Viewport = get_viewport()
	if event is InputEventMouse:
		event = event.xformed_by(presenter.get_global_transform_with_canvas().affine_inverse())
	world.push_input(event, true)
	if world.is_input_handled():
		outer.set_input_as_handled()


func add_world(node: Node3D) -> void:
	content.add_child(node)


func post_material() -> ShaderMaterial:
	return post_process.material_override as ShaderMaterial


func grid_multiplier() -> int:
	return maxi(1, roundi(frame.get_global_transform_with_canvas().get_scale().x))


func place_presenter() -> void:
	var offset: Vector2 = Vector2.ZERO
	if residual_compensation and world.get_camera_3d() == camera:
		offset = presenter_offset(camera.texel_residual, grid_multiplier())
	var material: ShaderMaterial = presenter.material as ShaderMaterial
	material.set_shader_parameter("texel_offset", offset)
	material.set_shader_parameter("quantize", not showing_debug_view())


## Post-process debug views carry raw data (depth, surface codes), so they skip palette snapping.
func showing_debug_view() -> bool:
	var view: Variant = post_material().get_shader_parameter("debug_view")
	return view != null and int(view) != 0


func presenter_texel_offset() -> Vector2:
	return (presenter.material as ShaderMaterial).get_shader_parameter("texel_offset")


## Presenter shift in texels for a camera residual (texels, x right, y up), rounded to whole
## output pixels at `multiplier` output pixels per texel. Always 0 at 1x.
static func presenter_offset(residual: Vector2, multiplier: int) -> Vector2:
	var pixels: Vector2 = Vector2(roundf(-residual.x * multiplier), roundf(residual.y * multiplier))
	return pixels / float(multiplier)


## The visible 640x360 frame snapped to the master palette as presented (unsnapped for debug
## views), before upscale and without the sub-texel presenter shift.
func capture() -> Image:
	var image: Image = world.get_texture().get_image()
	var visible: Image = image.get_region(
		Rect2i(Vector2i.ONE * OVERSCAN, PixelGridCanvas.LOGICAL_SIZE)
	)
	return visible if showing_debug_view() else MasterPalette.quantize(visible)
