extends Node

const RANKS: SlayerRank = preload("res://data/progression/ranks.tres")
const APPEARANCE_CATALOG: AppearanceCatalog = preload(
	"res://data/character/appearance_catalog.tres"
)

var xp: int = 0
var gold: int = 0
var reputation: Dictionary[String, int] = {}
var owned_items: Array[String] = []
var territory_owners: Dictionary[String, String] = {}
var active_contract: ContractDef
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


func change_reputation(faction_id: StringName, delta: int) -> void:
	var key: String = String(faction_id)
	reputation[key] = FactionDef.reputation_after(reputation.get(key, 0), delta)
	EventBus.reputation_changed.emit(faction_id, reputation[key])


func accept_contract(contract: ContractDef) -> bool:
	if active_contract != null or rank() < contract.min_rank:
		return false
	active_contract = contract
	return true


func buy(item: ItemDef) -> bool:
	if (
		item.item_id.is_empty()
		or owned_items.has(item.item_id)
		or not Wallet.can_spend(gold, item.price)
	):
		return false
	owned_items.append(item.item_id)
	return spend(item.price)
