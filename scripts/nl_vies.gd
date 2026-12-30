extends Node3D
## Alles wat nat, vies of eetbaar is: stralen, plassen op vloer en muur, drollen, borden, glazen, parkieten. En mensen die op hun plek blijven (figuranten).
const Mens := preload("res://scripts/nl_mens.gd")
const PIS := Color(.85, .72, .24, .62); const KOTS := Color(.46, .38, .15); const STRONT := Color(.155, .078, .032)
static var _m := {}
static func stof(k: Color, ruw := .4, licht := 0.0) -> StandardMaterial3D:
	var s := [k, ruw, licht]
	if not _m.has(s): var m := StandardMaterial3D.new(); m.albedo_color = k; m.roughness = ruw; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if k.a < 1 else BaseMaterial3D.TRANSPARENCY_DISABLED; m.emission_enabled = licht > 0; m.emission = k; m.emission_energy_multiplier = licht; _m[s] = m
	return _m[s]
static func ding(o: Node, mesh: Mesh, p: Vector3, m: Material, r := Vector3.ZERO, s := Vector3.ONE) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = mesh; n.position = p; n.rotation = r; n.scale = s; n.material_override = m; o.add_child(n); return n
static func bol(r: float, h := 0.0) -> SphereMesh: var b := SphereMesh.new(); b.radius = r; b.height = h if h > 0 else r * 2; b.radial_segments = 16; b.rings = 8; return b
static func buis(a: float, b_: float, h: float, n := 18) -> CylinderMesh: var c := CylinderMesh.new(); c.top_radius = a; c.bottom_radius = b_; c.height = h; c.radial_segments = n; c.rings = 1; return c
static func blok(s: Vector3) -> BoxMesh: var b := BoxMesh.new(); b.size = s; return b
# ------------------------------------------------------------------ nat
func bron(k: Color, dik: float, n: int, ruw: float) -> GPUParticles3D:
	var d := GPUParticles3D.new(); d.amount = n; d.lifetime = .5; d.emitting = false; d.local_coords = false; d.visibility_aabb = AABB(Vector3(-8, -8, -8), Vector3(16, 16, 16)); var p := ParticleProcessMaterial.new(); p.spread = ruw; p.gravity = Vector3(0, -9.8, 0); p.scale_min = .5; p.scale_max = 1.3; p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = dik * .4; d.process_material = p; d.draw_pass_1 = bol(dik, dik * 2.6); (d.draw_pass_1 as SphereMesh).radial_segments = 8; (d.draw_pass_1 as SphereMesh).rings = 4; d.material_override = stof(k, .12); add_child(d); return d
func brokken(k: Color, n: int) -> GPUParticles3D:
	var d := bron(k, .012, n, 16.0); d.draw_pass_1 = bol(.009, .014); var p: ParticleProcessMaterial = d.process_material; p.angle_min = 0; p.angle_max = 360; p.particle_flag_rotate_y = true; return d
static func straal(g: GPUParticles3D, van: Vector3, naar: Vector3, duur: float) -> void:
	var sn := (naar - van) / duur + Vector3(0, 4.9 * duur, 0); var m: ParticleProcessMaterial = g.process_material; g.global_position = van; g.lifetime = duur; m.direction = sn.normalized(); m.initial_velocity_min = sn.length() * .95; m.initial_velocity_max = sn.length() * 1.05; g.emitting = true
func buisstraal(k: Color, k2: Color, dik: float, wijd: float, ruw: float, los: float, freq: float, glad: float) -> MeshInstance3D:
	## doorlopende straal; `stuur` zet hem elke tel op zijn plek, `stroom` laat hem lopen en leeglopen
	var c := buis(1, 1, 1, 16); c.rings = 80; c.cap_top = false; c.cap_bottom = false; var m := ShaderMaterial.new(); m.shader = load("res://shaders/straal.gdshader") if k.a < 1 else _dicht()
	for q in [["kleur", k], ["kleur2", k2], ["dik", dik], ["wijd", wijd], ["ruw", ruw], ["los", los], ["freq", freq], ["glad", glad]]: m.set_shader_parameter(q[0], q[1])
	var n := ding(self, c, Vector3.ZERO, m); n.top_level = true; n.custom_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8)); n.set_meta("kop", 0.0); n.set_meta("staart", 1.0); n.set_meta("loop", 0.0); n.set_meta("duur", .3); n.set_meta("aan", false); n.visible = false; return n
static var _ds: Shader
static func _dicht() -> Shader:
	## dezelfde straal, maar ondoorzichtig (kots, diarree)
	if not _ds: _ds = Shader.new(); _ds.code = (load("res://shaders/straal.gdshader") as Shader).code.replace("ALPHA=kleur.a;", "")
	return _ds
static func stuur(n: MeshInstance3D, van: Vector3, naar: Vector3, duur: float) -> void:
	if float(n.get_meta("staart")) > 0.0: n.set_meta("kop", 0.0); n.set_meta("staart", 0.0)
	n.global_transform = Transform3D(Basis.IDENTITY, van); n.set_meta("duur", duur); n.set_meta("aan", true); n.material_override.set_shader_parameter("snel", (naar - van) / duur + Vector3(0, 4.9 * duur, 0)); n.material_override.set_shader_parameter("duur", duur)
static func stroom(n: MeshInstance3D, dt: float) -> void:
	var d: float = dt / float(n.get_meta("duur")); n.set_meta("kop", minf(1.0, float(n.get_meta("kop")) + d)); n.set_meta("loop", fmod(float(n.get_meta("loop")) + dt, 60.0))
	if not n.get_meta("aan"): n.set_meta("staart", minf(1.0, float(n.get_meta("staart")) + d))
	n.set_meta("aan", false); n.visible = float(n.get_meta("staart")) < 1.0
	for q in ["kop", "staart", "loop"]: n.material_override.set_shader_parameter(q, n.get_meta(q))
static var _dt := {}
static func _smeer(soort: int, zaad: int) -> Array:
	## getekende klodder met druipers: kleur en reliëf, voor projectie op huid en kleding
	var s := soort * 10 + zaad
	if _dt.has(s): return _dt[s]
	var N := 192; var a := Image.create(N, N, false, Image.FORMAT_RGBA8); var h := Image.create(N, N, false, Image.FORMAT_L8); var f := FastNoiseLite.new(); f.seed = s; f.frequency = .022; var f2 := FastNoiseLite.new(); f.fractal_octaves = 3; f2.seed = s + 50; f2.frequency = .038; f2.fractal_octaves = 2
	var k: Color = KOTS if soort == 0 else (Color(.115, .055, .022) if soort == 1 else Color(.17, .004, .004)); var dr: Array = []
	for i in 7: dr.append([.18 + i * .107 + fmod(i * .37 + zaad * .23, .06), .55 + fmod(i * .61 + zaad * .37, .40), .014 + fmod(i * .013, .012)])
	for y in N: for x in N:
		var u := x / float(N); var v := y / float(N); var e := (Vector2(u - .5, (v - .40) * 1.15)).length() * 2.0 + f.get_noise_2d(x, y) * .75 + f2.get_noise_2d(x, y) * .22; var dk := smoothstep(.70, .52, e)
		for q in dr:
			if v > .35 and v < q[1]: dk = maxf(dk, smoothstep(q[2] * (1.35 if v > q[1] - .04 else 1.0), q[2] * .5, absf(u - q[0] - f.get_noise_2d(0, y) * .02)) * smoothstep(.35, .42, v) * smoothstep(q[1], q[1] - .015, v))
		dk *= smoothstep(0.0, .06, minf(minf(u, 1 - u), minf(v, 1 - v))); var b := f2.get_noise_2d(x * 1.6 + 90, y * 1.6); var kk := k.lerp(k.darkened(.55), clampf(b + .45, 0, 1))
		if soort == 0 and dk > .5: var st := f2.get_noise_2d(x * .9 + 300, y * .9); kk = Color(.36, .13, .03) if st > .46 else (Color(.09, .15, .03) if st < -.48 else kk)
		a.set_pixel(x, y, Color(kk.r, kk.g, kk.b, dk)); var hv := dk * (.62 + b * .35); h.set_pixel(x, y, Color(hv, hv, hv))
	h.convert(Image.FORMAT_RGBA8); h.bump_map_to_normal_map(3.0); a.generate_mipmaps(); h.generate_mipmaps(); var o := Image.create(4, 4, false, Image.FORMAT_RGBA8); o.fill(Color(1, .22, 0)); _dt[s] = [ImageTexture.create_from_image(a), ImageTexture.create_from_image(h), ImageTexture.create_from_image(o)]; return _dt[s]
static func smeer(at: Node3D, p: Vector3, kijk: Vector3, maat: float, soort: int, zaad: int, rol := 0.0) -> Decal:
	## `kijk` = de richting waarin de klodder op het lijf wordt gedrukt
	var d := Decal.new(); var t := _smeer(soort, zaad); d.texture_albedo = t[0]; d.texture_normal = t[1]; d.texture_orm = t[2]; d.size = Vector3(maat, .16, maat); d.normal_fade = .15; d.upper_fade = .05; d.lower_fade = .05
	var y := -kijk.normalized(); var z := (Vector3.DOWN - y * y.dot(Vector3.DOWN)).normalized(); d.transform = Transform3D(Basis(y.cross(z), y, z).rotated(y, rol), p); d.modulate.a = 0.0; at.add_child(d); return d
static func is_bloed(k: Color) -> bool: return k.r > .15 and k.g < k.r * .12 and k.b < k.r * .12
func plas(p: Vector3, k: Color, normaal := Vector3.UP) -> MeshInstance3D:
	var c := PlaneMesh.new(); c.size = Vector2(2, 2); var m := ShaderMaterial.new(); m.shader = load("res://shaders/plasje.gdshader"); m.set_shader_parameter("kleur", k); m.set_shader_parameter("zaad", randf() * 40.0); m.set_shader_parameter("dik", 1.0 if k.a > .7 else 0.0)
	if is_bloed(k): m.shader = load("res://shaders/bloed.gdshader")      # bloed is geen brij
	var n := ding(self, c, p + normaal * (.008 + randf() * .008), m); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.scale = Vector3.ONE * .04
	if absf(normaal.y) < .9: n.basis = Basis(normaal.cross(Vector3.UP).normalized(), normaal, Vector3.UP).scaled(Vector3.ONE * .04)
	n.set_meta("b", n.basis.orthonormalized()); n.set_meta("s", .04); n.set_meta("lang", 1.6 if absf(normaal.y) < .9 else randf_range(.75, 1.0)); return n
static func groei(n: MeshInstance3D, d: float, mx: float) -> void: var s := minf(float(n.get_meta("s")) + d, mx); n.set_meta("s", s); n.basis = (n.get_meta("b") as Basis) * Basis.from_scale(Vector3(s, 1, s * float(n.get_meta("lang"))))
static func _op(id: int) -> void: 
	var n := instance_from_id(id) as Node
	if n: n.queue_free()
var door := Callable()
func spat(p: Vector3, k: Color, n := 40, kracht := 2.5, dik := .008) -> void:
	if door.is_valid(): door.call(p, k, n, kracht, dik)
	var d := bron(k, dik, n, 180.0); d.one_shot = true; d.explosiveness = 1.0; d.lifetime = .9; var m: ParticleProcessMaterial = d.process_material; m.direction = Vector3.UP; m.initial_velocity_min = .4; m.initial_velocity_max = kracht; d.position = to_local(p); d.emitting = true; get_tree().create_timer(2.0).timeout.connect(_op.bind(d.get_instance_id()))
static var _vt: ImageTexture
static func veer() -> ImageTexture:
	## donsveertje: schacht met baarden
	if _vt: return _vt
	var a := Image.create(64, 64, true, Image.FORMAT_RGBA8); a.fill(Color(1, 1, 1, 0))
	for y in 64: for x in 64:
		var v := y / 63.0; var u := (x - 31.5) / 31.5 - .25 * sin(v * 2.6) + .15; var br_ := .34 * sqrt(maxf(0.0, sin(clampf(v * 1.12, 0, 1) * PI))) * (1.0 if fmod(v * 21.0 + absf(u) * 9.0, 1.0) < .8 else .55); var d := 1.0 if absf(u) < br_ else 0.0
		if absf(u) < .035: d = 1.0
		a.set_pixel(x, y, Color(1, 1, 1, d) * Color(1, 1, 1, 1).lerp(Color(.75, .72, .65), clampf(1.0 - absf(u) * 9.0, 0, 1)))
	a.generate_mipmaps(); _vt = ImageTexture.create_from_image(a); return _vt
func veren(p: Vector3, k: Color, n := 24) -> void:
	var d := bron(k, .012, n, 180.0); d.one_shot = true; d.explosiveness = .8; d.lifetime = 3.2; var q := QuadMesh.new(); q.size = Vector2(.042, .042); d.draw_pass_1 = q; var s := StandardMaterial3D.new(); s.albedo_color = k; s.albedo_texture = veer(); s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; s.alpha_scissor_threshold = .4; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.billboard_keep_scale = true; s.roughness = .9; s.cull_mode = BaseMaterial3D.CULL_DISABLED; d.material_override = s
	var m: ParticleProcessMaterial = d.process_material; m.direction = Vector3.UP; m.initial_velocity_min = .4; m.initial_velocity_max = 1.5; m.gravity = Vector3(0, -.55, 0); m.damping_min = 1.0; m.damping_max = 2.0; m.turbulence_enabled = true; m.turbulence_noise_strength = .5; m.angle_min = 0; m.angle_max = 360; m.angular_velocity_min = -160; m.angular_velocity_max = 160; d.position = to_local(p); d.emitting = true; get_tree().create_timer(4.5).timeout.connect(_op.bind(d.get_instance_id()))
static func damp(o: Node3D, p: Vector3, k := Color(.8, .8, .75, .10), n := 14, op := .35) -> GPUParticles3D:
	var d := GPUParticles3D.new(); d.amount = n; d.lifetime = 2.2; var m := ParticleProcessMaterial.new(); m.direction = Vector3.UP; m.spread = 12; m.initial_velocity_min = op * .6; m.initial_velocity_max = op; m.gravity = Vector3.ZERO; m.scale_min = .5; m.scale_max = 1.6; m.turbulence_enabled = true; m.turbulence_noise_strength = .3; var gr := Gradient.new(); gr.set_color(0, Color(1, 1, 1, 0)); gr.add_point(.3, Color(1, 1, 1, 1)); gr.set_color(gr.get_point_count() - 1, Color(1, 1, 1, 0)); var gt := GradientTexture1D.new(); gt.gradient = gr; m.color_ramp = gt; d.process_material = m
	var q := QuadMesh.new(); q.size = Vector2(.16, .16); var s := StandardMaterial3D.new(); s.albedo_color = k; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.vertex_color_use_as_albedo = true; var g2 := GradientTexture2D.new(); g2.fill = GradientTexture2D.FILL_RADIAL; g2.fill_from = Vector2(.5, .5); g2.fill_to = Vector2(1, .5); var gg := Gradient.new(); gg.set_color(0, Color.WHITE); gg.set_color(1, Color(1, 1, 1, 0)); g2.gradient = gg; s.albedo_texture = g2; q.material = s; d.draw_pass_1 = q; d.position = p; o.add_child(d); return d
# ------------------------------------------------------------------ dingen
static func drol(o: Node, p: Vector3, s := 1.0) -> Node3D:
	var h := Node3D.new(); h.position = p; h.scale = Vector3.ONE * s; o.add_child(h)
	for i in 4: var c := TorusMesh.new(); var r := .052 - i * .013; c.inner_radius = maxf(.001, r - .026); c.outer_radius = r + .012; c.rings = 18; c.ring_segments = 10; ding(h, c, Vector3(sin(i * 2.0) * .006, .018 + i * .024, cos(i * 2.0) * .006), stof(STRONT, .32))
	return h
static func bord(o: Node, p: Vector3) -> Node3D:
	## gehaktbal, friet en een blaadje sla
	var h := Node3D.new(); h.position = p; o.add_child(h); ding(h, buis(.135, .085, .016, 28), Vector3(0, .008, 0), stof(Color(.86, .85, .81), .15)); ding(h, buis(.095, .095, .004, 28), Vector3(0, .017, 0), stof(Color(.78, .77, .73), .15)); ding(h, bol(.036), Vector3(-.045, .046, .02), stof(Color(.17, .075, .03), .5)); ding(h, bol(.05, .012), Vector3(-.045, .020, .02), stof(Color(.12, .05, .018), .2))
	var r := RandomNumberGenerator.new(); r.seed = 3
	for i in 26: ding(h, blok(Vector3(.009, .009, r.randf_range(.045, .07))), Vector3(.045 + r.randf_range(-.03, .03), .024 + i * .0011, r.randf_range(-.04, .04)), stof(Color(.80, .55, .16), .6), Vector3(r.randf_range(-.3, .3), r.randf() * TAU, 0))
	for i in 5: ding(h, bol(.026, .012), Vector3(-.05 + i * .012, .024, -.052 + i % 2 * .012), stof(Color(.16, .34, .05), .5), Vector3(r.randf(), r.randf() * 3, r.randf()))
	return h
static func glas(o: Node, p: Vector3, k: Color, vol: float) -> Node3D:
	var h := Node3D.new(); h.position = p; o.add_child(h); ding(h, buis(.036, .030, .13, 22), Vector3(0, .065, 0), stof(Color(.75, .82, .85, .20), .04)); var v := ding(h, buis(.032, .027, .118, 20), Vector3(0, .064, 0), stof(k, .08)); h.set_meta("vloei", v); vul(h, vol); return h
static func vul(h: Node3D, x: float) -> void: var v: MeshInstance3D = h.get_meta("vloei"); v.visible = x > .01; v.scale.y = maxf(.01, x); v.position.y = .006 + .059 * x
static func gebraden(o: Node, p: Vector3) -> Node3D:
	## geplukte parkiet: wordt bruiner met kleur()
	var h := Node3D.new(); h.position = p; o.add_child(h); var m := StandardMaterial3D.new(); m.albedo_color = Color(.78, .50, .40); m.roughness = .35; h.set_meta("m", m); ding(h, bol(.040), Vector3.ZERO, m, Vector3.ZERO, Vector3(.85, .85, 1.45)); ding(h, bol(.026), Vector3(0, .012, -.030), m, Vector3.ZERO, Vector3(1, .9, 1.1))
	for s in [-1, 1]: ding(h, buis(.007, .013, .055, 8), Vector3(s * .024, .018, .050), m, Vector3(.9, s * .3, 0)); ding(h, bol(.008), Vector3(s * .034, .036, .070), stof(Color(.82, .78, .66), .4)); ding(h, bol(.020), Vector3(s * .036, .004, -.012), m, Vector3.ZERO, Vector3(.45, .7, 1.6))
	return h
static func gaar(h: Node3D, x: float) -> void: var m: StandardMaterial3D = h.get_meta("m"); m.albedo_color = Color(.78, .50, .40).lerp(Color(.50, .23, .055), clampf(x * 1.6, 0, 1)).lerp(Color(.12, .045, .015), clampf(x * 1.6 - 1.0, 0, 1) * .75); m.roughness = lerpf(.45, .16, x)
class Vogel extends Node3D:
	## grasparkiet. Kleur is te veranderen, dat is later van belang
	var vl: Array = []; var kop_: Node3D; var lijf: StandardMaterial3D; var licht: StandardMaterial3D; var streep: StandardMaterial3D; var kl := 0.0; var vliegt := 0.0; var zit := randf() * 9.0; var bruin := 0.0
	func _init() -> void:
		var V := preload("res://scripts/nl_vies.gd"); lijf = StandardMaterial3D.new(); lijf.roughness = .75; licht = lijf.duplicate(); streep = lijf.duplicate(); verf(0.0); var pk := V.stof(Color(.72, .50, .30), .4); var zw := V.stof(Color(.015, .015, .015), .15)
		V.ding(self, V.bol(.034), Vector3(0, .050, 0), lijf, Vector3(-.65, 0, 0), Vector3(1, 1.75, 1)); V.ding(self, V.bol(.029), Vector3(0, .060, -.014), licht, Vector3(-.65, 0, 0), Vector3(.9, 1.4, .8)); V.ding(self, V.bol(.03), Vector3(0, .016, .062), lijf, Vector3(-.75, 0, 0), Vector3(.42, .13, 2.2)); V.ding(self, V.bol(.03), Vector3(0, .004, .076), licht, Vector3(-.75, 0, 0), Vector3(.20, .10, 2.8))
		kop_ = Node3D.new(); kop_.position = Vector3(0, .108, -.030); add_child(kop_); V.ding(kop_, V.bol(.027), Vector3.ZERO, licht); V.ding(kop_, V.buis(.001, .010, .022, 8), Vector3(0, -.006, -.029), pk, Vector3(-2.5, 0, 0)); V.ding(kop_, V.bol(.008), Vector3(0, .004, -.026), V.stof(Color(.75, .55, .55), .4))
		for s in [-1, 1]:
			V.ding(kop_, V.bol(.0052), Vector3(s * .021, .006, -.013), zw); V.ding(self, V.buis(.003, .003, .026, 6), Vector3(s * .012, .010, .002), pk)
			var w := Node3D.new(); w.position = Vector3(s * .028, .076, .0); add_child(w); vl.append(w); V.ding(w, V.bol(.03), Vector3(s * .004, -.016, .026), lijf, Vector3(-.62, 0, 0), Vector3(.20, .75, 1.75)); V.ding(w, V.bol(.03), Vector3(s * .004, -.040, .058), streep, Vector3(-.62, 0, 0), Vector3(.12, .42, 1.35))
			for i in 4: V.ding(w, V.bol(.03), Vector3(s * .0085, -.006 - i * .010, .010 + i * .012), streep, Vector3(-.62, 0, 0), Vector3(.075, .05, .55))
	func verf(b: float) -> void: bruin = b; lijf.albedo_color = Color(.93, .72, .03).lerp(Color(.17, .080, .030), b); streep.albedo_color = Color(.10, .10, .05).lerp(Color(.10, .045, .018), b); streep.roughness = lerpf(.8, .22, b); licht.albedo_color = Color(1.0, .86, .10).lerp(Color(.23, .115, .045), b); lijf.roughness = lerpf(.75, .22, b); licht.roughness = lijf.roughness
	func tik(dt: float) -> void:
		kl += dt
		for i in 2: var s := -1.0 if i == 0 else 1.0; vl[i].rotation = Vector3(0, s * .5 * vliegt, s * (1.35 + .85 * sin(kl * 46.0)) * vliegt)
		kop_.rotation = Vector3(sin(kl * 1.7 + zit) * .2, signf(sin(kl * .9 + zit)) * .7 * absf(sin(kl * .45 + zit)), .25 * sin(kl * .6 + zit)) * (1.0 - vliegt)
# ------------------------------------------------------------------ figuranten
class Figurant extends Node3D:
	## iemand met een vaste plek: staan, zitten, eten, kotsen, schrikken. Alles loopt vloeiend in elkaar over
	var mens; var klok := randf() * 9.0; var naam := ""; var zit := 0.0; var hap := 0.0; var kots := 0.0; var schrik := 0.0; var buig := 0.0; var kijk := 0.0; var knik := 0.0; var wijs := 0.0; var telefoon := 0.0; var lach := 0.0; var tafel := true; var slap := 0.0; var houd := 0.0
	var _h := {}
	func start(n: String, jas: Color, soort := 0.0, broek := Color(.5, .5, .55)) -> void: naam = n; mens = Mens.new(); add_child(mens); mens.maak(n, jas, soort, broek)
	func mond() -> Vector3: return global_transform * (mens.loc[4] * mens.maat + mens.B[4] * Vector3(0, .045, -.11) * mens.maat)
	func hand(i: int) -> Vector3: return global_transform * (mens.loc[7 + i * 3] * mens.maat + mens.B[7 + i * 3] * Vector3((-1 if i == 0 else 1) * .03, -.06, -.03))
	func _z(k: String, v: float, dt: float, s := 7.0) -> float: _h[k] = lerpf(_h.get(k, v), v, 1 - exp(-dt * s)); return _h[k]
	func tik(dt: float, cam := Vector3.INF) -> void:
		klok += dt; var m = mens; var ma: float = m.maat; var af := global_position.distance_to(cam) if cam != Vector3.INF else 1.0
		m.afstand(af)
		var z := _z("zit", zit, dt, 5.0); var ko := _z("kots", kots, dt, 9.0); var ha := _z("hap", hap, dt, 8.0); var sc := _z("schrik", schrik, dt, 11.0); var bu := _z("buig", buig, dt, 5.0); var wi := _z("wijs", wijs, dt); var te := _z("tel", telefoon, dt); var la := _z("lach", lach, dt); var ad := sin(klok * 1.7); var schok := sin(klok * 27.0) * ko * 2.4 + sin(klok * 13.0) * la * 2.2
		var y0: float = m.J[0].y * ma; var hp := Vector3(sin(klok * .4) * .012 * (1 - z), lerpf(y0, .56, z) - .02 * bu, lerpf(.0, .02, z) + bu * .10)
		m.romp(hp, Vector3(lerpf(0.0, 4.0, z) - 26.0 * bu * (1 - z) - 6.0 * ko, 0, 0), Vector3(ad * .5 - 9.0 * ko - 10.0 * bu + schok * .4, kijk * .08, 0), Vector3(ad * .8 - 13.0 * ko - 12.0 * bu + schok + 5.0 * sc, kijk * .14, 0), Vector3(knik - 16.0 * ko - 12.0 * bu + schok * .6 + 12.0 * sc + 7.0 * la, _z("kijk", kijk, dt, 4.0), sin(klok * .37) * 1.5))
		for i in 2:
			var s := -1.0 if i == 0 else 1.0
			m.been(i, Vector3(s * lerpf(.10, .13, z), .088, lerpf(0.0, -.42, z)), Vector3(s * .12, lerpf(.1, 1.0, z), -1), Basis(Vector3.UP, -s * .12))
			var rust := Vector3(s * (.20 * ma + .03), y0 - .07, -.07).lerp(Vector3(s * .21, .80 if tafel else .60, -.36 if tafel else -.24), z); var hb := Mens.handstand(i, Vector3(-s * .25 * z, -1 + .95 * z, -.15 - .85 * z), Vector3(-s * (1 - z), -z, 0)); var pl := Vector3(s * 1.0, -.7, .4)
			var mo: Vector3 = (m.loc[4] + m.B[4] * Vector3(0, .045, -.13)) * ma; var h := rust
			if i == 1:
				h = h.lerp(mo + Vector3(.045, -.045, -.05), ha); h = h.lerp(m.schouder(1) + Vector3(.02, .06, -.50), wi); h = h.lerp((m.loc[2] * ma) + Vector3(.09, .02, -.30), te)
				if ha > .4: hb = Mens.handstand(1, Vector3(-.7, .6, .2), Vector3(-.2, .1, 1))
				elif wi > .4: hb = Mens.handstand(1, Vector3(0, .1, -1), Vector3(0, -1, 0))
				elif te > .4: hb = Mens.handstand(1, Vector3(-.35, .5, -.8), Vector3(-.1, .8, .6))
			elif houd > 0.0 or _h.get("houd", 0.0) > .01:      # iets voor zich houden, de hand eronder
				var hd := _z("houd", houd, dt, 8.0); h = h.lerp((m.loc[2] * ma) + Vector3(-.05, -.02, -.33), hd)
				if hd > .4: hb = Mens.handstand(0, Vector3(.35, 0, -1), Vector3(0, 1, 0))
			h = h.lerp(rust + Vector3(s * .12, .0, .02), ko); h = h.lerp(m.schouder(i) + Vector3(s * .16, .16, -.26), sc)
			if slap > 0.0: h = m.schouder(i) + Vector3(s * (.03 + .05 * sin(klok * 1.1 + i)), .52, -.10 + .05 * sin(klok * 1.7)); hb = Mens.handstand(i, Vector3(0, 1, 0), Vector3(-s, 0, 0)); pl = Vector3(s, .2, .3)
			if sc > .5: hb = Mens.handstand(i, Vector3(0, 1, -.15), Vector3(0, .1, -1))
			m.arm(i, h, pl, hb)
		m.klaar(); m.ogen(dt)
