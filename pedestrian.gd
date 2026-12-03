extends RefCounted

# Straight approaches joined by quadratic arcs. Tight corners in the old
# village use a smaller radius to stay inside the route's wall clearance.
static func route(raw: Array,radius: float) -> Curve3D:
	var points: Array[Vector3]=[]
	for p in raw:
		if points.is_empty() or points.back().distance_to(p)>.02:points.append(p)
	var path:=Curve3D.new()
	path.bake_interval=.09
	path.add_point(points[0])
	for i in range(1,points.size()-1):
		var corner:=points[i]
		var trim:=minf(radius,.42*minf(corner.distance_to(points[i-1]),corner.distance_to(points[i+1])))
		var entry:=corner.move_toward(points[i-1],trim)
		var exit:=corner.move_toward(points[i+1],trim)
		path.add_point(entry,Vector3.ZERO,(corner-entry)*.667)
		path.add_point(exit,(corner-exit)*.667,Vector3.ZERO)
	if points.size()>1:path.add_point(points.back())
	return path

static func distance_along(progress: float,length_: float) -> float:
	var t:=clampf(progress,0,1)
	var ramp:=minf(.22,1.0/maxf(length_,1))
	if t<ramp:return length_*t*t/(2*ramp*(1-ramp))
	if t>1-ramp:return length_*(1-(1-t)*(1-t)/(2*ramp*(1-ramp)))
	return length_*(t-ramp*.5)/(1-ramp)

static func heading(path: Curve3D,distance_: float) -> float:
	var direction:=path.sample_baked(minf(path.get_baked_length(),distance_+.31))-path.sample_baked(maxf(0,distance_-.22))
	return atan2(direction.x,direction.z)

static func pose(id: int,t: float,distance_: float,length_: float,height: float,carrying:=false) -> Color:
	var phase:=fposmod(distance_/(.82*height)+id*.38197,1)
	var motion:=smoothstep(0,.25*height,minf(distance_,length_-distance_))
	var clock:=fposmod(t*(16+id%9)/24.0+id*.529,1)
	return Color(phase,motion,clock,1 if carrying else 0)
