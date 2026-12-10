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


func before_test() -> void:
	GameState.reset_state()
	GameState.active_fixture_id = &"hub_test"


func after_test() -> void:
	GameState.reset_state()
	GameState.set_appearance(GameState.APPEARANCE_CATALOG.default_appearance())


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
	assert_int(hub.get_node("Districts").get_child_count()).is_equal(DISTRICTS)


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
	assert_bool(office.prompt.visible).is_false()
	assert_str((hub.get_node("%Status") as Label).text).contains("Leona Valli")
	var shop: PlayerInteractable = hub.get_node("%CoatShop") as PlayerInteractable
	await _walk_to(hub, shop)
	assert_bool((hub.get_node("%PersuasionSpinner") as Control).visible).is_false()
	_press(office)
	_press(shop)
	assert_array(opened).is_equal(["office", "shop"])


func test_space_activates_focused_office_button_instead_of_dodging() -> void:
	GameState.add_xp(40)
	var hub: MarketHub = _make("")
	var office: PlayerInteractable = hub.get_node("%KilnOffice")
	var player: Player = hub.get_node("%Player")
	var dodges: Array[bool] = []
	player.dodge_cooldown_changed.connect(dodges.append)
	await _walk_to(hub, office)
	_press(office)
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = KEY_SPACE
		event.physical_keycode = KEY_SPACE
		event.pressed = pressed
		get_viewport().push_input(event)
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_object(GameState.active_contract).is_same(MarketHub.LEONA_CLEAR)
	assert_array(dodges).is_empty()


func test_canal_gate_fades_without_collapsing_the_camera_arm() -> void:
	var hub: MarketHub = _make("Extracted")
	var player: Player = hub.get_node("%Player")
	var gate: MeshInstance3D = hub.get_node("CanalGateArch/Gate/Mesh")
	var arm: SpringArm3D = player.get_node("CameraOrbit/Pitch/SpringArm3D")
	player.global_position = Vector3(160, 0, -31.25)
	for frame: int in range(8):
		await get_tree().physics_frame
	assert_float(arm.get_hit_length()).is_equal_approx(arm.spring_length, 0.001)
	assert_float(gate.transparency).is_greater(0.5)


func test_cancelling_clear_before_canal_gate_starts_a_free_hunt_without_penalty() -> void:
	var previous_mount: Node = SceneRouter._mount
	var previous_scene: Node = SceneRouter._current
	var mount: Node = auto_free(Node.new())
	add_child(mount)
	SceneRouter._mount = mount
	SceneRouter._current = null
	GameState.add_xp(40)
	GameState.change_reputation(&"margin_office", 20)
	SceneRouter.show_hub()
	var hub: MarketHub = SceneRouter._current
	var office: PlayerInteractable = hub.get_node("%KilnOffice")
	var cancel: Button = hub.get_node("%CancelClear")
	await _walk_to(hub, office)
	_press(office)
	assert_bool(cancel.visible).is_false()
	hub.get_node("%AcceptClear").pressed.emit()
	assert_bool(cancel.visible and not cancel.disabled and cancel.has_focus()).is_true()
	cancel.pressed.emit()
	assert_bool(cancel.visible).is_false()
	assert_bool(hub.get_node("%AcceptClear").has_focus()).is_true()

	var gate: PlayerInteractable = hub.get_node("%CanalGate")
	await _walk_to(hub, gate)
	_press(gate)
	var dungeon: Dungeon = SceneRouter._current
	assert_object(dungeon._config.contract).is_null()
	var recap: String = SceneRouter.settle_run(dungeon._config, RunResult.new())
	assert_str(recap).not_contains("Clear failed")
	assert_int(GameState.reputation_for(&"margin_office")).is_equal(20)
	SceneRouter._mount = previous_mount
	SceneRouter._current = previous_scene


func test_two_clears_and_a_missed_spin_still_unlock_the_end_card() -> void:
	var hub: MarketHub = _make("")
	var office: PlayerInteractable = hub.get_node("%KilnOffice")
	var accept: Button = hub.get_node("%AcceptClear")
	var spinner: PersuasionSpinner = hub.get_node("%PersuasionSpinner")
	var spin: Button = spinner.get_node("Spin")
	var end_card: Control = hub.get_node("%DemoEnd")
	await _walk_to(hub, office)
	_press(office)
	assert_bool(accept.disabled).is_true()
	assert_bool(spin.disabled).is_true()
	spin.pressed.emit()
	assert_bool(spinner.spinning).is_false()
	assert_str(hub.get_node("%Status").text).contains("No fresh proof")

	_settle_extraction()
	for clear_index: int in range(2):
		_press(office)
		assert_bool(accept.disabled).is_false()
		assert_bool(accept.has_focus()).is_true()
		accept.pressed.emit()
		assert_object(GameState.active_contract).is_same(MarketHub.LEONA_CLEAR)
		assert_bool(accept.disabled).is_true()
		assert_bool(spin.has_focus()).is_equal(clear_index == 1)
		_settle_extraction()
	assert_int(GameState.rank()).is_equal(3)

	_press(office)
	assert_bool(spin.disabled).is_false()
	var odds: int = SpinnerMath.target_bins(
		spinner.config, GameState.reputation_for(&"margin_office")
	)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	var miss_state: int = rng.state
	while rng.randi_range(0, SpinnerMath.BIN_COUNT - 1) < odds:
		miss_state = rng.state
	spinner._rng.state = miss_state
	spin.pressed.emit()
	assert_int(GameState.fresh_proof_for(&"margin_office")).is_equal(0)
	assert_bool(GameState.negotiation_resolved).is_true()
	assert_bool(spin.disabled).is_true()
	assert_int(GameState.gold).is_equal(185)
	assert_bool(hub.get_node("%TradeNotice").visible).is_false()

	var shop: PlayerInteractable = hub.get_node("%CoatShop")
	await _walk_to(hub, shop)
	_press(shop)
	var buy: Button = hub.get_node("%BuyCoat")
	assert_bool(buy.disabled).is_false()
	assert_bool(buy.has_focus()).is_true()
	buy.pressed.emit()
	assert_bool(buy.has_focus()).is_false()
	buy.pressed.emit()
	assert_int(GameState.gold).is_equal(120)
	assert_str(GameState.appearance.outerwear_id).is_equal(MarketHub.MARGIN_COAT.item_id)
	await spinner.persuasion_finished
	assert_bool(end_card.visible).is_true()
	assert_str(hub.get_node("%DemoRecap").text).contains("No Deal")
	hub.get_node("%ContinueFreePlay").pressed.emit()
	assert_bool(end_card.visible).is_false()


func test_winning_the_spin_posts_the_transferred_license() -> void:
	GameState.change_reputation(&"margin_office", 20)
	GameState.grant_fresh_proof(&"margin_office")
	var hub: MarketHub = _make("")
	var office: PlayerInteractable = hub.get_node("%KilnOffice")
	var notice: Label3D = hub.get_node("%TradeNotice")
	var spinner: PersuasionSpinner = hub.get_node("%PersuasionSpinner")
	await _walk_to(hub, office)
	_press(office)
	assert_bool(notice.visible).is_false()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	var win_state: int = rng.state
	while rng.randi_range(0, SpinnerMath.BIN_COUNT - 1) >= spinner._bins:
		win_state = rng.state
	spinner._rng.state = win_state
	spinner.get_node("%Spin").pressed.emit()
	assert_bool(GameState.leona_deal_signed).is_true()
	assert_int(GameState.gold).is_equal(40)
	await spinner.persuasion_finished
	assert_bool(notice.visible).is_true()
	assert_str(notice.text).contains("Neon signage and shop lamps")
	assert_bool(_make("").get_node("%TradeNotice").visible).is_true()


func _settle_extraction() -> void:
	var config: RunConfig = RunConfig.new()
	config.dungeon = MarketHub.DEMO_DUNGEON
	config.contract = GameState.active_contract
	var result: RunResult = RunResult.new()
	result.survived = true
	result.kills = 4
	result.completed_contract = config.contract
	SceneRouter.settle_run(config, result)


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
