extends "res://craft.gd"

func river(z: float) -> float:
	return 12.25 + 1.65*sin(z*.23+.2) + .58*sin(z*.49)

func level(x: float,z: float) -> float:
	var mound := .55*exp(-.095*((x+3.2)*(x+3.2)+(z+5)*(z+5)))
	var rim := smoothstep(10,21,maxf(absf(x),absf(z)))
	return lerpf(-.075+mound+rim*(.7+1.3*sin(x*.16)*cos(z*.2)),0,smoothstep(14,17,x))

func grass(x: float,z: float) -> Vector3:
	return Vector3(x,level(x,z),z)

func lane(points: Array, widths: Array) -> void:
	for i in range(points.size()-1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i+1]
		var n := (b-a).normalized().orthogonal()
		var start_normal := n
		var end_normal := n
		if i>0: start_normal = (n+(a-Vector2(points[i-1])).normalized().orthogonal()).normalized()
		if i+2<points.size(): end_normal = (n+(Vector2(points[i+2])-b).normalized().orthogonal()).normalized()
		var p := a+start_normal*float(widths[i])
		var q := a-start_normal*float(widths[i])
		var r := b-end_normal*float(widths[i+1])
		var s := b+end_normal*float(widths[i+1])
		tint("#c2a780",.035)
		quad(grass(p.x,p.y)+Vector3.UP*.105,grass(q.x,q.y)+Vector3.UP*.105,grass(r.x,r.y)+Vector3.UP*.105,grass(s.x,s.y)+Vector3.UP*.105)
		for j in 18:
			var u := rng.randf()
			var spot := a.lerp(b,u)+n*rng.randf_range(-1,1)*lerpf(widths[i],widths[i+1],u)
			var pos := grass(spot.x,spot.y)+Vector3.UP*.118
			tint("#ac9577",.06)
			tri(pos,pos+Vector3(.09,.006,.02),pos+Vector3(.03,0,.048))

func tree(x: float,z: float,h: float, tone: String) -> void:
	if x>16 and x<47 and z>-35 and z<39: return
	var p := grass(x,z)
	var tilt := rng.randf_range(-.25,.25)
	beam(p,p+Vector3(tilt,h*.74,0),h*.09,h*.09,"#715747")
	for i in 5:
		var theta := TAU*i/5+.32
		var spread := h*.24 if i<4 else .06
		var canopy := p+Vector3(cos(theta)*spread,h*(.58 if i<4 else .81),sin(theta)*spread)
		beam(p+Vector3(tilt*.6,h*.39,0),canopy,h*.05,h*.05,"#72563e")
		var w := h*rng.randf_range(.27,.34)
		# Branching sprays leave gaps for the sky, with warm leaf tips over shade.
		for twig in 11:
			var dir := Vector3(rng.randf_range(-1,1),rng.randf_range(-.55,1),rng.randf_range(-1,1)).normalized()
			var end := canopy+dir*w
			beam(canopy,end,w*.076,w*.064,"#806748")
			for bunch in 11:
				var center := canopy.lerp(end,rng.randf_range(.43,1.24))+Vector3(rng.randf_range(-.35,.35),rng.randf_range(-.24,.34),rng.randf_range(-.35,.35))*w
				for leaf in 3:
					var v := Vector3(rng.randf_range(-.33,.33),rng.randf_range(-.11,.22),rng.randf_range(-.33,.33))*w
					var span := Vector3(v.z,.035,-v.x)*.59
					v *= .82
					var tip := center+v
					tint(tone,.19)
					tri(center,center+v*.45+span,tip)
					tri(center,tip,center+v*.45-span)

func section(z: float) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var center := river(z)
	var edge := center-1.6
	for j in 28:
		var x := lerpf(-47,edge-.38,j/27.0)
		pts.append(grass(x,z))
	pts.append(Vector3(edge-.05,-.21,z))
	pts.append(Vector3(edge+.39,-.40,z))
	pts.append(Vector3(center+1.31,-.40,z))
	pts.append(Vector3(center+1.71,-.19,z))
	for j in 16:
		var x := lerpf(center+1.96,50,j/15.0)
		pts.append(grass(x,z))
	pts.append(grass(185,z))
	return pts

func fence(a: Vector3,b: Vector3,count: int) -> void:
	for i in range(count+1):
		var pos := a.lerp(b,float(i)/count)
		pos.y = level(pos.x,pos.z)
		beam(pos,pos+Vector3(.028,.62+.07*sin(i),0),.09,.105,"#927759")
		if i==count: break
		var next := a.lerp(b,float(i+1)/count)
		next.y = level(next.x,next.z)
		for height in [.22,.49]:
			beam(pos+Vector3.UP*height,next+Vector3.UP*(height-.025),.067,.064,"#a18961")

func garden(x: float,z: float) -> void:
	for row in 3:
		block(x+row*.43,-.015,z,.38,.09,1.46,"#826c4d")
		for i in 7:
			var p := Vector3(x+row*.43,.02,z-.60+i*.20)
			for leaf in 4:
				var ang := TAU*leaf/4
				var offset := Vector3(cos(ang)*.065,0,sin(ang)*.065)
				turned(p+offset,[Vector2(.058,0),Vector2(.084,.065),Vector2(.02,.15)],5,["#899661","#96a16b","#6f855d"][row],.85)

func wheel(at: Vector3) -> void:
	for i in 12:
		var theta := TAU*i/12
		var next := theta+TAU/12
		var a := at+Vector3(0,cos(theta),sin(theta))*.39
		var b := at+Vector3(0,cos(next),sin(next))*.39
		beam(a,b,.075,.075,"#735a40")
		if i%2==0: beam(at,a,.048,.045,"#9f8054")

func village_details() -> void:
	garden(-8.39,1.8)
	fence(Vector3(-9.0,0,.7),Vector3(-9.0,0,3.0),4)
	fence(Vector3(-9.0,0,3.0),Vector3(-7.45,0,3.0),3)
	fence(Vector3(4.85,0,-5.3),Vector3(6.7,0,-5.3),3)
	fence(Vector3(-4.8,0,-6.8),Vector3(-1.1,0,-6.8),5)
	# A barrow outside the market with visible spokes, shafts and produce.
	var cart := Vector3(.54,.42,1.72)
	wheel(cart+Vector3(-.44,0,0))
	wheel(cart+Vector3(.44,0,0))
	block(cart.x,.59,cart.z,.79,.11,1.28,"#98734d")
	for side in [-1,1]:
		block(cart.x+side*.4,.79,cart.z,.06,.36,1.3,"#a68157")
		beam(cart+Vector3(side*.31,0,.47),cart+Vector3(side*.31,-.23,1.26),.072,.072,"#876c4d")
	for i in 6:
		turned(cart+Vector3(-.22+i%2*.36,.21,-.37+floori(i/2.0)*.35),[Vector2(.08,0),Vector2(.17,.13),Vector2(.105,.26)],8,"#ba8854")
	for i in 100:
		var angle := rng.randf()*TAU
		var r := sqrt(rng.randf())
		var x := 3.08+cos(angle)*r*1.83
		var z := 3.14+sin(angle)*r*.9
		turned(grass(x,z)+Vector3.UP*.105,[Vector2(.08,0),Vector2(.115,.023),Vector2(.09,.04)],6,"#b6a58c",.69,.13)
	for band in [Vector3(-10.2,0,4.6),Vector3(5.2,0,-5),Vector3(-4.4,0,-2.3),Vector3(5.85,0,.8)]:
		for i in 23:
			var p := grass(band.x+rng.randf_range(-.72,.72),band.z+rng.randf_range(-.33,.33))
			var h := rng.randf_range(.15,.32)
			tint("#74875b")
			tri(p,p+Vector3(.04,h,0),p+Vector3(.06,0,.03))
			turned(p+Vector3(.04,h,0),[Vector2(.023,0),Vector2(.07,.025),Vector2(.03,.05)],5,["#d7c88c","#b88276","#c8bb96"][i%3])
func create() -> ArrayMesh:
	var prev := section(-150)
	for i in range(1,301):
		var z := -150.0+i
		var next := section(z)
		tint("#96a475",.02)
		quad(grass(-180,z-1),grass(-180,z),next[0],prev[0])
		for j in range(prev.size()-1):
			var col := "#96a475"
			if j in [27,31]: col = "#b4ac85"
			elif j in [28,30]: col = "#71aba0"
			elif j==29: col = "#57999b"
			tint(col,.026)
			quad(prev[j],next[j],next[j+1],prev[j+1])
		prev = next
		for j in 4:
			var x := river(z)+rng.randf_range(-1.22,1.15)
			var p := Vector3(x,-.384,z+rng.randf_range(-.3,.3))
			tint("#a4c7b5",.08)
			tri(p,p+Vector3(.055,0,.38),p+Vector3(.085,0,.12))
	lane([Vector2(-10,4.7),Vector2(-6,4),Vector2(-2,3.8),Vector2(.7,3.5),Vector2(3.1,3.4),Vector2(6.6,3.65),Vector2(10.2,.25)],[.39,.55,.57,.76,1.18,.55,.43])
	lane([Vector2(2.7,3.2),Vector2(1.7,.3),Vector2(1.7,-2.5),Vector2(3,-2.75)],[.82,.54,.48,.44])
	lane([Vector2(-4.9,3.9),Vector2(-5.3,2.1),Vector2(-6.5,2.1)],[.45,.42,.4])
	lane([Vector2(1.6,-1.7),Vector2(-.8,-2.55),Vector2(-3.2,-3.35)],[.49,.44,.55])
	# Stone abutments and a bowed timber footbridge over the narrow crossing.
	var cx := river(0)
	for i in 22:
		var x := cx-2.85+i*.27
		var y := .15+.41*sin(PI*i/21)
		block(x,y,0,.25,.16,1.12,"#947658")
		if i%4==0:
			for side in [-1,1]:
				block(x,y+.34,side*.56,.09,.75,.09,"#816548")
		if i<21:
			for side in [-1,1]:
				beam(Vector3(x,y+.64,side*.56),Vector3(x+.27,.79+.41*sin(PI*(i+1)/21),side*.56),.065,.07,"#92785a")
	for i in 32:
		var x := rng.randf_range(-16,20)
		var z := rng.randf_range(-18,-10)
		if absf(x-river(z))>2.6: tree(x,z,rng.randf_range(2.5,5.6),["#77895a","#91a061","#617e60","#9f9e63"][i%4])
	for pos in [Vector2(-11,1),Vector2(-12,6),Vector2(-10,-5),Vector2(8.7,-7),Vector2(6.5,-7.7),Vector2(15,4),Vector2(18,9)]:
		tree(pos.x,pos.y,rng.randf_range(2.9,4.2),"#829260")
	for i in 1500:
		var x := rng.randf_range(-19,23)
		var z := rng.randf_range(-18,17)
		if absf(x-river(z))<2.1 or (x>-10 and x<9 and z>-8 and z<8): continue
		var p := grass(x,z)
		tint(["#8b9b66","#abb16b","#89996d"][i%3],.1)
		for j in 3:
			var dx := .04*j
			tri(p+Vector3(dx,0,0),p+Vector3(dx+.046,.08+.018*j,.023),p+Vector3(dx+.054,0,0))
	# Orchard and distant coppices frame the footpaths from standing height.
	tree(16.8,1.9,4.7,"#969559")
	tree(10.3,-2.35,4.0,"#84935f")
	tree(-12.2,3.2,4.9,"#96995c")
	for i in 45:
		var az := TAU*i/45
		var distance := rng.randf_range(24,33)
		var xx := cos(az)*distance
		var zz := sin(az)*distance
		if absf(xx-river(zz))>2.9: tree(xx,zz,rng.randf_range(2.9,6.6),"#798968")
	for i in 35:
		var z:=rng.randf_range(-50,49)
		var x:=rng.randf_range(48,63)
		tree(x,z,rng.randf_range(3.0,6.0),["#7b895b","#859761","#647d5c"][i%3])
	for i in 2100:
		var x := rng.randf_range(-14,17)
		var z := rng.randf_range(-9,11)
		if absf(x-river(z))<2.1 or (absf(z-3.65)<.9 and x>-9 and x<9) or (x>1.1 and x<2.45 and z>-2.8 and z<4): continue
		var base := grass(x,z)
		var height := rng.randf_range(.045,.15)
		for j in 4:
			var direction := Vector3(rng.randf_range(-.12,.12),height,rng.randf_range(-.12,.12))
			var width := Vector3(.016,0,.009)
			tint(["#83935f","#a7a670","#969d66"][i%3],.1)
			tri(base-width,base+direction,base+width)
	# Low drystone garden wall. Each course has a broken, moss-flecked crest.
	for i in 16:
		var x := -9.27+i*.32
		for row in 2:
			var p := grass(x+row*.12,.02)+Vector3.UP*(.10+row*.19)
			turned(p,[Vector2(.16,-.09),Vector2(.22,-.03),Vector2(.19,.09),Vector2(.13,.13)],7,["#988d75","#888875","#93937a"][i%3],.79,.16)
		if i%4==0:
			turned(grass(x,.02)+Vector3.UP*.43,[Vector2(.07,0),Vector2(.12,.03),Vector2(.05,.06)],6,"#81875a")
	# A tilled plot with individual bent stalks and golden ears.
	block(-7.8,-.012,5.72,3.45,.10,2.44,"#957646")
	for i in 16:
		for j in 15:
			var x := -9.36+i*.207+rng.randf_range(-.045,.045)
			var z := 4.65+j*.15+rng.randf_range(-.04,.04)
			var h := rng.randf_range(.29,.50)
			var base := Vector3(x,.025,z)
			tint("#b89b50",.13)
			tri(base,base+Vector3(.035,h,.02),base+Vector3(.024,0,0))
			var ear := base+Vector3(.034,h,.02)
			for k in 5:
				var p := ear+Vector3(k*.008,k*.023,0)
				var dx := .023 if k%2 else -.023
				tint("#cab166",.12)
				quad(p-Vector3(.007,.03,0),p+Vector3(dx,.003,.008),p+Vector3(dx*1.3,.048,0),p+Vector3(.007,.005,-.007))
				tri(p+Vector3(dx,.024,0),p+Vector3(dx*2.15,.095,.01),p+Vector3(dx+.005,.022,-.005))
	for i in 8:
		var x := -9.65+i*.57
		block(x,.23,7.08,.085,.58,.095,"#8a6e4b")
		if i<7: beam(Vector3(x,.36,7.08),Vector3(x+.57,.33,7.08),.09,.075,"#987e56")
	for i in 140:
		var z := rng.randf_range(-16,16)
		var x := river(z)-rng.randf_range(1.55,2.02)
		if absf(z)<1: continue
		var p := Vector3(x,-.16,z)
		if i%4==0: turned(p,[Vector2(.14,0),Vector2(.21,.08),Vector2(.08,.17)],6,"#a8a18e",1.3,.18)
		else:
			tint("#8e9763")
			tri(p,p+Vector3(.07,.49,.05),p+Vector3(.065,0,.01))
	village_details()
	return mesh()
