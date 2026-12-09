class_name SlayerRank
extends Resource

@export var thresholds: PackedInt32Array = PackedInt32Array([0])


func for_xp(xp: int) -> int:
	var rank: int = 0
	for threshold: int in thresholds:
		if xp < threshold:
			break
		rank += 1
	return rank
