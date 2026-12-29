extends Area3D

@export var target_scene: PackedScene
@export var reconstruction_manager: ReconstructionManager


func _on_body_entered(body: Node3D) -> void:
	print("[Portal] Body entered: ", body.name)

	if body.is_in_group("player") and target_scene != null:
		print("[Portal] Spieler erkannt")

		if is_instance_valid(reconstruction_manager):
			print("[Portal] ReconstructionManager gefunden")

			var success := reconstruction_manager.submit_reconstruction()

			print("[Portal] Rekonstruktion: ", success)
		else:
			print("[Portal] ReconstructionManager fehlt!")

		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

		print("[Portal] Szenenwechsel")

		get_tree().call_deferred(
			"change_scene_to_packed",
			target_scene
		)
