shader_type spatial;
render_mode specular_disabled;

// The endless plane a level stands on: still water a finger deep over wide tiles, mirroring the sky and what stands in it,
// or where it rains bare tiles with puddles on them. It rides along with the camera, its tiles fixed in the world, and melts into the haze like the sea.
#include "air.gdshaderinc"
#include "res://art/shaders/bands.gdshaderinc"
#include "res://art/shaders/style.gdshaderinc"
#include "res://art/shaders/wet.gdshaderinc"

uniform sampler2D waves : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 color : source_color;
uniform vec3 line : source_color;
uniform float mirror : hint_range(0.0, 1.0) = 0.45;
uniform float tile = 2.0;
uniform float haze_density = 0.003;
uniform vec3 sun_color : source_color;
uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float away = length(VERTEX);
	vec2 a = texture(waves, world / 23.0 + TIME * vec2(0.004, -0.003)).xy;
	vec2 b = texture(waves, world.yx / 9.0 + TIME * vec2(-0.005, 0.004)).xy;
	NORMAL_MAP = vec3((a + b) * 0.5, 1.0);
	NORMAL_MAP_DEPTH = 0.1 * exp(-away * 0.03);
	vec2 p = world / tile;
	vec2 w = fwidth(p);
	vec2 gap = abs(fract(p) - 0.5);
	float seam = max(band(0.5 - gap.x, -1.0, 0.009, w.x), band(0.5 - gap.y, -1.0, 0.009, w.y)) * exp(-away * 0.035);
	float shade = (hash(floor(p)) - 0.5) * 0.07 * exp(-away * 0.05);
	vec3 painted = mix(color * (1.0 + shade), line, seam);
	METALLIC = mirror;
	SPECULAR = 0.6;
	ROUGHNESS = mix(0.06, 0.2, clamp(away / 120.0, 0.0, 1.0));
	if (style_wet > 0.0) {
		// Far off they would only flicker.
		float puddle = mix(puddle_at(world, seam), 0.35, smoothstep(25.0, 80.0, away)) * style_wet;
		painted *= mix(1.0, 0.78, puddle);
		METALLIC = mix(0.05, mirror, puddle);
		ROUGHNESS = mix(0.34, 0.09, puddle);
		NORMAL_MAP_DEPTH *= puddle;
		vec2 lean = rings(world, TIME) * (1.0 - smoothstep(10.0, 40.0, away)) * mix(0.05, 0.22, puddle);
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(lean.x, 1.0, lean.y)), 0.0)).xyz);
	}
	ALBEDO = painted;
	// The low sun lies along the water as a soft path of light; its own hard glint would only be a blot.
	vec3 up = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz + 0.12 * vec3(a.x + b.x - 1.0, 0.0, a.y + b.y - 1.0));
	vec3 bounce = reflect((INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz, up);
	float glow = pow(max(dot(normalize(bounce * vec3(1.0, 0.45, 1.0)), normalize(to_sun * vec3(1.0, 0.45, 1.0))), 0.0), 90.0);
	EMISSION = sun_color * glow * 0.32 * (1.0 - style_wet);
	// The scene's own fog never quite covers it, which would leave a line along the horizon.
	vec3 ray = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz;
	FOG = vec4(haze + sun_color * halo(dot(ray, to_sun)), max(1.0 - exp(-away * haze_density), smoothstep(120.0, 600.0, away)));
}
