shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform vec4 color_bottom : source_color = vec4(1.0, 0.55, 0.1, 1.0);
uniform vec4 color_top : source_color = vec4(0.55, 0.55, 0.62, 1.0); 
uniform float gradient_start : hint_range(0.0, 1.0) = 0.0;
uniform float gradient_end : hint_range(0.0, 1.0) = 1.0;
uniform float gradient_curve : hint_range(0.2, 4.0) = 1.0;
uniform float alpha : hint_range(0.0, 1.0) = 1.0;

uniform float speed : hint_range(0.0, 2.0) = 0.35;
uniform float noise_scale : hint_range(0.5, 8.0) = 2.5;
uniform float wobble : hint_range(0.0, 1.0) = 0.25;
uniform float wobble_freq : hint_range(0.0, 10.0) = 3.0;
uniform float base_width : hint_range(0.02, 0.5) = 0.08;
uniform float spread : hint_range(0.0, 0.6) = 0.22;
uniform float threshold : hint_range(0.0, 1.0) = 0.45;
uniform float edge_softness : hint_range(0.0, 0.3) = 0.02;
uniform int posterize_steps : hint_range(1, 6) = 2;
uniform float fade_top : hint_range(0.0, 1.0) = 0.6;
uniform sampler2D noise_tex : repeat_enable, filter_linear;

void fragment() {
	vec2 uv = UV;
	float h = 1.0 - uv.y;

	float t = TIME * speed;
	float sway = sin(h * wobble_freq - t * 4.0) * wobble * h
			   + sin(h * wobble_freq * 2.3 - t * 6.0) * wobble * 0.3 * h;

	float x = uv.x - 0.5 - sway * 0.5;

	float width = base_width + spread * h;

	vec2 nuv = vec2(uv.x * noise_scale * 0.6, h * noise_scale - t);
	float n = texture(noise_tex, nuv).r;
	float n2 = texture(noise_tex, nuv * 2.1 + vec2(0.37, -t * 0.7)).r;
	float noise = n * 0.65 + n2 * 0.35;

	float d = abs(x) / width;
	d += (noise - 0.5) * 0.9 * h;
	float shape = 1.0 - d;

	shape *= 1.0 - smoothstep(1.0 - fade_top, 1.0, h);
	shape *= smoothstep(0.0, 0.06, h);

	float cut = smoothstep(threshold - edge_softness, threshold + edge_softness, shape);
	float steps = float(posterize_steps);
	float tone = floor(clamp(shape, 0.0, 0.999) * steps) / steps;

	float g = smoothstep(gradient_start, gradient_end, h);
	g = pow(g, gradient_curve);
	vec3 base_col = mix(color_bottom.rgb, color_top.rgb, g);

	ALBEDO = base_col * (0.7 + 0.3 * tone);
	ALPHA = cut * alpha;
}
