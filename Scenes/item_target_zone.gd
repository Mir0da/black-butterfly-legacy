extends Area3D

@export var required_item_id: String = ""
@export var velocity_threshold: float = 0.1

func is_satisfied() -> bool:
	for body in get_overlapping_bodies():
		if body is Item:
			if body.item_id == required_item_id:
				if not body.freeze:
					if body.linear_velocity.length() < velocity_threshold:
						if body.angular_velocity.length() < velocity_threshold:
							return true

	return false
