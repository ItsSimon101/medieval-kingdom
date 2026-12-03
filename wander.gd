extends RefCounted

var position := Vector3.ZERO
var heading := 0.0
var pitch := 0.0
var stride := 0.0
var active := false
var visited := false

func enter(h) -> void:
	active = true
	if not visited:
		position = Vector3(-9.85,0,4.85)
		heading = -1.11
		pitch = -.025
		visited = true
	stride = 0
	h.camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	h.camera.fov = 64
	h.marker.hide()
	update_camera(h)

func leave(h) -> void:
	active = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	h.camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	h.marker.show()
	h.aim()

func look(delta: Vector2) -> void:
	heading -= delta.x*.0024
	pitch = clampf(pitch-delta.y*.0022,-.92,.94)

func passable(h,p: Vector3,walls: Array[Rect2]) -> bool:
	if p.x < -17 or p.x > 49 or p.z < -35 or p.z > 39: return false
	if p.x < 16 and (p.z < -8 or p.z > 10.2): return false
	if h.east.near_house(p): return false
	var channel := absf(p.x-h.landscape.river(p.z))
	if channel<1.88 and absf(p.z)>.43: return false
	for wall in walls:
		if wall.grow(.12).has_point(Vector2(p.x,p.z)): return false
	return true

func move_by(h, motion: Vector3) -> void:
	var walls: Array[Rect2] = h.solid_walls()
	var steps := maxi(1,ceili(motion.length()/.12))
	var step := motion/steps
	for i in steps:
		var next := position+Vector3(step.x,0,0)
		if passable(h,next,walls): position.x = next.x
		next = position+Vector3(0,0,step.z)
		if passable(h,next,walls): position.z = next.z
	update_camera(h)

func tick(h,delta: float) -> void:
	if not active: return
	var turn := float(Input.is_physical_key_pressed(KEY_LEFT))-float(Input.is_physical_key_pressed(KEY_RIGHT))
	heading += turn*delta*1.65
	var forward := float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))-float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))
	var side := float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
	var motion := Vector3(side,0,-forward).normalized().rotated(Vector3.UP,heading)*minf(delta,.12)*2.65
	if motion.length_squared()>0:
		stride += motion.length()*5
		move_by(h,motion)
	else: update_camera(h)

func update_camera(h) -> void:
	var height: float = h.landscape.level(position.x,position.z)
	var bx: float = position.x-h.landscape.river(0)
	if absf(position.z)<.60 and absf(bx)<3.05:
		height = .18+.41*sin(PI*clampf((bx+2.85)/5.7,0,1))
	h.camera.position = Vector3(position.x,height+1.48+sin(stride)*.018,position.z)
	h.camera.rotation = Vector3(pitch,heading,0)
