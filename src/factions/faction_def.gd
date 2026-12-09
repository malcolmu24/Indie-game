class_name FactionDef
extends Resource

@export var faction_id: StringName
@export var boss_name: String
@export var organization: String
@export var country: String
@export var negotiation: PersuasionConfig
@export var territories: Array[TerritoryDef] = []
@export_range(0, 100) var min_negotiation_reputation: int = 20
@export_range(1, 10) var max_fresh_proof: int = 1


static func reputation_after(reputation: int, delta: int) -> int:
	return clampi(reputation + delta, 0, 100)


static func can_negotiate(reputation: int, fresh_proof: int, min_reputation: int = 20) -> bool:
	return reputation >= min_reputation and fresh_proof > 0
