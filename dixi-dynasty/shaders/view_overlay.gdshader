shader_type canvas_item;
// Was man vor den Augen hat: Maskenrand, Gestank-Schleier, Kotz-Schwindel, Dunkelheit im Dixi.

uniform int mask_tier = 0;      // 0 keine, 1 OP-Maske, 2 Atemschutz, 3 Gasmaske, 4 Raumhelm
uniform float stench = 0.0;     // 0..1
uniform float sick = 0.0;       // 0..1 (gerade am Kotzen)
uniform float dark = 0.0;       // 0..1 (im Dixi)
uniform float aspect = 1.777;
uniform float time = 0.0;

float soft(float edge, float w, float x) {
	return smoothstep(edge - w, edge + w, x);
}

void fragment() {
	vec2 uv = UV;
	vec2 c = (uv - 0.5) * vec2(aspect, 1.0);
	vec4 col = vec4(0.0);
	// Gestank: gelbgrüner Schleier vom Rand her, leicht wabernd
	float r = length(c);
	float wob = sin(time * 1.3 + uv.y * 6.0) * 0.03;
	float stink = stench * soft(0.55 + wob, 0.35, r);
	col = mix(col, vec4(0.45, 0.5, 0.12, 0.55), stink);
	// Kotzen: grünlich, verschwommener Rand
	col = mix(col, vec4(0.35, 0.42, 0.1, 0.65), sick * soft(0.35, 0.3, r));
	// Masken
	if (mask_tier == 1) {
		// OP-Maske: unscharfer hellblauer Stoffrand unten
		// (sehr nah am Auge, also unscharf und nur ein schmaler Rand)
		float edge = 0.955 - 0.05 * cos((uv.x - 0.5) * 3.2);
		float m = soft(edge, 0.05, uv.y);
		float pleat = 0.94 + 0.06 * sin(uv.y * 90.0);
		col = mix(col, vec4(vec3(0.66, 0.79, 0.85) * pleat, 0.9), m);
	} else if (mask_tier == 2) {
		// Atemschutz: dunkler Gummirand unten, zwei Filter links/rechts
		float edge = 0.86 - 0.08 * cos((uv.x - 0.5) * 3.0);
		float m = soft(edge, 0.03, uv.y);
		vec2 f1 = (uv - vec2(0.12, 1.02)) * vec2(aspect, 1.0);
		vec2 f2 = (uv - vec2(0.88, 1.02)) * vec2(aspect, 1.0);
		m = max(m, 1.0 - soft(0.28, 0.04, min(length(f1), length(f2))));
		col = mix(col, vec4(0.12, 0.13, 0.14, 0.98), m);
	} else if (mask_tier == 3) {
		// Gasmaske: man schaut durch zwei runde Gläser
		vec2 l1 = (uv - vec2(0.3, 0.47)) * vec2(aspect, 1.0);
		vec2 l2 = (uv - vec2(0.7, 0.47)) * vec2(aspect, 1.0);
		float lens = min(length(l1), length(l2));
		float m = soft(0.5, 0.05, lens);
		col = mix(col, vec4(0.05, 0.05, 0.06, 0.99), m);
		col = mix(col, vec4(0.6, 0.7, 0.75, 0.08), (1.0 - m) * soft(0.38, 0.1, lens));
	} else if (mask_tier >= 4) {
		// Raumhelm: abgerundetes Visier, goldener Schimmer, Spiegelung
		vec2 q = abs(uv - 0.5) * 2.0;
		float d = length(max(q - vec2(0.72, 0.62), 0.0));
		float m = soft(0.3, 0.06, d);
		col = mix(col, vec4(0.85, 0.85, 0.88, 0.97), m);
		col = mix(col, vec4(1.0, 0.85, 0.4, 0.07), 1.0 - m);
		float streak = smoothstep(0.03, 0.0, abs(uv.x * 0.6 + uv.y - 0.45)) * (1.0 - m);
		col = mix(col, vec4(1.0, 1.0, 1.0, 0.18), streak);
	}
	// Im Dixi: fast dunkel
	col = mix(col, vec4(0.02, 0.03, 0.04, 0.82), dark * soft(0.1, 0.5, r + 0.25));
	COLOR = col;
}
