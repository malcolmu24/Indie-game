extends Node

const MENU_PATH: String = "res://scenes/MainMenu.tscn"
const CHARACTER_CREATOR_PATH: String = "res://scenes/ui/CharacterCreator.tscn"
const HUB_PATH: String = "res://scenes/Hub.tscn"
const DUNGEON_PATH: String = "res://scenes/Dungeon.tscn"

var _mount: Node
var _current: Node


func start(mount: Node) -> void:
	_mount = mount
	show_menu()


func show_menu() -> void:
	_swap(load(MENU_PATH).instantiate())


func show_character_creator() -> void:
	_swap(load(CHARACTER_CREATOR_PATH).instantiate())


func show_hub() -> void:
	_swap(load(HUB_PATH).instantiate())


func enter_dungeon(definition: DungeonDef, run_seed: int = -1) -> void:
	var resolved_seed: int = run_seed if run_seed >= 0 else GameState.resolve_run_seed()
	GameState.last_run_seed = resolved_seed
	var config: RunConfig = RunConfig.new()
	config.dungeon = definition
	config.seed = resolved_seed
	config.contract = GameState.active_contract
	var dungeon: Dungeon = load(DUNGEON_PATH).instantiate() as Dungeon
	dungeon.configure(config)
	_swap(dungeon)


func settle_run(config: RunConfig, result: RunResult) -> void:
	if result.survived:
		GameState.add_xp(config.dungeon.extraction_xp + config.dungeon.xp_per_kill * result.kills)
		GameState.credit(config.dungeon.extraction_gold)
	if result.completed_contract != null:
		var contract: ContractDef = result.completed_contract
		GameState.add_xp(contract.xp_reward)
		GameState.credit(contract.gold_reward)
		GameState.change_reputation(contract.faction_id, contract.reputation_reward)
		GameState.grant_fresh_proof(contract.faction_id)
		EventBus.contract_completed.emit(contract.contract_id)
	elif config.contract != null:
		GameState.change_reputation(config.contract.faction_id, -config.contract.reputation_penalty)
		EventBus.contract_failed.emit(config.contract.contract_id)
	GameState.active_contract = null


func return_from_dungeon(config: RunConfig, result: RunResult) -> void:
	settle_run(config, result)
	var error: Error = SaveManager.save_game()
	if error != OK:
		push_warning("Could not save run results: %s" % error_string(error))
	show_hub()


func _swap(next: Node) -> void:
	if is_instance_valid(_current):
		_mount.remove_child(_current)
		_current.queue_free()
	_current = next
	_mount.add_child(_current)
