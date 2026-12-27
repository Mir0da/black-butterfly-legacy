extends Control

@export var max_rotation_x: float = 20.0
@export var max_rotation_y: float = 35.0
@export var hover_scale: float = 1.08
@export var animation_speed: float = 12.0

@onready var card_viewport: SubViewport = $CardViewport
@onready var card_display: TextureRect = $CardDisplay

var shader_material: ShaderMaterial
var is_hovered: bool = false

var current_rotation: Vector2 = Vector2.ZERO
var current_scale: float = 1.0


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


func _process(delta: float) -> void:
	var target_rotation := Vector2.ZERO
	var target_scale := 1.0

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


func _on_mouse_entered() -> void:
	is_hovered = true


func _on_mouse_exited() -> void:
	is_hovered = false
