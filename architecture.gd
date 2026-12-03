extends "res://craft.gd"

const OAK := "#59402e"
const WOOD := "#916c47"
const STONE := "#978671"
const GLASS := "#eac47f"

# The ridge dips midway along its length. Both roof pitches flare at the eaves.
func roof_point(x: float, t: float, side: float, w: float, d: float, eave: float, rise: float) -> Vector3:
	var sag := .11*(1-pow(absf(x/w),2))
	return Vector3(x,eave+rise*(1-t)-sag-.14*sin(t*PI),side*d*t)

func roof(cx: float,cz: float,w: float,d: float,h: float,rise: float,hex: String,straw := false) -> void:
	var base := Vector3(cx,0,cz)
	var count := maxi(10,ceili(2*w/.19)) if straw else maxi(6,ceili(2*w/.28))
	var rows := 3 if straw else 5
	for side in [-1,1]:
		for row in range(rows-1,-1,-1):
			var t0 := float(row)/rows
			var t1 := float(row+1)/rows
			for i in count:
				var x0 := lerpf(-w,w,float(i)/count)
				var x1 := lerpf(-w,w,float(i+1)/count)
				var fringe := rng.randf_range(.005,.047) if straw else rng.randf_range(.006,.026)
				var end := t1+fringe
				var a := base+roof_point(x0,t0,side,w,d,h,rise)
				var b := base+roof_point(x1,t0,side,w,d,h,rise)
				var c := base+roof_point(x1,end,side,w,d,h,rise)+Vector3.UP*.045
				var e := base+roof_point(x0,end,side,w,d,h,rise)+Vector3.UP*.045
				tint(hex,.045 if straw else .10)
				if side>0: quad(a,e,c,b)
				else: quad(a,b,c,e)
				tint(hex,.18)
				quad(c,e,e-Vector3.UP*.075,c-Vector3.UP*.075)
				if straw:
					for k in 4:
						var u := (k+.25)/4.0
						var root := a.lerp(b,u)+Vector3.UP*.02
						var tip := e.lerp(c,u)+Vector3.UP*.029
						tip.z += side*rng.randf_range(.02,.07)
						tint("#bd9b5b" if k%2 else "#a6834d",.09)
						tri(root,tip,tip+Vector3(.022,0,0))
	for i in 8:
		var x := lerpf(-w,w,i/8.0)
		var xx := lerpf(-w,w,(i+1)/8.0)
		beam(base+roof_point(x,0,1,w,d,h,rise),base+roof_point(xx,0,1,w,d,h,rise),.15,.18,hex)

static var patina: ShaderMaterial

func mesh() -> ArrayMesh:
	var result:=super.mesh()
	if not patina:
		patina=ShaderMaterial.new()
		patina.shader=preload("res://patina.gdshader")
	result.surface_set_material(0,patina)
	return result

func flowers(x: float,y: float,z: float,seed_index: int) -> void:
	block(x,y,z,.63,.12,.15,WOOD)
	block(x,y+.036,z+.081,.65,.026,.015,OAK)
	for i in 8:
		var at:=Vector3(x-.26+i*.075,y+.06,z)
		turned(at,[Vector2(.045,0),Vector2(.085,.048),Vector2(.03,.14)],5,"#526e45")
		var petal:String=["#e9bd71","#bd5260","#a184ad","#f2deac"][(seed_index+i%2)%4]
		turned(at+Vector3(0,.103+.03*sin(i),.04),[Vector2(.04,0),Vector2(.056,.038),Vector2(.018,.065)],5,petal)

func lantern(x: float,y: float,z: float) -> void:
	block(x,y+.19,z-.11,.044,.044,.30,OAK)
	block(x,y+.12,z,.025,.13,.025,OAK)
	block(x,y,z,.105,.14,.105,GLASS)
	for i in [-1,1]:block(x,y+.081*i,z,.14,.035,.14,"#513f34")
	for side in [-1,1]:block(x+.054*side,y,z+.05,.014,.14,.014,OAK)

func window(x: float,y: float,z: float,w: float,h: float) -> void:
	block(x,y,z,w+.14,h+.14,.12,OAK)
	block(x,y,z+.065,w,h,.03,GLASS)
	block(x,y,z+.09,.045,h,.04,OAK)
	block(x,y,z+.09,w,.045,.04,OAK)
	block(x,y-h*.5-.07,z+.08,w+.24,.09,.26,WOOD)
	for side in [-1,1]:
		block(x+side*(w*.64+.07),y,z+.015,w*.26,h,.06,"#657a68")

		for bar in [-1,1]:
			block(x+side*(w*.64+.07),y+bar*h*.32,z+.049,w*.24,.024,.024,WOOD)

func doorway(x: float,z: float,w: float,h: float) -> void:
	block(x,h*.5,z,w+.18,h+.12,.14,OAK)
	for i in 5:
		block(x-w*.5+(i+.5)*w/5,h*.49,z+.073,w/5-.012,h*.98,.045,WOOD)
	for y in [.2,.78]: block(x,h*y,z+.12,w*.94,.065,.045,OAK)
	block(x+w*.32,h*.47,z+.128,.057,.069,.033,"#ceb26c")
	block(x,.06,z+.2,w+.28,.12,.43,STONE)

func shell(w: float,d: float,h: float,rise: float,plaster: String) -> void:
	block(0,h*.5,0,w,h,d,plaster)
	for side in [-1,1]:
		var x: float = side*w*.5
		tint(plaster)
		tri(Vector3(x,h,-d*.5),Vector3(x,h,d*.5),Vector3(x,h+rise,0))
		for z in [-d*.47,0,d*.47]:
			block(x,h*.5,z,.12,h,.12,OAK)
	for z in [-d*.5,d*.5]:
		for x in [-w*.47,0,w*.47]:
			block(x,h*.5,z,.12,h,.13,OAK)
		block(0,h-.08,z,w,.16,.15,OAK)
		block(0,.27,z,w,.14,.15,OAK)
	var stones:=ceili(w/.38)
	for i in stones:
		block(-w*.5+(i+.5)*w/stones,.095,d*.5,w/stones-.012,.29,.22,STONE)

	# Side and rear elevations face neighbouring lanes.
	for side in [-1,1]:
		var x:float=side*w*.50
		for sign_ in [-1,1]:
			beam(Vector3(x,h-.08,0),Vector3(x,h-.56,sign_*d*.44),.068,.07,WOOD)
		var center:=Vector3(side*w*.24,h*.61,-d*.5)
		block(center.x,center.y,center.z,.53,.58,.11,OAK)
		block(center.x,center.y,center.z-.06,.42,.47,.03,GLASS)
		block(center.x,center.y,center.z-.084,.037,.48,.031,OAK)
		block(center.x,center.y,center.z-.085,.43,.034,.032,OAK)
		block(center.x,center.y-.3,center.z-.07,.6,.068,.18,WOOD)
		for j in 5:
			block(x,.12,(j-2)*d*.2,.15,.20,d*.185,STONE)

func chimney(x: float,z: float,h: float) -> void:
	block(x,h*.5,z,.43,h,.46,"#9e7f64")
	for i in 5:
		block(x+(-.08 if i%2 else .08),h-.23-i*.18,z+.23,.22,.115,.045,"#b49779")
	block(x,h+.04,z,.53,.15,.56,"#705b4d")
	block(x,h+.12,z,.31,.025,.32,"#403b37")

func create(kind: String) -> ArrayMesh:
	match kind:
		"farm_trim":
			for side in [-1,1]:
				flowers(side*1.12,.22,1.05,2)
				block(side*1.12,.1,1.05,.62,.2,.22,WOOD)
		"merchant":
			shell(2.15,1.8,1.9,.95,"#e4c9a6")
			roof(0,0,1.32,1.14,1.91,1.04,"#995f4e")
			doorway(-.53,.92,.57,1.26)
			window(.44,1.12,.92,.63,.77)
			chimney(.64,-.22,2.88)
			beam(Vector3(-.97,1.38,.95),Vector3(-.1,1.79,.95),.11,.1,OAK)
			block(.49,.59,1.05,.86,.18,.27,WOOD)
			flowers(.46,.68,1.08,1)
			lantern(-.10,1.17,1.18)
		"forester":
			shell(2.25,1.62,1.18,.88,"#a08563")
			for i in 7: block(0,.13+i*.15,.83,2.19,.115,.09,"#846544")
			roof(0,0,1.37,1.05,1.22,1.0,"#727b65")
			doorway(.51,.91,.58,1.10)
			window(-.54,.8,.90,.48,.43)
			flowers(-.54,.48,1.08,0)
			# The river-facing gable is the first house seen from the bridge.
			block(1.14,.84,0,.085,.59,.65,OAK)
			block(1.19,.84,0,.035,.47,.54,GLASS)
			block(1.22,.84,0,.045,.49,.044,OAK)
			block(1.22,.83,0,.046,.044,.55,OAK)
			beam(Vector3(1.14,1.21,-.68),Vector3(1.14,1.94,0),.09,.085,OAK)
			beam(Vector3(1.14,1.21,.68),Vector3(1.14,1.94,0),.09,.085,OAK)
			for i in 4: block(1.38,.13+i*.17,.03,.45,.17,.94,WOOD)
		"manor":
			shell(3.25,2.45,2.23,1.32,"#ddd0ae")
			roof(0,0,1.88,1.47,2.28,1.43,"#647079")
			doorway(0,1.25,.78,1.53)
			# Covered entry and a steep projecting dormer over the great hall.
			for x in [-.63,.63]: block(x,.82,1.90,.12,1.65,.12,OAK)
			roof(0,1.60,.79,.53,1.74,.44,"#79786d")
			block(.4,2.7,.98,.86,.85,.85,"#dabd94")
			window(.4,2.79,1.415,.42,.40)
			roof(.4,1.02,.57,.62,3.10,.47,"#596775")
			for x in [-1.03,1.03]:
				window(x,1.23,1.25,.64,.76)
				flowers(x,.74,1.42,2)
				lantern(signf(x)*.63,1.30,2.03)
				beam(Vector3(x-.38,1.76,1.26),Vector3(x+.38,2.1,1.26),.11,.1,OAK)
			turned(Vector3(-1.41,0,-.7),[Vector2(.62,0),Vector2(.53,2.7),Vector2(.62,2.87)],9,"#a89b83")
			turned(Vector3(-1.41,2.87,-.7),[Vector2(.81,0),Vector2(.34,.81),Vector2(.03,1.42)],9,"#59676e")
			chimney(1.0,-.29,3.54)
		"barn":
			shell(3.05,2.02,1.65,1.13,"#965f45")
			for i in 15: block(-1.43+i*.205,.85,1.03,.18,1.53,.085,"#946148")
			roof(0,0,1.76,1.24,1.69,1.22,"#836a4d",true)
			doorway(0,1.10,1.52,1.43)
			lantern(.99,1.14,1.26)
			for side in [-1,1]: beam(Vector3(side*.7,.19,1.25),Vector3(0,1.24,1.25),.095,.06,OAK)
			block(1.55,1.85,0,.08,.53,.64,OAK)
			roof(-1.66,0,.46,.91,.89,.32,"#8d7256")
		"granary":
			for x in [-.88,.88]:
				for z in [-.59,.59]:
					turned(Vector3(x,0,z),[Vector2(.27,0),Vector2(.15,.43),Vector2(.34,.51)],7,STONE)
			block(0,1.13,0,2.33,1.22,1.62,WOOD)
			for i in 12: block(-1.08+i*.195,1.12,.82,.16,1.16,.06,"#b89964")
			roof(0,0,1.43,1.04,1.78,.85,"#a16846")
			window(.38,1.31,.86,.52,.33)
			lantern(-.14,1.33,1.08)
			for x in [-.85,-.45]: beam(Vector3(x,0,1.32),Vector3(x,1,.86),.07,.08,OAK)
			for i in 5: block(-.65,.12+i*.17,1.27-i*.075,.47,.055,.08,WOOD)
		"yard":
			lantern(1,1.21,.84)
			for x in [-1,1]:
				for z in [-.68,.64]: block(x,.81,z,.15,1.62,.15,OAK)
			roof(0,0,1.4,.95,1.69,.45,"#737d6c")
			for i in 7:
				var p := Vector3(-.65+(i%4)*.3,.16+floori(i/4.0)*.26,.12)
				beam(p-Vector3.BACK*.74,p+Vector3.BACK*.74,.27,.25,WOOD)
				block(p.x,p.y,.88,.17,.15,.018,"#c69c61")
			beam(Vector3(-1,.8,.65),Vector3(-.38,1.55,.65),.11,.10,OAK)
		"mill":
			turned(Vector3.ZERO,[Vector2(1.16,0),Vector2(1.10,.36),Vector2(.85,1.62),Vector2(.69,2.56)],10,"#d4c3a0",.9)
			turned(Vector3(0,2.5,0),[Vector2(.91,0),Vector2(.68,.4),Vector2(.11,.88)],10,"#677372",.94)
			doorway(0,.98,.58,1.13)
			lantern(-.47,.92,.97)
			window(.18,1.68,.74,.3,.34)
		"awning":
			for i in 9:
				var x := -1.42+i*.315
				var cloth := "#b66554" if i%2==0 else "#ecd7a8"
				for j in 8:
					var z := -1+j*.25
					var a := 2.24-.24*z-.18*(1-z*z)
					var zz := z+.25
					var b := 2.24-.24*zz-.18*(1-zz*zz)
					tint(cloth)
					quad(Vector3(x,a,z),Vector3(x,b,zz),Vector3(x+.315,b,zz),Vector3(x+.315,a,z))
				tint(cloth)
				tri(Vector3(x,2,1),Vector3(x+.16,1.78,1.03),Vector3(x+.315,2,1))
		"market":
			lantern(1.24,1.55,1.04)
			beam(Vector3(-1.24,1.91,.54),Vector3(-1.86,1.91,.54),.075,.075,OAK)
			block(-1.68,1.55,.54,.37,.45,.08,"#7f6343")
			block(-1.68,1.55,.595,.17,.24,.02,"#d4b77a")
			for i in 24:
				turned(Vector3(-1.11+(i%8)*.29,.74,-.31+floori(i/8.0)*.27),[Vector2(.08,0),Vector2(.145,.09),Vector2(.065,.19)],7,["#bd7648","#a0a15b","#d5a951"][i%3])
	return mesh()
