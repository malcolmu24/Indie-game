class_name CombatFeedback
extends Control

enum Kind { SWING, HIT, SPAWN, DEATH, EXIT }


class Cue:
	var kind: Kind
	var at: Vector3
	var direction: Vector3
	var amount: int
	var time_left: float


const DURATIONS: Array[float] = [0.16, 0.48, 0.32, 0.24, 0.8]
const HIT_CAP: int = 12
const LIGHT: Color = Color("#ffe6ab")
const AMBER: Color = Color("#f4c46a")
const EMBER: Color = Color("#f1826d")
const JADE: Color = Color("#8dcca0")
const INK: Color = Color("#10131a")

var reduced_effects: bool = false
var _cues: Array[Cue] = []
var _hit_pool: Array[Cue] = []
var _next_hit: int = 0


func clear() -> void:
	_cues.clear()
	for hit: Cue in _hit_pool:
		hit.time_left = 0.0
	queue_redraw()


func play(kind: Kind, at: Vector3, direction: Vector3 = Vector3.ZERO, amount: int = 0) -> void:
	var cue: Cue
	if kind == Kind.HIT and _hit_pool.size() == HIT_CAP:
		cue = _hit_pool[_next_hit]
		_next_hit = (_next_hit + 1) % HIT_CAP
	else:
		cue = Cue.new()
		if kind == Kind.HIT:
			_hit_pool.append(cue)
		else:
			_cues.append(cue)
	cue.kind = kind
	cue.at = at
	cue.direction = direction
	cue.amount = amount
	cue.time_left = DURATIONS[kind]
	queue_redraw()


func _process(delta: float) -> void:
	var redraw: bool = not _cues.is_empty()
	for index: int in range(_cues.size() - 1, -1, -1):
		_cues[index].time_left -= delta
		if _cues[index].time_left <= 0.0:
			_cues.remove_at(index)
	for hit: Cue in _hit_pool:
		if hit.time_left > 0.0:
			hit.time_left -= delta
			redraw = true
	if redraw:
		queue_redraw()


func _draw() -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return
	var to_grid: Transform2D = get_global_transform_with_canvas().affine_inverse()
	for cue: Cue in _cues:
		_draw_cue(cue, camera, to_grid)
	for hit: Cue in _hit_pool:
		if hit.time_left > 0.0:
			_draw_cue(hit, camera, to_grid)


func _draw_cue(cue: Cue, camera: Camera3D, to_grid: Transform2D) -> void:
	if camera.is_position_behind(cue.at):
		return
	var point: Vector2 = (to_grid * camera.unproject_position(cue.at)).round()
	if not Rect2(Vector2(30, 26), Vector2(580, 307)).has_point(point):
		return
	var progress: float = 1.0 - cue.time_left / DURATIONS[cue.kind]
	var step: int = 0 if reduced_effects else floori(progress * 4.0)
	match cue.kind:
		Kind.SWING:
			var facing: Vector2 = _project_direction(cue, camera, to_grid, point)
			for index: int in range(7):
				var arc: Vector2 = facing.rotated((index - 3) * 0.27 - step * 0.1)
				_pixel(point + arc * (15 + step), 2, LIGHT if index > 2 else AMBER)
		Kind.HIT:
			if not reduced_effects and progress < 0.5:
				var heading: Vector2 = _project_direction(cue, camera, to_grid, point)
				for index: int in range(5):
					var ray: Vector2 = heading.rotated((index - 2) * 0.36)
					_pixel(point + ray * (4 + index + step * 4), 2, LIGHT)
			_damage_number(point + Vector2(10, -11 - step * 2), cue.amount)
		Kind.SPAWN:
			_brackets(point, 12 - step * 2, AMBER)
		Kind.DEATH:
			if reduced_effects:
				_brackets(point, 8, EMBER)
			else:
				for index: int in range(step * 2, 9):
					@warning_ignore("integer_division")
					var offset: Vector2 = Vector2((index % 3 - 1) * 4, (index / 3 - 1) * 5)
					_pixel(point + offset * (1.0 + step * 0.3), 2, EMBER)
		Kind.EXIT:
			_brackets(point, 13 + step * 3, JADE)


func _project_direction(
	cue: Cue, camera: Camera3D, to_grid: Transform2D, point: Vector2
) -> Vector2:
	var direction: Vector2 = to_grid * camera.unproject_position(cue.at + cue.direction) - point
	return direction.normalized() if direction.length_squared() > 1.0 else Vector2.RIGHT


func _pixel(point: Vector2, width: int, color: Color) -> void:
	draw_rect(Rect2(point.round(), Vector2(width, width)), color)


func _brackets(point: Vector2, radius: int, color: Color) -> void:
	for side: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var corner: Vector2 = point + side * radius
		for index: int in range(4):
			_pixel(corner - Vector2(side.x * index, 0), 1, color)
			_pixel(corner - Vector2(0, side.y * index), 1, color)


func _damage_number(point: Vector2, amount: int) -> void:
	var font: Font = get_theme_default_font()
	var text: String = str(amount)
	var width: float = ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x)
	draw_rect(Rect2(point + Vector2(-2, -8), Vector2(width + 4, 11)), INK)
	draw_string(font, point, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, LIGHT)
