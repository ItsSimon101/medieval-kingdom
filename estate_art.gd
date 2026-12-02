extends "res://craft.gd"

func orchard() -> ArrayMesh:
	for side in [-1,1]:
		var trunk := Vector3(side*.85,0,side*.4)
		beam(trunk,trunk+Vector3(.06,1.35,0),.21,.2,"#80664d")
		for i in 6:
			var a := i*TAU/6
			var crown := trunk+Vector3(cos(a)*.48,1.46+.33*sin(i*1.6),sin(a)*.48)
			beam(trunk+Vector3.UP*.7,crown,.1,.1,"#80664d")
			turned(crown,[Vector2(.31,-.23),Vector2(.58,0),Vector2(.54,.23),Vector2(.22,.47)],9,"#79874d",.9,.12)
	for i in 2:
		var x := -.48+i*.8
		for j in 3: block(x,.12+j*.12,.97,.72,.10,.55,"#a27e56")
	return mesh()

func fruit() -> ArrayMesh:
	for side in [-1,1]:
		for i in 24:
			var a := TAU*i/24
			var p := Vector3(side*.85+.82*cos(a),1.32+.34*sin(i*1.94),side*.4+.8*sin(a))
			turned(p,[Vector2(.03,0),Vector2(.067,.045),Vector2(.06,.09),Vector2(.028,.115)],6,"#bb5a37")
	return mesh()

func apiary() -> ArrayMesh:
	for i in 4:
		var p := Vector3((i%2-.5)*.8,0,(floori(i/2.0)-.5)*.80)
		block(p.x,.17,p.z,.72,.3,.67,"#80664b")
		turned(p+Vector3.UP*.3,[Vector2(.34,0),Vector2(.35,.15),Vector2(.32,.43),Vector2(.23,.66),Vector2(.08,.75)],12,"#c49b58",.94)
		for j in 5:
			var radius := .35-.015*j
			turned(p+Vector3.UP*(.33+j*.10),[Vector2(radius,0),Vector2(radius+.008,.026)],12,"#9c793f",.94)
		block(p.x,.39,p.z+.325,.13,.075,.025,"#513e2c")
	return mesh()

func bunting() -> ArrayMesh:
	for x in [-1.6,1.6]: block(x,1.3,0,.08,2.6,.08,"#896e49")
	for i in 10:
		var x := -1.6+i*.32
		var y := 2.58-.31*sin(PI*i/10.0)
		var end := 2.58-.31*sin(PI*(i+1)/10.0)
		beam(Vector3(x,y,0),Vector3(x+.32,end,0),.022,.025,"#826c4d")
		tint(["#b66f52","#d3ae66","#79938a"][i%3])
		tri(Vector3(x+.03,y,0),Vector3(x+.17,y-.32,.045),Vector3(x+.29,end,0))
	return mesh()

func cider_press() -> ArrayMesh:
	for side in [-1,1]:
		block(side*.38,.61,0,.13,1.22,.14,"#7b573a")
	block(0,1.16,0,.91,.15,.19,"#805639")
	block(0,.27,0,.96,.16,.68,"#876444")
	turned(Vector3(0,.36,0),[Vector2(.31,0),Vector2(.32,.33)],12,"#aa8151")
	for y in [.42,.59]: turned(Vector3(0,y,0),[Vector2(.327,0),Vector2(.327,.03)],12,"#635341")
	block(0,.88,0,.085,.71,.085,"#634e3e")
	block(0,1.32,0,.62,.06,.085,"#9f805a")
	return mesh()

func winter_roof() -> ArrayMesh:
	for x in [-.98,.98]:
		for z in [-.86,.86]:
			var h: float = 1.65-z*.12
			block(x,h*.5,z,.085,h,.085,"#876b49")
	for i in 12:
		var x := -1.08+i*.185
		beam(Vector3(x,1.80,-1.02),Vector3(x,1.51,1.02),.21,.085,"#9b805c")
	return mesh()
