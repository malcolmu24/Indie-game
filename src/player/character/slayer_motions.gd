extends RefCounted

const ACTIONS := [&"attack", &"hit", &"dodge"]


static func setup(tree: AnimationTree, player: AnimationPlayer, skeleton: Skeleton3D) -> void:
	var library := AnimationLibrary.new()
	var idle := [
		[0.0, {}],
		[0.5, {&"chest": Vector3(2, 2, 0), &"head": Vector3(-2, -2, 0)}],
		[1.0, {}],
	]
	library.add_animation(&"idle", _clip(skeleton, 1.9, idle, true))
	library.add_animation(&"walk", _stride(skeleton, 0.88, 23.0))
	library.add_animation(&"run", _stride(skeleton, 0.58, 41.0))
	library.add_animation(&"attack", _attack(skeleton))
	library.add_animation(&"hit", _hit(skeleton))
	library.add_animation(&"dodge", _dodge(skeleton))
	player.add_animation_library(&"", library)
	tree.tree_root = _blend_tree()
	tree.active = true


static func _blend_tree() -> AnimationNodeBlendTree:
	var tree := AnimationNodeBlendTree.new()
	var locomotion := AnimationNodeBlendSpace1D.new()
	locomotion.min_space = 0.0
	locomotion.max_space = 1.0
	locomotion.add_blend_point(_animation_node(&"idle"), 0.0, -1, &"idle")
	locomotion.add_blend_point(_animation_node(&"walk"), 0.5, -1, &"walk")
	locomotion.add_blend_point(_animation_node(&"run"), 1.0, -1, &"run")
	tree.add_node(&"locomotion", locomotion, Vector2(0, 0))
	tree.add_node(&"stride_rate", AnimationNodeTimeScale.new(), Vector2(185, 0))
	tree.connect_node(&"stride_rate", 0, &"locomotion")
	var base := &"stride_rate"
	for i: int in ACTIONS.size():
		var action: StringName = ACTIONS[i]
		var clip_node := StringName("%s_clip" % action)
		var one_shot := AnimationNodeOneShot.new()
		one_shot.fadein_time = 0.04
		one_shot.fadeout_time = 0.08
		one_shot.sync = true
		tree.add_node(clip_node, _animation_node(action), Vector2(i * 240, 180))
		tree.add_node(action, one_shot, Vector2((i + 2) * 240, 0))
		tree.connect_node(action, 0, base)
		tree.connect_node(action, 1, clip_node)
		base = action
	tree.connect_node(&"output", 0, base)
	tree.set_node_position(&"output", Vector2(1200, 0))
	return tree


static func _animation_node(id: StringName) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = id
	return node


static func _clip(
	skeleton: Skeleton3D, length: float, frames: Array, loop: bool = false
) -> Animation:
	var clip := Animation.new()
	clip.length = length
	clip.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	for i: int in skeleton.get_bone_count():
		var bone := skeleton.get_bone_name(i)
		var track := clip.add_track(Animation.TYPE_ROTATION_3D)
		clip.track_set_path(track, NodePath("Skeleton3D:%s" % bone))
		var rest := Vector3.ZERO
		if bone == &"upper_arm_l":
			rest.z = -6.0
		elif bone == &"upper_arm_r":
			rest.z = 6.0
		for frame: Array in frames:
			var pose: Vector3 = frame[1].get(bone, Vector3.ZERO) + rest
			var rotation := Quaternion.from_euler(pose * (PI / 180.0))
			clip.rotation_track_insert_key(track, frame[0] * length, rotation)
	var hips_track := clip.add_track(Animation.TYPE_POSITION_3D)
	clip.track_set_path(hips_track, NodePath("Skeleton3D:hips"))
	var rest_hips := skeleton.get_bone_rest(skeleton.find_bone(&"hips")).origin
	for frame: Array in frames:
		var offset: Vector3 = frame[2] if frame.size() > 2 else Vector3.ZERO
		clip.position_track_insert_key(hips_track, frame[0] * length, rest_hips + offset)
	return clip


static func _stride(skeleton: Skeleton3D, length: float, stride: float) -> Animation:
	var frames: Array = []
	for step: int in 8 + 1:
		var phase := float(step) / 8.0
		var swing := sin(phase * TAU)
		var lag := cos(phase * TAU)
		(
			frames
			. append(
				[
					phase,
					{
						&"chest": Vector3(-stride * 0.22, swing * 6, 0),
						&"thigh_l": Vector3(stride * swing, 0, 0),
						&"thigh_r": Vector3(-stride * swing, 0, 0),
						&"shin_l": Vector3(-maxf(0, lag) * stride, 0, 0),
						&"shin_r": Vector3(-maxf(0, -lag) * stride, 0, 0),
						&"upper_arm_l": Vector3(-swing * stride * 0.8, 0, 0),
						&"upper_arm_r": Vector3(swing * stride * 0.8, 0, 0),
						&"forearm_l": Vector3(stride * 0.6, 0, 0),
						&"forearm_r": Vector3(stride * 0.6, 0, 0),
					},
					Vector3(0, absf(swing) * 0.032 - 0.025, 0),
				]
			)
		)
	return _clip(skeleton, length, frames, true)


static func _attack(skeleton: Skeleton3D) -> Animation:
	var frames := [
		[0.0, {}],
		[
			0.31,
			{
				&"chest": Vector3(0, 29, -8),
				&"upper_arm_r": Vector3(-35, 0, 61),
				&"forearm_r": Vector3(68, 0, 0),
			}
		],
		[
			0.51,
			{
				&"chest": Vector3(-12, -38, 4),
				&"upper_arm_r": Vector3(84, -19, 20),
				&"forearm_r": Vector3(14, 0, -16),
				&"thigh_l": Vector3(17, 0, 0),
			}
		],
		[0.69, {&"chest": Vector3(-8, -22, 4), &"upper_arm_r": Vector3(51, -22, -10)}],
		[1.0, {}],
	]
	var clip := _clip(skeleton, 0.55, frames)
	var track := clip.add_track(Animation.TYPE_METHOD)
	clip.track_set_path(track, NodePath("."))
	clip.track_insert_key(track, 0.20, {"method": &"_set_attack_window", "args": [true]})
	clip.track_insert_key(track, 0.34, {"method": &"_set_attack_window", "args": [false]})
	return clip


static func _hit(skeleton: Skeleton3D) -> Animation:
	return _clip(
		skeleton,
		0.36,
		[
			[0.0, {}],
			[
				0.26,
				{
					&"chest": Vector3(23, 13, -8),
					&"head": Vector3(17, 0, 0),
					&"upper_arm_l": Vector3(-18, 0, -12),
					&"upper_arm_r": Vector3(-15, 0, 17),
				},
				Vector3(0, -0.04, 0.03)
			],
			[1.0, {}],
		]
	)


static func _dodge(skeleton: Skeleton3D) -> Animation:
	var tuck := {
		&"hips": Vector3(-28, 0, -19),
		&"chest": Vector3(-19, 0, 0),
		&"head": Vector3(-18, 0, 0),
		&"thigh_l": Vector3(57, 0, 0),
		&"thigh_r": Vector3(49, 0, 0),
		&"shin_l": Vector3(-79, 0, 0),
		&"shin_r": Vector3(-76, 0, 0),
		&"forearm_l": Vector3(60, 0, 0),
		&"forearm_r": Vector3(74, 0, 0),
	}
	return _clip(
		skeleton,
		0.46,
		[
			[0.0, {}],
			[0.23, tuck, Vector3(-0.085, -0.19, 0)],
			[0.62, tuck, Vector3(-0.1, -0.26, -0.13)],
			[1.0, {}],
		]
	)
