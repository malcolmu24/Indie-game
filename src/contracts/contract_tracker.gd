class_name ContractTracker
extends RefCounted

var definition: ContractDef
var kills: int = 0


func record_kill(tags: Array[StringName]) -> void:
	if (
		definition != null
		and (definition.required_tag.is_empty() or tags.has(definition.required_tag))
	):
		kills += 1


func completed(survived: bool) -> bool:
	return survived and definition != null and kills >= definition.kill_quota
