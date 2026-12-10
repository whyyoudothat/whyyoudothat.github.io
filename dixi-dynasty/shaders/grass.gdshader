shader_type spatial;
// Grashalme mit Wind (große Böen + Zittern), Farbe von dunkel (unten) nach hell
// (Spitze), fleckig wie echte Wiesen; zum Rand des Gras-Bereichs werden sie kleiner.
render_mode cull_disabled;

uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 cam_pos = vec3(0.0);
uniform float radius = 40.0;
uniform vec3 root_col : source_color = vec3(0.1, 0.15, 0.04);
uniform vec3 tip_col : source_color = vec3(0.36, 0.46, 0.15);
uniform vec3 dry_col : source_color = vec3(0.48, 0.44, 0.24);

varying float h;
varying float rnd;
varying float patchy;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = distance(wp.xz, cam_pos.xz);
	float shrink = 1.0 - smoothstep(radius * 0.55, radius, d);
	h = COLOR.r;
	rnd = COLOR.g;
	float t = TIME;
	vec2 gust_uv = wp.xz * 0.03 + vec2(t * 0.05, t * 0.02);
	float gust = texture(noise, gust_uv).r;
	float sway = (gust - 0.4) * 0.35 + sin(t * 2.2 + wp.x * 0.7 + wp.z * 0.4) * 0.06 + sin(t * 7.0 + rnd * 30.0) * 0.015;
	vec3 bend = vec3(sway, 0.0, sway * 0.5) * h * h;
	VERTEX = (inverse(mat3(MODEL_MATRIX)) * bend) + VERTEX;
	VERTEX.y *= shrink;
	patchy = texture(noise, wp.xz * 0.05).r;
}

void fragment() {
	vec3 c = mix(root_col, tip_col, smoothstep(0.0, 1.0, h));
	c = mix(c, dry_col * mix(0.6, 1.0, h), smoothstep(0.55, 0.85, patchy) * 0.55 + step(0.93, rnd) * 0.5);
	c *= mix(0.8, 1.15, rnd);
	ALBEDO = c;
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	BACKLIGHT = c * 0.6;
	AO = mix(0.35, 1.0, h);
	AO_LIGHT_AFFECT = 0.4;
}
