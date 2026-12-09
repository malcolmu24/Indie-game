class_name FactionDef
extends Resource

@export var faction_id: StringName
@export var boss_name: String
@export var organization: String
@export var country: String
@export var negotiation: PersuasionConfig
@export var territories: Array[TerritoryDef] = []


static func reputation_after(reputation: int, delta: int) -> int:
	return clampi(reputation + delta, 0, 100)
