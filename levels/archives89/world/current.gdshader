shader_type spatial;
uniform sampler2D flow_map : repeat_enable, filter_linear_mipmap;
uniform bool lava = false;
varying vec2 coords;
varying float top;

void vertex() {
	vec3 world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	top = step(.5,NORMAL.y);
	coords = top > .5 ? world.xz : vec2(world.x+world.z,world.y);
}

void fragment() {
	float t = TIME*(lava ? .027 : .12);
	vec2 drift = mix(vec2(.0,t*2.2),vec2(.48*t,-.31*t),top);
	vec4 swell = texture(flow_map,coords*.085+drift);
	vec4 ripple = texture(flow_map,coords*.24+drift*.72+swell.rg*.073);
	vec2 slopes = (swell.rg+ripple.rg-1.)*.33;
	vec3 offset = mix(vec3(slopes,0.),vec3(slopes.x,0.,slopes.y),top);
	NORMAL = normalize(NORMAL+(VIEW_MATRIX*vec4(offset,0.)).xyz);
	float crest = smoothstep(.6,.79,swell.b*.54+ripple.b*.46);
	if (lava) {
		float crust = smoothstep(.37,.58,swell.b*.57+ripple.b*.43);
		ALBEDO = vec3(.14,.046,.021)*crust;
		EMISSION = mix(vec3(2.6,.73,.08),vec3(.49,.031,.004),crust)*(1.-crest);
		ROUGHNESS = .57;
	} else {
		ALBEDO = mix(vec3(.029,.14,.19),vec3(.16,.44,.45),swell.b)+crest*.28;
		ROUGHNESS = .12+.36*crest;
		SPECULAR = .61;
	}
}
