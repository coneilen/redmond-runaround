shader_type spatial;
render_mode unshaded;
uniform vec4 pigment : source_color;

void fragment() {
	// A consistent studio key keeps faces readable on both sides of the street.
	float diffuse = dot(NORMAL, normalize(vec3(-0.42, 0.61, 0.78)));
	float lit = smoothstep(0.035, 0.055, diffuse);
	vec3 shade = mix(vec3(0.88, 0.74, 0.70), vec3(1.0), max(lit,step(0.95,pigment.b)));
	float rim = smoothstep(0.12, 0.19, dot(NORMAL, VIEW));
	ALBEDO = mix(vec3(0.12,0.083,0.16),pigment.rgb * shade, rim);
}
