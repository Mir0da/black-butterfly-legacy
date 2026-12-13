extends Area3D

@export var target_scene: PackedScene
@export var reconstruction_manager: ReconstructionManager

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and target_scene != null:

		if is_instance_valid(reconstruction_manager):
			reconstruction_manager.submit_reconstruction()

		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

		get_tree().call_deferred(
			"change_scene_to_packed",
			target_scene
		)
