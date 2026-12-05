extends SceneTree

const MODEL_PATH := "res://assets/jarvis_blockout.glb"
const REQUIRED_ANIMATIONS := ["JARVIS_Idle", "JARVIS_Greeting", "JARVIS_Shoulder_L_Bend_Test", "JARVIS_Shoulder_R_Bend_Test", "JARVIS_Elbow_L_Bend_Test", "JARVIS_Elbow_R_Bend_Test", "JARVIS_Wrist_L_Bend_Test", "JARVIS_Wrist_R_Bend_Test", "JARVIS_Hip_L_Bend_Test", "JARVIS_Hip_R_Bend_Test", "JARVIS_Knee_L_Bend_Test", "JARVIS_Knee_R_Bend_Test", "JARVIS_Ankle_L_Bend_Test", "JARVIS_Ankle_R_Bend_Test", "JARVIS_Face_Neutral", "JARVIS_Face_Smile", "JARVIS_Face_SpeechOpen", "JARVIS_Mouth_Neutral", "JARVIS_Mouth_Smile", "JARVIS_Mouth_SpeechOpen"]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		_fail("Could not load imported GLB as PackedScene: " + MODEL_PATH)
		return

	var model := packed.instantiate()
	root.add_child(model)
	await process_frame

	var skeletons: Array[Skeleton3D] = []
	var players: Array[AnimationPlayer] = []
	var meshes: Array[MeshInstance3D] = []
	var found_morph_targets: Array[String] = []
	_collect_nodes(model, skeletons, players, meshes)

	if skeletons.is_empty():
		_fail("No Skeleton3D was imported from the GLB.")
		return

	var total_bones := 0
	for skeleton in skeletons:
		total_bones += skeleton.get_bone_count()
	if total_bones == 0:
		_fail("Imported Skeleton3D has no bones.")
		return

	if meshes.is_empty():
		_fail("No MeshInstance3D nodes were imported.")
		return

	for mesh_instance in meshes:
		if mesh_instance.mesh is ArrayMesh:
			var array_mesh := mesh_instance.mesh as ArrayMesh
			for shape_index in range(array_mesh.get_blend_shape_count()):
				found_morph_targets.append(array_mesh.get_blend_shape_name(shape_index))
	for required_shape in ["FaceSmile", "FaceJawOpen", "MouthOpen", "MouthSmile"]:
		if not found_morph_targets.has(required_shape):
			_fail("Missing imported facial morph target " + required_shape + ". Imported: " + str(found_morph_targets))
			return

	if players.is_empty():
		_fail("No AnimationPlayer was imported.")
		return

	var available_animations: Array[String] = []
	for player in players:
		for animation_name in player.get_animation_list():
			available_animations.append(animation_name)

	for required_name in REQUIRED_ANIMATIONS:
		var matched_player: AnimationPlayer = null
		var matched_animation := ""
		for player in players:
			for imported_name in player.get_animation_list():
				if imported_name == required_name or imported_name.ends_with("/" + required_name):
					matched_player = player
					matched_animation = imported_name
					break
			if matched_player != null:
				break
		if matched_player == null:
			_fail("Missing animation " + required_name + ". Imported: " + str(available_animations))
			return

		matched_player.play(matched_animation)
		await process_frame
		if not matched_player.is_playing():
			_fail("Animation did not start playing: " + matched_animation)
			return

	# Verify that facial clips change actual imported blend-shape weights,
	# not merely that AnimationPlayer accepts their names.
	var facial_checks := [
		{"animation": "JARVIS_Face_Smile", "shape": "FaceSmile"},
		{"animation": "JARVIS_Face_SpeechOpen", "shape": "FaceJawOpen"},
		{"animation": "JARVIS_Mouth_Smile", "shape": "MouthSmile"},
		{"animation": "JARVIS_Mouth_SpeechOpen", "shape": "MouthOpen"}
	]
	for check in facial_checks:
		if not _verify_morph_playback(players, meshes, check.animation, check.shape):
			return

	# Verify actual imported skeletal rotations at the elbow and knee pivots.
	var articulation_checks := [
		{"animation": "JARVIS_Shoulder_L_Bend_Test", "bone": "upper_arm.L"},
		{"animation": "JARVIS_Shoulder_R_Bend_Test", "bone": "upper_arm.R"},
		{"animation": "JARVIS_Elbow_L_Bend_Test", "bone": "forearm.L"},
		{"animation": "JARVIS_Elbow_R_Bend_Test", "bone": "forearm.R"},
		{"animation": "JARVIS_Wrist_L_Bend_Test", "bone": "hand.L"},
		{"animation": "JARVIS_Wrist_R_Bend_Test", "bone": "hand.R"},
		{"animation": "JARVIS_Hip_L_Bend_Test", "bone": "thigh.L"},
		{"animation": "JARVIS_Hip_R_Bend_Test", "bone": "thigh.R"},
		{"animation": "JARVIS_Knee_L_Bend_Test", "bone": "shin.L"},
		{"animation": "JARVIS_Knee_R_Bend_Test", "bone": "shin.R"},
		{"animation": "JARVIS_Ankle_L_Bend_Test", "bone": "foot.L"},
		{"animation": "JARVIS_Ankle_R_Bend_Test", "bone": "foot.R"}
	]
	for check in articulation_checks:
		if not _verify_bone_playback(skeletons, players, check.animation, check.bone):
			return

	print("JARVIS_GODOT_SMOKE_TEST_PASSED")
	print("Skeletons: ", skeletons.size(), "; bones: ", total_bones)
	print("Mesh instances: ", meshes.size())
	print("Animation players: ", players.size())
	print("Animations: ", available_animations)
	print("Facial morph targets: ", found_morph_targets)
	quit(0)


func _verify_morph_playback(players: Array[AnimationPlayer], meshes: Array[MeshInstance3D], animation_name: String, shape_name: String) -> bool:
	for player in players:
		for imported_name in player.get_animation_list():
			if imported_name != animation_name and not imported_name.ends_with("/" + animation_name):
				continue
			var animation := player.get_animation(imported_name)
			player.play(imported_name)
			player.seek(animation.length * 0.5, true)
			for mesh_instance in meshes:
				if mesh_instance.mesh == null:
					continue
				for shape_index in range(mesh_instance.mesh.get_blend_shape_count()):
					if mesh_instance.mesh.get_blend_shape_name(shape_index) == shape_name:
						var weight := mesh_instance.get_blend_shape_value(shape_index)
						if weight <= 0.4:
							_fail(animation_name + " did not deform " + shape_name + "; weight=" + str(weight))
							return false
						print("Facial playback verified: ", animation_name, " -> ", shape_name, " = ", weight)
						return true
			_fail("Animation " + animation_name + " has no imported morph target " + shape_name)
			return false
	_fail("Animation not found for facial playback check: " + animation_name)
	return false


func _verify_bone_playback(skeletons: Array[Skeleton3D], players: Array[AnimationPlayer], animation_name: String, bone_name: String) -> bool:
	for player in players:
		for imported_name in player.get_animation_list():
			if imported_name != animation_name and not imported_name.ends_with("/" + animation_name):
				continue
			player.play(imported_name)
			var animation := player.get_animation(imported_name)
			player.seek(animation.length * 0.5, true)
			for skeleton in skeletons:
				var bone_index := skeleton.find_bone(bone_name)
				if bone_index < 0:
					continue
				var pose_rotation := skeleton.get_bone_pose_rotation(bone_index)
				var angle := pose_rotation.angle_to(Quaternion.IDENTITY)
				if angle <= 0.20:
					_fail(animation_name + " did not rotate " + bone_name + "; angle=" + str(angle))
					return false
				print("Joint playback verified: ", animation_name, " -> ", bone_name, " = ", angle, " rad")
				return true
			_fail("Bone not found for articulation check: " + bone_name)
			return false
	_fail("Animation not found for articulation check: " + animation_name)
	return false


func _collect_nodes(node: Node, skeletons: Array[Skeleton3D], players: Array[AnimationPlayer], meshes: Array[MeshInstance3D]) -> void:
	if node is Skeleton3D:
		skeletons.append(node as Skeleton3D)
	if node is AnimationPlayer:
		players.append(node as AnimationPlayer)
	if node is MeshInstance3D:
		meshes.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_nodes(child, skeletons, players, meshes)

func _fail(message: String) -> void:
	push_error("JARVIS_GODOT_SMOKE_TEST_FAILED: " + message)
	quit(1)
