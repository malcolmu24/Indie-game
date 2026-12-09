class_name Dungeon
extends Node3D

var _config: RunConfig
var _spawner: MobSpawner = MobSpawner.new()
var _tracker: ContractTracker = ContractTracker.new()
var _kills: int = 0
var _finished: bool = false
var _room_ids: Array[int] = []
var _next_room_index: int = 0

@onready var _status: Label = %Status
@onready var _mobs: Node3D = %Mobs
@onready var _player: Player = %Player
@onready var _hud: DungeonHUD = %HUD


func configure(config: RunConfig) -> void:
	_config = config
	_tracker.definition = config.contract


func _ready() -> void:
	EventBus.mob_killed.connect(_on_mob_killed)
	if _config != null:
		_room_ids = DungeonGenerator.rooms_for(_config.dungeon)
		_status.text = "Dungeon / Seed: %d" % _config.seed
	_hud.bind_health(_player.health)
	_player.health.depleted.connect(finish.bind(false))
	%NextRoom.grab_focus()


func run_seed() -> int:
	return _config.seed if _config != null else 0


func enter_room(room_id: int) -> Array[MobDef]:
	return _spawner.enter_room(
		_config.seed, room_id, _config.dungeon.spawn_table, _config.dungeon.mobs_per_room
	)


func finish(survived: bool) -> void:
	if _finished or _config == null:
		return
	_finished = true
	var result: RunResult = RunResult.new()
	result.survived = survived
	result.kills = _kills
	if _tracker.completed(survived):
		result.completed_contract = _tracker.definition
	EventBus.dungeon_exited.emit(survived)
	SceneRouter.return_from_dungeon(_config, result)


func _on_mob_killed(tags: Array[StringName]) -> void:
	if not _finished:
		_kills += 1
		_tracker.record_kill(tags)


func _on_extract_pressed() -> void:
	finish(true)


func _on_next_room_pressed() -> void:
	if _next_room_index >= _room_ids.size():
		return
	var room_id: int = _room_ids[_next_room_index]
	_next_room_index += 1
	var ids: PackedStringArray = PackedStringArray()
	var picks: Array[MobDef] = enter_room(room_id)
	for slot: int in picks.size():
		var definition: MobDef = picks[slot]
		ids.append(String(definition.mob_id))
		_spawn_mob(definition, slot, picks.size())
	_status.text += "\nRoom %d: %s" % [room_id, ", ".join(ids)]
	if _next_room_index == _room_ids.size():
		%NextRoom.disabled = true
		%Extract.grab_focus()


func _spawn_mob(definition: MobDef, slot: int, count: int) -> void:
	if definition.scene == null:
		return
	var mob: Mob = definition.scene.instantiate() as Mob
	mob.definition = definition
	mob.position = Vector3((slot - (count - 1) * 0.5) * 2.5, 0, -1.8 * _next_room_index)
	_mobs.add_child(mob)
