shader_type spatial;
// Kunststoff des Dixis. dirt 0..1 macht ihn nach und nach dreckig, so wie echte
// Mietklos aussehen: Staub und Schlamm-Spritzer unten, Laufspuren von oben,
// Griffspuren an der Tür und bei Biohazard braune Kleckse mit Laufspuren. Das Plastik bleibt blau.

uniform vec4 base_color : source_color = vec4(0.1, 0.29, 0.6, 1.0);
uniform float roughness = 0.42;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
instance uniform float dirt : hint_range(0.0, 1.0) = 0.0;
// Lage dieses Teils im Dixi (z. B. Tür-Scharnier), damit der Dreck beim Öffnen mitwandert
uniform vec3 offset = vec3(0.0);
uniform float height = 2.3;
uniform float grime_scale = 0.9;

varying vec3 lpos;
varying vec3 lnorm;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	lpos = VERTEX + offset;
	lnorm = abs(NORMAL);
}

// Triplanare Abfrage der Schmutz-Vorlage (nur Helligkeit)
float tri(vec3 p, vec3 w, float s, vec2 shift) {
	float gx = texture(grime, p.zy * s + shift).r;
	float gy = texture(grime, p.xz * s + shift).r;
	float gz = texture(grime, p.xy * s + shift + vec2(0.37, 0.0)).r;
	return gx * w.x + gy * w.y + gz * w.z;
}

void fragment() {
	vec3 w = pow(lnorm, vec3(4.0));
	w /= (w.x + w.y + w.z);
	float h = clamp(lpos.y / height, 0.0, 1.0);
	float along = lpos.x + lpos.z * 1.3;
	vec3 col = base_color.rgb;
	float rough = roughness;

	// 1) Staubschleier: macht das Blau matter und etwas grauer
	float dust = dirt * (0.35 + 0.35 * vnoise(vec2(along * 3.0, lpos.y * 2.0)));
	col = mix(col, vec3(0.42, 0.42, 0.38) * (0.6 + 0.4 * h), dust * 0.45);
	rough = mix(rough, 0.8, dust);

	// 2) Laufspuren: dunkle senkrechte Schlieren von oben (Regen + Dreck)
	float streak = vnoise(vec2(along * 26.0, lpos.y * 0.9)) * vnoise(vec2(along * 9.0, lpos.y * 0.4 + 3.0));
	streak = smoothstep(0.25, 0.65, streak) * smoothstep(0.15, 0.95, h) * smoothstep(0.15, 0.7, dirt);
	col = mix(col, col * vec3(0.55, 0.52, 0.45), streak * 0.7);

	// 3) Schlamm-Spritzer unten (wird mit dem Dreck höher)
	float splash_top = mix(0.08, 0.32, dirt);
	float splash_noise = tri(lpos, w, grime_scale * 2.2, vec2(0.11, 0.3));
	float splash = smoothstep(0.62, 0.35, splash_noise) * smoothstep(splash_top, splash_top * 0.3, h);
	splash *= smoothstep(0.0, 0.25, dirt);
	col = mix(col, vec3(0.27, 0.21, 0.14), splash * 0.85);
	rough = mix(rough, 0.95, splash);

	// 4) Griffspuren um Tür-Griff-Höhe und braune Kleckse bei viel Dreck
	float spots_src = tri(lpos, w, grime_scale, vec2(0.0));
	float spots = smoothstep(0.45, 0.18, spots_src) * smoothstep(0.4, 0.75, dirt);
	float hand_zone = smoothstep(0.3, 0.0, abs(lpos.y - 1.05)) * smoothstep(0.5, 0.75, dirt);
	float hand = smoothstep(0.52, 0.3, spots_src) * hand_zone;
	// 5) Braune Laufspuren: von den Klecksen tropft es nach unten (ab Biohazard)
	float run_col = vnoise(vec2(along * 14.0, 0.5));
	float run_len = vnoise(vec2(along * 5.0, 7.0));
	float runs = smoothstep(0.72, 0.86, run_col) * smoothstep(run_len * 0.9, run_len * 0.9 + 0.25, 1.0 - h)
			* smoothstep(0.05, 0.25, h) * smoothstep(0.62, 0.9, dirt);
	float brown = clamp(spots * 0.95 + hand * 0.85 + runs * 0.8, 0.0, 1.0);
	col = mix(col, vec3(0.19, 0.11, 0.04), brown * 0.85);
	rough = mix(rough, 0.3, brown * 0.7); // feucht glänzend

	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.45;
}
