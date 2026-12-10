shader_type spatial;
render_mode unshaded;
// LED-Leinwand der Festivalbühne: wabernde Farben, Pixelraster, Bandname-Balken.

uniform float brightness = 1.6;

void fragment() {
	vec2 uv = UV;
	float t = TIME * 0.6;
	vec3 a = vec3(0.9, 0.25, 0.1);
	vec3 b = vec3(0.15, 0.3, 0.95);
	vec3 c = vec3(0.95, 0.75, 0.2);
	float w = sin(uv.x * 6.0 + t * 2.0) * 0.5 + sin(uv.y * 9.0 - t * 1.3) * 0.5;
	w += sin(length(uv - vec2(0.5 + 0.3 * sin(t), 0.5)) * 18.0 - t * 4.0);
	vec3 col = mix(a, b, 0.5 + 0.5 * sin(w + t));
	col = mix(col, c, 0.5 + 0.5 * sin(w * 1.7 - t * 0.7));
	// Pixelraster der LED-Wand
	vec2 px = fract(uv * vec2(192.0, 96.0));
	float led = smoothstep(0.0, 0.2, px.x) * smoothstep(1.0, 0.8, px.x) * smoothstep(0.0, 0.2, px.y) * smoothstep(1.0, 0.8, px.y);
	col *= 0.35 + 0.65 * led;
	ALBEDO = col * brightness * 0.6;
}
