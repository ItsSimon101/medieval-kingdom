shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){ p = VERTEX; }

float grain(vec3 cell){
	vec3 h = fract(floor(cell) * vec3(.1031,.1030,.0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.x+h.y)*h.z)-.5;
}

void fragment(){
	vec3 col=COLOR.rgb;
	vec3 paint=OUTPUT_IS_SRGB ? col : pow(col,vec3(1.0/2.2));
	float glass=1.0-smoothstep(.035,.07,distance(paint,vec3(.918,.769,.498)));
	float fade=1.0-smoothstep(.014,.060,length(fwidth(p)));
	float speckle=.09*grain(p*72.0)+.037*grain(p*18.0);
	float damp=.83+.17*smoothstep(.05,.50,p.y);
	ALBEDO=col*(1.0+fade*speckle)*damp;
	ROUGHNESS=.88;
	EMISSION=vec3(.42,.20,.049)*glass;
}
