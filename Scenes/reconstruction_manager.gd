extends Node

class_name ReconstructionManager

@export var event_id: String = ""
@export var conditions: Array[Node] = []

var all_satisfied: bool = false

func _ready() -> void:
	restore_item_states.call_deferred()

func _physics_process(_delta: float) -> void:
	var current_state := check_conditions()

	if current_state != all_satisfied:
		all_satisfied = current_state

		if all_satisfied:
			print("Alle Rekonstruktionsbedingungen erfüllt!")
		else:
			print("Rekonstruktion unvollständig!")


func check_conditions() -> bool:
	if conditions.is_empty():
		return false

	for condition in conditions:
		if not is_instance_valid(condition):
			return false

		if not condition.has_method("is_satisfied"):
			return false

		if not condition.is_satisfied():
			return false

	return true
	
func submit_reconstruction() -> bool:
	var success := check_conditions()
	
	save_item_states()

	GameState.set_reconstruction_result(event_id, success)

	if success:
		GameState.complete_event(event_id)
		print("Rekonstruktion erfolgreich!")
	else:
		print("Rekonstruktion fehlgeschlagen!")

	return success
	
func save_item_states() -> void:
	for node in get_tree().get_nodes_in_group("reconstruction_items"):
		if node is Item:
			if node.item_id.is_empty():
				push_warning("Item ohne ID: " + node.name)
				continue

			GameState.save_item_state(
				event_id,
				node.item_id,
				node.global_transform
			)

	print("[ReconstructionManager] Item-Zustände gespeichert")
	
func restore_item_states() -> void:
	var saved_states := GameState.get_item_states(event_id)

	for node in get_tree().get_nodes_in_group("reconstruction_items"):
		if node is Item:
			if saved_states.has(node.item_id):
				node.global_transform = saved_states[node.item_id]

				node.linear_velocity = Vector3.ZERO
				node.angular_velocity = Vector3.ZERO

	print("[ReconstructionManager] Item-Zustände wiederhergestellt")
