extends Node3D
## Een open buikwond bij iemand die nog staat, strompelt of ligt.
## Naar medische beschrijvingen: het eerste wat naar buiten komt is bijna altijd het gele vetschort (omentum),
## pas bij een lange snee volgen lussen dunne darm. Die hangen aan hun vlies en glijden verder als iemand beweegt.
const N := 34; const SEG := .031; const R := .0122
const Fighter := preload("res://scripts/fighter.gd")
var f: Fighter; var game: Node; var a := Vector3.ZERO; var b := Vector3.ZERO      # wond in rusthouding
var lang := false; var uit_ := 0.0; var doel := 0.0; var gedrukt := 0.0          # hoeveel punten buiten zijn; gedrukt = iemand drukt de wond dicht
var P: PackedVector3Array; var Q: PackedVector3Array; var NR: PackedVector3Array; var buiten := PackedByteArray(); var RL := PackedFloat32Array()
var darm: MeshInstance3D; var dm: ShaderMaterial; var vet: MeshInstance3D; var vet_r := Vector3.DOWN; var vet_v := Vector3.ZERO; var vet_s := 0.0; var vet_doel := .3
var t := 0.0; var glij_t := 0.0; var drup_t := 0.0; var jas: MeshInstance3D
static var buis: ArrayMesh
static func _buis() -> ArrayMesh:
	if buis: return buis
	var V := PackedVector3Array(); var NN := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var T := PackedFloat32Array(); var ring := 12; var stap := 6; var n := (N - 1) * stap + 1
	for i in n:
		for k in ring + 1:
			V.append(Vector3(minf(i / float(stap), N - 1.001), TAU * k / ring, 0)); NN.append(Vector3.UP); U.append(Vector2(i / float(stap), k / float(ring))); T.append_array([1, 0, 0, 1])
	for i in n - 1:
		for k in ring: var q := i * (ring + 1) + k; I.append_array([q, q + ring + 1, q + 1, q + 1, q + ring + 1, q + ring + 2])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[0] = V; ar[1] = NN; ar[Mesh.ARRAY_TANGENT] = T; ar[Mesh.ARRAY_TEX_UV] = U; ar[Mesh.ARRAY_INDEX] = I
	buis = ArrayMesh.new(); buis.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); buis.custom_aabb = AABB(Vector3.ONE * -60, Vector3.ONE * 120); return buis

func begin(wie: Fighter, main: Node, a_: Vector3, b_: Vector3, lange: bool) -> void:
	f = wie; game = main; a = _op(a_); b = _op(b_); vet = MeshInstance3D.new(); vet.mesh = load("res://assets/vet.res"); vet.visible = false; var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = .16; m.metallic_specular = .6; m.rim_enabled = true; m.rim = .25; m.subsurf_scatter_enabled = true; m.subsurf_scatter_strength = .3; m.albedo_color = Color(.74, .74, .86); vet.material_override = m; add_child(vet)
	P.resize(N); Q.resize(N); NR.resize(N); buiten.resize(N); RL.resize(N)
	for i in N: RL[i] = (.085 + .175 * absf(sin(i * .62 + .4)) * (1.0 - .45 * absf(i - N * .5) / (N * .5))) * f.maat; NR[i] = Vector3.UP
	if lange: verleng(a_, b_)
	else: vet_doel = .34
func _op(p: Vector3) -> Vector3: var m := minf(f.jas_z(p.x, p.y), minf(f.jas_z(0, p.y), f.jas_z(p.x * .5, p.y))); return Vector3(p.x, p.y, lerpf(p.z, m, .9))      # voor de kleding langs
func verleng(a_: Vector3, b_: Vector3) -> void:
	## van steekwond of vetwond naar open buik
	a = _op(a_); b = _op(b_); lang = true; doel = 21.0; vet_doel = .62
	if darm: return
	darm = MeshInstance3D.new(); darm.mesh = _buis(); dm = ShaderMaterial.new(); dm.shader = load("res://shaders/darm.gdshader"); darm.material_override = dm; darm.visible = false; add_child(darm); darm.extra_cull_margin = 50.0; dm.set_shader_parameter("straal", R * f.maat)
	for i in N: P[i] = _pin(i); Q[i] = P[i]
func midden() -> Vector3: return f.rust_w((a + b) * .5)
func normaal() -> Vector3: return (f.global_basis * f.B[1] * Vector3(0, 0, -1)).normalized()
func _pin(i: int) -> Vector3: return f.rust_w(a.lerp(b, .22 + .56 * (.5 + .5 * sin(i * .62 + .4 + PI * .5)))) - normaal() * .006

func tick(dt: float) -> void:
	if dt <= 0 or not is_instance_valid(f): return
	visible = game.wereld.bloed_aan and f.visible
	t += dt; var n := normaal(); var m := midden(); var g := f.global_basis * f.B[1]; var omlaag := (g * Vector3.DOWN).normalized()
	# --- vetschort: slinger aan de bovenrand van de wond, schuift over de buik als hij ligt
	vet_s = lerpf(vet_s, vet_doel * (1.0 - .6 * gedrukt), 1.0 - exp(-dt * (2.6 if t < 2 else 1.2)))
	var zak := Vector3.DOWN; var plat := clampf(-n.dot(Vector3.UP) * -1.0, 0, 1); zak = (zak - n * minf(0, zak.dot(n)) + omlaag * .25 + n * .10 * (1.0 - plat)).normalized()
	vet_v += (zak - vet_r) * 70.0 * dt - vet_v * 5.0 * dt - f.last_v * .9 * dt * 3.0; vet_r = (vet_r + vet_v * dt).normalized(); if vet_r.dot(n) < .02: vet_r = (vet_r - n * (vet_r.dot(n) - .02)).normalized()
	var x := (g * Vector3.RIGHT); x = (x - vet_r * x.dot(vet_r)).normalized(); var k: float = vet_s * f.maat; vet.visible = vet_s > .02
	vet.global_transform = Transform3D(Basis(x * k * (1.25 if lang else .8), -vet_r * k, x.cross(-vet_r) * k), m + n * (-.004 if lang else .004) + g * Vector3(.045 if lang else 0.0, .0, 0))
	# --- darmlussen
	if not lang: return
	var beweeg: float = f.last_v.length() * .9 + (1.6 if f.state in [2, 3] else 0.0) + (.5 if f.state == 1 else 0.0) + .12
	if doel < N - 4 and gedrukt < .3: doel = minf(N - 4, doel + dt * beweeg * 2.4)
	if gedrukt > .3: doel = maxf(8.0, doel - dt * 3.0)
	var oud := uit_; uit_ = move_toward(uit_, doel, dt * (20.0 if t < 1.2 else 7.0)); glij_t -= dt
	if int(uit_ / 5) > int(oud / 5) and glij_t < 0: glij_t = 1.1; game.sfx.speel("glij", m, -5 if t > 1 else 1, randf_range(.9, 1.1))
	darm.visible = uit_ > 2.0; var stappen := 2; var h := dt / stappen; var mid := (N - 1) * .5; var rr := R * f.maat; var seg: float = SEG * f.maat
	var Bi := (f.global_basis * f.B[1]).transposed(); var hart: Vector3 = f.rust_w(Vector3(0, a.y, 0)); var zd: float = -(a.z + b.z) * .5 * f.maat; var pin := PackedVector3Array(); pin.resize(N)
	for i in N: pin[i] = _pin(i); buiten[i] = 1 if absf(i - mid) < uit_ * .5 else 0
	for s in stappen:
		for i in N:
			if buiten[i] == 0: P[i] = pin[i]; Q[i] = pin[i]; continue
			var v := (P[i] - Q[i]).limit_length(.03) * .955; Q[i] = P[i]; P[i] += v + Vector3(0, -9.8 * h * h, 0) + n * (2.2 if t < .8 else .35) * h * h
		for r in 3:
			for i in N - 1:      # lengte van de darm
				var d := P[i + 1] - P[i]; var l := maxf(.0001, d.length()); var rek := .5 * (l - seg) / l
				if l < seg and (buiten[i] == 0 or buiten[i + 1] == 0): continue
				if buiten[i] == 1: P[i] += d * rek
				if buiten[i + 1] == 1: P[i + 1] -= d * rek
			for i in N:
				if buiten[i] == 0: continue
				var d := P[i] - pin[i]; var l := d.length(); var mx := RL[i] * (.65 + .35 * clampf(uit_ / 26.0, 0, 1))      # het vlies houdt elke lus vast
				if l > mx: P[i] = pin[i] + d * (mx / l)
			if r == 1:
				for i in N:      # lussen liggen op elkaar, niet in elkaar
					if buiten[i] == 0: continue
					for j in range(i + 2, N):
						if buiten[j] == 0: continue
						var d := P[j] - P[i]; var q := d.length_squared(); var mn := rr * 1.9
						if q < mn * mn and q > 1e-8: var l := sqrt(q); d *= (mn - l) / l * .5; P[i] -= d; P[j] += d
			for i in N:      # buik, bovenbenen, grond
				if buiten[i] == 0: continue
				var l := Bi * (P[i] - hart); var ex := .175 * f.maat + rr; var ez := zd + rr + .003
				if l.y > -.34 and l.y < .25:
					var q := l.x * l.x / (ex * ex) + l.z * l.z / (ez * ez)
					if q < 1.0 and q > .0001:
						var u := 1.0 / sqrt(q); var nz: float = -sqrt(maxf(0, 1.0 - l.x * l.x / (ex * ex))) * ez
						P[i] = hart + Bi.transposed() * (Vector3(l.x, l.y, nz) if l.z < 0.04 and absf(l.x) < ex * .8 else Vector3(l.x * u, l.y, l.z * u)); Q[i] = Q[i].lerp(P[i], .35)
				for b2 in [11, 14]:
					var p0: Vector3 = f.jp[b2]; var ba: Vector3 = f.jp[b2 + 1] - p0; var w := clampf((P[i] - p0).dot(ba) / ba.length_squared(), 0, 1); var d := P[i] - p0 - ba * w; var L := d.length(); var rb: float = (.092 - .025 * w) * f.maat + rr
					if L < rb and L > .001: P[i] += d * (rb - L) / L; Q[i] = Q[i].lerp(P[i], .3)
				if P[i].y < rr: P[i].y = rr; Q[i] = Q[i].lerp(P[i], .6)
	var lt := Vector3.ZERO; var nn := NR[0]
	for i in N:
		var tg := (P[mini(i + 1, N - 1)] - P[maxi(i - 1, 0)]).normalized(); nn = (nn - tg * nn.dot(tg)); nn = nn.normalized() if nn.length() > .05 else tg.cross(Vector3(.3, .9, .2)).normalized(); NR[i] = nn; lt = tg
	dm.set_shader_parameter("pt", P); dm.set_shader_parameter("nr", NR); dm.set_shader_parameter("leven", 0.0 if f.dood else 1.0); dm.set_shader_parameter("grijs", clampf((t - 40.0) / 160.0, 0, .35))
	drup_t -= dt
	if drup_t < 0 and visible and uit_ > 6 and t < 40: drup_t = randf_range(1.2, 3.0); game.wereld.bloed(m - n * -.05 + Vector3(0, -.12, 0), Vector3(randf() - .5, -.8, randf() - .5), .04)
func hand(k: int) -> Vector3:
	## waar zijn handen de wond vasthouden
	var u := (.98 if k == 0 else .02) if lang else (.75 if k == 0 else .25); return f.rust_w(a.lerp(b, u) + Vector3(0, -.045 if lang else -.02, 0)) + normaal() * (.05 if lang else .035)
func druk_dicht() -> void:
	if jas: return
	jas = MeshInstance3D.new(); jas.mesh = load("res://assets/jas.res"); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = .9; jas.material_override = m; add_child(jas); gedrukt = 1.0; var n := normaal(); var x := (f.global_basis * f.B[1] * Vector3.RIGHT).normalized(); jas.global_transform = Transform3D(Basis(x, n, x.cross(n)), midden() + n * .035 + f.global_basis * f.B[1] * Vector3(0, -.03, 0))
