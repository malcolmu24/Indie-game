class_name DungeonHUD
extends Control

const INK: Color = Color("#10131a")
const PANEL: Color = Color("#1b2230")
const EDGE: Color = Color("#58677a")
const TEXT: Color = Color("#e3e8e8")
const HEALTH: Color = Color("#af4246")
const DAMAGE: Color = Color("#f1826d")
const TONIC: Color = Color("#81cfce")

@export var health: HealthComponent

var reduced_effects: bool = false
var _current: int = 0
var _maximum: int = 1
var _trail: float = 0.0
var _tonics: int = -1
var _pulse: float = 0.0

@onready var _health_text: Label = %HealthText
@onready var _tonic_count: Label = %TonicCount
@onready var _outcome: Label = %Outcome


func _ready() -> void:
	if health != null:
		bind_health(health)


func bind_health(component: HealthComponent) -> void:
	if health != null and health.changed.is_connected(show_health):
		health.changed.disconnect(show_health)
	health = component
	health.changed.connect(show_health)
	show_health(health.current, health.maximum)


func show_health(current: int, maximum: int) -> void:
	if current >= _current or maximum != _maximum:
		_trail = float(current)
	else:
		_trail = maxf(_trail, float(_current))
	_current = current
	_maximum = maximum
	_health_text.text = "%d / %d HP" % [current, maximum]
	queue_redraw()


func show_items(tonics: int) -> void:
	if _tonics >= 0 and _tonics != tonics:
		_pulse = 0.24
	_tonics = tonics
	_tonic_count.text = "x%d" % tonics
	queue_redraw()


func show_outcome(survived: bool) -> void:
	_outcome.text = (
		"EXTRACTED  /  RETURNING TO MARKET" if survived else "RUN LOST  /  NO REWARDS BANKED"
	)
	_outcome.show()


func _process(delta: float) -> void:
	if _trail > _current or _pulse > 0.0:
		_trail = move_toward(_trail, float(_current), _maximum * delta * 3.0)
		_pulse = maxf(_pulse - delta, 0.0)
		queue_redraw()


func _draw() -> void:
	var origin: Vector2 = Vector2(218, 315)
	var frame: Rect2 = Rect2(origin, Vector2(204, 33))
	draw_rect(Rect2(origin + Vector2(0, 2), frame.size), INK)
	draw_rect(frame, EDGE)
	draw_rect(frame.grow(-1), PANEL)
	draw_rect(Rect2(origin + Vector2(151, 1), Vector2(1, 31)), EDGE)
	draw_rect(Rect2(origin + Vector2(8, 19), Vector2(136, 8)), INK)
	var trail_width: int = floori(132.0 * _trail / _maximum)
	var hp_width: int = floori(132.0 * _current / _maximum)
	if not reduced_effects and trail_width > hp_width:
		draw_rect(Rect2(origin + Vector2(10, 21), Vector2(trail_width, 4)), DAMAGE)
	draw_rect(Rect2(origin + Vector2(10, 21), Vector2(hp_width, 4)), HEALTH)
	var icon: Vector2 = origin + Vector2(160, 8)
	var tint: Color = TONIC if _tonics > 0 else EDGE
	if _pulse > 0.0 and not reduced_effects:
		var slot: Rect2 = Rect2(origin + Vector2(152, 1), Vector2(51, 31))
		draw_rect(slot, TONIC)
		draw_rect(slot.grow(-1), PANEL)
	draw_rect(Rect2(icon + Vector2(2, 0), Vector2(5, 2)), TEXT)
	draw_rect(Rect2(icon + Vector2(3, 2), Vector2(3, 3)), tint)
	draw_rect(Rect2(icon + Vector2(1, 5), Vector2(7, 7)), tint)
	draw_rect(Rect2(icon + Vector2(0, 7), Vector2(9, 4)), tint)
	draw_rect(Rect2(icon + Vector2(2, 6), Vector2(1, 3)), PANEL)
