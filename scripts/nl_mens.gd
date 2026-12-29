extends Node3D
## Lichaam van een buurtbewoner: zelfde skelet en rekenwijze als de vechters, maar zonder wonden en veren, zodat er veel tegelijk kunnen.
## Alles in de eigen ruimte van deze node: kijkt naar -Z, links = -X. Maten in meters.
const F := preload("res://scripts/fighter.gd"); const M := preload("res://scripts/moves.gd")
const NAMEN := ["anja", "sanne", "truus", "naomi", "mei", "henk", "mehmet", "daan"]      # bewoners: een huis, een dag, een verleden
const VREEMD := ["els", "lotte", "aisha", "kees", "winston", "bram"]      # voorbijgangers: een eigen gezicht en stem, maar ze wonen hier niet
const OMAS := ["corrie", "nel", "dina"]      # staan aan de stoeprand, zie nl_oma.gd
const LOPERS := NAMEN + VREEMD; const IEDEREEN := LOPERS + OMAS + ["vera", "gerda"]; const MANNEN := ["henk", "mehmet", "daan", "kees", "winston", "bram"]
static var _mat = {}; static var _mesh = {}
var J: PackedVector3Array; var maat := 1.0; var skel: Skeleton3D; var mi: MeshInstance3D; var ver_: MeshInstance3D; var hand := []; var B: Array[Basis] = []; var HB: Array[Basis] = []; var F0: Array[Basis] = []; var loc: Array[Vector3] = []; var heup := Vector3.ZERO; var dichtbij := true; var knip := 1.0; var naam := ""
static func laad(n: String) -> ArrayMesh:
	if not _mesh.has(n): _mesh[n] = load("res://assets/mens/buurt_%s.res" % n)
	return _mesh[n]
static func _materiaal(o: Dictionary, mesh: ArrayMesh, n: String) -> Material:
	var k := "%s|%s|%s" % [o.mat, o.tex, n if o.mat in ["huid", "haar", "hand_open"] else ""]
	if o.has("krul") or o.has("snor"): k += "k%s" % o.has("snor")
	if o.has("wimper"): k += "w"
	if _mat.has(k): return _mat[k]
	if o.mat in ["bril", "glas"]:
		var b := StandardMaterial3D.new(); b.cull_mode = BaseMaterial3D.CULL_DISABLED; b.albedo_color = Color(.012, .012, .014); b.roughness = .24
		if o.mat == "glas": b.albedo_color = Color(.8, .88, .9, .06); b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; b.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		_mat[k] = b; return b
	var m := ShaderMaterial.new(); var t = F.tx(o.tex) if o.tex != "-" else null
	match o.mat:
		"huid", "hand_open", "hand_greep":
			m.shader = load("res://shaders/huid.gdshader"); m.set_shader_parameter("aan", 0.0); m.set_shader_parameter("stub", mesh.get_meta("stub")); m.set_shader_parameter("oog", mesh.get_meta("oog")); m.set_shader_parameter("wallen", .55 if n == "jebbe" else .15); m.set_shader_parameter("blos", mesh.get_meta("blos", 0.0)); m.set_shader_parameter("stubkl", mesh.get_meta("stubkl", Vector3(.06, .045, .035))); var j: PackedVector3Array = mesh.get_meta("joints"); m.set_shader_parameter("elb", PackedVector3Array([j[6], j[9]])); m.set_shader_parameter("bloot", Vector2(1, 1)); m.set_shader_parameter("hand", 0.0 if o.mat == "huid" else 1.0); var mo := _mondy(mesh) if o.mat == "huid" else Vector2.ZERO; m.set_shader_parameter("mondy", mo.x); m.set_shader_parameter("mondz", mo.y)
		"jas", "muts": m.shader = load("res://shaders/nl_jas.gdshader"); m.set_shader_parameter("muts", 1.0 if o.mat == "muts" else 0.0)
		"stof", "schoen":
			m.shader = load("res://shaders/nl_broek.gdshader"); m.set_shader_parameter("schoen", 1.0 if o.mat == "schoen" else 0.0); var nn = F.tx(o.get("norm", "-"))
			if nn: m.set_shader_parameter("reli", nn); m.set_shader_parameter("relief", 1.0)
		"oog": m.shader = load("res://shaders/oog.gdshader"); var om_: Vector3 = mesh.get_meta("oog"); m.set_shader_parameter("oogp", Vector3(absf(om_.x), om_.y, -.0791)); m.set_shader_parameter("oog_y", mesh.get_meta("oog").y); m.set_shader_parameter("rood", .1)
		"haar": m.shader = load("res://shaders/haar.gdshader"); var q: Array = o.kl; m.set_shader_parameter("kl", Vector3(q[0], q[1], q[2])); m.set_shader_parameter("grens", .8 if o.has("wimper") else .45); m.set_shader_parameter("kap", 1.0 if o.has("kap") else 0.0); m.set_shader_parameter("kleur", t); preload("res://scripts/nl_haar.gd").erop(m, Vector3(q[0], q[1], q[2]), o)
	m.set_shader_parameter("kleur", t); _mat[k] = m; return m
static func _mondy(mesh: ArrayMesh) -> Vector2:
	## hoogte van de lijn tussen de lippen: daar kijken de huidvlakjes recht omhoog en recht omlaag naar elkaar
	var a: Array = mesh.surface_get_arrays(0); var P: PackedVector3Array = a[0]; var N: PackedVector3Array = a[1]; var oy: float = mesh.get_meta("oog").y; var s := 0.0; var n := 0
	for i in P.size(): if absf(P[i].x) < .005 and absf(N[i].y) > .93 and P[i].y > oy - .082 and P[i].y < oy - .058 and P[i].z < -.088: s += P[i].y; n += 1
	if n < 3: return Vector2.ZERO
	var y := s / n; var z := 0.0
	for i in P.size(): if absf(P[i].x) < .006 and absf(P[i].y - y) < .009: z = minf(z, P[i].z)
	return Vector2(y, z)      # en hoe ver de lippen naar voren steken
func maak(n: String, jas: Color, soort: float, broek: Color) -> void:
	naam = n; var mesh := laad(n); J = mesh.get_meta("joints"); maat = mesh.get_meta("maat"); skel = Skeleton3D.new(); add_child(skel); skel.scale = Vector3.ONE * maat; loc.resize(17); F0.resize(17)
	for i in 17:
		skel.add_bone(F.BONES[i])
		if F.PARENT[i] >= 0: skel.set_bone_parent(i, F.PARENT[i])
		var o: Vector3 = J[i] - (J[F.PARENT[i]] if F.PARENT[i] >= 0 else Vector3.ZERO); skel.set_bone_rest(i, Transform3D(Basis(), o)); skel.set_bone_pose_position(i, o); B.append(Basis())
	for i in 12: skel.add_bone(F.BONES[17 + i]); skel.set_bone_rest(17 + i, Transform3D(Basis(), J[F.HULP[i]])); skel.set_bone_pose_position(17 + i, J[F.HULP[i]]); HB.append(Basis())
	for i in 2: skel.add_bone(["breukL", "breukR"][i]); skel.set_bone_rest(29 + i, Transform3D(Basis(), J[12 + i * 3])); skel.set_bone_pose_position(29 + i, J[12 + i * 3])
	for q in [[5, 6, -1], [6, 7, -1], [8, 9, -1], [9, 10, -1], [11, 12, 1], [12, 13, 1], [14, 15, 1], [15, 16, 1]]:
		var d: Vector3 = (J[q[1]] - J[q[0]]).normalized(); F0[q[0]] = _frame(d, d.cross(Vector3(0, 0, q[2])).normalized()).transposed()
	mi = _deel(mesh, mesh.get_meta("delen"), mesh); ver_ = _deel(mesh.get_meta("ver"), mesh.get_meta("delen_ver"), mesh); ver_.visible = false
	for k in ["open", "greep"]: hand.append(_deel(mesh.get_meta(k), mesh.get_meta("delen_hand"), mesh))
	hand[1].visible = false
	for q in [mi, ver_]: q.set_instance_shader_parameter("jas", Vector4(jas.r, jas.g, jas.b, soort)); q.set_instance_shader_parameter("broek", Vector4(broek.r, broek.g, broek.b, 1)); q.set_instance_shader_parameter("uitdr", Vector4.ZERO)
	heup = J[0]
func leen(j: PackedVector3Array, m: float) -> void:
	## alleen rekenen, zonder eigen lijf: voor Jebbe achter het stuur
	J = j; maat = m; loc.resize(17); F0.resize(17); B.resize(17); HB.resize(12)
	for i in 17: B[i] = Basis()
	for i in 12: HB[i] = Basis()
	for q in [[5, 6, -1], [6, 7, -1], [8, 9, -1], [9, 10, -1], [11, 12, 1], [12, 13, 1], [14, 15, 1], [15, 16, 1]]:
		var d: Vector3 = (J[q[1]] - J[q[0]]).normalized(); F0[q[0]] = _frame(d, d.cross(Vector3(0, 0, q[2])).normalized()).transposed()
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
		elif i in [13, 16] and breuk[(i - 13) / 3] != Vector3.ZERO:      # gebroken scheenbeen: eerst tot de breuk, dan verder in een andere richting
			var bk := (i - 13) / 3; var d_: Vector3 = J[i] - J[i - 1]; loc[i] = loc[i - 1] + B[i - 1] * d_ * BREUKPLEK + Bb[bk] * d_ * (1.0 - BREUKPLEK)
		else: loc[i] = loc[F.PARENT[i]] + B[F.PARENT[i]] * (J[i] - J[F.PARENT[i]])
		if not skel: continue
		var pb: Basis = B[F.PARENT[i]] if F.PARENT[i] >= 0 else Basis(); skel.set_bone_pose_rotation(i, (pb.transposed() * B[i]).get_rotation_quaternion())
	if not skel: return
	skel.set_bone_pose_position(0, heup)
	for s in 2:
		var a := 5 + s * 3; var o := s * 4; var d0 := (J[a + 1] - J[a]).normalized(); var d := (B[2].transposed() * (B[a] * d0)).normalized(); var arc := Quaternion(d0, d) if d0.dot(d) > -.999 else Quaternion.IDENTITY; var qa := B[a].get_rotation_quaternion(); var qf := B[a + 1].get_rotation_quaternion(); var qs := (B[2].get_rotation_quaternion() * arc).normalized()
		HB[o] = Basis(qs); HB[o + 1] = Basis(qs.slerp(qa, .5)); HB[o + 2] = Basis(qa.slerp(qf, .5)); HB[o + 3] = Basis(qf.slerp(B[a + 2].get_rotation_quaternion(), .75)); var t := 11 + s * 3; HB[8 + s] = Basis(B[t].get_rotation_quaternion().slerp(B[t + 1].get_rotation_quaternion(), .5)); HB[10 + s] = Basis(B[0].get_rotation_quaternion().slerp(B[t].get_rotation_quaternion(), .5))
	for i in 12: skel.set_bone_pose_position(17 + i, loc[F.HULP[i]]); skel.set_bone_pose_rotation(17 + i, HB[i].get_rotation_quaternion())
	_breuken()
const BREUKPLEK := .43
var breuk := [Vector3.ZERO, Vector3.ZERO]; var Bb: Array[Basis] = [Basis(), Basis()]; var eigen := {}
func _breuken() -> void:
	for k in 2:
		var i := 12 + k * 3; var d: Vector3 = J[i + 1] - J[i]; var r: Basis = B[i]
		if breuk[k] != Vector3.ZERO: r = Bb[k]
		skel.set_bone_pose_position(29 + k, loc[i] + B[i] * d * BREUKPLEK - r * d * BREUKPLEK); skel.set_bone_pose_rotation(29 + k, r.get_rotation_quaternion())
func breukpunt(k: int) -> Vector3: var i := 12 + k * 3; return (loc[i] + B[i] * (J[i + 1] - J[i]) * BREUKPLEK) * maat
func eigen_huid() -> void:
	## eigen kopie van huid en kleding, zodat letsel alleen op dit lijf zit
	if eigen.size(): return
	eigen = {"huid": [], "stof": []}
	for m in [mi, ver_]:
		for i in m.mesh.get_surface_count():
			var q = m.get_surface_override_material(i)
			if not q is ShaderMaterial: continue
			var pad: String = q.shader.resource_path.get_file()
			if pad in ["huid.gdshader", "nl_jas.gdshader", "nl_broek.gdshader"]:
				q = q.duplicate(); m.set_surface_override_material(i, q); eigen["huid" if pad == "huid.gdshader" else "stof"].append(q)
				if pad == "huid.gdshader": q.set_shader_parameter("aan", 1.0)
# ------------------------------------------------------------------ zwaar letsel: hoofd eraf, vingers en onderarm gebroken
const KAP := 1.522; static var _niets: ShaderMaterial
var vk := [Vector4.ZERO, Vector4.ZERO]; var armknik := [Vector3.ZERO, Vector3.ZERO]
func kap(alleen_hoofd: bool) -> void:
	eigen_huid()
	if not _niets: _niets = ShaderMaterial.new(); _niets.shader = Shader.new(); _niets.shader.code = "shader_type spatial; void fragment(){ discard; }"
	for q in eigen.huid: q.set_shader_parameter("kap", Vector2(2.0 if alleen_hoofd else 1.0, KAP))
	for x in [[mi, "delen"], [ver_, "delen_ver"]]:
		var l: Array = laad(naam).get_meta(x[1])
		for i in l.size(): if (l[i].mat in ["oog", "haar", "bril", "glas", "muts"]) != alleen_hoofd and l[i].mat != "huid": x[0].set_surface_override_material(i, _niets)
	if alleen_hoofd: for h in hand: h.scale = Vector3.ZERO
func breek_vinger(k: int, f: int, hoek: float) -> void:
	eigen_huid(); vk[k][f] = hoek
	if not eigen.has("hand"):
		eigen["hand"] = []
		for h in hand:
			for i in h.mesh.get_surface_count():
				var q = h.get_surface_override_material(i); if q is ShaderMaterial: q = q.duplicate(); h.set_surface_override_material(i, q); eigen.hand.append(q); q.set_shader_parameter("vkaan", 1.0); q.set_shader_parameter("pols", PackedVector3Array([J[7], J[10]]))
	for q in eigen.hand: q.set_shader_parameter("vk", vk)
	_handstand_door()
func _handstand_door() -> void: if eigen.has("hand"): for q in eigen.hand: q.set_shader_parameter("hbs", [B[7], B[10]])
func breek_arm(k: int, hoek: float) -> void:
	## de onderarm knikt halverwege: de hand hangt er scheef aan
	armknik[k] = Vector3(hoek, hoek * .4, 0)
	for q in links: if q[0] == 4 + k * 3 and q[1] == 5 + k * 3: q[2] = _rest(q[0]).distance_to(_rest(q[1])) * maat * .90
func huidletsel(wond: Array, mate: Array) -> void:
	var a := PackedVector4Array(wond); var b := PackedVector4Array(mate); a.resize(16); b.resize(16)
	for m in eigen.huid: m.set_shader_parameter("wond", a); m.set_shader_parameter("mate", b)
func vlekken(v: Array) -> void:
	var a := PackedVector4Array(v); a.resize(8)
	for m in eigen.stof: m.set_shader_parameter("vlek", a)
# ------------------------------------------------------------------ slap lichaam: vijftien punten met vaste afstanden
# 0 heup, 1 hals, 2 hoofd, 3-5 en 6-8 armen, 9-11 en 12-14 benen
const SRC := [0, 3, -1, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]; const DIK := [.115, .10, .10, .06, .05, .045, .06, .05, .045, .10, .065, .055, .10, .065, .055]
var P: Array[Vector3] = []; var Q: Array[Vector3] = []; var links := []
func _rest(i: int) -> Vector3: return Vector3(0, 1.70, -.01) if i == 2 else J[SRC[i]]
func slap(t: Transform3D, snelheid: Callable) -> void:
	## van houding naar slap lichaam, met behoud van vorm en snelheid per punt. t = plek van deze node in de wereld
	P.resize(15); Q.resize(15); links.clear()
	for i in 15: P[i] = t * ((loc[4] + B[4] * Vector3(0, .165, -.01) if i == 2 else loc[SRC[i]]) * maat); Q[i] = P[i] - snelheid.call(P[i]) / 120.0
	var rg := _rest(0).distance_to(_rest(1)); var nk := _rest(1).distance_to(_rest(2)); nekmin = sqrt(rg * rg + nk * nk + 2.0 * rg * nk * cos(1.05))
	for a in [[0, 1], [0, 3], [0, 6], [1, 3], [1, 6], [3, 6], [0, 9], [0, 12], [9, 12], [1, 9], [1, 12], [3, 9], [6, 12], [3, 12], [6, 9], [1, 2], [3, 4], [4, 5], [6, 7], [7, 8], [9, 10], [10, 11], [12, 13], [13, 14]]: links.append([a[0], a[1], _rest(a[0]).distance_to(_rest(a[1])) * maat])
func breek_been(k: int, hoek: float) -> void:
	breuk[k] = Vector3(hoek, 0, 0); var l := (J[13 + k * 3] - J[12 + k * 3]).length() * maat; var a := l * BREUKPLEK; var b := l - a
	for q in links: if q[0] == 10 + k * 3 and q[1] == 11 + k * 3: q[2] = sqrt(a * a + b * b + 2 * a * b * cos(hoek))
func uit_punten() -> Vector3:
	## botten uit de punten; geeft terug waar deze node hoort te staan
	var o := Vector3(P[0].x, 0, P[0].z); var p: Array[Vector3] = []; p.resize(15)
	for i in 15: p[i] = (P[i] - o) / maat
	heup = p[0]; var up := (p[1] - p[0]).normalized(); var hb := _vlak(p[12] - p[9], up); var cb := _vlak(p[6] - p[3], up); B[0] = hb; B[2] = cb; B[1] = Basis(hb.get_rotation_quaternion().slerp(cb.get_rotation_quaternion(), .5)); var hu := (p[2] - p[1]).normalized(); var hx := (cb.x - hu * cb.x.dot(hu)).normalized(); B[4] = Basis(hx, hu, hx.cross(hu)); B[3] = Basis(cb.get_rotation_quaternion().slerp(B[4].get_rotation_quaternion(), .5))
	loc[0] = heup; loc[1] = heup + B[0] * (J[1] - J[0]); loc[2] = loc[1] + B[1] * (J[2] - J[1]); loc[5] = p[3]; loc[8] = p[6]; loc[11] = p[9]; loc[14] = p[12]
	for q in [[5, 3, 1.0, cb], [8, 6, 1.0, cb], [11, 9, -1.0, hb], [14, 12, -1.0, hb]]:
		var i: int = q[0]; var a: Vector3 = p[q[1]]; var m: Vector3 = p[q[1] + 1]; var e: Vector3 = p[q[1] + 2]; var u := (m - a).normalized(); var f := (e - m).normalized(); var h: Vector3 = u.cross(f) + q[3].x * q[2] * .12; var h1 := (h - u * h.dot(u)).normalized(); var h2 := (h - f * h.dot(f)).normalized(); B[i] = _frame(u, h1) * F0[i]
		if i > 10 and breuk[(i - 11) / 3] != Vector3.ZERO:      # been met een extra knik
			var k: int = (i - 11) / 3; var l := (J[i + 2] - J[i + 1]).length(); var A := l * BREUKPLEK; var C := l - A; var L := clampf((e - m).length(), .05, l * .999); var ca := clampf((A * A + L * L - C * C) / (2 * A * L), -1, 1); var zij: Vector3 = (q[3].x * (1.0 if k == 1 else -1.0) + h2 * .3).normalized(); zij = (zij - f * zij.dot(f)).normalized(); var bp: Vector3 = m + f * A * ca + zij * A * sqrt(1 - ca * ca); var f1: Vector3 = (bp - m).normalized(); var f2: Vector3 = (e - bp).normalized(); B[i + 1] = _frame(f1, (h2 - f1 * h2.dot(f1)).normalized()) * F0[i + 1]; Bb[k] = _frame(f2, (h2 - f2 * h2.dot(f2)).normalized()) * F0[i + 1]; B[i + 2] = Bb[k] * Basis(Vector3.RIGHT, -.5)
		else: B[i + 1] = _frame(f, h2) * F0[i + 1]; B[i + 2] = B[i + 1] * (Basis(Vector3.RIGHT, -.5) if i > 10 else (Basis.from_euler(armknik[(i - 5) / 3]) if i in [5, 8] else Basis()))
	_handstand_door(); klaar(); return o
static func _vlak(r: Vector3, up: Vector3) -> Basis: var x := (r - up * r.dot(up)).normalized(); return Basis(x, up, x.cross(up))
## Gewicht van elk punt als deel van het lichaam, uit gemeten lichaamsdelen (De Leva 1996). Een hand weegt een paar kilo minder dan een heup, dus hij trekt de romp niet mee
const GEW := [.245, .165, .069, .040, .022, .015, .040, .022, .015, .110, .060, .025, .110, .060, .025]
const LICHT := [4.08, 6.06, 14.5, 25.0, 45.5, 66.7, 25.0, 45.5, 66.7, 9.09, 16.7, 40.0, 9.09, 16.7, 40.0]      # 1 / GEW
const DEMPERS := [[3, 5, .05], [6, 8, .05], [9, 11, .07], [12, 14, .07], [0, 2, .16], [0, 10, .06], [0, 13, .06], [1, 10, .04], [1, 13, .04], [0, 4, .04], [0, 7, .04]]
func _buiten(i: int, r: float) -> void:
	## knieen, voeten en handen kunnen niet door de romp
	var a := P[0]; var b := P[1]; var ab := b - a; var u := clampf((P[i] - a).dot(ab) / maxf(ab.length_squared(), .001), .12, 1.0); var d := P[i] - a - ab * u; var l := d.length(); r *= maat
	if l < r and l > .001:
		var w0: float = LICHT[0] * (1 - u); var w1: float = LICHT[1] * u; d *= (r - l) / l / (LICHT[i] + w0 * (1 - u) + w1 * u)
		P[i] += d * LICHT[i]; Q[i] += d * LICHT[i]; P[0] -= d * w0; Q[0] -= d * w0; P[1] -= d * w1; Q[1] -= d * w1
func stap(raak: Callable, demp: float) -> void:
	## een honderdtwintigste seconde. raak(i, punt, straal, ronde) -> nieuw punt
	## Er wordt gerekend vanaf de plek van het lijf zelf. Verderop in de wijk zijn getallen te grof voor de kleine krachten in een gewricht
	var o := P[0].round(); for i in 15: P[i] -= o; Q[i] -= o
	for q in DEMPERS:      # spieren en banden remmen het buigen van een gewricht. De kracht loopt langs de lijn tussen twee punten: de vlucht en het tollen van het hele lijf veranderen er niet door
		var a: int = q[0]; var b: int = q[1]; var d := P[b] - P[a]; var L2 := d.length_squared()
		if L2 > .0001:
			d *= ((P[b] - Q[b]) - (P[a] - Q[a])).dot(d) / L2 * q[2] / (LICHT[a] + LICHT[b]); Q[a] -= d * LICHT[a]; Q[b] += d * LICHT[b]
	for i in 15:
		var v := ((P[i] - Q[i]) * demp).limit_length(.27); Q[i] = P[i]; P[i] += v + Vector3(0, -9.81 / 14400.0, 0)
	for it in 10:
		for l in links:
			var a: int = l[0]; var b: int = l[1]; var d := P[b] - P[a]; var L := d.length()
			if L > .0001:
				d *= (L - l[2]) / L / (LICHT[a] + LICHT[b]); P[a] += d * LICHT[a]; P[b] -= d * LICHT[b]
		if it == 9: break      # laatste ronde: alleen de botten op lengte
		if it % 2 == 0:
			_min(2, 3, .24); _min(2, 6, .24); _min(2, 0, nekmin); _min(3, 5, .22); _min(6, 8, .22); _min(9, 11, .36); _min(12, 14, .36); _min(10, 13, .14); _min(11, 14, .12); _min(1, 10, .34); _min(1, 13, .34); _min(4, 0, .22); _min(7, 0, .22); _min(5, 1, .17); _min(8, 1, .17); _buiten(10, .20); _buiten(13, .20); _buiten(11, .19); _buiten(14, .19); _buiten(5, .17); _buiten(8, .17); _min(2, 11, .22); _min(2, 14, .22); _min(2, 10, .22); _min(2, 13, .22)
		if it in [1, 3, 5, 7]:
			var hp := (P[12] - P[9]).normalized(); var sc := (P[6] - P[3]).normalized(); _heup(9, hp); _heup(12, hp); _max(10, 13, .67); _scharnier(9, hp, -1.0); _scharnier(12, hp, -1.0); _scharnier(3, sc, 1.0); _scharnier(6, sc, 1.0)
		if it == 5 or it == 8:
			for i in 15: P[i] += o; Q[i] += o
			for i in 15: P[i] = raak.call(i, P[i], DIK[i] * maat, 3 if it == 5 else 5)
			for i in 15: P[i] -= o; Q[i] -= o
	for i in 15: P[i] += o; Q[i] += o
func duw_van(i: int, tot: Array, kracht: Vector3) -> void:
	## een spier: wat dit punt een kant op trekt, trekt de romp even hard de andere kant op
	Q[i] -= kracht * LICHT[i]; for q in tot: Q[q] += kracht * LICHT[q] / tot.size()
func schrap(val: Vector3, sterkte: float, nek: float) -> void:
	## opvangen bij een val: kin op de borst, handen naar de grond, knieen iets op. Spieren hebben een grens, dus een harde klap win je er niet mee
	var up := (P[1] - P[0]).normalized(); var voor := up.cross((P[6] - P[3]).normalized()); var h: Vector3 = P[1] + (up * .9 + voor * .45).normalized() * P[1].distance_to(P[2]) - P[2]
	duw_van(2, [0, 1, 1], (h * 90.0 - ((P[2] - Q[2]) - (P[1] - Q[1])) * 120.0 * 9.0).limit_length(55.0) * GEW[2] * nek / 14400.0)
	for a in [3, 6]:
		var doel: Vector3 = P[a] + (val * .75 + Vector3(0, -.65, 0) + (P[a] - P[1]) * .8).normalized() * .50 * maat - P[a + 2]
		duw_van(a + 2, [1, 1, 0], (doel * 110.0 - ((P[a + 2] - Q[a + 2]) - (P[1] - Q[1])) * 120.0 * 8.0).limit_length(70.0) * (GEW[a + 2] + GEW[a + 1]) * sterkte / 14400.0)
var nekmin := .66      # kortste afstand van hoofd tot heup: verder knikt een nek niet
func _min(a: int, b: int, L: float) -> void:
	var d := P[b] - P[a]; var l := d.length()
	if l < L * maat and l > .0001: d *= (L * maat - l) / l / (LICHT[a] + LICHT[b]); var da: Vector3 = d * LICHT[a]; var db: Vector3 = d * LICHT[b]; P[a] -= da; P[b] += db; Q[a] -= da * .85; Q[b] += db * .85
func _max(a: int, b: int, L: float) -> void:
	var d := P[b] - P[a]; var l := d.length()
	if l > L * maat: d *= (l - L * maat) / l / (LICHT[a] + LICHT[b]) * .9; var da: Vector3 = d * LICHT[a]; var db: Vector3 = d * LICHT[b]; P[a] += da; P[b] -= db; Q[a] += da * .85; Q[b] -= db * .85
func _heup(s: int, rechts: Vector3) -> void:
	## een bovenbeen kan maar zo'n twintig graden naar achteren
	var ach := rechts.cross((P[1] - P[0]).normalized()); var been := P[s + 1] - P[s]; var te := been.dot(ach) - been.length() * .36
	if te <= 0: return
	var d: Vector3 = ach * minf(te, .04) / (LICHT[s + 1] + LICHT[s]); var da: Vector3 = d * LICHT[s + 1]; var db: Vector3 = d * LICHT[s]; P[s + 1] -= da; Q[s + 1] -= da * .85; P[s] += db; Q[s] += db * .85
func _scharnier(s: int, rechts: Vector3, zin: float) -> void:
	## knie en elleboog buigen maar een kant op
	var a := P[s + 1] - P[s]; var b := P[s + 2] - P[s + 1]; var h := a.cross(b).dot(rechts) * zin
	if h >= 0: return
	var naar: Vector3 = rechts.cross(a).normalized() * -zin * minf(-h * 1.2, .03) / (LICHT[s + 1] + .25 * (LICHT[s] + LICHT[s + 2]))
	for q in [[s, -.5], [s + 1, 1.0], [s + 2, -.5]]: var d: Vector3 = naar * LICHT[q[0]] * q[1]; P[q[0]] += d; Q[q[0]] += d
var blik := Vector2.ZERO; var blik_doel := Vector2.ZERO; var blik_t := 0.0; var knip_n := 0
const Stem := preload("res://scripts/nl_stem.gd"); var mond := 0.0; var schrikt := 0.0      # mond open door praten, gezicht vertrokken van schrik of pijn
func ogen(dt: float, naar = null) -> void:
	## knipperen en kijken. Ogen bewegen in sprongetjes, niet vloeiend, en lopen altijd voor op het hoofd. naar = punt in de ruimte van deze node, of niets
	knip -= dt
	if not dichtbij: return
	blik_t -= dt
	if blik_t <= 0.0:
		var oud := blik_doel; var d := Vector2.ZERO
		if naar != null:
			var h: Vector3 = loc[4] * maat; var v: Vector3 = B[4].transposed() * ((naar as Vector3) - h - B[4] * Vector3(0, .09, -.07)); d = Vector2(atan2(-v.x, -v.z), atan2(v.y, Vector2(v.x, v.z).length()))
			if absf(d.x) > 1.3: d = Vector2.ZERO
			d += Vector2(randf_range(-.05, .05), randf_range(-.03, .03)); blik_t = randf_range(.18, .7)      # van oog naar oog, naar de mond en terug
		else: d = Vector2(randf_range(-.32, .32) * randf(), randf_range(-.16, .07)); blik_t = randf_range(.5, 2.6)
		blik_doel = Vector2(clampf(d.x, -.55, .55), clampf(d.y, -.32, .26))
		if blik_doel.distance_to(oud) > .35 and randf() < .6 and knip > .3: knip = .08      # grote blikwissel: vaak een knipper
	blik = blik.move_toward(blik_doel, dt * 9.0); var q := B[4].get_rotation_quaternion(); mi.set_instance_shader_parameter("blik", Vector4(blik.x, blik.y, 0, 0)); mi.set_instance_shader_parameter("kopq", Vector4(q.x, q.y, q.z, q.w))
	var dicht_ := 0.0
	if knip < .08: dicht_ = smoothstep(.08, .0, knip) if knip > 0 else 1.0 - smoothstep(.0, -.17, knip)      # snel dicht, trager open
	var lid := clampf(-blik.y * .55, 0.0, .22); mond = lerpf(mond, Stem.mond(get_parent()), 1.0 - exp(-dt * 24.0)); schrikt = move_toward(schrikt, 0.0, dt * .5); mi.set_instance_shader_parameter("uitdr", Vector4(maxf(dicht_, lid), maxf(dicht_, lid), clampf(schrikt * .8 + mond * .12, 0, 1), maxf(mond, schrikt * .45)))
	if knip < -.18: knip_n += 1; knip = .16 if randf() < .12 else randf_range(1.6, 6.5)
