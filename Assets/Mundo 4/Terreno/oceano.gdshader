shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform float restauracion : hint_range(0.0, 1.0) = 0.0;
varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(mundo.x * 1.2 + TIME * 0.8) * cos(mundo.z * 0.8 + TIME * 0.5) * 0.025;
}

void fragment() {
	vec2 celda = floor(mundo.xz * 1.6);
	float faceta = fract(sin(dot(celda, vec2(12.9898, 78.233))) * 43758.5453);
	vec3 sucio = mix(vec3(0.08, 0.24, 0.25), vec3(0.14, 0.39, 0.37), faceta);
	vec3 limpio = mix(vec3(0.035, 0.34, 0.55), vec3(0.08, 0.62, 0.72), faceta);
	float ola = sin(mundo.x * 0.9 + mundo.z * 0.6 + TIME * 0.8);
	float espuma = smoothstep(0.97, 1.0, ola) * step(0.72, faceta) * 0.18;
	ALBEDO = mix(sucio, limpio, restauracion) + vec3(espuma);
	ROUGHNESS = 0.72;
	SPECULAR = 0.18;
}
