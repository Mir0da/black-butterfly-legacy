extends Node3D
#Spieler kann Gegenstand aufnehmen und wegschmeißen!

@export var hold_speed :=15.0 #Schneel Hand folgen
@export var throw_speed := 4.0 #Starker Wurf?
@export var prompt_label: Label 
@export var highlight_material: Material

#Kind-Nodes und Spieler, beim Start holen
@onready var ray: RayCast3D = $InteractRay #Augen: was schaue ich an
@onready var hold_point: Marker3D = $HoldPoint #Griff
@onready var player := owner as CollisionObject3D #Root

var heldItem: Item = null
var _highlighted: Node = null #Das was gerade nen Umriss bekommt

func _ready() -> void:
	ray.add_exception(player)
	if not prompt_label:
		push_error("Grabber: Prompt Label ist im Inspector leer")

func _unhandled_input(event: InputEvent) -> void:
	#E macht aufheben
	if event.is_action_pressed("interact"):
		_on_interact()
	#Q schmeißt das Objekt
	elif event.is_action_pressed("throw") and heldItem:
		throw_held()
		
func _on_interact() -> void: # Erst benutzen, sonst aufheben
	if ray.is_colliding():
		var target := ray.get_collider()
		if target.has_method("interact"):
			target.interact(self)
			return
	if heldItem == null:
		try_pick_up()

func _physics_process(delta: float) -> void:
	#Gehaltenes Item angenehm zum HoldPoint ziehen
	if heldItem:
		var weight := clampf(hold_speed * delta, 0.0, 1.0)
		heldItem.global_transform = heldItem.global_transform.interpolate_with(hold_point.global_transform, weight)
	if prompt_label:
		prompt_label.text = _get_prompt()
	_update_highlight()
		
func try_pick_up() -> void:
	#Wenn Strahl (dieser Raycast) nichts trifft dann abbrechen
	if not ray.is_colliding():
		return
	var item := ray.get_collider() as Item
	if item == null:
		return 
	heldItem = item
	#Damit pausiert man die Physics, solange es gehalten wird
	heldItem.freeze = true 
	#Es soll nicht gegen den eigenen Körper stoßen
	heldItem.add_collision_exception_with(player)
	ray.add_exception(heldItem) #Strahl geht durch das Item
	
func throw_held() -> void:
	heldItem.freeze = false
	#Kollision wieder normal
	heldItem.remove_collision_exception_with(player)
	ray.remove_exception(heldItem)
	#In Blickrichtung loslassen
	heldItem.linear_velocity = -global_basis.z * throw_speed
	heldItem=null
	
func release_held_item() -> Item:
	var item := heldItem
	if item == null:
		return null
	item.remove_collision_exception_with(player)
	ray.remove_exception(item) #Strahl kann das Item wieder treffen
	heldItem = null
	return item

func _get_prompt() -> String: #Text zu dem was ich gerade anschaue
	if not ray.is_colliding():
		return ""
	var target := ray.get_collider()
	if target.has_method("get_prompt"):
		return target.get_prompt(self) # Objekt gibt seinen eigenen Text
	if target is Item and heldItem == null:
		return "E - Pick up item"
	return ""
	
func _update_highlight() -> void:
	var target: Node = null
	if _get_prompt() != "": #Nur wenn man etwas machen kann
		target = ray.get_collider()
	if target == _highlighted:
		return
	if is_instance_valid(_highlighted):
		_set_outline(_highlighted, null) #Altes Objekt umriss aus
	if target:
		_set_outline(target, highlight_material) # Neues Objekt umriss an
	_highlighted = target

func _set_outline(node: Node, mat: Material) -> void: # Macht den Umriss aus oder an
	for mesh in node.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = mat
