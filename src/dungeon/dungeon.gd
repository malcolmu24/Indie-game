class_name Dungeon
extends Node3D

signal run_finished(result: RunResult)

const OUTCOME_HOLD: float = 0.8

var _config: RunConfig
var _spawner: MobSpawner = MobSpawner.new()
var _tracker: ContractTracker = ContractTracker.new()
var _kills: int = 0
var _finished: bool = false
var _room_ids: Array[int] = []
var _remaining: Dictionary[int, int] = {}
var _cleared_rooms: int = 0
var _entrance_cleared: bool = false
var _extraction_in_range: bool = false

@onready var _status: Label = %Status
@onready var _mobs: Node3D = %Mobs
@onready var _player: Player = %Player
@onready var _hud: DungeonHUD = %HUD
@onready var _feedback: CombatFeedback = %CombatFeedback
@onready var _exit: Interactable = %Extraction
@onready var _gate: StaticBody3D = %JunctionGate
@onready var _entrance_gate: StaticBody3D = %EntranceGate
@onready var _entrance_gate_shape: CollisionShape3D = %EntranceGateShape


func configure(config: RunConfig) -> void:
	_config = config
	_tracker.definition = config.contract


func _ready() -> void:
	_feedback.camera = (%PixelViewport as PixelViewport).world.get_camera_3d()
	if _config != null:
		_room_ids = DungeonGenerator.rooms_for(_config.dungeon)
		for room: EncounterRoom in %Rooms.get_children():
			room.body_entered.connect(_on_room_entered.bind(room))
	_hud.bind_health(_player.health)
	_player.tonics_changed.connect(_hud.show_items)
	_hud.show_items(1)
	_player.sword.swung.connect(_on_swing)
	_player.sword.hit_confirmed.connect(_on_hit)
	_player.health.depleted.connect(_on_player_depleted)
	_exit.interacted.connect(_on_extraction_interacted)
	_exit.body_entered.connect(_on_extraction_overlap.bind(true))
	_exit.body_exited.connect(_on_extraction_overlap.bind(false))
	_update_status()


func run_seed() -> int:
	return _config.seed if _config != null else 0


func enter_room(room_id: int) -> Array[MobDef]:
	return _spawner.enter_room(
		_config.seed, room_id, _config.dungeon.spawn_table, _config.dungeon.mobs_per_room
	)


func finish(survived: bool) -> void:
	if _finished or _config == null:
		return
	if survived != (_player.health.current > 0):
		return
	if survived and (not _entrance_cleared or not _extraction_in_range):
		return
	_finished = true
	var result: RunResult = RunResult.new()
	result.survived = survived
	result.kills = _kills if survived else 0
	if _tracker.completed(survived):
		result.completed_contract = _tracker.definition
	_player.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	_mobs.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	_hud.show_outcome(survived)
	_feedback.clear()
	if survived:
		_feedback.play(CombatFeedback.Kind.EXIT, _exit.global_position + Vector3.UP * 0.1)
	EventBus.dungeon_exited.emit(survived)
	run_finished.emit(result)


func _on_swing(at: Vector3, direction: Vector3) -> void:
	if not _finished:
		_feedback.play(CombatFeedback.Kind.SWING, at, direction)


func _on_hit(at: Vector3, direction: Vector3, amount: int, lethal: bool) -> void:
	if not _finished:
		_feedback.play(CombatFeedback.Kind.HIT, at, direction, amount)
		_player.pause_hit_animation()
		if lethal:
			_feedback.play(CombatFeedback.Kind.DEATH, at)


func _on_reduced_effects_toggled(enabled: bool) -> void:
	_feedback.reduced_effects = enabled
	_hud.reduced_effects = enabled
	_hud.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _config == null or _finished or not event.is_action_pressed(&"interact"):
		return
	if _player.health.current == 0:
		finish(false)
	elif _entrance_cleared and _extraction_in_range:
		_exit.interact(_player)
	else:
		return
	get_viewport().set_input_as_handled()


func _on_extraction_interacted(actor: Node3D) -> void:
	if actor == _player and _entrance_cleared and _extraction_in_range:
		finish(true)


func _on_extraction_overlap(body: Node3D, in_range: bool) -> void:
	if body == _player:
		_extraction_in_range = in_range
		_update_status()


func _on_player_depleted() -> void:
	_kills = 0
	_tracker.kills = 0
	_feedback.play(CombatFeedback.Kind.DEATH, _player.global_position + Vector3.UP)
	_update_status()


func _on_room_entered(body: Node3D, room: EncounterRoom) -> void:
	if body == _player and _room_ids.has(room.room_id):
		if room.room_id == _room_ids[0]:
			_seal_entrance.call_deferred()
		_spawn_room.call_deferred(room)


func _seal_entrance() -> void:
	_entrance_gate.show()
	_entrance_gate_shape.disabled = false


func _spawn_room(room: EncounterRoom) -> void:
	if _finished or _player.health.current == 0:
		return
	var picks: Array[MobDef] = enter_room(room.room_id)
	if picks.is_empty():
		return
	_remaining[room.room_id] = picks.size()
	for slot: int in picks.size():
		_spawn_mob(picks[slot], room, slot)


func _spawn_mob(definition: MobDef, room: EncounterRoom, slot: int) -> void:
	var anchor: Vector3 = room.anchors[slot].global_position
	_feedback.play(CombatFeedback.Kind.SPAWN, anchor)
	var mob: Mob = definition.scene.instantiate() as Mob
	mob.definition = definition
	mob.position = _mobs.to_local(anchor)
	mob.target = _player
	mob.chase_bounds = room.chase_bounds
	mob.defeated.connect(_on_mob_defeated.bind(room.room_id))
	_mobs.add_child(mob)


func _on_mob_defeated(tags: Array[StringName], room_id: int) -> void:
	if _finished or _player.health.current == 0:
		return
	_kills += 1
	_tracker.record_kill(tags)
	_remaining[room_id] -= 1
	if _remaining[room_id] == 0:
		_cleared_rooms += 1
		if room_id == _room_ids[0]:
			_entrance_cleared = true
			_gate.queue_free()
	_update_status()


func _update_status() -> void:
	var seed_line: String = "Seed: %d\n" % run_seed() if _config != null else ""
	if _player.health.current == 0:
		_status.text = seed_line + "Defeated. Run rewards lost.\nE / A: Return to the Market"
		return
	var objective: String = "Clear Room 1 to open extraction."
	if _entrance_cleared:
		objective = "Follow the green extraction sign or explore the two side rooms."
		if _extraction_in_range:
			objective = "E / A: Extract alive and bank rewards"
	_status.text = (
		"%s%s\nPending kills: %d   Rooms cleared: %d"
		% [seed_line, objective, _kills, _cleared_rooms]
	)
	if _tracker.definition != null:
		_status.text += "\nClear quota: %d / %d" % [_tracker.kills, _tracker.definition.kill_quota]
