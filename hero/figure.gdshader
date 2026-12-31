shader_type spatial;
render_mode diffuse_toon, specular_disabled;

// One soft colour going into another below, with a bright rim.
#include "res://art/shaders/style.gdshaderinc"

uniform vec3 color : source_color;
uniform vec3 below : source_color;
uniform float rim : hint_range(0.0, 1.0) = 0.25;

void fragment() {
	float edge = 1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	ALBEDO = mix(below, color, smoothstep(-0.75, 0.55, up));
	// Its shadow side stays warm.
	EMISSION = ALBEDO * 0.16 + mix(style_white.rgb, style_light.rgb, 0.3) * pow(edge, 3.0) * rim;
	ROUGHNESS = 0.7;
}
