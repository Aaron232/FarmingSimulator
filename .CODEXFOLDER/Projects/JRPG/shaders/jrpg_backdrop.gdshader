shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(0.05, 0.08, 0.17, 1.0);
uniform vec4 mid_color : source_color = vec4(0.16, 0.06, 0.20, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.02, 0.02, 0.06, 1.0);
uniform vec4 aurora_color : source_color = vec4(0.18, 0.90, 1.0, 1.0);
uniform vec4 ember_color : source_color = vec4(1.0, 0.55, 0.18, 1.0);
uniform float intensity = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 uv = UV;
	vec4 base = mix(top_color, mid_color, smoothstep(0.0, 0.62, uv.y));
	base = mix(base, bottom_color, smoothstep(0.58, 1.0, uv.y));

	float wave_a = sin((uv.x * 5.8) + (TIME * 0.7)) * 0.5 + 0.5;
	float wave_b = sin(((uv.x + uv.y) * 10.0) - (TIME * 0.95)) * 0.5 + 0.5;
	float aurora = smoothstep(0.52, 0.9, wave_a * wave_b) * smoothstep(0.96, 0.18, uv.y);
	float ember = smoothstep(0.994, 1.0, hash(floor((uv + vec2(TIME * 0.015, -TIME * 0.03)) * vec2(120.0, 68.0))));
	float vignette = smoothstep(0.82, 0.24, distance(uv, vec2(0.5, 0.52)));
	float scanline = sin((uv.y * 900.0) + TIME * 18.0) * 0.012;

	vec4 color = base;
	color.rgb += aurora_color.rgb * aurora * 0.22 * intensity;
	color.rgb += ember_color.rgb * ember * 0.30 * intensity;
	color.rgb *= 0.70 + vignette * 0.42;
	color.rgb += scanline;
	COLOR = color;
}
