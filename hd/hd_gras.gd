extends Node3D
## Echt gras: sprieten op elk stuk grasveld rond de speler. De vlakken komen uit de grond van de wereld zelf, dus gras groeit nooit op straat.
const V := 4.0; const PER := 760      # pollen per vakje, dichtbij
var g; var vlak := {}; var vak := {}; var rij: Array = []; var straal := 26.0; var dicht := 1.0; var nu := Vector2i(99999, 0); var stof: ShaderMaterial; static var pol: ArrayMesh; var meshen := {}
func start(w) -> void:
	g = w; stof = ShaderMaterial.new(); stof.shader = load("res://hd/shaders/hd_gras.gdshader")
	if pol == null: pol = _pol()
static func _pol() -> ArrayMesh:
	## zestien sprieten, elk een smalle driehoek met een knik
	var r := RandomNumberGenerator.new(); r.seed = 12; var P := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array()
	for i in 16:
		var a := r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var x := Vector3(-d.z, 0, d.x); var p := Vector3(r.randf_range(-.11, .11), 0, r.randf_range(-.11, .11)); var h := r.randf_range(.55, 1.0); var w := r.randf_range(.0036, .0066); var b := r.randf_range(.04, .30) * h; var z := r.randf(); var k := P.size()
		for q in [[p - x * w, 0.0], [p + x * w, 0.0], [p - x * w * .8 + d * b * .28 + Vector3(0, h * .55, 0), .55], [p + x * w * .8 + d * b * .28 + Vector3(0, h * .55, 0), .55], [p + d * b + Vector3(0, h * .93, 0), 1.0]]: P.append(q[0]); N.append((d * -.5 + Vector3(0, .8, 0)).normalized()); C.append(Color(q[1], z, 0))
		I.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2, k + 2, k + 3, k + 4])
	var m := ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[0] = P; ar[1] = N; ar[Mesh.ARRAY_COLOR] = C; ar[Mesh.ARRAY_INDEX] = I; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
func grond(n: MeshInstance3D) -> void:
	## alle driehoeken "gras" van dit stuk wereld in een rooster zetten
	var m: Mesh = n.mesh
	if not m is ArrayMesh: return
	if not meshen.has(m):
		var l: Array = []
		for i in m.get_surface_count():
			if m.surface_get_name(i) != "gras": continue
			var ar: Array = m.surface_get_arrays(i); var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; var ps: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
			for q in range(0, ix.size(), 3): l.append([ps[ix[q]], ps[ix[q + 1]], ps[ix[q + 2]]])
		meshen[m] = l
	var t: Transform3D = n.global_transform; var id := n.get_instance_id(); var van: Array = []
	for q in meshen[m]:
		var a: Vector3 = t * q[0]; var b: Vector3 = t * q[1]; var c: Vector3 = t * q[2]; var mn := a.min(b).min(c); var mx := a.max(b).max(c); var tri := [Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z), a.y, b.y, c.y]
		if absf((tri[1] - tri[0]).cross(tri[2] - tri[0])) < .02: continue
		for x in range(floori(mn.x / V), floori(mx.x / V) + 1): for z in range(floori(mn.z / V), floori(mx.z / V) + 1):
			var k := Vector2i(x, z)
			if not Geometry2D.point_is_inside_triangle((Vector2(k) + Vector2(.5, .5)) * V, tri[0], tri[1], tri[2]) and not _raakt(k, tri): continue
			if not vlak.has(k): vlak[k] = {}
			if not vlak[k].has(id): vlak[k][id] = []; van.append(k)
			vlak[k][id].append(tri)
	if van.size(): n.tree_exiting.connect(func():
		for k in van: if vlak.has(k): vlak[k].erase(id))
	nu = Vector2i(99999, 0)
static func _raakt(k: Vector2i, t: Array) -> bool:
	var h := [Vector2(k) * V, Vector2(k + Vector2i(1, 0)) * V, Vector2(k + Vector2i(1, 1)) * V, Vector2(k + Vector2i(0, 1)) * V]
	for q in 3:
		if Rect2(h[0], Vector2(V, V)).has_point(t[q]): return true
		for e in 4: if Geometry2D.segment_intersects_segment(t[q], t[(q + 1) % 3], h[e], h[(e + 1) % 4]) != null: return true
	for q in h: if Geometry2D.point_is_inside_triangle(q, t[0], t[1], t[2]): return true
	return false
func leeg() -> void: for k in vak: if vak[k]: vak[k].queue_free()
func opnieuw() -> void: leeg(); vak.clear(); rij.clear(); nu = Vector2i(99999, 0)
func tik(p: Vector3, tempo := 1) -> void:
	stof.set_shader_parameter("voet", Vector4(p.x, p.y, p.z, straal)); var c := Vector2i(floori(p.x / V), floori(p.z / V)); var R := ceili(straal / V)
	if c != nu and dicht > 0.0:
		nu = c; rij.clear()
		for k in vak.keys(): if (Vector2(k) - Vector2(c)).length() > R + 1.5: if vak[k]: vak[k].queue_free(); vak.erase(k)
		for d in range(0, R + 1): for x in range(-d, d + 1): for z in range(-d, d + 1): if maxi(absi(x), absi(z)) == d and Vector2(x, z).length() <= R + .5 and not vak.has(c + Vector2i(x, z)) and vlak.has(c + Vector2i(x, z)): rij.append(c + Vector2i(x, z))
		for k in vak: if vak[k]: _uitdun(k, p)
	for i in tempo: if rij.size(): _vul(rij.pop_front(), p)
func _uitdun(k: Vector2i, p: Vector3) -> void:
	## verderop minder pollen, maar wel bredere: het veld blijft dicht
	var d := ((Vector2(k) + Vector2(.5, .5)) * V).distance_to(Vector2(p.x, p.z)); var m: MultiMesh = vak[k].multimesh; m.visible_instance_count = int(m.instance_count * lerpf(1.0, .20, smoothstep(5.0, straal, d)))
func _vul(k: Vector2i, p: Vector3) -> void:
	vak[k] = null; var tri: Array = []
	for i in vlak.get(k, {}): tri.append_array(vlak[k][i])
	if tri.is_empty(): return
	var q := RandomNumberGenerator.new(); q.seed = hash(k); var o := Vector2(k) * V; var b := PackedFloat32Array(); var so: String = g.Wereld.soort(roundi((o.x + 2.0) / g.Wereld.CX), roundi((o.y + 2.0) / g.Wereld.CZ)); var lang := 2.6 if so in ["polder", "laan"] else 1.0; var n := 0
	for i in int(PER * dicht):
		var x := q.randf() * V; var z := q.randf() * V; var pt := o + Vector2(x, z)
		for t in tri:
			var v0: Vector2 = t[1] - t[0]; var v1: Vector2 = t[2] - t[0]; var v2: Vector2 = pt - t[0]; var dn := v0.cross(v1); var u := v2.cross(v1) / dn; var w := v0.cross(v2) / dn
			if u < 0.0 or w < 0.0 or u + w > 1.0: continue
			var y: float = t[3] + (t[4] - t[3]) * u + (t[5] - t[3]) * w
			if y < -1.2: break
			var a := q.randf() * TAU; var s := q.randf_range(.8, 1.25); var h := q.randf_range(.06, .125) * lang * (1.0 + .7 * sin(pt.x * .9 + sin(pt.y * .7) * 2.0) * sin(pt.y * 1.1)); var ca := cos(a) * s; var sa := sin(a) * s
			b.append_array([ca, 0, sa, x, 0, h, 0, y, -sa, 0, ca, z]); n += 1; break
	if n == 0: return
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = pol; m.instance_count = n; m.buffer = b; var x := MultiMeshInstance3D.new(); x.multimesh = m; x.position = Vector3(o.x, 0, o.y); x.material_override = stof; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; x.extra_cull_margin = .4; add_child(x); vak[k] = x; _uitdun(k, p)
