shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(0.12, 0.09, 0.07, 0.58);
uniform vec4 mid_color : source_color = vec4(0.10, 0.08, 0.06, 0.18);
uniform vec4 bottom_color : source_color = vec4(0.14, 0.09, 0.06, 0.82);

void fragment() {
	float v = UV.y;
	vec4 color = mix(top_color, mid_color, smoothstep(0.0, 0.42, v));
	color = mix(color, bottom_color, smoothstep(0.42, 1.0, v));
	COLOR = color;
}
