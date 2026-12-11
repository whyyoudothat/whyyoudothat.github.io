shader_type spatial;
// Gelände der ganzen Gegend: die Höhe kommt aus einem Höhenbild (Vertex-Shader),
// der Boden mischt echte Foto-Texturen (Poly Haven, CC0): Wiese, Waldboden,
// Acker, Schotter, Matsch. Gegen sichtbare Kacheln: zwei Maßstäbe, gedreht,
// große Farbflecken und Äcker in Streifen.
render_mode skip_vertex_transform;

uniform sampler2D height_map : filter_linear, repeat_disable;
uniform float extent = 1280.0;
uniform float height_res = 4.0;
uniform bool coarse = false;
uniform float hole = 0.0;

uniform sampler2D mask : filter_linear, repeat_disable;
uniform float mask_extent = 512.0;
// Wasserspiegel (WorldLayout.WATER_Y): darunter Teich, am Rand nasses Ufer
uniform float water_y = -0.9;

uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_a_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_b_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D forest : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D forest_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
// feine Matsch-Maske für die Festwiese (alte, genauere Maske)
uniform sampler2D detail_mask : filter_linear, repeat_disable;
uniform vec4 detail_rect = vec4(0.0, 0.0, 0.0, 0.0);

varying vec3 wpos;
varying float vdist;

float h_at(vec2 p) {
	vec2 uv = (p + extent) / (extent * 2.0);
	return textureLod(height_map, uv, 0.0).r;
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = h_at(w.xz);
	float e = height_res;
	float hx = h_at(w.xz + vec2(e, 0.0)) - h_at(w.xz - vec2(e, 0.0));
	float hz = h_at(w.xz + vec2(0.0, e)) - h_at(w.xz - vec2(0.0, e));
	w.y = h - (coarse ? 0.6 : 0.0);
	wpos = w;
	vec3 n = normalize(vec3(-hx, 2.0 * e, -hz));
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	TANGENT = normalize((VIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	BINORMAL = normalize((VIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
	vdist = length(VERTEX);
}

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

mat2 rot(float a) { float c = cos(a); float s = sin(a); return mat2(vec2(c, s), vec2(-s, c)); }

// Textur zweimal in verschiedenen Maßstäben/Drehungen, damit sich nichts wiederholt.
vec3 tri(sampler2D t, vec2 p, float s, float blend) {
	vec3 a = texture(t, p * s).rgb;
	vec3 b = texture(t, rot(1.1) * p * s * 0.37 + vec2(0.37, 0.71)).rgb;
	return mix(a, b, blend);
}

void fragment() {
	vec2 p = wpos.xz;
	if (coarse && max(abs(p.x), abs(p.y)) < hole) {
		discard;
	}
	float far = smoothstep(40.0, 220.0, vdist);
	float n1 = texture(noise, p * 0.004).r;
	float n2 = texture(noise, p * 0.021 + vec2(0.3, 0.6)).r;
	float n3 = texture(noise, p * 0.11 + vec2(0.7, 0.2)).r;
	float blend = mix(0.35, 0.65, n2);

	vec4 m = vec4(0.0);
	vec2 muv = (p + mask_extent) / (mask_extent * 2.0);
	if (muv.x > 0.0 && muv.y > 0.0 && muv.x < 1.0 && muv.y < 1.0) {
		m = texture(mask, muv);
	}
	if (detail_rect.z > 0.0) {
		vec2 duv = (p - detail_rect.xy) / detail_rect.zw;
		if (duv.x > 0.0 && duv.y > 0.0 && duv.x < 1.0 && duv.y < 1.0) {
			m.r = max(m.r, texture(detail_mask, duv).r);
		}
	}
	float flatness = m.b;
	if (max(abs(p.x), abs(p.y)) > mask_extent) {
		flatness = 0.0;
	}

	// --- Wiese: zwei Grasfotos, großflächig gemischt, saftig bis trocken
	vec3 ga = tri(grass_a, p, 0.33, blend);
	vec3 gb = tri(grass_b, p, 0.38, blend);
	float gmix = smoothstep(0.35, 0.65, n1 + (n3 - 0.5) * 0.3);
	vec3 grass = mix(ga, gb, gmix * 0.55);
	float lum = dot(grass, vec3(0.3, 0.55, 0.15));
	vec3 lush = vec3(0.16, 0.24, 0.07) * (lum * 2.7);
	vec3 dry = vec3(0.33, 0.31, 0.16) * (lum * 2.3);
	grass = mix(grass, lush, mix(0.35, 0.7, n2));
	grass = mix(grass, dry, smoothstep(0.6, 0.85, n1) * 0.45);
	grass *= mix(0.86, 1.08, n3);
	vec3 nrm = mix(texture(grass_a_n, p * 0.33).rgb, texture(grass_b_n, p * 0.38).rgb, gmix * 0.55);
	float rough = 0.92;

	// --- Äcker: Felder in schrägen Rechtecken, mit Furchen, weg von Straßen/Gebieten
	vec2 fp = rot(0.32) * p;
	vec2 fsize = vec2(95.0, 62.0);
	vec2 cell = floor(fp / fsize);
	vec2 fc = fract(fp / fsize);
	float r = hash12(cell + 17.0);
	float border = smoothstep(0.0, 0.035, fc.x) * smoothstep(1.0, 0.965, fc.x) * smoothstep(0.0, 0.05, fc.y) * smoothstep(1.0, 0.95, fc.y);
	float field_w = (r < 0.55 ? 1.0 : 0.0) * border * (1.0 - smoothstep(0.02, 0.3, flatness));
	float dist0 = length(p);
	field_w *= smoothstep(70.0, 110.0, dist0) * (1.0 - smoothstep(420.0, 520.0, max(abs(p.x), abs(p.y))));
	field_w *= 1.0 - smoothstep(0.05, 0.35, m.a);
	field_w *= smoothstep(water_y + 0.6, water_y + 1.6, wpos.y);  // keine Äcker bis ins Wasser
	if (field_w > 0.001) {
		float furrow = 0.5 + 0.5 * sin(fp.x * 6.2832 / 0.75);
		vec3 s = tri(soil, p, 0.25, blend);
		vec3 field = s * mix(0.78, 1.05, furrow);
		float crop = hash12(cell + 3.1);
		if (r < 0.2) {
			// junges Getreide: grüne Reihen auf Erde
			vec3 sprout = vec3(0.2, 0.3, 0.08) * mix(0.8, 1.1, n3);
			field = mix(field, sprout, smoothstep(0.35, 0.75, furrow) * 0.85 * mix(0.6, 1.0, crop));
		} else if (r < 0.32) {
			// reifes Getreide: gelblich
			vec3 wheat = vec3(0.52, 0.44, 0.2) * mix(0.85, 1.08, n3) * mix(0.9, 1.0, furrow);
			field = mix(field, wheat, 0.92);
		} else if (r < 0.4) {
			// Raps (Frühsommer: grün-gelb)
			vec3 rape = mix(vec3(0.26, 0.33, 0.07), vec3(0.62, 0.55, 0.08), smoothstep(0.3, 0.8, n3));
			field = mix(field, rape, 0.9);
		}
		grass = mix(grass, field, field_w);
		nrm = mix(nrm, texture(soil_n, p * 0.25).rgb, field_w * 0.8);
	}

	// --- Waldboden unter Bäumen
	float fw = smoothstep(0.1, 0.6, m.a + (n3 - 0.5) * 0.3);
	vec3 fl = tri(forest, p, 0.3, blend) * 0.9;
	grass = mix(grass, fl, fw);

	// --- Ufer: dunkler, nasser Matsch am Teichrand
	float bank = 1.0 - smoothstep(water_y + 0.05, water_y + 0.75, wpos.y + (n3 - 0.5) * 0.35);
	if (bank > 0.001) {
		vec3 wet = tri(mud, p, 0.3, blend) * 0.7;
		grass = mix(grass, wet, bank * 0.85);
		nrm = mix(nrm, texture(mud_n, p * 0.3).rgb, bank * 0.6);
		rough = mix(rough, 0.4, bank * 0.6);
	}
	nrm = mix(nrm, texture(forest_n, p * 0.3).rgb, fw);

	// --- Kies/Schotter (Bankette, Feldwege, Baustelle)
	float gw = smoothstep(0.25, 0.65, m.g + (n3 - 0.5) * 0.35);
	vec3 gr = tri(gravel, p, 0.42, blend);
	gr = mix(vec3(dot(gr, vec3(0.3, 0.59, 0.11))), gr, 0.4) * vec3(0.98, 0.95, 0.9);
	grass = mix(grass, gr, gw);
	nrm = mix(nrm, texture(gravel_n, p * 0.42).rgb, gw);
	rough = mix(rough, 0.95, gw);

	// --- Matsch / Trampelpfade
	float mw = smoothstep(0.3, 0.7, m.r + (texture(noise, p * 0.31).r - 0.5) * 0.6);
	vec3 md = tri(mud, p, 0.45, blend) * vec3(0.72, 0.66, 0.6);
	grass = mix(grass, md, mw);
	nrm = mix(nrm, texture(mud_n, p * 0.45).rgb, mw);
	rough = mix(rough, mix(0.65, 0.3, smoothstep(0.55, 0.8, n3)), mw);

	// --- Uferstreifen: dunkler, nass
	float shore = smoothstep(0.6, -0.9, wpos.y);
	grass = mix(grass, grass * vec3(0.55, 0.5, 0.42), shore);
	rough = mix(rough, 0.45, shore * 0.6);

	ALBEDO = grass;
	NORMAL_MAP = mix(nrm, vec3(0.5, 0.5, 1.0), far * 0.6);
	ROUGHNESS = rough;
	SPECULAR = 0.3;
}
