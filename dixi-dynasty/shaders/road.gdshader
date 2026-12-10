shader_type spatial;
render_mode cull_disabled;
// Asphalt (Foto-Textur, Poly Haven CC0) mit aufgemalten Linien, Flicken und Reifenspuren.
// UV.x = quer (0..1), UV.y = Meter entlang der Straße.

uniform sampler2D asphalt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_r : hint_roughness_g, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float width = 7.0;
uniform int lanes = 2;  // 2 = Landstraße, 4 = Autobahn

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float line(float x, float c, float w) {
	return 1.0 - smoothstep(w * 0.5 - 0.01, w * 0.5 + 0.01, abs(x - c));
}

void fragment() {
	vec2 p = wpos.xz;
	float across = UV.x * width;  // Meter von der linken Kante
	vec3 a = texture(asphalt, p * 0.22).rgb;
	vec3 a2 = texture(asphalt, p * 0.061 + vec2(0.3, 0.1)).rgb;
	float n = texture(noise, p * 0.03).r;
	vec3 col = mix(a, a2, 0.4) * mix(0.75, 1.0, n);
	// Flicken und dunklere Fahrspuren
	float patch = smoothstep(0.62, 0.66, texture(noise, p * 0.012 + vec2(0.5, 0.2)).r);
	col = mix(col, col * 0.62, patch * 0.7);
	float wheel = 0.0;
	if (lanes == 2) {
		for (int s = 0; s < 2; s++) {
			float lane_c = width * (s == 0 ? 0.25 : 0.75);
			wheel += line(across, lane_c - 0.8, 0.55) + line(across, lane_c + 0.8, 0.55);
		}
	}
	col *= 1.0 - wheel * 0.12;
	float paint = 0.0;
	float dash = step(0.5, fract(UV.y / 9.0));  // 4,5 m Strich, 4,5 m Lücke
	if (lanes == 2) {
		paint += line(across, 0.35, 0.12) + line(across, width - 0.35, 0.12);
		paint += line(across, width * 0.5, 0.12) * dash;
	} else {
		// Autobahn: zwei Richtungsfahrbahnen mit Mittelstreifen
		paint += line(across, 0.5, 0.15) + line(across, width - 0.5, 0.15);
		paint += line(across, width * 0.5 - 2.0, 0.15) + line(across, width * 0.5 + 2.0, 0.15);
		float d2 = step(0.66, fract(UV.y / 18.0));
		paint += line(across, width * 0.25 - 0.75, 0.15) * d2 + line(across, width * 0.75 + 0.75, 0.15) * d2;
	}
	float worn = smoothstep(0.25, 0.75, texture(noise, p * 0.9).r);
	paint = clamp(paint, 0.0, 1.0) * mix(0.55, 0.95, worn);
	col = mix(col, vec3(0.78, 0.78, 0.74), paint);
	ALBEDO = col;
	ROUGHNESS = mix(texture(asphalt_r, p * 0.22).g, 0.6, paint);
	NORMAL_MAP = texture(asphalt_n, p * 0.22).rgb;
	SPECULAR = 0.4;
}
