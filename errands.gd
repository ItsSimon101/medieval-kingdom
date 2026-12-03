extends RefCounted

const City:=preload("res://city.gd")
const Map:=preload("res://streets.gd")
var roads:=Map.new()

# The quarter-hour clock is independent of drawing and game speed. Only
# serializable decisions and street IDs live in the save.
func restore(s: Dictionary) -> void:
	var c:Dictionary=s.city
	roads.streets(c)
	roads.reset_traffic()
	if not c.has("errands"):
		begin(c,floori(float(s.time)*4))
		return
	for a in c.errands.people.values():
		if a.arrives>c.errands.clock:roads.reserve(a.nodes,1)

func begin(c: Dictionary,clock:=0) -> void:
	roads.streets(c)
	roads.reset_traffic()
	c.errands={"clock":clock,"people":{},"fed":{},"missed":0,"served":0,"orders":[0,0,0,0,0,0]}
	var shoppers:={}
	for id in c.living:
		var p:Dictionary=c.people[id]
		if clock<48:p.last_pay=0
		var a:={"place":p.home,"nodes":PackedInt64Array([p.home]),"left":clock,"arrives":clock,
			"next":clock+1+(id*17+c.day*11)%15,"task":"start","reason":"At home","pupil":-1,
			"runner":false,"social":false,"result":"","worked":false}
		c.errands.people[id]=a
		if p.job>=0 and clock<68:
			var distance_:float=City.shop(p.job).distance_to(roads.get_point_position(Map.EXCHANGE))
			var score:float=distance_*.38+(id*13+c.day*7)%19
			if not shoppers.has(p.home) or score<shoppers[p.home][0]:
				shoppers[p.home]=[score,id]
	for choice in shoppers.values():c.errands.people[choice[1]].runner=true
	for child in c.trainees:
		c.errands.people[c.trainees[child]].pupil=child
		c.errands.people[child].next=96
		c.errands.people[child].reason="Waiting for "+c.people[c.trainees[child]].name

func advance(c: Dictionary,hour: float) -> void:
	var e:Dictionary=c.errands
	while e.clock<floori(hour*4):
		e.clock+=1
		for id in c.living:
			var a:Dictionary=e.people[id]
			if a.arrives==e.clock:roads.reserve(a.nodes,-1)
		for id in c.living:
			var a:Dictionary=e.people[id]
			if a.next==e.clock and e.clock<96:decide(c,c.people[id],a)

func travel(c: Dictionary,p: Dictionary,node: int,task: String,why: String,latest: int,dwell:=0) -> void:
	var e:Dictionary=c.errands
	var a:Dictionary=e.people[p.id]
	var nodes:=roads.get_id_path(a.place,node)
	assert(not nodes.is_empty())
	var length_:=0.0
	for i in range(1,nodes.size()):
		length_+=roads.get_point_position(nodes[i-1]).distance_to(roads.get_point_position(nodes[i]))
	var speed:float=(9.2+1.14*sin(p.id*1.83))*(.85 if City.age(c,p)>65 else 1.0)
	a.left=e.clock
	a.arrives=e.clock+clampi(ceili(4*length_/speed),1,maxi(1,latest-int(e.clock)))
	a.next=a.arrives+dwell
	a.nodes=nodes
	a.place=node
	a.task=task
	a.reason=why
	roads.reserve(nodes,1)

func cost(from_: int,to: int) -> float:
	var nodes:=roads.get_id_path(from_,to)
	var score:=0.0
	for i in range(1,nodes.size()):
		score+=roads.get_point_position(nodes[i-1]).distance_to(roads.get_point_position(nodes[i]))*roads.get_point_weight_scale(nodes[i])
	return score

func workplace(c: Dictionary,p: Dictionary,a: Dictionary) -> int:
	var choices: Array=[Map.SHOP+p.job]
	match int(p.job):
		0:choices.append(Map.FIELD)
		2:choices.append(Map.COPSE)
		3:choices.append(Map.QUARRY)
		5:if City.capacity(c,p.home)>7:choices.append(p.home)
	var best:int=choices[0]
	var lowest:=INF
	for node in choices:
		var distance_:float=cost(a.place,node)+roads.traffic.get(node,0)*2.0
		if a.pupil>=0:distance_+=.55*cost(c.people[a.pupil].home,node)
		if a.runner:distance_+=.36*cost(node,Map.EXCHANGE)
		if distance_<lowest:
			lowest=distance_
			best=node
	return best

func has_little_ones(c: Dictionary,p: Dictionary) -> bool:
	for id in p.children:
		var child:Dictionary=c.people[id]
		if child.alive and child.home==p.home and City.age(c,child)<4:return true
	return false

func start_shift(c: Dictionary,p: Dictionary,a: Dictionary) -> bool:
	var e:Dictionary=c.errands
	var j:int=p.job
	if j<0 or e.clock>=40:return false
	var cover:float=(c.stock[j]+e.orders[j])/City.target(c,j)
	if a.pupil<0 and cover>=1 and p.cash>=54 and has_little_ones(c,p):
		a.result="Taking time with young children while supplies last."
		return false
	if c.stock[j]+e.orders[j]>=ceili(City.target(c,j)*1.5) or c.market<City.PRICE[j]:
		a.result="No open orders for "+City.GOODS[j]+"."
		return false
	e.orders[j]+=City.YIELD[j]
	var node:=workplace(c,p,a)
	travel(c,p,node,"work","Filling an order for "+City.GOODS[j],49,4+p.id%6)
	if a.pupil>=0:
		var teen:Dictionary=c.people[a.pupil]
		var student:Dictionary=e.people[a.pupil]
		travel(c,teen,node,"lesson","Learning from "+p.name,49)
		a.next=maxi(a.next,student.arrives+4)
		student.next=96
	return true

func decide(c: Dictionary,p: Dictionary,a: Dictionary) -> void:
	var e:Dictionary=c.errands
	match str(a.task):
		"start":
			if start_shift(c,p,a):return
			if p.job>=0 and not a.runner and e.clock<24:
				a.reason="Checking for new orders later"
				a.next=24+p.id%7
				return
			release_student(c,a)
		"work":
			var units:=City.finish_shift(c,p,a.pupil)
			if units==0 and e.clock<43:
				a.reason="Waiting for materials or an order"
				a.next=e.clock+6
				return
			e.orders[p.job]-=City.YIELD[p.job]
			a.worked=units>0
			a.result="Made %d %s · earned %dc." % [units,City.GOODS[p.job],p.last_pay] if units>0 else "No materials or buyers for the batch."
			release_student(c,a)
		"shop":
			for id in c.living:
				if c.people[id].home==p.home:City.buy_supper(c,id)
			a.runner=false
			a.result+=" Checked supplies for the household."
		"home":
			a.next=96
			return
	choose_next(c,p,a)

func release_student(c: Dictionary,a: Dictionary) -> void:
	if a.pupil<0:return
	var teen:Dictionary=c.people[a.pupil]
	var student:Dictionary=c.errands.people[a.pupil]
	student.result="Earned 1c learning a trade." if a.worked else "Mentor had no paid shift."
	choose_next(c,teen,student)

func choose_next(c: Dictionary,p: Dictionary,a: Dictionary) -> void:
	var now:int=c.errands.clock
	if a.runner and now<74:
		if now<36+p.id%9:
			a.task="wait"
			a.reason="Waiting for fresh market supplies"
			a.next=36+p.id%9
		else:
			travel(c,p,Map.EXCHANGE,"shop","Buying supper for home %d" % (p.home+1),76,2)
		return
	var age_:=City.age(c,p)
	var caring:=has_little_ones(c,p)
	if not caring and not a.social and now<55 and age_>=4:
		a.social=true
		var best:=-1
		var closest:=36.0
		for id in p.children+p.parents:
			var kin:Dictionary=c.people[id]
			if not kin.alive or kin.home==p.home:continue
			if c.errands.people[id].place!=kin.home:continue
			var distance_:=cost(a.place,kin.home)
			if distance_<closest:
				closest=distance_
				best=id
		if best>=0:
			travel(c,p,c.people[best].home,"visit","Visiting "+c.people[best].name,66,7)
			return
		if age_<13 or (p.id+c.day)%4==0:
			var green:=Map.GREEN
			var best_score:=INF
			for i in range(Map.GREEN,Map.GREEN+4):
				var score:float=cost(a.place,i)+roads.traffic.get(i,0)*3
				if score<best_score:
					best_score=score
					green=i
			travel(c,p,green,"green","Playing outside" if age_<13 else "Taking a break on the green",65,8+p.id%6)
			return
	var reason:="Looking after young children" if caring else "Resting at home"
	if a.place!=p.home:
		travel(c,p,p.home,"home",reason,95)
	else:
		a.task="home"
		a.reason=reason
		a.next=96
