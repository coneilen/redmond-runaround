shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// Reversed depth is proportional to reciprocal distance. Its second difference
// cancels the slope of the road, even when looking almost along the asphalt.
void fragment() {
	vec2 step_uv = 1.0 / VIEWPORT_SIZE;
	float center = texture(depth_map, SCREEN_UV).r;
	vec2 curvature = vec2(0.0);
	for (int i = 0; i < 2; i++) {
		vec2 offset = i == 0 ? vec2(step_uv.x,0.0) : vec2(0.0,step_uv.y);
		curvature[i] = texture(depth_map, SCREEN_UV + offset).r + texture(depth_map, SCREEN_UV - offset).r - 2.0 * center;
	}
	float edge = max(abs(curvature.x),abs(curvature.y));
	float line = smoothstep(0.009,0.045,edge / max(center,0.0005));
	ALBEDO = vec3(0.10,0.085,0.17);
	ALPHA = line * mix(0.27,0.89,smoothstep(0.001,0.009,center + edge));
}
