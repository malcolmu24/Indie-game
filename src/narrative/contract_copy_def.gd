class_name ContractCopyDef
extends Resource

const TERMS_FORMAT: String = "Kill any %d. Extract alive. Pays %d gold, %d SXP, +%d reputation."

@export var copy_id: StringName
@export var contract: ContractDef
@export var title: String
@export_multiline var board_summary: String
@export_multiline var rank_locked: String
@export_multiline var offer_line: String
@export_multiline var repeat_offer: String
@export_multiline var accept_line: String
@export_multiline var cancel_line: String
@export_multiline var completed_line: String
@export_multiline var short_line: String
@export_multiline var died_line: String


func terms_text() -> String:
	return (
		TERMS_FORMAT
		% [
			contract.kill_quota,
			contract.gold_reward,
			contract.xp_reward,
			contract.reputation_reward,
		]
	)


func offer_for(completed_before: bool) -> String:
	return repeat_offer if completed_before else offer_line


func return_line(survived: bool, completed: bool) -> String:
	if not survived:
		return died_line
	return completed_line if completed else short_line
