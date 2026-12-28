extends RefCounted
## Auto-onderdelen (eigen ontwerp, verzonnen merken): carrosserie zonder wielen, losse wielen die echt kunnen rollen, en alles samengevoegd voor geparkeerde auto's.
const Bw := preload("res://scripts/nl_bouw.gd")
const Data := preload("res://scripts/nl_autodata.gd")
const NAAM := Data.NAAM; const MAAT := Data.MAAT; const PROF := Data.PROF      # maten en zijaanzicht (z, y), van de voorbumper over het dak naar achter
const KANS := [0, 0, 1, 1, 0, 2, 3, 3, 4, 4, 1]      # hoe vaak je welk model tegenkomt
const VAKLAK := ["lak", "ruit", "kunststof", "chroom", "koplamp_aan", "binnen"]
static var _c = {}
static func mat(n: String) -> Material:
	if _c.has(n): return _c[n]
	var m
	if n == "lak":
		m = ShaderMaterial.new(); m.shader = load("res://shaders/nl_lak.gdshader")
	elif n.begins_with("ruit"):
		m = ShaderMaterial.new(); m.shader = load("res://shaders/nl_autoruit.gdshader"); m.set_shader_parameter("model", float(n.right(1)))
	elif n.begins_with("achter"):
		m = ShaderMaterial.new(); m.shader = load("res://shaders/nl_deel.gdshader"); m.set_shader_parameter("soort", 3); m.set_shader_parameter("kleur", Color(.36, .010, .012)); m.set_shader_parameter("gloed", Color(1.0, .035, .015)); m.set_shader_parameter("gloed_e", .55 if n == "achterlicht_aan" else 0.0)
	elif n == "remlicht":
		m = mat("achterlicht_aan").duplicate(); m.set_shader_parameter("gloed_e", 3.6)
	elif n == "schaduw":
		m = ShaderMaterial.new(); m.shader = Shader.new()
		m.shader.code = "shader_type spatial; render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled; varying vec3 q; void vertex(){ q=VERTEX; } void fragment(){ vec2 h=vec2(.80,UV2.x-.12); vec2 d=max(abs(q.xz)-h+.25,0.); ALBEDO=vec3(0.); ALPHA=.72*smoothstep(.62,.0,length(d)); }"
		m.render_priority = -1
	else:
		m = StandardMaterial3D.new()
		match n:
			"glas": m.albedo_color = Color(.012, .015, .016); m.roughness = .04; m.metallic_specular = .85; m.metallic = .1
			"kunststof": m.albedo_color = Color(.022, .022, .023); m.roughness = .55; m.metallic_specular = .4
			"chroom": m.albedo_color = Color(.72, .73, .74); m.metallic = 1.0; m.roughness = .14
			"binnen": m.vertex_color_use_as_albedo = true; m.roughness = .85; m.metallic_specular = .3
			"velg": m.albedo_color = Color(.50, .51, .52); m.metallic = .75; m.roughness = .30; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"schijf": m.albedo_color = Color(.16, .155, .15); m.metallic = .8; m.roughness = .5
			"band": m.albedo_color = Color(.020, .020, .021); m.roughness = .72; m.metallic_specular = .35
			"koplamp", "koplamp_aan":
				m.albedo_color = Color(.52, .54, .55); m.metallic = .55; m.roughness = .10; m.clearcoat_enabled = true
				if n == "koplamp_aan":
					m.emission_enabled = true; m.emission = Color(1.0, .96, .90); m.emission_energy_multiplier = .8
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
static func lods(m: ArrayMesh, i: int) -> Dictionary:
	## de vereenvoudigde versies per oppervlak meenemen als een model wordt samengevoegd
	var u := {}; var d: Dictionary = RenderingServer.mesh_get_surface(m.get_rid(), i)
	for q in d.get("lods", []):
		var b: PackedByteArray = q.index_data; var I := PackedInt32Array()
		if d.vertex_count > 65535: I = b.to_int32_array()
		else:
			I.resize(b.size() / 2)
			for k in I.size(): I[k] = b.decode_u16(k * 2)
		u[q.edge_length] = I
	return u
static func romp(t: int, l: int) -> ArrayMesh:
	var k = "romp%d%d" % [t, l]
	if not _c.has(k):
		var m = ArrayMesh.new(); var b = bron(t, l)
		for q in ([0, 1, 2, 3, 4, 6] if l == 0 else [0, 1, 2, 3]):
			var n: String = ["lak", "ruit%d" % t, "kunststof", "chroom", "koplamp_aan", "", "binnen"][q] if l == 0 else ["lak", "glas", "kunststof", "koplamp_aan"][q]
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.surface_get_arrays(q), [], lods(b, q) if l == 0 else {}); m.surface_set_material(m.get_surface_count() - 1, mat(n))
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
static func wiel(l: int, t := 0) -> ArrayMesh:
	## buitenkant naar +X, as door de oorsprong. Elk model heeft eigen velgen
	var k = "wiel%d%d" % [l, t]
	if _c.has(k): return _c[k]
	var D = {}; var X = Vector3.RIGHT
	for q in ["band", "velg", "schijf"]: D[q] = {"V": PackedVector3Array(), "N": PackedVector3Array(), "I": PackedInt32Array()}
	var n = 48 if l == 0 else 14; var p: Array = []; var rv := .222 if t != 2 else .205      # velgrand
	if l == 0:
		for q in [[-.094, rv], [-.103, rv + .022], [-.104, .262], [-.098, .288], [-.085, .306], [-.066, .3135], [-.040, .3145], [-.038, .307], [-.030, .307], [-.028, .315], [-.004, .315], [-.003, .308], [.003, .308], [.004, .315], [.028, .315], [.030, .307], [.038, .307], [.040, .3145], [.066, .3135], [.085, .306], [.098, .288], [.104, .262], [.103, rv + .022], [.094, rv]]: p.append(Vector2(q[0], q[1]))
	else:
		for q in [[-.10, .21], [-.10, .28], [-.07, .315], [.07, .315], [.10, .28], [.10, .21]]: p.append(Vector2(q[0], q[1]))
	_draai(p, n, D.band)
	_draai([Vector2(-.09, rv - .012), Vector2(.050, rv - .014), Vector2(.082, rv - .007), Vector2(.094, rv), Vector2(.0995, rv - .001), Vector2(.0995, rv + .006), Vector2(.092, rv + .009)] if l == 0 else [Vector2(.02, .19), Vector2(.095, .215)], n, D.velg)
	_draai([Vector2(-.030, rv - .012), Vector2(-.030, .002)], n, D.band)      # donker achter de spaken
	if l == 0:
		_draai([Vector2(-.004, .160), Vector2(.006, .158), Vector2(.006, .070), Vector2(.024, .066), Vector2(.024, .0)], 32, D.schijf)      # remschijf
		for i in 7:      # remklauw
			var w0 = 1.9 + i * .11; var w1 = w0 + .11; var e0 = Vector3(0, cos(w0), sin(w0)); var e1 = Vector3(0, cos(w1), sin(w1)); _vier(D.schijf, e0 * .105 + X * .030, e1 * .105 + X * .030, e1 * .172 + X * .030, e0 * .172 + X * .030, X); _vier(D.schijf, e0 * .172 + X * .030, e1 * .172 + X * .030, e1 * .172 - X * .01, e0 * .172 - X * .01, e0)
	var st: Dictionary = [{"n": 5, "twee": .15, "b": .017, "naaf": .060}, {"n": 10, "twee": 0.0, "b": .0135, "naaf": .058}, {"n": 8, "twee": 0.0, "b": .050, "naaf": .075}, {"n": 5, "twee": 0.0, "b": .034, "naaf": .066}, {"n": 6, "twee": .11, "b": .012, "naaf": .052}][t]
	if l == 0:
		_draai([Vector2(.040, st.naaf + .004), Vector2(.066, st.naaf), Vector2(.074, st.naaf - .010), Vector2(.072, .030), Vector2(.080, .027), Vector2(.083, .020), Vector2(.084, .0)], 24, D.velg)
		for i in 5: var w = TAU * i / 5; var c0 = Vector3(.0745, cos(w) * .042, sin(w) * .042); for j in 6: var a0 = TAU * j / 6; var a1 = TAU * (j + 1) / 6; _vier(D.band, c0, c0 + Vector3(0, cos(a0), sin(a0)) * .0065, c0 + Vector3(0, cos((a0 + a1) * .5), sin((a0 + a1) * .5)) * .0065, c0 + Vector3(0, cos(a1), sin(a1)) * .0065, X)
	else: _draai([Vector2(.05, .07), Vector2(.08, .0)], 8, D.velg)
	for i in st.n:
		for tw in ([-1, 1] if st.twee > 0 else [0]):
			var w = TAU * i / st.n; var hoek := func(r: float) -> float: return w + tw * st.twee * (r - .02) / rv * 1.25
			var a = [[st.naaf - .012, 1.25, .072, .030], [.095, 1.0, .066, .030], [.135, .92, .067, .034], [rv - .045, .95, .074, .038], [rv - .008, 1.35, .086, .030]]      # straal, breedte, voorkant, achterkant
			if l > 0: a = [a[0], a[4]]
			for j in a.size() - 1:
				var f = func(q: Array, z: float, voor: bool) -> Vector3: var h: float = hoek.call(q[0]); return Vector3(0, cos(h), sin(h)) * q[0] + Vector3(0, -sin(h), cos(h)) * q[1] * st.b * z * (.70 if voor else 1.0) + X * (q[2] if voor else q[3])
				var A: Array = a[j]; var B: Array = a[j + 1]; var nn: Vector3 = (f.call(B, 0, true) - f.call(A, 0, true)).cross(f.call(A, 1, true) - f.call(A, -1, true)).normalized(); nn = nn if nn.x > 0 else -nn
				_vier(D.velg, f.call(A, -1, true), f.call(A, 1, true), f.call(B, 1, true), f.call(B, -1, true), nn)
				for z in [-1, 1]: var s2: Vector3 = (f.call(A, 1, true) - f.call(A, -1, true)).normalized() * z; _vier(D.velg, f.call(A, z, true), f.call(B, z, true), f.call(B, z, false), f.call(A, z, false), (s2 + X * .30).normalized())
	var m = ArrayMesh.new(); var sc: float = MAAT[t].R / .315
	for q in D:
		if D[q].V.size() == 0: continue
		var v2 = PackedVector3Array()
		for v in D[q].V: v2.append(v * Vector3(1, sc, sc))
		var ar = []; ar.resize(Mesh.ARRAY_MAX); ar[0] = v2; ar[1] = D[q].N; ar[Mesh.ARRAY_INDEX] = D[q].I; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); m.surface_set_material(m.get_surface_count() - 1, mat(q))
	_c[k] = m; return m
static func wielplek(t: int, i: int) -> Vector3:      # 0 linksvoor, 1 rechtsvoor, 2 linksachter, 3 rechtsachter
	var M: Dictionary = MAAT[t]; return Vector3((M.W - .115) * (-1 if i % 2 == 0 else 1), M.R, M.voor if i < 2 else M.achter)
static func heel(naam: String, l: int) -> ArrayMesh:
	## complete geparkeerde auto als een model
	var t = NAAM.find(naam); var k = "heel%d%d" % [t, l]
	if _c.has(k): return _c[k]
	var m = ArrayMesh.new(); var b = romp(t, l); var kl := 4 if l == 0 else 3
	for q in b.get_surface_count(): m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.surface_get_arrays(q), [], lods(b, q) if l == 0 else {}); m.surface_set_material(q, b.surface_get_material(q) if q != kl else mat("koplamp"))
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bron(t, l).surface_get_arrays(5 if l == 0 else 4)); m.surface_set_material(m.get_surface_count() - 1, mat("achterlicht"))
	var w = wiel(l, t)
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
