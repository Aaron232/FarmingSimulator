shader_type canvas_item;

uniform vec4 tint : source_color = vec4(0.12, 0.17, 0.34, 0.76);
uniform vec4 glow : source_color = vec4(0.36, 0.88, 1.0, 0.85);
uniform float speed = 0.45;

void fragment() {
	vec2 uv = UV;
	float edge = smoothstep(0.0, 0.05, uv.x) * smoothstep(1.0, 0.95, uv.x) * smoothstep(0.0, 0.08, uv.y) * smoothstep(1.0, 0.92, uv.y);
	float band = smoothstep(0.018, 0.0, abs(fract(uv.x + uv.y * 0.55 - TIME * speed) - 0.5));
	float line = sin((uv.y * 170.0) + TIME * 3.0) * 0.025;
	vec4 color = tint;
	color.rgb += glow.rgb * band * 0.28;
	color.rgb += glow.rgb * (1.0 - edge) * 0.16;
	color.rgb += line;
	COLOR = color;
}
