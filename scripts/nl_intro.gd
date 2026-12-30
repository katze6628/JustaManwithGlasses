extends RefCounted
## Het begin. Jebbe loopt huilend door het bos en is op. Dan ligt er iets kleurigs tussen de bladeren: een doosje APSURT. Hij kijkt voor het eerst weer op, eet ervan, en wordt wakker in deze wereld.
## Met zijn tweeën zit Juan er ook, net ontslagen en zonder fiets. Ze zeggen niets. Ze knikken.
## Ernstig bedoeld: geen grap over het verdriet zelf, en vooraf staat waar je terecht kunt als je het herkent.
const Vies := preload("res://scripts/nl_vies.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_figurentekst.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
const BOS := Vector3(7636.9, 0, 2149.8); const PAD := "user://intro.cfg"; const Y := Vector3.UP
const KLEUR := [Color(.86, .10, .10), Color(.93, .42, .05), Color(.95, .80, .08), Color(.14, .62, .20), Color(.08, .40, .82), Color(.26, .16, .62), Color(.56, .14, .62)]
static func gezien(k: String) -> bool: var c := ConfigFile.new(); return c.load(PAD) == OK and bool(c.get_value("gezien", k, false))
static func onthoud(k: String) -> void: var c := ConfigFile.new(); c.load(PAD); c.set_value("gezien", k, true); c.save(PAD)
static func start(g, samen: bool, thuis: Vector3) -> void:
	var k := "samen" if samen else "alleen"; var u: float = g.dag.uur; var oud: Vector3 = g.jebbe.position; var yaw: float = g.jebbe.yaw; if thuis == Vector3.INF: thuis = oud
	g.spel.film.speel("intro", {"samen": samen, "thuis": thuis, "yaw": yaw, "uur": u, "vast": not gezien(k)}, func(): onthoud(k); g.jebbe.plaats(Vector3(thuis.x, Wereld.hoogte(thuis), thuis.z), yaw); g.cy = yaw; g.vorig_p = Vector3.INF; g.dag.uur = u; g.rijder.zeg("De wereld van APSURT.\nEr is geen doel. Kijk maar wat je doet.", 6.0))
static func _doos(ouder: Node3D) -> Node3D:
	## het doosje met de regenboog. Het deksel is los
	var n := Node3D.new(); ouder.add_child(n); Vies.ding(n, Vies.blok(Vector3(.170, .040, .110)), Vector3(0, .020, 0), Vies.stof(Color(.05, .05, .07), .5)); Vies.ding(n, Vies.blok(Vector3(.156, .004, .096)), Vector3(0, .0405, 0), Vies.stof(Color(.30, .24, .15), .9))
	var d := Node3D.new(); d.name = "deksel"; n.add_child(d); d.position = Vector3(0, .043, -.055)
	for i in 7: Vies.ding(d, Vies.blok(Vector3(.0246, .026, .114)), Vector3(-.0738 + i * .0246, .013, .055), Vies.stof(Color(KLEUR[i]).darkened(.22), .42))
	for q in [["APSURT", .030, 64, .00075], ["niet voor menselijke consumptie", .078, 26, .00040]]:
		var l := Label3D.new(); l.text = q[0]; l.font = O_.letter(true); l.font_size = q[2] * 2; l.pixel_size = q[3] * .5; l.modulate = Color(1, 1, 1); l.outline_size = 18; l.outline_modulate = Color(.02, .02, .03); l.position = Vector3(0, .0268, q[1]); l.rotation.x = -PI / 2; l.double_sided = false; d.add_child(l)
	var r := RandomNumberGenerator.new(); r.seed = 5
	for i in 5:
		var t := Node3D.new(); t.name = "truffel%d" % i; n.add_child(t); t.position = Vector3(-.052 + (i % 3) * .050, .049, -.022 + (i / 3) * .044)
		for k in 5: Vies.ding(t, Vies.bol(.009 + r.randf() * .004), Vector3(r.randf_range(-.008, .008), r.randf_range(-.003, .004), r.randf_range(-.008, .008)), Vies.stof(Color(.055, .035, .022).lerp(Color(.13, .09, .055), r.randf()), .85))
	return n
static func _telefoon(ouder: Node3D) -> Dictionary:
	var n := Node3D.new(); ouder.add_child(n); Vies.ding(n, Vies.blok(Vector3(.074, .154, .008)), Vector3.ZERO, Vies.stof(Color(.02, .02, .025), .3)); Vies.ding(n, Vies.blok(Vector3(.068, .146, .001)), Vector3(0, 0, .0046), Vies.stof(Color(.90, .92, .95), .5, .55)); Vies.ding(n, Vies.blok(Vector3(.068, .026, .0012)), Vector3(0, .060, .0058), Vies.stof(Color(.03, .16, .30), .5, .4)); var u := {"n": n}
	for q in [["bank", "Mijn Bank", Vector3(0, .060, .0072), 34, Color(1, 1, 1)], ["kop", "Betaalrekening", Vector3(0, .036, .0056), 24, Color(.25, .28, .32)], ["saldo", "€ 41,17", Vector3(0, .016, .0056), 62, Color(.05, .06, .08)], ["af", "", Vector3(0, -.020, .0056), 24, Color(.62, .05, .04)], ["om", "", Vector3(0, -.044, .0056), 20, Color(.30, .32, .36)]]:
		var l := Label3D.new(); l.text = q[1]; l.font = O_.letter(true); l.font_size = q[3] * 2; l.pixel_size = .000115; l.outline_size = 0; l.modulate = q[4]; l.position = q[2]; l.double_sided = false; n.add_child(l); u[q[0]] = l
	return u
static func _blad() -> ArrayMesh:
	## een blad met een punt en een nerf die iets doorzakt, geen vierkantje
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_normal(Vector3(0, 0, 1)); var rd := [Vector3(0, -.046, 0), Vector3(.018, -.026, .005), Vector3(.030, -.004, .008), Vector3(.021, .018, .006), Vector3(0, .046, .002), Vector3(-.021, .018, .006), Vector3(-.030, -.004, .008), Vector3(-.018, -.026, .005)]
	for i in 8:
		for q in [Vector3.ZERO, rd[(i + 1) % 8], rd[i]]: st.set_color(Color.WHITE); st.add_vertex(q)
	return st.commit()
static func maak(F, d: Dictionary) -> void:
	var g = F.g; var V = F.V; var m: Dictionary = F.m; m["vast"] = d.vast; var y: float = Wereld.hoogte(BOS); var P := Vector3(BOS.x, y, BOS.z); var R: Dictionary = T.R.intro
	g.jebbe.plaats(P + Vector3(0, 0, 6), 0.0); g.vorig_p = Vector3.INF; g.dag.uur = 15.2; g.wereld.tik(P, true)
	var zeg := func(k: String, bij, wie := "Jebbe") -> void: F.onder.text = "%s:  %s" % [wie, R[k]]; Stem.speel("fg_intro_" + k, bij, .4, 3.0)
	var lang := func(k: String, mn: float) -> float: var s = Stem.st("fg_intro_" + k); return maxf(mn, (s.get_length() if s else 2.0) + 1.4)
	var snik := func(bij, i: int) -> void: Stem.speel("fg_intro_snik%d" % i, bij, .3, 1.0)
	# ---- het decor: een omgevallen boom, bladeren
	var o := Node3D.new(); V.add_child(o); o.global_position = P; F.los.append(o); var bast := Vies.stof(Color(.095, .065, .042), .95); var mos := Vies.stof(Color(.070, .10, .030), 1.0)
	Vies.ding(o, Vies.buis(.24, .30, 4.6, 14), Vector3(.4, .27, 0), bast, Vector3(0, 0, PI / 2)); for i in 9: Vies.ding(o, Vies.bol(.14, .10), Vector3(-1.7 + i * .52, .50 - .05 * (i % 3), .06 * sin(i * 2.0)), mos, Vector3.ZERO, Vector3(1.4, 1, 1)); 
	for i in 4: Vies.ding(o, Vies.buis(.02, .06, .55 + .2 * (i % 2), 7), Vector3(-1.4 + i * 1.15, .50, -.16), bast, Vector3(-.7 + .2 * i, 0, .5 - .3 * i))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var qm := _blad(); var bm := StandardMaterial3D.new(); bm.vertex_color_use_as_albedo = true; bm.cull_mode = BaseMaterial3D.CULL_DISABLED; bm.roughness = .8; qm.surface_set_material(0, bm); mm.mesh = qm; mm.instance_count = 2300; var r := RandomNumberGenerator.new(); r.seed = 12
	for i in 1400: var a := r.randf() * TAU; var af := 1.0 + 13.0 * sqrt(r.randf()); var p := Vector3(cos(a) * af, 0, sin(a) * af); p.y = Wereld.hoogte(P + p) - y + .018 + r.randf() * .03; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, -PI / 2 + r.randf_range(-.5, .5)), p)); mm.set_instance_color(i, Color(.30, .13, .03).lerp(Color(.42, .27, .05), r.randf()).darkened(r.randf() * .5))
	for i in 900: var a := r.randf() * TAU; var af := 2.6 * r.randf(); var p := Vector3(cos(a) * af + .55, 0, sin(a) * af - .7); p.y = Wereld.hoogte(P + p) - y + .008 + r.randf() * .022; mm.set_instance_transform(1400 + i, Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, -PI / 2 + r.randf_range(-.4, .4)), p)); mm.set_instance_color(1400 + i, Color(.33, .15, .04).lerp(Color(.44, .28, .07), r.randf()).darkened(r.randf() * .55))
	for q in [[Vector3(.7, 1.1, -1.5), .55, Color(1.0, .90, .76)], [Vector3(-2.2, 2.6, -2.6), 1.5, Color(.78, .86, 1.0)], [Vector3(2.4, 1.9, 1.6), .8, Color(1.0, .82, .62)]]: var li := OmniLight3D.new(); li.light_energy = q[1]; li.omni_range = 9.0; li.light_color = q[2]; li.shadow_enabled = false; li.light_specular = .2; o.add_child(li); li.position = q[0]
	var bl := MultiMeshInstance3D.new(); bl.multimesh = mm; o.add_child(bl)
	var doos := _doos(o); var ligt := Vector3(1.02, .035, -.78); doos.position = ligt; doos.rotation = Vector3(-.10, .5 + PI, .08); var dekt := []; for i in 6: dekt.append(Vies.ding(o, Vies.blok(Vector3(.08, .002, .06)), ligt + Vector3(-.07 + i * .028, .072 + .004 * i, .03 * sin(i * 2.2)), Vies.stof(Color(.34, .16, .04), .8), Vector3(.2 * sin(i), i * 1.3, .2)))
	# ---- de mensen: lopend een vechter, zittend een figurant
	var J = Vies.Figurant.new(); V.add_child(J); J.start("jebbe", Color(.2, .2, .2), 0.0, Color.WHITE); J.global_position = P + Vector3(0, 0, .02); J.rotation.y = 0.0; J.zit = 1.0; J._h["zit"] = 1.0; J.knik = -26.0; J.visible = false; F.los.append(J); var K = null
	var Kp := P + Vector3(-1.1, 0, -5.4)
	if d.samen: K = Vies.Figurant.new(); V.add_child(K); K.start("juan", Color(.2, .2, .2), 0.0, Color.WHITE); K.global_position = Vector3(Kp.x, Wereld.hoogte(Kp), Kp.z); K.rotation.y = PI + .2; K.knik = -22.0; K.visible = false; F.los.append(K)
	var tr: Array = []; for k in 4: var x := Vies.ding(V, Vies.bol(.0042), Vector3.ZERO, Vies.stof(Color(.75, .82, .88, .65), .04)); x.visible = false; F.los.append(x); tr.append(x)
	var leef := func(dt: float) -> void:
		J.tik(dt, g.cam.global_position); if K: K.tik(dt, g.cam.global_position)
		for k in 4:
			var w = J if k < 2 else K; tr[k].visible = w != null and w.visible and m.get("traan", 0.0) > 0.0; if not tr[k].visible: continue
			var f := fmod(F.tt * .22 + k * .43, 1.0); var b: Basis = w.global_transform.basis * w.mens.B[4]; tr[k].global_position = w.mond() + b * Vector3((-1.0 if k % 2 else 1.0) * (.033 + .008 * f), .030 - .050 * f, .006 - .002 * f)
	var kaart := func(s: String) -> void: m.kaart.text = s
	var L := O_.tekst(F.laag, "", 25, Color(.86, .86, .84), true); L.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); L.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; L.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; F.los.append(L); m["kaart"] = L
	# 0 ---- vooraf
	F.shot(5.2, P + Vector3(0, 1.6, 8), P + Vector3(0, 1.6, 8), P, P, 50, func(): m["zw"] = 1.0; m["rust"] = 1.0; kaart.call("Dit begin is somber.\n\nHerken je het gevoel zelf? Praat met iemand.\n113.nl of 0800-0113, dag en nacht, gratis."), func(_x: float, dt: float): leef.call(dt), func(): kaart.call(""); m["zw"] = 0.0)
	# 1 ---- hij loopt
	var W = F.acteur("jebbe", P + Vector3(1.2, 0, 13.0), P + Vector3(.4, 0, 0)); W.snelheid = 1.15; var ri: Vector3 = (P + Vector3(.4, 0, 0) - (P + Vector3(1.2, 0, 13.0))).normalized(); W.set_meta("loop", ri * .62)
	F.shot(6.5, P + Vector3(2.0, 1.35, 16.2), P + Vector3(1.6, 1.45, 11.2), P + Vector3(1.1, 1.1, 10), P + Vector3(.5, 1.1, 3), 46, func(): snik.call(W, 0); F.stemgeluid("wind", W, -10.0, .8), func(x: float, dt: float): leef.call(dt); if x > 3.4 and not m.has("s1"): m["s1"] = 1; snik.call(W, 1))
	F.shot(3.6, W.position + Vector3(.95, .16, -6.0), W.position + Vector3(.8, .20, -7.2), W.position + Vector3(.1, .14, -6.4), W.position + Vector3(0, .22, -9.0), 38, func():
		g.spel.geluid_op("bladeren", P + Y, 0.0, .9); var s2: Dictionary = F.S[F.i]; var wp: Vector3 = W.position; var nu := Vector3(wp.x, Wereld.hoogte(wp), wp.z); var op := ri.cross(Y)
		s2.a = nu + ri * 2.9 + op * .75 + Vector3(0, .20, 0); s2.b = nu + ri * 3.9 + op * .55 + Vector3(0, .18, 0); s2.ka = nu + ri * .4 + Vector3(0, .22, 0); s2.kb = nu + ri * 2.6 + Vector3(0, .16, 0)
	, func(_x: float, dt: float): leef.call(dt))
	# 2 ---- hij gaat zitten
	F.shot(5.0, P + Vector3(-2.6, 1.0, -3.6), P + Vector3(-2.1, .95, -3.0), P + Vector3(.1, .85, 0), P + Vector3(.1, .85, 0), 42, func(): W.visible = false; W.remove_meta("loop"); J.visible = true; m["traan"] = 1.0; snik.call(J, 0), func(x: float, dt: float): J.knik = -26.0 + 3.0 * sin(x * 5.0); leef.call(dt))
	# 3 ---- de rekening
	var tel := _telefoon(V); F.los.append(tel.n); var tp := P + Vector3(.17, .98, -.52); tel.n.global_position = tp; tel.n.visible = false; var tk := (P + Vector3(0, 1.30, -.12) - tp).normalized(); tel.n.global_basis = Basis.looking_at(-tk, Y)
	F.shot(6.4, tp + tk * .40, tp + tk * .30, tp, tp, 34, func(): J.telefoon = 1.0; J.knik = -20.0; tel.n.visible = true, func(x: float, dt: float):
		leef.call(dt)
		if x > 1.7 and not m.has("t1"): m["t1"] = 1; F.geluid("tril", J.global_position, 2); tel.af.text = "- € 41,17"; tel.om.text = "Afschrijving zojuist\nIncassobureau Bij Voorbaat"
		if x > 2.6: tel.saldo.text = "€ %s" % ("%.2f" % maxf(0.0, 41.17 * (1.0 - (x - 2.6) / 1.1))).replace(".", ",")
		if x > 3.7: tel.saldo.modulate = Color(.62, .05, .04))
	# 4 ---- zijn gezicht
	F.shot(lang.call("boeit", 4.4), P + Vector3(-.34, 1.28, -1.02), P + Vector3(-.28, 1.27, -.92), P + Vector3(0, 1.26, -.10), P + Vector3(0, 1.25, -.10), 34, func(): tel.n.visible = false; J.telefoon = 0.0; J.knik = -14.0; m["n4"] = 0, func(x: float, dt: float): leef.call(dt); if x > .9 and m.n4 == 0: m["n4"] = 1; zeg.call("boeit", J))
	F.shot(lang.call("moe", 6.0) + 1.2, P + Vector3(.42, 1.25, -.95), P + Vector3(.32, 1.25, -.82), P + Vector3(0, 1.26, -.10), P + Vector3(0, 1.24, -.10), 32, func(): m["n5"] = 0; J.knik = -20.0; snik.call(J, 1), func(x: float, dt: float): leef.call(dt); J.knik = -20.0 - 4.0 * sin(x); if x > 2.0 and m.n5 == 0: m["n5"] = 1; zeg.call("moe", J))
	if d.samen:      # Juan staat verderop. Net ontslagen, en van zijn fiets is alleen het slot er nog
		var kk := K.global_position as Vector3; var s_ := Node3D.new(); V.add_child(s_); s_.global_position = kk + Vector3(.30, .03, .34); F.los.append(s_); var ij := Vies.stof(Color(.10, .11, .12), .35)
		for i in 9: var a := i * TAU / 12.0; Vies.ding(s_, Vies.buis(.010, .010, .085, 8), Vector3(cos(a) * .14, .012, sin(a) * .14), ij, Vector3(PI / 2, -a, 0))
		var br := Vies.ding(s_, Vies.blok(Vector3(.21, .002, .297)), Vector3(-.36, .012, .02), Vies.stof(Color(.86, .85, .80), .8), Vector3(0, .3, 0)); for q in [["ONTSLAG", -.085, 60], ["Per direct.\nWilt u uw schort inleveren?", .0, 26], ["Met vriendelijke groet", .09, 20]]: var l := Label3D.new(); l.text = q[0]; l.font_size = q[2] * 2; l.pixel_size = .00030; l.outline_size = 0; l.modulate = Color(.07, .07, .08); l.position = Vector3(0, .003, q[1]); l.rotation.x = -PI / 2; br.add_child(l)
		F.shot(4.4, kk + Vector3(1.9, 1.35, 1.7), kk + Vector3(1.6, 1.35, 1.45), kk + Vector3(0, 1.15, 0), kk + Vector3(0, 1.15, 0), 40, func(): K.visible = true; snik.call(K, 0), func(_x: float, dt: float): leef.call(dt))
		F.shot(4.6, s_.global_position + Vector3(-.12, .78, .42), s_.global_position + Vector3(-.16, .58, .32), s_.global_position + Vector3(-.16, 0, .02), s_.global_position + Vector3(-.18, 0, .02), 40, Callable(), func(_x: float, dt: float): leef.call(dt))
	# 5 ---- stil. En dan kleur
	F.shot(3.8, P + Vector3(3.6, 1.5, -5.2), P + Vector3(3.3, 1.45, -4.9), P + Vector3(.2, .8, 0), P + Vector3(.2, .8, 0), 44, Callable(), func(_x: float, dt: float): leef.call(dt))
	F.shot(4.6, P + ligt + Vector3(-.5, .42, -.62), P + ligt + Vector3(-.15, .24, -.28), P + ligt, P + ligt + Vector3(0, .03, 0), 36, func(): Stem.speel("fg_intro_glans", o, .2, 0.0), func(x: float, dt: float):
		leef.call(dt); for i in dekt.size(): if x > .8 + i * .22: dekt[i].position += Vector3(.35, .18 - (x - .8 - i * .22) * .5, -.1) * dt; dekt[i].rotation.x += dt * 4.0)
	F.shot(lang.call("wat", 3.4), P + Vector3(.80, 1.12, -1.02), P + Vector3(.72, 1.13, -.94), P + Vector3(0, 1.26, -.10), P + Vector3(.02, 1.27, -.10), 34, func(): m["traan"] = 0.0; J.knik = -10.0; J.kijk = -34.0; m["n7"] = 0, func(x: float, dt: float): leef.call(dt); if x > 1.1 and m.n7 == 0 and not d.samen: m["n7"] = 1; zeg.call("wat", J))
	if d.samen:      # ze kijken elkaar aan. Geen woord, alleen een knikje
		var kk := K.global_position as Vector3
		F.shot(3.6, kk + Vector3(-.36, 1.60, 1.05), kk + Vector3(-.30, 1.60, .95), kk + Vector3(0, 1.58, .05), kk + Vector3(0, 1.58, .05), 34, func(): K.knik = 0.0; K.kijk = 0.0; J.kijk = 6.0; J.knik = 4.0, func(x: float, dt: float): K.knik = -11.0 * maxf(0.0, sin((x - 1.6) * 5.0)) if x > 1.6 and x < 2.25 else 0.0; leef.call(dt))
		F.shot(3.2, P + Vector3(-.40, 1.28, -1.05), P + Vector3(-.34, 1.28, -.96), P + Vector3(0, 1.27, -.10), P + Vector3(0, 1.27, -.10), 34, Callable(), func(x: float, dt: float): J.knik = 4.0 - 11.0 * maxf(0.0, sin((x - 1.2) * 5.0)) if x > 1.2 and x < 1.85 else 4.0; leef.call(dt))
	var doos2: Node3D = null; if d.samen: doos2 = _doos(V); F.los.append(doos2); doos2.visible = false
	# 6 ---- wat erop staat, en open
	var hp := P + Vector3(.02, .82, -.46); F.shot(maxf(lang.call("lees", 4.0) + (lang.call("honger", 3.0) if K == null else 2.4), 7.0), hp + Vector3(.02, .40, .10), hp + Vector3(.01, .27, .10), hp + Vector3(0, 0, .02), hp + Vector3(0, .01, 0), 36, func():
		doos.global_position = hp; doos.global_rotation = Vector3(.38, 0, 0); for q in dekt: q.visible = false
		J.kijk = 0.0; J.knik = -22.0; m["n8"] = 0;
	, func(x: float, dt: float):
		leef.call(dt); if x > .8 and m.n8 == 0: m["n8"] = 1; zeg.call("lees", J)
		var t2: float = lang.call("lees", 4.0); if x > t2 and m.n8 == 1 and K == null: m["n8"] = 2; zeg.call("honger", J)
		doos.get_node("deksel").rotation.x = -1.9 * smoothstep(t2 + .4, t2 + 1.6, x))
	# 7 ---- hij eet. Juan heeft er net zo een, tien stappen verderop, en eet ook
	F.shot(4.8, P + Vector3(-.9, 1.35, -2.0), P + Vector3(-.75, 1.32, -1.75), P + Vector3(0, 1.02, -.1), P + Vector3(0, 1.04, -.1), 40, func(): F.onder.text = ""; m["n9"] = 0; J.knik = -12.0; J.houd = 1.0; J._h["houd"] = 1.0; doos.get_node("deksel").rotation.x = -1.9, func(x: float, dt: float):
		J.hap = 1.0 if x > .5 and x < 1.8 or x > 2.7 and x < 3.8 else 0.0
		leef.call(dt); doos.global_position = J.hand(0) + Vector3(.02, .012, -.04); doos.global_rotation = Vector3(0, 0, 0)
		if x > 1.3 + m.n9 * 1.1: m["n9"] += 1; g.spel.geluid_op("kauw", P + Y, 2.0, .9))
	if d.samen:
		var kk := K.global_position as Vector3; var kv: Vector3 = Basis(Vector3.UP, K.rotation.y) * Vector3(0, 0, -1); var kz: Vector3 = kv.cross(Y); var h1: float = lang.call("honger", 3.0)
		F.shot(h1 + 3.6, kk + kv * 1.75 - kz * .62 + Vector3(0, 1.50, 0), kk + kv * 1.45 - kz * .50 + Vector3(0, 1.48, 0), kk + Vector3(0, 1.28, 0), kk + Vector3(0, 1.34, 0), 42, func():
			doos2.visible = true; doos2.get_node("deksel").rotation.x = -1.9; J.hap = 0.0; K.knik = -16.0; K.kijk = 0.0; K.houd = 1.0; K._h["houd"] = 1.0; m["n9"] = 0
		, func(x: float, dt: float):
			K.hap = 1.0 if x > h1 + .2 and x < h1 + 1.4 or x > h1 + 2.0 and x < h1 + 3.2 else 0.0
			if x > .6 and m.n9 == 0: m["n9"] = 1; zeg.call("honger", K, "Juan")
			if x > h1 and m.n9 < 3: F.onder.text = ""
			if x > h1 + 1.0 + (m.n9 - 1) * 1.1: m["n9"] += 1; g.spel.geluid_op("kauw", kk + Y, 2.0, .8)
			leef.call(dt); var hl: Vector3 = K.hand(0); doos2.global_position = hl + kv * .04 + kz * .03 + Vector3(0, .012, 0); doos2.global_rotation = Vector3(0, K.rotation.y + PI, 0)
		, func(): doos2.visible = false; K.hap = 0.0)
	# 8 ---- de kleuren lopen door elkaar, en dan niets
	F.shot(5.2, P + Vector3(.36, 1.30, -1.0), P + Vector3(.10, 1.28, -.62), P + Vector3(0, 1.27, -.10), P + Vector3(0, 1.30, -.10), 36, func(): J.hap = 0.0; J.houd = 0.0; doos.visible = false; J.knik = 6.0; m["n10"] = 0, func(x: float, dt: float):
		leef.call(dt); J.kijk = sin(x * 2.4) * 16.0; m["trip"] = smoothstep(.4, 3.2, x); m["wazig"] = smoothstep(2.0, 5.0, x) * .8; m["zw"] = smoothstep(3.9, 5.0, x); F.schud = .25 * m.trip
		if x > .8 + m.n10 * (1.0 - .08 * m.n10) and m.n10 < 5: m["n10"] += 1; F.geluid("hart", g.cam.global_position, 0, .8))
	# 9 ---- zwart. Je hoort het wel
	F.shot(3.6, P + Vector3(0, 1.6, 4), P + Vector3(0, 1.6, 4), P, P, 50, func():
		m["trip"] = 0.0; m["zw"] = 1.0; J.visible = false; if K: K.visible = false
		g.dag.uur = d.uur; var h := d.thuis as Vector3; g.jebbe.plaats(Vector3(h.x, Wereld.hoogte(h), h.z), d.yaw); g.vorig_p = Vector3.INF; g.wereld.tik(h, true); m["n11"] = 0
	, func(x: float, _dt: float):
		if x > .5 and m.n11 == 0: m["n11"] = 1; F.geluid("kots", g.cam.global_position, 0, .9)
		if x > 2.0 and m.n11 == 1: m["n11"] = 2; F.geluid("plas", g.cam.global_position, 0, .9))
	# 10 ---- wakker
	var H: Vector3 = d.thuis; H.y = Wereld.hoogte(H); var fw := Vector3(-sin(d.yaw), 0, -cos(d.yaw)); var zij := fw.cross(Y); var oog := H + Vector3(0, .17, 0)
	F.shot(maxf(5.6, lang.call("waar", 2.0) + 3.0), oog, oog + fw * .04, oog + fw * 2.0 + Vector3(0, .02, 0), oog + fw * 2.0 + zij * .5 + Vector3(0, .15, 0), 62, func():
		m["zw"] = 1.0; m["wazig"] = 1.0; m["n12"] = 0; var a: MeshInstance3D = V.plas(H + fw * .55 + zij * .12 + Vector3(0, .012, 0), Vies.KOTS); Vies.groei(a, 9.0, .62); var b: MeshInstance3D = V.plas(H + fw * .15 - zij * .75 + Vector3(0, .010, 0), Vies.PIS); Vies.groei(b, 9.0, .85)
	, func(x: float, _dt: float):
		m["zw"] = 1.0 - smoothstep(.2, 1.2, x) + .8 * maxf(0.0, sin((x - 1.3) * 6.0)) * float(x > 1.3 and x < 1.83); m["wazig"] = 1.0 - smoothstep(2.6, 3.4, x)      # drie tellen wazig
		if x > 3.0 and m.n12 == 0: m["n12"] = 1; zeg.call("waar", g.cam, "Jebbe" if g.karakter != "juan" else "Juan"), func(): m["wazig"] = 0.0; m["zw"] = 0.0)
	F.S[-1]["rol"] = Vector2(1.35, 1.15)
	F.shot(maxf(4.6, lang.call("niks", 3.0) + .6), oog + fw * .04, H + Vector3(0, 1.62, 0), oog + fw * 2.0 + zij * .5 + Vector3(0, .15, 0), H + fw * 4.0 + Vector3(0, 1.55, 0), 62, func(): m["n13"] = 0, func(x: float, _dt: float): if x > 1.4 and m.n13 == 0: m["n13"] = 1; zeg.call("niks", g.cam, "Jebbe" if g.karakter != "juan" else "Juan"))
	F.S[-1]["rol"] = Vector2(1.15, 0.0)
	F.shot(3.4, H + Vector3(0, 1.62, 0), H + Vector3(0, 1.62, 0), H + fw * 4.0 + Vector3(0, 1.55, 0), H + fw * 4.0 + Vector3(0, 1.55, 0), 62, func(): m["zw"] = 1.0; F.onder.text = ""; L.add_theme_font_size_override("font_size", 64); kaart.call("DE MAN MET DE BRIL"); Stem.speel("fg_intro_glans", g.cam, .2, 0.0), Callable(), func(): kaart.call(""); m["zw"] = 0.0)
