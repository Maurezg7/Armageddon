shader_type spatial;
uniform vec4 stone : source_color;
uniform vec4 trim : source_color;
uniform vec2 route[4];
uniform int style;
uniform sampler2D surface_map : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D contact_map : repeat_disable, filter_linear;
varying vec2 pos;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz;
}

float variation(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031, .1030, .0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	bool forest = style == 4 || style == 15 || style == 18;
	bool metal = style == 0 || style == 19;
	bool ice = style == 12 || style == 13;
	bool basalt = style == 10 || style == 11 || style == 14;
	vec2 tile = pos / vec2(3.5, 2.4);
	if (metal) tile = pos / vec2(3.8, 5.4);
	else if (forest) tile = pos / vec2(2.1, .72);
	else if (ice || basalt || style == 23) {
		tile += .18 * sin(tile.yx * 1.73) + .03 * sin(tile.yx * 10.7);
		tile.x += .5 * mod(floor(tile.y), 2.);
	} else tile.x += .5 * mod(floor(tile.y), 2.);
	vec2 a = min(fract(tile), 1. - fract(tile));
	float inset = min(a.x, a.y);
	float seams = smoothstep(.002, .017, inset);
	float grain = variation(floor(pos * 8.));
	vec3 ground = stone.rgb * (.68 + .24 * variation(floor(tile)) + .071 * grain) * mix(.52, 1., seams);
	float trail = 100.;
	float distance_along = 0.;
	for (int i = 0; i < 3; i++) {
		vec2 axis = route[i + 1] - route[i];
		vec2 rel = pos - route[i];
		float along = clamp(dot(rel, axis) / dot(axis, axis), 0., 1.);
		float d = length(rel - axis * along);
		if (d < trail) {
			trail = d;
			distance_along = length(axis) * along;
		}
	}
	float border = 1. - smoothstep(.035, .105, abs(trail - 2.15));
	float stripe = 1. - smoothstep(.01, .05, abs(trail - 2.33));
	float dash = step(.43, fract(distance_along * .55));
	ground *= mix(1.05, .84, smoothstep(2.15, 2.3, trail));
	if (metal) {
		float stamp = 1. - smoothstep(.012, .019, abs(inset - .046));
		ground *= 1. - stamp * .38;
		vec2 corner = abs(a - vec2(.075, .062)) * vec2(.8, 1.);
		ground *= mix(.28, 1., smoothstep(.009, .016, length(corner)));
		float trench = abs(abs(pos.x) - 17.);
		float bands = smoothstep(.45, .5, fract((pos.y + pos.x) * .96));
		ground = mix(ground, mix(stone.rgb * .28, trim.rgb * .88, bands), 1. - smoothstep(.38, .42, trench));
	}
	if (forest) {
		float mottling = .45 + .06 * sin(pos.x * .94 + sin(pos.y)) + .09 * variation(floor(pos * 1.7));
		ground = mix(ground, stone.rgb * mottling * vec3(.71, .98, .61), smoothstep(1.9, 4.4, trail + grain));
	} else if (ice) {
		ground = mix(ground, vec3(.53, .69, .76), .27 * smoothstep(7., 14., trail + 3. * sin(pos.x * .39) + grain));
	} else if (basalt) {
		float vein = smoothstep(4., 11., trail) * (1. - smoothstep(.006, .018, inset)) * .5;
		ground = mix(ground, vec3(.76, .225, .083), vein);
	} else if (style == 23) {
		ground *= mix(vec3(.76, .92, .84), vec3(.62, .42, .37), smoothstep(4., 11., trail));
	} else if (style == 6 || style == 9 || style == 20 || style == 21) {
		float bank = smoothstep(20., 20.2, abs(pos.x));
		ground = mix(ground, vec3(.11, .29, .37) * (.71 + .055 * grain + .065 * sin(pos.y * 22. + sin(pos.x * 1.7))), bank);
	}
	ground = mix(ground, trim.rgb, (border + dash * stripe) * (.5 + .19 * grain));
	float circle = abs(length(pos - route[3]) - 8.95);
	ground = mix(ground, trim.rgb, (1. - smoothstep(.045, .13, circle)) * .44);
	vec4 grain_map = texture(surface_map,pos * .361);
	vec4 drift = texture(surface_map,pos * .058 + .23);
	float wear = grain_map.b*.74 + drift.b*.26;
	float damp = smoothstep(.52,.82,drift.a) * (1. - smoothstep(.0,.76,wear));
	ground *= (.54 + wear*.86) * (1.-.32*damp);
	vec2 slope = (grain_map.rg*2.-1.)*(metal ? .27 : .54);
	vec2 bevel = (1.-smoothstep(vec2(.002),vec2(.011),a)) * sign(fract(tile)-.5);
	slope += bevel * .23;
	NORMAL = normalize(NORMAL+(VIEW_MATRIX*vec4(slope.x,0.,-slope.y,0.)).xyz);
	float contact = texture(contact_map,pos / 64. + .5).r;
	ALBEDO = ground * contact;
	AO = contact;
	METALLIC = metal ? .31 : .018;
	ROUGHNESS = clamp(grain_map.a-.21*damp+.1*(1.-seams),.35,.97);
	SPECULAR = metal ? .53 : .29;
}
