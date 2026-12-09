extends SceneTree

## Renders scenes/render/PixelViewportPreview.tscn and saves the 640x360 world frame and the
## upscaled window, the post-process debug views, and prints a slow-pan probe (the Slayer's left
## edge in window pixels per 0.1-texel camera step, with and without residual compensation).
## Needs a Forward+ (Vulkan) device, so it does not run under --headless.
## godot -s tools/capture_pixel_viewport.gd -- <output_dir>

const PREVIEW_PATH: String = "res://scenes/render/PixelViewportPreview.tscn"
const WARMUP_FRAMES: int = 30
const DEBUG_VIEWS: PackedStringArray = ["depth", "surface", "outlines", "dither", "ramps"]
## Window row through the Slayer used by the slow-pan probe.
const PAN_ROW: int = 320
const PAN_STEPS: int = 20


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var output_dir: String = args[0] if not args.is_empty() else "res://build/render-capture"
	output_dir = ProjectSettings.globalize_path(output_dir)
	DirAccess.make_dir_recursive_absolute(output_dir)
	var preview: Node = (load(PREVIEW_PATH) as PackedScene).instantiate()
	root.add_child(preview)
	for frame: int in WARMUP_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var pixel_viewport: PixelViewport = preview.get_node("PixelViewport") as PixelViewport
	var failed: bool = false
	failed = (
		not _save(pixel_viewport.capture(), output_dir.path_join("world_640x360.png")) or failed
	)
	failed = not _save(root.get_texture().get_image(), output_dir.path_join("window.png")) or failed
	var material: ShaderMaterial = pixel_viewport.post_material()
	for view: int in DEBUG_VIEWS.size():
		material.set_shader_parameter("debug_view", view + 1)
		for frame: int in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var path: String = output_dir.path_join("debug_%s.png" % DEBUG_VIEWS[view])
		failed = not _save(pixel_viewport.capture(), path) or failed
	material.set_shader_parameter("debug_view", 0)
	for compensate: bool in [false, true]:
		print(
			(
				"pan compensation=%s edge_x=%s"
				% [compensate, await _pan_probe(pixel_viewport, compensate)]
			)
		)
	quit(1 if failed else 0)


func _pan_probe(pixel_viewport: PixelViewport, compensate: bool) -> PackedInt32Array:
	var camera: PixelCamera = pixel_viewport.camera
	var base: Vector3 = camera.desired_position
	pixel_viewport.residual_compensation = compensate
	var edges: PackedInt32Array = PackedInt32Array()
	for step: int in PAN_STEPS + 1:
		camera.desired_position = base + camera.global_basis.x * camera.texel_size() * step * 0.1
		for frame: int in 2:
			await process_frame
		await RenderingServer.frame_post_draw
		edges.append(_first_change(root.get_texture().get_image(), PAN_ROW, 560))
	camera.desired_position = base
	pixel_viewport.residual_compensation = true
	return edges


func _first_change(image: Image, row: int, from_x: int) -> int:
	var background: Color = image.get_pixel(from_x, row)
	for x: int in range(from_x, image.get_width()):
		if not image.get_pixel(x, row).is_equal_approx(background):
			return x
	return -1


func _save(image: Image, path: String) -> bool:
	if image == null or image.is_empty():
		push_error("Empty capture for %s" % path)
		return false
	var error: Error = image.save_png(path)
	if error != OK:
		push_error("Cannot write %s: %s" % [path, error_string(error)])
		return false
	print("Saved %s (%dx%d)" % [path, image.get_width(), image.get_height()])
	return true
