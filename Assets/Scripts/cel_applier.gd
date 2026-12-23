extends Node
#Legt den Cel-Shader automatisch auf jedes Mesh, das in die Szene kommt.
#Damit gibt es genau eine Stelle fuer den Look statt Materialien pro Objekt.
#Ausnahme: Objekte in der Gruppe "cel_off" bleiben, wie sie sind.

const Converter := preload("res://Assets/Scripts/cel_material_converter.gd")
const IGNORE_GROUP := "cel_off"

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	#Die Startszene steht schon, bevor der Autoload seine _ready bekommt
	_convert_current_scene.call_deferred()

func _convert_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene != null:
		Converter.convert_tree(scene)

func _on_node_added(node: Node) -> void:
	if not node is MeshInstance3D:
		return
	if _is_ignored(node):
		return
	Converter.convert_mesh(node)

func _is_ignored(node: Node) -> bool: #Gruppe auch an einem Elternknoten erlaubt
	var current := node
	while current != null:
		if current.is_in_group(IGNORE_GROUP):
			return true
		current = current.get_parent()
	return false
