extends Node


func _ready() -> void:
	get_window().min_size = PixelGridCanvas.LOGICAL_SIZE
	FixtureLoader.apply_cmdline_args(OS.get_cmdline_user_args())
	SceneRouter.start(%SceneMount)
