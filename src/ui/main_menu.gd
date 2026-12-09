extends Node


func _ready() -> void:
	%Start.grab_focus()


func _on_start_pressed() -> void:
	if GameState.active_fixture_id.is_empty():
		_load_existing_save()
	SceneRouter.show_hub()


func _on_customize_pressed() -> void:
	if GameState.active_fixture_id.is_empty() and not _load_existing_save():
		return
	SceneRouter.show_character_creator()


func _load_existing_save() -> bool:
	var error: Error = SaveManager.load_game()
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Could not load the save: %s" % error_string(error))
		return false
	return true
