class_name MarketHub
extends Node3D

const DEMO_DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const DEMO_BOSS: String = "margin_office"

var run_recap: String

@onready var _spinner: PersuasionSpinner = %PersuasionSpinner


func _ready() -> void:
	%Recap.text = run_recap
	%Progress.text = (
		"Slayer Rank %d  |  %d SXP  |  %d gold" % [GameState.rank(), GameState.xp, GameState.gold]
	)
	_spinner.set_reputation(GameState.reputation.get(DEMO_BOSS, 0))
	%Enter.grab_focus()


func _on_enter_pressed() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	SceneRouter.enter_dungeon(DEMO_DUNGEON, rng.randi())
