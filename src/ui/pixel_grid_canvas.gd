class_name PixelGridCanvas
extends CanvasLayer

const LOGICAL_SIZE: Vector2i = Vector2i(640, 360)


func _ready() -> void:
	get_viewport().size_changed.connect(_update_grid)
	_update_grid()


static func grid_transform(drawable_size: Vector2i) -> Transform2D:
	var fit: Vector2 = Vector2(drawable_size) / Vector2(LOGICAL_SIZE)
	var multiplier: int = maxi(1, floori(minf(fit.x, fit.y)))
	var margins: Vector2 = Vector2(drawable_size - LOGICAL_SIZE * multiplier) * 0.5
	return Transform2D(0.0, Vector2.ONE * multiplier, 0.0, margins.floor())


func _update_grid() -> void:
	transform = grid_transform(Vector2i(get_viewport().get_visible_rect().size))
