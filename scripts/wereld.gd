extends Node3D
## De steeg: alles wordt in code opgebouwd. dozen = botsingen (ook voor ragdolls en camera).
var dozen: Array[AABB] = []
var env: Environment
var regen: GPUParticles3D
var spat: GPUParticles3D
var flikker: Array = []
var t := 0.0
var druppels: Array[GPUParticles3D] = []
var di := 0
var B := 3.2             # halve breedte van de plek
var plafond := 99.0
var plek := 0            # 0 steeg, 1 garage, 2 casino, 3 steeg bij stroomuitval, 4 dak
var buiten := true
var dag := false
var sluit := {}

func duw_uit(p: Vector3, r: float) -> Vector3:
	## uit muren en dozen duwen. Twee rondes, want een doos kan je weer een muur in duwen
	for k in 2:
		var q := _duw(p, r)
		if q == p: break
		p = q
	p.x = clampf(p.x, -B + r, B - r); p.z = clampf(p.z, -13.0 + r, 16.5 - r); return p
func _duw(p: Vector3, r: float) -> Vector3:
	p.x = clampf(p.x, -B + r, B - r); p.z = clampf(p.z, -13.0 + r, 16.5 - r)
	for a in dozen:
		if p.y - r * .5 > a.end.y or p.y + r < a.position.y: continue
		var q := p.clamp(a.position, a.end); var d := p - q
		if p.y <= a.end.y: d.y = 0
		var l := d.length()
		if l > .0001:
			if l < r: p += d / l * (r - l)
		elif a.has_point(p):
			var o := [p.x - a.position.x, a.end.x - p.x, p.z - a.position.z, a.end.z - p.z, a.end.y - p.y]
			if a.position.x < -B + .35: o[0] = 99.0     # nooit tussen container en muur duwen
			if a.end.x > B - .35: o[1] = 99.0
			if o[4] > .18: o[4] = 98.0
			var m := 0
			for i in 5: if o[i] < o[m]: m = i
			match m:
				0: p.x = a.position.x - r
				1: p.x = a.end.x + r
				2: p.z = a.position.z - r
				3: p.z = a.end.z + r
				4: p.y = a.end.y + r
	return p

func straal(a: Vector3, b: Vector3) -> float:
	## hoe ver de camera naar achteren kan (0..1)
	var f := 1.0; var d := b - a
	if b.y > plafond - .2 and d.y > .01: f = clampf((plafond - .2 - a.y) / d.y, .1, 1)
	if absf(b.x) > B - .25: f = minf(f, ((B - .25) * signf(b.x) - a.x) / d.x)
	for q in dozen:
		var hit = q.grow(.18).intersects_segment(a, b)
		if hit != null: f = minf(f, a.distance_to(hit) / d.length())
	return clampf(f, .12, 1.0)

func _mat(k: Color, r := .6, me := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = k; m.roughness = r; m.metallic = me; return m
func _gloei(k: Color, e: float) -> StandardMaterial3D:
	var m := _mat(Color.BLACK); m.emission_enabled = true; m.emission = k; m.emission_energy_multiplier = e * (.06 if dag and buiten else 1.0); return m
func _doos(p: Vector3, s: Vector3, m: Material, bots := false) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = s; n.mesh = b; n.material_override = m; n.position = p; add_child(n)
	if bots: dozen.append(AABB(p - s * .5, s))
	return n
func _buis(a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var n := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = a.distance_to(b); c.radial_segments = 10; c.rings = 1; n.mesh = c; n.material_override = m; add_child(n)
	n.position = (a + b) * .5; var d := (b - a).normalized()
	if absf(d.y) < .99: n.quaternion = Quaternion(Vector3.UP, d)
func _lamp(p: Vector3, k: Color, e: float, r: float, schaduw := false) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = k; l.light_energy = e; l.omni_range = r; l.shadow_enabled = schaduw; l.light_volumetric_fog_energy = 1.0; l.omni_attenuation = 1.3; add_child(l); lampen.append(l); return l
func _neon(tx: String, p: Vector3, ry: float, maat: float, k: Color, e := 5.0) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var m := TextMesh.new(); m.text = tx; m.font_size = 48; m.pixel_size = maat / 48.0; m.depth = .03
	var f := FontVariation.new(); f.base_font = ThemeDB.fallback_font; f.spacing_glyph = 3; m.font = f
	n.mesh = m; n.material_override = _gloei(k, e); n.position = p; n.rotation.y = ry; add_child(n); neons.append(n); return n
func _model(n: String, p: Vector3, ry := 0.0, s := Vector3.ONE) -> MeshInstance3D:
	var o := MeshInstance3D.new(); var me: ArrayMesh = load("res://assets/%s.res" % n); o.mesh = me; o.position = p; o.rotation.y = ry; o.scale = s; add_child(o)
	for i in me.get_surface_count():
		var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = me.get_meta("rough")[i]
		if n == "auto" and i == 0: m.metallic = .35; m.clearcoat_enabled = true; m.clearcoat = 1.0; m.clearcoat_roughness = .05
		if n == "auto" and i == 3: m.metallic = .9
		o.set_surface_override_material(i, m)
	return o

func _ready() -> void:
	seed(11)
	var steen := ShaderMaterial.new(); steen.shader = load("res://shaders/steen.gdshader")
	var steen2 := steen.duplicate(); steen2.set_shader_parameter("kleur", Color(.27, .20, .17))
	var beton := steen.duplicate(); beton.set_shader_parameter("glad", 1.0); beton.set_shader_parameter("kleur", Color(.30, .30, .31))
	var metaal := _mat(Color(.09, .10, .11), .38, .8); var roest := _mat(Color(.13, .08, .055), .75, .4); var donker := _mat(Color(.02, .02, .025), .5)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 70); g.mesh = pm
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grond.gdshader"); g.material_override = gm; add_child(g)
	mats = {"steen": steen, "steen2": steen2, "beton": beton, "metaal": metaal, "roest": roest, "donker": donker, "grond": gm, "vloer": g}
	match plek:
		1: _garage()
		2: _casino()
		4: _dak()
		_: _steeg(steen, steen2, beton, metaal, roest, donker)
	_sfeer()
var mats := {}

func _steeg(steen, steen2, beton, metaal, roest, donker) -> void:
	# gevels
	_doos(Vector3(-B - 2, 5.5, 1), Vector3(4, 11, 32), steen); _doos(Vector3(B + 2, 5.5, 1), Vector3(4, 11, 32), steen2)
	for s in [-1, 1]:
		_doos(Vector3(s * (B - .03), .22, 1), Vector3(.12, .44, 32), beton)
		_doos(Vector3(s * (B - .05), 3.55, 1), Vector3(.18, .16, 32), beton)
	# overkant van de straten
	_doos(Vector3(0, 6, -28), Vector3(40, 12, 2), steen2); _doos(Vector3(0, 6, 30), Vector3(40, 12, 2), steen)
	# ramen
	var warm := _gloei(Color(1.0, .62, .28), 1.4); var tv := _gloei(Color(.35, .55, 1.0), 1.1); var uit_ := _mat(Color(.02, .025, .03), .08)
	for s in [-1, 1]:
		for z in range(-13, 16, 3):
			for y in [4.9, 7.8]:
				var q := randf(); var x: float = s * (B - .02)
				_doos(Vector3(x, y, z + .4 * s), Vector3(.05, 1.5, 1.05), warm if q < .16 else (tv if q < .24 else uit_))
				_doos(Vector3(x, y - .82, z + .4 * s), Vector3(.28, .09, 1.3), beton); _doos(Vector3(x, y, z + .4 * s), Vector3(.09, 1.5, .05), donker); _doos(Vector3(x, y + .1, z + .4 * s), Vector3(.09, .05, 1.05), donker)
	# deuren
	for d in [[-1, -4.6, Color(.10, .17, .15)], [1, 2.6, Color(.20, .06, .05)], [-1, 7.4, Color(.09, .10, .14)]]:
		var x: float = d[0] * (B - .03)
		_doos(Vector3(x, 1.1, d[1]), Vector3(.10, 2.2, 1.15), beton); _doos(Vector3(x - d[0] * .03, 1.06, d[1]), Vector3(.08, 2.08, .96), _mat(d[2], .35, .3))
		_doos(Vector3(x - d[0] * .10, 1.05, d[1] + .36), Vector3(.05, .16, .03), metaal); _doos(Vector3(x - d[0] * .35, 2.5, d[1]), Vector3(.8, .06, 1.5), metaal)
	# regenpijpen, leidingen, kabels
	for q in [[-1, -8.2], [-1, 3.4], [1, -1.2], [1, 9.0], [1, -10]]:
		var x: float = q[0] * (B - .10); _buis(Vector3(x, 0, q[1]), Vector3(x, 11, q[1]), .055, roest)
		for y in [1.4, 3.2, 5.0]: _doos(Vector3(x, y, q[1]), Vector3(.17, .05, .17), metaal)
	_buis(Vector3(-B + .12, 3.0, -13), Vector3(-B + .12, 3.0, 15), .035, metaal); _buis(Vector3(B - .12, 2.85, -13), Vector3(B - .12, 2.85, 15), .05, roest)
	for z in [-9.0, -2.5, 5.0, 11.0]:
		var pr := Vector3(-B, 6.4, z)
		for i in 10:
			var u := (i + 1) / 10.0; var pn := Vector3(lerpf(-B, B, u), 6.4 - sin(u * PI) * .55 + u * .4, z + u * 1.3); _buis(pr, pn, .012, donker); pr = pn
	# brandtrap
	for y in [3.7, 6.6]:
		for i in 12: _doos(Vector3(B - .55, y, -7.2 + i * .28), Vector3(1.0, .03, .05), metaal)
		for x in [B - 1.05, B - .08]: _doos(Vector3(x, y, -5.65), Vector3(.05, .08, 3.4), metaal)
		for h in [.5, 1.0]: _doos(Vector3(B - 1.05, y + h, -5.65), Vector3(.03, .03, 3.4), metaal)
		for i in 8: _doos(Vector3(B - 1.05, y + .5, -7.3 + i * .47), Vector3(.025, 1.0, .025), metaal)
	for i in 9: _doos(Vector3(B - .55, 4.0 + i * .30, -7.0 + i * .26), Vector3(.7, .03, .22), metaal)
	# airco's
	for q in [[-1, 2.9, 1.0], [1, 3.0, 6.0], [-1, 4.0, -7]]:
		var x: float = q[0] * (B - .30); _doos(Vector3(x, q[1], q[2]), Vector3(.5, .6, .85), _mat(Color(.32, .32, .31), .5, .2)); _doos(Vector3(x - q[0] * .26, q[1], q[2] - .12), Vector3(.02, .46, .46), donker)
	# containers
	for q in [[-2.45, -1.0, Color(.05, .13, .09)], [2.45, 5.6, Color(.07, .09, .14)]]:
		var c := Vector3(q[0], .68, q[1]); var cm := _mat(q[2], .42, .35)
		_doos(c, Vector3(1.15, 1.05, 1.9), cm, true); _doos(c + Vector3(0, .57, 0), Vector3(1.22, .07, 1.98), _mat(Color(.03, .03, .03), .4))
		for i in 5: _doos(c + Vector3(-signf(q[0]) * .59, 0, -.8 + i * .4), Vector3(.05, .95, .06), cm)
		for dz in [-.75, .75]: _doos(c + Vector3(-signf(q[0]) * .4, -.6, dz), Vector3(.08, .16, .16), donker)
	for q in [[-2.6, .75, .3], [-2.15, 1.0, 1.7], [-2.7, 1.35, 2.2], [2.6, 7.1, .8], [2.7, 3.95, 2.9], [2.75, -3.6, 1.1], [2.35, -3.95, .2]]:
		_model("zak", Vector3(q[0], 0, q[1]), q[2], Vector3.ONE * randf_range(.85, 1.2))
	dozen.append(AABB(Vector3(-3.2, 0, .5), Vector3(1.0, .35, 1.0)))
	# pallets, kratten, karton
	var hout := _mat(Color(.17, .115, .07), .8)
	for i in 5: _doos(Vector3(2.55, .10 + i * .14, -8.6), Vector3(1.05, .035, 1.15), hout); _doos(Vector3(2.55, .17 + i * .14, -8.6), Vector3(.09, .1, 1.1), hout)
	dozen.append(AABB(Vector3(2.0, 0, -9.2), Vector3(1.2, .8, 1.2)))
	for q in [[-2.7, 5.0, .4], [-2.55, 5.55, -.2]]: var k := _doos(Vector3(q[0], .2, q[1]), Vector3(.5, .4, .42), _mat(Color(.24, .17, .11), .9)); k.rotation.y = q[2]
	dozen.append(AABB(Vector3(-3.0, 0, 4.75), Vector3(.75, .4, 1.1)))
	for i in 34:   # troep
		var a := _doos(Vector3(randf_range(-2.9, 2.9), .008, randf_range(-12, 14)), Vector3(randf_range(.05, .22), .006, randf_range(.05, .2)), _mat(Color(.3, .29, .26) * randf_range(.3, 1), .7)); a.rotation.y = randf() * 6
	# auto met koplampen aan het eind: het tegenlicht
	_model("auto", Vector3(.35, 0, -11.2), PI + .16); dozen.append(AABB(Vector3(-.8, 0, -13), Vector3(2.3, 1.4, 4.1)))
	for s in [-1, 1]:
		var lp := Vector3(.35, 0, -11.2) + Basis(Vector3.UP, .16) * Vector3(s * .62, .68, 2.13)
		var o := _doos(lp, Vector3(.34, .13, .10), _gloei(Color(1, .93, .80), 9)); o.rotation.y = .16
		var sl := SpotLight3D.new(); sl.position = lp + Vector3(0, 0, .12); sl.rotation = Vector3(-.035, PI + .10 + s * .05, 0); sl.light_color = Color(1, .90, .74); sl.light_energy = 5.0; sl.spot_range = 26; sl.spot_angle = 25; sl.shadow_enabled = true; sl.light_volumetric_fog_energy = .55; add_child(sl)
	# neon
	_neon("CASINO", Vector3(-B + .16, 3.9, -4.4), PI / 2, .62, Color(1, .10, .28), 3.0); _lamp(Vector3(-2.2, 3.7, -4.4), Color(1, .20, .34), 4.2, 9, true)
	var sn := _neon("SNACKBAR", Vector3(B - .16, 2.95, 2.6), -PI / 2, .40, Color(.12, .85, 1.0)); var sl2 := _lamp(Vector3(2.3, 2.9, 2.6), Color(.15, .75, 1.0), 5.5, 8.5, true); flikker.append([sl2, sn, 5.5])
	_neon("24 UUR", Vector3(-B + .16, 2.75, 7.4), PI / 2, .30, Color(1, .55, .1)); _lamp(Vector3(-2.4, 2.6, 7.4), Color(1, .55, .18), 2.6, 6)
	_neon("HOTEL", Vector3(1.0, 8.2, -26.8), 0, 2.6, Color(1, .22, .12), 4); _lamp(Vector3(0, 7, -24), Color(1, .25, .15), 6, 14)
	# straatlantaarn: naar huis
	_buis(Vector3(4.6, 0, 19), Vector3(4.6, 5.2, 19), .07, metaal); _buis(Vector3(4.6, 5.2, 19), Vector3(2.2, 5.5, 18.5), .05, metaal); _doos(Vector3(2.2, 5.45, 18.5), Vector3(.7, .1, .25), _gloei(Color(1, .72, .4), 9))
	var stl := SpotLight3D.new(); stl.position = Vector3(2.2, 5.3, 18.5); stl.rotation.x = -PI / 2; stl.light_color = Color(1, .72, .42); stl.light_energy = 14; stl.spot_range = 9; stl.spot_angle = 55; add_child(stl)
	_lamp(Vector3(0, 5.2, 1.5), Color(.50, .60, .82), 3.2, 11)
	_lamp(Vector3(.6, 3.4, -6.5), Color(.75, .72, .8), 1.6, 7)
	if plek == 3:   # nacht 4: de stroom is uit, alleen koplampen en brandende vuilnis
		for l in lampen: l.light_energy *= .12
		for n in neons: n.material_override.emission_energy_multiplier = .04
		flikker = [[_lamp(Vector3(-1.9, 1.1, 3.6), Color(1, .45, .12), 6.0, 7.5, true), _doos(Vector3(-2.3, .55, 3.6), Vector3(.02, .02, .02), _gloei(Color(1, .5, .1), 5)), 6.0]]
		var ton := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .30; c.bottom_radius = .28; c.height = .9; ton.mesh = c; ton.material_override = roest; ton.position = Vector3(-2.3, .45, 3.6); add_child(ton); dozen.append(AABB(Vector3(-2.6, 0, 3.3), Vector3(.6, .9, .6)))
		var v := _doos(Vector3(-2.3, .93, 3.6), Vector3(.48, .06, .48), _gloei(Color(1, .42, .08), 9)); v.rotation.y = .4

func _tl(p: Vector3, k: Color, e: float, r: float, lang := 1.4, as_z := true) -> void:
	_doos(p, Vector3(.09, .05, lang) if as_z else Vector3(lang, .05, .09), _gloei(k, 5)); _lamp(p - Vector3(0, .25, 0), k, e, r)
func _auto(p: Vector3, ry: float) -> void:
	_model("auto", p, ry); var l := absf(sin(ry)) > .7; dozen.append(AABB(p - Vector3(2.15 if l else .92, 0, .92 if l else 2.15), Vector3(4.3 if l else 1.84, 1.4, 1.84 if l else 4.3)))

func _garage() -> void:
	B = 5.6; plafond = 3.0; buiten = false; var be: Material = mats.beton; var be2 := be.duplicate(); be2.set_shader_parameter("kleur", Color(.22, .22, .23))
	mats.grond.set_shader_parameter("regen", 0.0)
	for s in [-1, 1]:
		_doos(Vector3(s * (B + .5), 1.5, 1), Vector3(1, 3, 32), be); _doos(Vector3(s * (B - .01), .55, 1), Vector3(.03, 1.1, 32), _mat(Color(.35, .28, .05), .5))
	_doos(Vector3(0, 3.1, 1), Vector3(12, .2, 34), be2); _doos(Vector3(0, 1.5, -13.6), Vector3(12, 3, 1), be); _doos(Vector3(0, 1.5, 17.2), Vector3(12, 3, 1), be)
	for z in [-9.5, -3.6, 2.3, 8.2, 14.0]:
		_doos(Vector3(0, 2.86, z), Vector3(11.2, .3, .4), be2)
		for x in [-3.05, 3.05]:
			_doos(Vector3(x, 1.5, z), Vector3(.45, 3, .45), be, true); _doos(Vector3(x, .5, z), Vector3(.47, 1.0, .47), _mat(Color(.42, .34, .04), .5))
	for q in [[-4.2, -6.5], [4.2, -.6], [-4.2, 5.4], [4.2, 11.2], [4.2, -11.4]]: _auto(Vector3(q[0], 0, q[1]), PI / 2 * signf(q[0]) + .04)
	for i in 12: _doos(Vector3(-2.4 if i % 2 else 2.4, .006, -12 + i * 2.4), Vector3(.09, .004, 1.5), _mat(Color(.55, .55, .5), .6))
	var k := Color(.82, .95, 1.0)
	for z in [-10.5, -5.0, 0.6, 6.2, 11.8]: _tl(Vector3(.9 if int(z) % 2 else -.9, 2.66, z), k, 3.4, 7.5)
	flikker.append([lampen[1], _doos(Vector3(-2, 2.66, -6), Vector3(.05, .04, .8), _gloei(k, 5)), 3.4]); flikker.append([lampen[3], _doos(Vector3(2, 2.66, 8), Vector3(.05, .04, .8), _gloei(k, 5)), 3.4])
	_neon("UITGANG", Vector3(0, 2.35, 16.6), PI, .42, Color(.1, 1, .35), 4); _lamp(Vector3(0, 2.2, 15.8), Color(.15, 1, .4), 2.2, 6)
	_neon("P-3", Vector3(-B + .06, 1.9, -1), PI / 2, 1.1, Color(.9, .7, .1), .6)
	for y in [2.62, 2.74]: _buis(Vector3(-2.2, y, -13), Vector3(-2.2, y, 16.5), .04, mats.roest)
	for q in [[2.6, 5.2], [-2.6, -9.0], [-2.75, 12.0]]: _model("zak", Vector3(q[0], 0, q[1]), q[1])
	_troep(20)

func _casino() -> void:
	B = 5.0; plafond = 4.0; buiten = false
	var tapijt := ShaderMaterial.new(); tapijt.shader = load("res://shaders/tapijt.gdshader"); mats.vloer.material_override = tapijt
	var wand := _mat(Color(.16, .025, .035), .55); var goud := _mat(Color(.75, .52, .18), .25, .9); var hout := _mat(Color(.09, .045, .025), .3)
	for s in [-1, 1]:
		_doos(Vector3(s * (B + .5), 2, 1), Vector3(1, 4, 32), wand); _doos(Vector3(s * (B - .02), .5, 1), Vector3(.06, 1.0, 32), hout); _doos(Vector3(s * (B - .03), 1.03, 1), Vector3(.09, .05, 32), goud); _doos(Vector3(s * (B - .03), 3.6, 1), Vector3(.09, .06, 32), goud)
		for i in 9:
			var z := -11.0 + i * 2.9
			if i in [4]: continue
			var p := Vector3(s * (B - .42), .95, z); _doos(p, Vector3(.72, 1.9, .86), hout, true); var kl: Color = [Color(1, .25, .3), Color(.2, .8, 1), Color(1, .75, .2), Color(.6, .3, 1)][(i + (0 if s > 0 else 2)) % 4]
			_doos(p + Vector3(-s * .37, .28, 0), Vector3(.02, .5, .64), _gloei(kl, 2.6)); _doos(p + Vector3(-s * .37, .72, 0), Vector3(.03, .16, .7), _gloei(Color(1, .8, .35), 3)); _doos(p + Vector3(-s * .45, -.12, 0), Vector3(.2, .05, .7), goud)
			if i % 2 == 0: _lamp(p + Vector3(-s * .9, .5, 0), kl, 1.5, 3.6)
	_doos(Vector3(0, 4.1, 1), Vector3(12, .2, 34), _mat(Color(.03, .018, .02), .6)); _doos(Vector3(0, 2, -13.6), Vector3(12, 4, 1), wand); _doos(Vector3(0, 2, 17.2), Vector3(12, 4, 1), wand)
	for q in [[1.9, -6.8], [-1.9, 4.6]]:   # speeltafels
		_doos(Vector3(q[0], .86, q[1]), Vector3(1.5, .10, 2.5), hout); _doos(Vector3(q[0], .92, q[1]), Vector3(1.32, .03, 2.3), _mat(Color(.02, .20, .08), .95)); _doos(Vector3(q[0], .42, q[1]), Vector3(.5, .84, 1.2), hout); dozen.append(AABB(Vector3(q[0] - .75, 0, q[1] - 1.25), Vector3(1.5, .92, 2.5)))
		for i in 16: _doos(Vector3(q[0] + randf_range(-.5, .5), .95 + randf() * .03, q[1] + randf_range(-1, 1)), Vector3(.045, .03, .045), _mat([Color(.7, .05, .05), Color(.9, .9, .85), Color(.05, .1, .5)][i % 3], .4))
	for z in [-9.0, -3.5, 2.0, 7.5, 13.0]:
		_lamp(Vector3(0, 3.1, z), Color(1, .74, .42), 3.6, 7.5, z in [-3.5, 2.0])
		for i in 10: var a := TAU * i / 10; _doos(Vector3(cos(a) * .55, 3.5 - .12 * (i % 2), z + sin(a) * .55), Vector3(.05, .12, .05), _gloei(Color(1, .78, .45), 6))
	_neon("JACKPOT", Vector3(0, 2.7, -13.0), 0, 1.0, Color(1, .72, .15), 4); _neon("UITGANG", Vector3(0, 2.9, 16.6), PI, .4, Color(.1, 1, .35), 4); _lamp(Vector3(0, 2.4, 15.6), Color(.2, 1, .45), 1.6, 5)

func _dak() -> void:
	B = 6.2
	for s in [-1, 1]: _doos(Vector3(s * (B + .15), .5, 1), Vector3(.3, 1.0, 32), mats.steen2); _doos(Vector3(s * (B + .15), 1.02, 1), Vector3(.4, .07, 32), mats.beton)
	_doos(Vector3(0, .5, -13.3), Vector3(13, 1, .3), mats.steen2); _doos(Vector3(0, 1.4, 17.6), Vector3(5, 2.8, 2), mats.beton); _doos(Vector3(0, 1.05, 16.58), Vector3(1.0, 2.1, .06), _mat(Color(.12, .15, .14), .4, .3)); _lamp(Vector3(0, 2.7, 16.0), Color(1, .75, .45), 2.6, 7)
	for i in 46:   # stad rondom
		var a := TAU * i / 46.0; var h := randf_range(6, 34); var r := randf_range(26, 46); var p := Vector3(cos(a) * r, h * .5 - 14, sin(a) * r); _doos(p, Vector3(randf_range(5, 9), h, randf_range(5, 9)), mats.donker)
		for j in 12:
			var d := (Vector3(0, 0, 0) - p) * Vector3(1, 0, 1); d = d.normalized(); var t_ := Vector3(-d.z, 0, d.x); var w := _doos(p + d * 4.9 + t_ * randf_range(-2.4, 2.4) + Vector3(0, randf_range(-h * .1, h * .46), 0), Vector3(.7, .9, .7), _gloei([Color(1, .7, .35), Color(.5, .7, 1), Color(1, .85, .6)][j % 3], randf_range(.4, 1.6))); w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q in [[-3.6, -8.0], [3.9, -2.4], [-4.1, 5.8], [4.0, 10.2]]:
		_doos(Vector3(q[0], .62, q[1]), Vector3(1.7, 1.24, 1.3), _mat(Color(.34, .35, .35), .45, .3), true); _doos(Vector3(q[0], 1.26, q[1]), Vector3(1.1, .05, 1.0), mats.donker); _buis(Vector3(q[0], .3, q[1]), Vector3(signf(q[0]) * B, .3, q[1]), .12, mats.metaal)
	for i in 6: _buis(Vector3(-5 + i * 2, 0, -15), Vector3(-5 + i * 2, 7, -15), .07, mats.metaal)
	_neon("CASINO", Vector3(0, 4.2, -14.7), 0, 3.0, Color(1, .10, .25), 4.0); _lamp(Vector3(-3, 3.8, -11.5), Color(1, .15, .3), 7, 13, true); _lamp(Vector3(3, 3.8, -11.5), Color(1, .15, .3), 7, 13)
	_lamp(Vector3(0, 6.0, 1), Color(.5, .62, .9), 9.0, 15, true); _lamp(Vector3(0, 6.0, 10), Color(.5, .62, .9), 6.0, 12); _lamp(Vector3(-5, 1.6, 2), Color(1, .7, .4), 1.8, 6); bliksem = 5.0

func _troep(n: int) -> void:
	for i in n: var a := _doos(Vector3(randf_range(-B + .4, B - .4), .008, randf_range(-12, 14)), Vector3(randf_range(.05, .22), .006, randf_range(.05, .2)), _mat(Color(.3, .29, .26) * randf_range(.3, 1), .7)); a.rotation.y = randf() * 6
var bliksem := -1.0
var donder := -1.0
var flits: DirectionalLight3D
var lampen: Array = []
var neons: Array = []

func _daglicht() -> void:
	## dezelfde plek, maar nu met grijs daglicht. Alles is ineens kleiner.
	flikker = []; regen.visible = false; spat.visible = false; regen.emitting = false; bliksem = -1.0; mats.grond.set_shader_parameter("regen", 0.0)
	env.volumetric_fog_enabled = false; env.glow_intensity = .25; env.adjustment_saturation = .92; env.adjustment_contrast = 1.0
	if not buiten:
		for l in lampen: l.light_energy *= 1.3
		env.ambient_light_color = Color(.80, .82, .84); env.ambient_light_energy = 1.3; return
	for c in get_children(): if c is Light3D: c.visible = false
	var lucht := ProceduralSkyMaterial.new(); lucht.sky_top_color = Color(.50, .57, .66); lucht.sky_horizon_color = Color(.80, .81, .80); lucht.ground_horizon_color = Color(.70, .70, .68); lucht.ground_bottom_color = Color(.30, .30, .30); lucht.sky_energy_multiplier = 1.0; lucht.sun_angle_max = 12.0
	var h := Sky.new(); h.sky_material = lucht; env.sky = h; env.background_mode = Environment.BG_SKY; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 1.15; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_exposure = 1.0; env.fog_light_color = Color(.74, .76, .78); env.fog_density = .010
	var zon := DirectionalLight3D.new(); zon.light_color = Color(1.0, .93, .82); zon.light_energy = 1.9; zon.rotation = Vector3(-.95, .62, 0); zon.shadow_enabled = true; zon.shadow_blur = 2.2; zon.light_angular_distance = 1.5; zon.directional_shadow_max_distance = 40; add_child(zon)
func _sfeer() -> void:
	# lucht, mist, nabewerking
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(.012, .014, .022)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(.32, .38, .52); env.ambient_light_energy = .75
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = 1.35; env.tonemap_white = 6.0
	env.glow_enabled = true; env.glow_intensity = .55; env.glow_bloom = .03; env.glow_hdr_threshold = 1.1; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true; env.fog_light_color = Color(.10, .10, .14); env.fog_density = .006
	env.adjustment_enabled = true; env.adjustment_contrast = 1.06; env.adjustment_saturation = 1.05
	kwaliteit(2)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var rp := ReflectionProbe.new(); rp.position = Vector3(0, 2.6, 1); rp.size = Vector3(B * 2 + .2, minf(11, plafond * 2.2), 32); rp.box_projection = true; rp.interior = false; rp.intensity = .9; add_child(rp)
	# regen
	regen = GPUParticles3D.new(); regen.amount = 2600; regen.lifetime = .75; regen.preprocess = 1.0; regen.visibility_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18))
	var pmm := ParticleProcessMaterial.new(); pmm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pmm.emission_box_extents = Vector3(7, .4, 7); pmm.direction = Vector3(.06, -1, .02); pmm.spread = 1.0; pmm.initial_velocity_min = 11; pmm.initial_velocity_max = 13.5; pmm.gravity = Vector3.ZERO
	regen.process_material = pmm; var qm := QuadMesh.new(); qm.size = Vector2(.007, .34); regen.draw_pass_1 = qm
	var rm := StandardMaterial3D.new(); rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; rm.albedo_color = Color(.72, .80, .95, .13); rm.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; rm.roughness = .3; rm.cull_mode = BaseMaterial3D.CULL_DISABLED; rm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; rm.distance_fade_min_distance = .7; rm.distance_fade_max_distance = 2.4; rm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	regen.material_override = rm; regen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(regen)
	spat = GPUParticles3D.new(); spat.amount = 500; spat.lifetime = .16; spat.visibility_aabb = AABB(Vector3(-9, -1, -9), Vector3(18, 3, 18)); var p2 := pmm.duplicate(); p2.emission_box_extents = Vector3(B, .0, 6); p2.direction = Vector3.UP; p2.spread = 40; p2.initial_velocity_min = .4; p2.initial_velocity_max = 1.0; p2.gravity = Vector3(0, -9, 0)
	spat.process_material = p2; var q2 := QuadMesh.new(); q2.size = Vector2(.018, .018); spat.draw_pass_1 = q2; var r2 := rm.duplicate(); r2.albedo_color = Color(.8, .87, 1, .35); r2.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; spat.material_override = r2; spat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(spat)
	regen.visible = buiten; spat.visible = buiten
	if dag: _daglicht()
	if bliksem > 0 and not dag: flits = DirectionalLight3D.new(); flits.light_color = Color(.75, .84, 1); flits.light_energy = 0; flits.rotation = Vector3(-.9, .6, 0); add_child(flits)
	# druppels die van kleding en haar spatten bij een klap
	for i in 6:
		var d := GPUParticles3D.new(); d.amount = 46; d.lifetime = .5; d.one_shot = true; d.explosiveness = 1.0; d.emitting = false; var p3 := ParticleProcessMaterial.new(); p3.direction = Vector3(0, .25, -1); p3.spread = 48; p3.initial_velocity_min = 1.0; p3.initial_velocity_max = 5.5; p3.gravity = Vector3(0, -9.8, 0); p3.scale_min = .3; p3.scale_max = 1.3; p3.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p3.emission_sphere_radius = .08
		d.process_material = p3; var q3 := QuadMesh.new(); q3.size = Vector2(.009, .009); d.draw_pass_1 = q3; var r3 := r2.duplicate(); r3.albedo_color = Color(.85, .92, 1, .75); d.material_override = r3; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(d); druppels.append(d)
	_bloed_klaar()
	randomize()

var bloed_aan := true
var rood: Array[GPUParticles3D] = []; var ri := 0
var vlekken: MultiMesh; var vi := 0; var straks: Array = []
func _bloed_klaar() -> void:
	for i in 6:
		var d := GPUParticles3D.new(); d.amount = 64; d.lifetime = .75; d.one_shot = true; d.explosiveness = .94; d.emitting = false; d.visibility_aabb = AABB(Vector3(-4, -3, -4), Vector3(8, 6, 8)); var p := ParticleProcessMaterial.new()
		p.direction = Vector3(0, .22, -1); p.spread = 24; p.initial_velocity_min = .5; p.initial_velocity_max = 5.0; p.gravity = Vector3(0, -9.8, 0); p.scale_min = .25; p.scale_max = 1.3; p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = .02
		d.process_material = p; var m := SphereMesh.new(); m.radius = .0075; m.height = .024; m.radial_segments = 6; m.rings = 3; d.draw_pass_1 = m; d.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY; d.material_override = _bloedmat(); add_child(d); rood.append(d)
	vlekken = MultiMesh.new(); vlekken.transform_format = MultiMesh.TRANSFORM_3D; vlekken.use_custom_data = true; var q := PlaneMesh.new(); q.size = Vector2(1, 1); vlekken.mesh = q; vlekken.instance_count = 420
	for i in 420: vlekken.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3(0, -5, 0)))
	var n := MultiMeshInstance3D.new(); n.multimesh = vlekken; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/vlek.gdshader"); n.material_override = sm; n.custom_aabb = AABB(Vector3(-8, -1, -16), Vector3(16, 6, 34)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
func _bloedmat() -> StandardMaterial3D:
	var m := _mat(Color(.46, .012, .012), .08); m.emission_enabled = true; m.emission = Color(.30, .0, .0); m.emission_energy_multiplier = .13; return m
func bloed(p: Vector3, dir: Vector3, k: float) -> void:
	## druppels in de lucht, en precies waar ze neerkomen een vlek
	if not bloed_aan: return
	var d := rood[ri]; ri = (ri + 1) % rood.size(); d.global_position = p; d.amount_ratio = clampf(.25 + k * .35, .2, 1); var f := Vector3(dir.x, dir.y * .5, dir.z)
	if f.length() < .05: f = Vector3(0, 0, -1)
	d.global_basis = Basis.looking_at(f.normalized(), Vector3.UP if absf(f.normalized().y) < .95 else Vector3.RIGHT); (d.process_material as ParticleProcessMaterial).initial_velocity_max = 2.0 + k * 1.9; d.restart()
	for i in int(3 + k * 7):
		var v := (f.normalized() + Vector3(randf() - .5, randf() * .5, randf() - .5) * .8).normalized() * randf_range(.4, 2.0 + k * 1.9)
		var tv := (v.y + sqrt(v.y * v.y + 19.6 * maxf(.01, p.y))) / 9.8; var tm := 99.0
		if absf(v.x) > .01: tm = ((B - .02) * signf(v.x) - p.x) / v.x
		var s := randf_range(.025, .075) * (.7 + k * .4)
		if tm < tv: straks.append([t + tm, Transform3D(Basis(Vector3(0, 0, 1), signf(v.x) * PI / 2) * Basis(Vector3.UP, randf() * TAU).scaled(Vector3(s, 1, s * randf_range(1, 2))), p + v * tm + Vector3(0, -4.9 * tm * tm, 0))])
		else: var w := p + v * tv; straks.append([t + tv, Transform3D(Basis(Vector3.UP, atan2(-v.x, -v.z)).scaled(Vector3(s, 1, s * randf_range(1.0, 1.9))), Vector3(w.x, .007 + randf() * .003, w.z))])
func _vlekjes() -> void:
	for i in range(straks.size() - 1, -1, -1):
		if t >= straks[i][0]:
			vlekken.set_instance_transform(vi, straks[i][1]); vlekken.set_instance_custom_data(vi, Color(randf(), Time.get_ticks_msec() * .001, 40.0, .92)); vi = (vi + 1) % 420; straks.remove_at(i)

func spetter(p: Vector3, dir: Vector3) -> void:
	var d := druppels[di]; di = (di + 1) % druppels.size(); d.global_position = p
	var f := Vector3(dir.x, 0, dir.z)
	if f.length() > .01: d.global_basis = Basis.looking_at(f.normalized())
	d.restart()

func smurrie_bron(kleur: Color, dikte: float, aantal: int, ruw: float) -> GPUParticles3D:
	## straal van druppels voor plassen en kotsen; main richt hem elk beeld opnieuw
	var d := GPUParticles3D.new(); d.amount = aantal; d.lifetime = .5; d.emitting = false; d.local_coords = false; d.visibility_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	var p := ParticleProcessMaterial.new(); p.direction = Vector3(0, 0, -1); p.spread = ruw; p.initial_velocity_min = 1.9; p.initial_velocity_max = 2.0 + ruw * .05; p.gravity = Vector3(0, -9.8, 0); p.scale_min = .5; p.scale_max = 1.2
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = dikte * .4; d.process_material = p
	var m := SphereMesh.new(); m.radius = dikte; m.height = dikte * 2.6; m.radial_segments = 8; m.rings = 4; d.draw_pass_1 = m
	var k := _mat(kleur, .12); k.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if kleur.a < 1 else BaseMaterial3D.TRANSPARENCY_DISABLED; d.material_override = k; add_child(d); return d
func spatter(kleur: Color, dikte: float, n: int, snel: float) -> GPUParticles3D:
	var d := GPUParticles3D.new(); d.amount = n; d.lifetime = .7; d.one_shot = true; d.explosiveness = 1.0; d.emitting = false; d.visibility_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); var p := ParticleProcessMaterial.new(); p.direction = Vector3.UP; p.spread = 180; p.initial_velocity_min = .3; p.initial_velocity_max = snel; p.gravity = Vector3(0, -9.8, 0); p.scale_min = .3; p.scale_max = 1.7
	d.process_material = p; var m := SphereMesh.new(); m.radius = dikte; m.height = dikte * 2.2; m.radial_segments = 6; m.rings = 3; d.draw_pass_1 = m; d.material_override = _mat(kleur, .3); add_child(d); return d
func plasje(p: Vector3, kleur: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var c := PlaneMesh.new(); c.size = Vector2(2, 2); n.mesh = c
	var k := ShaderMaterial.new(); k.shader = load("res://shaders/plasje.gdshader"); k.set_shader_parameter("kleur", kleur); k.set_shader_parameter("zaad", randf() * 40.0); k.set_shader_parameter("dik", 1.0 if kleur.a > .7 else 0.0)
	n.material_override = k; n.position = Vector3(p.x, .006 + randf() * .004, p.z); n.scale = Vector3(.05, 1, .05); add_child(n); return n
func drol(p: Vector3) -> Node3D:
	var h := Node3D.new(); h.position = p; add_child(h); var k := _mat(Color(.13, .065, .03), .35)
	for i in 4:
		var n := MeshInstance3D.new(); var c := TorusMesh.new(); var r := .052 - i * .013; c.inner_radius = maxf(.001, r - .026); c.outer_radius = r + .012; c.rings = 18; c.ring_segments = 10; n.mesh = c; n.material_override = k; n.position = Vector3(sin(i * 2.0) * .006, .018 + i * .024, cos(i * 2.0) * .006); h.add_child(n)
	return h

func kwaliteit(n: int) -> void:   # 0 laag, 1 midden, 2 hoog, 3 ultra
	env.ssao_enabled = n >= 1; env.ssao_radius = .7; env.ssao_intensity = 2.2; env.ssr_enabled = n >= 1; env.ssr_max_steps = [0, 40, 96, 160][n]
	env.ssil_enabled = n >= 2; env.ssil_intensity = .8
	env.volumetric_fog_enabled = n >= 1 and not dag; env.volumetric_fog_density = .016; env.volumetric_fog_albedo = Color(.75, .8, .9); env.volumetric_fog_anisotropy = .55; env.volumetric_fog_length = 40; env.volumetric_fog_ambient_inject = .12
	# ultra: neon en lampen kaatsen echt terug van muren en straat, en schaduwen worden zachter naarmate ze verder weg vallen
	env.sdfgi_enabled = n >= 3 and buiten; env.sdfgi_use_occlusion = true; env.sdfgi_bounce_feedback = .45; env.sdfgi_cascades = 4; env.sdfgi_min_cell_size = .16; env.sdfgi_energy = 1.25; env.sdfgi_read_sky_light = dag; env.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_100_PERCENT
	RenderingServer.gi_set_use_half_resolution(n < 3)
	RenderingServer.environment_set_volumetric_fog_volume_size([64, 64, 64, 128][n], [64, 64, 64, 96][n]); RenderingServer.environment_set_volumetric_fog_filter_active(true)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_HIGH if n >= 3 else RenderingServer.ENV_SSAO_QUALITY_MEDIUM, n < 3, .5, 2, 50, 300)
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH if n >= 3 else RenderingServer.SHADOW_QUALITY_SOFT_LOW); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH if n >= 3 else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	for l in find_children("*", "Light3D", true, false): if not l is DirectionalLight3D: l.light_size = .025 if n >= 3 else 0.0
	if is_inside_tree():
		var vp := get_viewport(); vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][n]; vp.scaling_3d_scale = [.67, 1.0, 1.0, 1.0][n]; vp.positional_shadow_atlas_size = 8192 if n >= 3 else 4096

func tick(dt: float, cam: Vector3) -> void:
	t += dt; _vlekjes()
	regen.position = Vector3(clampf(cam.x, -1, 1), 7.5, cam.z - 3); spat.position = Vector3(0, .01, cam.z - 3)
	if flits:
		bliksem -= dt; flits.light_energy = maxf(0, flits.light_energy - dt * 14)
		if bliksem < 0: bliksem = randf_range(6, 15); flits.light_energy = 3.5; donder = .7
	for f in flikker:
		var a := 1.0 if sin(t * 1.3) + sin(t * 3.1) > -1.3 else (0.15 if fmod(t * 17, 1) < .5 else .8)
		f[0].light_energy = f[2] * a; f[1].material_override.emission_energy_multiplier = 5.0 * a
