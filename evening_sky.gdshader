shader_type sky;

uniform float dusk : hint_range(0.0,1.0) = 0.6;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void sky() {
	vec3 d=EYEDIR;
	vec3 sun=normalize(vec3(-0.88,0.12,-0.46));
	float h=max(d.y,0.0);
	float west=pow(max(dot(d,sun),0.0),5.0);
	vec3 horizon=mix(vec3(.77,.74,.62),vec3(.99,.67,.40),dusk*west+.17);
	vec3 zenith=mix(vec3(.32,.54,.67),vec3(.21,.30,.48),dusk);
	horizon=mix(horizon,vec3(.86,.64,.59),dusk*(1.-west)*.72);
	vec3 c=mix(horizon,zenith,smoothstep(.0,.82,h));
	vec2 uv=d.xz/(h+.16);
	float cloud=noise2(uv*vec2(.73,1.6))*.48+noise2(uv*vec2(1.7,3.8))*.32+noise2(uv*5.8)*.20;
	c=mix(c,mix(vec3(.84,.80,.72),vec3(.93,.73,.60),west),smoothstep(.48,.73,cloud)*smoothstep(.0,.12,h)*.7);
	c+=vec3(.46,.29,.12)*pow(max(dot(d,sun),0.0),45.0);
	c=mix(c,vec3(1,.90,.65),smoothstep(.9994,.99977,dot(d,sun))*.90);
	float angle=atan(d.x,d.z);
	float ridge=.035+.018*sin(angle*7.0)+.013*sin(angle*14.0+1.3)+.008*sin(angle*31.0);
	float far_ridge=ridge+.032+.014*sin(angle*11.);
	c=mix(vec3(.60,.54,.56),c,smoothstep(far_ridge-.004,far_ridge+.003,d.y));
	c=mix(vec3(.46,.47,.49),c,smoothstep(ridge-.003,ridge+.002,d.y));
	COLOR=c;
}
