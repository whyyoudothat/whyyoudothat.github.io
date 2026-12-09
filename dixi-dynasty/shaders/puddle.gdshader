shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// Pfütze: dunkler nasser Rand und eine spiegelnde, trübe Oberfläche.

uniform float seed = 0.0;
uniform float fade = 1.0;
uniform sampler2D noise : filter_linear, repeat_enable;
uniform vec4 tint : source_color = vec4(0.55, 0.5, 0.2, 1.0);

void fragment() {
	vec2 c = UV - 0.5;
	float n = texture(noise, UV * 0.9 + vec2(seed)).r;
	float r = length(c * vec2(1.0, 1.25)) * 2.0 + (n - 0.5) * 0.55;
	float wet = 1.0 - smoothstep(0.75, 1.0, r);
	float water = 1.0 - smoothstep(0.55, 0.7, r);
	ALBEDO = mix(vec3(0.08, 0.09, 0.03), tint.rgb * 0.45, water);
	ROUGHNESS = mix(0.7, 0.04, water);
	METALLIC = 0.0;
	SPECULAR = mix(0.3, 0.9, water);
	ALPHA = clamp(wet * 0.55 + water * 0.4, 0.0, 0.92) * fade;
}
