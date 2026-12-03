extends "res://architecture.gd"

const TYPES := ["Honey thatch","Sailmaker’s gable","Rosebay cottage","Bell turret house","Twin gables","Hop porch","Rowan dormer","Weaver’s oriel","Juniper chalet","Coppersmith’s tower","Fallow longhouse","Larkspur lodge"]
const TILES := ["#b88a4e","#4c6871","#a4533e","#586778","#97543d","#5c7665","#ac6544","#486873","#755544","#667a6d","#b09256","#884644"]
const WALLS := ["#efd6a1","#d5bb91","#ecd2bd","#e6c28f","#f0d8b2","#dbac7d"]
const LEVELS := ["Family home","Garden wing","Upper storey","Gallery house"]
const ROOM := [7,10,13,16]
const COST := [36,64,96]
const TIMBER := [5,8,10]
const MASONRY := [3,5,8]
const CROWD := [6,7,8]

static func design(lot: int) -> int:
	return (lot*7+floori(lot/12.0)*5)%TYPES.size()

static func stage(c: Dictionary,lot: int) -> int:
	return c.lots[lot].get("stage",1 if c.ward.annexes.has(lot) else 0)

# Rotate a complete ridge, including its decorated ends, into the street.
func ridge(center: Vector3,w: float,d: float,rise: float,tile: String,wall: String,front: bool,straw:=false) -> void:
	var start:=vertices.size()
	var length:=d if front else w
	var depth:=w if front else d
	roof(0,0,length+.12,depth+.15,.06,rise,tile,straw)
	for sign_ in [-1,1]:
		var x:float=sign_*length
		var tip:=Vector3(x,rise,0)
		tint(wall)
		tri(Vector3(x,0,-depth),tip,Vector3(x,0,depth))
		beam(Vector3(x,-.04,0),tip,.065,.075,OAK)
		for side in [-1,1]:
			beam(Vector3(x,0,depth*side),tip,.085,.07,OAK)
			beam(Vector3(x,0,0),Vector3(x,rise*.47,depth*side*.45),.054,.06,WOOD)
		if depth>.65:
			block(x,.27,0,.1,.33,.34,OAK)
			block(x,.27,0,.12,.245,.26,GLASS)
			block(x,.27,0,.14,.25,.029,WOOD)
			block(x,.27,0,.14,.026,.25,WOOD)
	var rotation:=Basis(Vector3.UP,PI/2 if front else 0.0)
	for i in range(start,vertices.size()):
		vertices[i]=rotation*vertices[i]+center
		normals[i]=rotation*normals[i]

func residence(style: int,level: int) -> ArrayMesh:
	var tile:String=TILES[style]
	var wall:String=WALLS[style%6]
	var w:float=[2.32,1.89,2.28,2.1,2.42,2.18,2.30,1.97,2.21,2.04,2.53,2.3][style]
	var ground:float=[1.46,1.88,1.65,1.72,1.8,1.6,1.63,1.94,1.52,1.6,1.44,1.79][style]
	var height:=ground+(1.02 if level>=2 else 0.0)
	var rise:float=[1.1,1.24,.96,1.15,.81,1.14,1.21,1.19,1.35,1.1,.88,1.27][style]
	shell(w,1.64,height,.01,wall)
	if style==4:
		for side in [-1,1]:
			ridge(Vector3(side*w*.25,height,0),w*.25,.84,rise,tile,wall,true)
	else:
		ridge(Vector3(0,height,0),w*.5,.84,rise,tile,wall,style in [1,7,8],style in [0,10])
	var door_x:float=w*(-.24 if style%2==0 or style in [3,9] else .24)
	doorway(door_x,.84,.52,1.18)
	var bay:=.16 if style in [2,7] else 0.0
	if bay>0:
		block(-door_x,.81,.86,.76,1.0,.25,wall)
		ridge(Vector3(-door_x,1.31,.95),.41,.19,.32,tile,wall,true)
	window(-door_x,.91,.84+bay,.46,.51)
	flowers(-door_x,.55,1.00+bay,style)
	lantern(.03,1.13,1.04)
	if style in [0,5,8,10]:
		ridge(Vector3(door_x,1.22,.99),.37,.20,.32,tile,wall,true)
		for side in [-1,1]:block(door_x+side*.36,.59,1.16,.06,1.18,.06,WOOD)
	if style in [3,9]:
		var at:=Vector3(-w*.46,0,-.39)
		turned(at,[Vector2(.42,0),Vector2(.38,height+.68),Vector2(.45,height+.75)],8,wall)
		turned(at+Vector3.UP*(height+.75),[Vector2(.56,0),Vector2(.36,.28),Vector2(.04,1.04)],8,tile)
		turned(at+Vector3.UP*(height+1.75),[Vector2(.072,0),Vector2(.016,.24)],7,"#d2a05a")
	if style in [6,11]:
		for x in ([-.53,.53] if style==11 else [.18]):
			block(x,height+.32,.51,.57,.68,.49,wall)
			window(x,height+.43,.78,.27,.29)
			ridge(Vector3(x,height+.66,.56),.29,.27,.42,tile,wall,true)
	# A narrow side light and climbing vine face the garden.
	for side in [-1,1]:
		if side==1 and level>0:continue
		var x:float=side*w*.5
		block(x,.87,.39,.11,.53,.37,OAK)
		block(x+side*.062,.87,.39,.031,.43,.28,GLASS)
		block(x+side*.081,.87,.39,.035,.43,.031,OAK)
		block(x+side*.081,.89,.39,.035,.03,.3,OAK)
		if style%3!=1:
			for k in 11:
				var at:=Vector3(x+side*.071,.11+k*.10,-.38+.075*sin(k*.72))
				turned(at,[Vector2(.025,0),Vector2(.077,.08),Vector2(.018,.16)],6,["#647748","#829052","#526c4b"][k%3],1.7)
	chimney(w*.27,-.41,height+rise*.88)
	if level>=1:
		# The wing stays inside the lot and follows the house's orientation.
		var x:=w*.5+.16
		block(x,.55,-.17,.60,1.1,1.14,wall)
		window(x,.65,.42,.30,.36)
		if level<3:ridge(Vector3(x,1.10,-.17),.33,.60,.45,tile,wall,true)
	if level>=2:
		for z in [-.85,.85]:
			block(0,ground,z,w+.16,.14,.12,OAK)
			for side in [-1,1]:
				beam(Vector3(side*w*.44,ground-.32,z),Vector3(side*w*.30,ground,z),.075,.075,WOOD)
		for side in [-1,1]:
			window(side*w*.24,ground+.5,.85,.45,.48)
	if level==3:
		var wing:=w*.5+.16
		block(wing,1.56,-.17,.60,.93,1.14,wall)
		window(wing,1.60,.42,.31,.37)
		ridge(Vector3(wing,2.03,-.17),.33,.60,.46,tile,wall,true)
		block(0,ground,1.03,w,.11,.54,WOOD)
		block(0,ground+.39,1.28,w,.07,.07,OAK)
		for i in 13:block(w*(i/12.0-.5),ground+.21,1.28,.037,.35,.043,WOOD)
		for side in [-1,1]:
			beam(Vector3(side*w*.4,ground-.38,.83),Vector3(side*w*.4,ground,1.25),.08,.08,OAK)
			flowers(side*w*.23,ground+.38,1.35,style)
	return mesh()
