class_name PersuasionSpinner
extends Control

signal persuasion_finished(success: bool)

const WHEEL_RADIUS: int = 38
const WHEEL_ORIGIN: Vector2 = Vector2(26, 14)
const MISS_COLOR: Color = Color("#475268")

@export var config: PersuasionConfig

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bins: int
var _drawn_bin: int = -1
var _wheel: ImageTexture


func _ready() -> void:
	_rng.randomize()
	set_reputation(0)


func set_reputation(reputation: int) -> void:
	if config == null or _drawn_bin >= 0:
		return
	_bins = SpinnerMath.target_bins(config, reputation)
	%Odds.text = (
		"Sign: %s%% | No Deal: %s%%" % [_bins / 100.0, (SpinnerMath.BIN_COUNT - _bins) / 100.0]
	)
	_update_wheel()


func _draw() -> void:
	if _wheel != null:
		draw_texture(_wheel, WHEEL_ORIGIN)
		draw_rect(Rect2(104, 52, 8, 1), Color.WHITE)


func _update_wheel() -> void:
	var diameter: int = 2 * WHEEL_RADIUS + 1
	var image: Image = Image.create_empty(diameter, diameter, false, Image.FORMAT_RGBA8)
	var landed: float = SpinnerMath.landed_degrees(_drawn_bin) if _drawn_bin >= 0 else 0.0
	var sweep: float = SpinnerMath.section_degrees(_bins)
	for y: int in diameter:
		for x: int in diameter:
			var pixel: Vector2 = Vector2(x - WHEEL_RADIUS, y - WHEEL_RADIUS)
			if pixel.length_squared() <= WHEEL_RADIUS * WHEEL_RADIUS:
				var degrees: float = fposmod(rad_to_deg(pixel.angle()) + landed, 360.0)
				image.set_pixel(x, y, config.target_color if degrees < sweep else MISS_COLOR)
	_wheel = ImageTexture.create_from_image(image)
	queue_redraw()


func _on_spin_pressed() -> void:
	if config == null or _drawn_bin >= 0:
		return
	_drawn_bin = _rng.randi_range(0, SpinnerMath.BIN_COUNT - 1)
	var success: bool = SpinnerMath.succeeds(_drawn_bin, _bins)
	%Outcome.text = "Sign" if success else "No Deal"
	%Spin.disabled = true
	_update_wheel()
	persuasion_finished.emit(success)
