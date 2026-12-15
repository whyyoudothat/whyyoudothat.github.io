shader_type spatial;
// Ferne Bäume (Impostor): ein Foto des Baums auf drei gekreuzten Flächen.
// Jeder Baum bekommt dieselbe Farbe wie in der Nähe (gleicher Zufall aus der
// Position wie in foliage.gdshader), damit es beim Umschalten nicht springt.
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 backlight_col = vec3(0.25, 0.3, 0.15);
uniform float alpha_cut = 0.4;

varying vec3 tint;

void vertex() {
	float tree = floor(fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.9898, 78.233))) * 43758.5453) * 15.99);
	// Das Foto wurde mit Zufall 0 gemacht: dessen Farbe herausrechnen
	tint = mix(vec3(0.84, 0.94, 0.8), vec3(1.1, 1.07, 0.84), tree / 15.0) / vec3(0.84, 0.94, 0.8);
}

void fragment() {
	vec4 c = texture(albedo_tex, UV);
	ALBEDO = c.rgb * tint;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	ROUGHNESS = 0.85;
	BACKLIGHT = backlight_col;
}
