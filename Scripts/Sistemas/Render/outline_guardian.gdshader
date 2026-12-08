shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

// Silueta azul casi negra, en unidades del mundo.
uniform vec4 outline_color : source_color = vec4(0.06, 0.11, 0.22, 1.0);
uniform float outline_width : hint_range(0.0, 0.08, 0.001) = 0.018;

void vertex() {
    float normal_scale = max(length(mat3(MODEL_MATRIX) * NORMAL), 0.0001);
    VERTEX += NORMAL * (outline_width / normal_scale);
}

void fragment() {
    ALBEDO = outline_color.rgb;
}
