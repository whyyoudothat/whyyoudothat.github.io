shader_type spatial;
render_mode cull_disabled;
// Bauzaun-Gitter: dünne Drähte, dazwischen durchsichtig.

uniform vec2 cells = vec2(36.0, 20.0);
uniform float wire = 0.07;
uniform vec4 color : source_color = vec4(0.62, 0.63, 0.62, 1.0);

void fragment() {
	vec2 f = fract(UV * cells);
	float line = step(f.x, wire) + step(f.y, wire);
	if (line < 0.5) {
		discard;
	}
	ALBEDO = color.rgb;
	METALLIC = 0.8;
	ROUGHNESS = 0.45;
}
