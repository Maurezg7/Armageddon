shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix;

uniform vec4 tint : source_color;
uniform vec2 meters;
uniform float charge : hint_range(0.0, 1.0);

void fragment() {
	vec2 p = abs(UV - 0.5) * 2.0;
	vec2 gap = (1.0 - p) * meters * 0.5;
	float edge = 1.0 - smoothstep(0.055, 0.12, min(gap.x, gap.y));
	float sweep = 1.0 - smoothstep(0.0, 0.09, abs(gap.x - 0.5 * meters.x * charge));
	float marks = abs(fract(gap.y * 0.62 - p.x * 0.38) - 0.5);
	float chevron = (1.0 - smoothstep(0.025, 0.065, marks)) * smoothstep(0.22, 0.6, p.x);
	float flash = max(edge, max(chevron * 0.8, sweep));
	ALBEDO = mix(tint.rgb, vec3(1.0, 0.95, 0.76), flash * (0.54 + 0.42 * charge));
	ALPHA = min(0.98, 0.22 + charge * charge * 0.38 + flash * 0.70);
}
