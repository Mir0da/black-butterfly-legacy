extends Node

var completed_events: Dictionary = {}
var last_reconstruction_result: Dictionary = {}
var saved_item_states: Dictionary = {}


func set_reconstruction_result(event_id: String, success: bool) -> void:
	last_reconstruction_result = {
		"event_id": event_id,
		"success": success
	}


func consume_reconstruction_result() -> Dictionary:
	var result := last_reconstruction_result.duplicate()
	last_reconstruction_result.clear()
	return result

func complete_event(event_id: String) -> void:
	completed_events[event_id] = true

func is_event_completed(event_id: String) -> bool:
	return completed_events.get(event_id, false)
	
func save_item_state(
	event_id: String,
	item_id: String,
	item_transform: Transform3D
) -> void:

	if not saved_item_states.has(event_id):
		saved_item_states[event_id] = {}

	saved_item_states[event_id][item_id] = item_transform


func get_item_states(event_id: String) -> Dictionary:
	return saved_item_states.get(event_id, {})
