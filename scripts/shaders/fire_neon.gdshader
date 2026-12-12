shader_type spatial;

uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable, hint_default_white;

uniform vec3 target_color : source_color = vec3(1.0, 0.5, 0.0);
uniform float hue_range : hint_range(0.0, 0.5) = 0.06;
uniform float softness : hint_range(0.001, 0.2) = 0.03;
uniform float min_saturation : hint_range(0.0, 1.0) = 0.5;
uniform float min_brightness : hint_range(0.0, 1.0) = 0.8;

uniform float glow_energy : hint_range(0.0, 16.0) = 3.0;
uniform float pulse_speed : hint_range(0.0, 10.0) = 2.0;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.15;

vec3 rgb_to_hsv(vec3 c) {
	vec4 k = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, k.wz), vec4(c.gb, k.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 to_srgb(vec3 c) {
	return pow(c, vec3(1.0 / 2.2));
}

void fragment() {
	vec3 tex = texture(albedo_texture, UV).rgb;
	vec3 hsv = rgb_to_hsv(to_srgb(tex));
	float target_hue = rgb_to_hsv(to_srgb(target_color)).x;

	float hue_distance = abs(hsv.x - target_hue);
	hue_distance = min(hue_distance, 1.0 - hue_distance);

	float mask = 1.0 - smoothstep(hue_range, hue_range + softness, hue_distance);
	mask *= smoothstep(min_saturation - 0.05, min_saturation + 0.05, hsv.y);
	mask *= smoothstep(min_brightness - 0.05, min_brightness + 0.05, hsv.z);

	float pulse = 1.0 + sin(TIME * pulse_speed) * pulse_amount;

	ALBEDO = tex;
	ROUGHNESS = 0.6;
	EMISSION = tex * mask * glow_energy * pulse;
}
