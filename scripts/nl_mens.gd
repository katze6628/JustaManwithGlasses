extends Node3D
## Lichaam van een buurtbewoner: zelfde skelet en rekenwijze als de vechters, maar zonder wonden en veren, zodat er veel tegelijk kunnen.
## Alles in de eigen ruimte van deze node: kijkt naar -Z, links = -X. Maten in meters.
const F := preload("res://scripts/fighter.gd"); const M := preload("res://scripts/moves.gd")
const NAMEN := ["anja", "sanne", "truus", "naomi", "mei", "henk", "mehmet", "daan"]
static var _mat = {}; static var _mesh = {}
var J: PackedVector3Array; var maat := 1.0; var skel: Skeleton3D; var mi: MeshInstance3D; var ver_: MeshInstance3D; var hand := []; var B: Array[Basis] = []; var HB: Array[Basis] = []; var F0: Array[Basis] = []; var loc: Array[Vector3] = []; var heup := Vector3.ZERO; var dichtbij := true; var knip := 1.0; var naam := ""
static func laad(n: String) -> ArrayMesh:
	if not _mesh.has(n): _mesh[n] = load("res://assets/mens/buurt_%s.res" % n)
	return _mesh[n]
static func _materiaal(o: Dictionary, mesh: ArrayMesh, n: String) -> Material:
	var k := "%s|%s|%s" % [o.mat, o.tex, n if o.mat in ["huid", "haar", "hand_open"] else ""]
	if o.has("wimper"): k += "w"
	if _mat.has(k): return _mat[k]
	var m := ShaderMaterial.new(); var t = F.tx(o.tex) if o.tex != "-" else null
	match o.mat:
		"huid", "hand_open", "hand_greep":
			m.shader = load("res://shaders/huid.gdshader"); m.set_shader_parameter("aan", 0.0); m.set_shader_parameter("stub", mesh.get_meta("stub")); m.set_shader_parameter("oog", mesh.get_meta("oog")); m.set_shader_parameter("wallen", .15); var j: PackedVector3Array = mesh.get_meta("joints"); m.set_shader_parameter("elb", PackedVector3Array([j[6], j[9]])); m.set_shader_parameter("bloot", Vector2(1, 1)); m.set_shader_parameter("hand", 0.0 if o.mat == "huid" else 1.0)
		"jas", "muts": m.shader = load("res://shaders/nl_jas.gdshader"); m.set_shader_parameter("muts", 1.0 if o.mat == "muts" else 0.0)
		"stof", "schoen":
			m.shader = load("res://shaders/nl_broek.gdshader"); m.set_shader_parameter("schoen", 1.0 if o.mat == "schoen" else 0.0); var nn = F.tx(o.get("norm", "-"))
			if nn: m.set_shader_parameter("reli", nn); m.set_shader_parameter("relief", 1.0)
		"oog": m.shader = load("res://shaders/oog.gdshader"); m.set_shader_parameter("oog_y", mesh.get_meta("oog").y); m.set_shader_parameter("rood", .1)
		"haar": m.shader = load("res://shaders/haar.gdshader"); var q: Array = o.kl; m.set_shader_parameter("kl", Vector3(q[0], q[1], q[2])); m.set_shader_parameter("grens", .8 if o.has("wimper") else .45); m.set_shader_parameter("kap", 1.0 if o.has("kap") else 0.0)
	m.set_shader_parameter("kleur", t); _mat[k] = m; return m
func maak(n: String, jas: Color, soort: float, broek: Color) -> void:
	naam = n; var mesh := laad(n); J = mesh.get_meta("joints"); maat = mesh.get_meta("maat"); skel = Skeleton3D.new(); add_child(skel); skel.scale = Vector3.ONE * maat; loc.resize(17); F0.resize(17)
	for i in 17:
		skel.add_bone(F.BONES[i])
		if F.PARENT[i] >= 0: skel.set_bone_parent(i, F.PARENT[i])
		var o: Vector3 = J[i] - (J[F.PARENT[i]] if F.PARENT[i] >= 0 else Vector3.ZERO); skel.set_bone_rest(i, Transform3D(Basis(), o)); skel.set_bone_pose_position(i, o); B.append(Basis())
	for i in 12: skel.add_bone(F.BONES[17 + i]); skel.set_bone_rest(17 + i, Transform3D(Basis(), J[F.HULP[i]])); skel.set_bone_pose_position(17 + i, J[F.HULP[i]]); HB.append(Basis())
	for q in [[5, 6, -1], [6, 7, -1], [8, 9, -1], [9, 10, -1], [11, 12, 1], [12, 13, 1], [14, 15, 1], [15, 16, 1]]:
		var d: Vector3 = (J[q[1]] - J[q[0]]).normalized(); F0[q[0]] = _frame(d, d.cross(Vector3(0, 0, q[2])).normalized()).transposed()
	mi = _deel(mesh, mesh.get_meta("delen"), mesh); ver_ = _deel(mesh.get_meta("ver"), mesh.get_meta("delen_ver"), mesh); ver_.visible = false
	for k in ["open", "greep"]: hand.append(_deel(mesh.get_meta(k), mesh.get_meta("delen_hand"), mesh))
	hand[1].visible = false
	for q in [mi, ver_]: q.set_instance_shader_parameter("jas", Vector4(jas.r, jas.g, jas.b, soort)); q.set_instance_shader_parameter("broek", Vector4(broek.r, broek.g, broek.b, 1)); q.set_instance_shader_parameter("uitdr", Vector4.ZERO)
	heup = J[0]
func _deel(m: ArrayMesh, delen: Array, bron: ArrayMesh) -> MeshInstance3D:
	var x := MeshInstance3D.new(); x.mesh = m; skel.add_child(x)
	if mi: x.skin = mi.skin
	else: x.skin = skel.create_skin_from_rest_transforms()
	x.skeleton = NodePath(".."); x.extra_cull_margin = 1.0; x.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for i in delen.size(): x.set_surface_override_material(i, _materiaal(delen[i], bron, naam))
	return x
func afstand(d: float) -> void:
	var na := d < 17.0
	if na == dichtbij: return
	dichtbij = na; mi.visible = na; ver_.visible = not na; hand[0].visible = na and not greep_; hand[1].visible = na and greep_
var greep_ := false
func greep(aan: bool) -> void:
	if aan == greep_: return
	greep_ = aan; hand[0].visible = dichtbij and not aan; hand[1].visible = dichtbij and aan
static func eu(v: Vector3) -> Basis: return Basis.from_euler(v * (PI / 180.0))
static func _frame(d: Vector3, h: Vector3) -> Basis: return Basis(h, d, h.cross(d))
func _limb(i: int, a: Vector3, t: Vector3, pole: Vector3) -> void:
	var l1 := (J[i + 1] - J[i]).length(); var l2 := (J[i + 2] - J[i + 1]).length(); var d := t - a; var L := clampf(d.length(), .12, (l1 + l2) * .998); var n := d.normalized(); var p := pole - n * pole.dot(n)
	if p.length() < .01: p = Vector3(0, 0, 1) - n * n.z
	p = p.normalized(); var c := clampf((l1 * l1 + L * L - l2 * l2) / (2 * l1 * L), -1, 1); var mid := a + n * l1 * c + p * l1 * sqrt(1 - c * c); var end := a + n * L; var h := p.cross(n); B[i] = _frame((mid - a).normalized(), h) * F0[i]; B[i + 1] = _frame((end - mid).normalized(), h) * F0[i + 1]
## romp in graden: bekken, rug en borst stapelen; hoofd staat los ten opzichte van de node. hp = heuppunt in meters
func romp(hp: Vector3, bekken: Vector3, rug: Vector3, borst: Vector3, hoofd: Vector3) -> void:
	heup = hp / maat; B[0] = eu(bekken); B[1] = B[0] * eu(rug); B[2] = B[1] * eu(borst); B[4] = eu(hoofd); B[3] = Basis(B[2].get_rotation_quaternion().slerp(B[4].get_rotation_quaternion(), .5))
	loc[0] = heup; loc[1] = heup + B[0] * (J[1] - J[0]); loc[2] = loc[1] + B[1] * (J[2] - J[1]); loc[5] = loc[2] + B[2] * (J[5] - J[2]); loc[8] = loc[2] + B[2] * (J[8] - J[2]); loc[11] = heup + B[0] * (J[11] - J[0]); loc[14] = heup + B[0] * (J[14] - J[0])
func schouder(i: int) -> Vector3: return loc[5 + i * 3] * maat
func heupkop(i: int) -> Vector3: return loc[11 + i * 3] * maat
func arm(i: int, doel: Vector3, pole: Vector3, h = null) -> void:
	var b := 5 + i * 3; _limb(b, loc[b], doel / maat, pole); B[b + 2] = B[b + 1] if h == null else h
func been(i: int, enkel: Vector3, pole: Vector3, voet: Basis) -> void:
	var b := 11 + i * 3; _limb(b, loc[b], enkel / maat, pole); B[b + 2] = voet
static func handstand(i: int, vingers: Vector3, palm: Vector3) -> Basis:
	## hand met de vingers in richting D en de handpalm naar p
	var s := .70710678; var sg := -1.0 if i == 0 else 1.0; var D0 := Vector3(sg * s, -s, 0); var p0 := Vector3(-sg * s, -s, 0); var D := vingers.normalized(); var p := (palm - D * palm.dot(D)).normalized(); return Basis(D, p, D.cross(p)) * Basis(D0, p0, D0.cross(p0)).transposed()
func klaar() -> void:
	## alles naar het skelet schrijven
	for i in 17:
		if i in [0, 1, 2, 5, 8, 11, 14]: pass
		else: loc[i] = loc[F.PARENT[i]] + B[F.PARENT[i]] * (J[i] - J[F.PARENT[i]])
		var pb: Basis = B[F.PARENT[i]] if F.PARENT[i] >= 0 else Basis(); skel.set_bone_pose_rotation(i, (pb.transposed() * B[i]).get_rotation_quaternion())
	skel.set_bone_pose_position(0, heup)
	for s in 2:
		var a := 5 + s * 3; var o := s * 4; var d0 := (J[a + 1] - J[a]).normalized(); var d := (B[2].transposed() * (B[a] * d0)).normalized(); var arc := Quaternion(d0, d) if d0.dot(d) > -.999 else Quaternion.IDENTITY; var qa := B[a].get_rotation_quaternion(); var qf := B[a + 1].get_rotation_quaternion(); var qs := (B[2].get_rotation_quaternion() * arc).normalized()
		HB[o] = Basis(qs); HB[o + 1] = Basis(qs.slerp(qa, .5)); HB[o + 2] = Basis(qa.slerp(qf, .5)); HB[o + 3] = Basis(qf.slerp(B[a + 2].get_rotation_quaternion(), .75)); var t := 11 + s * 3; HB[8 + s] = Basis(B[t].get_rotation_quaternion().slerp(B[t + 1].get_rotation_quaternion(), .5)); HB[10 + s] = Basis(B[0].get_rotation_quaternion().slerp(B[t].get_rotation_quaternion(), .5))
	for i in 12: skel.set_bone_pose_position(17 + i, loc[F.HULP[i]]); skel.set_bone_pose_rotation(17 + i, HB[i].get_rotation_quaternion())
func ogen(dt: float) -> void:
	knip -= dt
	if knip < .15 and dichtbij: mi.set_instance_shader_parameter("uitdr", Vector4(1, 1, 0, 0) * clampf(1.0 - absf(knip) / .08, 0, 1))
	if knip < -.1: knip = randf_range(1.8, 6.0)
