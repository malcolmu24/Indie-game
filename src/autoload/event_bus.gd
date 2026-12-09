extends Node

signal mob_killed(tags: Array[StringName])
signal dungeon_exited(survived: bool)
signal contract_completed(contract_id: StringName)
signal contract_failed(contract_id: StringName)
signal reputation_changed(faction_id: StringName, reputation: int)
signal fresh_proof_changed(faction_id: StringName, count: int)
signal gold_changed(gold: int)
signal rank_changed(rank: int)
signal appearance_changed(appearance: CharacterAppearance)
