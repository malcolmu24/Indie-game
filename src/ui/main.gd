extends Node


func _ready() -> void:
	get_window().min_size = PixelGridCanvas.LOGICAL_SIZE
	SceneRouter.start(%SceneMount)
