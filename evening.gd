extends Node3D
## Nightfall on the lane. The village clock drives the lamps and closing stall.
var sky_paint := ShaderMaterial.new()
var water_paint := ShaderMaterial.new()
var sky_env: Environment
var sun: DirectionalLight3D
var lights: Array[OmniLight3D] = []
var lanterns: Array[StandardMaterial3D] = []
var kitchen: Array[StandardMaterial3D] = []
var canopy: Node3D
var crate: Node3D
var hearth_smoke := GPUParticles3D.new()
var knocks := AudioStreamPlayer3D.new()
var brook := AudioStreamPlayer3D.new()
var last_hour := -1.0

func install(h, env: Environment, light: DirectionalLight3D, cloth: Node3D) -> void:
	sky_env = env
	sun = light
	canopy = cloth
	sky_paint.shader = preload("res://evening_sky.gdshader")
	var sky := Sky.new()
	sky.sky_material = sky_paint
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.fog_enabled = true
	env.fog_density = .009
	env.fog_sky_affect = 0.0
	env.fog_light_color = Color("#b7ad9e")
	env.fog_light_energy = .83
	# A curved sheet follows the actual watercourse between its two sloping banks.
	var strip := SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-150,150):
		var a := Vector3(h.landscape.river(z)-1.44,-.375,z)
		var b := Vector3(h.landscape.river(z)+1.4,-.375,z)
		var c := Vector3(h.landscape.river(z+1)+1.4,-.375,z+1)
		var d := Vector3(h.landscape.river(z+1)-1.44,-.375,z+1)
		for p in [a,b,c,a,c,d]: strip.add_vertex(p)
	water_paint.shader = preload("res://stream.gdshader")
	var water := MeshInstance3D.new()
	water.mesh = strip.commit()
	water.material_override = water_paint
	add_child(water)
	for child in h.homes[0].find_children("*","MeshInstance3D",true,false):
		for i in child.mesh.get_surface_count():
			var original: Material = child.mesh.surface_get_material(i)
			if original is StandardMaterial3D and "WindowGlass" in original.resource_name:
				var glass: StandardMaterial3D = original.duplicate()
				glass.emission_enabled = true
				glass.emission = Color("#ffb05a")
				child.set_surface_override_material(i,glass)
				kitchen.append(glass)
	for p in [Vector3(-6.43,1.15,1.98),Vector3(1.76,1.66,2.82),Vector3(3.62,1.32,-3.04),Vector3(7.5,1.05,2.92)]:
		var lamp := OmniLight3D.new()
		add_child(lamp)
		lamp.position = p
		lamp.light_color = Color("#ffb567")
		lamp.omni_range = 3.3
		lights.append(lamp)
		var shade := StandardMaterial3D.new()
		shade.albedo_color = Color("#e8bf83")
		shade.emission_enabled = true
		shade.emission = Color("#ffc276")
		lanterns.append(shade)
		var bulb = h.box(self,p,Vector3(.099,.16,.099),"#d5a26c")
		bulb.material_override = shade
		h.box(self,p+Vector3.UP*.10,Vector3(.16,.04,.16),"#594537")
		h.box(self,p-Vector3.UP*.10,Vector3(.14,.035,.14),"#594537")
		h.beam(self,p+Vector3.UP*.12,p+Vector3(0,.27,-.14),.025,"#503f32")
	crate = preload("res://assets/megakit/Prop_Crate.glb").instantiate()
	add_child(crate)
	crate.scale = Vector3.ONE*.43
	# A soft column marks the Alder hearth even above the rooftops.
	add_child(hearth_smoke)
	hearth_smoke.position = Vector3(-6.68,2.95,.83)
	hearth_smoke.amount = 18
	hearth_smoke.lifetime = 3.8
	hearth_smoke.preprocess = 2.5
	var drift := ParticleProcessMaterial.new()
	drift.direction = Vector3(.35,1,0)
	drift.spread = 12
	drift.initial_velocity_min = .32
	drift.initial_velocity_max = .45
	drift.gravity = Vector3(.064,.055,.012)
	var puff := QuadMesh.new()
	puff.size = Vector2(.64,.64)
	var smoke_material := ShaderMaterial.new()
	smoke_material.shader = preload("res://hearth.gdshader")
	puff.material = smoke_material
	hearth_smoke.draw_pass_1 = puff
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0,.16,.57,1])
	gradient.colors = PackedColorArray([Color(1,1,1,0),Color(1,1,1,.54),Color(1,1,1,.36),Color(1,1,1,0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = gradient
	drift.color_ramp = ramp
	hearth_smoke.process_material = drift
	add_child(knocks)
	knocks.position = h.STALL
	knocks.stream = sound(false)
	knocks.unit_size = 2.4
	knocks.volume_db = -10
	add_child(brook)
	brook.position = Vector3(h.landscape.river(0),0,0)
	brook.stream = sound(true)
	brook.unit_size = 3.8
	brook.volume_db = -12
	brook.play()

func sound(water: bool) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	var rate := 16000
	var count := rate*4 if water else 3200
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4201
	var low := 0.0
	var slow := 0.0
	for i in count:
		var t := float(i)/rate
		var white := rng.randf_range(-1,1)
		low = lerpf(low,white,.16)
		slow = lerpf(slow,low,.028)
		var sample_value := (low-slow)*(.55+.16*sin(TAU*t*.75)) + .014*sin(TAU*t*660+3*sin(t*TAU*1.5))
		if not water:
			sample_value = exp(-t*47)*(.37*sin(TAU*192*t)+.21*sin(TAU*324*t)+white*.27)
		var fade := minf(1,minf(i,count-1-i)/80.0)
		bytes.encode_s16(i*2,roundi(clampf(sample_value*fade,-1,1)*32766))
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = rate
	clip.data = bytes
	if water:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = count
	return clip

func set_hour(t: float) -> void:
	var twilight := maxf(smoothstep(12,21,t),1-smoothstep(0,3,t))
	sky_env.ambient_light_color = Color("#d9e2e8").lerp(Color("#b3bdd3"),twilight)
	sky_env.ambient_light_energy = lerpf(.67,.47,twilight)
	sun.rotation_degrees = Vector3(lerpf(-51,-13,twilight),-66,0)
	sun.light_energy = lerpf(.90,.53,twilight)
	sun.light_color = Color("#ffedd2").lerp(Color("#ffc38a"),twilight)
	sky_paint.set_shader_parameter("dusk",twilight)
	water_paint.set_shader_parameter("dusk",twilight)
	for i in lights.size():
		var on := smoothstep(.47+i*.065,.69+i*.065,twilight)
		lights[i].light_energy = on*.64
		lanterns[i].emission_energy_multiplier = on*2.4
	hearth_smoke.emitting = twilight>.3
	for glass in kitchen: glass.emission_energy_multiplier = smoothstep(.5,.75,twilight)*.78
	var fold := maxf(1-smoothstep(1,4,t),smoothstep(19.2,21.5,t))
	canopy.scale.z = lerpf(1,.13,fold)
	canopy.position.z = -.83*(1-canopy.scale.z)
	var packing := smoothstep(19.2,19.75,t)
	crate.position = Vector3(3.6,.04+.46*packing+.24*sin(packing*PI),3.42-.57*packing)
	if last_hour >=19.1 and last_hour<19.75 and t>=19.75 and t<20.1: knocks.play()
	last_hour = t

func _exit_tree() -> void:
	brook.stop()
	knocks.stop()
