extends Node3D
## De volgende dag loop je terug door dezelfde plek. Niemand herkent je. Dat is het probleem.
const Fighter := preload("res://scripts/fighter.gd"); const Krant := preload("res://scripts/krant.gd"); const Tekening := preload("res://scripts/tekening.gd")
var main; var g: Dictionary; var punten: Array = []; var t := 0.0; var omstander: Fighter; var foto: SubViewport; var klaar := false; var pagina: Control; var bezocht := {}; var os_gezegd := 0
func _mat(k: Color, r := .8) -> StandardMaterial3D: return main.wereld._mat(k, r)
func _mesh(m: Mesh, p: Vector3, k: Material, ouder: Node3D = self) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; n.position = p; n.material_override = k; ouder.add_child(n); return n
func begin(m) -> void:
	main = m; g = main.Thuis.D.gisteren; var j: Fighter = main.jebbe; var w = main.wereld; var B: float = w.B; j.basis_houding = Fighter.M.RELAX
	main.mes.n.visible = false; main.mes.licht.visible = false; main.mes.weg = true; main.plank_n.visible = false; main.plank_vrij = false
	var ernst := Krant.erg(g); var i := 0
	for q in g.get("mensen", []):
		var p := Vector3(clampf(q.x, -B + .7, B - .7), 0, clampf(q.z, -8.0, 7.5)); i += 1
		if q.lot == "dood": _gedenk(q, p, i)
		elif q.get("bloed", 0.0) > .03: _vlek(p, clampf(.16 + q.bloed, .16, .42)); punten.append({"p": p, "r": 1.3, "t": ["Bruin nu. Het lijkt op koffie. Je weet dat het geen koffie is.", "Iemand heeft er zand overheen gegooid. Het zand is ook bruin.", "Een duif loopt eroverheen. Hij laat rode pootjes achter."][i % 3], "e": "E: met je schoen eroverheen vegen", "d": "Het gaat er niet af."})
	if g.get("weg", false) or g.get("mensen", []).is_empty() or not g.mensen.any(func(q): return q.lot == "dood" or q.get("bloed", 0.0) > .03): _krijt(Vector3(.3, 0, 2.0))
	if not g.get("weg", false): _poster(ernst)
	if main.wereld.buiten and not g.get("weg", false) or ernst > 1: _omstander(ernst)
	if g.get("messchop", 0) > 0: punten.append({"p": Vector3(.6, 0, 6.2), "r": 1.2, "t": "Hier lag een mes. Je weet nog hoe het klonk toen het wegschoof.", "e": "", "d": ""})
	# de persfoto: dezelfde wereld, eigen camera
	foto = SubViewport.new(); foto.size = Vector2i(672, 412); foto.world_3d = get_viewport().world_3d; foto.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(foto); var c := Camera3D.new(); c.fov = 55; foto.add_child(c); var kijk := Vector3(0, .4, 0); if punten.size() > 0: kijk = punten[0].p + Vector3(0, .3, 0)
	c.position = Vector3(clampf(kijk.x + 1.6, -B + .4, B - .4), 1.5, kijk.z + 3.0); c.look_at(kijk)
	main.hud.zeg("", ["DE VOLGENDE DAG, 14:10\nJe moet erlangs. Er is geen andere weg naar de winkel.", "DE VOLGENDE DAG, 11:45\nHet is hier overdag veel kleiner.", "DE VOLGENDE DAG, 16:20\nJe zegt tegen jezelf dat je alleen melk gaat halen."][int(g.nacht) % 3], 5); main.hud.tip("Loop naar de overkant. E: bekijken of iets doen     Enter: overslaan", 7)
func _vlek(p: Vector3, s: float) -> void:
	if not main.wereld.bloed_aan: return
	var v: MeshInstance3D = main.wereld.plasje(p, Color(.115, .050, .035, .88)); v.scale = Vector3(s, 1, s * .8); (v.material_override as ShaderMaterial).set_shader_parameter("dik", 1.6); v.material_override.render_priority = 1
	var z: MeshInstance3D = main.wereld.plasje(p + Vector3(.1, 0, .06), Color(.50, .42, .30, .55)); z.scale = Vector3(s * 1.5, 1, s * 1.1); z.position.y = .004
func _lint(a: Vector3, b: Vector3) -> void:
	var n := int(a.distance_to(b) / .16); var d := (b - a) / n; var rood := _mat(Color(.70, .05, .04), .5); var wit := _mat(Color(.88, .88, .86), .5)
	for i in n: var bm := BoxMesh.new(); bm.size = Vector3(.004, .06, d.length()); var q := _mesh(bm, a + d * (i + .5) + Vector3(0, -sin(PI * (i + .5) / n) * .14, 0), rood if i % 2 else wit); q.look_at_from_position(q.position, q.position + d); q.rotation.z = sin(i * .5) * .5
func _bos(p: Vector3, z: int, ouder: Node3D) -> void:
	var r := RandomNumberGenerator.new(); r.seed = z * 131; var h := Node3D.new(); h.position = p; h.rotation = Vector3(-1.25 + r.randf() * .2, r.randf() * TAU, 0); ouder.add_child(h)
	var c := CylinderMesh.new(); c.top_radius = .085; c.bottom_radius = .018; c.height = .30; c.cap_top = false; c.cap_bottom = false; var pm := _mat([Color(.82, .80, .74), Color(.55, .62, .70), Color(.75, .66, .52)][z % 3], .55); pm.cull_mode = BaseMaterial3D.CULL_DISABLED; _mesh(c, Vector3(0, .15, 0), pm, h)
	var kl := [Color(.92, .90, .84), Color(.80, .16, .20), Color(.92, .70, .16), Color(.62, .30, .55), Color(.90, .55, .60)]
	for i in 11:
		var a := r.randf() * TAU; var ra := sqrt(r.randf()) * .085; var b := SphereMesh.new(); b.radius = r.randf_range(.018, .032); b.height = b.radius * 1.5; b.radial_segments = 9; b.rings = 5; var fp := Vector3(cos(a) * ra, .30 + r.randf() * .05, sin(a) * ra); var k: Color = kl[(z + i % 2) % 5]; _mesh(b, fp, _mat(k * r.randf_range(.8, 1.05)), h)
		for q in 6: var pb := SphereMesh.new(); pb.radius = b.radius * .62; pb.height = b.radius * .7; pb.radial_segments = 6; pb.rings = 3; var u := TAU * q / 6; _mesh(pb, fp + Vector3(cos(u), .1, sin(u)) * b.radius * .95, _mat(k * r.randf_range(.75, 1.0)), h)
	for i in 5: var bl := BoxMesh.new(); bl.size = Vector3(.018, .11, .003); var n := _mesh(bl, Vector3(r.randf_range(-.07, .07), .29, r.randf_range(-.07, .07)), _mat(Color(.14, .26, .10), .7), h); n.rotation = Vector3(r.randf() - .5, r.randf() * 6, r.randf() - .5)
func _gedenk(q: Dictionary, p: Vector3, z: int) -> void:
	var w = main.wereld; var kant := signf(p.x) if absf(p.x) > .3 else 1.0; var h := Node3D.new(); h.position = w.duw_uit(Vector3(kant * (w.B - .45), 0, p.z), .40); h.rotation.y = -kant * PI / 2; add_child(h)
	_vlek(p, .46); _omtrek(p, z)
	for i in 4: _bos(Vector3(-.42 + i * .27 + (.05 if i % 2 else 0.0), .05, .10 + .10 * (i % 2)), z * 5 + i, h)
	for i in 5:      # waxinelichtjes en een grafkaars
		var c := CylinderMesh.new(); c.top_radius = .022 if i else .033; c.bottom_radius = c.top_radius; c.height = .03 if i else .15; var kp := Vector3(-.30 + i * .16, c.height * .5, .36 + .04 * (i % 3)); _mesh(c, kp, _mat(Color(.62, .06, .05) if i == 0 else Color(.80, .80, .78), .35), h)
		if i != 3: var s := SphereMesh.new(); s.radius = .007; s.height = .026; _mesh(s, kp + Vector3(0, c.height * .5 + .012, 0), main.wereld._gloei(Color(1, .62, .22), 60.0 if w.buiten else 6.0), h)
	# zijn foto, in een lijstje van de kringloop
	var bm := BoxMesh.new(); bm.size = Vector3(.24, .30, .02); var ly := _mesh(bm, Vector3(.02, .17, -.02), _mat(Color(.10, .07, .05), .4), h); ly.rotation.x = -.22; var qm := QuadMesh.new(); qm.size = Vector2(.20, .26); var fm := StandardMaterial3D.new(); fm.albedo_texture = _portret(q); fm.roughness = .35; var fq := _mesh(qm, Vector3(0, 0, .0115), fm, ly); fq.rotation.y = 0
	var kr := Label3D.new(); kr.text = ["Waarom", "Rust zacht\nmaat", "Papa komt\nzo thuis\nzei mama", "Je had nog\nmijn fiets"][z % 4]; kr.font_size = 40; kr.pixel_size = .0011; kr.modulate = Color(.08, .08, .20); kr.outline_size = 0; var kb := BoxMesh.new(); kb.size = Vector3(.20, .15, .004); var kn := _mesh(kb, Vector3(-.32, .10, .02), _mat(Color(.88, .86, .80)), h); kn.rotation.x = -.35; kn.add_child(kr); kr.position = Vector3(0, 0, .004)
	if w.buiten: _lint(Vector3(-w.B + .1, .95, p.z - 1.7), Vector3(p.x + .8, .30, p.z - 1.3)); var pl := CylinderMesh.new(); pl.top_radius = .02; pl.bottom_radius = .02; pl.height = .9; _mesh(pl, Vector3(p.x + .8, .45, p.z - 1.3), _mat(Color(.3, .3, .3)))
	punten.append({"p": h.position, "r": 1.45, "t": "%s. Op de foto lacht hij. Zo heb jij hem nooit gezien." % String(q.vol).get_slice(".", 0), "e": "E: een bloem rechtzetten", "d": ["Je zet hem rechter dan de rest. Nu klopt het niet meer. Je zet ze allemaal recht.", "Een van de kaartjes is van zijn dochter. Er staat een zon op. Je leest het niet uit."][z % 2], "rust": -.05})
	punten.append({"p": p, "r": .9, "t": "Iemand heeft er een krijtlijn omheen getekend. De armen kloppen niet.", "e": "", "d": ""})
func _omtrek(p: Vector3, z: int) -> void:
	var o := [[0,.92],[.10,.86],[.11,.74],[.06,.64],[.20,.60],[.40,.72],[.58,.80],[.62,.73],[.42,.60],[.24,.46],[.19,.20],[.20,-.02],[.24,-.40],[.27,-.78],[.36,-.84],[.16,-.86],[.10,-.45],[.02,-.10],[-.06,-.42],[-.22,-.74],[-.34,-.80],[-.38,-.72],[-.20,-.40],[-.19,.0],[-.19,.24],[-.24,.44],[-.36,.30],[-.44,.06],[-.52,.08],[-.46,.36],[-.32,.58],[-.06,.63],[-.11,.74],[-.10,.86],[0,.92]]
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var a := z * 1.1
	for i in o.size() - 1:
		var u := Vector3(o[i][0], 0, o[i][1]); var v := Vector3(o[i + 1][0], 0, o[i + 1][1]); var d := (v - u).normalized(); var s := d.cross(Vector3.UP) * .013; u -= d * .008; v += d * .004
		for q in [u - s, u + s, v + s, u - s, v + s, v - s]: im.surface_set_normal(Vector3.UP); im.surface_add_vertex(q)
	im.surface_end(); var km := _mat(Color(.80, .80, .78, .75), 1.0); km.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; km.cull_mode = BaseMaterial3D.CULL_DISABLED; var n := _mesh(im, p + Vector3(0, .012, 0), km); n.rotation.y = a
func _portret(q: Dictionary) -> Texture2D:
	var st: Dictionary = {}
	for k in q.get("stijl", {}): st[k] = Vector3(q.stijl[k][0], q.stijl[k][1], q.stijl[k][2]) if q.stijl[k] is Array else q.stijl[k]
	var v := SubViewport.new(); v.size = Vector2i(320, 416); v.own_world_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var f := Fighter.new(); v.add_child(f); f.setup(load("res://assets/mens/%s.res" % q.mesh), main, st); f.basis_houding = Fighter.M.RELAX; f.plaats(Vector3.ZERO, .18)
	for i in 6: f.tick(.03)
	var c := Camera3D.new(); c.fov = 24; v.add_child(c); c.position = f.jp[4] + Vector3(.0, .06, -1.05); c.look_at(f.jp[4] + Vector3(0, .045, 0)); var l := OmniLight3D.new(); l.position = c.position + Vector3(.5, .5, 0); l.light_energy = 1.5; v.add_child(l); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.42, .55, .68); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = .7; v.add_child(e)
	get_tree().create_timer(1.2).timeout.connect(func(): if is_instance_valid(v): v.render_target_update_mode = SubViewport.UPDATE_DISABLED)
	return v.get_texture()
func _poster(ernst: int) -> void:
	var B: float = main.wereld.B; var plek: Array = [[Vector3(-B + .035, 1.62, 2.5), PI / 2], [Vector3(-3.05 + .235, 1.62, 2.3), PI / 2], [Vector3(-B + .05, 1.9, .6), PI / 2], [Vector3(-B + .035, 1.62, 2.5), PI / 2], [Vector3(-4.1 + .86, .72, 5.8), PI / 2]][g.plek]
	var tx := Tekening.textuur(self, Vector2i(512, 740), ernst, int(g.nacht), false, Krant.signalement(g)); var qm := QuadMesh.new(); qm.size = Vector2(.52, .75); var m := StandardMaterial3D.new(); m.albedo_texture = tx; m.roughness = .85; m.cull_mode = BaseMaterial3D.CULL_DISABLED; var n := _mesh(qm, plek[0], m); n.rotation = Vector3(0, plek[1], .03)
	for h in [[-.22, .35], [.22, .34], [.21, -.35]]: var b := BoxMesh.new(); b.size = Vector3(.09, .03, .003); var pb := _mesh(b, Vector3(h[0], h[1], .002), _mat(Color(.70, .62, .42), .4), n); pb.rotation.z = h[0] * 3
	punten.append({"p": Vector3(plek[0].x + .5, 0, plek[0].z), "r": 1.25, "t": ["Dat moet jij zijn.", "Dat moet jij zijn. Het lijkt meer op je oom.", "Dat moet jij zijn. Je hebt niet zoveel tanden.", "Dat moet jij zijn. Er zitten hoorns op.", "Dat moet jij zijn. Een kind begint te huilen als het ernaar kijkt."][ernst], "e": "E: de bril netter tekenen     F: afscheuren", "d": "Je pakt een pen en maakt de bril recht. Nu lijkt hij. Dat had je niet moeten doen.", "f": n})
func _krijt(p: Vector3) -> void:
	for i in 8:
		var l := Label3D.new(); l.text = str(i + 1); l.font_size = 120; l.pixel_size = .0022; l.rotation.x = -PI / 2; l.position = p + Vector3(0 if i in [0, 1, 4, 7] else (.24 if i % 2 else -.24), .012, 1.2 - i * .42); l.modulate = [Color(.95, .75, .8), Color(.75, .88, .95), Color(.95, .92, .7)][i % 3]; l.outline_size = 0; l.shaded = false; add_child(l)
	punten.append({"p": p, "r": 1.6, "t": "Kinderen hebben hier een hinkelbaan getekend. Er is hier niets gebeurd.\nDat is het mooiste wat je deze week hebt gezien.", "e": "E: hinkelen", "d": "Je kijkt eerst of niemand kijkt. Dan spring je. Tot de acht. En terug.", "rust": -.12})
func _omstander(ernst: int) -> void:
	var bezet: Array = g.get("mensen", []).map(func(q): return q.mesh); var k: Array = ["menno", "roy", "gert", "dylan", "joost"].filter(func(n): return not n in bezet); if k.is_empty(): return
	omstander = Fighter.new(); add_child(omstander); omstander.setup(load("res://assets/mens/%s.res" % k[int(g.nacht) % k.size()]), main, {"stof": Vector3(1.3, 1.1, .9)}); omstander.naam = "Man"; omstander.basis_houding = Fighter.M.RELAX; omstander.plaats(main.wereld.duw_uit(Vector3(main.wereld.B - .8, 0, -2.6), .35), PI * .5 + .5)
var os_t := 0.0
const OS_ZIN := [["Vreselijk hè. Ze zoeken een man met een bril.", "...Jij hebt ook een bril."], ["Ik heb hem gezien hoor. Twee meter. Minstens.", "Zo'n rustige jongen als jij hoeft niet bang te zijn."], ["Ik woon hierboven. Ik hoor alles. Ik zie niks. Dat wil ik zo houden.", "Gaat het? Je bent een beetje wit."]]
func tick(dt: float) -> void:
	t += dt; var j: Fighter = main.jebbe; j.look_point = j.position + Vector3(0, 1.5, 0) - Basis(Vector3.UP, main.cy).z * 5; j.tick(dt); var dichtst: Dictionary = {}; var bd := 9.0
	if t > .8 and foto.render_target_update_mode == SubViewport.UPDATE_DISABLED and not bezocht.has("foto"): bezocht.foto = 1; foto.render_target_update_mode = SubViewport.UPDATE_ONCE
	if omstander:
		var d := j.position.distance_to(omstander.position); omstander.look_point = j.hoofd() if d < 4.5 else omstander.position + Vector3(-2, 1.3, 1); omstander.tick(dt); os_t -= dt
		if d < .55: j.position += (j.position - omstander.position).normalized() * (.55 - d)
		if d < 2.4 and os_t <= 0 and os_gezegd < 2: main.hud.zeg("Man", OS_ZIN[int(g.nacht) % 3][os_gezegd], 4.2); os_gezegd += 1; os_t = 5.0; bezocht.zeg_t = t + 4.0
		if d < 3.0: omstander.draai(j.position - omstander.position, .03)
	for q in punten:
		var d: float = Vector2(j.position.x - q.p.x, j.position.z - q.p.z).length()
		if d < q.r and d < bd: bd = d; dichtst = q
	main.hud.keuze.text = dichtst.e if not dichtst.is_empty() and dichtst.e != "" and not dichtst.has("gedaan") else ""
	if not dichtst.is_empty() and not dichtst.has("gezien") and t > float(bezocht.get("zeg_t", 1.5)): dichtst.gezien = 1; bezocht.zeg_t = t + 4.2; main.hud.zeg("", dichtst.t, 4.4)
	nu = dichtst
	if j.position.z < -7.6 or j.position.z > 14.0: naar_krant()
var nu: Dictionary = {}
func e() -> void:
	if nu.is_empty() or nu.e == "" or nu.has("gedaan") or main.jebbe.state != Fighter.S.VRIJ: return
	nu.gedaan = 1; main.hud.zeg("", nu.d, 5); bezocht.zeg_t = t + 5.0; main.Thuis.D.prikkel = clampf(main.Thuis.D.prikkel + nu.get("rust", .02), .08, .7)
	if not nu.has("f"): main.jebbe.draai(nu.p - main.jebbe.position, .8); main.jebbe._start("oprapen")
func fkey() -> void:
	if nu.is_empty() or not nu.has("f") or nu.has("gedaan"): return
	nu.gedaan = 1; (nu.f as Node3D).visible = false; main.sfx.speel("scheur", main.jebbe.jp[4], 0, 1.2); main.hud.zeg("", "Je vouwt hem op en stopt hem in je zak. Thuis hang je hem niet op. Je gooit hem ook niet weg.", 5); bezocht.zeg_t = t + 5.0
func naar_krant() -> void:
	if klaar: return
	klaar = true; main.fase = main.F.KRANT; main.ft = 0; main.hud.keuze.text = ""; main.hud.onder_t = 0; main.hud.hint_t = 0; main.sfx.speel("krant", main.cam.position, 4); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	pagina = Krant.pagina(main.hud, g, foto.get_texture() if DisplayServer.get_name() != "headless" else null); pagina.modulate.a = 0.0; _plaats(0.0)
	var l := Label.new(); l.text = "Enter: naar huis"; l.position = Vector2(0, 672); l.size = Vector2(1000, 24); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_color_override("font_color", Color(.75, .74, .7)); pagina.add_child(l)
func _plaats(u: float) -> void:
	if not is_inside_tree(): return
	var s := get_viewport().get_visible_rect().size; var k := minf(s.x / 1060.0, s.y / 730.0); pagina.scale = Vector2.ONE * k * lerpf(.92, 1.0, u); pagina.rotation = lerpf(.05, 0.0, u); pagina.position = (s - Vector2(1000, 700) * pagina.scale) * .5
func krant_tick(dt: float) -> void:
	main.jebbe.tick(dt); var u := smoothstep(.3, 1.1, main.ft); pagina.modulate.a = u; _plaats(u)
