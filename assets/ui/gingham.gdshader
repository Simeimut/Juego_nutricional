shader_type canvas_item;

uniform vec4 base_color : source_color = vec4(0.99, 0.96, 0.91, 1.0);
uniform vec4 check_color : source_color = vec4(0.88, 0.94, 0.86, 1.0);
uniform vec4 stripe_color : source_color = vec4(0.82, 0.90, 0.79, 1.0);
uniform vec2 checks = vec2(32.0, 18.0);

void fragment() {
	vec2 grid = UV * checks;
	vec2 cell = floor(grid);
	vec2 local_uv = fract(grid);
	float checker = mod(cell.x + cell.y, 2.0);
	float crosshatch = max(
		step(0.86, local_uv.x),
		step(0.86, local_uv.y)
	);
	vec4 gingham = mix(base_color, check_color, checker * 0.62);
	COLOR = mix(gingham, stripe_color, crosshatch * 0.34);
}
