class_name MarketHub
extends Node3D
## Breakwater Ward blockout. Only Canal Gate and the two Glassworks fronts are interactive.

signal dungeon_requested(run_seed: int)
signal kiln_office_opened
signal coat_shop_opened

const DEMO_DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const DEMO_BOSS: String = "margin_office"
const LEONA_CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")

@export var auto_route: bool = true

var run_recap: String
var _leaving: bool = false

@onready var _spinner: PersuasionSpinner = %PersuasionSpinner
@onready var _player: Player = %Player
@onready var _status: Label = %Status


func _ready() -> void:
	%Recap.text = run_recap
	%Progress.text = (
		"Slayer Rank %d  |  %d SXP  |  %d gold" % [GameState.rank(), GameState.xp, GameState.gold]
	)
	_spinner.set_reputation(GameState.reputation.get(DEMO_BOSS, 0))
	_spinner.hide()
	var arrival: Marker3D = %DeskSpawn if run_recap.is_empty() else %GateReturn
	_player.global_transform = arrival.global_transform
	%CanalGate.interacted.connect(_on_canal_gate_interacted)
	%KilnOffice.interacted.connect(_on_kiln_office_interacted)
	%CoatShop.interacted.connect(_on_coat_shop_interacted)


func _on_canal_gate_interacted(_actor: Node3D) -> void:
	if _leaving:
		return
	_leaving = true
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	var run_seed: int = rng.randi()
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
