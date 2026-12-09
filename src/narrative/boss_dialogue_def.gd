class_name BossDialogueDef
extends Resource

@export var dialogue_id: StringName
@export var faction: FactionDef
@export var venue_name: String
@export_range(0, 100) var high_reputation_min: int = 40

@export_group("Greetings")
@export_multiline var rank_locked: String
@export_multiline var first_meeting: String
@export_multiline var greeting: String
@export_multiline var high_reputation: String

@export_group("Offer")
@export_multiline var needs_reputation: String
@export_multiline var needs_proof: String
@export_multiline var offer_terms: String
@export var penalty_label: String
@export_multiline var penalty_explainer: String
@export var sign_label: String = "Sign"
@export var no_deal_label: String = "No Deal"
@export_multiline var spin_prompt: String
@export_multiline var back_out: String

@export_group("Outcomes")
@export_multiline var sign_line: String
@export_multiline var sign_result: String
@export_multiline var miss_line: String
@export_multiline var miss_result: String
@export_multiline var signed_closed: String


func greeting_for(reputation: int, met_before: bool) -> String:
	if reputation >= high_reputation_min:
		return high_reputation
	return greeting if met_before else first_meeting


func unavailable_line(
	reputation: int, min_reputation: int, has_proof: bool, signed: bool
) -> String:
	if signed:
		return signed_closed
	if reputation < min_reputation:
		return needs_reputation
	if not has_proof:
		return needs_proof
	return ""


func outcome_lines(signed: bool) -> PackedStringArray:
	if signed:
		return PackedStringArray([sign_line, sign_result])
	return PackedStringArray([miss_line, miss_result])
