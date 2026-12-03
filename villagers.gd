extends "res://craft.gd"

var parts:=PackedVector2Array()

func tag(piece: int,side:=0) -> void:
	while parts.size()<vertices.size():
		parts.append(Vector2(piece,side))

func create(i: int) -> ArrayMesh:
	var coat: String = ["#577286","#9a5047","#536f55"][i]
	var skin: String = ["#c59167","#c69576","#b17e60"][i]
	var body := Vector3.ZERO
	turned(body,[Vector2(.23,.36),Vector2(.26,.46),Vector2(.17,.65),Vector2(.24,.81),Vector2(.21,.91),Vector2(.12,.95)],9,coat,.72)
	turned(body,[Vector2(.19,.62),Vector2(.19,.68)],9,"#694d37",.8)
	tag(0)
	for side in [-1,1]:
		var shoulder := Vector3(side*.2,.87,0)
		var elbow := Vector3(side*.31,.68,.035)
		var hand := Vector3(side*.29,.61,.15)
		beam(shoulder,elbow,.15,.15,coat)
		beam(elbow,hand,.105,.10,skin)
		turned(hand,[Vector2(.046,-.06),Vector2(.074,0),Vector2(.05,.06)],7,skin)
		tag(1,side)
	turned(Vector3(0,.92,0),[Vector2(.10,0),Vector2(.14,.06),Vector2(.181,.15),Vector2(.169,.28),Vector2(.115,.34)],9,skin,.93)
	block(0,1.08,.157,.067,.083,.061,skin)
	for side in [-1,1]: block(side*.076,1.12,.146,.032,.019,.018,"#483b34")
	match i:
		0:
			turned(Vector3(0,1.19,0),[Vector2(.29,0),Vector2(.30,.03),Vector2(.15,.06),Vector2(.12,.19),Vector2(.07,.21)],12,"#c6a567",.95,.04)
			turned(Vector3(0,.94,.06),[Vector2(.07,0),Vector2(.13,.05),Vector2(.14,.12)],8,"#805e47",.74)
		1:
			turned(Vector3(0,1.19,-.02),[Vector2(.17,-.05),Vector2(.19,.035),Vector2(.13,.12),Vector2(.04,.14)],10,"#e7d5ac")
			tag(2)
			tint("#e9d1a1")
			quad(Vector3(-.14,.77,.15),Vector3(-.17,.40,.2),Vector3(.17,.40,.2),Vector3(.14,.77,.15))
		2:
			turned(Vector3(0,1.16,-.03),[Vector2(.16,0),Vector2(.19,.10),Vector2(.13,.17),Vector2(.05,.20)],8,"#7f5240")
			turned(Vector3(0,1.04,-.17),[Vector2(.075,-.12),Vector2(.12,0),Vector2(.06,.1)],8,"#78503d")
			tag(2)
			beam(Vector3(-.16,.85,.13),Vector3(.16,.61,.14),.073,.04,"#b39563")
	tag(2 if i==0 else 0)
	return mesh()

static var walking_material: ShaderMaterial

func walkers(i: int) -> MultiMeshInstance3D:
	create(i)
	for side in [-1,1]:
		var foot:=Vector3(side*.108,0,0)
		turned(foot,[Vector2(.068,.276),Vector2(.09,.415),Vector2(.088,.52)],7,"#645443")
		tag(3,side)
		turned(foot,[Vector2(.057,.062),Vector2(.069,.19),Vector2(.076,.24),Vector2(.067,.31)],7,"#594638")
		turned(foot,[Vector2(.079,.203),Vector2(.081,.238)],7,"#846646")
		tag(4,side)
		turned(foot+Vector3(0,0,.036),[Vector2(.071,.004),Vector2(.077,.036),Vector2(.071,.074),Vector2(.046,.10)],8,"#473529",1.64)
		tag(5,side)
	var arrays:=mesh().surface_get_arrays(0)
	arrays[Mesh.ARRAY_TEX_UV]=parts
	var body:=ArrayMesh.new()
	body.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	if not walking_material:
		walking_material=ShaderMaterial.new()
		walking_material.shader=preload("res://stride.gdshader")
	body.surface_set_material(0,walking_material)
	var batch:=MultiMeshInstance3D.new()
	batch.multimesh=MultiMesh.new()
	batch.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	batch.multimesh.use_custom_data=true
	batch.multimesh.use_colors=true
	batch.multimesh.mesh=body
	batch.extra_cull_margin=.4
	return batch
