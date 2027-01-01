shader_type spatial;

// Textura empaquetada en metros. Normal XY, variación de albedo y rugosidad.
uniform sampler2D surface_map : repeat_enable, filter_linear_mipmap;
uniform float metal = 0.0;
uniform float relief = 0.28;
uniform float frequency = 0.38;
uniform bool rock = false;
uniform bool masonry = false;
varying vec3 world;
varying vec3 plane_normal;
varying vec3 paint;

void vertex() {
	if (rock) {
		float ridge = sin(VERTEX.y*11.0 + VERTEX.x*5.1 + VERTEX.z*6.1);
		VERTEX.xz *= 1.0 + ridge*.095 + sin(VERTEX.z*12.0 - VERTEX.x*8.0)*.065;
	}
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	plane_normal = normalize(MODEL_NORMAL_MATRIX*NORMAL);
	paint = COLOR.rgb;
}

void fragment() {
	vec3 n = normalize(plane_normal);
	vec3 a = abs(n);
	vec3 u = a.y > max(a.x,a.z) ? vec3(1.,0.,0.) : (a.x > a.z ? vec3(0.,0.,-1.) : vec3(1.,0.,0.));
	vec3 v = normalize(cross(n,u));
	u = cross(v,n);
	vec2 uv = a.y > max(a.x,a.z) ? world.xz : (a.x > a.z ? vec2(-world.z,world.y) : world.xy);
	vec4 grain = texture(surface_map,uv*frequency);
	vec4 patina = texture(surface_map,uv*frequency*.159 + vec2(.29,.47));
	float shade = mix(.75,1.2,smoothstep(-.24,.93,n.y));
	float damp = (1.-smoothstep(.0,1.05,world.y))*smoothstep(.22,.78,patina.b);
	float edge = 1.-max(a.x,max(a.y,a.z));
	vec3 base = paint * (.49 + .71*grain.b + .25*patina.b) * shade;
	base *= 1.-damp*.34;
	if (masonry && a.y < .2) {
		vec2 courses = uv * vec2(.61,1.54);
		courses.x += .5*mod(floor(courses.y),2.);
		vec2 d = min(fract(courses),1.-fract(courses)) * vec2(1.64,.65);
		float seam = min(d.x,d.y)+.046*(grain.b-.52);
		float fade = 1.-smoothstep(.025,.16,length(fwidth(courses)));
		float grout = (1.-smoothstep(.002,.026,seam))*fade;
		base *= 1.-.38*grout;
		grain.a += .12*grout;
		grain.rg += .28*sign(fract(courses)-.5)*(1.-smoothstep(vec2(.005),vec2(.033),d))*fade;
	}
	base += vec3(.18,.16,.13)*smoothstep(.04,.26,edge)*smoothstep(.29,.62,grain.b)*metal;
	ALBEDO = max(base,vec3(.013));
	vec2 slope = (grain.rg*2.-1.)*relief;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX*vec4(u*slope.x+v*slope.y,0.)).xyz);
	METALLIC = metal*(.7+.3*grain.b);
	ROUGHNESS = clamp(grain.a+.09-damp*.29,.25,.97);
	SPECULAR = .37;
}
