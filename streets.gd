extends AStar3D

const L:=preload("res://city_layout.gd")
const SHOP:=100
const GREEN:=110
const FIELD:=120
const COPSE:=121
const QUARRY:=122
const EXCHANGE:=130
const MAIN:=200
const OUTER:=220
var junctions:Array=[]
var opened:={}
var traffic:={}

static func rim(lane: int) -> Vector3:
	return Vector3(47.3+.28*sin(lane),0,L.LANES[lane].back().z)

func stop(id: int,at: Vector3,junction: int) -> void:
	add_point(id,at)
	connect_points(id,junction)

func _init() -> void:
	for i in L.SPINE.size():
		add_point(MAIN+i,L.SPINE[i])
		if i>0:connect_points(MAIN+i-1,MAIN+i)
	for i in L.LANES.size():
		add_point(OUTER+i,rim(i))
		if i>0:connect_points(OUTER+i-1,OUTER+i)
		var chain:Array=[]
		for k in range(1,L.LANES[i].size()):
			var id:=300+i*10+k
			add_point(id,L.LANES[i][k])
			chain.append(id)
		for lot in L.LOTS.size():
			if L.lane_id(lot)!=i:continue
			add_point(400+lot,L.frontage(lot))
			chain.append(400+lot)
			stop(lot,L.plot(lot).lerp(L.frontage(lot),.62),400+lot)
		chain.sort_custom(func(a,b):return get_point_position(a).x<get_point_position(b).x)
		var previous:=MAIN+i
		for id in chain:
			connect_points(previous,id)
			previous=id
		connect_points(previous,OUTER+i)
		junctions.append(chain)
	for j in L.SHOP_POINTS.size():
		stop(SHOP+j,L.SHOP_POINTS[j]+Vector3(0,0,-.42),MAIN+L.SHOP_JUNCTIONS[j])
	for i in 4:
		var junction:int=[1,2,5,6][i]
		stop(GREEN+i,L.SPINE[junction]+Vector3(-.89,0,3.8),MAIN+junction)
	stop(FIELD,rim(1)+Vector3(1.1,0,0),OUTER+1)
	stop(COPSE,rim(5)+Vector3(1.1,0,0),OUTER+5)
	stop(QUARRY,rim(3)+Vector3(1.1,0,0),OUTER+3)
	stop(240,Vector3(19.8,0,10.4),MAIN+5)
	stop(EXCHANGE,Vector3(17.6,0,10.36),240)

func streets(c: Dictionary) -> void:
	opened.clear()
	for i in c.lots.size():
		if c.lots[i].built:opened[L.lane_id(i)]=true
	for lane in junctions.size():
		for id in junctions[lane]:set_point_disabled(id,not opened.has(lane))

# Cost rises as more walkers commit to a corridor. Release it on arrival.
func reserve(nodes: PackedInt64Array,change: int) -> void:
	for id in nodes:
		traffic[id]=maxi(0,traffic.get(id,0)+change)
		if id>=MAIN:set_point_weight_scale(id,1+minf(1.8,traffic[id]*.085))

func reset_traffic() -> void:
	for id in traffic:set_point_weight_scale(id,1)
	traffic.clear()

func standing(node: int,id: int) -> Vector3:
	var p:=get_point_position(node)
	if node<SHOP:
		return p+Vector3.RIGHT.rotated(Vector3.UP,L.facing(node))*(.52*sin(id*2.41))
	return p+Vector3(.68*sin(id*2.399),0,.48*cos(id*1.713))

func points(nodes: PackedInt64Array,id: int) -> Array:
	var result:Array=[]
	for n in nodes:
		result.append(standing(n,id) if n<MAIN else get_point_position(n))
	return result

func place(node: int) -> String:
	if node<SHOP:return "home %d" % (node+1)
	if node<GREEN:return ["grain yard","bakery","timber yard","stone yard","forge","weaving room"][node-SHOP]
	if node<FIELD:return "village green"
	if node==EXCHANGE:return "exchange"
	return ["barley field","hazel copse","quarry"][node-FIELD]
