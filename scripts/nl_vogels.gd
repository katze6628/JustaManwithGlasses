extends Node3D
## Duiven en kauwen op straat. Ze pikken, lopen, en gaan de lucht in als er iemand, een auto of een knal te dichtbij komt.
const Wereld := preload("res://scripts/nl_wereld.gd"); const N := 9
var g; var spel; var zwermen: Array = []; var t := 0.0; var klok := 0.0; static var _m: ArrayMesh
func start(m, s) -> void: g = m; spel = s
static func mesh() -> ArrayMesh:
	if _m: return _m
	var P: Array = []; var Nn: Array = []; var C: Array = []; var I: Array = []      # gewone lijsten: ingepakte worden in een lambda gekopieerd
	var bol := func(p: Vector3, sch: Vector3, dr: float, kl: Color, seg: int) -> void:
		var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = seg; s.rings = maxi(3, seg / 2); var a := s.get_mesh_arrays(); var o := P.size(); var b := Basis(Vector3.RIGHT, dr)
		for i in a[0].size(): P.append(p + b * (a[0][i] * sch)); Nn.append((b * (a[1][i] / sch)).normalized()); C.append(kl)
		for i in a[Mesh.ARRAY_INDEX]: I.append(o + i)
	var gr := Color(.24, .27, .32, 0); bol.call(Vector3(0, .092, .012), Vector3(.052, .050, .105), .22, gr, 12)
	bol.call(Vector3(0, .112, -.060), Vector3(.034, .046, .038), -.35, Color(.06, .17, .11, 0), 10)      # glanzende hals
	bol.call(Vector3(0, .085, .135), Vector3(.026, .008, .062), .12, Color(.13, .14, .17, .9), 8)
	for s in [-1.0, 1.0]:
		bol.call(Vector3(s * .044, .098, .035), Vector3(.012, .034, .098), .24, Color(.33, .36, .41, 0), 10)      # dichte vleugel
		bol.call(Vector3(s * .053, .092, .075), Vector3(.006, .022, .012), .5, Color(.03, .03, .04, 0), 6)
		bol.call(Vector3(s * .022, .024, .004), Vector3(.0045, .028, .0045), 0.0, Color(.42, .10, .09, 0), 6); bol.call(Vector3(s * .022, .004, -.010), Vector3(.011, .003, .021), 0.0, Color(.42, .10, .09, 0), 6)
		bol.call(Vector3(s * .0205, .163, -.083), Vector3(.0045, .0055, .0055), 0.0, Color(.55, .16, .02, .3), 6)
		# open vleugel
		var o := P.size()
		for q in [[.03, -.050], [.03, .060], [.12, -.075], [.12, .075], [.21, -.060], [.21, .070], [.29, .010], [.29, .045]]: P.append(Vector3(s * q[0], .115, q[1])); Nn.append(Vector3.UP); C.append(Color(.27, .30, .35, .6) if q[0] < .2 else Color(.09, .10, .12, .6))
		for i in 3: I.append_array([o + i * 2, o + i * 2 + 1, o + i * 2 + 2, o + i * 2 + 1, o + i * 2 + 3, o + i * 2 + 2])
	bol.call(Vector3(0, .160, -.080), Vector3(.0215, .022, .026), 0.0, Color(.15, .18, .23, .3), 10); bol.call(Vector3(0, .155, -.112), Vector3(.005, .005, .015), -.2, Color(.08, .07, .07, .3), 6)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = PackedVector3Array(P); A[Mesh.ARRAY_NORMAL] = PackedVector3Array(Nn); A[Mesh.ARRAY_COLOR] = PackedColorArray(C); A[Mesh.ARRAY_INDEX] = PackedInt32Array(I)
	_m = ArrayMesh.new(); _m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/vogel.gdshader"); _m.surface_set_material(0, ma); _m.custom_aabb = AABB(Vector3(-.4, -.2, -.4), Vector3(.8, .8, .8)); return _m
func _jp() -> Vector2: return g.verkeer.rijdt.midden() if g.verkeer.rijdt else Vector2(g.jebbe.position.x, g.jebbe.position.z)
func _plek(bij: Vector2, a: float, b: float, zicht := Vector3.INF) -> Vector2:
	## open plek op de grond, niet midden op de rijbaan
	for i in 6:
		var p := bij + Vector2.from_angle(randf() * TAU) * randf_range(a, b); var q := Vector3(p.x, 0, p.y)
		if not g.wereld.vakken.has(Vector2i(roundi(p.x / 60.0), roundi(p.y / 120.0))) or Wereld.hoogte(q) < g.buurt.NAT or g.wereld.duw_stil(q, .8).distance_to(q) > .01: continue
		if zicht != Vector3.INF and g.wereld.straal(zicht + Vector3(0, 3.2, 0), q + Vector3(0, 3.2, 0)) < .99: continue
		if g.verkeer.wagens.any(func(w): return w.midden().distance_to(p) < 5.0) or p.distance_to(_jp()) < 9.0: continue
		return p
	return Vector2.INF
func _nieuw() -> void:
	var p := _plek(_jp(), 16.0, 42.0); if p == Vector2.INF: return
	var mi := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = mesh(); var n := 3 + randi() % (N - 3); mm.instance_count = n; for i in n: mm.set_instance_color(i, Color.WHITE)
	mi.multimesh = mm; mi.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 40, 120)); add_child(mi); mi.top_level = true; mi.global_position = Vector3(p.x, 0, p.y)
	var z := {"mi": mi, "p": p, "v": [], "o": p, "rust": 0.0, "kauw": randf() < .3}; var ri := Vector2.from_angle(randf() * TAU); var ver_ := p + ri * randf_range(55.0, 80.0)      # komen aanvliegen, verschijnen niet uit het niets
	for i in n: var q := _bij(p); z.v.append({"p": Vector3(ver_.x + randf_range(-5, 5), randf_range(17, 22), ver_.y + randf_range(-5, 5)), "yaw": 0.0, "st": 1, "a": Vector3.ZERO, "b": Vector3(q.x, Wereld.hoogte(Vector3(q.x, 0, q.y)), q.y), "s": -randf() * .25, "duur": randf_range(6.0, 7.5), "h": 0.0, "t": 0.0, "pik": 0.0, "f": randf(), "naar": q, "vl": 1.0}); z.v[i].a = z.v[i].p
	zwermen.append(z)
func _bij(p: Vector2) -> Vector2:
	var q := p + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * 2.2; var u: Vector3 = g.wereld.duw_stil(Vector3(q.x, 0, q.y), .15); return Vector2(u.x, u.z)
func schrik(p: Vector2, r_: float) -> void:
	for z in zwermen: if z.p.distance_to(p) < r_: _op(z, p)
func _op(z: Dictionary, van: Vector2) -> void:
	if z.rust > klok or z.v.all(func(q): return q.st == 1): return
	z.rust = klok + 2.5; var p := Vector2.INF
	for i in 3: p = _plek(z.p + (z.p - van).normalized() * 18.0, 10.0, 34.0, Vector3(z.p.x, 0, z.p.y)); if p != Vector2.INF: break
	if p == Vector2.INF or randf() < .15: p = z.p + (z.p - van).normalized() * 70.0; z["weg"] = true
	if z.p.distance_to(_jp()) < 45.0: g.sfx.speel("vlucht", Vector3(z.p.x, 1, z.p.y), 2, randf_range(.9, 1.1))
	for q in z.v:
		if q.st == 1 and q.s > .1: continue
		var e := _bij(p); q.st = 1; q.a = q.p; q.b = Vector3(e.x, 24.0 if z.has("weg") else Wereld.hoogte(Vector3(e.x, 0, e.y)), e.y); q.s = -randf() * .06; q.duur = q.a.distance_to(q.b) / randf_range(8.0, 10.5) + .8; q.h = randf_range(3.5, 6.0)
	z.p = p
func na(dt: float) -> void:
	klok += dt; t -= dt
	if t <= 0.0:
		t = .2; var jp := _jp(); var dag: bool = g.wereld.avond < .35; var max_: int = 0 if not dag else (1 if g.dag.vocht > .4 else 3)
		for z in zwermen.duplicate():
			if z.p.distance_to(jp) > 95.0 or z.has("weg") and z.v.all(func(q): return q.s >= 1.0): z.mi.queue_free(); zwermen.erase(z); continue
			if not dag and not z.has("weg"): z["weg"] = true; _op(z, z.p + Vector2(1, 0)); continue
			if z.v.all(func(q): return q.st == 1): continue
			var snel_: float = 9.0 if g.verkeer.rijdt and g.verkeer.rijdt.vel.length() > 4.0 else (5.0 if Vector2(g.jebbe.last_v.x, g.jebbe.last_v.z).length() > 3.0 else 2.9)
			if z.p.distance_to(jp) < snel_: _op(z, jp); continue
			for w in g.verkeer.wagens: if (w.v > 2.0 or w.los and w.vel.length() > 2.0) and w.f.distance_to(z.p) < 5.5: _op(z, w.midden()); break
			for w in g.buurt.lopers: if not w.vast and w.p.distance_to(z.p) < (3.4 if w.soort == "hond" else 1.7) and w.v > .3: _op(z, w.p); break
			for w in g.buurt.fietsers: if w.c.distance_to(z.p) < 3.0: _op(z, w.c); break
		if zwermen.size() < max_ and randf() < .12: _nieuw()
	for z in zwermen:
		var mm: MultiMesh = z.mi.multimesh; var o: Vector3 = z.mi.global_position; var ver_: bool = z.p.distance_to(_jp()) > 60.0
		for i in z.v.size():
			var q: Dictionary = z.v[i]; var kan := 0.0
			if q.st == 1:
				q.s += dt / q.duur; var s: float = clampf(q.s, 0.0, 1.0); var vo: Vector3 = q.p; var e := s * s * (3.0 - 2.0 * s) * .6 + s * .4; q.p = (q.a as Vector3).lerp(q.b, e) + Vector3(0, q.h * 4.0 * s * (1.0 - s) * (1.0 + .06 * sin(klok * 3.0 + i)), 0)
				var d: Vector3 = q.p - vo; if d.length() > .001: q.yaw = lerp_angle(q.yaw, atan2(-d.x, -d.z), 1 - exp(-dt * 8.0)); kan = clampf(d.normalized().y, -.6, .8)
				q.vl = move_toward(q.vl, 1.0 if q.s > 0.0 and s < .985 else 0.0, dt * 7.0)
				if q.s >= 1.0 and not z.has("weg"): q.st = 0; q.t = randf(); q.naar = Vector2(q.p.x, q.p.z)
			else:
				if ver_ and (i + Engine.get_process_frames()) % 4: continue
				q.vl = move_toward(q.vl, 0.0, dt * 6.0); q.t -= dt; var l := Vector2(q.p.x, q.p.z); var d2: Vector2 = q.naar - l
				if d2.length() > .05:
					var st := minf(.42 * dt * (4.0 if ver_ else 1.0), d2.length()); var nl: Vector2 = l + d2.normalized() * st; var du: Vector3 = g.wereld.duw_stil(Vector3(nl.x, 0, nl.y), .12)
					if absf(du.x - nl.x) + absf(du.z - nl.y) > .005: q.naar = l; nl = Vector2(du.x, du.z)      # een heg of muur: daar loopt hij niet in
					l = nl; q.p = Vector3(l.x, Wereld.hoogte(Vector3(l.x, 0, l.y)), l.y); q.yaw = lerp_angle(q.yaw, atan2(-d2.x, -d2.y), 1 - exp(-dt * 9.0)); q.pik = lerpf(q.pik, .10 + .10 * sin(klok * 15.0 + i), 1 - exp(-dt * 14.0))
				else: q.pik = lerpf(q.pik, 1.0 if fmod(klok * 1.7 + q.f * 9.0, 2.6) < .32 else 0.0, 1 - exp(-dt * 20.0))
				if q.t <= 0.0: q.t = randf_range(.8, 3.5); if randf() < .6: q.naar = _bij(z.p)
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, q.yaw) * Basis(Vector3.RIGHT, kan * .7), q.p - o)); mm.set_instance_custom_data(i, Color(q.vl, q.pik, q.f, 1.0 if z.kauw else 0.0))
