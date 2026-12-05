extends SceneTree

const MODEL_PATH := "res://assets/jarvis_blockout.glb"
const REQUIRED_ANIMATIONS := ["JARVIS_Idle", "JARVIS_Greeting"]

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

	if players.is_empty():
		_fail("No AnimationPlayer was imported.")
		return

	var available_animations: Array[String] = []
	for player in players:
		for animation_name in player.get_animation_list():
			available_animations.append(animation_name)

	for required_name in REQUIRED_ANIMATIONS:
		var found := false
		for player in players:
			if player.has_animation(required_name):
				found = true
				player.play(required_name)
				await process_frame
				if not player.is_playing():
					_fail("Animation did not start playing: " + required_name)
					return
				break
		if not found:
			_fail("Missing animation " + required_name + ". Imported: " + str(available_animations))
			return

	print("JARVIS_GODOT_SMOKE_TEST_PASSED")
	print("Skeletons: ", skeletons.size(), "; bones: ", total_bones)
	print("Mesh instances: ", meshes.size())
	print("Animation players: ", players.size())
	print("Animations: ", available_animations)
	quit(0)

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
