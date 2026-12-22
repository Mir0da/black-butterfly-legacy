extends StaticBody3D

@export var phone_lid: Node3D #tauchen im Inspector auf 
@export var handset: Node3D #Hörer
@export var snap_point: Node3D #Der Punkt an dem die C4 landen wird
@export var open_angle:= 95.0 
@export var unlocked := false

signal bomb_placed #Signal an den Game Manager

var is_open := false
var _busy := false #Für die Animation

func _ready() -> void: # Beim Starten hörer an den Deckel hängen
	if handset and phone_lid:
		handset.reparent(phone_lid)

func interact(grabber) -> void: #Aufgerufen wenn Raycast trifft
	if not unlocked or _busy:
		return
	if is_open and _holds_c4(grabber): #C4 reinlegen
		_place(grabber)
		return
	_toggle_phone_lid() # Deckel auf oder zu
	
func _holds_c4(grabber) -> bool: 
	return grabber.heldItem != null and grabber.heldItem.item_id == &"c4" #C4 in der Hand?
		
func _toggle_phone_lid() -> void:
	is_open = not is_open
	_busy = true
	var target := deg_to_rad(open_angle) if is_open else 0.0 #Umrechnen
	var tw := create_tween() #Animiert Wert über Zeit
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT) #Mechanische Bewegung schön machen. Federt
	tw.tween_property(phone_lid, "rotation:z", target, 0.45)
	await tw.finished
	_busy = false
	
func _place (grabber) -> void:
	unlocked = false
	var item: Item = grabber.release_held_item() #Grabber gibt das gehaltene Item zurück
	item.freeze = true #Physik anhalten damit c4 nicht direkt rausfliegt 
	item.collision_layer = 0 #Auf welchen Ebenen sichtbar für andere. Kollision raus
	item.collision_mask = 0 #welche ebenen sieht man	
	item.reparent(snap_point) #Item wir dunter SnapPoint gehangen
	item.transform = Transform3D.IDENTITY #Item auf die Position
	await get_tree().create_timer(0.5).timeout
	await _toggle_phone_lid()
	bomb_placed.emit()
		
func get_prompt(grabber) -> String:
	if not unlocked or _busy:
		return ""
	if not is_open:
		return "E - Open telephone"
	if _holds_c4(grabber):
		return "E - Insert C4"
	return "E - Close telephone"
