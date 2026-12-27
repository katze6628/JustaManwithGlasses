extends RefCounted
## Auto-onderdelen: carrosserie zonder wielen, losse wielen die echt kunnen rollen, en alles samengevoegd voor geparkeerde auto's.
const Bw := preload("res://scripts/nl_bouw.gd")
const NAAM := ["hatch", "station", "bus"]
## L = halve lengte, W = halve breedte, voor/achter = plek van de assen (voorkant is -Z), h = hoogte
const MAAT := [{"L": 2.04, "W": .86, "voor": -1.28, "achter": 1.27, "h": 1.47}, {"L": 2.26, "W": .88, "voor": -1.36, "achter": 1.36, "h": 1.47}, {"L": 2.45, "W": .94, "voor": -1.50, "achter": 1.48, "h": 1.95}]
const PROF := [[Vector2(-2.02, .24),Vector2(-2.07, .42),Vector2(-2.03, .62),Vector2(-1.90, .76),Vector2(-1.45, .89),Vector2(-.98, .97),Vector2(-.62, 1.18),Vector2(-.22, 1.41),Vector2(.10, 1.475),Vector2(.60, 1.485),Vector2(1.15, 1.43),Vector2(1.45, 1.36),Vector2(1.70, 1.12),Vector2(1.93, .93),Vector2(2.02, .80),Vector2(2.05, .50),Vector2(1.98, .26)],
	[Vector2(-2.18, .24),Vector2(-2.23, .42),Vector2(-2.19, .60),Vector2(-2.05, .73),Vector2(-1.55, .86),Vector2(-1.02, .95),Vector2(-.62, 1.17),Vector2(-.20, 1.40),Vector2(.12, 1.465),Vector2(.90, 1.475),Vector2(1.65, 1.43),Vector2(1.92, 1.37),Vector2(2.12, 1.08),Vector2(2.22, .92),Vector2(2.25, .50),Vector2(2.18, .27)],
	[Vector2(-2.38, .26),Vector2(-2.45, .45),Vector2(-2.42, .72),Vector2(-2.30, .92),Vector2(-1.95, 1.08),Vector2(-1.72, 1.16),Vector2(-1.25, 1.62),Vector2(-1.0, 1.84),Vector2(-.70, 1.93),Vector2(0, 1.95),Vector2(2.20, 1.93),Vector2(2.38, 1.88),Vector2(2.44, 1.60),Vector2(2.46, .50),Vector2(2.40, .28)]]      # zijaanzicht (z, y), van de voorbumper over het dak naar achter
const R := .315      # wielstraal
static var _c = {}
static func mat(n: String) -> Material:
	if _c.has(n): return _c[n]
	var m
	if n == "lak":
		m = ShaderMaterial.new(); m.shader = load("res://shaders/nl_lak.gdshader")
	elif n == "schaduw":
		m = ShaderMaterial.new(); m.shader = Shader.new()
		m.shader.code = "shader_type spatial; render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled; varying vec3 q; void vertex(){ q=VERTEX; } void fragment(){ vec2 h=vec2(.80,UV2.x-.12); vec2 d=max(abs(q.xz)-h+.25,0.); ALBEDO=vec3(0.); ALPHA=.72*smoothstep(.62,.0,length(d)); }"
		m.render_priority = -1
	else:
		m = StandardMaterial3D.new()
		match n:
			"glas": m.albedo_color = Color(.012, .015, .016); m.roughness = .04; m.metallic_specular = .85; m.metallic = .1
			"velg": m.albedo_color = Color(.46, .47, .48); m.metallic = .7; m.roughness = .36; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"schijf": m.albedo_color = Color(.16, .155, .15); m.metallic = .8; m.roughness = .5
			"band": m.albedo_color = Color(.020, .020, .021); m.roughness = .72; m.metallic_specular = .35
			"koplamp", "koplamp_aan":
				m.albedo_color = Color(.52, .54, .55); m.metallic = .55; m.roughness = .10; m.clearcoat_enabled = true
				if n == "koplamp_aan":
					m.emission_enabled = true; m.emission = Color(1.0, .92, .78); m.emission_energy_multiplier = .85
			"achterlicht", "achterlicht_aan", "remlicht":
				m.albedo_color = Color(.28, .012, .012); m.roughness = .12; m.clearcoat_enabled = true
				if n != "achterlicht":
					m.emission_enabled = true; m.emission = Color(1.0, .035, .015); m.emission_energy_multiplier = .30 if n == "achterlicht_aan" else 2.6
			"knipper": m.albedo_color = Color(1, .42, .03); m.emission_enabled = true; m.emission = Color(1, .36, .02); m.emission_energy_multiplier = 3.2
	_c[n] = m; return m
static func bron(t: int, l: int) -> ArrayMesh:
	var k = "bron%d%d" % [t, l]
	if not _c.has(k): _c[k] = load("res://assets/nl/auto_%s_%d.res" % [NAAM[t], l])
	return _c[k]
static func _onderkant(t: int, l: int) -> Array:
	## het rubberdeel van het model, zonder de vastgegroeide banden
	var a = bron(t, l).surface_get_arrays(2); var V: PackedVector3Array = a[0]; var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var u = PackedInt32Array(); var M: Dictionary = MAAT[t]
	for i in range(0, I.size(), 3):
		var c = (V[I[i]] + V[I[i + 1]] + V[I[i + 2]]) / 3.0; var weg = false
		if absf(c.x) > M.W - .24:
			for z in [M.voor, M.achter]:
				if Vector2(c.z - z, c.y - .315).length() < .335: weg = true
		if not weg: u.append_array([I[i], I[i + 1], I[i + 2]])
	a[Mesh.ARRAY_INDEX] = u; return a
static func romp(t: int, l: int) -> ArrayMesh:
	var k = "romp%d%d" % [t, l]
	if not _c.has(k):
		var m = ArrayMesh.new(); var b = bron(t, l)
		for q in [[0, "lak"], [1, "glas"], [2, "band"], [4, "koplamp_aan"]]:
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _onderkant(t, l) if q[0] == 2 else b.surface_get_arrays(q[0])); m.surface_set_material(m.get_surface_count() - 1, mat(q[1]))
		_c[k] = m
	return _c[k]
static func achter(t: int) -> ArrayMesh:
	var k = "achter%d" % t
	if not _c.has(k):
		var m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bron(t, 0).surface_get_arrays(5)); _c[k] = m
	return _c[k]
static func _draai(P: Array, n: int, d: Dictionary) -> void:
	## omwentelingslichaam om de X-as. P = [x, straal]
	var i0: int = d.V.size(); var m = P.size()
	for i in m:
		var a: Vector2 = P[maxi(i - 1, 0)]; var b: Vector2 = P[mini(i + 1, m - 1)]; var t = (b - a).normalized(); var nn = Vector2(-t.y, t.x)
		for q in n + 1:
			var w = TAU * q / n; var e = Vector3(0, cos(w), sin(w)); d.V.append(Vector3.RIGHT * P[i].x + e * P[i].y); d.N.append((Vector3.RIGHT * nn.x + e * nn.y).normalized())
	for i in m - 1:
		for q in n:
			var j = i0 + i * (n + 1) + q; d.I.append_array([j, j + n + 1, j + 1, j + 1, j + n + 1, j + n + 2])
static func _vier(d: Dictionary, a: Vector3, b: Vector3, c: Vector3, e: Vector3, n: Vector3) -> void:
	var i: int = d.V.size(); d.V.append_array([a, b, c, e]); d.N.append_array([n, n, n, n]); d.I.append_array([i, i + 2, i + 1, i, i + 3, i + 2] if (b - a).cross(c - a).dot(n) > 0 else [i, i + 1, i + 2, i, i + 2, i + 3])
static func wiel(l: int) -> ArrayMesh:
	## buitenkant naar +X, as door de oorsprong
	var k = "wiel%d" % l
	if _c.has(k): return _c[k]
	var D = {}
	for q in ["band", "velg", "schijf"]: D[q] = {"V": PackedVector3Array(), "N": PackedVector3Array(), "I": PackedInt32Array()}
	var n = 40 if l == 0 else 14; var p: Array = []
	if l == 0:
		for q in [[-.094, .208], [-.103, .236], [-.103, .262], [-.097, .288], [-.084, .306], [-.066, .3135], [-.040, .3145], [-.038, .307], [-.030, .307], [-.028, .315], [-.004, R], [-.003, .308], [.003, .308], [.004, R], [.028, .315], [.030, .307], [.038, .307], [.040, .3145], [.066, .3135], [.084, .306], [.097, .288], [.103, .262], [.103, .236], [.094, .208]]: p.append(Vector2(q[0], q[1]))
	else:
		for q in [[-.10, .21], [-.10, .28], [-.07, R], [.07, R], [.10, .28], [.10, .21]]: p.append(Vector2(q[0], q[1]))
	_draai(p, n, D.band)
	_draai([Vector2(-.09, .196), Vector2(.055, .196), Vector2(.082, .203), Vector2(.093, .210), Vector2(.098, .209), Vector2(.098, .216), Vector2(.092, .219)] if l == 0 else [Vector2(.02, .19), Vector2(.095, .215)], n, D.velg)
	_draai([Vector2(-.012, .195), Vector2(-.012, .002)], n, D.band)      # donker achter de spaken
	if l == 0:
		_draai([Vector2(.004, .150), Vector2(.012, .148), Vector2(.012, .055)], 24, D.schijf); _draai([Vector2(.045, .062), Vector2(.070, .058), Vector2(.082, .046), Vector2(.086, .0)], 20, D.velg)
	else: _draai([Vector2(.05, .07), Vector2(.08, .0)], 8, D.velg)
	for i in 5:
		var w = TAU * i / 5; var u = Vector3(0, cos(w), sin(w)); var s = Vector3(0, -sin(w), cos(w)); var X = Vector3.RIGHT
		var a = [[.040, .034, .080, .035], [.105, .027, .088, .040], [.165, .025, .084, .035], [.205, .036, .070, .02]]      # straal, halve breedte, voorkant, achterkant
		if l > 0: a = [a[0], a[3]]
		for j in a.size() - 1:
			var A: Array = a[j]; var B: Array = a[j + 1]
			var f = func(q: Array, z: float, voor: bool) -> Vector3: return u * q[0] + s * q[1] * z * (.72 if voor else 1.0) + X * (q[2] if voor else q[3])
			_vier(D.velg, f.call(A, -1, true), f.call(A, 1, true), f.call(B, 1, true), f.call(B, -1, true), X)
			for z in [-1, 1]: _vier(D.velg, f.call(A, z, true), f.call(B, z, true), f.call(B, z, false), f.call(A, z, false), (s * z + X * .35).normalized())
	var m = ArrayMesh.new()
	for q in D:
		if D[q].V.size() == 0: continue
		var ar = []; ar.resize(Mesh.ARRAY_MAX); ar[0] = D[q].V; ar[1] = D[q].N; ar[Mesh.ARRAY_INDEX] = D[q].I; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); m.surface_set_material(m.get_surface_count() - 1, mat(q))
	_c[k] = m; return m
static func wielplek(t: int, i: int) -> Vector3:      # 0 linksvoor, 1 rechtsvoor, 2 linksachter, 3 rechtsachter
	var M: Dictionary = MAAT[t]; return Vector3((M.W - .115) * (-1 if i % 2 == 0 else 1), R, M.voor if i < 2 else M.achter)
static func heel(naam: String, l: int) -> ArrayMesh:
	## complete geparkeerde auto als een model
	var t = NAAM.find(naam); var k = "heel%d%d" % [t, l]
	if _c.has(k): return _c[k]
	var m = ArrayMesh.new(); var b = bron(t, l)
	for q in [[0, "lak"], [1, "glas"], [2, "band"], [4, "koplamp"], [5, "achterlicht"]]:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _onderkant(t, l) if q[0] == 2 else b.surface_get_arrays(q[0])); m.surface_set_material(m.get_surface_count() - 1, mat(q[1]))
	var w = wiel(l)
	for s in w.get_surface_count():
		var st = SurfaceTool.new()
		for i in 4: st.append_from(w, s, Transform3D(Basis(Vector3.UP, PI if i % 2 == 0 else 0.0) * Basis(Vector3.RIGHT, i * 1.3), wielplek(t, i)))
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays()); m.surface_set_material(m.get_surface_count() - 1, w.surface_get_material(s))
	var o = schaduw(t); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o.surface_get_arrays(0)); m.surface_set_material(m.get_surface_count() - 1, mat("schaduw"))
	_c[k] = m; return m
static func schaduw(t: int) -> ArrayMesh:
	## zachte donkere plek onder de auto, zodat hij echt op de weg staat
	var k = "sch%d" % t
	if not _c.has(k):
		var L: float = MAAT[t].L; var a = []; a.resize(Mesh.ARRAY_MAX); var x = 1.15; var z = L + .3
		a[0] = PackedVector3Array([Vector3(-x, .012, -z), Vector3(x, .012, -z), Vector3(x, .012, z), Vector3(-x, .012, z)]); a[1] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]); a[Mesh.ARRAY_TEX_UV2] = PackedVector2Array([Vector2(L, 0), Vector2(L, 0), Vector2(L, 0), Vector2(L, 0)]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); var m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(0, mat("schaduw")); _c[k] = m
	return _c[k]
