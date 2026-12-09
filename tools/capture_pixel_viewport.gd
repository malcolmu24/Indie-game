extends SceneTree

## Renders scenes/render/PixelViewportPreview.tscn and saves the 640x360 world frame and the
## upscaled window. Needs a Forward+ (Vulkan) device, so it does not run under --headless.
## godot -s tools/capture_pixel_viewport.gd -- <output_dir>

const PREVIEW_PATH: String = "res://scenes/render/PixelViewportPreview.tscn"
const WARMUP_FRAMES: int = 30
const DEBUG_VIEWS: PackedStringArray = ["depth", "surface", "outlines", "dither"]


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
	quit(1 if failed else 0)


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
