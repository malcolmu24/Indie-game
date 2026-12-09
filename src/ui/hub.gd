class_name MarketHub
extends Node3D

const DEMO_DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const DEMO_BOSS: StringName = &"margin_office"

var run_recap: String

@onready var _spinner: PersuasionSpinner = %PersuasionSpinner
@onready var _seed_input: LineEdit = %SeedInput
@onready var _progression: Label = %Progression


func _ready() -> void:
	%Recap.text = run_recap
	var rep: int = GameState.reputation_for(DEMO_BOSS)
	var proof: int = GameState.fresh_proof_for(DEMO_BOSS)
	_spinner.set_reputation(rep)
	_progression.text = (
		"Rank %d (%s) | SXP %d | Gold %d\nLeona Rep %d | Proof %d"
		% [GameState.rank(), GameState.rank_name(), GameState.xp, GameState.gold, rep, proof]
	)
	if GameState.forced_run_seed >= 0:
		_seed_input.text = str(GameState.forced_run_seed)
	%Enter.grab_focus()


func _on_enter_pressed() -> void:
	var seed_text: String = _seed_input.text.strip_edges()
	var run_seed: int = -1
	if not seed_text.is_empty() and seed_text.is_valid_int():
		var parsed: int = seed_text.to_int()
		if parsed >= 0:
			run_seed = parsed
	SceneRouter.enter_dungeon(DEMO_DUNGEON, run_seed)
