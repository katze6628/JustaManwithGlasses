extends Node3D
## Alles wat op een echte straat ligt: herfstblad dat zich ophoopt langs stoepranden, onkruid langs de muren, peuken, bonnetjes en een blikje.
## In vakjes van 8 meter rond de speler, een vakje per beeld, zodat het nooit hapert.
const V := 8.0; const Bw := preload("res://scripts/nl_bouw.gd")
var g; var bomen := {}; var vak := {}; var rij: Array = []; var r_ := 3; var dichtheid := 1.0; var nu := Vector2i(99999, 0); var val: GPUParticles3D
static var blad: Mesh; static var pol: Mesh; static var papier: Mesh; static var blik: Mesh; static var peuk: Mesh; static var stof := {}
func start(w) -> void:
	g = w
	if blad == null: _maak()
	val = GPUParticles3D.new(); val.amount = 70; val.lifetime = 7.0; val.preprocess = 6.0; val.local_coords = false; val.draw_pass_1 = blad; val.material_override = stof.blad; val.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; val.visibility_aabb = AABB(Vector3(-16, -8, -16), Vector3(32, 16, 32)); val.emitting = false
	var p := ParticleProcessMaterial.new(); p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(13, 1.6, 13); p.direction = Vector3(.7, -.4, .3); p.spread = 35.0; p.initial_velocity_min = .3; p.initial_velocity_max = 1.1; p.gravity = Vector3(.10, -.42, .06); p.angular_velocity_min = -160.0; p.angular_velocity_max = 160.0; p.particle_flag_rotate_y = true; p.turbulence_enabled = true; p.turbulence_noise_strength = .9; p.turbulence_noise_scale = 3.0; p.color = Color(1, 1, 1); p.scale_min = .8; p.scale_max = 1.2; val.process_material = p; add_child(val)
static func _maak() -> void:
	stof["blad"] = _st("rommel", {"soort": 0}); stof["papier"] = _st("rommel", {"soort": 1}); stof["blik"] = _st("rommel", {"soort": 2}); stof["peuk"] = _st("rommel", {"soort": 3})
	# een blad: drie strookjes, gekruld
	var b := Bw.Bouw.new(); var U := [0.0, .33, .67, 1.0]; var s := .052; var h := [.006, .0, .001, .013]
	for i in 3: b.vlak("b", Vector3((U[i] - .5) * s, h[i], s * .62), Vector3((U[i + 1] - .5) * s, h[i + 1], s * .62), Vector3((U[i + 1] - .5) * s, h[i + 1] + .006, -s * .62), Vector3((U[i] - .5) * s, h[i] + .006, -s * .62), Vector3((h[i] - h[i + 1]) * 22.0, 1, 0).normalized(), [Vector2(U[i], 1), Vector2(U[i + 1], 1), Vector2(U[i + 1], 0), Vector2(U[i], 0)])
	blad = _kaal(b); b = Bw.Bouw.new()
	for i in 3: b.vlak("b", Vector3((U[i] - .5) * .075, h[i] * 1.6, .055), Vector3((U[i + 1] - .5) * .075, h[i + 1] * 1.6, .055), Vector3((U[i + 1] - .5) * .075, h[3 - i - 1] * 1.6, -.055), Vector3((U[i] - .5) * .075, h[3 - i] * 1.4, -.055), Vector3((h[i] - h[i + 1]) * 20.0, 1, 0).normalized(), [Vector2(U[i], 1), Vector2(U[i + 1], 1), Vector2(U[i + 1], 0), Vector2(U[i], 0)])
	papier = _kaal(b); b = Bw.Bouw.new(); b.rond("b", Vector3(-.055, .031, 0), Vector3(.055, .031, 0), .032, .032, 14, true); blik = _kaal(b); b = Bw.Bouw.new(); b.rond("b", Vector3(-.013, .004, 0), Vector3(.013, .004, 0), .0039, .0039, 6, true); peuk = _kaal(b)
	b = Bw.Bouw.new(); var q := RandomNumberGenerator.new(); q.seed = 4
	for i in 16: Bw._halm(b, "halm", q, Vector3(q.randf_range(-.05, .05), 0, q.randf_range(-.05, .05)), q.randf_range(.04, .16), q.randf_range(.004, .009), .8)
	pol = b.klaar()
static func _kaal(b) -> Mesh:
	var m: ArrayMesh = b.klaar(); for i in m.get_surface_count(): m.surface_set_material(i, null)
	return m
static func _st(n: String, p: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://hd/shaders/hd_%s.gdshader" % n)
	for k in p: m.set_shader_parameter(k, p[k])
	return m
func boom(n: Node3D) -> void:
	var k := n.get_instance_id(); bomen[k] = Vector2(n.global_position.x, n.global_position.z); n.tree_exiting.connect(func(): bomen.erase(k))
func tik(p: Vector3) -> void:
	var c := Vector2i(floori(p.x / V), floori(p.z / V))
	if c != nu and g.wereld.rij.is_empty():
		nu = c; rij.clear()
		for k in vak.keys(): if maxi(absi(k.x - c.x), absi(k.y - c.y)) > r_ + 1: vak[k].queue_free(); vak.erase(k)
		for d in range(0, r_ + 1): for x in range(-d, d + 1): for z in range(-d, d + 1): if maxi(absi(x), absi(z)) == d and not vak.has(c + Vector2i(x, z)): rij.append(c + Vector2i(x, z))
		var n := 0; for b in bomen.values(): if b.distance_to(Vector2(p.x, p.z)) < 16.0: n += 1
		val.emitting = n > 0 and dichtheid > 0.0; val.amount_ratio = clampf(n * .22, .1, 1.0)
	val.global_position = Vector3(p.x, p.y + 5.2, p.z); val.visible = not g.Spel.Pl.binnen(p)
	if dichtheid <= 0.0: return
	if werk.is_empty() and rij.size(): _begin(rij.pop_front())
	var t_ := Time.get_ticks_usec(); var pot: int = g.Haper.rest()
	if werk.size() and pot > 60: _verder(pot); g.Haper.gebruikt(Time.get_ticks_usec() - t_)
var werk := {}
func leeg() -> void: for k in vak: vak[k].queue_free(); vak.clear(); werk = {}; nu = Vector2i(99999, 0); werk = {}
func _vul(c: Vector2i) -> void: _begin(c); if werk.size(): _verder(0)
func _begin(c: Vector2i) -> void:
	var q := RandomNumberGenerator.new(); q.seed = hash(c) + 77; var o := Vector3((c.x + .5) * V, 0, (c.y + .5) * V); var n := Node3D.new(); n.position = o; add_child(n); vak[c] = n; werk = {}
	if g.Spel.Pl.binnen(o): return
	werk = {"q": q, "o": o, "n": n, "bij": bomen.values().filter(func(b): return b.distance_to(Vector2(o.x, o.z)) < 17.0), "l": {"blad": [], "pol": [], "papier": [], "blik": [], "peuk": []}, "i": 0}
func _verder(us: int) -> void:
	## us = hoeveel microseconden dit beeld mag kosten, 0 = alles in een keer
	var t0 := Time.get_ticks_usec(); var q: RandomNumberGenerator = werk.q; var o: Vector3 = werk.o; var bij: Array = werk.bij; var l: Dictionary = werk.l; var n = werk.n; var tot := int(260 * dichtheid)
	if not is_instance_valid(n) or n.is_queued_for_deletion(): werk = {}; return
	while werk.i < tot:
		if us > 0 and Time.get_ticks_usec() - t0 > us: return
		werk.i += 1; var p := o + Vector3(q.randf_range(-.5, .5) * V, 0, q.randf_range(-.5, .5) * V); var k := .05
		for b in bij: k += .85 * exp(-pow(maxf(0.0, b.distance_to(Vector2(p.x, p.z)) - .8) / 4.6, 1.4))
		k = clampf(k, 0, 1) * (.30 + .9 * _ruis(p)); var w := q.randf(); var w2 := q.randf()
		if w > k + .34: continue      # hier komt toch niets, dan hoeft de rest niet uitgerekend
		var y: float = g.wereld.hoogte(p)
		if y < -.35: continue
		var rand_ := 0.0      # hoger stukje vlakbij = stoeprand: daar waait het blad tegenaan
		if g.wereld.hoogte(p + Vector3(.2, 0, 0)) - y > .04 or g.wereld.hoogte(p - Vector3(.2, 0, 0)) - y > .04: rand_ = 1.0
		var pv := Vector3(p.x, y, p.z); var aan: bool = g.wereld.duw_stil(pv, .17).distance_squared_to(pv) > .0002
		if aan:
			if g.wereld.duw_stil(pv, .02).distance_squared_to(pv) > .00002: continue      # in de muur
			k += .16
			if w2 < .45: l.pol.append(Transform3D(Basis(Vector3.UP, q.randf() * TAU).scaled(Vector3.ONE * q.randf_range(.6, 1.5)), pv - o)); continue
		k += rand_ * (.12 + k * .7)
		if w < k:
			for j in 1 + int(k * 24.0 * q.randf() * q.randf() + rand_ * 5.0 * q.randf() * k * 2.0):
				var pp := p + Vector3(q.randfn(0, .13), 0, q.randfn(0, .13 if rand_ == 0.0 else .32)) * float(j > 0); l.blad.append(Transform3D(Basis.from_euler(Vector3(q.randf_range(-.35, .35), q.randf() * TAU, q.randf_range(-.35, .35) + (PI if q.randf() < .4 else 0.0))).scaled(Vector3.ONE * q.randf_range(.75, 1.45)), Vector3(pp.x, y + .006 + q.randf() * .012, pp.z) - o))
		elif w2 < .012 + rand_ * .05: l.papier.append(Transform3D(Basis(Vector3.UP, q.randf() * TAU).scaled(Vector3.ONE * q.randf_range(.7, 1.2)), pv + Vector3(0, .004, 0) - o))
		elif w2 < .017 + rand_ * .07: l.blik.append(Transform3D(Basis(Vector3.UP, q.randf() * TAU), pv - o))
		elif w2 < .09: l.peuk.append(Transform3D(Basis(Vector3.UP, q.randf() * TAU), pv - o))
	werk = {}
	for s in l:
		if l[s].is_empty(): continue
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = s != "pol"; m.mesh = {"blad": blad, "pol": pol, "papier": papier, "blik": blik, "peuk": peuk}[s]; m.instance_count = l[s].size()
		var bf := PackedFloat32Array(); var st_ := 12 if s == "pol" else 16; bf.resize(l[s].size() * st_); var j := 0
		for t: Transform3D in l[s]:
			var B: Basis = t.basis; bf[j] = B.x.x; bf[j + 1] = B.y.x; bf[j + 2] = B.z.x; bf[j + 3] = t.origin.x; bf[j + 4] = B.x.y; bf[j + 5] = B.y.y; bf[j + 6] = B.z.y; bf[j + 7] = t.origin.y; bf[j + 8] = B.x.z; bf[j + 9] = B.y.z; bf[j + 10] = B.z.z; bf[j + 11] = t.origin.z
			if st_ == 16: bf[j + 12] = q.randf(); bf[j + 13] = q.randf(); bf[j + 14] = q.randf(); bf[j + 15] = q.randf()
			j += st_
		m.buffer = bf
		var x := MultiMeshInstance3D.new(); x.multimesh = m; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if s == "blik" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; x.visibility_range_end = {"blad": 34.0, "pol": 30.0, "papier": 26.0, "blik": 30.0, "peuk": 8.0}[s]
		if stof.has(s): x.material_override = stof[s]
		n.add_child(x)
func _ruis(p: Vector3) -> float: return .5 + .25 * (sin(p.x * 1.7 + p.z * .6) + sin(p.z * 2.3 - p.x * .9 + 1.3))
