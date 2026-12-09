class_name SpinnerMath
extends RefCounted

const BIN_COUNT: int = 10000


static func target_bins(config: PersuasionConfig, reputation: int) -> int:
	var bins: int = config.base_bins + reputation * config.bins_per_reputation
	return clampi(bins - 100 * config.penalty_points, config.minimum_bins, config.maximum_bins)


static func section_degrees(bins: int) -> float:
	return 360.0 * float(bins) / BIN_COUNT


static func landed_degrees(draw: int) -> float:
	return 360.0 * (float(draw) + 0.5) / BIN_COUNT


static func spin_end_degrees(draw: int, turns: int) -> float:
	return 360.0 * turns + landed_degrees(draw)


static func bin_at_pointer(degrees: float) -> int:
	return floori(fposmod(degrees, 360.0) * BIN_COUNT / 360.0)


static func succeeds(draw: int, bins: int) -> bool:
	return draw >= 0 and draw < bins
