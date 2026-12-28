shader_type canvas_item;

uniform float rotation_x : hint_range(-60.0, 60.0) = 0.0;
uniform float rotation_y : hint_range(-60.0, 60.0) = 0.0;
uniform float perspective = 2.5;
uniform float aspect_ratio = 0.705882;
uniform float render_padding : hint_range(1.0, 2.0) = 1.5;
uniform vec2 display_size = vec2(240.0, 340.0);
uniform vec2 mouse_uv = vec2(0.5);
uniform float hover_amount : hint_range(0.0, 1.0) = 0.0;

uniform float shine_strength : hint_range(0.0, 1.0) = 0.25;
uniform float shine_radius : hint_range(0.1, 2.0) = 0.8;
uniform vec4 shine_color : source_color = vec4(1.0);

uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 0.5);

uniform float shadow_distance : hint_range(0.0, 0.2) = 0.04;
uniform float shadow_softness : hint_range(0.001, 0.2) = 0.035;
uniform float shadow_hover_distance = 0.04;
uniform float shadow_hover_softness = 0.025;
uniform float shadow_corner_radius = 0.035;

void vertex() {
	VERTEX += (UV - vec2(0.5)) * display_size
			  * (render_padding - 1.0);
}

float calculate_shadow(vec2 uv) {
	// Schatten abhängig von der Mausposition verschieben
	vec2 mouse_direction = mouse_uv * 2.0 - 1.0;

	vec2 shadow_offset = vec2(0.0, shadow_distance);

	shadow_offset -= mouse_direction
		* shadow_hover_distance
		* hover_amount;

	// Schatten beim Hover weicher machen
	float softness = shadow_softness
		+ shadow_hover_softness * hover_amount;

	// Abgerundetes Rechteck als Schattenform
	vec2 p = uv - vec2(0.5) - shadow_offset;

	vec2 q = abs(p) - vec2(0.5 - shadow_corner_radius);

	float distance_to_edge =
		length(max(q, vec2(0.0)))
		+ min(max(q.x, q.y), 0.0)
		- shadow_corner_radius;

	return 1.0 - smoothstep(
		-softness, softness, distance_to_edge
	);
}

void fragment() {
	// UV-Koordinaten um den Kartenmittelpunkt zentrieren
	vec2 uv = (UV - vec2(0.5)) * render_padding;
	uv.x *= aspect_ratio;

	// Winkel in Radiant umrechnen
	float rx = radians(rotation_x);
	float ry = radians(rotation_y);

	float cx = cos(rx);
	float sx = sin(rx);
	float cy = cos(ry);
	float sy = sin(ry);

	// Virtuelle Rotationsmatrix
	mat3 rotation = mat3(
		vec3(cy, 0.0, -sy),
		vec3(sy * sx, cx, cy * sx),
		vec3(sy * cx, -sx, cy * cx)
	);

	// Virtueller Kamerastrahl
	vec3 ray_origin = vec3(0.0, 0.0, perspective);
	vec3 ray_direction = vec3(uv, -perspective);

	// Strahl in das lokale Koordinatensystem
	// der rotierten Karte transformieren
	mat3 inverse_rotation = transpose(rotation);

	vec3 origin = inverse_rotation * ray_origin;
	vec3 direction = inverse_rotation * ray_direction;

	// Schnittpunkt mit der Kartenebene (z = 0)
	float t = -origin.z / direction.z;
	vec3 hit = origin + t * direction;

	// Zurück in Texturkoordinaten
	vec2 card_uv = hit.xy;
	card_uv.x /= aspect_ratio;
	card_uv += vec2(0.5);

	// Schatten berechnen
	float shadow = calculate_shadow(card_uv);

	vec4 shadow_pixel = vec4(
		shadow_color.rgb,
		shadow_color.a * shadow
	);

	vec4 card_color = vec4(0.0);

	// Kartentextur nur innerhalb der Karte abtasten
	if (card_uv.x >= 0.0 && card_uv.x <= 1.0 &&
		card_uv.y >= 0.0 && card_uv.y <= 1.0) {

		card_color = texture(TEXTURE, card_uv);

		// Dynamische Lichtreflexion
		vec2 offset = card_uv - mouse_uv;
		offset.x *= aspect_ratio;

		float dist = length(offset);

		float shine = 1.0 - smoothstep(
			0.0, shine_radius, dist
		);

		shine *= shine_strength * hover_amount;

		card_color.rgb = mix(
			card_color.rgb,
			shine_color.rgb,
			shine
		);
	}

	// Karte über dem Schatten darstellen
	float final_alpha = card_color.a
		+ shadow_pixel.a * (1.0 - card_color.a);

	vec3 final_rgb = (
		card_color.rgb * card_color.a
		+ shadow_pixel.rgb * shadow_pixel.a
		* (1.0 - card_color.a)
	) / max(final_alpha, 0.00001);

	COLOR = vec4(final_rgb, final_alpha);
}
