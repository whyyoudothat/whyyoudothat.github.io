shader_type spatial;
// See/Hafen: kleine Wellen aus zwei wandernden Rauschmustern, Spiegelung des
// Himmels, am Ufer flach und durchsichtig, in der Tiefe dunkelgrün-blau.
render_mode depth_draw_always, cull_back;

uniform sampler2D noise_a : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_b : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 deep = vec3(0.025, 0.07, 0.08);
uniform vec3 shallow = vec3(0.12, 0.2, 0.17);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME;
	VERTEX.y += sin(wpos.x * 0.35 + t * 1.3) * 0.03 + sin(wpos.z * 0.27 - t * 1.1) * 0.03;
}

void fragment() {
	vec2 p = wpos.xz;
	float t = TIME;
	vec3 n1 = texture(noise_a, p * 0.045 + vec2(t * 0.012, t * 0.008)).rgb;
	vec3 n2 = texture(noise_b, p * 0.11 - vec2(t * 0.02, -t * 0.015)).rgb;
	NORMAL_MAP = normalize(mix(n1, n2, 0.5));
	NORMAL_MAP_DEPTH = 0.55;
	// Wassertiefe aus dem Tiefenpuffer
	float d = texture(depth_tex, SCREEN_UV).r;
	vec4 world = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	world.xyz /= world.w;
	float depth = clamp(-world.z - (-VERTEX.z), 0.0, 50.0);
	float clear = exp(-depth * 0.55);
	vec2 refr = SCREEN_UV + (NORMAL_MAP.xy - 0.5) * 0.02 * (1.0 - clear);
	vec3 below = texture(screen_tex, refr).rgb;
	vec3 water = mix(deep, shallow, exp(-depth * 0.18));
	ALBEDO = mix(water, below * shallow * 3.0, clear * 0.7);
	ROUGHNESS = 0.06;
	METALLIC = 0.0;
	SPECULAR = 0.6;
	float foam = smoothstep(0.25, 0.0, depth) * smoothstep(0.45, 0.7, texture(noise_a, p * 0.6 + t * 0.03).r);
	ALBEDO = mix(ALBEDO, vec3(0.75), foam * 0.6);
	ALPHA = mix(0.98, 0.55, clear) ;
}
