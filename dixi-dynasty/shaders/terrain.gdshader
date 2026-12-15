shader_type spatial;
// Gelände der ganzen Gegend: die Höhe kommt aus einem Höhenbild (Vertex-Shader),
// der Boden mischt echte Foto-Texturen (Poly Haven, CC0): Wiese, Waldboden,
// Acker, Schotter, Matsch.
// - Kacheln verstecken: jedes Foto zweimal (gedreht + verschoben), gemischt nur in
//   schmalen, unregelmäßigen Übergängen, danach Kontrast wiederhergestellt
//   (Idee wie im MIT-Shader von Terrain3D); weit weg zusätzlich ein großer Maßstab.
// - Übergänge nach Höhe: Steine und Halme schauen zuerst durch, Matsch füllt
//   die Lücken (statt weicher Überblendung, die matschig-grau aussieht).
// - Wiese: die Grasfotos sind bräunlich (Spätsommer). Wir nehmen nur ihre
//   Struktur (hell/dunkel) und färben sie wie eine Frühsommer-Wiese, fleckig
//   von saftig bis trocken.
// - Die 1-m-Maske wird verwackelt und weichgezeichnet: keine Treppen-Kanten.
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

const float DETILE_ANG = 2.2;
const vec3 LUMA = vec3(0.3, 0.59, 0.11);

// Eine Boden-Schicht: Farbe, Normale (-1..1), Höhe (0..1) und Helligkeit relativ
// zum Durchschnitt des Fotos (für das Umfärben der Wiese).
void layer(sampler2D ct, sampler2D nt, vec2 p, float s, float k, out vec3 col, out vec3 nrm, out float h, out float det) {
	vec2 ua = p * s;
	vec2 ub = rot(DETILE_ANG) * ua + vec2(0.37, 0.71);
	float w = smoothstep(0.42, 0.58, k);
	vec3 ca = texture(ct, ua).rgb;
	vec3 cb = texture(ct, ub).rgb;
	vec3 mean = textureLod(ct, ua, 12.0).rgb;
	float keep = inversesqrt(w * w + (1.0 - w) * (1.0 - w));
	col = clamp((mix(ca, cb, w) - mean) * keep + mean, 0.0, 1.0);
	vec3 na = texture(nt, ua).rgb * 2.0 - 1.0;
	vec3 nb = texture(nt, ub).rgb * 2.0 - 1.0;
	nb.xy = rot(-DETILE_ANG) * nb.xy;
	nrm = normalize(mix(na, nb, w));
	float lm = max(dot(mean, LUMA), 0.02);
	det = dot(col, LUMA) / lm;
	h = clamp((det - 1.0) * 0.55 + 0.5, 0.0, 1.0);
}

// Höhen-Mischung: liefert das Gewicht der zweiten Schicht.
float hblend(float t, float h1, float h2) {
	float a1 = h1 + (1.0 - t) * 1.5;
	float a2 = h2 + t * 1.5;
	float ma = max(a1, a2) - 0.22;
	float b1 = max(a1 - ma, 0.0);
	float b2 = max(a2 - ma, 0.0);
	return b2 / (b1 + b2 + 1e-5);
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
	float n4 = texture(noise, p * 0.47 + vec2(0.1, 0.9)).r;
	float k = n2 * 0.55 + n3 * 0.45;

	// Maske: verwackelt (±0,7 m) und weichgezeichnet
	vec4 m = vec4(0.0);
	vec2 jit = (vec2(n4, texture(noise, p * 0.43 + vec2(0.55, 0.15)).r) - 0.5) * 1.4;
	vec2 mp = p + jit;
	vec2 muv = (mp + mask_extent) / (mask_extent * 2.0);
	if (muv.x > 0.0 && muv.y > 0.0 && muv.x < 1.0 && muv.y < 1.0) {
		vec2 ts = 0.5 / vec2(textureSize(mask, 0));
		m = 0.25 * (texture(mask, muv + ts) + texture(mask, muv - ts)
			+ texture(mask, muv + vec2(ts.x, -ts.y)) + texture(mask, muv + vec2(-ts.x, ts.y)));
	}
	if (detail_rect.z > 0.0) {
		vec2 duv = (mp - detail_rect.xy) / detail_rect.zw;
		if (duv.x > 0.0 && duv.y > 0.0 && duv.x < 1.0 && duv.y < 1.0) {
			m.r = max(m.r, texture(detail_mask, duv).r);
		}
	}
	float flatness = m.b;
	if (max(abs(p.x), abs(p.y)) > mask_extent) {
		flatness = 0.0;
	}

	// --- Wiese
	vec3 ca; vec3 na; float ha; float da;
	vec3 cb; vec3 nb; float hb; float db;
	layer(grass_a, grass_a_n, p, 0.33, k, ca, na, ha, da);
	layer(grass_b, grass_b_n, p, 0.38, 1.0 - k, cb, nb, hb, db);
	float big = smoothstep(55.0, 150.0, vdist);
	if (big > 0.001) {
		vec3 cl; vec3 nl; float hl; float dl;
		layer(grass_a, grass_a_n, p, 0.1, 1.0 - k, cl, nl, hl, dl);
		da = mix(da, dl, big * 0.6);
		na = normalize(mix(na, nl, big * 0.6));
	}
	// Farbe einer Frühsommer-Wiese (linear), großflächig fleckig
	vec3 lush = vec3(0.055, 0.115, 0.02);
	vec3 mid = vec3(0.085, 0.14, 0.032);
	vec3 yellow = vec3(0.15, 0.16, 0.04);
	vec3 dry = vec3(0.22, 0.19, 0.07);
	vec3 tone = mix(mid, lush, smoothstep(0.35, 0.7, n2));
	tone = mix(tone, yellow, smoothstep(0.55, 0.8, n3 * 0.6 + n1 * 0.4) * 0.6);
	tone = mix(tone, dry, smoothstep(0.66, 0.9, n1) * 0.5);
	tone *= mix(0.85, 1.1, n4);
	vec3 grass = tone * pow(clamp(da, 0.2, 2.5), 0.85);
	grass = mix(grass, ca * vec3(0.7, 0.85, 0.55), 0.15);  // ein bisschen echtes Foto (braune Halme)
	// abgelaufene Stellen: lückiges Gras mit Erde (zweites Foto, echte Farben)
	float worn = smoothstep(0.55, 0.85, n3 * 0.5 + n2 * 0.5) * 0.55 + smoothstep(0.08, 0.45, m.r) * 0.6;
	float wb = hblend(clamp(worn, 0.0, 1.0), ha, hb);
	grass = mix(grass, cb * vec3(0.95, 0.95, 0.85), wb);
	vec3 nrm = normalize(mix(na, nb, wb));
	float gh = mix(ha, hb, wb);
	float rough = mix(0.88, 0.95, wb);

	// --- weit draußen: dunkle Waldstücke auf den Hügeln
	float outer = smoothstep(mask_extent - 40.0, mask_extent + 80.0, max(abs(p.x), abs(p.y)));
	if (outer > 0.001) {
		float wood = smoothstep(0.52, 0.6, texture(noise, p * 0.0023 + vec2(0.2, 0.4)).r + (n2 - 0.5) * 0.1);
		vec3 canopy = vec3(0.03, 0.06, 0.02) * mix(0.7, 1.3, n3) * mix(0.8, 1.2, n2);
		grass = mix(grass, canopy, wood * outer);
		rough = mix(rough, 1.0, wood * outer);
	}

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
	field_w *= smoothstep(water_y + 0.6, water_y + 1.6, wpos.y);
	if (field_w > 0.001) {
		float furrow = 0.5 + 0.5 * sin(fp.x * 6.2832 / 0.75);
		vec3 sc; vec3 sn; float sh; float sd;
		layer(soil, soil_n, p, 0.25, k, sc, sn, sh, sd);
		vec3 field = sc * mix(0.78, 1.05, furrow);
		float crop = hash12(cell + 3.1);
		if (r < 0.2) {
			// junges Getreide: grüne Reihen auf Erde
			vec3 sprout = vec3(0.06, 0.11, 0.02) * mix(0.8, 1.15, n3) * clamp(sd, 0.6, 1.4);
			field = mix(field, sprout, smoothstep(0.35, 0.75, furrow) * 0.85 * mix(0.6, 1.0, crop));
		} else if (r < 0.32) {
			// reifes Getreide: gelblich
			vec3 wheat = vec3(0.3, 0.22, 0.07) * mix(0.85, 1.08, n3) * mix(0.9, 1.0, furrow) * clamp(sd, 0.7, 1.3);
			field = mix(field, wheat, 0.92);
		} else if (r < 0.4) {
			// Raps (Frühsommer: grün-gelb)
			vec3 rape = mix(vec3(0.07, 0.11, 0.015), vec3(0.42, 0.36, 0.015), smoothstep(0.3, 0.8, n3));
			field = mix(field, rape * clamp(sd, 0.7, 1.3), 0.9);
		}
		grass = mix(grass, field, field_w);
		nrm = normalize(mix(nrm, sn, field_w * 0.8));
	}

	// --- Waldboden unter Bäumen (Höhen-Mischung)
	float fwt = smoothstep(0.1, 0.6, m.a + (n3 - 0.5) * 0.3);
	if (fwt > 0.001) {
		vec3 fc2; vec3 fn; float fh; float fd;
		layer(forest, forest_n, p, 0.3, k, fc2, fn, fh, fd);
		float fw = hblend(fwt, gh, fh);
		// Laub im Frühsommer: alt, braun-grau, nicht herbstlich orange
		vec3 litter = mix(fc2, vec3(dot(fc2, LUMA)) * vec3(1.0, 0.92, 0.78), 0.45) * 0.7;
		grass = mix(grass, litter, fw);
		nrm = normalize(mix(nrm, fn, fw));
		gh = mix(gh, fh, fw);
	}

	// --- Ufer: dunkler, nasser Matsch am Teichrand
	float bank = 1.0 - smoothstep(water_y + 0.05, water_y + 0.75, wpos.y + (n3 - 0.5) * 0.35);
	if (bank > 0.001) {
		vec3 mc; vec3 mn; float mh; float md0;
		layer(mud, mud_n, p, 0.3, k, mc, mn, mh, md0);
		float bw = hblend(bank * 0.9, gh, mh * 0.6);
		// nasser Uferschlamm: graubraun statt orange (das Foto ist rötlich)
		vec3 wet_mud = mix(vec3(dot(mc, LUMA)), mc, 0.45) * vec3(0.6, 0.56, 0.5);
		grass = mix(grass, wet_mud, bw);
		nrm = normalize(mix(nrm, mn, bw * 0.7));
		rough = mix(rough, 0.4, bw * 0.6);
	}

	// --- Kies/Schotter (Bankette, Feldwege, Baustelle): Steine schauen zuerst durch
	float gwt = smoothstep(0.25, 0.65, m.g + (n3 - 0.5) * 0.35);
	if (gwt > 0.001) {
		vec3 gc; vec3 gn; float gh2; float gd;
		layer(gravel, gravel_n, p, 0.42, k, gc, gn, gh2, gd);
		gc = mix(vec3(dot(gc, LUMA)), gc, 0.45) * vec3(0.98, 0.95, 0.9);
		float gw = hblend(gwt, gh, gh2);
		grass = mix(grass, gc, gw);
		nrm = normalize(mix(nrm, gn, gw));
		rough = mix(rough, 0.95, gw);
		gh = mix(gh, gh2, gw);
	}

	// --- Matsch / Trampelpfade: füllt die Lücken zuerst
	float mwt = smoothstep(0.3, 0.7, m.r + (texture(noise, p * 0.31).r - 0.5) * 0.6);
	if (mwt > 0.001) {
		vec3 mc; vec3 mn; float mh; float md0;
		layer(mud, mud_n, p, 0.45, 1.0 - k, mc, mn, mh, md0);
		float mw = hblend(mwt, gh, 1.0 - mh * 0.5);
		vec3 md = mc * vec3(0.72, 0.66, 0.6);
		grass = mix(grass, md, mw);
		nrm = normalize(mix(nrm, mn, mw));
		rough = mix(rough, mix(0.65, 0.3, smoothstep(0.55, 0.8, n3)), mw);
	}

	// --- Uferstreifen: dunkler, nass
	float shore = smoothstep(0.6, -0.9, wpos.y);
	grass = mix(grass, grass * vec3(0.55, 0.5, 0.42), shore);
	rough = mix(rough, 0.45, shore * 0.6);

	ALBEDO = grass;
	NORMAL_MAP = mix(nrm * 0.5 + 0.5, vec3(0.5, 0.5, 1.0), far * 0.5);
	NORMAL_MAP_DEPTH = 1.3;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	AO = mix(0.55, 1.0, clamp(gh * 1.4, 0.0, 1.0));
	AO_LIGHT_AFFECT = 0.25;
}
