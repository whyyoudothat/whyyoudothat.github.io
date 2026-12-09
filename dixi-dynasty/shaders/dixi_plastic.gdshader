shader_type spatial;
// Kunststoff des Dixis. dirt 0..1 legt ein echtes Schmutz-Foto darüber, unten stärker.

uniform vec4 base_color : source_color = vec4(0.36, 0.55, 0.72, 1.0);
uniform float roughness = 0.45;
uniform sampler2D grime : source_color, filter_linear_mipmap, repeat_enable;
instance uniform float dirt : hint_range(0.0, 1.0) = 0.0;
// Lage dieses Teils im Dixi (z. B. Tür-Scharnier), damit der Dreck beim Öffnen mitwandert
uniform vec3 offset = vec3(0.0);
uniform float height = 2.3;
uniform float grime_scale = 0.9;

varying vec3 lpos;
varying vec3 lnorm;

void vertex() {
	lpos = VERTEX + offset;
	lnorm = abs(NORMAL);
}

void fragment() {
	// Triplanar: Textur passt auf jede Seite, ohne UVs
	vec3 w = pow(lnorm, vec3(4.0));
	w /= (w.x + w.y + w.z);
	vec3 gx = texture(grime, lpos.zy * grime_scale).rgb;
	vec3 gy = texture(grime, lpos.xz * grime_scale).rgb;
	vec3 gz = texture(grime, lpos.xy * grime_scale + vec2(0.37, 0.0)).rgb;
	vec3 g = gx * w.x + gy * w.y + gz * w.z;
	float lum = dot(g, vec3(0.333));
	float amount = clamp((0.92 - lum) / 0.55, 0.0, 1.0);
	float h = clamp(lpos.y / height, 0.0, 1.0);
	float reach = mix(0.15, 1.2, dirt);
	float k = amount * clamp(dirt * 1.4, 0.0, 1.0) * clamp((reach - h) / max(reach, 0.01) + 0.25, 0.0, 1.0);
	vec3 col = mix(base_color.rgb, g * vec3(0.8, 0.75, 0.6), clamp(k, 0.0, 0.95));
	col *= 1.0 - dirt * 0.18;
	col.g += dirt * 0.015;
	ALBEDO = col;
	ROUGHNESS = mix(roughness, 0.85, k);
	SPECULAR = 0.4;
}
