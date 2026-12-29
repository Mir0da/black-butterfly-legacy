extends Control

@export_group("Event")
@export var event_id: String = ""
@export var event_number: int = 1
@export var requires_reconstruction: bool = false

@export_group("Initial Card Content")
@export var event_title: String = ""
@export_multiline var event_description: String = ""
@export var event_image: Texture2D

@export_group("Reconstructed Card Content")
@export var reconstructed_title: String = ""
@export_multiline var reconstructed_description: String = ""
@export var reconstructed_image: Texture2D
@export_file("*.tscn") var reconstruction_scene: String

@export_group("Hover Animation")

@export var max_rotation_x: float = 20.0
@export var max_rotation_y: float = 35.0
@export var hover_scale: float = 1.08
@export var animation_speed: float = 12.0

@export_group("Card Appearance")

@export var known_border_color: Color = Color("#778392")
@export var known_background_color: Color = Color("#30353d")

@export var unknown_border_color: Color = Color("#a181c9")
@export var unknown_background_color: Color = Color("#30263e")

@export var reconstructed_border_color: Color = Color("#76b49b")
@export var reconstructed_background_color: Color = Color("#293b35")

@export var border_width: int = 4

@onready var card_content: PanelContainer = $CardViewport/CardContent
@onready var card_viewport: SubViewport = $CardViewport
@onready var card_display: TextureRect = $CardDisplay

@onready var number_label: Label = $CardViewport/CardContent/MarginContainer/VBoxContainer/EventNumber

@onready var title_label: Label = $CardViewport/CardContent/MarginContainer/VBoxContainer/EventTitle

@onready var description_label: Label = $CardViewport/CardContent/MarginContainer/VBoxContainer/EventDescription

@onready var image_rect: TextureRect = $CardViewport/CardContent/MarginContainer/VBoxContainer/EventImage

var shader_material: ShaderMaterial
var is_hovered: bool = false

var current_rotation: Vector2 = Vector2.ZERO
var current_scale: float = 1.0
var current_mouse_uv := Vector2(0.5, 0.5)
var current_hover: float = 0.0


func _ready() -> void:
	card_display.texture = card_viewport.get_texture()

	# Jede Karte erhält ihre eigene Materialinstanz
	shader_material = card_display.material.duplicate() as ShaderMaterial
	card_display.material = shader_material

	shader_material.set_shader_parameter(
		"aspect_ratio",
		float(card_viewport.size.x) / card_viewport.size.y
	)

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	update_card_content()
	update_card_appearance()


func _process(delta: float) -> void:
	var target_rotation := Vector2.ZERO
	var target_scale := 1.0
	var target_mouse_uv := Vector2(0.5, 0.5)
	var target_hover := 0.0

	if is_hovered:
		# Mausposition auf einen Bereich von -1 bis +1 normieren
		var mouse_pos := get_local_mouse_position()
		var normalized := (mouse_pos / size) * 2.0 - Vector2.ONE

		normalized = normalized.clamp(
			-Vector2.ONE,
			Vector2.ONE
		)

		target_rotation.x = -normalized.y * max_rotation_x
		target_rotation.y = normalized.x * max_rotation_y

		target_scale = hover_scale
		
		shader_material.set_shader_parameter(
			"display_size", card_display.size
		)
		
		target_mouse_uv = (mouse_pos / size).clamp(
			Vector2.ZERO, Vector2.ONE
		)

		target_hover = 1.0

	# Framerateunabhängige Interpolation
	var weight := 1.0 - exp(-animation_speed * delta)

	current_rotation = current_rotation.lerp(
		target_rotation, weight
	)

	current_scale = lerpf(
		current_scale, target_scale, weight
	)

	# Rotation an den Shader übergeben
	shader_material.set_shader_parameter(
		"rotation_x", current_rotation.x
	)

	shader_material.set_shader_parameter(
		"rotation_y", current_rotation.y
	)

	# Skalierung um den Kartenmittelpunkt
	card_display.pivot_offset = card_display.size / 2.0
	card_display.scale = Vector2.ONE * current_scale
	
	current_mouse_uv = current_mouse_uv.lerp(
		target_mouse_uv, weight
	)

	current_hover = lerpf(
		current_hover, target_hover, weight
	)

	shader_material.set_shader_parameter(
		"mouse_uv", current_mouse_uv
	)

	shader_material.set_shader_parameter(
		"hover_amount", current_hover
	)


func _on_mouse_entered() -> void:
	is_hovered = true
	z_index = 10


func _on_mouse_exited() -> void:
	is_hovered = false
	z_index = 0

func update_card_content() -> void:
	number_label.text = "EREIGNIS %02d" % event_number

	var is_completed := GameState.is_event_completed(event_id)

	if requires_reconstruction and is_completed:
		title_label.text = reconstructed_title
		description_label.text = reconstructed_description
		image_rect.texture = reconstructed_image
	else:
		title_label.text = event_title
		description_label.text = event_description
		image_rect.texture = event_image
		
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if requires_reconstruction and not reconstruction_scene.is_empty():
				get_tree().call_deferred(
					"change_scene_to_file",
					reconstruction_scene
				)
				accept_event()
				
func update_card_appearance() -> void:
	var is_completed := GameState.is_event_completed(event_id)

	var style := card_content.get_theme_stylebox("panel").duplicate() as StyleBoxFlat

	if style == null:
		return

	if not requires_reconstruction:
		style.border_color = known_border_color
		style.bg_color = known_background_color

	elif is_completed:
		style.border_color = reconstructed_border_color
		style.bg_color = reconstructed_background_color

	else:
		style.border_color = unknown_border_color
		style.bg_color = unknown_background_color

	style.set_border_width_all(border_width)

	card_content.add_theme_stylebox_override("panel", style)
