class_name PersuasionSpinner
extends Control

signal persuasion_finished(success: bool)
signal persuasion_resolved(success: bool)

const WHEEL_RADIUS: int = 38
const WHEEL_ORIGIN: Vector2 = Vector2(26, 14)
const MISS_COLOR: Color = Color("#475268")
const SPIN_TURNS: int = 3
const SPIN_SECONDS: float = 2.0

@export var config: PersuasionConfig

var spinning: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bins: int
var _drawn_bin: int = -1
var _wheel: ImageTexture
var _image: Image
var _spin_angle: float = 0.0


func _ready() -> void:
	_rng.randomize()
	var diameter: int = 2 * WHEEL_RADIUS + 1
	_image = Image.create_empty(diameter, diameter, false, Image.FORMAT_RGBA8)
	_wheel = ImageTexture.create_from_image(_image)
	set_reputation(0)


func set_reputation(reputation: int) -> void:
	if config == null or _drawn_bin >= 0:
		return
	_bins = SpinnerMath.target_bins(config, reputation)
	%Odds.text = (
		"Sign: %s%% | No Deal: %s%%" % [_bins / 100.0, (SpinnerMath.BIN_COUNT - _bins) / 100.0]
	)
	_draw_wheel_at(0.0)


func set_offer_available(available: bool) -> void:
	%Spin.disabled = not available or _drawn_bin >= 0
	if _drawn_bin < 0:
		%Outcome.text = "Leona Valli"


func _draw() -> void:
	if _wheel != null:
		draw_texture(_wheel, WHEEL_ORIGIN)
		draw_rect(Rect2(104, 52, 8, 1), Color.WHITE)


func _draw_wheel_at(landed: float) -> void:
	var diameter: int = _image.get_width()
	var sweep: float = SpinnerMath.section_degrees(_bins)
	for y: int in diameter:
		for x: int in diameter:
			var pixel: Vector2 = Vector2(x - WHEEL_RADIUS, y - WHEEL_RADIUS)
			if pixel.length_squared() <= WHEEL_RADIUS * WHEEL_RADIUS:
				var degrees: float = fposmod(rad_to_deg(pixel.angle()) + landed, 360.0)
				_image.set_pixel(x, y, config.target_color if degrees < sweep else MISS_COLOR)
	_wheel.update(_image)
	queue_redraw()


func _on_spin_pressed() -> void:
	if config == null or %Spin.disabled or _drawn_bin >= 0:
		return
	_drawn_bin = _rng.randi_range(0, SpinnerMath.BIN_COUNT - 1)
	%Spin.disabled = true
	spinning = true
	%Outcome.text = "Spinning..."
	persuasion_resolved.emit(SpinnerMath.succeeds(_drawn_bin, _bins))
	AudioManager.play_spinner_release()
	var end_degrees: float = SpinnerMath.spin_end_degrees(_drawn_bin, SPIN_TURNS)
	var animation: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animation.tween_method(_advance_spin, 0.0, end_degrees, SPIN_SECONDS)
	animation.tween_callback(_finish_spin.bind(end_degrees))


func _advance_spin(degrees: float) -> void:
	var sweep: float = SpinnerMath.section_degrees(_bins)
	var crossed_seam: bool = floori(degrees / 360.0) > floori(_spin_angle / 360.0)
	var crossed_sign_edge: bool = (
		floori((degrees - sweep) / 360.0) > floori((_spin_angle - sweep) / 360.0)
	)
	if crossed_seam or crossed_sign_edge:
		AudioManager.play_spinner_tick()
	_spin_angle = degrees
	_draw_wheel_at(degrees)


func _finish_spin(end_degrees: float) -> void:
	spinning = false
	var stopped_bin: int = SpinnerMath.bin_at_pointer(end_degrees)
	var success: bool = SpinnerMath.succeeds(stopped_bin, _bins)
	%Outcome.text = "Sign" if success else "No Deal"
	AudioManager.play_spinner_result(success)
	persuasion_finished.emit(success)
