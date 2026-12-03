extends Node3D

var east := preload("res://eastbank.gd").new()
var following:=-1
var pointer:=Label3D.new()
signal citizen_clicked(id: int)
signal deed_clicked
const Manor := preload("res://manor.gd")
const EstateArt := preload("res://estate_art.gd")
var deeds: Array[MeshInstance3D] = []
var fruit: MeshInstance3D
var press: MeshInstance3D
var hive_roof: MeshInstance3D
var fair: MeshInstance3D
var elders: Array[Node3D] = []
var estate_season := -1
var terrain_material: ShaderMaterial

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
const Step := preload("res://pedestrian.gd")
var strides: Array[MultiMesh]=[]
var last_walk:=-1.0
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

const Architecture := preload("res://architecture.gd")
const Landscape := preload("res://countryside.gd")
const Villagers := preload("res://villagers.gd")
var library := {}
var homes: Array[Node3D] = []
var reed_market: Node3D
var pick_faces := {}
var wander := preload("res://wander.gd").new()
var evening := preload("res://evening.gd").new()
var landscape := Landscape.new(128)
var route_cache := {}
var structures := []

func attach(parent: Node3D, at: Vector3, mesh: Mesh) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	parent.add_child(piece)
	piece.position = at
	return piece

func building(kind: String, at: Vector3) -> Node3D:
	if kind == "farm":
		var root := preload("res://assets/megakit/AlderFarmhouse.tscn").instantiate()
		add_child(root)
		root.position = at
		attach(root,Vector3.ZERO,Architecture.new().create("farm_trim"))
		return root
	if not library.has(kind):
		library[kind] = Architecture.new().create(kind)
	var result := attach(self,at,library[kind])
	if kind == "market":
		result.add_child(preload("res://assets/megakit/ReedMarket.tscn").instantiate())
	return result

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#d6d5b9")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d5def0")
	env.ambient_light_energy = .66
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-39,-38,0)
	sun.light_color = Color("#ffe4bb")
	sun.light_energy = 1.17
	sun.shadow_enabled = true
	var countryside := attach(self,Vector3.ZERO,landscape.create())
	var earth := ShaderMaterial.new()
	earth.shader = preload("res://landscape_finish.gdshader")
	countryside.material_override = earth
	terrain_material = earth
	deeds.append(attach(self,Manor.ORCHARD,EstateArt.new().orchard()))
	deeds.append(attach(self,Manor.HIVES,EstateArt.new().apiary()))
	press = attach(deeds[0],Vector3(-.2,0,1.54),EstateArt.new().cider_press())
	hive_roof = attach(deeds[1],Vector3.ZERO,EstateArt.new().winter_roof())
	fruit = attach(deeds[0],Vector3.ZERO,EstateArt.new().fruit())
	fair = attach(self,MARKET+Vector3(0,0,1.4),EstateArt.new().bunting())
	for i in 2:
		var elder := group(self,[Manor.ORCHARD,Manor.HIVES][i]+Vector3(1.48,0,.7))
		attach(elder,Vector3.ZERO,Villagers.new().create(i))
		for side in [-1,1]:
			box(elder,Vector3(.1*side,.22,0),Vector3(.13,.41,.13),"#6b5543")
		beam(elder,Vector3(.29,0,.27),Vector3(.27,.67,.16),.045,"#836646")
		elder.rotation.y = .3 if i==0 else -.54
		elders.append(elder)
	for i in HOMES.size():
		var home := building(["farm","merchant","forester"][i],HOMES[i])
		home.position.y = landscape.level(home.position.x,home.position.z) + .075
		homes.append(home)
	building("manor",Vector3(-3.2,landscape.level(-3.2,-5),-5))
	barn = building("barn",Vector3(-8.8,.01,-2.5))
	scaffold = group(self,barn.position)
	for x in [-1,1]:
		for z in [-.8,.8]:
			box(scaffold,Vector3(x,.7,z),Vector3(.15,1.4,.15),TIMBER)
		beam(scaffold,Vector3(x,.3,-.8),Vector3(x,1.3,.8),.13,TIMBER)
	box(scaffold,Vector3(0,1.2,.8),Vector3(2.2,.12,.12),TIMBER)
	for i in PLOTS.size():
		granaries.append(building("granary",PLOTS[i]))
		yards.append(building("yard",PLOTS[i]))
		var mill := building("mill",PLOTS[i])
		var rotor := group(mill,Vector3(0,2.25,1.05))
		for j in 4:
			var blade := group(rotor,Vector3.ZERO)
			blade.rotation.z = j*PI/2
			box(blade,Vector3(0,.74,0),Vector3(.08,1.5,.085),TIMBER)
			for k in 5:
				box(blade,Vector3(.13,.55+.19*k,0),Vector3(.33,.145,.045),"#e2cb98")
		windmill.append(rotor)
		mills.append(mill)
		sites.append(cone(self,PLOTS[i]+Vector3.UP*.1,1.25,1.25,.18,"#ffe083"))
	reed_market = building("market",MARKET-Vector3(0,0,.8))
	var ring := TorusMesh.new()
	ring.inner_radius = 1.74
	ring.outer_radius = 1.83
	marker = shape(self,ring,HOMES[0]+Vector3.UP*.07,"#ffdf88")
	for i in 3:
		var person := group(self,Vector3.ZERO)
		workers.append(person)
		var body:=Villagers.new().walkers(i)
		body.multimesh.instance_count=1
		body.multimesh.set_instance_color(0,Color.WHITE)
		body.multimesh.set_instance_transform(0,Transform3D.IDENTITY)
		strides.append(body.multimesh)
		person.add_child(body)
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
	camera.size = 19.5
	add_child(camera)
	camera.current = true
	add_child(evening)
	var fabric := attach(reed_market,Vector3.ZERO,Architecture.new().create("awning"))
	evening.install(self,env,sun,fabric)
	add_child(east)
	east.setup(self)
	pointer.text="▼"
	pointer.modulate=Color("#ffdd81")
	pointer.font_size=44
	pointer.pixel_size=.006
	pointer.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	pointer.no_depth_test=true
	pointer.hide()
	add_child(pointer)
	aim()

func aim() -> void:
	camera.position = focus + Vector3(sin(yaw)*24,17,cos(yaw)*24)*maxf(1,camera.size/30)
	camera.look_at(focus)

func update_village(index: int, state: Dictionary, project: String, inspected: String) -> void:
	var occupied := [state.granary,state.yard,state.plot,state.barn,state.commission]
	if occupied != structures:
		structures = occupied
		route_cache.clear()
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

func update_estates(s: Dictionary) -> void:
	var season_id := Manor.season(s)
	if estate_season!=season_id:
		estate_season=season_id
		terrain_material.set_shader_parameter("season",season_id)
	press.visible=Manor.has(s,"press") or Manor.has(s,"family_press")
	hive_roof.visible=Manor.has(s,"shelter")
	fruit.visible=season_id in [0,1]
	fair.visible=Manor.has(s,"fair") or Manor.has(s,"private_fair") or Manor.has(s,"supper") or Manor.has(s,"small_supper")
	elders[0].visible="hugh" not in s.manor.dead
	elders[1].visible="lysa" not in s.manor.dead

func stop_following() -> void:
	following=-1
	pointer.hide()

func handle(event: InputEvent) -> void:
	if wander.active: return
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			yaw -= event.relative.x*.012
		elif event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			stop_following()
			var offset: Vector3 = camera.global_basis.x*event.relative.x + Vector3(sin(yaw),0,cos(yaw))*event.relative.y
			focus -= offset*camera.size/450
			focus = focus.clamp(Vector3(-14,0,-35),Vector3(47,0,39))
		aim()
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: camera.size = maxf(8,camera.size-1.6); aim()
			MOUSE_BUTTON_WHEEL_DOWN: camera.size = minf(72,camera.size+1.6); aim()
			MOUSE_BUTTON_LEFT: pick(event.position)

func hit_distance(model: Node3D, origin: Vector3, ray: Vector3) -> float:
	if not model is MeshInstance3D:
		var nearest := INF
		for child in model.find_children("*","MeshInstance3D",true,false):
			if child.mesh: nearest = minf(nearest,hit_distance(child,origin,ray))
		return nearest
	var local_origin := model.to_local(origin)
	var local_ray := model.global_basis.inverse()*ray
	if model.mesh.get_aabb().intersects_ray(local_origin,local_ray) == null: return INF
	if not pick_faces.has(model.mesh): pick_faces[model.mesh] = model.mesh.get_faces()
	var faces: PackedVector3Array = pick_faces[model.mesh]
	var distance := INF
	for i in range(0,faces.size(),3):
		var hit = Geometry3D.ray_intersects_triangle(local_origin,local_ray,faces[i],faces[i+1],faces[i+2])
		if hit != null: distance = minf(distance,origin.distance_to(model.to_global(hit)))
	return distance

func pick(point: Vector2) -> void:
	var origin := camera.project_ray_origin(point)
	var ray := camera.project_ray_normal(point)
	var nearest := INF
	var index := -1
	for i in HOMES.size():
		var distance := hit_distance(homes[i],origin,ray)
		if distance < nearest:
			nearest = distance
			index = i
	for i in workers.size():
		var bounds := AABB(workers[i].position-Vector3(.4,0,.4),Vector3(.8,1.55,.8))
		var hit = bounds.intersects_ray(origin,ray)
		if hit != null and origin.distance_to(hit) < nearest:
			nearest = origin.distance_to(hit)
			index = i
	var market_distance := hit_distance(reed_market,origin,ray)
	if market_distance < nearest:
		nearest = market_distance
		index = 1
	var property := ""
	for building in [barn] + mills + granaries + yards:
		if not building.visible: continue
		var distance := hit_distance(building,origin,ray)
		if distance < nearest:
			nearest = distance
			if building == barn: property = "Barn"
			elif building in mills: property = "Mill"
			elif building in yards: property = "Timber yard"
			else: property = "Granary"
	var citizen := east.pick(origin,ray,nearest)
	if citizen >= 0:
		citizen_clicked.emit(citizen)
		return
	for estate in deeds:
		if hit_distance(estate,origin,ray)<nearest:
			deed_clicked.emit()
			return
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

func solid_walls() -> Array[Rect2]:
	var walls: Array[Rect2] = []
	for i in HOMES.size():
		var extent: Vector2 = [Vector2(1.63,1.05),Vector2(1.20,1.0),Vector2(1.25,.93)][i]
		walls.append(Rect2(Vector2(HOMES[i].x,HOMES[i].z)-extent,extent*2))
	walls.append(Rect2(-12.72,-2.16,3.10,1.87))
	walls.append(Rect2(-.72,-6.62,1.64,1.64))
	walls.append(Rect2(-4.95,-6.4,3.55,2.77))
	walls.append(Rect2(1.57,1.40,2.87,1.55))
	for i in PLOTS.size():
		if i in structures.slice(0,3):
			walls.append(Rect2(PLOTS[i].x-1.23,PLOTS[i].z-.94,2.46,1.88))
	if barn.visible or scaffold.visible: walls.append(Rect2(-10.48,-3.62,3.36,2.24))
	return walls

# Workers take the shortest clear route around solid walls. Roof overhangs
# and stall awnings can be walked under. Reuse routes until construction changes.
func walk_path(a: Vector3,b: Vector3) -> Curve3D:
	var key := [a,b]
	if route_cache.has(key): return route_cache[key]
	var walls := solid_walls()
	var points: Array[Vector2] = [Vector2(a.x,a.z),Vector2(b.x,b.z)]
	for wall in walls:
		var outer := wall.grow(.09)
		points.append_array([outer.position,outer.end,Vector2(outer.end.x,outer.position.y),Vector2(outer.position.x,outer.end.y)])
	var graph := AStar2D.new()
	for i in points.size(): graph.add_point(i,points[i])
	for i in points.size():
		for j in i:
			var clear := true
			for wall in walls:
				# Use the horizontal slab as a box for the engine's segment test.
				var slab := AABB(Vector3(wall.position.x,-1,wall.position.y),Vector3(wall.size.x,2,wall.size.y))
				if slab.intersects_segment(Vector3(points[i].x,0,points[i].y),Vector3(points[j].x,0,points[j].y)) != null:
					clear = false
					break
			if clear: graph.connect_points(i,j)
	var corners: Array=[]
	for pt in graph.get_point_path(0,1): corners.append(Vector3(pt.x,0,pt.y))
	if corners.size()<2: corners=[a,b]
	var path:=Step.route(corners,.18)
	route_cache[key] = path
	return path

func walk(i: int, a: Vector3, b: Vector3, progress: float, t: float) -> void:
	var actor := workers[i]
	var path := walk_path(a,b)
	var length_:=path.get_baked_length()
	# A short delivery occupies part of the allotted interval, leaving
	# time at each end for loading and unloading.
	var distance_:=Step.distance_along((progress-.5)*2.25+.5,length_)
	actor.position=path.sample_baked(distance_)
	actor.position.y=maxf(.03,landscape.level(actor.position.x,actor.position.z)+.10)
	var heading:=Step.heading(path,distance_)
	actor.rotation.y=rotate_toward(actor.rotation.y,heading,fposmod(t-last_walk,24)*28.0)
	var carrying:=(i==0 and sack.visible) or (i==2 and logs_carried.visible)
	strides[i].set_instance_custom_data(0,Step.pose(i,t,distance_,length_,1.0,carrying))

func show_routines(t: float, cargo: int, wood: int, market_grain: int, market_wood: int, store_site: int, yard_site: int) -> void:
	sack.visible = cargo > 0
	logs_carried.visible = wood > 0
	var landing := Vector3(8.7,0,3.8)
	if yard_site >= 0: landing = PLOTS[yard_site] + Vector3(0,0,1.2)
	var destination: Vector3 = MARKET if store_site < 0 else PLOTS[store_site]+Vector3(0,0,1.1)
	var door := Vector3(2,0,-2.7)
	var kitchen_door := Vector3(-6,0,2.26)
	if t < 2:
		walk(0,kitchen_door,FIELD,t/2,t)
	elif t < 12:
		walk(0,FIELD,destination,(t-4)/8,t)
	elif t < 20:
		walk(0,destination,FIELD,(t-12)/8,t)
	else:
		walk(0,FIELD,kitchen_door,(t-20)/2,t)
	if t < 20.7:
		walk(1,door,STALL,t/4,t)
	else:
		walk(1,STALL,door,(t-20.7)/3.3,t)
	if t < 12:
		walk(2,GROVE,landing,(t-8)/4,t)
	elif t < 16:
		walk(2,landing,MARKET+Vector3(.4,0,.5),(t-12)/4,t)
	elif t < 20:
		walk(2,MARKET+Vector3(.4,0,.5),landing,(t-16)/4,t)
	else:
		walk(2,landing,GROVE,(t-20)/4,t)
	last_walk=t
	grain_stack.visible = market_grain > 0
	timber_stack.visible = market_wood > 0
	for rotor in windmill: rotor.rotation.z = t*TAU/8
	evening.set_hour(t)
