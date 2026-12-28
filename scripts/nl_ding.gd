extends Node3D
## Een los voorwerp dat kan staan, vliegen, omvallen en breken: kliko of tuinkabouter.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Bw := preload("res://scripts/nl_bouw.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const Vies := preload("res://scripts/nl_vies.gd")
enum S { STAAT, VRIJ, HAND, STUK }
var soort := "kliko"; var st := S.STAAT; var v := Vector3.ZERO; var draai := Vector3.ZERO; var thuis := Vector3.ZERO; var thuis_y := 0.0; var wie := 0; var gegooid := false; var geraakt := {}; var t := 0.0; var g; var id := 0; var m: MeshInstance3D; var op := 0.0
static var _kab: StandardMaterial3D
func maak(m_, s: String, p: Vector3, y: float, nr: int) -> void:
	g = m_; soort = s; id = nr; m = MeshInstance3D.new(); add_child(m); thuis = p; thuis_y = y
	if s == "kliko": m.mesh = Bw.stuk("kliko"); var k: Color = [Color(.045, .17, .07), Color(.13, .135, .14), Color(.035, .11, .28)][nr % 3]; m.set_instance_shader_parameter("verf_i", Vector4(k.r, k.g, k.b, 0))
	else:
		if _kab == null: _kab = StandardMaterial3D.new(); _kab.vertex_color_use_as_albedo = true; _kab.roughness = .38
		m.mesh = load("res://assets/slager/kabouter.res"); m.material_override = _kab
	terug()
func terug() -> void: st = S.STAAT; position = thuis; rotation = Vector3(0, thuis_y, 0); v = Vector3.ZERO; draai = Vector3.ZERO; visible = true; gegooid = false; geraakt = {}; m.position = Vector3.ZERO; t = 0.0
func half() -> float: return .52 if soort == "kliko" else .25
func breed() -> float: return .34 if soort == "kliko" else .11
func gooi(p: Vector3, v_: Vector3, van: int) -> void: st = S.VRIJ; position = p; v = v_; wie = van; gegooid = true; geraakt = {}; t = 0.0; draai = Vector3(v_.z, 0, -v_.x).normalized() * (-3.2 if soort == "kliko" else -9.0); m.position.y = -half()
func omver(v_: Vector3) -> void:
	if st == S.STUK: return
	if st == S.STAAT: position.y += half()
	st = S.VRIJ; m.position.y = -half(); v = v_; gegooid = false; t = 0.0; draai = Vector3(v_.z, randf_range(-1, 1), -v_.x).normalized() * -clampf(v_.length() * .9, 2.0, 8.0)
func breek() -> void:
	if st == S.STUK: return
	st = S.STUK; visible = false; g.spel.geluid_op("scherf", position, 4.0)
	for i in 9:
		var n := MeshInstance3D.new(); n.mesh = Vies.blok(Vector3(randf_range(.03, .09), .012, randf_range(.03, .08))); n.material_override = Vies.stof([Color(.52, .03, .025), Color(.05, .13, .34), Color(.78, .76, .70), Color(.72, .42, .30)][i % 4], .4); g.add_child(n); n.position = position + Vector3(randf_range(-.08, .08), randf_range(-.1, .2), randf_range(-.08, .08)); n.rotation = Vector3(randf(), randf(), randf()) * 6.0
		var w := n.create_tween().set_parallel(true); var e := n.position + Vector3(randf_range(-1.1, 1.1), 0, randf_range(-1.1, 1.1)) + v * .05; e.y = Wereld.hoogte(e) + .008; w.tween_property(n, "position:x", e.x, .5); w.tween_property(n, "position:z", e.z, .5); w.tween_property(n, "position:y", e.y, .5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); w.tween_property(n, "rotation", Vector3(0, randf() * TAU, 0), .5); w.chain().tween_interval(40.0); w.chain().tween_callback(n.queue_free)
func tik(dt: float) -> void:
	t += dt
	if st != S.VRIJ: return
	v.y -= 9.81 * dt; var np := position + v * dt
	if draai.length() > .01: basis = (Basis(draai.normalized(), draai.length() * dt) * basis).orthonormalized()
	var op_: float = basis.y.y; var r: float = lerpf(breed(), half(), absf(op_)); var gr: float = Wereld.hoogte(np) + r; var plat := Vector3(np.x, 0, np.z); var u: Vector3 = g.wereld.duw_stil(plat, breed()); var klap := 0.0
	if np.y < gr + 1.2 and u.distance_to(plat) > .001 and v.y < 9.0: var n := (u - plat).normalized(); klap = -Vector3(v.x, 0, v.z).dot(n); np.x = u.x; np.z = u.z; if klap > 0: v += n * klap * 1.3
	if np.y < gr:
		var vy := -v.y; klap = maxf(klap, vy); np.y = gr; v.y = vy * (.22 if soort == "kliko" else .3) if vy > 1.2 else 0.0; var f := exp(-dt * (5.0 if soort == "kliko" else 4.0)); v.x *= f * .92 if vy > 1.2 else f; v.z *= f * .92 if vy > 1.2 else f
		# omvallen tot hij plat ligt, of rechtop als hij bijna rechtop stond
		if absf(op_) > .93 and draai.length() < 1.5: draai = draai * exp(-dt * 8.0); basis = basis.slerp(Basis(Vector3.UP, basis.get_euler().y), minf(1.0, dt * 6.0)).orthonormalized()
		else: var naar := basis.y - Vector3.UP * op_; naar = naar.normalized() if naar.length() > .01 else Vector3.RIGHT; var as_ := basis.y.cross(naar); draai = (draai * exp(-dt * 5.0) + as_.normalized() * absf(op_) * 9.0 * dt * 4.0) if as_.length() > .001 and absf(op_) > .04 else draai * exp(-dt * 9.0)
	position = np
	if klap > 2.2:
		if soort == "kabouter" and klap > 3.6: breek(); return
		if t > .1: g.spel.geluid_op("klikoval" if soort == "kliko" else "scherf", position, clampf(-14 + klap * 2.0, -12, 3)); t = 0.0
	if v.length() < .12 and np.y <= gr + .01 and draai.length() < .15: st = S.STAAT; gegooid = false; position.y = gr; if op_ > .93: position.y = Wereld.hoogte(np); m.position.y = 0.0
