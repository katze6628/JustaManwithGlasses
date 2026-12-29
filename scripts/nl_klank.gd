extends Node3D
## Hoe de wijk klinkt. Galm tussen de gevels, wijds in de polder, dof achter een muur, en wat er in oktober overvliegt.
const Verte := preload("res://scripts/nl_verte.gd")
var g; var galm: AudioEffectReverb; var t := 0.0; var richting := 0; var af := PackedFloat32Array(); var open_ := .6; var dier_t := 8.0; var uur := -1; var slagen := 0; var slag_t := 0.0; var lus := {}; var baken_t := 0.0; var vlucht = null; var vl_v := Vector3.ZERO; var vl_t := 0.0; var dof := {}
func start(m) -> void:
	g = m; af.resize(8); af.fill(.6)
	for n in ["meeuw", "kauw", "roodborst0", "roodborst1", "houtduif", "kerkklok", "ganzen"]: _st(n)      # vooraf, niet pas als er een vogel roept
	var b := AudioServer.get_bus_index("Buiten")
	for i in AudioServer.get_bus_effect_count(b): if AudioServer.get_bus_effect(b, i) is AudioEffectReverb: galm = AudioServer.get_bus_effect(b, i)
	if galm == null: galm = AudioEffectReverb.new(); galm.hipass = .18; galm.spread = .9; galm.dry = 1.0; galm.wet = .05; AudioServer.add_bus_effect(b, galm)
	for n in ["Stemmen", "Omgeving", "Voertuigen"]:      # achter een muur: zelfde groep, maar dof
		if AudioServer.get_bus_index(n + " dof") < 0: AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, n + " dof"); AudioServer.set_bus_send(i, n); var l := AudioEffectLowPassFilter.new(); l.cutoff_hz = 620.0; AudioServer.add_bus_effect(i, l); AudioServer.set_bus_volume_db(i, -3.0)
	for n in ["wind", "bladeren"]: var p := AudioStreamPlayer.new(); p.stream = load("res://assets/geluid/%s.res" % n); p.bus = "Omgeving"; p.volume_db = -80; add_child(p); p.play(); lus[n] = p
	for n in ["wieken", "hoogspanning"]: var p := AudioStreamPlayer3D.new(); p.stream = load("res://assets/geluid/%s.res" % n); p.bus = "Omgeving"; p.unit_size = 26.0 if n == "wieken" else 7.0; p.max_distance = 420.0 if n == "wieken" else 90.0; p.volume_db = -4; add_child(p); lus[n] = p
var stem_ := {}
func _st(n: String) -> AudioStream:
	if not stem_.has(n): stem_[n] = load("res://assets/geluid/%s.res" % n)
	return stem_[n]
func soort() -> String: var W = g.wereld.get_script(); return W.soort(roundi(g.jebbe.position.x / W.CX), roundi(g.jebbe.position.z / W.CZ))
func _zet(n: String, v: float, dt: float) -> void: var p = lus[n]; p.volume_db = lerpf(p.volume_db, linear_to_db(maxf(.0001, v)), 1.0 - exp(-dt * .8))
func tik(dt: float) -> void:
	var so := soort(); var veld: float = 1.0 if so == "polder" else (.55 if so in ["laan", "hoofd"] else 0.0); var o: Vector3 = g.jebbe.position + Vector3(0, 1.7, 0); t -= dt; dier_t -= dt; baken_t -= dt; slag_t -= dt
	_zet("wind", lerpf(.05, .30, veld) * (1.0 + .5 * g.dag.wolk), dt); _zet("bladeren", .10 * (1.0 - veld * .7), dt)
	if t <= 0.0:
		t = .12; richting = (richting + 1) % 8; var a := TAU * richting / 8.0; af[richting] = g.wereld.straal(o, o + Vector3(cos(a), 0, sin(a)) * 40.0); var s := 0.0; for x in af: s += x
		open_ = lerpf(open_, s / 8.0, .25); galm.wet = lerpf(.20, .015, smoothstep(.25, .95, open_)); galm.room_size = lerpf(.30, .82, smoothstep(.12, .6, open_)); galm.damping = .55; galm.predelay_msec = lerpf(18.0, 95.0, open_); galm.predelay_feedback = lerpf(.12, .30, 1.0 - open_)
		_dempen()
	if dier_t <= 0.0: _dier(so, veld)
	if baken_t <= 0.0: baken_t = 1.5; _bakens()
	var u := int(g.dag.uur)
	if u != uur and uur >= 0 and u >= 7 and u <= 22 and g.dag.spoel <= 0.0 and dichtst("kerk", 9) != Vector3.INF: slagen = (u + 11) % 12 + 1; slag_t = 0.0
	uur = u
	if slagen > 0 and slag_t <= 0.0: slagen -= 1; slag_t = 2.1; var k := dichtst("kerk", 9); if k != Vector3.INF: ver("kerkklok", k + Vector3(0, 24, 0), 60.0, 1100.0, 0.0, 1.0)
	if vlucht and is_instance_valid(vlucht): vl_t += dt; vlucht.position += vl_v * dt; if vl_t > 60.0: vlucht.queue_free(); vlucht = null
func ver(n: String, p: Vector3, eenheid: float, tot: float, db := 0.0, toon := -1.0) -> AudioStreamPlayer3D:
	var q := AudioStreamPlayer3D.new(); q.stream = _st(n); q.unit_size = eenheid; q.max_distance = tot; q.volume_db = db; q.pitch_scale = toon if toon > 0 else randf_range(.92, 1.08); q.bus = "Omgeving"; add_child(q); q.global_position = p; q.finished.connect(q.queue_free); q.play(); return q
func dichtst(s: String, r: int) -> Vector3:
	var W = g.wereld.get_script(); var c := Vector2i(roundi(g.jebbe.position.x / W.CX), roundi(g.jebbe.position.z / W.CZ)); var b := Vector3.INF
	for x in range(-r, r + 1):
		for z in range(-r / 2 - 1, r / 2 + 2):
			var k := c + Vector2i(x, z); if Verte.baken(k) != s: continue
			var p := Vector3(k.x * W.CX, 0, k.y * W.CZ) + Verte.plek(s); if b == Vector3.INF or p.distance_squared_to(g.jebbe.position) < b.distance_squared_to(g.jebbe.position): b = p
	return b
func _bakens() -> void:
	for q in [["wieken", "molen", 6, 55.0], ["hoogspanning", "mast", 3, 24.0]]:
		var p := dichtst(q[1], q[2]); var l = lus[q[0]]
		if p == Vector3.INF: l.stop(); continue
		l.global_position = p + Vector3(0, q[3], 0)
		if not l.playing: l.play()
func _dier(so: String, veld: float) -> void:
	var u: float = g.dag.uur; dier_t = randf_range(5.0, 17.0); var licht: float = 1.0 - g.dag.delen().z; var a := randf() * TAU; var p: Vector3 = g.jebbe.position + Vector3(cos(a), 0, sin(a)) * randf_range(18.0, 45.0)
	if licht < .25: dier_t = 20.0; return
	if g.dag.nat > .5 and randf() < .6: return
	var x := randf()
	if veld > .3 and x < .16 and vlucht == null: ganzen(); return
	if x < .30: ver("meeuw", p + Vector3(0, 22, 0), 9.0, 160.0, -4)
	elif x < .58: ver("kauw", p + Vector3(0, 9, 0), 6.0, 110.0, -5)
	elif u < 10.0 or x < .8: ver("roodborst%d" % (randi() % 2), p * Vector3(1, 0, 1) + Vector3(0, 4, 0), 4.5, 70.0, -9)
	elif so != "polder": ver("houtduif", p + Vector3(0, 7, 0), 5.0, 90.0, -8)
# ------------------------------------------------------------------ achter een muur klinkt het dof
func _dempen() -> void:
	var c: Vector3 = g.cam.global_position if g.cam else g.jebbe.position
	for p in g.sfx.pool + get_tree().get_nodes_in_group("klank"):
		if not is_instance_valid(p) or not p.playing: continue
		var basis_: String = String(p.bus).trim_suffix(" dof"); if not basis_ in ["Stemmen", "Omgeving", "Voertuigen"]: continue
		var q: Vector3 = p.global_position; var d := q.distance_to(c); var dicht: bool = d > 2.5 and d < 70.0 and q.y < 6.0 and c.y < 8.0 and g.wereld.straal(c, q) * d < d - 1.2
		var wil: StringName = basis_ + " dof" if dicht or p.has_meta("binnen") else basis_; if p.bus != wil: p.bus = wil
# ------------------------------------------------------------------ ganzen: oktober in Nederland
func ganzen() -> void:
	if vlucht: return
	var n := randi_range(17, 34); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.mesh = _gans(); m.instance_count = n; var a := randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); vl_v = d * 15.5; vl_t = 0.0
	for i in n: var s := -1.0 if i % 2 else 1.0; var r := (i + 1) / 2; m.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(s * r * 1.9 * (1.0 if i % 2 else .8) + randf_range(-.4, .4), randf_range(-.7, .7) - r * .05, r * 1.55 + randf_range(-.4, .4)))); m.set_instance_custom_data(i, Color(randf(), randf(), 0, 0))
	vlucht = MultiMeshInstance3D.new(); vlucht.multimesh = m; vlucht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vlucht.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; var st := ShaderMaterial.new(); st.shader = load("res://shaders/nl_gans.gdshader"); vlucht.material_override = st; vlucht.custom_aabb = AABB(Vector3(-50, -10, -10), Vector3(100, 20, 80)); add_child(vlucht)
	vlucht.basis = Basis.looking_at(d, Vector3.UP); vlucht.position = g.jebbe.position - d * 330.0 + Vector3(d.z, 0, -d.x) * randf_range(-60, 60) + Vector3(0, randf_range(42, 66), 0); var q := AudioStreamPlayer3D.new(); q.stream = _st("ganzen"); q.unit_size = 34.0; q.max_distance = 420.0; q.bus = "Omgeving"; q.finished.connect(q.play); vlucht.add_child(q); q.play()
static func _gans() -> ArrayMesh:
	## lijf met lange nek, en twee vleugels van twee delen. UV.x = hoe ver op de vleugel
	var b := Verte.B.new(); b.koker(Vector3(0, 0, .42), Vector3(0, 0, .05), .02, .115, 6, 0); b.koker(Vector3(0, 0, .05), Vector3(0, .02, -.22), .115, .07, 6, 0); b.koker(Vector3(0, .02, -.22), Vector3(0, .05, -.62), .045, .030, 5, 0); b.koker(Vector3(0, .05, -.62), Vector3(0, .045, -.76), .042, .012, 5, 1)
	for s in [-1.0, 1.0]:
		var v := [[0.0, -.14, .20], [.42, -.20, .16], [.88, -.06, .15]]
		for i in 2:
			var p: Array = v[i]; var q: Array = v[i + 1]; var A := Vector3(s * p[0], 0, p[1]); var C := Vector3(s * q[0], 0, q[1]); var D := Vector3(s * q[0], 0, q[2]); var E := Vector3(s * p[0], 0, p[2])
			for z in 2: var w := [A, C, D, E] if z else [E, D, C, A]; b.q(w[0], w[1], w[2], w[3], 2)
	return b.klaar()
