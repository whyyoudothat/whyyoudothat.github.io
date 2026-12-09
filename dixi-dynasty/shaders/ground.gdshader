shader_type spatial;
// Wiese mit zertrampelten Stellen (Matsch) – beides echte Foto-Texturen (Poly Haven, CC0).

uniform sampler2D grass_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_rough : hint_roughness_g, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_rough : hint_roughness_g, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mask : filter_linear;
uniform sampler2D noise : filter_linear, repeat_enable;
uniform vec4 mask_rect = vec4(-20.0, -20.0, 60.0, 60.0);
uniform float grass_scale = 0.4;
uniform float mud_scale = 0.45;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz;
	vec2 ug = p * grass_scale;
	// zwei Maßstäbe mischen, damit man keine Kacheln sieht
	vec3 g1 = texture(grass_albedo, ug).rgb;
	vec3 g2 = texture(grass_albedo, ug * 0.23 + vec2(0.31, 0.77)).rgb;
	float n = texture(noise, p * 0.025).r;
	vec3 grass = mix(g1, g2, 0.35) * mix(0.82, 1.08, n);
	// Die Foto-Textur ist eher trockene Erde mit Halmen: in Richtung saftiges
	// Sommergras ziehen, fleckig über ein großes Rauschen.
	float lum = dot(grass, vec3(0.3, 0.55, 0.15));
	vec3 lush = vec3(0.17, 0.25, 0.075) * (lum * 2.6);
	float lush_amt = mix(0.35, 0.75, texture(noise, p * 0.06 + vec2(3.1, 7.4)).r);
	grass = mix(grass, lush, lush_amt);
	vec2 um = p * mud_scale;
	vec3 mud = texture(mud_albedo, um).rgb;
	float m = texture(mask, (p - mask_rect.xy) / mask_rect.zw).r;
	float edge = texture(noise, p * 0.31).r;
	m = smoothstep(0.3, 0.7, m + (edge - 0.5) * 0.6);
	ALBEDO = mix(grass, mud, m);
	ROUGHNESS = mix(texture(grass_rough, ug).g, texture(mud_rough, um).g * 0.85, m);
	NORMAL_MAP = mix(texture(grass_normal, ug).rgb, texture(mud_normal, um).rgb, m);
	SPECULAR = 0.35;
}
