shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 world;
uniform float dusk=0.6;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p=world.xz;
	float ripple=sin(p.y*8.0+sin(p.x*3.0)+TIME*1.6)*.5+sin(p.y*18.0-p.x*3.4+TIME*2.7)*.29+sin(p.x*11.+p.y*23.-TIME*1.2)*.21;
	float grazing=1.0-abs(normalize(CAMERA_POSITION_WORLD-world).y);
	vec3 color=mix(vec3(.18,.37,.36),mix(vec3(.49,.61,.60),vec3(.65,.56,.52),dusk),pow(grazing,2.4));
	float bend=12.25+1.65*sin(p.y*.23+.2)+.58*sin(p.y*.49);
	float edge=smoothstep(.65,1.63,abs(p.x-bend));
	color=mix(color,vec3(.35,.39,.29),edge*.5);
	float shine=pow(max(dot(normalize(CAMERA_POSITION_WORLD-world),normalize(vec3(.88,.16,.46))),0.),4.);
	color+=smoothstep(.38,.93,ripple)*(.035+shine*.62)*vec3(1.,.79,.49);
	ALBEDO=color;
}
