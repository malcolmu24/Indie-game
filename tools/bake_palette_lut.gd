extends SceneTree

## Rebuilds the post-process palette textures from MasterPalette.
## godot --headless -s tools/bake_palette_lut.gd


func _initialize() -> void:
	var failed: bool = false
	failed = not _save(MasterPalette.bake_lut(), MasterPalette.LUT_PATH) or failed
	failed = not _save(MasterPalette.palette_image(), MasterPalette.PALETTE_PATH) or failed
	quit(1 if failed else 0)


func _save(image: Image, path: String) -> bool:
	var error: Error = image.save_png(ProjectSettings.globalize_path(path))
	if error != OK:
		push_error("Cannot write %s: %s" % [path, error_string(error)])
		return false
	print("Baked %s" % path)
	return true
