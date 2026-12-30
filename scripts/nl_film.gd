extends Node
## Filmscenes: shots met een rijdende camera, echte personages, ondertitels en geluid. Bij samen spelen speelt dezelfde scene bij allebei.
## Overslaan met spatie of Enter. Wat er na de scene anders is, staat in nl_spel.gd; hier alleen wat je ziet.
const Vies := preload("res://scripts/nl_vies.gd"); const Pl := preload("res://scripts/nl_plekken.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const Kar := preload("res://scripts/karakters.gd"); const Fighter := preload("res://scripts/fighter.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
var g; var spel; var bezig := false; var naam := ""; var S: Array = []; var i := 0; var t := 0.0; var tt := 0.0; var A: Array = []; var klaar_: Callable; var V; var los: Array = []; var br := {}; var bs := {}; var weg: Array = []; var m := {}; var laag: CanvasLayer; var onder: Label; var lens: Control; var lenzen: Array = []; var strook: Array = []; var zwart: ColorRect; var oud_fov := 62.0; var schud := 0.0; var over: Label; var waas: ColorRect; var gl: AudioStreamPlayer3D
func start(m_, s) -> void:
	g = m_; spel = s; laag = CanvasLayer.new(); laag.layer = 30; laag.visible = false; add_child(laag); lens = Control.new(); lens.set_anchors_preset(Control.PRESET_FULL_RECT); lens.mouse_filter = Control.MOUSE_FILTER_IGNORE; lens.draw.connect(_lens); laag.add_child(lens)
	waas = ColorRect.new(); waas.set_anchors_preset(Control.PRESET_FULL_RECT); waas.mouse_filter = Control.MOUSE_FILTER_IGNORE; var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/nl_waas.gdshader"); waas.material = wm; waas.visible = false; laag.add_child(waas)
	for k in 2: var b := ColorRect.new(); b.color = Color.BLACK; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.set_anchors_preset(Control.PRESET_TOP_WIDE if k == 0 else Control.PRESET_BOTTOM_WIDE); laag.add_child(b); strook.append(b)
	zwart = ColorRect.new(); zwart.color = Color(0, 0, 0, 0); zwart.set_anchors_preset(Control.PRESET_FULL_RECT); zwart.mouse_filter = Control.MOUSE_FILTER_IGNORE; laag.add_child(zwart)
	onder = O_.tekst(laag, "", 26, O_.WIT, true); onder.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); onder.offset_top = -170; onder.offset_bottom = -104; onder.offset_left = 160; onder.offset_right = -160; onder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; onder.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; onder.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; onder.add_theme_constant_override("outline_size", 8); onder.add_theme_color_override("font_outline_color", Color(0, 0, 0, .85))
	over = O_.tekst(laag, "Spatie: overslaan", 15, Color(1, 1, 1, .45)); over.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); over.offset_left = -190; over.offset_top = -46
func speel(n: String, d: Dictionary, na: Callable) -> void:
	naam = n; m = {"d": d}; klaar_ = na; S = []; A = []; los = []; br = {}; bs = {}; lenzen = []; i = -1; tt = 0.0; bezig = true; laag.visible = true; oud_fov = g.cam.fov; V = spel.vies; g.jebbe.visible = false; g.jebbe.wil.move = Vector3.ZERO; onder.text = ""; zwart.color.a = 1.0
	var ca := CameraAttributesPractical.new(); ca.dof_blur_far_enabled = true; ca.dof_blur_far_distance = 6.0; ca.dof_blur_far_transition = 6.0; ca.dof_blur_amount = .06; g.cam.attributes = ca
	call("_" + n, d); _volgende()
func stop() -> void:
	if not bezig: return
	while i < S.size():
		if i >= 0 and S[i].has("uit"): S[i].uit.call()
		i += 1
	_opruimen()
func _opruimen() -> void:
	bezig = false; laag.visible = false; waas.visible = false; over.visible = true; g.cam.fov = oud_fov; g.cam.attributes = null; g.jebbe.visible = true; g.cpos = g.jebbe.position + Vector3(0, 1.45, 0)
	for n in weg: if is_instance_valid(n): n.visible = true
	weg = []
	for a in A: a.queue_free()
	for q in los: if is_instance_valid(q): q.queue_free()
	for k in br: br[k].queue_free()
	if is_instance_valid(gl): gl.queue_free()
	A = []; los = []; br = {}; bs = {}; lenzen = []; var k := klaar_; klaar_ = Callable()
	if k.is_valid(): k.call()
func _volgende() -> void:
	if i >= 0 and S[i].has("uit"): S[i].uit.call()
	i += 1; t = 0.0; onder.text = ""
	if i >= S.size(): _opruimen(); return
	if S[i].has("in"): S[i]["in"].call()
## een shot: duur, camera van en naar, kijkpunt van en naar, beeldhoek, wat er begint, wat er elk beeld gebeurt, wat er aan het eind geldt (ook bij overslaan)
func shot(d: float, a: Vector3, b: Vector3, ka: Vector3, kb: Vector3, fov: float, in_ := Callable(), tik_ := Callable(), uit := Callable()) -> void:
	var q := {"d": d, "a": a, "b": b, "ka": ka, "kb": kb, "fov": fov}
	if in_.is_valid(): q["in"] = in_
	if tik_.is_valid(): q["tik"] = tik_
	if uit.is_valid(): q["uit"] = uit
	S.append(q)
func _sp(ja: bool, p: Vector3, k: Color, n: int, kr: float, dik: float) -> void:
	if ja: V.spat(p, k, n, kr, dik)
func _gl(ja: bool, n: String, p: Vector3, vol := 0.0, toon := 1.0) -> void:
	if ja: geluid(n, p, vol, toon)
func duur(id: String, mn := 0.0) -> float: var s = Stem.st("film_" + id); return maxf(mn, (s.get_length() if s else 2.0) + .5)
func zeg(bij: Node3D, id: String) -> void:
	var w := id.get_slice("_", 0); onder.text = "%s:  %s" % [w.capitalize(), Stem.FILM[w][id.substr(w.length() + 1)]]; Stem.speel("film_" + id, bij, 1.5, 3.0)
func geluid(n: String, p: Vector3, vol := 0.0, toon := 1.0) -> void: g.sfx.speel(n, p, vol, toon)
func stemgeluid(n: String, bij: Node3D, vol := 0.0, toon := 1.0) -> AudioStreamPlayer3D: return Stem.speel(n, bij, .3, vol, toon)
func _process(_d: float) -> void: pass
func na(dt: float) -> void:
	## na alles wat de wereld dit beeld doet: spelers verbergen, figuren bewegen, camera zetten
	if not bezig: return
	g.jebbe.visible = false
	for id in g.net.spelers: var s = g.net.spelers[id]; s.lijf.n.visible = false; s.bord.visible = false
	t += dt; tt += dt; var q: Dictionary = S[i]; var x := clampf(t / q.d, 0, 1); x = x * x * (3 - 2 * x)
	for a in A:
		if a.state == Fighter.S.DOET and a.clip.is_empty(): a.zet(Fighter.S.VRIJ)
		a.wil.move = a.get_meta("loop", Vector3.ZERO); a.adem = 100.0; a.tick(dt)
	for k in br: br[k].emitting = false
	if q.has("tik"): q.tik.call(t, dt)
	if m.has("f"): m.f.tik(dt, g.cam.global_position)
	for k in bs: Vies.stroom(bs[k], dt)
	schud = maxf(0.0, schud - dt * .8); var p: Vector3 = q.a.lerp(q.b, x) + Vector3(sin(tt * 37.0), cos(tt * 31.0), sin(tt * 43.0)) * schud * .035 + Vector3(sin(tt * 1.1), cos(tt * .8), 0) * .004; var k_: Vector3 = q.ka.lerp(q.kb, x)
	g.cam.global_transform = Transform3D(Basis.looking_at((k_ - p).normalized(), Vector3.UP), p); g.cam.fov = q.fov; (g.cam.attributes as CameraAttributesPractical).dof_blur_far_distance = p.distance_to(k_) * 1.5 + .25; (g.cam.attributes as CameraAttributesPractical).dof_blur_far_transition = p.distance_to(k_) * 1.8 + .3
	if q.has("rol"): g.cam.rotate_object_local(Vector3.BACK, lerpf(q.rol.x, q.rol.y, x))
	over.visible = not m.get("vast", false); waas.visible = m.get("wazig", 0.0) > .001 or m.get("trip", 0.0) > .001
	if waas.visible: waas.material.set_shader_parameter("wazig", m.get("wazig", 0.0)); waas.material.set_shader_parameter("trip", m.get("trip", 0.0))
	var h: float = get_viewport().get_visible_rect().size.y * .105 * minf(1.0, tt * 2.5); strook[0].offset_bottom = h; strook[1].offset_top = -h; zwart.color.a = maxf(1.0 - tt * 2.2, 0.0)
	if i == S.size() - 1: zwart.color.a = maxf(zwart.color.a, clampf((t - q.d + .5) * 2.2, 0, 1))
	zwart.color.a = maxf(zwart.color.a, m.get("zw", 0.0))
	for l in lenzen: l[1] += dt * l[3] * (.02 + .05 * sin(l[4] + tt * .7)); l[2] = minf(l[2] + dt * .4, l[5])
	lens.queue_redraw()
	if m.has("lap") and is_instance_valid(m.lap.n): spel.herstel.leg(m.lap)
	if t >= q.d: _volgende()
func toets(k: int) -> bool:
	if not bezig: return false
	if k in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] and tt > .6 and not m.get("vast", false): stop()      # het begin kijk je de eerste keer helemaal
	return k != KEY_ESCAPE
# ------------------------------------------------------------------ hulp
func ruim(p: Vector3, r: float) -> void:
	## geparkeerde auto's vlak bij de scene even uit beeld, anders staat de camera erin
	for rec in g.wereld.autos.values():
		if Vector2(rec.p.x - p.x, rec.p.z - p.z).length() < r:
			for n in rec.nodes: if is_instance_valid(n) and n.visible: n.visible = false; weg.append(n)
func _bezet(p: Vector3) -> bool: var q := Vector3(p.x, 0, p.z); var u: Vector3 = g.wereld.duw_stil(q, .25); return u.distance_to(q) > .01
func acteur(k: String, p: Vector3, naar: Vector3) -> Fighter: var f: Fighter = g._speler(k); f.plaats(p, atan2(-(naar.x - p.x), -(naar.z - p.z))); f.naam = Kar.L[k].naam; A.append(f); f.tick(.016); return f
func doe(f: Fighter, c: String) -> void: f.clip = {}; f.zet(Fighter.S.DOET); f.speel(c)
func hand(f: Fighter, h := 1) -> Vector3: var b := 7 + h * 3; return g.houder.global_position + f.jp[b] + f.global_basis * f.B[b] * Vector3((.045 if h == 1 else -.045), -.06, -.02)
func mond(f: Fighter) -> Vector3: return g.houder.global_position + f.jp[4] + f.global_basis * f.B[4] * Vector3(0, .045, -.11)
func heup(f: Fighter) -> Vector3: return g.houder.global_position + f.jp[0]
func spuit(k: String, van: Vector3, naar: Vector3, d: float) -> void:
	if not br.has(k):
		match k:
			"plas", "plas2": br[k] = V.bron(Vies.PIS, .0028, 40, 1.6)
			"kots": br[k] = V.bron(Vies.KOTS, .0055, 260, 11.0)
			"kots2": br[k] = V.bron(Vies.KOTS, .005, 160, 11.0)
			"brok": br[k] = V.brokken(Color(.44, .17, .035), 26)
			"brok2": br[k] = V.brokken(Color(.15, .22, .05), 16)
			"dun": br[k] = V.bron(Color(.17, .085, .03), .0045, 140, 9.0)
			"bloed": br[k] = V.bron(BLOED, .0045, 150, 8.0)
			"vet": br[k] = V.bron(Color(.75, .50, .12, .8), .004, 24, 6.0)
		match k:
			"plas", "plas2": bs[k] = V.buisstraal(Vies.PIS, Vies.PIS, .0046, .8, .16, .25, 34.0, .06)
			"kots": bs[k] = V.buisstraal(Vies.KOTS, Vies.KOTS.darkened(.45), .017, 2.7, .34, .42, 26.0, .28)
			"kots2": bs[k] = V.buisstraal(Vies.KOTS, Vies.KOTS.darkened(.45), .015, 2.3, .34, .42, 26.0, .28)
			"bloed": bs[k] = V.buisstraal(BLOED, BLOED.darkened(.5), .008, 1.5, .24, .30, 30.0, .08)
			"dun": bs[k] = V.buisstraal(Color(.17, .085, .03), Color(.09, .04, .015), .010, 1.6, .32, .35, 32.0, .2)
	Vies.straal(br[k], van, naar, d)
	if bs.has(k): Vies.stuur(bs[k], van, naar, d)
func klodder(n: int, k := Vies.KOTS) -> void: for q in n: lenzen.append([randf(), randf_range(-.05, .9), .01, randf(), randf() * 9.0, randf_range(.02, .085), k.darkened(randf() * .35), randi()])
func _lens() -> void:
	var r := lens.size
	for l in lenzen:
		var R: float = l[2] * r.y * 2.6; var k: Color = Color.WHITE.lerp(Color(.5, .5, .5), float(l[3])); lens.draw_set_transform(Vector2(l[0] * r.x, l[1] * r.y), sin(l[4]) * .35, Vector2.ONE); lens.draw_texture_rect(Vies._smeer(2 if l[6].r > l[6].g * 6.0 else 0, int(l[7]) % 4)[0], Rect2(-R * .5, -R * .42, R, R * 1.15), false, k)
	lens.draw_set_transform(Vector2.ZERO)
# ------------------------------------------------------------------ De Uitbuiter
func _opdracht(o: String, zin: String) -> void:
	spel.app("Jebbe", {"schijt": "Weet je wat er mist bij die gehaktbal? Jij. Schijt in het eten.", "pis": "Zijn glas is halfleeg. Doe er iets aan. Pis erin.", "kots": "Hij kijkt niet blij. Kots hem compleet onder."}[o]); onder.text = zin
func _schijt(_d: Dictionary) -> void:
	var kl = spel.klant; var K := Pl.KEUKEN; var b := Vies.bord(V, K + Vector3(0, .30, 0)); los.append(b); var kr := Vies.ding(V, Vies.blok(Vector3(.46, .29, .34)), K + Vector3(0, .15, 0), Vies.stof(Color(.36, .22, .10), .8)); los.append(kr)
	var J := acteur("juan", K + Vector3(.30, 0, -.02), K + Vector3(3, 0, -.02)); var dr: Array = []; m.n = 0
	shot(2.6, K + Vector3(-1.9, 1.5, 1.7), K + Vector3(-1.5, 1.35, 1.4), K + Vector3(.2, 1.1, 0), K + Vector3(.25, .9, 0), 40, func(): _opdracht("schijt", ""); geluid("tril", K, 0))
	shot(maxf(4.4, duur("juan_persen")), K + Vector3(-1.15, .62, .95), K + Vector3(-.80, .52, .60), K + Vector3(.18, .62, 0), K + Vector3(.10, .50, 0), 36, func(): doe(J, "poep"); zeg(J, "juan_persen"), func(x: float, dt: float):
		var hp: Vector3 = heup(J) - J.global_basis.z * -.0 + J.global_basis.z * .19 + Vector3(0, -.05, 0)
		if x > 1.0 and m.n == 0: m.n = 1; geluid("poep", hp, 4)
		if x > 1.25:      # komt er langzaam uit en valt dan
			for k in 3:
				var s0 := 1.25 + k * .75; var y := x - s0
				if y < 0: continue
				if dr.size() <= k: var st := Vies.ding(V, Vies.bol(.026, .13), hp, Vies.stof(Vies.STRONT, .25)); los.append(st); dr.append([st, false])
				if y < .55: dr[k][0].global_position = hp + Vector3(0, -.10 * y / .55, 0); dr[k][0].scale = Vector3(1, clampf(y / .5, .1, 1), 1)
				elif not dr[k][1]:
					dr[k][0].global_position.y -= dt * 2.2
					if dr[k][0].global_position.y < K.y + .37: dr[k][1] = true; dr[k][0].queue_free(); geluid("splat", K, 3, 1.1); V.spat(b.global_position + Vector3(0, .06, 0), Vies.STRONT, 26, 1.7, .006); _erop(b)
		if x > 3.5 and x < 4.2: spuit("dun", hp, b.global_position + Vector3(sin(x * 30) * .05, .05, cos(x * 23) * .05), .16)
		if x > 3.5 and m.n == 1: m.n = 2; geluid("poep", hp, 6, .8); V.spat(b.global_position + Vector3(0, .08, 0), Color(.17, .085, .03), 60, 2.4, .005)
	, func():
		for k in 3: if not m.has("drol") or m.drol.scale.x < 1.1: _erop(b))
	shot(3.0, K + Vector3(-.44, .66, .34), K + Vector3(-.26, .52, .20), b.position + Vector3(0, .04, 0), b.position + Vector3(0, .05, 0), 30, func(): Vies.damp(b, Vector3(0, .10, 0)); J.plaats(K + Vector3(1.2, 0, -1.2), 0); _blaadje(b); geluid("plof", K, -8, 1.6), func(x: float, _dt: float): _vliegen(b.global_position + Vector3(0, .14, 0), x))
	_opdienen(J, b, null, "juan_smakelijk")
	var bek := func(): return kl.global_position + Vector3(0, 1.27, -.26)
	shot(4.6, Pl.TAFEL + Vector3(-.75, 1.22, -1.0), Pl.TAFEL + Vector3(-.42, 1.18, -.62), bek.call(), bek.call(), 32, func(): kl.hap = 0.0; m.hap = Vies.ding(V, Vies.bol(.022), kl.hand(1), Vies.stof(Vies.STRONT, .25)); los.append(m.hap); m.n = 0, func(x: float, _dt: float): _eten(kl, x, true))
	shot(duur(spel.klant_n + "_kaneel"), Pl.TAFEL + Vector3(-.10, 1.22, -.72), Pl.TAFEL + Vector3(.05, 1.20, -.50), bek.call(), bek.call() + Vector3(0, .02, 0), 30, func(): zeg(kl, spel.klant_n + "_kaneel"), func(x: float, _dt: float): kl.kijk = sin(x * 1.3) * 10.0; kl.hap = 1.0 if fmod(x, 2.6) > 1.9 else 0.0)
	shot(duur(spel.klant_n + "_bal", 3.4), Pl.TAFEL + Vector3(.45, 1.35, -.70), Pl.TAFEL + Vector3(.30, 1.28, -.52), b.position, bek.call(), 36, func(): zeg(kl, spel.klant_n + "_bal"); kl.hap = 0.0; kl.knik = -10.0, func(x: float, _dt: float): kl.schrik = 1.0 if x > 1.7 else 0.0)
	S[-3].ka = bek.call(); S[-1].ka = Pl.TAFEL + Vector3(0, .82, .10); _feest(kl)
func _pis(_d: Dictionary) -> void:
	var kl = spel.klant; var K := Pl.KEUKEN; var kr := Vies.ding(V, Vies.blok(Vector3(.40, .50, .34)), K + Vector3(-.40, .25, 0), Vies.stof(Color(.36, .22, .10), .8)); los.append(kr); var gl_ := Vies.glas(V, K + Vector3(-.40, .50, 0), Color(.86, .62, .10, .82), .15); los.append(gl_); var J := acteur("juan", K + Vector3(.22, 0, 0), K + Vector3(-3, 0, 0)); m.n = 0; var pl_: Array = []
	shot(2.6, K + Vector3(-1.7, 1.5, 1.9), K + Vector3(-1.4, 1.3, 1.5), K + Vector3(0, 1.1, 0), K + Vector3(-.1, .9, 0), 40, func(): _opdracht("pis", ""); geluid("tril", K, 0))
	shot(5.4, K + Vector3(-1.15, .92, 1.05), K + Vector3(-.98, .74, .62), K + Vector3(-.15, .80, 0), K + Vector3(-.36, .60, 0), 34, func(): doe(J, "plas"); zeg(J, "juan_pis"); geluid("plas", K, 2), func(x: float, dt: float):
		if x > .8 and x < 4.9:
			var doel: Vector3 = gl_.global_position + Vector3(sin(x * 5.0) * .018, .12, cos(x * 3.7) * .018); if x > 1.0 and x < 1.35: doel += Vector3(.10, -.10, .06)
			spuit("plas", heup(J) + J.global_basis * Vector3(0, -.04, -.20), doel, .30); Vies.vul(gl_, clampf(.15 + (x - .8) * .27, 0, 1.0))
			if x > 3.9:      # loopt over
				if pl_.is_empty(): pl_.append(V.plas(K + Vector3(-.40, .50, 0), Vies.PIS)); pl_.append(V.plas(K + Vector3(-.50, .015, .12), Vies.PIS))
				Vies.groei(pl_[0], dt * .16, .17); Vies.groei(pl_[1], dt * .5, .5); _sp(Engine.get_process_frames() % 6 == 0, gl_.global_position + Vector3(0, .13, 0), Vies.PIS, 3, .8, .004)
	, func(): Vies.vul(gl_, 1.0))
	shot(3.0, K + Vector3(-.62, .74, .40), K + Vector3(-.54, .68, .26), K + Vector3(-.40, .58, 0), K + Vector3(-.40, .57, 0), 30, func(): J.plaats(K + Vector3(1.3, 0, -1.0), 0); Vies.ding(gl_, Vies.buis(.031, .031, .012), Vector3(0, .126, 0), Vies.stof(Color(.95, .90, .72, .9), .6)); Vies.ding(gl_, Vies.buis(.004, .004, .22, 8), Vector3(.012, .12, 0), Vies.stof(Color(.85, .08, .10), .4), Vector3(0, 0, -.25)); Vies.ding(gl_, Vies.buis(.001, .035, .022, 8), Vector3(-.030, .165, 0), Vies.stof(Color(.95, .35, .55), .6), Vector3(0, 0, .35)); Vies.damp(gl_, Vector3(0, .16, 0), Color(.9, .85, .6, .07)); geluid("tik", K, -6, 1.5))
	_opdienen(J, null, gl_, "juan_smakelijk"); var bek: Vector3 = kl.global_position + Vector3(0, 1.27, -.26)
	shot(4.4, Pl.TAFEL + Vector3(.55, 1.24, -.85), Pl.TAFEL + Vector3(.32, 1.22, -.55), bek, bek + Vector3(0, .03, 0), 32, func(): m.n = 0, func(x: float, _dt: float):
		kl.hap = 1.0 if x > .5 and x < 3.5 else 0.0; gl_.global_position = (kl.hand(1) + Vector3(0, -.05, 0)) if x > .3 else gl_.global_position; gl_.rotation.x = lerpf(gl_.rotation.x, 1.25 if x > .9 and x < 3.4 else 0.0, .12); Vies.vul(gl_, clampf(1.0 - (x - 1.0) * .45, 0.05, 1.0))
		if x > 1.0 and m.n < int((x - 1.0) / .55) + 1 and m.n < 5: m.n += 1; geluid("glij" if m.n % 2 else "pers0", bek, -10, 1.7)
	, func(): gl_.rotation = Vector3.ZERO; gl_.global_position = Pl.TAFEL + Vector3(.24, .765, .16); Vies.vul(gl_, .04))
	shot(duur(spel.klant_n + "_sap"), Pl.TAFEL + Vector3(-.12, 1.22, -.70), Pl.TAFEL + Vector3(.0, 1.20, -.50), bek, bek, 30, func(): zeg(kl, spel.klant_n + "_sap"); geluid("happen", bek, -4, .8), func(x: float, _dt: float): kl.kijk = sin(x * 1.4) * 9.0)
	shot(duur(spel.klant_n + "_bio"), Pl.TAFEL + Vector3(.5, 1.32, -.72), Pl.TAFEL + Vector3(.32, 1.26, -.55), bek, bek, 34, func(): zeg(kl, spel.klant_n + "_bio"); kl.knik = -8.0, func(x: float, _dt: float): kl.schrik = 1.0 if x > 3.2 else 0.0)
	_feest(kl)
func _kots(_d: Dictionary) -> void:
	var kl = spel.klant; var T := Pl.TAFEL; var bek: Vector3 = kl.global_position + Vector3(0, 1.27, -.26); var J := acteur("juan", T + Vector3(-.98, 0, .55), kl.global_position + Vector3(0, 0, -.02)); var b := Vies.bord(V, T + Vector3(0, .765, .12)); los.append(b); m.n = 0; var pl_: Array = []; m.vast = []
	shot(2.8, T + Vector3(-1.9, 1.6, -1.9), T + Vector3(-1.6, 1.45, -1.6), T + Vector3(-.4, 1.1, .5), T + Vector3(-.4, 1.1, .5), 42, func(): _opdracht("kots", ""); geluid("tril", J.position, 0); kl.kijk = 40.0)
	shot(4.6, T + Vector3(.95, 1.42, -1.25), T + Vector3(.62, 1.34, -.92), bek + Vector3(-.30, .02, 0), bek + Vector3(-.15, -.04, 0), 40, func(): doe(J, "kots"), func(x: float, dt: float):
		for k in 2:
			var s0: float = [.88, 2.08][k]; var hoofd: Vector3 = kl.global_transform * (kl.mens.loc[4] * kl.mens.maat) + Vector3(0, .13, 0)
			if x > s0 - .25 and m.n == k: m.n = k + 1; geluid("kots", mond(J), 6, 1.0 - k * .1); schud = .8
			if x > s0 and x < s0 + .95:
				spuit("kots", mond(J), hoofd + Vector3(sin(x * 19) * .06, sin(x * 13) * .10 - .05, 0), .22); spuit("brok", mond(J), hoofd, .22); spuit("brok2", mond(J), hoofd + Vector3(0, -.15, 0), .22); kl.schrik = 1.0
				if pl_.is_empty(): pl_ = [V.plas(T + Vector3(-.05, .768, .15), Vies.KOTS), V.plas(kl.global_position + Vector3(-.2, .015, -.1), Vies.KOTS)]
				Vies.groei(pl_[0], dt * .28, .42); Vies.groei(pl_[1], dt * .45, .9)
				if m.vast.size() < 46 and randf() < .8: _op_lijf(kl)
				if randf() < .22: V.spat(hoofd, Vies.KOTS, 14, 2.0, .007)
	, func():
		while m.vast.size() < 46: _op_lijf(kl))
	shot(duur("juan_sorry"), T + Vector3(-.15, 1.30, -1.05), T + Vector3(-.10, 1.26, -.75), bek, bek, 34, func(): zeg(J, "juan_sorry"); kl.schrik = 0.0; kl.kijk = 0.0; J.zet(Fighter.S.VRIJ); J.clip = {}, func(_x: float, _dt: float): spuit("kots2", kl.global_transform * (kl.mens.loc[4] * kl.mens.maat) + Vector3(.02, .02, -.12), T + Vector3(.02, .77, .2), .30))
	shot(duur(spel.klant_n + "_waarom"), T + Vector3(.35, 1.24, -.78), T + Vector3(.22, 1.22, -.58), bek, bek, 30, func(): zeg(kl, spel.klant_n + "_waarom"), func(x: float, _dt: float): kl.schrik = 0.0; kl.knik = -6.0 if x > 2.5 else 0.0)
	_feest(kl)
func _op_lijf(kl) -> void:
	## kots die op zijn gezicht en borst plakt en meebeweegt
	var n: int = m.vast.size(); var d: Decal
	if n < PLEK.size():
		var q: Array = PLEK[n]; var at := BoneAttachment3D.new(); at.bone_name = q[0]; kl.mens.skel.add_child(at); los.append(at); d = Vies.smeer(at, q[1], q[2], q[3], 0, n % 4, randf_range(-.25, .25)); m.vast.append(d)
	else: m.vast.append(null)
	for v in m.vast: if v: v.modulate.a = minf(1.0, v.modulate.a + .12)
const PLEK := [["head", Vector3(-.01, .12, -.10), Vector3(0, 0, 1), .21], ["chest", Vector3(.02, .02, -.14), Vector3(0, 0, 1), .34], ["head", Vector3(-.07, .15, -.05), Vector3(1, -.2, .7), .19], ["chest", Vector3(-.10, -.10, -.12), Vector3(.3, 0, 1), .30], ["head", Vector3(.06, .10, -.07), Vector3(-1, 0, .9), .17], ["head", Vector3(0, .22, -.03), Vector3(0, -1, .5), .20], ["chest", Vector3(.12, -.14, -.10), Vector3(-.3, 0, 1), .30]]
func _erop(b: Node3D) -> void:
	if not m.has("drol"): m.drol = Vies.drol(b, Vector3(.012, .030, .012), .72)
	else: m.drol.scale = Vector3.ONE * (float(m.drol.scale.x) + .20)
func _blaadje(b: Node3D) -> void: for q in 5: Vies.ding(b, Vies.bol(.012, .006), Vector3(-.02 + q * .012, .135, .008 * (q % 2)), Vies.stof(Color(.10, .32, .05), .5))
func _vliegen(p: Vector3, x: float) -> void:
	if not m.has("vl"):
		m.vl = []
		for q in 5: var v := Vies.ding(V, Vies.bol(.0045), p, Vies.stof(Color(.02, .02, .02), .4)); los.append(v); m.vl.append(v)
	for q in 5: m.vl[q].global_position = p + Vector3(sin(x * (5.1 + q) + q * 2), sin(x * (7.3 + q * .7) + q) * .5, cos(x * (6.2 + q * .8) + q * 3)) * (.09 + .02 * q)
func _opdienen(J: Fighter, b: Node3D, gl_: Node3D, zin: String) -> void:
	var T := Pl.TAFEL; var ding_ := b if b else gl_
	shot(duur(zin, 3.0), T + Vector3(-1.5, 1.5, -1.7), T + Vector3(-1.25, 1.35, -1.35), T + Vector3(-.2, 1.1, .2), T + Vector3(0, .95, .2), 42, func(): J.plaats(T + Vector3(-.92, 0, .05), atan2(-.92, -.05) + 0.0); J.yaw = -PI / 2; J.rotation.y = J.yaw; doe(J, "draagt"); zeg(J, zin), func(x: float, _dt: float):
		if x < 1.3: ding_.global_position = (hand(J, 0) + hand(J, 1)) * .5 + Vector3(0, .03, 0)
		else:
			if J.clip_name == "draagt": doe(J, "reikt"); geluid("tik", T, -4, .8)
			ding_.global_position = ding_.global_position.lerp(T + (Vector3(0, .765, .12) if b else Vector3(.20, .765, .10)), .18)
		spel.klant.kijk = 35.0 if x < 1.6 else 0.0
	, func(): ding_.global_position = T + (Vector3(0, .765, .12) if b else Vector3(.20, .765, .10)); J.plaats(T + Vector3(-1.9, 0, -.6), -PI / 2); J.clip = {}; J.zet(Fighter.S.VRIJ); J.basis_houding = Fighter.M.RELAX)
func _eten(kl, x: float, smeer: bool) -> void:
	var f := fmod(x, 1.5); kl.hap = 1.0 if f > .35 and f < 1.0 else 0.0; kl.knik = -12.0 if f < .35 or f > 1.1 else 0.0; m.hap.global_position = kl.hand(1) + Vector3(0, .03, -.02); m.hap.visible = f < .85
	if f > .80 and m.n < int(x / 1.5) + 1:
		m.n += 1; geluid("happen", kl.mond(), 2, .9); V.spat(kl.mond(), Vies.STRONT, 10, .9, .004)
		if smeer: _smeer(kl)
func _smeer(kl) -> void:
	if not m.has("veeg"):
		var at := BoneAttachment3D.new(); at.bone_name = "head"; kl.mens.skel.add_child(at); los.append(at); m.veeg = [Vies.smeer(at, Vector3(.004, .035, -.10), Vector3(0, 0, 1), .115, 1, 0), Vies.smeer(at, Vector3(-.035, .055, -.09), Vector3(.5, 0, 1), .10, 1, 1, .5), Vies.smeer(at, Vector3(.03, .01, -.09), Vector3(-.4, 0, 1), .11, 1, 2, -.3)]
	for v in m.veeg:
		if v.modulate.a < 1.0: v.modulate.a = minf(1.0, v.modulate.a + .6); break
# de klant kotst de hele zaak onder
func _raakt(van: Vector3, h: float, ver: float) -> Array:
	## waar komt een straal in de zaal terecht: vloer of muur. Geeft [punt, normaal]
	var r := Vector3(sin(h), 0, -cos(h)); var o: Vector3 = Pl.UO; var tx := ((o.x + (24.48 if r.x > 0 else 16.22)) - van.x) / (r.x if absf(r.x) > .001 else .001); var tz := ((o.z + (15.8 if r.z > 0 else -13.78)) - van.z) / (r.z if absf(r.z) > .001 else .001); var tm := minf(absf(tx), absf(tz))
	if ver >= tm: return [Vector3(van.x + r.x * tm, randf_range(.5, 2.1), van.z + r.z * tm), Vector3(-signf(r.x), 0, 0) if absf(tx) < absf(tz) else Vector3(0, 0, -signf(r.z))]
	var p := van + r * ver; p.y = .015
	for q in Pl.TAFELS: if absf(p.x - o.x - q.x) < .46 and absf(p.z - o.z - q.z) < .41: p.y = .768
	return [p, Vector3.UP]
func _straalt(kl, h: float, ver: float, dt: float, n := 1) -> void:
	kl.rotation.y = -h; var a := _raakt(kl.mond(), h, ver); var d := .22 + ver * .07; spuit("kots", kl.mond(), a[0], d); spuit("brok", kl.mond(), a[0], d); spuit("brok2", kl.mond(), a[0], d); schud = maxf(schud, .5); m.pt = m.get("pt", 0.0) - dt
	if m.pt <= 0.0 and m.pl.size() < 200:
		m.pt = .07
		for q in n: var c := _raakt(kl.mond(), h + randf_range(-.12, .12), ver * randf_range(.8, 1.15)); m.pl.append([V.plas(c[0], Vies.KOTS.darkened(randf() * .3), c[1]), randf_range(.28, .75) * (1.0 if c[1] == Vector3.UP else .7)])
		if randf() < .4: V.spat(a[0], Vies.KOTS, 16, 2.2, .008); geluid("splat", a[0], -4, randf_range(.8, 1.2))
func _dweil(dt: float) -> void: for q in m.pl: Vies.groei(q[0], dt * .9, q[1])
func _feest(kl) -> void:
	var o: Vector3 = Pl.UO; var p: Vector3 = kl.global_position; m.pl = []; var bek := p + Vector3(0, 1.22, -.32); var gast = spel.gast
	shot(1.7, p + Vector3(-.10, 1.18, -1.15), p + Vector3(0, 1.18, -.85), bek, bek, 30, func(): kl.hap = 0.0; kl.schrik = 0.0; kl.knik = 6.0; geluid("gerommel0", p, 8, .7); onder.text = "", func(x: float, _dt: float): kl.kots = .25 * absf(sin(x * 7.0)); schud = .15 * x)
	shot(3.4, p + Vector3(-1.05, 1.15, -1.9), p + Vector3(-.8, 1.05, -1.5), bek + Vector3(0, -.05, -.2), bek + Vector3(0, -.1, -.5), 44, func(): kl.kots = 1.0; kl.knik = 0.0; geluid("kots", p, 8, .85); stemgeluid("roep_" + spel.klant_n, kl, -4, .8), func(x: float, dt: float):
		_straalt(kl, sin(x * 2.2) * .35, .5 + x * 1.0, dt); _dweil(dt)
		if x > 1.6 and not m.has("k2"): m.k2 = 1; geluid("kots", p, 8, .75))
	shot(6.0, o + Vector3(17.2, 2.85, -4.4), o + Vector3(18.4, 2.7, -5.6), p + Vector3(0, .9, -.6), p + Vector3(0, .8, -1.6), 66, func(): geluid("kots", p, 9, .7); gast.schrik = 1.0; m.erase("k2"), func(x: float, dt: float):
		_straalt(kl, x * 2.35, 2.6 + sin(x * 3.1) * 1.9, dt, 2); _dweil(dt)
		for k in 3: if x > 1.5 + k * 1.5 and m.get("k3", 0) == k: m.k3 = k + 1; geluid("kots", p, 9, .9 - k * .1))
	shot(2.8, o + Vector3(13.6, 1.65, 3.6), o + Vector3(14.2, 1.6, 3.2), o + Vector3(16.1, 1.7, 2.6), o + Vector3(16.1, 1.65, 2.4), 48, func(): geluid("splat", o + Vector3(16, 1.6, 2.5), 8), func(x: float, dt: float):
		var dl: Vector3 = o + Vector3(16.06, 1.7 + sin(x * 9) * .6, 2.6 + sin(x * 5) * 1.3); var h := atan2(dl.x - p.x, -(dl.z - p.z)); kl.rotation.y = -h; spuit("kots", kl.mond(), dl, .40); m.pt = m.get("pt", 0.0) - dt; _dweil(dt)
		if m.pt < 0 and m.pl.size() < 230: m.pt = .08; m.pl.append([V.plas(dl + Vector3(-.03, randf_range(-.2, .2), 0), Vies.KOTS, Vector3.LEFT), randf_range(.2, .42)]); geluid("splat", dl, -6, randf_range(.8, 1.2)))
	shot(maxf(3.0, duur("truus_goor")), p + Vector3(-.2, 1.25, -2.3), p + Vector3(-.1, 1.2, -1.9), bek, bek, 46, func(): kl.rotation.y = 0.0; geluid("kots", p, 10, .8); klodder(16); m.gz = 0, func(x: float, dt: float):
		if x < 1.7: _straalt(kl, sin(x * 6) * .05, 1.8, dt)
		else: kl.kots = .3
		if x < 1.7 and randf() < .5: klodder(2); _gl(randf() < .3, "splat", g.cam.global_position, 2, 1.1)
		if x > .9 and m.gz == 0: m.gz = 1; zeg(gast, "truus_goor")
		if x > 2.6: gast.schrik = 0.0; gast.kots = 1.0; spuit("kots2", gast.mond(), gast.global_position + Vector3(0, .02, -1.0), .42)
		_dweil(dt), func(): gast.schrik = 0.0; _vol(kl))
	shot(maxf(4.6, duur(spel.klant_n + "_rekening") + 1.2), o + Vector3(23.8, 1.9, -2.2), o + Vector3(22.6, 1.65, -1.6), o + Vector3(19.4, .5, 0.5), p + Vector3(0, .9, 0), 52, func(): lenzen = []; kl.kots = 0.0; kl.buig = .6; gast.kots = .6; onder.text = "", func(x: float, dt: float):
		_dweil(dt)
		if x > .8 and not m.has("rek"): m.rek = 1; zeg(kl, spel.klant_n + "_rekening"); kl.wijs = .0
		if x > 2.6 and not m.has("app"): m.app = 1; spel.app("Jebbe", ["HAHAHAHA. Vijf sterren.", "Ik eet hier nooit meer. Morgen weer?", "Dit is kunst, Juan."][randi() % 3]); geluid("tril", p, 0)
		if x < 2.0 and spel.bezoek.visible: spel.bezoek.lach = 1.0, func(): kl.buig = .35; gast.kots = 0.0; spel.bezoek.lach = 0.0)
func _vol(kl) -> void:
	## overal hangt en ligt het, ook als de scene wordt overgeslagen
	while m.pl.size() < 95: var c := _raakt(kl.global_position + Vector3(0, 1.1, 0), randf() * TAU, randf_range(.6, 6.5)); m.pl.append([V.plas(c[0], Vies.KOTS.darkened(randf() * .3), c[1]), randf_range(.25, .7)])
	for q in m.pl: Vies.groei(q[0], 9.0, q[1])
# ------------------------------------------------------------------ iemand onderplassen
func _nat(d: Dictionary) -> void:
	ruim(Vector3(d.p.x, 0, d.p.y), 5.0)
	var p := Vector3(d.p.x, 0, d.p.y); p.y = 0; var ri := Vector3(d.dir.x, 0, d.dir.y).normalized(); var zij := Vector3(-ri.z, 0, ri.x); zij = -zij if _bezet(p + ri * 1.6 - zij * 1.7) and not _bezet(p + ri * 1.6 + zij * 1.7) else zij; var f = Vies.Figurant.new(); V.add_child(f); los.append(f); f.start(d.wie, d.kl[0], d.kl[1], d.kl[2]); if d.get("hsv") is Array and d.hsv.size(): m["lap"] = spel.herstel.lap(f, f.mens, d.hsv)
	f.global_position = p; f.rotation.y = atan2(-ri.x, -ri.z); f.tafel = false; m.f = f; m.n = 0
	var wie: Array = d.kar; var pl_: Array = []; var a1 := acteur(wie[0], p + (ri * .74 + zij * .62), p)
	if wie.size() > 1: acteur(wie[1], p + (ri * .70 - zij * .68), p)
	shot(1.8, p + ri * 2.9 + Vector3(0, 1.5, 0) + zij * .2, p + ri * 2.6 + Vector3(0, 1.4, 0) + zij * .1, p + Vector3(0, 1.2, 0), p + Vector3(0, 1.1, 0), 46, func(): f.kijk = 25.0; geluid("scheur", p, -14, 1.8))
	var op: float = 0.0 if wie.size() > 1 else .75; var c1 := p + ri * 2.5 - zij * op + Vector3(0, 1.75, 0); var c2 := p + ri * 2.05 - zij * op + Vector3(0, 1.35, 0)      # van voren, tussen de ruggen door: daar zie je de straal
	shot(6.0, c1, c2, p + Vector3(0, 1.1, 0) + ri * .2, p + Vector3(0, .85, 0), 42, func():
		for a in A: doe(a, "plas")
		geluid("plas", p, 3); zeg(a1, "%s_pis%d" % [wie[0], absi(hash(m.d.p)) % 7]), func(x: float, dt: float):
		if x > .75 and x < 5.0:
			for k in A.size(): var a = A[k]; spuit("plas" if k == 0 else "plas2", heup(a) + a.global_basis * Vector3(0, -.04, -.20), p + Vector3(0, 1.0 + .32 * sin(x * 1.4 + k * 2.0), 0) - a.global_basis.z * -.10 + Vector3(sin(x * 7) * .06, 0, cos(x * 5) * .06), .30)
			if pl_.is_empty(): pl_.append(V.plas(p + Vector3(0, .012, 0) + Vector3(0, g.wereld.hoogte(p), 0), Color(.62, .52, .18, .55)))
			Vies.groei(pl_[0], dt * .22, .55 + .3 * A.size())
			if randf() < .25: V.spat(p + Vector3(0, 1.0, 0) + ri * .15, Vies.PIS, 9, 1.4, .004)
		f.schrik = 1.0 if x > 1.1 else 0.0; f.kijk = sin(x * 5) * 30.0 if x > 1.1 else 0.0
		if x > .75 and m.n == 0: m.n = 1; _natmaken(f))
	shot(duur(d.wie + "_nat", 3.0), p + ri * 1.35 + Vector3(0, 1.5, 0), p + ri * 1.15 + Vector3(0, 1.52, 0), p + Vector3(0, 1.42, 0), p + Vector3(0, 1.45, 0), 36, func(): zeg(f, d.wie + "_nat"), func(x: float, _dt: float): f.schrik = .6 + .4 * sin(x * 6.0); f.kijk = sin(x * 9.0) * 14.0; _sp(Engine.get_process_frames() % 9 == 0, f.hand(randi() % 2), Vies.PIS, 5, .5, .004))
func _natmaken(f) -> void: for q in [f.mens.mi, f.mens.ver_]: var j = q.get_instance_shader_parameter("jas"); if j is Vector4: q.set_instance_shader_parameter("jas", Vector4(j.x * .45, j.y * .42, j.z * .30, j.w))
# ------------------------------------------------------------------ bij de bloemen
func _beurt(d: Dictionary) -> void:
	## geen grap: drie beelden. Hij zegt het, de ander begrijpt het, en dan is het aan jou
	var f = d.f; var p: Vector3 = f.global_position; var naar: Vector3 = g.jebbe.position - p; naar.y = 0.0; var ri: Vector3 = naar.normalized() if naar.length() > .2 else -f.global_basis.z; ri = Vector3(ri.x, 0, ri.z).normalized(); var zij := Vector3(-ri.z, 0, ri.x); ruim(p, 4.0)
	if _bezet(p + zij * 1.5) and not _bezet(p - zij * 1.5): zij = -zij
	var a := acteur(d.kar, p + ri * 1.25, p); f.rotation.y = atan2(-ri.x, -ri.z); f.kijk = 0.0; f.knik = -18.0; m.f = f; m.n = 0; var y := Vector3(0, p.y, 0); p.y = 0.0; var w: String = d.wie
	var t1: float = maxf(2.6, (Stem.st("echt_beurt_" + d.kar).get_length() if Stem.st("echt_beurt_" + d.kar) else 2.2) + .7); var t2: float = maxf(2.4, (Stem.st("echt_beurt_" + w).get_length() if Stem.st("echt_beurt_" + w) else 1.6) + 1.0)
	shot(1.6, y + p + zij * 2.7 + ri * .6 + Vector3(0, 1.45, 0), y + p + zij * 2.3 + ri * .6 + Vector3(0, 1.45, 0), y + p + ri * .6 + Vector3(0, 1.25, 0), y + p + ri * .6 + Vector3(0, 1.3, 0), 40)
	shot(t1, y + p - ri * .55 + zij * .42 + Vector3(0, 1.62, 0), y + p - ri * .38 + zij * .36 + Vector3(0, 1.60, 0), y + p + ri * 1.25 + Vector3(0, 1.60, 0), y + p + ri * 1.25 + Vector3(0, 1.60, 0), 34, func(): Stem.speel("echt_beurt_" + d.kar, a, 1.6, 3.0); onder.text = "%s:  %s" % [d.kar.capitalize(), Stem.ECHT["beurt_" + d.kar]], func(x: float, _dt: float): f.knik = lerpf(-18.0, 4.0, smoothstep(.8, 1.7, x)))
	shot(t2, y + p + ri * 1.15 - zij * .30 + Vector3(0, 1.60, 0), y + p + ri * .95 - zij * .26 + Vector3(0, 1.58, 0), y + p + Vector3(0, 1.50, 0), y + p + Vector3(0, 1.52, 0), 30, func(): f.knik = 4.0, func(x: float, _dt: float):
		if x > .7 and m.n == 0: m.n = 1; Stem.speel("echt_beurt_" + w, f, 1.5, 3.0); onder.text = "\"%s\"" % Stem.ECHT["beurt_" + w]
		f.schrik = smoothstep(.2, 1.6, x) * .55)
	shot(1.0, y + p + zij * 2.1 + ri * .9 + Vector3(0, 1.30, 0), y + p + zij * 1.9 + ri * .8 + Vector3(0, 1.30, 0), y + p + ri * .55 + Vector3(0, 1.30, 0), y + p + ri * .5 + Vector3(0, 1.32, 0), 40, func(): doe(a, "haal" if spel.geweld.mes_uit else "cross"); f.schrik = 1.0; geluid("zwiep0", p + Vector3(0, 1.3, 0), -3))
func _intro(d: Dictionary) -> void: preload("res://scripts/nl_intro.gd").maak(self, d)
# ------------------------------------------------------------------ Juan en het personeel van De Uitbuiter
func _personeel(d: Dictionary) -> void:
	var o: Vector3 = Pl.UO; var R := preload("res://scripts/nl_figurentekst.gd").R; var J := o + Vector3(21.3, 0, -1.7); var a := acteur("juan", J, J + Vector3(0, 0, -1)); var L := {}; for n in d.ploeg: L[n] = d.ploeg[n].x
	var lp := Node3D.new(); V.add_child(lp); los.append(lp); Vies.ding(lp, Vies.buis(.011, .011, .38, 8), Vector3(0, .17, 0), Vies.stof(Color(.34, .20, .09), .6)); Vies.ding(lp, Vies.bol(.045), Vector3(0, .38, 0), Vies.stof(Color(.34, .20, .09), .6)).scale = Vector3(1, 1.3, .45)
	m.n = 0; m.loop = 0.0
	var zegt := func(w: String, k: String, bij: Node3D) -> void: onder.text = "%s:  %s" % ["Juan" if w == "baas" else w.capitalize(), R[w][k]]; Stem.speel("fg_%s_%s" % [w, k], bij, 1.5, 4.0)
	var lang := func(w: String, k: String, mn: float) -> float: var s = Stem.st("fg_%s_%s" % [w, k]); return maxf(mn, (s.get_length() if s else 2.6) + .7)
	var lepel := func(x: float, _dt: float) -> void:
		var h := hand(a); var u: Vector3 = (h - (g.houder.global_position + a.jp[6])).normalized(); lp.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, (u + Vector3(0, .9, 0)).normalized())), h - Vector3(0, .05, 0))
		if x > .5 and int(x * 1.4) > int(m.loop * 1.4) and randf() < .8: g.sfx.speel("tik", h, -4, .7)
		m.loop = x
	# het fluitje, en de rij
	shot(2.4, o + Vector3(22.7, 1.75, 1.7), o + Vector3(22.4, 1.70, 1.0), o + Vector3(21.3, 1.2, -2.6), o + Vector3(21.3, 1.25, -3.2), 50, func(): m.loop = 0.0; spel.geluid_op("ratel", J + Vector3(0, 1.5, 0), 4.0, 2.0); spel.geluid_op("piep", J + Vector3(0, 1.5, 0), 2.0, 1.6); onder.text = "(fluitje)", lepel)
	shot(lang.call("baas", "rij", 3.2), o + Vector3(20.2, 1.55, -3.0), o + Vector3(20.5, 1.58, -2.9), J + Vector3(0, 1.55, 0), J + Vector3(0, 1.57, 0), 38, func(): m.loop = 0.0; doe(a, "cross"); zegt.call("baas", "rij", a), lepel)
	var stap_ := func(n: String, k: String, r: String) -> void:
		var x_ = L[n]; var p := Vector3(x_.p.x, 0, x_.p.y)
		shot(lang.call("baas", k, 2.8), p + Vector3(.75, 1.62, .35), p + Vector3(.62, 1.62, .30), Vector3(p.x, 1.58, J.z - .4), Vector3(p.x, 1.60, J.z - .5), 40, func(): m.loop = 0.0; a.plaats(Vector3(p.x, 0, p.z + 1.05), 0.0); a.tick(.016); doe(a, "blokstoot"); zegt.call("baas", k, a), lepel)
		shot(lang.call(n, r, 2.4), Vector3(p.x - .38, 1.62, p.z + 1.25), Vector3(p.x - .30, 1.60, p.z + 1.05), p + Vector3(0, 1.50, 0), p + Vector3(0, 1.52, 0), 32, func(): zegt.call(n, r, x_.n); preload("res://scripts/nl_gebaar.gd").zet(x_, "praat"), Callable(), func(): preload("res://scripts/nl_gebaar.gd").weg(x_))
	stap_.call("daan", "pauze", "film"); stap_.call("naomi", "adem", "film"); stap_.call("lotte", "vraag", "film")
	# medewerker van de maand
	var E_ := o + Vector3(22.55, 0, -1.0); var em := Node3D.new(); V.add_child(em); em.global_position = E_; los.append(em); Vies.ding(em, Vies.buis(.13, .16, .27, 20), Vector3(0, .14, 0), Vies.stof(Color(.10, .22, .42), .45)); Vies.ding(em, Vies.blok(Vector3(.20, .13, .006)), Vector3(0, .17, -.165), Vies.stof(Color(.72, .58, .18), .4))
	shot(lang.call("baas", "emmer", 3.2), E_ + Vector3(-.75, .55, -1.05), E_ + Vector3(-.42, .38, -.70), E_ + Vector3(0, .30, 0), E_ + Vector3(0, .17, 0), 36, func(): a.plaats(E_ + Vector3(.55, 0, .25), PI * .6); a.tick(.016); doe(a, "reikt"); zegt.call("baas", "emmer", a))
	shot(lang.call("baas", "los", 2.6), o + Vector3(19.7, 1.7, -.2), o + Vector3(20.0, 1.66, -.5), o + Vector3(21.5, 1.35, -2.4), o + Vector3(21.5, 1.35, -2.6), 52, func(): m.loop = 0.0; a.plaats(J, PI); a.tick(.016); doe(a, "duw"); zegt.call("baas", "los", a), lepel)
# ------------------------------------------------------------------ de parkieten van Ruby
func _braden(d: Dictionary) -> void:
	var B := Pl.BBQ; var wie: Array = d.kar; var a1 := acteur(wie[0], B + Vector3(-.05, 0, .80), B); var a2: Fighter = null
	if wie.size() > 1: a2 = acteur(wie[1], B + Vector3(.72, 0, -.62), B)
	var sp := Node3D.new(); V.add_child(sp); sp.global_position = B + Vector3(0, 1.08, 0); los.append(sp); Vies.ding(sp, Vies.buis(.005, .005, 1.1, 8), Vector3.ZERO, Vies.stof(Color(.4, .4, .4), .3), Vector3(0, 0, PI / 2)); var vg: Array = []; m.n = 0
	var vuur := Node3D.new(); V.add_child(vuur); vuur.global_position = B + Vector3(0, .80, 0); los.append(vuur); var li := OmniLight3D.new(); li.light_color = Color(1, .5, .16); li.omni_range = 3.5; vuur.add_child(li); var vl := Vies.damp(vuur, Vector3.ZERO, Color(1.0, .42, .08, .5), 60, .9); (vl.process_material as ParticleProcessMaterial).emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; (vl.process_material as ParticleProcessMaterial).emission_sphere_radius = .28; vl.lifetime = .55; ((vl.draw_pass_1 as QuadMesh).material as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; Vies.damp(vuur, Vector3(0, .6, 0), Color(.45, .45, .45, .10), 26, .7)
	for q in 14: Vies.ding(vuur, Vies.bol(.035), Vector3(randf_range(-.24, .24), -.02, randf_range(-.24, .24)), Vies.stof(Color(1.0, .22, .03) if q % 3 == 0 else Color(.05, .04, .04), .9, 2.0 if q % 3 == 0 else 0.0))
	gl = stemgeluid("vuur", vuur, 0.0); var licht := func(_x: float): li.light_energy = 1.6 + .5 * sin(tt * 17) + .3 * sin(tt * 29)
	# plukken: je ziet de veren, niet het moment zelf
	shot(3.6, B + Vector3(-1.5, 1.5, -.9), B + Vector3(-1.1, 1.45, -.5), B + Vector3(-.05, 1.25, .5), B + Vector3(-.05, 1.25, .5), 40, func(): sp.visible = false; doe(a1, "peuzel"); a1.clip_t = 0.0; geluid("scheur", B, -4, 1.7), func(x: float, _dt: float): licht.call(x); _pluk(a1, x))
	shot(5.2, B + Vector3(-.62, 1.36, .46), B + Vector3(-.40, 1.22, .36), B + Vector3(0, 1.06, 0), B + Vector3(.02, 1.05, 0), 34, func(): 
		sp.visible = true; m.n = 0; doe(a1, "braad")
		if a2: doe(a2, "braad")
		for q in 3: vg.append(Vies.gebraden(sp, Vector3(-.19 + q * .19, 0, 0)))
		zeg(a1, wie[0] + "_brand"), func(x: float, dt: float):
		licht.call(x); sp.rotation.x += dt * 1.9
		for q in vg: Vies.gaar(q, x / 5.0)
		spuit("vet", sp.global_position + Vector3(-.19 + .19 * (int(x * 3) % 3), -.04, 0), B + Vector3(0, .80, 0), .22)
		if randf() < .05: V.spat(B + Vector3(randf_range(-.2, .2), .84, 0), Color(1, .55, .12), 10, 1.6, .003); geluid("tik", B, -16, 2.0)
	, func(): for q in vg: Vies.gaar(q, 1.0))
	shot(5.6, B + Vector3(-.95, 1.52, -.10), B + Vector3(-.62, 1.50, .15), B + Vector3(-.05, 1.42, .68), B + Vector3(-.05, 1.46, .68), 32, func():
		m.n = 0; vg[0].reparent(V); doe(a1, "peuzel")
		if a2: vg[2].reparent(V); doe(a2, "peuzel")
	, func(x: float, _dt: float): licht.call(x); _knaag(a1, vg[0], x); _knaag(a2, vg[2], x + .35, false))
	shot(duur(wie[-1] + "_kip", 3.2), B + Vector3(-.75, 1.55, -.55), B + Vector3(-.60, 1.52, -.35), a1.position + Vector3(0, 1.45, 0) if not a2 else a2.position + Vector3(0, 1.45, 0), a1.position + Vector3(0, 1.45, 0) if not a2 else a2.position + Vector3(0, 1.45, 0), 38, func(): zeg(A[-1], wie[-1] + "_kip"), func(x: float, _dt: float): licht.call(x); _knaag(a1, vg[0], 5.6 + x); _knaag(a2, vg[2], 5.9 + x, false))
	shot(duur(wie[0] + "_boer", 3.0), B + Vector3(-.95, .75, .10), B + Vector3(-1.05, 1.35, -.15), B + Vector3(-.12, .05, .62), a1.position + Vector3(0, 1.42, 0), 42, func(): geluid("gerommel1", B, 6, .8); zeg(a1, wie[0] + "_boer"); a1.clip = {}; a1.zet(Fighter.S.VRIJ); vg[0].visible = false; vg[2].visible = vg[2].visible and a2 == null; _botjes(B + Vector3(-.12, .04, .62)), func(x: float, _dt: float): licht.call(x))
	var R = spel.ruby; shot(duur("ruby_pietje", 4.0), Pl.RUBY + Vector3(3.4, 1.7, -2.2), Pl.RUBY + Vector3(2.0, 1.6, -1.2), Pl.RUBY + Vector3(0, 1.35, 0), Pl.RUBY + Vector3(0, 1.4, 0), 42, func(): zeg(R, "ruby_pietje"), func(x: float, _dt: float): R.kijk = sin(x * 2.0) * 45.0; R.schrik = .5 if x > 1.0 else 0.0, func(): R.schrik = 0.0; R.kijk = 0.0)
func _pluk(a: Fighter, x: float) -> void:
	if x < .6 or m.n >= int((x - .6) / .7) + 1 or m.n > 3: return
	m.n += 1; V.veren((hand(a, 0) + hand(a, 1)) * .5, Color(1.0, .82, .08), 22); geluid(["scheur", "krak", "scheur", "knap0"][m.n - 1], a.position, -3, 1.6)
func _botjes(p: Vector3) -> void: for q in 9: los.append(Vies.ding(V, Vies.buis(.004, .004, randf_range(.03, .06), 6), p + Vector3(randf_range(-.14, .14), randf() * .01, randf_range(-.10, .10)), Vies.stof(Color(.80, .74, .60), .5), Vector3(PI / 2, randf() * TAU, 0)))
func _knaag(a: Fighter, v: Node3D, x: float, hard := true) -> void:
	if a == null: return
	var f := fmod(x, 1.25); var los_ := f > .72; var c := "scheurt" if los_ else "peuzel"
	if a.clip_name != c:
		doe(a, c)
		if los_: _hap(a, v, hard)
	v.global_position = (hand(a, 0) + hand(a, 1)) * .5 + Vector3(0, .012, 0); v.global_basis = a.global_basis * Basis(Vector3.UP, PI / 2)
func _hap(a: Fighter, v: Node3D, hard: bool) -> void:
	if hard: geluid("happen", mond(a), 3, 1.0); stemgeluid("knaag", a, 2.0); schud = .12
	V.spat(mond(a), Color(.45, .20, .06), 16, 1.0, .005); V.spat(mond(a), Color(.55, .06, .03), 8, .8, .003); var s := maxf(0, float(v.get_meta("op", 0)) + 1); v.set_meta("op", s); var ch := v.get_children()
	if ch.size() > 2: ch[-1].queue_free()
# ------------------------------------------------------------------ de chocoladevogel
func _pot(d: Dictionary) -> void:
	var D := Pl.DIXI; var pot := D + Vector3(0, .47, -.30); var a := acteur(d.kar[0], D + Vector3(0, 0, .42), D); var v = Vies.Vogel.new(); V.add_child(v); los.append(v); m.n = 0; m.bij = D; var la := OmniLight3D.new(); la.light_color = Color(1.0, .93, .80); la.light_energy = 1.1; la.omni_range = 2.4; la.light_specular = .8; V.add_child(la); la.global_position = D + Vector3(.25, 1.95, .15); los.append(la)
	shot(3.0, D + Vector3(1.4, 1.75, 2.0), D + Vector3(.9, 1.6, 1.4), D + Vector3(0, 1.1, 0), D + Vector3(0, 1.0, .1), 44, func(): doe(a, "houdt"); stemgeluid("vogel_tjilp", v, 4), func(_x: float, dt: float): _vast(a, v, dt))
	shot(2.6, D + Vector3(.02, 1.05, .10), D + Vector3(.01, .86, -.02), pot, pot, 44, func(): a.visible = false; Vies.damp(V, V.to_local(pot + Vector3(0, .05, 0)), Color(.45, .50, .20, .10), 10); los.append(V.get_child(-1)); geluid("glij", pot, -8, .6), func(x: float, _dt: float): _vliegen(pot + Vector3(0, .14, 0), x))
	shot(3.4, D + Vector3(.52, 1.02, .52), D + Vector3(.40, .92, .36), pot + Vector3(0, .10, 0), pot + Vector3(0, .08, 0), 40, func(): a.visible = true; doe(a, "houdt"), func(x: float, dt: float):
		var op: float = [0.0, 1.0][int(x > .8 and x < 2.5)]; m.y = lerpf(m.get("y", 0.0), op, 1 - exp(-dt * 12)); v.global_position = pot + Vector3(0, lerpf(.36, -.03, m.y), 0); v.global_basis = Basis(Vector3.UP, 1.2) * Basis(Vector3.RIGHT, -PI * .92); v.vliegt = 1.0; v.tik(dt)
		if x > .8 and a.clip_name == "houdt": doe(a, "dompel"); geluid("splat", pot, 6, .8); V.spat(pot + Vector3(0, .05, 0), Vies.STRONT, 90, 2.0, .0045); stemgeluid("vogel_krijs", v, 4)
		if x > .9: v.verf(1.0); _sp(x < 2.4 and Engine.get_process_frames() % 7 == 0, pot + Vector3(0, .05, 0), Vies.STRONT, 12, 1.4, .004); _gl(x < 2.4 and Engine.get_process_frames() % 24 == 0, "glij", pot, -4, .8)
		if x > 2.5 and a.clip_name == "dompel": doe(a, "houdt"); geluid("plof", pot, 0, 1.4)
	, func(): v.verf(1.0))
	shot(3.6, D + Vector3(.60, 1.50, -.62) + Vector3(0, 0, .5), D + Vector3(.42, 1.44, -.10), D + Vector3(.08, 1.34, .10), D + Vector3(.08, 1.36, .12), 28, func(): stemgeluid("vogel_krijs", v, 2, .8), func(x: float, dt: float): _vast(a, v, dt); S[i].ka = v.global_position + Vector3(0, .06, 0); S[i].kb = S[i].ka; v.vliegt = 1.0 if fmod(x, 1.2) > .5 else 0.0; _sp(v.vliegt > .5 and Engine.get_process_frames() % 4 == 0, v.global_position + Vector3(0, .08, 0), Vies.STRONT, 8, 1.4, .003); spuit("dun", v.global_position, v.global_position + Vector3(0, -1.0, 0), .42))
func _vast(a: Fighter, v, dt: float) -> void: v.global_position = hand(a) + Vector3(0, -.02, 0); v.global_basis = a.global_basis * Basis(Vector3.UP, PI * .8); v.vliegt = 0.0; v.tik(dt)
func _choco(d: Dictionary) -> void:
	var R := Pl.RUBY; var ru = spel.ruby; var ri := Vector3(1, 0, .0); var a := acteur(d.kar[0], R + ri * 1.15, R); var v = Vies.Vogel.new(); v.verf(1.0); V.add_child(v); los.append(v); ru.rotation.y = -PI / 2
	shot(duur(d.kar[0] + "_choco"), R + Vector3(.6, 1.6, 1.7), R + Vector3(.6, 1.5, 1.35), R + Vector3(.75, 1.35, 0), R + Vector3(.7, 1.35, 0), 42, func(): doe(a, "houdt"); zeg(a, d.kar[0] + "_choco"), func(_x: float, dt: float): _vast(a, v, dt))
	shot(2.4, R + Vector3(1.05, 1.62, .42), R + Vector3(.9, 1.55, .30), R + Vector3(.1, 1.45, 0), R + Vector3(.1, 1.45, 0), 36, func(): ru.knik = -14.0; geluid("jank", R, -10, 1.4), func(x: float, dt: float): _vast(a, v, dt); ru.kijk = sin(x * 2) * 6.0)
	shot(duur("ruby_choco", 3.4), R + Vector3(-1.3, 1.6, 1.8), R + Vector3(-1.5, 1.8, 2.1), R + Vector3(.5, 1.4, 0), R + Vector3(.6, 1.9, 0), 46, func(): zeg(ru, "ruby_choco"); ru.schrik = 1.0; ru.knik = 0.0; m.vp = hand(a); stemgeluid("vogel_krijs", v, 4), func(x: float, dt: float):
		v.vliegt = 1.0; v.tik(dt); m.vp += Vector3(-.35 + sin(x * 3) * .8, .75, cos(x * 2.4) * .5) * dt; v.global_position = m.vp; v.rotation = Vector3(0, x * 2.0, 0); spuit("dun", v.global_position, R + Vector3(.05, 1.6, 0), .35); _sp(randf() < .3, R + Vector3(0, 1.62, 0), Vies.STRONT, 9, 1.4, .005)
	, func(): ru.schrik = 0.0; ru.knik = 0.0; ru.kijk = 0.0)

# ------------------------------------------------------------------ Slagerij Het Lieve Mensje
const BLOED := Color(.19, .004, .004); const Sl := preload("res://scripts/nl_slagerij.gd"); const Slager := preload("res://scripts/nl_slager.gd")
func _mes(l: float, h: float) -> Node3D:
	var n := Node3D.new(); V.add_child(n); los.append(n); Vies.ding(n, Vies.blok(Vector3(.008, h, l)), Vector3(0, 0, -l * .5 - .05), Vies.stof(Color(.55, .55, .57), .12)); Vies.ding(n, Vies.blok(Vector3(.022, .030, .13)), Vector3(0, h * .25, .02), Vies.stof(Color(.10, .05, .03), .5)); return n
func _vastpak(n: Node3D, a: Fighter, helling: float) -> void: n.global_position = hand(a); n.global_basis = a.global_basis * Basis(Vector3.RIGHT, helling)
func _hoed(o: Node3D, p: Vector3) -> void: Vies.ding(o, Vies.buis(.002, .075, .20, 20), p, Vies.stof(Color(.85, .12, .35), .5)); Vies.ding(o, Vies.bol(.022), p + Vector3(0, .11, 0), Vies.stof(Color(.95, .80, .15), .7)); for i in 3: Vies.ding(o, Vies.buis(.026 + i * .020, .034 + i * .020, .012, 20), p + Vector3(0, .055 - i * .052, 0), Vies.stof(Color(.95, .80, .15), .6))
func _bloeden(van: Vector3, naar: Vector3, d: float, st: String, n := 6) -> void:
	## bloed, of op verzoek confetti
	if st == "confetti":
		if randf() < .35: V.veren(van, Color.from_hsv(randf(), .85, .95), 9)
	else: spuit("bloed", van, naar, d); _sp(randf() < .25, naar, BLOED, n, 1.1, .004)
func _slacht(d: Dictionary) -> void:
	var st := str(d.get("stijl", "")); var heilig: bool = str(d.get("wijze", "")) == "heilig"; var onv: bool = str(d.get("wijze", "")) == "onverdoofd"; var K := Sl.STROOM; var H := Sl.HAAK; var B := Sl.BLOK; var wie: Array = d.kar; var kar: String = wie[0]; m.n = 0
	var f = Vies.Figurant.new(); V.add_child(f); los.append(f); f.start(d.wie, d.kl[0], float(d.kl[1]), d.kl[2]); f.tafel = false; f.global_position = K; f.rotation.y = 0.0; m.f = f; var nek := func() -> Vector3: return f.global_transform * ((f.mens.loc[4] + f.mens.B[4] * Vector3(0, -.03, -.055)) * f.mens.maat)
	var J := acteur(kar, K + Vector3(.10, 0, -1.02), K); if wie.size() > 1: acteur(wie[1], K + Vector3(1.6, 0, -1.6), K)
	if st == "hoed": var at := BoneAttachment3D.new(); at.bone_name = "head"; f.mens.skel.add_child(at); los.append(at); _hoed(at, Vector3(0, .30, .02))
	var li: Array = []
	if st == "disco":
		for i in 3: var l := OmniLight3D.new(); l.omni_range = 7.0; l.light_energy = 3.0; V.add_child(l); l.global_position = K + Vector3(-1 + i, 2.7, -1.5 - i); los.append(l); li.append(l)
	var sfeer := func() -> void: for i in li.size(): li[i].light_color = Color.from_hsv(fmod(tt * .9 + i * .33, 1.0), .9, 1.0); li[i].light_energy = 4.0 if fmod(tt * 2.0 + i * .3, 1.0) < .5 else .6
	var bek := K + Vector3(0, 1.52, -.02); var pl_: Array = []
	# 1. oog in oog
	shot(maxf(3.4, duur(kar + ("_heilig" if heilig else "_slacht"))), K + Vector3(1.55, 1.75, -2.1), K + Vector3(1.10, 1.62, -1.55), K + Vector3(0, 1.35, -.2), K + Vector3(0, 1.42, -.1), 42, func(): zeg(J, kar + ("_heilig" if heilig else "_slacht")); _roep_als(st == "disco", K), func(x: float, _dt: float): sfeer.call(); f.kijk = sin(x * 3.0) * 22.0; f.schrik = 1.0 if x > 1.6 else 0.0)
	if heilig or onv:
		if heilig and not is_instance_valid(spel.slager.altaar): var al := Slager.pizza(); V.add_child(al); al.global_position = Sl.ALTAAR; al.rotation.y = PI / 2; los.append(al)
		# 2. het altaar, dan een snelle haal
		if heilig: shot(2.0, Sl.ALTAAR + Vector3(1.5, .15, -.4), Sl.ALTAAR + Vector3(1.0, .05, -.1), Sl.ALTAAR, Sl.ALTAAR, 40, func(): geluid("klok", Sl.ALTAAR, 0, .6), func(_x: float, _dt: float): sfeer.call())
		shot(3.4, K + Vector3(-1.35, 1.72, -1.35), K + Vector3(-.95, 1.62, -.95), bek + Vector3(0, -.08, 0), bek + Vector3(0, -.12, 0), 38, func(): m.mes = _mes(.24, .035); J.plaats(K + Vector3(.16, 0, -.62), PI); doe(J, "snijdt"); m.n = 0; geluid("messchuif", K, 0), func(x: float, dt: float):
			sfeer.call(); _vastpak(m.mes, J, .1); f.schrik = 1.0 if x < 1.0 else 0.0
			if x > .72 and m.n == 0: m.n = 1; geluid("snij0", bek, 6, .8); schud = .5; V.spat(nek.call(), BLOED, 50, 2.2, .005) if st != "confetti" else V.veren(nek.call(), Color(.9, .2, .5), 30); klodder(5, BLOED)
			if x > .74: _bloeden(nek.call(), K + Vector3(sin(x * 9) * .25, .9, -.75 + x * .06), .22, st, 9); f.buig = clampf((x - 1.2) * .9, 0, 1.0); f.knik = -18.0 * clampf(x - 1.0, 0, 1); f.position.y = -.05 * clampf(x - 1.6, 0, 1); pl_ = _bloedplas(pl_, K + Vector3(0, .06, -.55), dt * .5, .8, st)
		, func(): f.buig = 0.0; f.schrik = 0.0; f.knik = 0.0; f.position.y = 0.0)
	else:
		# 2. de tang tegen de slapen, een klap stroom, en weg is hij
		shot(3.2, K + Vector3(-1.05, 1.78, -1.15), K + Vector3(-.72, 1.66, -.82), bek, bek + Vector3(0, -.03, 0), 34, func():
			J.plaats(K + Vector3(.14, 0, -.78), PI); doe(J, "stoot"); m.n = 0; m.tang = _tang(); var l := OmniLight3D.new(); l.light_color = Color(.55, .75, 1.0); l.omni_range = 4.0; l.light_energy = 0.0; V.add_child(l); l.global_position = bek + Vector3(.12, .05, -.22); los.append(l); m.vonk = l
		, func(x: float, _dt: float):
			sfeer.call(); _vastpak(m.tang, J, 0.0); var aan: bool = x > .85 and x < 1.95; m.vonk.light_energy = (randf_range(.5, 2.2) if aan else 0.0)
			if aan and m.n == 0: m.n = 1; stemgeluid("stroom", f, 4.0); geluid("piep", bek, -18, .5)
			if aan: f.position = K + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * .012; f.schrik = 1.0 if fmod(x, .09) < .05 else .75; f.kijk = randf_range(-14, 14); schud = .35; _sp(randf() < .4, bek + Vector3(.08, .06, -.12), Color(1.0, .85, .4), 4, 2.6, .0022)
			elif x >= 1.95: f.position = K + Vector3(0, -.75 * smoothstep(1.95, 2.7, x), .10); f.schrik = 0.0; f.buig = smoothstep(1.95, 2.5, x); f.knik = -20.0; f.kijk = 0.0
			if x > 1.95 and m.n == 1: m.n = 2; geluid("val", K, 2, .8); Vies.damp(f, Vector3(0, 1.6, 0), Color(.6, .6, .6, .12), 12)
		, func(): f.position = K; f.buig = 0.0; f.knik = 0.0; f.schrik = 0.0; f.kijk = 0.0)
	# 3. aan de haak: leegbloeden boven de emmer
	shot(4.6, H + Vector3(-1.9, 1.45, -2.0), H + Vector3(-1.35, 1.10, -1.35), H + Vector3(0, 1.4, 0), H + Vector3(0, .95, 0), 46, func():
		m.n = 0; for q in ["tang", "mes"]: if m.has(q) and is_instance_valid(m[q]): m[q].visible = false
		m.m2 = _mes(.22, .032); J.plaats(H + Vector3(.10, 0, -.80), PI); doe(J, "snijdt"); f.slap = 1.0; f.global_transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, PI), H + Vector3(0, 2.55, 0)); geluid("metaal", H, -2, .7); pl_ = []; _bebloed(f, st), func(x: float, dt: float):
		sfeer.call(); _vastpak(m.m2, J, .1); f.rotation.z = PI + sin(x * 1.7) * .05; f.knik = 14.0
		if x > .72 and m.n == 0: m.n = 1; geluid("snij1", H, 6, .85); schud = .3; V.spat(nek.call(), BLOED, 40, 1.6, .005) if st != "confetti" else V.veren(nek.call(), Color(.2, .6, .9), 30)
		if x > .74: _bloeden(nek.call(), H + Vector3(sin(x * 4) * .05, .30, cos(x * 3) * .05), .32, st, 5); pl_ = _bloedplas(pl_, H + Vector3(.18, .025, .1), dt * .28, .75, st); _gl(Engine.get_process_frames() % 26 == 0, "plas", H, -6, .7)
	)
	# 4. het hakblok
	shot(5.8, B + Vector3(-1.85, 1.95, 1.35), B + Vector3(-1.25, 1.62, .95), B + Vector3(0, .98, 0), B + Vector3(0, .95, 0), 46, func():
		f.visible = false; m.n = 0; m.st = []; if is_instance_valid(m.get("m2")): m.m2.visible = false
		m.bijl = _mes(.20, .11); J.plaats(B + Vector3(-.86, 0, 0), -PI / 2); m.klap = -1, func(x: float, dt: float):
		sfeer.call(); var i := int(x / .72); var u := fmod(x, .72)
		if i != m.klap: m.klap = i; doe(J, "hakt")
		_vastpak(m.bijl, J, lerpf(.9, -.25, smoothstep(.24, .37, u)))
		if u > .36 and m.n == i and i < 8:
			m.n = i + 1; geluid("krak", B, 2, randf_range(.7, 1.0)); stemgeluid("hak", J, 5.0, randf_range(.9, 1.1)); schud = .45; var p := B + Vector3(-.1, .93, -.1); if st == "confetti": V.veren(p, Color.from_hsv(randf(), .9, .95), 22)
			else: V.spat(p, BLOED, 60, 2.6, .006); klodder(2, BLOED); m.st.append(V.plas(B + Vector3(randf_range(-.4, .3), .885, randf_range(-.7, .7)), BLOED))
			_stuk(["been", "been", "arm", "arm", "ribben", "hoofd", "hart", "oor"][i], i, B)
		for q in m.st: Vies.groei(q, dt * .5, .24)
	)
	# 5. netjes in de toonbank
	shot(3.6, Sl.TOON + Vector3(-1.35, .75, -1.9), Sl.TOON + Vector3(-1.05, .55, 1.2), Sl.TOON + Vector3(0, .05, -1.5), Sl.TOON + Vector3(0, .05, 1.6), 44, func(): lenzen = []; J.visible = false; geluid("kassa", Sl.TOON, -2); onder.text = "Vers van het mes. %s heeft een goed leven gehad." % str(d.wie).capitalize(), func(_x: float, _dt: float): sfeer.call())
func _bebloed(f, st: String) -> void:
	if st == "confetti": return
	for q in [["head", Vector3(0, .06, -.10), Vector3(0, 0, 1), .22], ["head", Vector3(-.06, .15, -.06), Vector3(1, 0, .8), .20], ["chest", Vector3(0, .10, -.13), Vector3(0, 0, 1), .34]]: var at := BoneAttachment3D.new(); at.bone_name = q[0]; f.mens.skel.add_child(at); los.append(at); Vies.smeer(at, q[1], q[2], q[3], 2, randi() % 4, PI).modulate.a = 1.0
func _roep_als(ja: bool, p: Vector3) -> void: if ja: geluid("gevecht", p, -4, 1.3)
func _tang() -> Node3D:
	var n := Node3D.new(); V.add_child(n); los.append(n); var z := Vies.stof(Color(.03, .03, .03), .5); Vies.ding(n, Vies.blok(Vector3(.045, .05, .20)), Vector3(0, 0, .0), z); Vies.ding(n, Vies.blok(Vector3(.05, .055, .07)), Vector3(0, 0, -.12), Vies.stof(Color(.75, .55, .05), .5))
	for s in [-1, 1]: Vies.ding(n, Vies.buis(.005, .005, .10, 8), Vector3(s * .018, 0, -.20), Vies.stof(Color(.6, .6, .62), .15), Vector3(PI / 2, 0, 0))
	Vies.ding(n, Vies.buis(.008, .008, .9, 8), Vector3(0, -.42, .12), z, Vector3(.12, 0, 0)); return n
func _bloedplas(l: Array, p: Vector3, d: float, mx: float, st: String) -> Array:
	if st == "confetti": return l
	if l.is_empty(): l = [V.plas(p, BLOED), V.plas(p + Vector3(.22, .002, -.12), BLOED)]
	Vies.groei(l[0], d, mx); Vies.groei(l[1], d * .6, mx * .6); return l
func _stuk(k: String, i: int, B: Vector3) -> void:
	var pos: Vector3 = [Vector3(.28, .96, -.62), Vector3(.12, .97, -.60), Vector3(.30, .95, .10), Vector3(.14, .95, .14), Vector3(-.10, .90, .52), Vector3(.24, .995, .62), Vector3(-.26, .90, .20), Vector3(-.30, .90, -.05)][i]; var r: Vector3 = [Vector3(0, .10, 1.4), Vector3(0, -.12, 1.5), Vector3(0, .15, 0), Vector3(0, -.2, 0), Vector3(0, .4, 0), Vector3(0, .6, 0), Vector3(0, 1, 0), Vector3(0, 2, 0)][i]
	var n := Vies.ding(V, Slager.stuk(k), Vector3.ZERO, Slager.huid(), r); n.global_position = B + pos + Vector3(0, .10, 0); los.append(n); var tw := n.create_tween(); tw.tween_property(n, "global_position:y", B.y + pos.y, .12)
