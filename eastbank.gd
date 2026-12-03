extends Node3D
const City := preload("res://city.gd")
const Layout := preload("res://city_layout.gd")
const Step := preload("res://pedestrian.gd")
var previous_time:=-1.0
var headings:={}
const People := preload("res://villagers.gd")
const EXCHANGE := Vector3(17.6,0,10)
var h
var homes := {}
var shops: Array[Node3D]=[]
var figures: Array[MultiMeshInstance3D]=[]
var paths := {}
var positions := {}
var owners := {}
var fair_tower: Node3D
var bakehouse: Node3D
const Homes := preload("res://homes.gd")
var house_meshes := {}
var last_rank := -1
var gardens := {}
var lane_meshes := {}
var market_model: Node3D

func setup(world) -> void:
	h=world
	var road=preload("res://countryside.gd").new(711)
	# One winding spine links the bridge, market and workshop road. Side lanes
	# open only as residents actually develop their neighbourhoods.
	paint(road,Layout.SPINE,.67)
	paint(road,[Vector3(14.8,0,0),Vector3(17.2,0,.2),Layout.SPINE[4]],.58)
	paint(road,[Layout.SPINE[5],Vector3(19.8,0,10.4),EXCHANGE],.72)
	for j in City.JOBS.size():
		paint(road,[Layout.SPINE[Layout.SHOP_JUNCTIONS[j]],City.shop(j)],.45)
	for j in Layout.LANES.size():
		var branch=preload("res://countryside.gd").new(800+j)
		paint(branch,Layout.LANES[j],.46+float(j%3)*.07)
		lane_meshes[j]=h.attach(self,Vector3.ZERO,branch.mesh())
		lane_meshes[j].hide()
	# Small public greens, not a fence around every empty lot.
	for at in [Vector3(17.5,0,-12),Vector3(17.0,0,-20),Vector3(17.3,0,22),Vector3(17.0,0,31),Vector3(17.0,0,-4),Vector3(18.3,0,14)]:
		orchard_tree(road,at,2.4)
	h.attach(self,Vector3.ZERO,road.mesh())
	for j in City.JOBS.size():
		var at:=City.shop(j)+Vector3(0,0,1.65)
		var shop_model=h.building(["barn","merchant","yard","forester","mill","merchant"][j],at)
		shop_model.rotation.y=PI
		shop_model.position.y=h.landscape.level(at.x,at.z)
		shops.append(shop_model)
		h.attach(self,City.shop(j)+Vector3(1,.03,.24),workbench(j))
		var label:=Label3D.new()
		label.text=City.JOBS[j]
		label.font_size=28
		label.pixel_size=.009
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		shop_model.add_child(label)
		label.position=Vector3(0,2.7,0)
	market_model=h.building("market",EXCHANGE+Vector3(-.2,0,-1.7))
	market_model.position.y=h.landscape.level(market_model.position.x,market_model.position.z)
	fair_tower=h.building("manor",Vector3(42.8,0,30.5))
	fair_tower.position.y=h.landscape.level(42.8,30.5)
	fair_tower.visible=false
	bakehouse=h.building("merchant",Vector3(19.5,0,32.6))
	var oven=h.group(bakehouse,Vector3(1.05,0,.4))
	h.cone(oven,Vector3(0,.39,0),.66,.47,.78,"#a27961")
	h.cone(oven,Vector3(.1,1.08,-.12),.20,.17,.80,"#976e58")
	h.box(oven,Vector3(0,.34,.52),Vector3(.42,.36,.10),"#44362f")
	bakehouse.hide()
	for i in 7:
		var batch:=People.new().walkers(2 if i==6 else i%3)
		add_child(batch)
		figures.append(batch)

func paint(art, points: Array, width: float) -> void:
	var flat: Array=[]
	var widths: Array=[]
	for i in points.size():
		var p: Vector3=points[i]
		flat.append(Vector2(p.x,p.z))
		widths.append(width*(1.0+.12*sin(i*1.7)))
	art.lane(flat,widths)

func orchard_tree(art, at: Vector3, height: float) -> void:
	art.beam(at,at+Vector3.UP*height*.8,.15,.13,"#79614d")
	for k in 7:
		var tip:=at+Vector3(.38*cos(k*1.9),height*.66+.10*k,.38*sin(k*1.9))
		art.turned(tip,[Vector2(.23,-.27),Vector2(.65,.02),Vector2(.43,.42),Vector2(.04,.65)],7,["#899759","#738957","#99a467"][k%3])

func yard_for(i: int) -> Node3D:
	var art=preload("res://countryside.gd").new(900+i)
	var p:=City.plot(i)
	var front:=Layout.frontage(i)
	paint(art,[p.lerp(front,.55),front],.25)
	var d: Vector3=(p-front).normalized()
	var side:=Vector3(d.z,0,-d.x)
	var rear:=p+d*1.45
	if i%3==0:
		art.fence(rear-side*.92,rear+side*.92,3)
	elif i%3==1:
		orchard_tree(art,rear+side*.66,1.9)
	else:
		for k in 3:
			var q:=rear+side*(k-1)*.43
			art.block(q.x,.045,q.z,.34,.09,.38,"#826c4d")
			art.turned(q+Vector3.UP*.08,[Vector2(.12,0),Vector2(.17,.11),Vector2(.04,.23)],6,"#899661")
	return h.attach(self,Vector3.ZERO,art.mesh())

func workbench(trade: int) -> ArrayMesh:
	var art:=preload("res://craft.gd").new(49+trade)
	match trade:
		0:
			for i in 3:
				var pos:=Vector3(.32*cos(i*2),0,.23*sin(i*2))
				art.turned(pos,[Vector2(.16,0),Vector2(.23,.18),Vector2(.18,.38),Vector2(.08,.44),Vector2(.11,.47)],9,"#bc9e6d")
				art.turned(pos+Vector3.UP*.43,[Vector2(.095,0),Vector2(.10,.024)],8,"#776449")
		1:
			art.block(0,.35,0,1.05,.08,.56,"#987456")
			for x in [-.42,.42]:
				art.block(x,.17,0,.09,.34,.43,"#71573e")
			for i in 4:
				art.turned(Vector3((i%2-.5)*.44,.39,(floori(i/2.0)-.5)*.24),[Vector2(.16,0),Vector2(.19,.04),Vector2(.12,.12),Vector2(.05,.13)],10,"#c69557",.52)
		2:
			for i in 6:
				art.beam(Vector3(-.46,.11+floori(i/3.0)*.20,(i%3-1)*.22),Vector3(.48,.11+floori(i/3.0)*.20,(i%3-1)*.22),.19,.20,"#946843")
		3:
			for i in 5:
				art.block((i%3-1)*.36,.1+floori(i/3.0)*.21,0,.34,.20,.43,["#988f80","#aa9f8b"][i%2])
			art.beam(Vector3(-.35,.44,0),Vector3(.05,.57,.13),.04,.04,"#5a5550")
		4:
			art.turned(Vector3.ZERO,[Vector2(.32,0),Vector2(.29,.38)],9,"#886a4d")
			art.block(0,.43,0,.46,.10,.26,"#4d5154")
			art.block(0,.54,0,.25,.18,.18,"#53595b")
			art.block(.02,.66,0,.62,.11,.25,"#666b6b")
			art.beam(Vector3(.29,.64,0),Vector3(.54,.65,0),.09,.11,"#777a78")
		5:
			for x in [-.43,.43]:
				art.block(x,.61,0,.10,1.22,.13,"#816145")
				art.block(x,.07,0,.16,.12,.55,"#896c4a")
			for y in [.31,1.12]:art.block(0,y,0,.89,.09,.10,"#977650")
			for i in 19:art.block(-.36+i*.04,.73,0,.012,.76,.02,"#dfcc9c")
			for i in 12:art.block(0,.37+.032*i,.025,.75,.035,.035,["#8a6154","#b39670","#648384"][floori(i/4.0)])
	return art.mesh()

func sync(c: Dictionary) -> void:
	owners.clear()
	for j in lane_meshes: lane_meshes[j].hide()
	for i in homes:
		homes[i].visible=c.lots[i].built
		gardens[i].visible=c.lots[i].built
	for i in c.lots.size():
		owners[i]=c.lots[i].owner
		if not c.lots[i].built:continue
		lane_meshes[Layout.lane_id(i)].show()
		var key:=Vector2i(Homes.design(i),Homes.stage(c,i))
		if not house_meshes.has(key):
			house_meshes[key]=Homes.new(key.x+91).residence(key.x,key.y)
		if not homes.has(i):
			var p:=City.plot(i)
			var model: MeshInstance3D=h.attach(self,p,house_meshes[key])
			model.position.y=h.landscape.level(p.x,p.z)+.035
			model.scale=Vector3.ONE*(.84+float(i%5)*.031)
			model.rotation.y=Layout.facing(i)
			gardens[i]=yard_for(i)
			homes[i]=model
		homes[i].mesh=house_meshes[key]
		homes[i].set_meta("level",key.y)
	bakehouse.visible=c.ward.open
	if last_rank!=c.rank:
		last_rank=c.rank
		fair_tower.visible=c.rank>=2
		fair_tower.scale=Vector3.ONE*(1.15 if c.rank==3 else .94)
	var previous:=paths
	paths={}
	positions.clear()
	for id in headings.keys():
		if id>=c.people.size() or not c.people[id].alive:headings.erase(id)
	var counts: Array=[0,0,0,0,0,0,0]
	for id in c.living:
		var person: Dictionary=c.people[id]
		var j: int=person.job if person.job>=0 else 6
		var destination: int=person.training_trade if c.trainees.has(id) else j
		if previous.has(id) and previous[id][0]==j and previous[id][5]==person.home and previous[id][6]==destination:
			paths[id]=previous[id]
			paths[id][1]=counts[j]
			counts[j]+=1
			continue
		var access:=Layout.access(person.home)
		var doorstep:Vector3=access[0]
		access[0]=doorstep+Vector3.RIGHT.rotated(Vector3.UP,Layout.facing(person.home))*(.57*sin(id*2.41))
		var lane:=Layout.lane_id(person.home)
		var workplace:=City.shop(destination) if destination<6 else Vector3(17.5,0,-8)
		workplace+=Vector3(.94*sin(id*2.399),0,-.46+.76*cos(id*1.713))
		var square:=EXCHANGE+Vector3(1.14*sin(id*2.134),0,.37+.88*cos(id*1.172))
		var work_junction: int=Layout.SHOP_JUNCTIONS[destination] if destination<6 else 3
		if destination==6:
			# Children meet at smaller greens along the spine.
			work_junction=[1,2,5,6][id%4]
			workplace=Layout.SPINE[work_junction]+Vector3(-.89+.45*sin(id*3.13),0,3.8+.9*cos(id*2.33))
		var work_link: Array=[workplace]
		var return_link:=work_link.duplicate()
		return_link.reverse()
		var home_link:=access.duplicate()
		home_link.reverse()
		var market_link: Array=[Vector3(19.8,0,10.4),square]
		var to_work:=route(access+Layout.trunk(lane,work_junction)+work_link)
		var to_square:=route(return_link+Layout.trunk(work_junction,5)+market_link)
		var back:=route([square,Vector3(19.8,0,10.4)]+Layout.trunk(5,lane)+home_link)
		paths[id]=[j,counts[j],to_work,to_square,back,person.home,destination]
		counts[j]+=1
	for j in 7:
		figures[j].multimesh.instance_count=counts[j]
		# Explicit colour data also preserves vertex paint on the Compatibility renderer.
	for id in c.living:
		var row: Array=paths[id]
		var tone:=Color.from_hsv(fposmod(id*.418,1),.11,1)
		figures[row[0]].multimesh.set_instance_color(row[1],tone)

func route(points: Array) -> Curve3D:
	return Step.route(points,.62)

func animate(c: Dictionary,t: float) -> void:
	var dt:=fposmod(t-previous_time,24)
	previous_time=t
	for id in c.living:
		var row: Array=paths[id]
		var j: int=row[0]
		var years:=City.age(c,c.people[id])
		var height:float=(1+.045*sin(id*3.77))*(1.0 if j<6 else clampf(.43+.024*years,.43,.84))
		var habit:=fposmod(id*.61803,1)
		var lunch:=11.9+2.0*habit
		var return_time:=16.0+2.15*habit
		var leg:=2
		var start:=.45+3.5*fposmod(id*.75488,1)
		var deadline:=11.85
		if t>=return_time:
			leg=4
			start=return_time
			deadline=23.84
		elif t>=lunch:
			leg=3
			start=lunch
			deadline=return_time-.22
		if years<3:leg=2
		var path:Curve3D=row[leg]
		var length_:=path.get_baked_length()
		var pace:float=(8.6+1.54*sin(id*1.837))*(.84 if years>65 else 1.0)
		var duration:=clampf(length_/pace,.26,deadline-start)
		var distance_:=0.0 if years<3 else Step.distance_along((t-start)/duration,length_)
		var p:=path.sample_baked(distance_)
		var facing:=Step.heading(path,distance_)
		var pose:=Step.pose(id,t,distance_,length_,height)
		# Keep right with a personal offset. Merge back into the exact
		# destination at the end of each trip.
		var offset:float=.135+.105*sin(id*2.9+distance_*.47)
		p+=Vector3(-cos(facing),0,sin(facing))*offset*pose.g
		if distance_>=length_:
			var idle:float=[0.0,PI,Layout.facing(row[5])+PI][leg-2]
			facing=lerp_angle(facing,idle+.48*sin(id*4.91),smoothstep(0,.25,t-start-duration))
		elif distance_==0 and leg==2:
			facing=lerp_angle(Layout.facing(row[5])+PI+.48*sin(id*4.91),facing,smoothstep(start-.24,start,t))
		var angle:=rotate_toward(headings.get(id,facing),facing,dt*28.0)
		headings[id]=angle
		p.y=h.landscape.level(p.x,p.z)+.10
		var basis:=Basis(Vector3.UP,angle).scaled(Vector3.ONE*height)
		var batch:=figures[j].multimesh
		batch.set_instance_transform(row[1],Transform3D(basis,p))
		batch.set_instance_custom_data(row[1],pose)
		positions[id]=p

func pick(origin: Vector3,ray: Vector3,nearer: float) -> int:
	var found:=-1
	for id in positions:
		var p: Vector3=positions[id]
		var hit=AABB(p-Vector3(.32,0,.32),Vector3(.64,1.32,.64)).intersects_ray(origin,ray)
		if hit!=null and origin.distance_to(hit)<nearer:
			nearer=origin.distance_to(hit)
			found=id
	for i in homes:
		if not homes[i].visible or owners[i]<0:continue
		var d:float=h.hit_distance(homes[i],origin,ray)
		if d<nearer:
			nearer=d
			found=owners[i]
	return found

func near_house(p: Vector3) -> bool:
	if p.x<16.5:return false
	if bakehouse.visible and absf(p.x-19.8)<1.65 and absf(p.z-32.6)<1.15:return true
	for i in homes:
		if not homes[i].visible: continue
		var local: Vector3=homes[i].to_local(p)
		if absf(local.x)<1.48 and absf(local.z)<1.23:return true
		if homes[i].get_meta("level")>0 and local.x>1.4 and local.x<1.83 and absf(local.z+.17)<.71:return true
	for shop in shops:
		if absf(p.x-shop.position.x)<1.48 and absf(p.z-shop.position.z)<1.18:return true
	if fair_tower.visible and absf(p.x-fair_tower.position.x)<1.9 and absf(p.z-fair_tower.position.z)<1.5:return true
	return absf(p.x-market_model.position.x)<1.43 and absf(p.z-market_model.position.z)<.8
