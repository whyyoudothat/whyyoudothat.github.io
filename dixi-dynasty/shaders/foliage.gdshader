shader_type spatial;
// Laub: Blatt-Büschel-Karten mit Durchsichtigkeit, Licht scheint durch (Rückseite),
// leichter Wind. COLOR.r = wie stark der Wind wirkt, COLOR.g = Zufall je Blatt,
// COLOR.b = Höhe in der Krone (innen/unten dunkler).
render_mode cull_disabled;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float wind_strength = 0.06;
uniform float alpha_cut = 0.45;

varying float rnd;
varying float crown;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float phase = dot(MODEL_MATRIX[3].xyz, vec3(0.13, 0.0, 0.17));
	float t = TIME;
	float sway = sin(t * 1.3 + phase) * 0.6 + sin(t * 2.7 + phase * 1.7 + wp.y * 0.4) * 0.3;
	float flutter = sin(t * 9.0 + COLOR.g * 40.0 + wp.x * 2.0) * 0.25;
	VERTEX += vec3(sway + flutter, flutter * 0.4, sway * 0.6 - flutter) * wind_strength * COLOR.r;
	rnd = COLOR.g;
	crown = COLOR.b;
}

void fragment() {
	vec4 c = texture(leaf_tex, UV);
	// weiche Blattränder (Alpha-to-Coverage mit MSAA) statt harter, flimmernder Kanten
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(leaf_tex, 0));
	vec3 col = c.rgb * tint.rgb;
	col *= mix(0.78, 1.12, rnd);
	col = mix(col, col * vec3(1.05, 1.0, 0.75), step(0.82, rnd) * 0.5);
	col *= mix(0.62, 1.0, crown);
	ALBEDO = col;
	ROUGHNESS = 0.78;
	SPECULAR = 0.25;
	BACKLIGHT = col * 0.75;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
