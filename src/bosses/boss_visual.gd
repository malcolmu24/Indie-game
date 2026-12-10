class_name BossVisual
extends PosedVisual

## Boss graybox poses. Leona holds still and exact; her one gesture presents the ledger and taps
## it with her free hand.

const R := Vector3.ZERO
const POSES: Dictionary = {
	&"boss_leona":
	{
		&"idle":
		[
			2.0,
			true,
			{
				"Body": [[0.0, R, R], [1.0, R, Vector3(0, -0.004, 0)], [2.0, R, R]],
				"Body/ArmGesture": [[0.0, R, R], [1.0, Vector3(3, 0, 0), R], [2.0, R, R]],
			}
		],
		&"gesture":
		[
			1.2,
			false,
			{
				"Body/ArmLedger":
				[
					[0.0, R, R],
					[0.3, Vector3(28, -20, -10), R],
					[0.9, Vector3(28, -20, -10), R],
					[1.2, R, R]
				],
				"Body/ArmGesture":
				[
					[0.0, R, R],
					[0.35, Vector3(62, 0, -38), R],
					[0.5, Vector3(55, 0, -42), R],
					[0.65, Vector3(62, 0, -38), R],
					[0.9, Vector3(55, 0, -42), R],
					[1.2, R, R]
				],
			}
		],
	},
}


func _poses() -> Dictionary:
	return POSES.get(library_name, {})
