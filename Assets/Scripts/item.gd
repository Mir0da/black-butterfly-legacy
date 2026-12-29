class_name Item
extends RigidBody3D
#Gegenstand zum Aufheben. Auf Root von jeder Gegenstand-Szene legen

#Hier ist dann ne eindeutige Kennung
@export var item_id := ""


func _ready() -> void:
	add_to_group("reconstruction_items")
