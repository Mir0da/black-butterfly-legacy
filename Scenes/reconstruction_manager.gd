extends Node

class_name ReconstructionManager

@export var event_id: String = ""
@export var conditions: Array[Node] = []

var all_satisfied: bool = false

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
	if check_conditions():
		GameState.complete_event(event_id)
		print("Rekonstruktion erfolgreich!")
		return true

	print("Rekonstruktion fehlgeschlagen!")
	return false
