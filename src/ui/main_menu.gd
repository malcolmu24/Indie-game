extends Node


func _ready() -> void:
	%Start.grab_focus()


func _on_start_pressed() -> void:
	if GameState.active_fixture_id.is_empty():
		var error: Error = SaveManager.load_game()
		if error != OK and error != ERR_FILE_NOT_FOUND:
			push_warning("Could not load the save: %s" % error_string(error))
	SceneRouter.show_hub()
