shader_type spatial;
render_mode unshaded;

// Each extra is one mesh. UV.x identifies a moving part, UV.y its pivot
// height. INSTANCE_CUSTOM supplies the pose sampled by the town clock.
mat2 turn(float a) {
	float c = cos(a);
	float s = sin(a);
	return mat2(vec2(c,s), vec2(-s,c));
}

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float stride = INSTANCE_CUSTOM.y;
	float swing = sin(phase) * stride;
	float side = sign(UV.x);
	float part = abs(UV.x);
	if (part == 1.0 || part == 2.0) {
		bool arm = part == 1.0;
		mat2 step_rotation = turn(swing * side * (arm ? -0.86 : 1.0));
		VERTEX.y -= UV.y;
		VERTEX.yz = step_rotation * VERTEX.yz;
		NORMAL.yz = step_rotation * NORMAL.yz;
		if (arm && side > 0.0) {
			mat2 wave = turn(INSTANCE_CUSTOM.z);
			VERTEX.x -= 0.42;
			VERTEX.xy = wave * VERTEX.xy;
			VERTEX.x += 0.42;
			NORMAL.xy = wave * NORMAL.xy;
		}
		VERTEX.y += UV.y;
	} else if (part == 3.0) {
		mat2 glance = turn(INSTANCE_CUSTOM.w);
		VERTEX.xz = glance * VERTEX.xz;
		NORMAL.xz = glance * NORMAL.xz;
		VERTEX.y += 0.017 * sin(phase);
	}
	VERTEX.y += abs(swing) * 0.085;
}

void fragment() {
	float light = dot(NORMAL,normalize(vec3(-0.42,0.61,0.78)));
	vec3 ink = mix(vec3(0.84,0.73,0.72),vec3(1.0),smoothstep(0.02,0.07,light));
	ALBEDO = mix(vec3(0.12,0.08,0.17), COLOR.rgb * ink, smoothstep(0.09,0.19,dot(NORMAL,VIEW)));
}
