shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// Haare, Wimpern, Augenbrauen der Rocketbox-Menschen (Textur mit Alpha).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
instance uniform vec4 tint : source_color = vec4(1.0);

void fragment() {
	vec4 c = texture(albedo_tex, UV);
	ALBEDO = c.rgb * tint.rgb;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	ROUGHNESS = 0.6;
	SPECULAR = 0.3;
	BACKLIGHT = vec3(0.15);
}
