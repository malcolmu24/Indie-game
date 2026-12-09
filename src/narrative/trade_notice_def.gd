class_name TradeNoticeDef
extends Resource

@export var notice_id: StringName
@export var territory: TerritoryDef
@export var board_title: String

@export_group("Unsigned board")
@export_multiline var unsigned_entry: String

@export_group("Signed board")
@export var signed_headline: String
@export_multiline var signed_entry: String
@export var rival_name: String
@export_multiline var rival_reaction: String

@export_group("End card")
@export_multiline var recap_signed: String
@export_multiline var recap_unsigned: String


func board_lines(signed: bool) -> PackedStringArray:
	if not signed:
		return PackedStringArray([board_title, unsigned_entry])
	return PackedStringArray(
		[board_title, signed_headline, signed_entry, "%s: %s" % [rival_name, rival_reaction]]
	)


func recap(signed: bool) -> String:
	return recap_signed if signed else recap_unsigned
