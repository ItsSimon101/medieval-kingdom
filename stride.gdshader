shader_type spatial;
render_mode cull_disabled;

mat2 turn(float angle){
	return mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
}

void vertex(){
	// UV tags identify rigid pieces. Instance data carries a distance-based
	// gait cycle, blend, personal idle clock and whether the right hand is full.
	float phase=INSTANCE_CUSTOM.x;
	float walk=INSTANCE_CUSTOM.y;
	float clock=INSTANCE_CUSTOM.z*6.283185;
	float side=UV.y;
	int piece=int(UV.x+.5);
	float cycle=fract(phase+(side<0.0 ? .5 : .0));
	float wave=sin(6.283185*phase);
	float bounce=mix(.028,-.014*cos(12.56637*phase),walk);
	float sway=.023*wave*walk+.011*sin(clock)*(1.0-walk);
	if(piece>=3){
		// One planted foot travels backwards at the root's walking speed.
		// The other folds at the knee and swings past with toe clearance.
		float swing=max(0.0,2.0*cycle-1.0);
		float lift=sin(3.141593*swing);
		float stride=cycle<.5 ? .205-.82*cycle : -.205+.41*smoothstep(0.0,1.0,swing);
		vec2 ankle=vec2(.074+.092*lift*walk,stride*walk);
		vec2 hip=vec2(.481+bounce,0.0);
		vec2 delta=ankle-hip;
		float bend=sqrt(max(.0001,.220*.220-dot(delta,delta)*.25));
		vec2 knee=(hip+ankle)*.5+normalize(vec2(delta.y,-delta.x))*bend;
		vec2 joint=ankle;
		float origin=.074;
		float angle=-.28*lift*cos(3.141593*swing)*walk;
		if(piece!=5){
			vec2 bone=piece==3 ? knee-hip : ankle-knee;
			joint=piece==3 ? hip : knee;
			origin=piece==3 ? .514 : .294;
			angle=atan(-bone.y,-bone.x);
		}
		mat2 rotation=turn(angle);
		VERTEX.yz=joint+rotation*(VERTEX.yz-vec2(origin,0.0));
		NORMAL.yz=rotation*NORMAL.yz;
		VERTEX.x+=sway*smoothstep(.09,.48,VERTEX.y);
	}else{
		float breath=.006*sin(clock*3.0);
		if(piece==1){
			float swing=cos(6.283185*cycle)*.51*walk;
			if(side>0.0 && INSTANCE_CUSTOM.w>.5){swing*=.08;}
			mat2 rot=turn(swing+.039*sin(clock*2.0+side));
			VERTEX.yz=vec2(.87,0.0)+rot*(VERTEX.yz-vec2(.87,0.0));
			NORMAL.yz=rot*NORMAL.yz;
		}
		float twist=.087*cos(phase*6.283185)*walk;
		if(piece==2){
			twist=.22*sin(clock)*(.95-.55*walk)+.07*sin(3.0*clock);
		}
		mat2 yaw=turn(twist);
		VERTEX.xz=yaw*VERTEX.xz;
		NORMAL.xz=yaw*NORMAL.xz;
		VERTEX.x+=sway;
		VERTEX.y+=bounce+breath;
		VERTEX.z+=.053*walk*max(VERTEX.y-.48,0.0);
	}
}

void fragment(){
	ALBEDO=COLOR.rgb;
	ROUGHNESS=.92;
}
