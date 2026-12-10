class_name MarketHub
extends Node3D
## Breakwater Ward blockout. Only Canal Gate and the two Glassworks fronts are interactive.

signal dungeon_requested(run_seed: int)
signal kiln_office_opened
signal coat_shop_opened

const DEMO_DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const DEMO_BOSS: StringName = &"margin_office"
const LEONA_CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")
const MARGIN_COAT: ItemDef = preload("res://data/clothes/margin_coat_item.tres")
const GLASS_MILE: String = "glass_mile"
const SIGNING_BONUS: int = 40
const TRUSTED_RANK: int = 3

## Off in tests so a gate interaction only emits `dungeon_requested`.
@export var auto_route: bool = true

var run_recap: String
var _leaving: bool = false

@onready var _spinner: PersuasionSpinner = %PersuasionSpinner
@onready var _spin_button: Button = _spinner.get_node("%Spin")
@onready var _seed_input: LineEdit = %SeedInput
@onready var _progression: Label = %Progression
@onready var _player: Player = %Player
@onready var _status: Label = %Status
@onready var _office: PlayerInteractable = %KilnOffice
@onready var _shop: PlayerInteractable = %CoatShop


func _ready() -> void:
	%Recap.text = run_recap
	_refresh_progression()
	if GameState.forced_run_seed >= 0:
		_seed_input.text = str(GameState.forced_run_seed)
	var arrival: Marker3D = %DeskSpawn if run_recap.is_empty() else %GateReturn
	_player.global_transform = arrival.global_transform
	_seed_input.text_changed.connect(_on_seed_text_changed)
	_seed_input.text_submitted.connect(_seed_input.release_focus.unbind(1))
	for front: PlayerInteractable in [%CanalGate, %KilnOffice, %CoatShop]:
		front.player_in_range_changed.connect(_on_player_in_range_changed)
	%CanalGate.interacted.connect(_on_canal_gate_interacted)
	_office.interacted.connect(_on_kiln_office_interacted)
	_office.player_in_range_changed.connect(_on_office_range_changed)
	_shop.interacted.connect(_on_coat_shop_interacted)
	_shop.player_in_range_changed.connect(_on_shop_range_changed)
	%AcceptClear.pressed.connect(_accept_clear)
	%CancelClear.pressed.connect(_cancel_clear)
	%AcceptClear.focus_neighbor_top = %AcceptClear.get_path_to(_spin_button)
	%CancelClear.focus_neighbor_top = %CancelClear.get_path_to(_spin_button)
	%BuyCoat.pressed.connect(_buy_coat)
	%ContinueFreePlay.pressed.connect(_dismiss_end_card)
	_spinner.persuasion_resolved.connect(_resolve_spin)
	_spinner.persuasion_finished.connect(_on_spinner_finished)
	_check_demo_end()


func _refresh_progression() -> void:
	var rep: int = GameState.reputation_for(DEMO_BOSS)
	var proof: int = GameState.fresh_proof_for(DEMO_BOSS)
	_progression.text = (
		"Rank %d (%s) | SXP %d | Gold %d\nLeona Rep %d | Proof %d"
		% [GameState.rank(), GameState.rank_name(), GameState.xp, GameState.gold, rep, proof]
	)


static func resolve_seed_input(raw_text: String) -> int:
	var seed_text: String = raw_text.strip_edges()
	if seed_text.is_empty():
		GameState.forced_run_seed = -1
		return -1
	if seed_text.is_valid_int():
		var parsed: int = seed_text.to_int()
		if parsed >= 0:
			return parsed
	return -1


## The typed QA seed, or -1 so `SceneRouter` rolls a fresh one.
func requested_seed() -> int:
	return resolve_seed_input(_seed_input.text)


func _on_seed_text_changed(text: String) -> void:
	var digits: String = ""
	for character: String in text:
		if character.is_valid_int():
			digits += character
	if digits != text:
		_seed_input.text = digits
		_seed_input.caret_column = digits.length()


## Hands `interact` back to the world once the player reaches a front.
func _on_player_in_range_changed(in_range: bool) -> void:
	if in_range:
		_seed_input.release_focus()


func _on_canal_gate_interacted(_actor: Node3D) -> void:
	if _leaving:
		return
	_leaving = true
	var run_seed: int = requested_seed()
	dungeon_requested.emit(run_seed)
	if auto_route:
		SceneRouter.enter_dungeon(DEMO_DUNGEON, run_seed)


func _on_kiln_office_interacted(_actor: Node3D) -> void:
	_spinner.show()
	_office.prompt.hide()
	_refresh_office()
	kiln_office_opened.emit()


func _refresh_office() -> void:
	var contract_status: String
	var can_cancel: bool = GameState.active_contract == LEONA_CLEAR and not _leaving
	%AcceptClear.disabled = (
		GameState.active_contract != null or GameState.rank() < LEONA_CLEAR.min_rank
	)
	%AcceptClear.visible = not can_cancel
	%CancelClear.visible = can_cancel
	%CancelClear.disabled = not can_cancel
	var contract_button: Button = %CancelClear if can_cancel else %AcceptClear
	_spin_button.focus_neighbor_bottom = _spin_button.get_path_to(contract_button)
	if GameState.active_contract != null:
		contract_status = "Clear active: defeat %d, then extract alive." % LEONA_CLEAR.kill_quota
	elif GameState.rank() < LEONA_CLEAR.min_rank:
		contract_status = "Clear unlocks at Proven."
	else:
		contract_status = "Clear: defeat %d, then extract alive." % LEONA_CLEAR.kill_quota
	_spinner.set_reputation(GameState.reputation_for(DEMO_BOSS))
	var offer_status: String = _trade_status()
	_spinner.set_offer_available(offer_status.is_empty())
	if offer_status.is_empty():
		offer_status = "Spin with fresh proof to negotiate."
	_status.text = "Leona Valli: %s\n%s" % [contract_status, offer_status]
	_focus_panel_buttons([%AcceptClear, _spin_button, %CancelClear])


func _trade_status() -> String:
	if _spinner.spinning:
		return "Negotiation in progress."
	if _deal_signed():
		return "Deal signed. Glass Mile joins the Margin Office."
	if GameState.fresh_proof_for(DEMO_BOSS) == 0:
		if GameState.negotiation_resolved:
			return "No Deal. Complete another Clear for fresh proof."
		return "No fresh proof. Complete a Clear to spin."
	if not GameState.can_negotiate_with(DEMO_BOSS):
		return "Reach 20 Leona reputation to spin."
	return ""


func _accept_clear() -> void:
	if _spinner.visible and _office.player_in_range() and GameState.accept_contract(LEONA_CLEAR):
		_refresh_office()


func _cancel_clear() -> void:
	if (
		not _leaving
		and _spinner.visible
		and _office.player_in_range()
		and GameState.active_contract == LEONA_CLEAR
		and GameState.cancel_contract()
	):
		_refresh_office()


func _on_office_range_changed(in_range: bool) -> void:
	if not in_range and _spinner.visible:
		_spinner.hide()
		%AcceptClear.hide()
		%CancelClear.hide()
		_status.text = ""


func _resolve_spin(success: bool) -> void:
	if not GameState.consume_fresh_proof(DEMO_BOSS):
		return
	GameState.negotiation_resolved = true
	if success and not _deal_signed():
		GameState.territory_owners[GLASS_MILE] = String(DEMO_BOSS)
		GameState.credit(SIGNING_BONUS)
	_save_progress()
	_refresh_progression()
	_refresh_office()


func _on_spinner_finished(_success: bool) -> void:
	if _spinner.visible:
		_refresh_office()
	_check_demo_end()


func _on_coat_shop_interacted(_actor: Node3D) -> void:
	%BuyCoat.show()
	_shop.prompt.hide()
	_refresh_shop()
	coat_shop_opened.emit()


func _refresh_shop() -> void:
	var owned: bool = GameState.owned_items.has(MARGIN_COAT.item_id)
	var equipped: bool = GameState.appearance.outerwear_id == MARGIN_COAT.item_id
	%BuyCoat.disabled = (
		equipped if owned else not Wallet.can_spend(GameState.gold, MARGIN_COAT.price)
	)
	%BuyCoat.text = "Equip Margin Coat" if owned else "Buy Margin Coat: %d gold" % MARGIN_COAT.price
	_status.text = "%s - %d gold" % [MARGIN_COAT.display_name, MARGIN_COAT.price]
	if owned:
		_status.text = "Margin Coat equipped." if equipped else "Margin Coat owned."
	elif %BuyCoat.disabled:
		_status.text += "\nNot enough gold."
	_focus_panel_buttons([%BuyCoat])


func _focus_panel_buttons(buttons: Array[Button]) -> void:
	if %DemoEnd.visible:
		return
	for button: Button in buttons:
		if not button.disabled:
			button.grab_focus()
			return
	for button: Button in buttons:
		button.release_focus()


func _buy_coat() -> void:
	if not %BuyCoat.visible or not _shop.player_in_range():
		return
	if not GameState.owned_items.has(MARGIN_COAT.item_id) and not GameState.buy(MARGIN_COAT):
		return
	var appearance: CharacterAppearance = GameState.appearance.duplicate_appearance()
	appearance.outerwear_id = MARGIN_COAT.item_id
	GameState.set_appearance(appearance)
	_save_progress()
	_refresh_progression()
	_refresh_shop()
	_check_demo_end()


func _on_shop_range_changed(in_range: bool) -> void:
	if not in_range and %BuyCoat.visible:
		%BuyCoat.hide()
		_status.text = ""


func _deal_signed() -> bool:
	return GameState.territory_owners.get(GLASS_MILE, "") == String(DEMO_BOSS)


func _check_demo_end() -> void:
	if (
		GameState.demo_end_seen
		or GameState.rank() < TRUSTED_RANK
		or not GameState.negotiation_resolved
		or _spinner.spinning
		or not GameState.owned_items.has(MARGIN_COAT.item_id)
	):
		return
	%DemoRecap.text = (
		"Trusted Slayer | Margin Coat owned\n"
		+ ("Deal signed: Glass Mile changed hands." if _deal_signed() else "No Deal with Leona.")
	)
	%DemoEnd.show()
	%ContinueFreePlay.grab_focus()


func _dismiss_end_card() -> void:
	%DemoEnd.hide()
	GameState.demo_end_seen = true
	_save_progress()


func _save_progress() -> void:
	var error: Error = SaveManager.save_game()
	if error != OK:
		push_warning("Could not save Market progress: %s" % error_string(error))
