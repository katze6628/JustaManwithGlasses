extends Node3D
## Hond aan de lijn. Loopt een stukje voor zijn baasje uit, vier poten in echte looppas, snuffelt en kwispelt.
static var _r: Resource; static var _m = {}
const POOT := [Vector3(-.052, .315, -.155), Vector3(.052, .315, -.155), Vector3(-.052, .325, .195), Vector3(.052, .325, .195)]; const FASE := [0.0, .5, .75, .25]      # links voor, rechts voor, links achter, rechts achter
var maat := 1.0; var romp: Node3D; var kop: Node3D; var staart: Node3D; var pt := []; var fase := randf(); var p := Vector2.INF; var dir := Vector2(0, -1); var v := 0.0; var klok := randf() * 9; var snuif := 0.0; var snuif_t := 4.0; var lijn: MeshInstance3D; var im := ImmediateMesh.new(); var h := 0.0
static func _mat(k: int) -> ShaderMaterial:
	if not _m.has(k):
		var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial;\n#include \"res://shaders/nl_tex.gdshaderinc\"\nuniform vec3 vacht1 : source_color; uniform vec3 vacht2 : source_color; varying vec3 q; void vertex(){ q=VERTEX; } void fragment(){ float s=vn(q.xy*vec2(260.,90.)+q.z*210.)*.6+vn(q.zy*vec2(120.,300.))*.4; float w=smoothstep(.45,.62,fbm(q.xz*7.+q.y*5.+3.)); vec3 k=mix(vacht1,vacht2,w)*(.62+.7*s); ALBEDO=k*(1.-.25*nl_nat); ROUGHNESS=.8; SPECULAR=.3; }"
		var kl: Array = [[Color(.62, .47, .28), Color(.70, .57, .38)], [Color(.80, .77, .70), Color(.30, .17, .09)], [Color(.10, .088, .078), Color(.15, .125, .105)]][k]; m.set_shader_parameter("vacht1", kl[0]); m.set_shader_parameter("vacht2", kl[1]); _m[k] = m
	return _m[k]
func _deel(n: String, o: Node3D, p_: Vector3, k: int) -> Node3D:
	var x := MeshInstance3D.new(); x.mesh = _r.get_meta(n); x.position = p_; x.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	if k < 0: var s := StandardMaterial3D.new(); s.albedo_color = Color(.02, .018, .018); s.roughness = .2; x.material_override = s
	else: x.material_override = _mat(k)
	o.add_child(x); return x
func maak(k: int) -> void:
	if not _r: _r = load("res://assets/nl/hond.res")
	maat = [1.32, .72, 1.12][k]; top_level = true; romp = Node3D.new(); add_child(romp); _deel("romp", romp, Vector3.ZERO, k); kop = _deel("kop", romp, Vector3(0, .505, -.315), k); _deel("neus", kop, Vector3.ZERO, -1); staart = _deel("staart", romp, Vector3(0, .42, .27), k)
	for i in 4: pt.append([_deel("boven", self, Vector3.ZERO, k), _deel("onder", self, Vector3.ZERO, k)])
	scale = Vector3.ONE * maat; lijn = MeshInstance3D.new(); lijn.mesh = im; lijn.top_level = true; add_child(lijn); var lm := StandardMaterial3D.new(); lm.albedo_color = Color(.25, .03, .03); lm.roughness = .7; lm.cull_mode = BaseMaterial3D.CULL_DISABLED; lijn.material_override = lm
var aai := 0.0; var aai_bij := Vector2.INF      # iemand aait hem: hij komt ernaartoe, gaat zitten en kwispelt
var til := 0.0; var til_wil := 0.0      # achterpoot omhoog
func volg(w, dt: float) -> void:
	klok += dt; var ri := Vector2(-w.dir.y, w.dir.x); snuif_t -= dt
	if snuif_t < 0: snuif_t = randf_range(3, 9) if snuif > .5 else randf_range(1.2, 3.0); snuif = 0.0 if snuif > .5 else 1.0
	var doel: Vector2 = w.p + ri * (.42 + sin(klok * .5) * .10) + w.dir * (.75 - .35 * snuif + sin(klok * .33) * .25)
	aai = move_toward(aai, 1.0 if aai_bij != Vector2.INF else 0.0, dt * 1.8)
	if aai_bij != Vector2.INF: snuif = 0.0; doel = aai_bij + (w.p - aai_bij).normalized() * minf(.62, aai_bij.distance_to(w.p) * .5)
	if p == Vector2.INF or p.distance_to(w.p) > 4.0: p = doel; dir = w.dir
	var d := doel - p; var wv := clampf(d.length() * 2.2, 0, 2.6) if d.length() > .06 or w.v > .2 else 0.0; v = lerpf(v, wv, 1 - exp(-dt * 5))
	if v > .08 and d.length() > .02: dir = Vector2.from_angle(lerp_angle(dir.angle(), d.angle() if d.length() > .12 else w.dir.angle(), 1 - exp(-dt * 5)))
	if aai_bij != Vector2.INF and d.length() < .3: dir = Vector2.from_angle(lerp_angle(dir.angle(), (aai_bij - p).angle(), 1 - exp(-dt * 7)))
	var st := dir * minf(v * dt, d.length() + .02); p += st; h = lerpf(h, load("res://scripts/nl_wereld.gd").hoogte(Vector3(p.x, 0, p.y)), 1 - exp(-dt * 10)); global_transform = Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.y)).scaled(Vector3.ONE * maat), Vector3(p.x, h, p.y))
	var pas := .40 + minf(v / maat, 2.0) * .13; fase = fposmod(fase + st.length() / (pas * maat), 1.0); var e := clampf(v * 4.0, 0, 1); var s := snuif * (1.0 - clampf(v - 1.0, 0, 1))
	romp.position = Vector3(0, sin(fase * TAU * 2.0) * .006 * e - .01 * s, 0); romp.rotation = Vector3(-.10 * s + sin(fase * TAU * 2.0 + 1.0) * .012 * e, sin(fase * TAU) * .035 * e, sin(fase * TAU) * .03 * e); kop.rotation = Vector3(lerpf(.08 + sin(fase * TAU * 2.0) * .04 * e, -1.05 + sin(klok * 9.0) * .05, s), sin(klok * .8) * .35 + sin(klok * 2.9) * .2 * s, 0); kop.position = Vector3(0, .505, -.315).lerp(Vector3(0, .40, -.355), s); staart.rotation = Vector3(-.35, sin(klok * (9.0 if s < .5 else 13.0)) * .55, 0)
	if aai > 0.0: var za := aai * (1.0 - e); romp.rotation.x += .34 * za; romp.position.y -= .05 * za; kop.rotation = kop.rotation.lerp(Vector3(.10 + sin(klok * 3.0) * .05, sin(klok * 2.1) * .12, sin(klok * 1.3) * .22), aai); staart.rotation.y = lerpf(staart.rotation.y, sin(klok * 17.0) * .75, aai)
	til = move_toward(til, til_wil, dt * 3.0); romp.rotation.z += -signf(POOT[2].x) * .22 * til
	for i in 4:
		var f := fposmod(fase + FASE[i], 1.0); var z := 0.0; var y := 0.0
		if f < .62: z = lerpf(-.5, .5, f / .62) * pas * .62      # aan de grond: precies zo snel naar achteren als het lijf vooruit gaat
		else: var q := (f - .62) / .38; z = lerpf(.5, -.5, q * q * (3 - 2 * q)) * pas * .62; y = sin(q * PI) * .055
		if i == 2 and til > 0.0: z = 0.0; y = 0.0
		var o: Vector3 = romp.transform * POOT[i]; var t := Vector3(POOT[i].x, .163 - .150 + y * e, POOT[i].z + z * e + (.01 if i < 2 else .035)); if i == 2: t += Vector3(signf(POOT[2].x) * .16, .13, .05) * til
		var dd := t - o; var L := clampf(dd.length(), .05, .303); dd = dd.normalized(); var knie := Vector3(0, 0, 1.0 if i < 2 else -1.0); knie = (knie - dd * knie.dot(dd)).normalized(); var c := clampf((.155 * .155 + L * L - .15 * .15) / (2 * .155 * L), -1, 1); var mid := o + dd * .155 * c + knie * .155 * sqrt(1 - c * c)
		pt[i][0].transform = Transform3D(_langs(mid - o), o); pt[i][1].transform = Transform3D(_langs(o + dd * L - mid), mid)
	# lijn: hangt door zolang hij niet strak staat
	im.clear_surfaces()
	if w.af < 45.0:
		var a: Vector3 = w.n.global_transform * (w.deel.get("hand", Vector3(.25, .85, -.1)) + Vector3(0, -.05, -.02)); var b: Vector3 = romp.global_transform * Vector3(0, .475, -.27); var door := maxf(0.0, 1.35 - a.distance_to(b)) * .42; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 13: var t := i / 12.0; var q := a.lerp(b, t) - Vector3(0, door * 4.0 * t * (1 - t), 0); im.surface_add_vertex(q + Vector3(0, .006, 0)); im.surface_add_vertex(q - Vector3(0, .006, 0))
		im.surface_end()
static func _langs(d: Vector3) -> Basis: var y := -d.normalized(); var x := (Vector3.RIGHT - y * y.x).normalized(); return Basis(x, y, x.cross(y))
