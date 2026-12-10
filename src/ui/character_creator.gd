class_name CharacterCreator
extends Node

signal draft_changed(appearance: CharacterAppearance)
signal confirmed(appearance: CharacterAppearance)

const PANEL_BG: Color = Color(0.105882, 0.133333, 0.188235, 1.0)
const BORDER_IDLE: Color = Color(0.345098, 0.403922, 0.478431, 1.0)
const BORDER_ACTIVE: Color = Color(0.956863, 0.768627, 0.415686, 1.0)
const TEXT_LIGHT: Color = Color(0.890196, 0.909804, 0.909804, 1.0)
const BUTTON_BG: Color = Color(0.164706, 0.203922, 0.262745, 1.0)
const MARGIN_COAT: ItemDef = preload("res://data/clothes/margin_coat_item.tres")

const OPTION_SPECS: Array[Dictionary] = [
	{"field": &"body_type", "label": "BODY"},
	{"field": &"skin_tone", "label": "SKIN"},
	{"field": &"head_id", "label": "HAIR / HEAD"},
	{"field": &"face_preset", "label": "FACE"},
	{"field": &"outerwear_id", "label": "OUTERWEAR"},
	{"field": &"legs_id", "label": "LEGS"},
	{"field": &"footwear_id", "label": "FOOTWEAR"},
	{"field": &"palette_id", "label": "PALETTE"},
]

@export var catalog: AppearanceCatalog = preload("res://data/character/appearance_catalog.tres")
@export var auto_route: bool = true

var _draft: CharacterAppearance
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _value_labels: Dictionary[StringName, Label] = {}
var _prev_buttons: Dictionary[StringName, Button] = {}
var _next_buttons: Dictionary[StringName, Button] = {}

@onready var _option_rows: VBoxContainer = %OptionRows
@onready var _skin_swatches: HBoxContainer = %SkinSwatches
@onready var _palette_swatches: HBoxContainer = %PaletteSwatches
@onready var _summary_label: Label = %SummaryLabel
@onready var _preview_mount: Control = %PreviewMount
@onready var _preview_character: ModularCharacter = %PreviewCharacter
@onready var _back_button: Button = %BackButton
@onready var _randomize_button: Button = %RandomizeButton
@onready var _confirm_button: Button = %ConfirmButton


func _ready() -> void:
	_rng.randomize()
	if not GameState.owned_items.has(MARGIN_COAT.item_id):
		var available: Array[AppearanceOptionDef] = catalog.outerwear_options.filter(
			func(option: AppearanceOptionDef) -> bool:
				return option == null or option.option_id != MARGIN_COAT.item_id
		)
		catalog = catalog.duplicate() as AppearanceCatalog
		catalog.outerwear_options = available
	_draft = catalog.sanitize(GameState.appearance)
	_build_option_rows()
	_style_action_buttons()
	_refresh_ui()
	_confirm_button.grab_focus()


func get_draft() -> CharacterAppearance:
	return _draft.duplicate_appearance()


func get_preview_mount() -> Control:
	return _preview_mount


func step_option(field: StringName, step: int) -> void:
	var current_id: String = String(_draft.get(field))
	var next_id: String = catalog.cycle_id(field, current_id, step)
	_draft.set(field, next_id)
	_refresh_ui()
	draft_changed.emit(_draft.duplicate_appearance())


func randomize_draft(rng: RandomNumberGenerator = null) -> void:
	var source_rng: RandomNumberGenerator = rng if rng != null else _rng
	_draft = catalog.randomize_appearance(source_rng)
	_refresh_ui()
	draft_changed.emit(_draft.duplicate_appearance())


func confirm(save_path: String = SaveManager.PATH) -> void:
	GameState.set_appearance(_draft)
	var error: Error = SaveManager.save_to_path(save_path)
	if error != OK:
		push_warning("Could not save character appearance: %s" % error_string(error))
	confirmed.emit(GameState.appearance.duplicate_appearance())
	if auto_route:
		SceneRouter.show_hub()


func _build_option_rows() -> void:
	var idle_style: StyleBoxFlat = _make_button_style(BORDER_IDLE)
	var active_style: StyleBoxFlat = _make_button_style(BORDER_ACTIVE)
	for spec: Dictionary in OPTION_SPECS:
		var field: StringName = spec.field
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)

		var title: Label = Label.new()
		title.text = String(spec.label)
		title.custom_minimum_size = Vector2(96, 24)
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.add_theme_color_override("font_color", TEXT_LIGHT)
		row.add_child(title)

		var prev_btn: Button = _create_step_button("<", idle_style, active_style)
		prev_btn.pressed.connect(step_option.bind(field, -1))
		row.add_child(prev_btn)
		_prev_buttons[field] = prev_btn

		var value_label: Label = Label.new()
		value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value_label.custom_minimum_size = Vector2(140, 24)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value_label.add_theme_color_override("font_color", TEXT_LIGHT)
		row.add_child(value_label)
		_value_labels[field] = value_label

		var next_btn: Button = _create_step_button(">", idle_style, active_style)
		next_btn.pressed.connect(step_option.bind(field, 1))
		row.add_child(next_btn)
		_next_buttons[field] = next_btn

		_option_rows.add_child(row)


func _create_step_button(
	label: String, idle_style: StyleBoxFlat, active_style: StyleBoxFlat
) -> Button:
	var button: Button = Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(28, 24)
	_apply_button_styles(button, idle_style, active_style)
	return button


func _style_action_buttons() -> void:
	var idle_style: StyleBoxFlat = _make_button_style(BORDER_IDLE)
	var active_style: StyleBoxFlat = _make_button_style(BORDER_ACTIVE)
	for button: Button in [_back_button, _randomize_button, _confirm_button]:
		_apply_button_styles(button, idle_style, active_style)


func _apply_button_styles(
	button: Button, idle_style: StyleBoxFlat, active_style: StyleBoxFlat
) -> void:
	button.add_theme_stylebox_override("normal", idle_style)
	button.add_theme_stylebox_override("hover", active_style)
	button.add_theme_stylebox_override("focus", active_style)
	button.add_theme_stylebox_override("pressed", active_style)
	button.add_theme_color_override("font_color", TEXT_LIGHT)
	button.add_theme_color_override("font_hover_color", BORDER_ACTIVE)
	button.add_theme_color_override("font_focus_color", BORDER_ACTIVE)


func _make_button_style(border_color: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = BUTTON_BG
	box.border_color = border_color
	box.set_border_width_all(1)
	box.content_margin_left = 6
	box.content_margin_right = 6
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box


func _refresh_ui() -> void:
	_preview_character.apply_appearance(_draft)
	for field: StringName in CharacterAppearance.FIELDS:
		if _value_labels.has(field):
			var id: String = String(_draft.get(field))
			_value_labels[field].text = catalog.display_name_for(field, id)
	_update_swatches(_skin_swatches, catalog.find_ramp(&"skin_tone", _draft.skin_tone))
	_update_swatches(_palette_swatches, catalog.find_ramp(&"palette_id", _draft.palette_id))
	var hidden: Array[StringName] = catalog.hidden_base_parts(_draft)
	var hidden_names: PackedStringArray = PackedStringArray()
	for part: StringName in hidden:
		hidden_names.append(String(part))
	var hidden_text: String = ", ".join(hidden_names) if not hidden_names.is_empty() else "none"
	_summary_label.tooltip_text = "HIDES: %s" % hidden_text
	_summary_label.mouse_filter = Control.MOUSE_FILTER_PASS


func _update_swatches(container: HBoxContainer, ramp: PaletteRampDef) -> void:
	if ramp == null:
		return
	var colors: Array[Color] = [
		ramp.shadow_color,
		ramp.mid_color,
		ramp.light_color,
		ramp.accent_color,
	]
	for index: int in range(mini(container.get_child_count(), colors.size())):
		var rect: ColorRect = container.get_child(index) as ColorRect
		if rect != null:
			rect.color = colors[index]


func _on_back_pressed() -> void:
	if auto_route:
		SceneRouter.show_menu()


func _on_randomize_pressed() -> void:
	randomize_draft()


func _on_confirm_pressed() -> void:
	confirm()
