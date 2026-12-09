shader_type spatial;
// Haut und Kleidung der Rocketbox-Menschen: Foto-Textur, Normalen, Rauheit,
// etwas Lichtdurchlässigkeit bei Haut (Ohren/Gesicht wirken sonst wie Plastik).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap;
uniform float skin = 0.35;
instance uniform vec4 tint : source_color = vec4(1.0);

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb;
	ALBEDO = c * tint.rgb;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = clamp(texture(rough_tex, UV).r, 0.35, 1.0);
	SPECULAR = 0.35;
	// Haut grob an der Farbe erkennen (rötlich, nicht grau)
	float skinish = smoothstep(0.02, 0.12, c.r - c.b) * skin;
	SSS_STRENGTH = skinish * 0.35;
	BACKLIGHT = vec3(0.25, 0.08, 0.05) * skinish;
}
