class_name ContractDef
extends Resource

@export var contract_id: StringName
@export var display_name: String
@export var faction_id: StringName
@export_range(1, 100) var min_rank: int = 1
@export_range(1, 1000) var kill_quota: int = 1
@export var required_tag: StringName
@export_range(0, 100000) var gold_reward: int
@export_range(0, 100000) var xp_reward: int
@export_range(0, 100) var reputation_reward: int
@export_range(0, 100) var reputation_penalty: int = 5
