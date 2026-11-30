shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D mundo : hint_screen_texture, repeat_disable, filter_nearest;
uniform float intensidad : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec2 pixel = SCREEN_UV / SCREEN_PIXEL_SIZE;
	vec2 bloque = (floor(pixel * 0.5) * 2.0 + 0.5) * SCREEN_PIXEL_SIZE;
	vec3 original = textureLod(mundo, SCREEN_UV, 0.0).rgb;
	vec3 detalle = textureLod(mundo, bloque, 0.0).rgb;
	COLOR = vec4(mix(original, detalle, intensidad), 1.0);
}
