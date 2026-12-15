shader_type spatial;
// Stoff-Wimpel an einer Wimpelkette: flattern im Wind (unten stärker als oben,
// jeder Wimpel etwas anders), Stoff-Gewebe, umgenähter Rand, Sonne scheint durch.
// UV.x: quer über den Wimpel (0..1), UV.y: von oben (0) bis zur Spitze (1).
// UV2.x: Zufall je Wimpel, UV2.y: Position entlang der Kette (m).
// COLOR: Stofffarbe. NORMAL: zeigt quer zur Kette (dahin flattert der Wimpel).
render_mode cull_disabled;

uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float wind = 1.0;

varying float depth;
varying float seed;

void vertex() {
	depth = UV.y;
	seed = UV2.x;
	float along = UV2.y;
	float t = TIME;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = texture(noise, vec2(along * 0.03 + t * 0.07, wp.z * 0.01 + t * 0.03)).r;
	float flap = sin(t * (3.1 + seed * 1.7) + seed * 40.0 + along * 0.9) * 0.55
		+ sin(t * (7.3 + seed * 2.3) + seed * 13.0) * 0.18;
	float push = (gust * 1.4 - 0.25 + flap * (0.35 + gust)) * wind;
	float bend = pow(depth, 1.6) * 0.16 * push;
	// leichtes Verdrehen über die Breite (der Stoff ist nicht steif)
	float twist = (UV.x - 0.5) * depth * 0.05 * sin(t * 5.0 + seed * 20.0) * wind;
	VERTEX += NORMAL * (bend + twist);
	// hängt bei Wind etwas hoch
	VERTEX.y += abs(bend) * 0.25 * depth;
}

void fragment() {
	vec3 c = COLOR.rgb;
	// Gewebe: feines Kreuzmuster
	vec2 w = UV * vec2(80.0, 110.0);
	float weave = 0.93 + 0.07 * (0.5 + 0.5 * sin(w.x * 6.2832)) * (0.5 + 0.5 * sin(w.y * 6.2832));
	// umgenähter Rand an den Schrägen (etwas dunkler, doppelt Stoff)
	float edge = min(UV.x - 0.5 * depth, 1.0 - 0.5 * depth - UV.x);
	float hem = 1.0 - smoothstep(0.0, 0.035, edge);
	// von der Sonne ausgeblichen + leicht schmutzig
	float fade = texture(noise, UV * 0.7 + vec2(seed * 3.0, seed)).r;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))) * 1.08, 0.04 + fade * 0.08);
	c *= weave * mix(1.0, 0.82, hem);
	ALBEDO = c;
	ROUGHNESS = 0.82;
	SPECULAR = 0.25;
	// Licht scheint durch den dünnen Stoff
	BACKLIGHT = c * 0.75;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
