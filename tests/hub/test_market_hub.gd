extends GdUnitTestSuite

const HUB_SCENE: PackedScene = preload("res://scenes/Hub.tscn")
const INTERACTIVE: Array[String] = ["CanalGate", "CoatShop", "KilnOffice"]
const MAP_POINTS: Dictionary[String, Vector2] = {
	"CanalGate": Vector2(160, 30),
	"KilnOffice": Vector2(82, 203),
	"CoatShop": Vector2(108, 193),
}
const DESK_SPAWN: Vector2 = Vector2(160, 116)
const GATE_RETURN: Vector2 = Vector2(160, 36)
const MAP_TOLERANCE: float = 3.0
const SHORT_WALK: float = 30.0
const DISTRICTS: int = 5


func test_player_starts_at_the_desk_and_returns_at_canal_gate() -> void:
	var fresh: MarketHub = _make("")
	assert_float(_map(fresh.get_node("%Player")).distance_to(DESK_SPAWN)).is_less(0.1)
	var returning: MarketHub = _make("Extracted")
	assert_float(_map(returning.get_node("%Player")).distance_to(GATE_RETURN)).is_less(0.1)


func test_only_canal_gate_and_glassworks_fronts_are_interactive() -> void:
	var hub: MarketHub = _make("")
	var names: Array[String] = []
	for node: Node in hub.find_children("*", "Area3D"):
		if node is Interactable:
			names.append(String(node.name))
	names.sort()
	assert_array(names).is_equal(INTERACTIVE)
	for front: String in MAP_POINTS:
		var point: Vector2 = _map(hub.get_node("%" + front))
		assert_float(point.distance_to(MAP_POINTS[front])).is_less(MAP_TOLERANCE)
	var office: Vector2 = _map(hub.get_node("%KilnOffice"))
	assert_float(office.distance_to(_map(hub.get_node("%CoatShop")))).is_less(SHORT_WALK)
	assert_int(hub.get_node("%Districts").get_child_count()).is_equal(DISTRICTS)


func test_canal_gate_needs_the_player_in_range_and_requests_one_run() -> void:
	var hub: MarketHub = _make("")
	hub.auto_route = false
	var seeds: Array[int] = []
	hub.dungeon_requested.connect(seeds.append)
	var gate: PlayerInteractable = hub.get_node("%CanalGate") as PlayerInteractable
	var prompt: Node3D = gate.get_node("Prompt") as Node3D
	_press(gate)
	assert_array(seeds).is_empty()
	assert_bool(prompt.visible).is_false()
	await _walk_to(hub, gate)
	assert_bool(gate.player_in_range()).is_true()
	assert_bool(prompt.visible).is_true()
	_press(gate)
	_press(gate)
	assert_int(seeds.size()).is_equal(1)


func test_window_input_reaches_the_gate_inside_the_world_viewport() -> void:
	var hub: MarketHub = _make("")
	hub.auto_route = false
	var seeds: Array[int] = []
	hub.dungeon_requested.connect(seeds.append)
	await _walk_to(hub, hub.get_node("%CanalGate"))
	var event: InputEventAction = InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	get_viewport().push_input(event)
	assert_int(seeds.size()).is_equal(1)


func test_seed_field_keeps_digits_and_releases_focus_at_the_gate() -> void:
	var hub: MarketHub = _make("")
	hub.auto_route = false
	var seeds: Array[int] = []
	hub.dungeon_requested.connect(seeds.append)
	var field: LineEdit = hub.get_node("%SeedInput") as LineEdit
	field.grab_focus()
	field.text_changed.emit("12wasd3")
	assert_str(field.text).is_equal("123")
	var gate: PlayerInteractable = hub.get_node("%CanalGate") as PlayerInteractable
	await _walk_to(hub, gate)
	assert_bool(field.has_focus()).is_false()
	_press(gate)
	assert_array(seeds).is_equal([123])


func test_glassworks_fronts_emit_their_hooks() -> void:
	var hub: MarketHub = _make("")
	var opened: Array[String] = []
	hub.kiln_office_opened.connect(func() -> void: opened.append("office"))
	hub.coat_shop_opened.connect(func() -> void: opened.append("shop"))
	var office: PlayerInteractable = hub.get_node("%KilnOffice") as PlayerInteractable
	await _walk_to(hub, office)
	_press(office)
	assert_bool((hub.get_node("%PersuasionSpinner") as Control).visible).is_true()
	assert_str((hub.get_node("%Status") as Label).text).contains("Leona Valli")
	var shop: PlayerInteractable = hub.get_node("%CoatShop") as PlayerInteractable
	await _walk_to(hub, shop)
	_press(office)
	_press(shop)
	assert_array(opened).is_equal(["office", "shop"])


func _make(recap: String) -> MarketHub:
	var hub: MarketHub = auto_free(HUB_SCENE.instantiate()) as MarketHub
	hub.run_recap = recap
	add_child(hub)
	return hub


func _walk_to(hub: MarketHub, front: Node3D) -> void:
	(hub.get_node("%Player") as Node3D).global_position = front.global_position
	for frame: int in range(4):
		await get_tree().physics_frame


func _map(node: Node) -> Vector2:
	var point: Vector3 = (node as Node3D).global_position
	return Vector2(point.x, -point.z)


func _press(front: PlayerInteractable) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	front._unhandled_input(event)
