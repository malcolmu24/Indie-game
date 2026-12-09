class_name Dungeon
extends Node3D

const TONIC_HEAL: int = 35
const SPAWN_LEAD: float = 0.32
const OUTCOME_HOLD: float = 0.8

var _config: RunConfig
var _spawner: MobSpawner = MobSpawner.new()
var _tracker: ContractTracker = ContractTracker.new()
var _kills: int = 0
var _finished: bool = false
var _room_ids: Array[int] = []
var _next_room_index: int = 0
var _tonics: int = 1

@onready var _status: Label = %Status
@onready var _mobs: Node3D = %Mobs
@onready var _player: Player = %Player
@onready var _hud: DungeonHUD = %HUD
@onready var _feedback: CombatFeedback = %CombatFeedback


func configure(config: RunConfig) -> void:
	_config = config
	_tracker.definition = config.contract


func _ready() -> void:
	EventBus.mob_killed.connect(_on_mob_killed)
	if _config != null:
		_room_ids = DungeonGenerator.rooms_for(_config.dungeon)
		_status.text = "Dungeon / Seed: %d" % _config.seed
	_hud.bind_health(_player.health)
	_hud.show_items(_tonics)
	_player.health.depleted.connect(finish.bind(false))
	_player.sword.swung.connect(_on_swing)
	_player.sword.hit_confirmed.connect(_on_hit)
	%NextRoom.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"use_item") and use_tonic():
		get_viewport().set_input_as_handled()


func use_tonic() -> bool:
	if _finished or _tonics == 0 or _player.health.current <= 0:
		return false
	if _player.health.current == _player.health.maximum:
		return false
	_tonics -= 1
	_player.health.heal(TONIC_HEAL)
	_hud.show_items(_tonics)
	AudioManager.play_tonic_use()
	return true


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
	SceneRouter.bank_dungeon_result(_config, result)
	EventBus.dungeon_exited.emit(survived)
	%NextRoom.disabled = true
	%Extract.disabled = true
	_player.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	_mobs.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	_hud.show_outcome(survived)
	_feedback.clear()
	var cue: CombatFeedback.Kind = (
		CombatFeedback.Kind.EXIT if survived else CombatFeedback.Kind.DEATH
	)
	_feedback.play(cue, _player.global_position + Vector3.UP * (0.1 if survived else 1.0))
	await get_tree().create_timer(OUTCOME_HOLD, false).timeout
	if is_inside_tree():
		SceneRouter.show_hub()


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


func _on_mob_killed(tags: Array[StringName]) -> void:
	if not _finished:
		_kills += 1
		_tracker.record_kill(tags)


func _on_extract_pressed() -> void:
	finish(true)


func _on_next_room_pressed() -> void:
	if _finished or _next_room_index >= _room_ids.size():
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
	var position_in_room: Vector3 = Vector3(
		(slot - (count - 1) * 0.5) * 2.5, 0, -1.8 * _next_room_index
	)
	_feedback.play(CombatFeedback.Kind.SPAWN, _mobs.to_global(position_in_room))
	await get_tree().create_timer(SPAWN_LEAD, false).timeout
	if _finished or not is_inside_tree():
		return
	var mob: Mob = definition.scene.instantiate() as Mob
	mob.definition = definition
	mob.position = position_in_room
	_mobs.add_child(mob)
