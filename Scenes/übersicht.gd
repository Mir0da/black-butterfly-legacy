extends Control


func _ready() -> void:
	var result := GameState.consume_reconstruction_result()

	if not result.is_empty():
		print("[StoryOverview] Rekonstruktionsergebnis: ", result)
