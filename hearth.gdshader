shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=UV*2.0-1.0;
	float softness=1.-smoothstep(.06,1.,dot(p,p));
	ALBEDO=vec3(.69,.66,.63);
	ALPHA=.28*softness*softness*COLOR.a;
}
