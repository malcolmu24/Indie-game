extends GdUnitTestSuite

const RANKS: SlayerRank = preload("res://data/progression/ranks.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")


func test_rank_thresholds() -> void:
	for rank_index: int in range(1, RANKS.thresholds.size()):
		var boundary: int = RANKS.thresholds[rank_index]
		assert_int(RANKS.for_xp(boundary - 1)).is_equal(rank_index)
		assert_int(RANKS.for_xp(boundary)).is_equal(rank_index + 1)


func test_clear_counts_either_type_but_requires_survival() -> void:
	var tracker: ContractTracker = ContractTracker.new()
	tracker.definition = CLEAR
	tracker.record_kill([&"skitter"])
	tracker.record_kill([&"brute"])
	tracker.record_kill([&"brute"])
	assert_bool(tracker.completed(true)).is_false()
	tracker.record_kill([&"skitter"])
	assert_bool(tracker.completed(false)).is_false()
	assert_bool(tracker.completed(true)).is_true()
