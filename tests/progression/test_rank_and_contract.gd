extends GdUnitTestSuite

const RANKS: SlayerRank = preload("res://data/progression/ranks.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")
const DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const LEONA_FACTION: FactionDef = preload("res://data/factions/margin_office.tres")


func before_test() -> void:
	GameState.reset_state()


func after_test() -> void:
	GameState.reset_state()


func test_rank_thresholds_and_names() -> void:
	assert_bool(RANKS.is_monotonic()).is_true()
	assert_int(RANKS.for_xp(-10)).is_equal(1)
	assert_str(RANKS.name_for_xp(0)).is_equal("Unknown")
	assert_str(RANKS.name_for_xp(40)).is_equal("Proven")
	assert_str(RANKS.name_for_xp(150)).is_equal("Trusted")
	assert_str(RANKS.name_for_xp(300)).is_equal("Headliner")
	assert_int(RANKS.next_threshold(0)).is_equal(40)
	assert_int(RANKS.next_threshold(300)).is_equal(-1)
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


func test_progression_settlement_reputation_and_fresh_proof() -> void:
	assert_bool(GameState.accept_contract(CLEAR)).is_false()

	var free_config: RunConfig = _run_config(101, null)
	SceneRouter.settle_run(free_config, _run_result(true, 4, null))
	assert_int(GameState.xp).is_equal(40)
	assert_int(GameState.rank()).is_equal(2)
	assert_str(GameState.rank_name()).is_equal("Proven")
	assert_int(GameState.gold).is_equal(25)
	assert_int(GameState.reputation_for(LEONA_FACTION.faction_id)).is_equal(0)
	assert_int(GameState.fresh_proof_for(LEONA_FACTION.faction_id)).is_equal(0)

	assert_bool(GameState.accept_contract(CLEAR)).is_true()
	assert_bool(GameState.cancel_contract()).is_true()
	assert_int(GameState.reputation_for(LEONA_FACTION.faction_id)).is_equal(0)

	assert_bool(GameState.accept_contract(CLEAR)).is_true()
	SceneRouter.settle_run(_run_config(102, CLEAR), _run_result(true, 4, CLEAR))
	assert_int(GameState.xp).is_equal(95)
	assert_int(GameState.gold).is_equal(105)
	assert_int(GameState.reputation_for(LEONA_FACTION.faction_id)).is_equal(20)
	assert_int(GameState.fresh_proof_for(LEONA_FACTION.faction_id)).is_equal(1)
	assert_bool(GameState.can_negotiate_with(LEONA_FACTION.faction_id)).is_true()

	assert_bool(GameState.accept_contract(CLEAR)).is_true()
	SceneRouter.settle_run(_run_config(103, CLEAR), _run_result(true, 4, CLEAR))
	assert_int(GameState.xp).is_equal(150)
	assert_int(GameState.rank()).is_equal(3)
	assert_str(GameState.rank_name()).is_equal("Trusted")
	assert_int(GameState.gold).is_equal(185)
	assert_int(GameState.reputation_for(LEONA_FACTION.faction_id)).is_equal(40)
	assert_int(GameState.fresh_proof_for(LEONA_FACTION.faction_id)).is_equal(1)

	assert_bool(GameState.accept_contract(CLEAR)).is_true()
	SceneRouter.settle_run(_run_config(104, CLEAR), _run_result(true, 3, null))
	assert_int(GameState.xp).is_equal(185)
	assert_int(GameState.gold).is_equal(210)
	assert_int(GameState.reputation_for(LEONA_FACTION.faction_id)).is_equal(35)
	assert_int(GameState.fresh_proof_for(LEONA_FACTION.faction_id)).is_equal(1)

	assert_bool(GameState.accept_contract(CLEAR)).is_true()
	SceneRouter.settle_run(_run_config(105, CLEAR), _run_result(false, 4, null))
	assert_int(GameState.xp).is_equal(185)
	assert_int(GameState.gold).is_equal(210)
	assert_int(GameState.reputation_for(LEONA_FACTION.faction_id)).is_equal(30)
	assert_int(GameState.fresh_proof_for(LEONA_FACTION.faction_id)).is_equal(1)

	assert_bool(GameState.consume_fresh_proof(LEONA_FACTION.faction_id)).is_true()
	assert_bool(GameState.consume_fresh_proof(LEONA_FACTION.faction_id)).is_false()
	assert_bool(GameState.can_negotiate_with(LEONA_FACTION.faction_id)).is_false()


func test_leona_signing_requires_proof_and_pays_only_once() -> void:
	var faction_id: StringName = LEONA_FACTION.faction_id
	GameState.change_reputation(faction_id, 20)
	assert_bool(GameState.sign_leona_deal()).is_false()
	assert_bool(GameState.leona_deal_signed or GameState.negotiation_resolved).is_false()
	assert_int(GameState.gold).is_equal(0)

	GameState.grant_fresh_proof(faction_id)
	assert_bool(GameState.sign_leona_deal()).is_true()
	assert_bool(GameState.leona_deal_signed and GameState.negotiation_resolved).is_true()
	assert_int(GameState.fresh_proof_for(faction_id)).is_equal(0)
	assert_str(GameState.territory_owners.get("glass_mile", "")).is_equal(String(faction_id))
	assert_int(GameState.gold).is_equal(40)

	GameState.grant_fresh_proof(faction_id)
	assert_bool(GameState.sign_leona_deal()).is_false()
	assert_int(GameState.fresh_proof_for(faction_id)).is_equal(1)
	assert_int(GameState.gold).is_equal(40)


func _run_config(run_seed: int, contract: ContractDef) -> RunConfig:
	var config: RunConfig = RunConfig.new()
	config.dungeon = DUNGEON
	config.seed = run_seed
	config.contract = contract
	return config


func _run_result(survived: bool, kills: int, completed_contract: ContractDef) -> RunResult:
	var result: RunResult = RunResult.new()
	result.survived = survived
	result.kills = kills
	result.completed_contract = completed_contract
	return result
