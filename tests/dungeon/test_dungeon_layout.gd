extends GdUnitTestSuite

const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const DEFINITION: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")
const BRUTE: MobDef = preload("res://data/mobs/brute.tres")
const RUN_SEED: int = 4242
const MIN_DOORWAY_CLEARANCE: float = 3.0
const NAVMESH_SNAP: float = 0.5
const SPAWN_TOLERANCE: float = 1.0
const MAX_SIGN_HEIGHT: float = 2.2
const ROUTE: Array[Vector3] = [
	Vector3(0, 0, 4.5),
	Vector3(0, 0, 0.5),
	Vector3(0, 0, -10),
	Vector3(0, 0, -19.5),
	Vector3(0, 0, -24)
]


func test_room_kits_match_the_dungeon_definition() -> void:
	var dungeon: Dungeon = _make(null)
	var doorways: Array[Vector3] = []
	for node: Node in dungeon.get_node("Level").get_children():
		if node.name.begins_with("Door"):
			doorways.append((node as Node3D).global_position)
	assert_int(doorways.size()).is_equal(4)
	var ids: Array[int] = []
	for room: EncounterRoom in _rooms(dungeon):
		ids.append(room.room_id)
		assert_int(room.anchors.size()).is_equal(DEFINITION.mobs_per_room)
		for anchor: Marker3D in room.anchors:
			var point: Vector3 = anchor.global_position
			assert_bool(room.chase_bounds.has_point(Vector2(point.x, point.z))).is_true()
			for doorway: Vector3 in doorways:
				assert_float(point.distance_to(doorway)).is_greater_equal(MIN_DOORWAY_CLEARANCE)
	ids.sort()
	assert_array(ids).is_equal(DungeonGenerator.rooms_for(DEFINITION))


func test_baked_navmesh_reaches_every_anchor_and_the_extraction_door() -> void:
	var dungeon: Dungeon = _make(null)
	var level: NavigationRegion3D = dungeon.get_node("Level") as NavigationRegion3D
	assert_int(level.navigation_mesh.get_polygon_count()).is_greater(0)
	var map: RID = level.get_navigation_map()
	var extraction: Vector3 = (dungeon.get_node("Extraction") as Node3D).global_position
	for frame: int in range(30):
		await get_tree().physics_frame
		var probe: Vector3 = NavigationServer3D.map_get_closest_point(map, extraction)
		if (probe - extraction).slide(Vector3.UP).length() < NAVMESH_SNAP:
			break
	var start: Vector3 = NavigationServer3D.map_get_closest_point(
		map, (dungeon.get_node("Player") as Node3D).global_position
	)
	var targets: Array[Vector3] = [extraction]
	for room: EncounterRoom in _rooms(dungeon):
		for anchor: Marker3D in room.anchors:
			targets.append(anchor.global_position)
	for target: Vector3 in targets:
		var end: Vector3 = NavigationServer3D.map_get_closest_point(map, target)
		assert_float((end - target).slide(Vector3.UP).length()).is_less(NAVMESH_SNAP)
		var path: PackedVector3Array = NavigationServer3D.map_get_path(map, start, end, true)
		assert_bool(path.is_empty()).is_false()
		if not path.is_empty():
			assert_float(path[path.size() - 1].distance_to(end)).is_less(0.1)


func test_mobs_path_around_room_cover_to_the_player() -> void:
	var dungeon: Dungeon = _make(null)
	var room: EncounterRoom = dungeon.get_node("%Rooms/Room1") as EncounterRoom
	var cover: Node3D = room.get_node("Cover1") as Node3D
	var player: Player = dungeon.get_node("Player") as Player
	player.global_position = cover.global_position + Vector3(0, -cover.global_position.y, 2.5)
	var mob: Mob = BRUTE.scene.instantiate() as Mob
	mob.definition = BRUTE
	mob.position = cover.global_position + Vector3(0, -cover.global_position.y, -2.0)
	mob.chase_bounds = room.chase_bounds
	dungeon.get_node("Mobs").add_child(mob)
	for frame: int in range(4):
		await get_tree().physics_frame
	mob.target = player
	for frame: int in range(150):
		await get_tree().physics_frame
	var gap: float = (player.global_position - mob.global_position).slide(Vector3.UP).length()
	assert_float(gap).is_less(BRUTE.attack_reach + 0.5)


func test_room_one_spawns_the_same_unbiased_roll_with_or_without_a_contract() -> void:
	await _check_room_one_entry(null)
	await _check_room_one_entry(CLEAR)


func _check_room_one_entry(contract: ContractDef) -> void:
	var dungeon: Dungeon = _make(contract)
	var room: EncounterRoom = dungeon.get_node("%Rooms/Room1") as EncounterRoom
	var expected: Array[MobDef] = MobSpawner.new().enter_room(
		RUN_SEED, room.room_id, DEFINITION.spawn_table, DEFINITION.mobs_per_room
	)
	var gate: StaticBody3D = dungeon.get_node("EntranceGate") as StaticBody3D
	assert_bool(gate.visible).is_false()
	(dungeon.get_node("Player") as Node3D).global_position = room.global_position
	for frame: int in range(4):
		await get_tree().physics_frame
	var mobs: Array[Node] = dungeon.get_node("Mobs").get_children()
	assert_int(mobs.size()).is_equal(expected.size())
	for slot: int in mobs.size():
		var mob: Mob = mobs[slot] as Mob
		assert_object(mob.definition).is_same(expected[slot])
		var anchor: Vector3 = room.anchors[slot].global_position
		assert_float(mob.global_position.distance_to(anchor)).is_less(SPAWN_TOLERANCE)
	assert_bool(gate.visible).is_true()
	assert_bool((gate.get_node("EntranceGateShape") as CollisionShape3D).disabled).is_false()
	dungeon.queue_free()
	await get_tree().process_frame


func test_route_signs_stay_low_and_clear_of_the_run_panel() -> void:
	var dungeon: Dungeon = _make(null)
	var signs: Array[Node] = dungeon.find_children("*", "Label3D", true, false)
	assert_int(signs.size()).is_greater_equal(5)
	for sign: Label3D in signs:
		assert_int(sign.billboard).is_equal(BaseMaterial3D.BILLBOARD_DISABLED)
		assert_float(sign.global_position.y).is_less_equal(MAX_SIGN_HEIGHT)
	var panel: Control = dungeon.get_node("UI/RunPanel") as Control
	var style: StyleBoxFlat = panel.get_theme_stylebox(&"panel") as StyleBoxFlat
	assert_float(style.bg_color.a).is_greater(0.7)
	var player: Node3D = dungeon.get_node("%Player") as Node3D
	for point: Vector3 in ROUTE:
		player.global_position = point
		for frame: int in range(4):
			await get_tree().physics_frame
		var xform: Transform2D = panel.get_global_transform_with_canvas()
		var panel_rect := Rect2(xform.origin, panel.size * xform.get_scale())
		for sign: Label3D in signs:
			var rect: Rect2 = _visible_screen_rect(sign, dungeon.get_viewport().get_camera_3d())
			(
				assert_bool(rect.intersects(panel_rect))
				. override_failure_message("%s overlaps the run panel from %s" % [sign.name, point])
				. is_false()
			)


func _visible_screen_rect(sign: Label3D, camera: Camera3D) -> Rect2:
	var center: Vector3 = sign.global_position
	if camera.is_position_behind(center) or not camera.is_position_in_frustum(center):
		return Rect2()
	var eye: Vector3 = camera.global_position
	var ray := PhysicsRayQueryParameters3D.create(eye, center.lerp(eye, 0.02))
	if not sign.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		return Rect2()
	var box: AABB = sign.global_transform * sign.get_aabb()
	var rect := Rect2(camera.unproject_position(box.position), Vector2.ZERO)
	for corner: int in range(8):
		rect = rect.expand(camera.unproject_position(box.get_endpoint(corner)))
	return rect


func _make(contract: ContractDef) -> Dungeon:
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	var config: RunConfig = RunConfig.new()
	config.dungeon = DEFINITION
	config.seed = RUN_SEED
	config.contract = contract
	dungeon.configure(config)
	add_child(dungeon)
	return dungeon


func _rooms(dungeon: Dungeon) -> Array[EncounterRoom]:
	var rooms: Array[EncounterRoom] = []
	for room: EncounterRoom in dungeon.get_node("%Rooms").get_children():
		rooms.append(room)
	return rooms
