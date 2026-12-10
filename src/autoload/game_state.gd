extends Node

const RANKS: SlayerRank = preload("res://data/progression/ranks.tres")
const APPEARANCE_CATALOG: AppearanceCatalog = preload(
	"res://data/character/appearance_catalog.tres"
)
const LEONA: FactionDef = preload("res://data/factions/margin_office.tres")
const GLASS_MILE: TerritoryDef = preload("res://data/territories/glass_mile.tres")
const SIGNING_BONUS: int = 40

var xp: int = 0
var gold: int = 0
var reputation: Dictionary[String, int] = {}
var fresh_proof: Dictionary[String, int] = {}
var owned_items: Array[String] = []
var territory_owners: Dictionary[String, String] = {}
var negotiation_resolved: bool = false
var leona_deal_signed: bool = false
var demo_end_seen: bool = false
var active_contract: ContractDef
var forced_run_seed: int = -1
var last_run_seed: int = -1
var active_fixture_id: StringName = &""
var appearance: CharacterAppearance = APPEARANCE_CATALOG.default_appearance()


func set_appearance(next_appearance: CharacterAppearance) -> void:
	appearance = APPEARANCE_CATALOG.sanitize(next_appearance)
	EventBus.appearance_changed.emit(appearance)


func add_xp(amount: int) -> void:
	var old_rank: int = rank()
	xp += maxi(amount, 0)
	if rank() != old_rank:
		EventBus.rank_changed.emit(rank())


func rank() -> int:
	return RANKS.for_xp(xp)


func rank_name() -> String:
	return RANKS.name_for_xp(xp)


func credit(amount: int) -> void:
	if amount > 0:
		gold += amount
		EventBus.gold_changed.emit(gold)


func spend(amount: int) -> bool:
	if not Wallet.can_spend(gold, amount):
		return false
	gold -= amount
	EventBus.gold_changed.emit(gold)
	return true


func reputation_for(faction_id: StringName) -> int:
	return reputation.get(String(faction_id), 0)


func change_reputation(faction_id: StringName, delta: int) -> void:
	var key: String = String(faction_id)
	reputation[key] = FactionDef.reputation_after(reputation.get(key, 0), delta)
	EventBus.reputation_changed.emit(faction_id, reputation[key])


func fresh_proof_for(faction_id: StringName) -> int:
	return fresh_proof.get(String(faction_id), 0)


func grant_fresh_proof(faction_id: StringName, cap: int = 1) -> void:
	var key: String = String(faction_id)
	var next_count: int = mini(fresh_proof.get(key, 0) + 1, maxi(cap, 1))
	fresh_proof[key] = next_count
	EventBus.fresh_proof_changed.emit(faction_id, next_count)


func consume_fresh_proof(faction_id: StringName) -> bool:
	var key: String = String(faction_id)
	var current: int = fresh_proof.get(key, 0)
	if current < 1:
		return false
	fresh_proof[key] = current - 1
	EventBus.fresh_proof_changed.emit(faction_id, fresh_proof[key])
	return true


func can_negotiate_with(faction_id: StringName, min_reputation: int = 20) -> bool:
	return FactionDef.can_negotiate(
		reputation_for(faction_id), fresh_proof_for(faction_id), min_reputation
	)


func sign_leona_deal() -> bool:
	var faction_id: StringName = LEONA.faction_id
	if leona_deal_signed or not can_negotiate_with(faction_id, LEONA.min_negotiation_reputation):
		return false
	var key: String = String(faction_id)
	fresh_proof[key] -= 1
	leona_deal_signed = true
	negotiation_resolved = true
	territory_owners[String(GLASS_MILE.territory_id)] = key
	gold += SIGNING_BONUS
	EventBus.fresh_proof_changed.emit(faction_id, fresh_proof[key])
	EventBus.gold_changed.emit(gold)
	return true


func accept_contract(contract: ContractDef) -> bool:
	if contract == null or active_contract != null or rank() < contract.min_rank:
		return false
	active_contract = contract
	return true


func cancel_contract() -> bool:
	if active_contract == null:
		return false
	active_contract = null
	return true


func resolve_run_seed() -> int:
	if forced_run_seed >= 0:
		return forced_run_seed
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	return rng.randi() & 0x7FFFFFFF


func reset_state() -> void:
	xp = 0
	gold = 0
	reputation.clear()
	fresh_proof.clear()
	owned_items.clear()
	territory_owners.clear()
	negotiation_resolved = false
	leona_deal_signed = false
	demo_end_seen = false
	active_contract = null
	forced_run_seed = -1
	last_run_seed = -1
	active_fixture_id = &""


func buy(item: ItemDef) -> bool:
	if (
		item.item_id.is_empty()
		or owned_items.has(item.item_id)
		or not Wallet.can_spend(gold, item.price)
	):
		return false
	owned_items.append(item.item_id)
	return spend(item.price)
