extends GdUnitTestSuite

const LEONA: BossDialogueDef = preload("res://data/dialogue/leona_kiln_office.tres")
const CLEAR_COPY: ContractCopyDef = preload("res://data/dialogue/leona_clear_copy.tres")
const NOTICE: TradeNoticeDef = preload("res://data/dialogue/glass_mile_notice.tres")
const UI_FONT: Font = preload(NarrativeCopy.UI_FONT_PATH)


func test_copy_is_complete_and_drawable() -> void:
	for copy: Resource in [LEONA, CLEAR_COPY, NOTICE]:
		assert_array(Array(NarrativeCopy.problems(copy, UI_FONT))).is_empty()


func test_leona_is_linked_to_the_demo_faction() -> void:
	assert_str(String(LEONA.faction.faction_id)).is_equal(String(CLEAR_COPY.contract.faction_id))
	assert_str(LEONA.faction.boss_name).is_equal("Leona Valli")
	assert_str(String(LEONA.faction.territories[0].territory_id)).is_equal("switchyard_row")


func test_greeting_tracks_reputation() -> void:
	assert_str(LEONA.greeting_for(0, false)).is_equal(LEONA.first_meeting)
	assert_str(LEONA.greeting_for(20, true)).is_equal(LEONA.greeting)
	assert_str(LEONA.greeting_for(LEONA.high_reputation_min, true)).is_equal(LEONA.high_reputation)


func test_offer_gates_explain_why_spin_is_unavailable() -> void:
	assert_str(LEONA.unavailable_line(19, 20, true, false)).is_equal(LEONA.needs_reputation)
	assert_str(LEONA.unavailable_line(20, 20, false, false)).is_equal(LEONA.needs_proof)
	assert_str(LEONA.unavailable_line(40, 20, true, true)).is_equal(LEONA.signed_closed)
	assert_str(LEONA.unavailable_line(20, 20, true, false)).is_empty()


func test_both_spin_outcomes_have_copy_and_miss_points_to_next_step() -> void:
	assert_array(Array(LEONA.outcome_lines(true))).contains_exactly(
		[LEONA.sign_line, LEONA.sign_result]
	)
	var miss: PackedStringArray = LEONA.outcome_lines(false)
	assert_array(Array(miss)).contains_exactly([LEONA.miss_line, LEONA.miss_result])
	assert_str(miss[1]).contains("another Clear")


func test_clear_terms_come_from_the_contract() -> void:
	var contract: ContractDef = CLEAR_COPY.contract
	assert_str(CLEAR_COPY.terms_text()).contains("Kill any %d" % contract.kill_quota)
	assert_str(CLEAR_COPY.terms_text()).contains("%d gold" % contract.gold_reward)
	assert_str(CLEAR_COPY.offer_for(true)).is_equal(CLEAR_COPY.repeat_offer)
	assert_str(CLEAR_COPY.return_line(false, true)).is_equal(CLEAR_COPY.died_line)
	assert_str(CLEAR_COPY.return_line(true, false)).is_equal(CLEAR_COPY.short_line)
	assert_str(CLEAR_COPY.return_line(true, true)).is_equal(CLEAR_COPY.completed_line)


func test_board_is_a_static_substitution_on_the_signed_flag() -> void:
	var unsigned: PackedStringArray = NOTICE.board_lines(false)
	var signed: PackedStringArray = NOTICE.board_lines(true)
	assert_str(String(NOTICE.territory.territory_id)).is_equal("glass_mile")
	assert_bool(unsigned.has(NOTICE.unsigned_entry)).is_true()
	assert_bool("\n".join(unsigned).contains(NOTICE.rival_reaction)).is_false()
	assert_bool(signed.has(NOTICE.signed_entry)).is_true()
	assert_str("\n".join(signed)).contains(NOTICE.rival_reaction)
	assert_str(NOTICE.recap(false)).is_equal(NOTICE.recap_unsigned)
	assert_str(NOTICE.recap(true)).is_equal(NOTICE.recap_signed)
