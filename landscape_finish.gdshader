shader_type spatial;
render_mode cull_disabled;
uniform int season = 0;
varying vec3 place;
float grain(vec2 p) { return fract(sin(dot(p,vec2(65.17,183.71)))*4375.257); }
float noise2(vec2 p){
	vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(grain(i),grain(i+vec2(1,0)),f.x),mix(grain(i+vec2(0,1)),grain(i+vec2(1)),f.x),f.y);
}
void vertex(){ place=VERTEX; }
void fragment(){
	vec2 uv=place.xz;
	float fleck=noise2(uv*16.)*.14+noise2(uv*6.)*.23+noise2(uv*1.35)*.38+noise2(uv*.34)*.25;
	vec3 tint=mix(vec3(.81,.85,.77),vec3(1.13,1.08,.97),smoothstep(.21,.76,fleck));
	vec3 base=COLOR.rgb;
	float vegetation=smoothstep(.02,.12,base.g-base.b)*smoothstep(-.075,.035,base.g-base.r);
	if(season==1){base=mix(base,base*vec3(1.23,.90,.70),vegetation*.85);}
	if(season==2){base=mix(base,vec3(.76,.80,.77),vegetation*(.39+.32*fleck));}
	if(season==3){base=mix(base,base*vec3(.93,1.09,.92),vegetation);}
	ALBEDO=base*tint;
	ROUGHNESS=.96;
}
