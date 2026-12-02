extends RefCounted
## A small modeller for flat-shaded, vertex-painted village assets.
## Each finished object uses one draw surface, including its little fittings.
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var rng := RandomNumberGenerator.new()
var paint := Color.WHITE
var palette := {}
static var finish: StandardMaterial3D

func _init(seed_value := 27) -> void:
	rng.seed = seed_value

func tint(hex: String, variation := .0) -> void:
	if not palette.has(hex): palette[hex] = Color(hex) if RenderingServer.get_current_rendering_method() == "gl_compatibility" else Color(hex).srgb_to_linear()
	paint = palette[hex] * (1.0 + rng.randf_range(-variation,variation))
	paint.a = 1

func tri(a: Vector3,b: Vector3,c: Vector3) -> void:
	var normal := (b-a).cross(c-a).normalized()
	# Godot presents clockwise triangles to the camera.
	vertices.append_array([a,c,b])
	normals.append_array([normal,normal,normal])
	colors.append_array([paint,paint,paint])

func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	tri(a,b,c)
	tri(a,c,d)

func beam(a: Vector3,b: Vector3,w: float,depth: float,hex: String) -> void:
	var axis := (b-a).normalized()
	var side := Vector3.RIGHT if absf(axis.y)>.99 else axis.cross(Vector3.UP).normalized()
	var front := side.cross(axis).normalized()
	var ring := [side*w*.5+front*depth*.5,-side*w*.5+front*depth*.5,-side*w*.5-front*depth*.5,side*w*.5-front*depth*.5]
	for i in 4:
		var j := (i+1)%4
		tint(hex,.035)
		quad(a+ring[i],b+ring[i],b+ring[j],a+ring[j])
	quad(b+ring[3],b+ring[2],b+ring[1],b+ring[0])
	quad(a+ring[0],a+ring[1],a+ring[2],a+ring[3])

func block(x: float,y: float,z: float,w: float,h: float,d: float,hex: String) -> void:
	beam(Vector3(x,y-h*.5,z),Vector3(x,y+h*.5,z),w,d,hex)

# Ring profiles let a pot, thatched cap, smock, face or tree crown bulge and taper.
func turned(at: Vector3, profile: Array, n: int, hex: String, squash := 1.0, rough := .0) -> void:
	var rings := []
	for level: Vector2 in profile:
		var ring := PackedVector3Array()
		for i in n:
			var angle := TAU*i/n
			var radius := level.x*(1+rng.randf_range(-rough,rough))
			ring.append(at+Vector3(cos(angle)*radius,level.y,sin(angle)*radius*squash))
		rings.append(ring)
	for row in range(rings.size()-1):
		for i in n:
			var j := (i+1)%n
			tint(hex,.07)
			quad(rings[row][i],rings[row+1][i],rings[row+1][j],rings[row][j])
	for i in range(1,n-1):
		tri(rings.back()[0],rings.back()[i+1],rings.back()[i])
		tri(rings[0][0],rings[0][i],rings[0][i+1])

func mesh() -> ArrayMesh:
	if not finish:
		finish = StandardMaterial3D.new()
		finish.vertex_color_use_as_albedo = true
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		finish.roughness = 1
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	result.surface_set_material(0,finish)
	return result
