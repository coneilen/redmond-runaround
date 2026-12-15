shader_type sky;

// A wraparound painted backdrop. Integer repeats keep the seam behind the camera invisible.
float puff(vec2 p, vec2 center, vec2 radii) {
	return length((p - center) / radii) - 1.0;
}

float cloud(vec2 p) {
	float d = puff(p, vec2(0.0, 0.0), vec2(0.36, 0.045));
	d = min(d, puff(p, vec2(-0.18, 0.034), vec2(0.106, 0.061)));
	d = min(d, puff(p, vec2(-0.035, 0.064), vec2(0.143, 0.108)));
	d = min(d, puff(p, vec2(0.127, 0.04), vec2(0.101, 0.074)));
	return min(d, puff(p, vec2(0.227, 0.02), vec2(0.08, 0.044)));
}

void sky() {
	float a = atan(EYEDIR.z, EYEDIR.x);
	float h = EYEDIR.y;
	vec3 paint = mix(vec3(0.60,0.91,1.0), vec3(0.14,0.61,0.99), smoothstep(-0.09,0.48,h));
	float u = a * 9.0 / TAU + 0.28;
	float phase = floor(u) * TAU / 9.0;
	vec2 p = vec2(fract(u)-0.5, h - 0.206 - 0.085*sin(phase*4.0));
	p *= vec2(1.24,1.6) + 0.36*cos(phase*3.0);
	float d = cloud(p);
	vec3 white = mix(vec3(1.0,0.995,0.94),vec3(0.81,0.93,1.0),smoothstep(-0.03,0.0,cloud(p+vec2(0.022,-0.026))));
	paint = mix(paint,white,1.0-smoothstep(-0.016,0.016,d));
	float ridge = 0.13 - 0.089*abs(sin(a*5.0+0.1)) + 0.014*sin(a*27.0) + 0.005*sin(a*71.0);
	if (h < ridge) {
		paint = h > 0.106 + 0.009*cos(a*91.0) ? vec3(0.92,0.98,1.0) : vec3(0.48,0.71,0.87);
	}
	if (h < 0.048 + 0.024*sin(a*13.0) + 0.008*cos(a*32.0)) { paint = vec3(0.34,0.71,0.73); }
	if (h < 0.022 + 0.014*cos(a*18.0) + 0.006*sin(a*253.0)) { paint = vec3(0.26,0.65,0.53); }
	COLOR = paint;
}
