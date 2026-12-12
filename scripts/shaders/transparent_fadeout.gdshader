shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_enable;
uniform vec4 albedo_tint : source_color = vec4(1.0);
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform bool use_texture_alpha = false;

uniform vec3 fade_direction = vec3(0.0, 1.0, 0.0);
uniform float fade_start = 0.0;
uniform float fade_end = 1.0;
uniform float fade_curve : hint_range(0.2, 4.0) = 1.0;
uniform bool world_space = false;
uniform bool invert = false;

varying vec3 pos;

void vertex() {
	pos = world_space ? (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz : VERTEX;
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV * uv_scale + uv_offset);

	float along = dot(pos, normalize(fade_direction));
	float f = smoothstep(fade_start, fade_end, along);
	f = pow(f, fade_curve);
	float fade = invert ? f : 1.0 - f;

	ALBEDO = tex.rgb * albedo_tint.rgb;

	float base_alpha = albedo_tint.a * (use_texture_alpha ? tex.a : 1.0);
	ALPHA = base_alpha * fade;
}
