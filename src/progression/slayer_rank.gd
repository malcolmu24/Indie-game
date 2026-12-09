class_name SlayerRank
extends Resource

@export var thresholds: PackedInt32Array = PackedInt32Array([0])
@export var names: PackedStringArray = PackedStringArray(["Unknown"])


func for_xp(xp: int) -> int:
	var clamped_xp: int = maxi(xp, 0)
	var rank: int = 0
	for threshold: int in thresholds:
		if clamped_xp < threshold:
			break
		rank += 1
	return maxi(rank, 1)


func name_for_rank(rank: int) -> String:
	var index: int = rank - 1
	if index < 0 or index >= names.size():
		return ""
	return names[index]


func name_for_xp(xp: int) -> String:
	return name_for_rank(for_xp(xp))


func next_threshold(xp: int) -> int:
	var current_rank: int = for_xp(xp)
	if current_rank >= thresholds.size():
		return -1
	return thresholds[current_rank]


func is_monotonic() -> bool:
	if thresholds.is_empty() or thresholds[0] != 0:
		return false
	if names.size() != thresholds.size():
		return false
	for index: int in range(1, thresholds.size()):
		if thresholds[index] <= thresholds[index - 1]:
			return false
	for label: String in names:
		if label.is_empty():
			return false
	return true
