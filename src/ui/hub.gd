class_name MarketHub
extends Node3D
## Breakwater Ward blockout. Only Canal Gate and the two Glassworks fronts are interactive.

signal dungeon_requested(run_seed: int)
signal kiln_office_opened
signal coat_shop_opened

const DEMO_DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const DEMO_BOSS: StringName = &"margin_office"
const LEONA_CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")

## Off in tests so a gate interaction only emits `dungeon_requested`.
@export var auto_route: bool = true

var run_recap: String
var _leaving: bool = false

@onready var _spinner: PersuasionSpinner = %PersuasionSpinner
@onready var _seed_input: LineEdit = %SeedInput
@onready var _progression: Label = %Progression
@onready var _player: Player = %Player
@onready var _status: Label = %Status


func _ready() -> void:
	%Recap.text = run_recap
	var rep: int = GameState.reputation_for(DEMO_BOSS)
	var proof: int = GameState.fresh_proof_for(DEMO_BOSS)
	_spinner.set_reputation(rep)
	_spinner.hide()
	_progression.text = (
		"Rank %d (%s) | SXP %d | Gold %d\nLeona Rep %d | Proof %d"
		% [GameState.rank(), GameState.rank_name(), GameState.xp, GameState.gold, rep, proof]
	)
	if GameState.forced_run_seed >= 0:
		_seed_input.text = str(GameState.forced_run_seed)
	var arrival: Marker3D = %DeskSpawn if run_recap.is_empty() else %GateReturn
	_player.global_transform = arrival.global_transform
	_seed_input.text_changed.connect(_on_seed_text_changed)
	_seed_input.text_submitted.connect(_seed_input.release_focus.unbind(1))
	for front: PlayerInteractable in [%CanalGate, %KilnOffice, %CoatShop]:
		front.player_in_range_changed.connect(_on_player_in_range_changed)
	%CanalGate.interacted.connect(_on_canal_gate_interacted)
	%KilnOffice.interacted.connect(_on_kiln_office_interacted)
	%CoatShop.interacted.connect(_on_coat_shop_interacted)


static func resolve_seed_input(raw_text: String) -> int:
	var seed_text: String = raw_text.strip_edges()
	if seed_text.is_empty():
		GameState.forced_run_seed = -1
		return -1
	if seed_text.is_valid_int():
		var parsed: int = seed_text.to_int()
		if parsed >= 0:
			return parsed
	return -1


## The typed QA seed, or -1 so `SceneRouter` rolls a fresh one.
func requested_seed() -> int:
	return resolve_seed_input(_seed_input.text)


func _on_seed_text_changed(text: String) -> void:
	var digits: String = ""
	for character: String in text:
		if character.is_valid_int():
			digits += character
	if digits != text:
		_seed_input.text = digits
		_seed_input.caret_column = digits.length()


## Hands `interact` back to the world once the player reaches a front.
func _on_player_in_range_changed(in_range: bool) -> void:
	if in_range:
		_seed_input.release_focus()


func _on_canal_gate_interacted(_actor: Node3D) -> void:
	if _leaving:
		return
	_leaving = true
	var run_seed: int = requested_seed()
	dungeon_requested.emit(run_seed)
	if auto_route:
		SceneRouter.enter_dungeon(DEMO_DUNGEON, run_seed)


func _on_kiln_office_interacted(_actor: Node3D) -> void:
	_spinner.show()
	if GameState.active_contract == LEONA_CLEAR:
		_status.text = "Leona Valli: Clear is active. Four kills, then extract alive."
	elif GameState.rank() < LEONA_CLEAR.min_rank:
		_status.text = "Leona Valli: come back at Slayer Rank %d for Clear." % LEONA_CLEAR.min_rank
	else:
		_status.text = "Leona Valli: Clear is on offer at the Kiln Office."
	kiln_office_opened.emit()


func _on_coat_shop_interacted(_actor: Node3D) -> void:
	_status.text = "Margin Coat shop: the purchase counter opens here."
	coat_shop_opened.emit()
