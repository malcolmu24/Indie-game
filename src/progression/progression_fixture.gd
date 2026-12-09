class_name ProgressionFixture
extends Resource

@export var fixture_id: StringName
@export var description: String = ""
@export_range(0, 1000000) var xp: int = 0
@export_range(0, 1000000) var gold: int = 0
@export var reputation: Dictionary[String, int] = {}
@export var fresh_proof: Dictionary[String, int] = {}
@export var owned_items: Array[String] = []
@export var territory_owners: Dictionary[String, String] = {}
@export var active_contract: ContractDef
@export var run_seed: int = -1
