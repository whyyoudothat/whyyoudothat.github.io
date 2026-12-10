shader_type spatial;
// Fußballrasen: Mähstreifen, Kreidelinien, abgenutzte Stellen vor den Toren.
// Ebene 72 x 48 m, Spielfeld 64 x 40 m.

uniform vec2 plane_size = vec2(72.0, 48.0);
uniform vec2 field = vec2(64.0, 40.0);

float line_box(vec2 p, vec2 half_size, float w) {
	vec2 d = abs(p) - half_size;
	float outside = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
	return 1.0 - smoothstep(w * 0.5, w * 0.5 + 0.03, abs(outside));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * plane_size;
	float stripe = step(0.5, fract(p.x / 6.4));
	vec3 g1 = vec3(0.16, 0.30, 0.08);
	vec3 g2 = vec3(0.20, 0.36, 0.10);
	vec3 col = mix(g1, g2, stripe);
	float n = vnoise(p * 1.7) * 0.5 + vnoise(p * 7.0) * 0.3 + vnoise(p * 31.0) * 0.2;
	col *= 0.85 + n * 0.3;
	// abgenutzt vor den Toren und im Mittelkreis
	float wear = 0.0;
	wear = max(wear, 1.0 - smoothstep(2.0, 7.0, length((p - vec2(field.x * 0.5 - 4.0, 0.0)) * vec2(1.0, 1.6))));
	wear = max(wear, 1.0 - smoothstep(2.0, 7.0, length((p + vec2(field.x * 0.5 - 4.0, 0.0)) * vec2(1.0, 1.6))));
	wear = max(wear, (1.0 - smoothstep(0.0, 4.0, length(p))) * 0.6);
	wear *= smoothstep(0.3, 0.7, vnoise(p * 2.3) + 0.2);
	col = mix(col, vec3(0.32, 0.25, 0.16), wear * 0.75);
	// Linien
	vec2 h = field * 0.5;
	float w = 0.12;
	float l = line_box(p, h, w);
	l = max(l, 1.0 - smoothstep(w * 0.5, w * 0.5 + 0.03, abs(p.x)) * step(abs(p.y), h.y));
	l = max(l, 1.0 - smoothstep(w * 0.5, w * 0.5 + 0.03, abs(length(p) - 9.15)));
	l = max(l, 1.0 - smoothstep(0.15, 0.2, length(p)));
	for (float s = -1.0; s <= 1.0; s += 2.0) {
		vec2 q = p - vec2(s * (h.x - 8.25), 0.0);
		l = max(l, line_box(q, vec2(8.25, 16.0), w));
		vec2 q2 = p - vec2(s * (h.x - 2.75), 0.0);
		l = max(l, line_box(q2, vec2(2.75, 7.3), w));
		l = max(l, 1.0 - smoothstep(0.12, 0.17, length(p - vec2(s * (h.x - 11.0), 0.0))));
	}
	col = mix(col, vec3(0.92, 0.93, 0.9), clamp(l, 0.0, 1.0) * 0.9);
	ALBEDO = col;
	ROUGHNESS = 0.85;
	SPECULAR = 0.3;
}
