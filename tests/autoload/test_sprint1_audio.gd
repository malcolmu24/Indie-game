extends GdUnitTestSuite

const SPINNER_SCENE: PackedScene = preload("res://scenes/ui/PersuasionSpinner.tscn")


func test_dungeon_exit_only_plays_on_successful_extraction() -> void:
	var progress: AudioStreamPlayer = _player("RunProgress")
	progress.stop()
	EventBus.dungeon_exited.emit(false)
	assert_bool(progress.playing).is_false()
	EventBus.dungeon_exited.emit(true)
	_assert_cue(progress, "dungeon_extraction", &"SFX")
	progress.stop()


func test_tonic_hook_plays_on_sfx() -> void:
	AudioManager.play_tonic_use()
	var voice: AudioStreamPlayer = _player("SFX0")
	_assert_cue(voice, "tonic_use", &"SFX")
	voice.stop()


func test_spinner_ticks_at_drawn_sector_boundaries_and_uses_resolved_outcome() -> void:
	var spinner: PersuasionSpinner = auto_free(SPINNER_SCENE.instantiate()) as PersuasionSpinner
	add_child(spinner)
	var result: AudioStreamPlayer = _player("SpinnerCue")
	var tick: AudioStreamPlayer = _player("SpinnerTick")
	tick.stop()
	var bins: int = SpinnerMath.target_bins(spinner.config, 0)
	var boundary: float = SpinnerMath.section_degrees(bins)
	var spin_button: Button = spinner.get_node("Spin") as Button
	spin_button.pressed.emit()
	_assert_cue(result, "spinner_release", &"UI")
	spinner._advance_spin(boundary - 1.0)
	assert_bool(tick.playing).is_false()
	spinner._advance_spin(boundary + 1.0)
	assert_bool(tick.playing).is_true()
	assert_str(tick.bus).is_equal("UI")
	var first: AudioStream = tick.stream
	spinner._advance_spin(361.0)
	assert_bool(tick.stream == first).is_true()
	tick.stop()
	spinner._advance_spin(720.0)
	assert_bool(tick.playing and tick.stream != first).is_true()
	spinner._finish_spin(SpinnerMath.spin_end_degrees(bins - 1, 3))
	_assert_cue(result, "spinner_success", &"UI")
	assert_bool(tick.playing).is_false()
	spinner._finish_spin(SpinnerMath.spin_end_degrees(bins, 3))
	_assert_cue(result, "spinner_fail", &"UI")
	result.stop()


func _player(player_name: String) -> AudioStreamPlayer:
	return AudioManager.get_node(player_name) as AudioStreamPlayer


func _assert_cue(player: AudioStreamPlayer, filename: String, bus: StringName) -> void:
	assert_str(player.bus).is_equal(bus)
	assert_bool(player.playing).is_true()
	assert_str(player.stream.resource_path.get_file()).is_equal(filename + ".wav")
