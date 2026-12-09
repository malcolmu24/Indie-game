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


func show_hub(recap: String = "") -> void:
	var hub := load(HUB_PATH).instantiate() as MarketHub
	hub.run_recap = recap
	_swap(hub)


func enter_dungeon(definition: DungeonDef, run_seed: int) -> void:
	var config: RunConfig = RunConfig.new()
	config.dungeon = definition
	config.seed = run_seed
	config.contract = GameState.active_contract
	var dungeon: Dungeon = load(DUNGEON_PATH).instantiate() as Dungeon
	dungeon.configure(config)
	dungeon.run_finished.connect(_on_run_finished.bind(config), CONNECT_DEFERRED)
	_swap(dungeon)


func _on_run_finished(result: RunResult, config: RunConfig) -> void:
	return_from_dungeon(config, result)


func return_from_dungeon(config: RunConfig, result: RunResult) -> void:
	var recap: String = bank_run_result(config, result)
	GameState.active_contract = null
	var error: Error = SaveManager.save_game()
	if error != OK:
		push_warning("Could not save run results: %s" % error_string(error))
	show_hub(recap)


func bank_run_result(config: RunConfig, result: RunResult) -> String:
	var recap: String = "Recovered at the Market. No run rewards banked."
	if result.survived:
		var sxp: int = config.dungeon.extraction_xp + config.dungeon.xp_per_kill * result.kills
		GameState.add_xp(sxp)
		GameState.credit(config.dungeon.extraction_gold)
		recap = (
			"Extracted: %d kills banked, +%d SXP, +%d gold."
			% [result.kills, sxp, config.dungeon.extraction_gold]
		)
		if result.completed_contract != null:
			var contract: ContractDef = result.completed_contract
			GameState.add_xp(contract.xp_reward)
			GameState.credit(contract.gold_reward)
			GameState.change_reputation(contract.faction_id, contract.reputation_reward)
			EventBus.contract_completed.emit(contract.contract_id)
			recap += (
				"\nClear: +%d SXP, +%d gold, +%d reputation."
				% [contract.xp_reward, contract.gold_reward, contract.reputation_reward]
			)
	return recap


func _swap(next: Node) -> void:
	if is_instance_valid(_current):
		_mount.remove_child(_current)
		_current.queue_free()
	_current = next
	_mount.add_child(_current)
