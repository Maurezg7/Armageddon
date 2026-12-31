shader_type spatial;
uniform vec4 base_color : source_color = vec4(0.12,0.09,0.08,1);
uniform vec4 inlay_color : source_color = vec4(0.55,0.35,0.12,1);
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
	vec2 p=world_pos.xz/3.2;
	p.x+=0.5*mod(floor(p.y),2.0);
	vec2 f=fract(p); vec2 d=min(f,1.0-f);
	float seam=1.0-smoothstep(0.015,0.038,min(d.x,d.y));
	float tile=hash(floor(p));
	float grain=hash(floor(world_pos.xz*12.0));
	float ring=1.0-smoothstep(0.035,0.12,abs(length(world_pos.xz)-12.0));
	float ring2=1.0-smoothstep(0.035,0.09,abs(length(world_pos.xz)-12.7));
	vec3 stone=base_color.rgb*(0.73+tile*0.35+grain*0.075);
	ALBEDO=mix(mix(stone,base_color.rgb*0.36,seam),inlay_color.rgb,max(ring,ring2)*0.57);
	ROUGHNESS=0.86;
}
