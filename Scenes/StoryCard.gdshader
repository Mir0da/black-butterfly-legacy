shader_type canvas_item;

uniform float rotation_x : hint_range(-60.0, 60.0) = 0.0;
uniform float rotation_y : hint_range(-60.0, 60.0) = 0.0;
uniform float perspective = 2.5;
uniform float aspect_ratio = 0.705882;

void fragment() {
    // UV-Koordinaten um den Kartenmittelpunkt zentrieren
    vec2 uv = UV - vec2(0.5);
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

    // Bereiche außerhalb der Karte ausblenden
    if (card_uv.x < 0.0 || card_uv.x > 1.0 ||
        card_uv.y < 0.0 || card_uv.y > 1.0) {
        COLOR = vec4(0.0);
    } else {
        COLOR = texture(TEXTURE, card_uv);
    }
}