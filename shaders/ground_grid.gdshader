shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.07, 0.05, 0.045, 1.0);
uniform vec4 line_color : source_color = vec4(0.72, 0.53, 0.18, 1.0);
uniform float cell_size = 4.0;
uniform float line_strength = 0.55;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 coord = world_pos.xz / cell_size;
	vec2 grid = abs(fract(coord - 0.5) - 0.5) / fwidth(coord);
	float line = 1.0 - min(min(grid.x, grid.y), 1.0);
	ALBEDO = mix(base_color.rgb, line_color.rgb, line * line_strength);
	ROUGHNESS = 0.92;
}
