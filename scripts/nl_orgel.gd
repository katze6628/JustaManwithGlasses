extends Node3D
## Een draaiorgel bij de winkels. Het speelt overdag, altijd hetzelfde liedje. De man ernaast schudt met zijn bakje.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Geb := preload("res://scripts/nl_gebaar.gd")
const VAK := Vector2i(1, 0); const P := Vector3(34.05, 0, -16.0); const JAS := Color(.20, .035, .035); const MAAT := 60.0 / 172.0
var g; var spel; var kast: Node3D; var gl: AudioStreamPlayer3D; var pop: Array = []; var wiel: Node3D; var man = null; var t := 0.0; var klok := 0.0; var vraag_t := 6.0; var gaf := 0; var geef_t := 0.0; var ziek := 0.0; var speelt := false; var man_na := 0.0
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
static func _m(c: Color, r_ := .55, met := 0.0) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = r_; m.metallic = met; return m
func _bouw(v: Dictionary) -> void:
	kast = Node3D.new(); v.n.add_child(kast); kast.global_position = Vector3(P.x, Wereld.hoogte(P), P.z); kast.rotation.y = PI / 2      # voorkant (+z van het model) naar de straat
	var S := {}; var mat := {"creme": _m(Color(.74, .66, .46), .45), "groen": _m(Color(.035, .17, .10), .4), "rood": _m(Color(.42, .035, .03), .4), "goud": _m(Color(.75, .52, .14), .3, .85), "hout": _m(Color(.16, .085, .035), .6), "pijp": _m(Color(.72, .70, .64), .28, .8), "zwart": _m(Color(.02, .02, .02), .7), "blauw": _m(Color(.06, .16, .34), .45)}
	for k in mat: var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); S[k] = st
	var doos := func(k: String, p: Vector3, m: Vector3, r_ := Vector3.ZERO) -> void: var b := BoxMesh.new(); b.size = m; S[k].append_from(b, 0, Transform3D(Basis.from_euler(r_), p))
	var buis := func(k: String, p: Vector3, r_: float, h: float, r2 := Vector3.ZERO, seg := 12) -> void: var c := CylinderMesh.new(); c.top_radius = r_; c.bottom_radius = r_; c.height = h; c.radial_segments = seg; c.rings = 1; S[k].append_from(c, 0, Transform3D(Basis.from_euler(r2), p))
	var bol := func(k: String, p: Vector3, m: Vector3) -> void: var b := SphereMesh.new(); b.radius = .5; b.height = 1.0; b.radial_segments = 14; b.rings = 7; S[k].append_from(b, 0, Transform3D(Basis.from_scale(m), p))
	doos.call("hout", Vector3(0, .52, 0), Vector3(2.3, .10, .95)); doos.call("groen", Vector3(0, .80, 0), Vector3(2.2, .46, .86)); doos.call("creme", Vector3(0, 1.55, -.06), Vector3(2.0, 1.06, .72)); doos.call("creme", Vector3(0, 2.16, -.06), Vector3(1.5, .20, .66)); doos.call("creme", Vector3(0, 2.32, -.06), Vector3(.9, .16, .6))
	for q in [[Vector3(0, 1.05, .02), Vector3(2.28, .055, .92)], [Vector3(0, 2.08, -.03), Vector3(2.16, .055, .84)], [Vector3(0, 2.265, -.03), Vector3(1.6, .04, .74)], [Vector3(0, 2.41, -.03), Vector3(1.0, .04, .68)], [Vector3(0, .60, .44), Vector3(2.1, .03, .03)], [Vector3(0, 1.0, .44), Vector3(2.1, .03, .03)]]: doos.call("goud", q[0], q[1])
	for s in [-1.0, 1.0]:      # zijpanelen met pijpen, zuilen en krullen
		buis.call("rood", Vector3(s * 1.00, 1.56, .33), .055, 1.0); buis.call("rood", Vector3(s * .36, 1.56, .33), .045, 1.0); doos.call("zwart", Vector3(s * .68, 1.54, .302), Vector3(.56, .92, .01)); bol.call("goud", Vector3(s * 1.00, 2.16, .30), Vector3(.13, .13, .13)); bol.call("goud", Vector3(s * .82, 2.33, .24), Vector3(.30, .10, .10)); bol.call("goud", Vector3(s * .56, 2.45, .24), Vector3(.24, .10, .10))
		for i in 7: var h: float = .82 - absf(i - 3) * .085; buis.call("pijp", Vector3(s * .68 + (i - 3) * .072, 1.10 + h * .5, .33), .030, h); doos.call("zwart", Vector3(s * .68 + (i - 3) * .072, 1.19, .361), Vector3(.022, .018, .006))
		for q in [[.98, "blauw"], [.62, "rood"], [.26, "blauw"]]: doos.call(q[1], Vector3(s * q[0], .80, .435), Vector3(.30, .28, .012)); doos.call("goud", Vector3(s * q[0], .80, .438), Vector3(.12, .12, .014), Vector3(0, 0, PI / 4))
		for z in [-.30, .30]: buis.call("rood", Vector3(s * .80, .30, z), .30, .05, Vector3(PI / 2, 0, 0), 20); buis.call("zwart", Vector3(s * .80, .30, z), .315, .035, Vector3(PI / 2, 0, 0), 20); buis.call("goud", Vector3(s * .80, .30, z), .06, .08, Vector3(PI / 2, 0, 0))
	doos.call("blauw", Vector3(0, 1.54, .30), Vector3(.60, .96, .01)); buis.call("creme", Vector3(-.13, 1.22, .40), .13, .10, Vector3(PI / 2, 0, 0), 20); buis.call("rood", Vector3(-.13, 1.22, .40), .136, .06, Vector3(PI / 2, 0, 0), 20); doos.call("goud", Vector3(.16, 1.22, .40), Vector3(.03, .20, .03)); buis.call("goud", Vector3(.16, 1.34, .40), .10, .012, Vector3(.25, 0, 0), 18)
	for k in S: var x := MeshInstance3D.new(); var am: ArrayMesh = S[k].commit(); x.mesh = am; x.material_override = mat[k]; x.visibility_range_end = 130.0; kast.add_child(x)
	var bo := Label3D.new(); bo.text = "DE EEUWIGE WALS"; bo.font_size = 64; bo.pixel_size = .0022; bo.modulate = Color(.42, .035, .03); bo.outline_size = 0; bo.position = Vector3(0, 2.165, .275); bo.shaded = true; bo.visibility_range_end = 30.0; kast.add_child(bo)
	pop = []      # drie poppetjes die de maat slaan
	for i in 3:
		var n := Node3D.new(); n.position = Vector3((i - 1) * .19, 1.50, .37); kast.add_child(n); var B := func(m: Vector3, p: Vector3, k: String, o: Node3D) -> void: var x := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = .5; sp.height = 1.0; sp.radial_segments = 12; sp.rings = 6; x.mesh = sp; x.scale = m; x.position = p; x.material_override = mat[k]; x.visibility_range_end = 45.0; o.add_child(x)
		B.call(Vector3(.10, .17, .08), Vector3(0, .07, 0), ["rood", "goud", "groen"][i], n); B.call(Vector3(.11, .12, .06), Vector3(0, -.02, 0), "creme", n); B.call(Vector3(.062, .075, .062), Vector3(0, .19, 0), "creme", n); B.call(Vector3(.068, .04, .068), Vector3(0, .218, -.004), "zwart", n)
		var arm := Node3D.new(); arm.position = Vector3(.045, .12, .02); n.add_child(arm); B.call(Vector3(.025, .025, .10), Vector3(0, 0, .05), ["rood", "goud", "groen"][i], arm); B.call(Vector3(.04, .04, .04), Vector3(0, 0, .11), "goud", arm); pop.append([n, arm])
	wiel = Node3D.new(); wiel.position = Vector3(1.20, 1.25, -.10); kast.add_child(wiel)
	for q in [[.34, .035, "rood"], [.29, .045, "zwart"], [.05, .10, "goud"]]: var x := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = q[0]; c.bottom_radius = q[0]; c.height = q[1]; c.radial_segments = 26; x.mesh = c; x.rotation.z = PI / 2; x.material_override = mat[q[2]]; x.visibility_range_end = 60.0; wiel.add_child(x)
	for i in 3: var x := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.052, .60, .035); x.mesh = b; x.rotation.x = i * PI / 3; x.material_override = mat["rood"]; x.visibility_range_end = 60.0; wiel.add_child(x)
	gl = AudioStreamPlayer3D.new(); var st_: AudioStreamWAV = load("res://assets/geluid/orgel.res").duplicate(); st_.loop_mode = AudioStreamWAV.LOOP_FORWARD; st_.loop_begin = 0; st_.loop_end = int(st_.get_length() * st_.mix_rate); gl.stream = st_; gl.unit_size = 5.5; gl.max_distance = 95.0; gl.volume_db = -60.0; gl.bus = "Buiten"; gl.position = Vector3(0, 1.6, .5); kast.add_child(gl)
	v.d.append(AABB(P + Vector3(-.52, 0, -1.2), Vector3(1.04, 2.45, 2.4))); g.wereld.raster.clear(); speelt = false
func na(dt: float) -> void:
	klok += dt; t -= dt; geef_t -= dt; ziek = maxf(0.0, ziek - dt)
	if t <= 0.0:
		t = .5
		if not is_instance_valid(kast):
			kast = null; man = null; var v = g.wereld.vakken.get(VAK)
			if v != null and v.has("d") and g.wereld.deuren != null and is_instance_valid(v.n) and v.n.is_inside_tree(): _bouw(v)
		var wil: bool = kast != null and g.dag.uur > 9.5 and g.dag.uur < 18.0 and g.dag.vocht < .5
		if kast and wil != speelt: speelt = wil; if wil: gl.play(fposmod(float(g.dag.uur) * 60.0, 60.0))
		if man and (not man in g.buurt.lopers or man.deel.get("stuurt") != Callable(self, "_sta")): man = null; man_na = klok + 240.0; ziek = 6.0
		if speelt and man == null and klok > man_na and (not g.net.aan() or g.net.is_host()) and _jp().distance_to(Vector2(P.x, P.z)) > 26.0 and _jp().distance_to(Vector2(P.x, P.z)) < 140.0: _man()
		if not speelt and man: g.buurt._weg(man) if man.af > 40.0 else null; man = null if man and not man in g.buurt.lopers else man
	if kast == null: return
	var ver_: float = _jp().distance_to(Vector2(P.x, P.z)); if ver_ > 100.0: return
	var toon := 1.0 - .12 * minf(ziek, 1.0) + sin(klok * 5.0) * .05 * minf(ziek, 1.0); gl.pitch_scale = maxf(.3, toon); gl.volume_db = move_toward(gl.volume_db, 1.0 if speelt else -60.0, dt * 40.0); if not speelt and gl.playing and gl.volume_db < -55.0: gl.stop()
	if ver_ < 45.0 and speelt:
		var m := gl.get_playback_position() / MAAT; wiel.rotation.x += dt * 3.4 * toon
		for i in 3: var f := fposmod(m, 1.0) if int(m) % 3 == i else 1.0; pop[i][1].rotation.x = -.5 + 1.0 * exp(-f * 7.0); pop[i][0].rotation.y = sin(m * PI / 3.0 + i) * .35
	if man: _bakje(dt)
func _man() -> void:
	var n := "gerda"; if not spel.schuld.leeft(n) or g.buurt.slacht.any(func(s): return s.naam == n): return
	var p := Vector2(P.x + .95, P.z + 1.75); var L = g.buurt._maak_loper(n, 4711, ""); g.buurt._weg_kleding(L, Color(.30, .09, .16), 2.0, Color(.24, .23, .25)); L.p = p; L.dir = Vector2(1, 0); L.vast = false; L.h = Wereld.hoogte(Vector3(p.x, 0, p.y)); L.deel["nat_t"] = 1e9; L.deel["hsv"] = []; L.deel["stuurt"] = _sta; L.punten = PackedVector2Array([p, p + Vector2(0, 3)]); L.i = 1
	g.buurt.lopers.append(L); g.buurt._houding(L, .016); L.n.position = Vector3(p.x, L.h, p.y); man = L; Geb.zet(L, "bak")
	var b := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .055; c.bottom_radius = .045; c.height = .10; c.radial_segments = 14; b.mesh = c; b.material_override = _m(Color(.75, .55, .15), .3, .8); L.n.add_child(b); L.deel["bakje"] = b
func _sta(x, dt: float) -> void:
	x.deel["let_op"] = g.jebbe.position + Vector3(0, 1.6, 0) if x.af < 9.0 and not g.verkeer.rijdt else null
	if x.deel.let_op == null: x.deel.erase("let_op")
	spel.straat.sta(x, dt, (_jp() - x.p) if x.af < 5.0 and not g.verkeer.rijdt else Vector2(1, sin(klok * .3) * .5))
func _bakje(dt: float) -> void:
	vraag_t -= dt
	if vraag_t > 0.0 or man.af > 5.5 or g.verkeer.rijdt or not spel.straat.Geb or geef_t > 0.0: return
	vraag_t = randf_range(14.0, 26.0); _zeg("or_weer" if gaf > 1 else "or_vraag%d" % (randi() % 2))
func _zeg(k: String) -> void: if man: Stem.speel("%s_%s" % [k, man.mens.naam], man.n, 1.6, 4.0); g.rijder.zeg("Gerda van het orgel: \"%s\"" % T.ORGEL[k], 3.5)
func wat() -> Array:
	if man == null or man.af > 1.9 or geef_t > 0.0 or not g.jebbe.kan_iets() or g.verkeer.rijdt or spel.geweld.mes_uit: return []
	return ["or_geef", "E   een euro geven"]
func doe(_k: String) -> void: spel.stil.schrijf("orgel"); gaf += 1; geef_t = 7.0; vraag_t = 20.0; g.sfx.speel("tik", man.n.position + Vector3(0, 1.1, 0), 2, 1.9); g.jebbe.draai(Vector3(man.p.x - _jp().x, 0, man.p.y - _jp().y), 1.0); _zeg("or_dank%d" % (randi() % 2)); spel.buur.mening[man.mens.naam] = minf(1.0, spel.buur.mening.get(man.mens.naam, 0.0) + .2)
func trap() -> bool:
	## een schop tegen het orgel: het liedje raakt van slag
	if kast == null: return false
	var d := Vector2(P.x, P.z) - _jp(); var ri := Vector2(-sin(g.cy), -cos(g.cy)); if absf(d.x) > 1.55 or absf(d.y) > 2.0 or ri.dot(d.normalized()) < .5: return false
	var j = g.jebbe; j.draai(Vector3(d.x, 0, d.y), 1.0); g.roof.s = null; j._start("schop"); get_tree().create_timer(.24).timeout.connect(func(): ziek = 5.0; g.sfx.speel("dreun0", Vector3(P.x, 1, P.z), 4, .8); if man and man.af < 12.0: _zeg("or_schop"); spel.buur.mening[man.mens.naam] = -.8); return true
