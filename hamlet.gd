extends Node3D

signal household_clicked(index: int)
signal property_clicked(kind: String)
signal plot_clicked(index: int)

const HOMES := [Vector3(-6,0,1), Vector3(3,0,-4), Vector3(7,0,2)]
const PLOTS := [Vector3(-2,0,6), Vector3(6,0,6), Vector3(-5,0,8), Vector3(7,0,-2)]
const FIELD := Vector3(-6,0,4)
const MARKET := Vector3(3,0,3)
const TIMBER := "#674637"
var camera := Camera3D.new()
var focus := Vector3.ZERO
var yaw := 0.35
var materials := {}
var barn: Node3D
var scaffold: Node3D
var granaries: Array[Node3D] = []
var yards: Array[Node3D] = []
var mills: Array[Node3D] = []
var sites: Array[Node3D] = []
var marker: MeshInstance3D
var farmer: Node3D
var sack: MeshInstance3D
var legs: Array[Node3D] = []
const GROVE := Vector3(8,0,-6)
const STALL := MARKET + Vector3(0.9,0,0.65)
var workers: Array[Node3D] = []
var logs_carried: Node3D
var grain_stack: Node3D
var timber_stack: Node3D
var windmill: Array[Node3D] = []

func group(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = at
	return node

func shape(parent: Node3D, mesh: Mesh, at: Vector3, color: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if not materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(color)
		materials[color] = material
	node.mesh = mesh
	node.material_override = materials[color]
	parent.add_child(node)
	node.position = at
	return node

func box(parent: Node3D, at: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return shape(parent,mesh,at,color)

func cone(parent: Node3D, at: Vector3, bottom: float, top: float, height: float, color: String) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 8
	mesh.rings = 0
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	return shape(parent,mesh,at,color)

func beam(parent: Node3D, a: Vector3, b: Vector3, width: float, color: String) -> void:
	var node := box(parent,(a+b)/2,Vector3(width,a.distance_to(b),width),color)
	node.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func cottage(at: Vector3, roof: String, factor := 1.0) -> Node3D:
	var house := group(self,at)
	house.scale = Vector3.ONE*factor
	box(house,Vector3(0,0.75,0),Vector3(2.5,1.5,1.9),"#e2c491")
	var gable := PrismMesh.new()
	gable.left_to_right = 0.47
	gable.size = Vector3(3.05,1.25,2.4)
	shape(house,gable,Vector3(0,2.05,0),roof)
	box(house,Vector3(.86,2.24,-.42),Vector3(.35,1.3,.42),"#997f6b")
	for x in [-1.17,0.14,1.17]:
		box(house,Vector3(x,.75,.96),Vector3(.105,1.5,.1),TIMBER)
	box(house,Vector3(0,1.38,.98),Vector3(2.5,.13,.1),TIMBER)
	box(house,Vector3(-.57,.52,.98),Vector3(.55,1.04,.12),TIMBER)
	box(house,Vector3(.67,.87,.98),Vector3(.48,.53,.13),"#ffd27f")
	for i in 3:
		box(house,Vector3(-1.43,.13+.21*i,0),Vector3(.35,.2,1.1),"#966b46")
	return house

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#b4caca")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#ffedda")
	env.ambient_light_energy = .66
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-52,-36,0)
	sun.light_energy = 1.12
	sun.shadow_enabled = true
	box(self,Vector3(0,-.55,0),Vector3(34,1,25),"#98aa70")
	box(self,Vector3(11.6,-.015,0),Vector3(3.6,.1,25),"#689d9e")
	for i in 26:
		box(self,Vector3(10.2+fmod(i*1.71,2.7),.045,-12+i*.95),Vector3(.42,.012,.06),"#b5d3c3")
	for i in 10:
		box(self,Vector3(9.55+i*.45,.18,0),Vector3(.42,.28,1.35),"#a07e57")
	box(self,Vector3(1,.012,3.8),Vector3(18,.045,1.1),"#ccb28a")
	box(self,Vector3(2,.012,-.2),Vector3(1.0,.045,8),"#ccb28a")
	cottage(HOMES[0],"#ae6541")
	cottage(HOMES[1],"#685c55")
	cottage(HOMES[2],"#92764c")
	cottage(Vector3(-3.2,0,-5),"#685563",1.48)
	barn = cottage(Vector3(-8.8,0,-2.5),"#8c503e",.82)
	scaffold = group(self,barn.position)
	for x in [-1,1]:
		for z in [-.8,.8]:
			box(scaffold,Vector3(x,.7,z),Vector3(.15,1.4,.15),TIMBER)
		beam(scaffold,Vector3(x,.3,-.8),Vector3(x,1.3,.8),.13,TIMBER)
	box(scaffold,Vector3(0,1.2,.8),Vector3(2.2,.12,.12),TIMBER)
	for i in PLOTS.size():
		var granary := group(self,PLOTS[i])
		for x in [-.85,.85]:
			cone(granary,Vector3(x,.35,0),.35,.28,.7,"#938776")
			cone(granary,Vector3(x,1.26,0),.85,.85,1.75,"#bd9259")
			cone(granary,Vector3(x,2.38,0),1.04,.04,.65,"#935b42")
			cone(granary,Vector3(x,1.06,0),.87,.87,.10,TIMBER)
		granaries.append(granary)
		var yard := group(self,PLOTS[i])
		for j in 6:
			var log_piece := cone(yard,Vector3(-.5+j%3*.38,.24+floori(j/3.0)*.35,0),.22,.22,1.9,"#987049")
			log_piece.rotation.x = PI/2
		for x in [-1.15,1.15]:
			box(yard,Vector3(x,.86,-.55),Vector3(.14,1.72,.14),TIMBER)
		box(yard,Vector3(0,1.75,-.55),Vector3(2.65,.18,1.5),"#637969")
		yards.append(yard)
		var mill := cottage(PLOTS[i],"#685f57",.9)
		var rotor := group(mill,Vector3(0,2.0,1.32))
		for j in 4:
			var blade := group(rotor,Vector3.ZERO)
			blade.rotation.z = j*PI/2
			box(blade,Vector3(.1,.65,0),Vector3(.25,1.14,.08),"#eee1ac")
		windmill.append(rotor)
		mills.append(mill)
		sites.append(cone(self,PLOTS[i]+Vector3.UP*.1,1.25,1.25,.18,"#ffe083"))
	for i in 18:
		var x := -14.0+fmod(i*5.2,28.0)
		if x > 9.0 and x < 14.0: continue
		var p := Vector3(x,0,-10.0+fmod(i*1.4,2.7))
		var h := 2.2+fmod(i*.81,1.4)
		cone(self,p+Vector3.UP*.6,.2,.16,1.2,TIMBER)
		cone(self,p+Vector3.UP*(.85+h/2),1.1,0,h,"#53745a")
	for i in 7:
		box(self,Vector3(-9+i*.42,.14,5.75),Vector3(.24,.34,2.3),"#dfb15d")
	var stall := group(self,MARKET-Vector3(0,0,.8))
	box(stall,Vector3(0,.6,0),Vector3(2.5,1.1,1),"#996746")
	for x in [-1.15,1.15]:
		beam(stall,Vector3(x,0,0),Vector3(x,2,0),.12,TIMBER)
	for i in 7:
		var panel := box(stall,Vector3(-1.32+i*.44,1.85,0),Vector3(.44,.12,1.7),"#b65e48" if i%2==0 else "#f0d7a1")
		panel.rotation.x = .16
	for i in 5:
		cone(stall,Vector3(-.75+i*.36,1.24,0),.17,.09,.26,"#bca065")
	var ring := TorusMesh.new()
	ring.inner_radius = 1.74
	ring.outer_radius = 1.83
	marker = shape(self,ring,HOMES[0]+Vector3.UP*.07,"#ffdf88")
	for i in 3:
		var person := group(self,Vector3.ZERO)
		workers.append(person)
		cone(person,Vector3(0,.67,0),.25,.19,.56,["#687b99","#b45447","#44715b"][i])
		cone(person,Vector3(0,1.09,0),.17,.17,.27,"#ddab83")
		cone(person,Vector3(0,1.25,0),.31,.16,.13,"#cfaa65")
		for x in [-.12,.12]:
			legs.append(box(person,Vector3(x,.26,0),Vector3(.13,.5,.15),TIMBER))
	farmer = workers[0]
	sack = cone(farmer,Vector3(.25,.68,.1),.23,.14,.42,"#d4ad6d")
	logs_carried = group(workers[2], Vector3(.24,.62,0))
	box(logs_carried,Vector3.ZERO,Vector3(.27,.26,.88),"#a97b53")
	cone(self,GROVE + Vector3(.9,.26,0),.44,.38,.52,"#946c4a")
	grain_stack = group(self, MARKET + Vector3(-1,0,.4))
	timber_stack = group(self, MARKET + Vector3(1.7,0,0))
	for i in 3:
		cone(grain_stack,Vector3(i*.31,.22,0),.23,.13,.44,"#cfa962")
		box(timber_stack,Vector3(0,.13+i*.22,0),Vector3(1.1,.20,.25),"#a97b53")
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 23
	add_child(camera)
	camera.current = true
	aim()

func aim() -> void:
	camera.position = focus + Vector3(sin(yaw)*24,20,cos(yaw)*24)
	camera.look_at(focus)

func update_village(index: int, state: Dictionary, project: String, inspected: String) -> void:
	marker.position = HOMES[index]+Vector3.UP*.07
	barn.visible = state.barn
	scaffold.visible = state.commission
	if inspected == "Barn": marker.position = barn.position+Vector3.UP*.07
	for i in PLOTS.size():
		mills[i].visible = state.plot == i
		granaries[i].visible = state.granary == i
		yards[i].visible = state.yard == i
		sites[i].visible = project != "" and i not in [state.plot,state.granary,state.yard]
		if (inspected == "Mill" and mills[i].visible) or (inspected == "Granary" and granaries[i].visible) or (inspected == "Timber yard" and yards[i].visible):
			marker.position = PLOTS[i]+Vector3.UP*.07

func handle(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			yaw -= event.relative.x*.012
		elif event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			var offset: Vector3 = camera.global_basis.x*event.relative.x + Vector3(sin(yaw),0,cos(yaw))*event.relative.y
			focus -= offset*camera.size/450
			focus = focus.clamp(Vector3(-12,0,-9),Vector3(12,0,9))
		aim()
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: camera.size = maxf(8,camera.size-1.6)
			MOUSE_BUTTON_WHEEL_DOWN: camera.size = minf(32,camera.size+1.6)
			MOUSE_BUTTON_LEFT: pick(event.position)

func pick(point: Vector2) -> void:
	var origin := camera.project_ray_origin(point)
	var ray := camera.project_ray_normal(point)
	var nearest := INF
	var index := -1
	for i in HOMES.size():
		var bounds := AABB(HOMES[i]-Vector3(1.5,0,1.2),Vector3(3,2.7,2.4))
		var hit = bounds.intersects_ray(origin,ray)
		if hit != null and origin.distance_to(hit) < nearest:
			nearest = origin.distance_to(hit)
			index = i
	for i in workers.size():
		var bounds := AABB(workers[i].position-Vector3(.4,0,.4),Vector3(.8,1.55,.8))
		var hit = bounds.intersects_ray(origin,ray)
		if hit != null and origin.distance_to(hit) < nearest:
			nearest = origin.distance_to(hit)
			index = i
	var property := ""
	for building in [barn] + mills + granaries + yards:
		if not building.visible: continue
		var bounds := AABB(Vector3(building.position)-Vector3(1.45,0,1.12),Vector3(2.9,2.45,2.24))
		var hit = bounds.intersects_ray(origin,ray)
		if hit != null and origin.distance_to(hit) < nearest:
			nearest = origin.distance_to(hit)
			if building == barn: property = "Barn"
			elif building in mills: property = "Mill"
			elif building in yards: property = "Timber yard"
			else: property = "Granary"
	if property != "":
		property_clicked.emit(property)
		return
	if index >= 0:
		household_clicked.emit(index)
		return
	var ground = Plane(Vector3.UP,.1).intersects_ray(origin,ray)
	if ground != null:
		for i in PLOTS.size():
			if sites[i].visible and ground.distance_to(PLOTS[i]) < 1.4:
				plot_clicked.emit(i)

func walk(i: int, a: Vector3, b: Vector3, progress: float, t: float) -> void:
	var actor := workers[i]
	actor.position = a.lerp(b,clampf(progress,0,1))
	var step := 0.0
	if a != b and progress > 0 and progress < 1:
		actor.rotation.y = atan2(b.x-a.x,b.z-a.z)
		step = sin(t*9.0)
		actor.position.y += absf(step)*.045
	legs[i*2].rotation.x = step*.45
	legs[i*2+1].rotation.x = -step*.45

func show_routines(t: float, cargo: int, wood: int, market_grain: int, market_wood: int, store_site: int, yard_site: int) -> void:
	var landing := Vector3(8.7,0,3.8)
	if yard_site >= 0: landing = PLOTS[yard_site] + Vector3(0,0,1.2)
	var destination: Vector3 = MARKET if store_site < 0 else PLOTS[store_site]+Vector3(0,0,1.1)
	var door := Vector3(2,0,-2.7)
	if t < 12:
		walk(0,FIELD,destination,(t-4)/8,t)
	else:
		walk(0,destination,FIELD,(t-12)/8,t)
	if t < 20:
		walk(1,door,STALL,t/4,t)
	else:
		walk(1,STALL,door,(t-20)/4,t)
	if t < 12:
		walk(2,GROVE,landing,(t-8)/4,t)
	elif t < 16:
		walk(2,landing,MARKET+Vector3(.4,0,.5),(t-12)/4,t)
	elif t < 20:
		walk(2,MARKET+Vector3(.4,0,.5),landing,(t-16)/4,t)
	else:
		walk(2,landing,GROVE,(t-20)/4,t)
	sack.visible = cargo > 0
	logs_carried.visible = wood > 0
	grain_stack.visible = market_grain > 0
	timber_stack.visible = market_wood > 0
	for rotor in windmill: rotor.rotation.z = t*TAU/8
