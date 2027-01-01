extends Node
## Bestuurders in de auto's, en wat je met ze kunt doen: de deur opentrekken, iemand eruit sleuren, wegrijden.
## Of blijven slaan. Dat is altijd een eigen keuze: elke klap is een druk op de knop, en ophouden, loslaten of 112 bellen kan op elk moment.
const Mens := preload("res://scripts/nl_mens.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd"); const Botsen := preload("res://scripts/nl_botsen.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
const JAS := [Color(.10, .17, .22), Color(.24, .08, .07), Color(.12, .14, .11), Color(.30, .27, .20), Color(.05, .05, .06), Color(.16, .13, .24)]
const SMEEK := ["Neem hem maar! Neem die auto maar!", "Alsjeblieft. Ik heb niks gedaan.", "Mijn dochter wacht op me.", "Hou op. Hou op, hou op.", "Ik zeg niks. Ik zweer het, ik zeg niks."]
var g; var V; var U; var R; var bezig = null; var t := 0.0; var fase := 0; var s = null; var n := 0; var calc; var rook: GPUParticles3D; var tanden: Array = []; var weg_: Array = []; var mik := -1; var off := 0.0; var smeek_t := 3.0; var klappen := 0; var bloed: GPUParticles3D
func start(m) -> void:
	g = m; V = m.verkeer; U = m.buurt; R = m.rijder; calc = Mens.new(); calc.leen(m.jebbe.J, m.jebbe.maat)
	bloed = GPUParticles3D.new(); bloed.amount = 26; bloed.lifetime = .7; bloed.one_shot = true; bloed.explosiveness = .95; bloed.emitting = false; var pm := ParticleProcessMaterial.new(); pm.direction = Vector3(0, 1, 0); pm.spread = 55; pm.initial_velocity_min = .8; pm.initial_velocity_max = 2.6; pm.gravity = Vector3(0, -9.8, 0); pm.scale_min = .4; pm.scale_max = 1.3; bloed.process_material = pm; var q := SphereMesh.new(); q.radius = .006; q.height = .014; q.radial_segments = 6; q.rings = 3; var bm := StandardMaterial3D.new(); bm.albedo_color = Color(.56, .022, .018); bm.roughness = .08; q.material = bm; bloed.draw_pass_1 = q; bloed.visibility_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); m.add_child(bloed)
# ------------------------------------------------------------------ zitten
static func zit(m, M: Dictionary, stuur: float, kijk: float, kl: float) -> void:
	var x: float = M.stoel.x; var hp := Vector3(x, M.stoel.y + .115, M.stoel.z + .13); var a := sin(kl * 1.5) * .5; m.romp(hp, Vector3(15, 0, 0), Vector3(3 + a, 0, 0), Vector3(-5 + a, 0, 0), Vector3(-2, kijk, sin(kl * .4) * .8)); var vl: float = M.stoel.y - .195
	for i in 2:
		var sd := -1.0 if i == 0 else 1.0; var op := .02 if i == 1 else 0.0
		m.been(i, Vector3(x + sd * .105, vl + .095 + op, M.kap + .40 - op), Vector3(sd * .18, 1, -.2), Basis(Vector3.UP, -sd * .12) * Basis(Vector3.RIGHT, .42))
	var c := Vector3(x, M.gord + .055, M.kap + .66); var W := Basis(Vector3.RIGHT, .42) * Basis(Vector3.BACK, -stuur * 2.2)
	for i in 2:
		var sd := -1.0 if i == 0 else 1.0; var r: Vector3 = W * Vector3(sd * .172, .055, 0); var tang: Vector3 = W * Vector3(-sd * .30, .95, 0); var naar: Vector3 = (W * Vector3(0, 0, -1)); var h: Vector3 = c + r + W * Vector3(sd * .012, -.055, .062); m.arm(i, h, Vector3(sd * .8, -1, .25), Mens.handstand(i, (tang * .55 + naar * .7 - r.normalized() * .25).normalized(), (-r.normalized() + naar * .35).normalized()))
	m.klaar()
static func zit_mee(m, M: Dictionary, kijk: float, kl: float) -> void:
	## op de bijrijdersstoel: benen vooruit, handen op de bovenbenen
	var x: float = -M.stoel.x; var hp := Vector3(x, M.stoel.y + .115, M.stoel.z + .13); var a := sin(kl * 1.4 + 1.0) * .5; m.romp(hp, Vector3(15, 0, 0), Vector3(3 + a, 0, 0), Vector3(-5 + a, 0, 0), Vector3(-2, kijk, sin(kl * .35) * .8)); var vl: float = M.stoel.y - .195
	for i in 2: var sd := -1.0 if i == 0 else 1.0; m.been(i, Vector3(x + sd * .115, vl + .095, M.kap + .44 + i * .05), Vector3(sd * .22, 1, -.2), Basis(Vector3.UP, -sd * .14) * Basis(Vector3.RIGHT, .30))
	for i in 2: var sd := -1.0 if i == 0 else 1.0; m.arm(i, Vector3(x + sd * .125, M.stoel.y + .27, M.stoel.z - .17), Vector3(sd * .9, -.6, .6), Mens.handstand(i, Vector3(-sd * .25, -.06, -1).normalized(), Vector3(0, -1, 0)))
	m.klaar()
func _als_speler(w, sp) -> Mens:
	## dezelfde figuur als te voet: gezicht, jas en broek
	var o = sp.lijf.mens; var m = Mens.new(); w.lijf.add_child(m); var k: Array = sp.lijf.n.get_meta("kleding"); m.maak(o.naam, k[0], k[1], k[2]); return m
func _spelers_in(w, dt: float) -> void:
	## de andere spelers in deze auto, achter het stuur en ernaast
	var st = g.net.bestuurder(w) if g.net else null; var mr = g.net.meerijder(w) if g.net else null
	if w.chauf and w.chauf_van != (st.id if st else 0): w.chauf.queue_free(); w.chauf = null; w.chauf_van = 0
	if st and not w.chauf and w.af < 60.0: w.chauf = _als_speler(w, st); w.chauf.greep(true); w.chauf_van = st.id; w.chauf_n = st.lijf.mens.naam; w.slot = false; zit(w.chauf, w.M, w.stuur, 0.0, w.id)
	if w.mee_m and (not mr or w.mee_van != mr.id or w.af > 65.0): w.mee_m.queue_free(); w.mee_m = null; w.mee_van = 0
	if mr and not w.mee_m and w.af < 60.0: w.mee_m = _als_speler(w, mr); w.mee_van = mr.id
	if w.mee_m and (n + w.id) % (1 if w.af < 9.0 else 4) == 0: w.mee_m.afstand(w.af); zit_mee(w.mee_m, w.M, sin(g.klok * .31) * 14.0, g.klok); w.mee_m.ogen(dt)
func _chauffeurs(dt: float) -> void:
	n += 1
	for w in V.wagens:
		if w.los and (w.op_afstand or w.chauf_van or w.mee_m or w == R.auto or w == R.mee): _spelers_in(w, dt)
		if w.chauf and (w.chauf_weg or w.af > (46.0 if w.chauf_van == 0 else 65.0) or not w.bestuurd or w.speler): w.chauf.queue_free(); w.chauf = null
		if not w.chauf and not w.chauf_weg and w.bestuurd and not w.speler and not w.op_afstand and w.af < 38.0:
			var h := absi(hash(w.id * 7919 + 13)); var lv: Array = (g.spel.schuld.levenden() + Mens.VREEMD.filter(g.spel.schuld.leeft)) if g.spel and g.spel.schuld else Mens.IEDEREEN; w.chauf_n = lv[h % lv.size()] if lv.size() else "henk"; w.chauf_jas = JAS[(h / 8) % JAS.size()]; w.slot = (h / 64) % 100 < 35; var m = Mens.new(); w.lijf.add_child(m); m.maak(w.chauf_n, w.chauf_jas, 0.0, Color(1, 1, 1)); m.greep(true); w.chauf = m; zit(m, w.M, w.stuur, 0.0, w.id)
		if w.chauf and w.af < 38.0 and (n + w.id) % (2 if w.af < 9.0 else 6) == 0:
			var kijk := sin(g.klok * .37 + w.id) * 9.0
			if w.af < 4.5: var l: Vector2 = V._lokaal(w, Vector2(g.jebbe.position.x, g.jebbe.position.z)); kijk = clampf(rad_to_deg(atan2(-(l.x + .37), -(l.y - w.M.stoel.z))), -78, 78)
			w.kijk = lerpf(w.kijk, kijk, .2); w.chauf.afstand(w.af); zit(w.chauf, w.M, w.stuur, w.kijk, g.klok + w.id); w.chauf.ogen(dt * 3)
func jebbe_zit(w, mee := false) -> void:
	## Jebbe zelf achter het stuur, met zijn eigen skelet
	var j = g.jebbe; j.visible = R.stand < 2
	if not j.visible: return
	if mee: zit_mee(calc, w.M, clampf(rad_to_deg(wrapf(R.ky - atan2(-w.fwd.x, -w.fwd.y), -PI, PI)), -70, 70), g.klok)
	else: zit(calc, w.M, w.stuur, clampf(rad_to_deg(-w.stuur) * .8, -30, 30), g.klok)
	j.global_transform = w.lijf.global_transform; j.zit = true; var sk: Skeleton3D = j.skel
	for i in 17: j.B[i] = calc.B[i]; var pb: Basis = calc.B[Mens.F.PARENT[i]] if Mens.F.PARENT[i] >= 0 else Basis(); sk.set_bone_pose_rotation(i, (pb.transposed() * calc.B[i]).get_rotation_quaternion())
	sk.set_bone_pose_position(0, calc.heup); var loc: Array[Vector3] = calc.loc.duplicate(); j.hips_pos = calc.heup
	for i in 17: j.jp[i] = w.lijf.global_transform * (loc[i] * j.maat)
	j._hulpbotten(); j._losse_botten(0.0); j._arm(loc); j._vingers()
	for i in 12: sk.set_bone_pose_position(17 + i, loc[Mens.F.HULP[i]]); sk.set_bone_pose_rotation(17 + i, j.HB[i].get_rotation_quaternion())
# ------------------------------------------------------------------ portier
func deur(w, open: float) -> void:
	w.deur_d = open
	if w.deur_n or (w.weg >> 4) & 1: return
	V.botsen.verf(w); w.weg |= 1 << 4; V.botsen.verf(w); var h := Node3D.new(); w.lijf.add_child(h); h.position = Vector3(-w.M.W + .03, 0, w.M.deur[0] + .02); var q := MeshInstance3D.new(); q.mesh = V.botsen.deel_mesh(w.t, [0, 1, 2]); h.add_child(q); q.position = -h.position; q.set_instance_shader_parameter("lak", Vector4(w.kleur.r, w.kleur.g, w.kleur.b, w.t)); q.custom_aabb = AABB(Vector3(-3, -1, -4), Vector3(6, 4, 8)); w.deur_m = []
	for i in 3: var m: ShaderMaterial = w.mats[i].duplicate(); m.set_shader_parameter("deel", 4); m.set_shader_parameter("weg", 0); q.set_surface_override_material(i, m)
	w.deur_n = h; w.deur_a = 0.0
func _deuren(dt: float) -> void:
	for w in V.wagens:
		if not w.deur_n: continue
		w.deur_a = move_toward(w.deur_a, w.deur_d, dt * (3.4 if w.deur_d > w.deur_a else 4.2)); w.deur_n.rotation.y = -w.deur_a
		if w.deur_d <= 0 and w.deur_a <= .001: w.deur_n.queue_free(); w.deur_n = null; w.weg &= ~(1 << 4); V.botsen.verf(w); g.sfx.speel("deur", Vector3(w.pos.x, .8, w.pos.y), -4)
# ------------------------------------------------------------------ wat kan hier
func aan_deur() -> Variant:
	if bezig or g.jebbe.ligt(): return null
	var jp := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	for w in V.wagens:
		if not w.chauf or w.speler or w.op_afstand or w.v > 3.2 or w.af > 5.0: continue
		var l: Vector2 = V._lokaal(w, jp)
		if l.x < -w.M.W + .1 and l.x > -w.M.W - 1.15 and absf(l.y - (w.M.deur[0] + w.M.deur[1]) * .5) < 1.0: return w
	return null
func hint(w) -> String: return "E   de deur openwrikken en %s eruit helpen" % str(w.chauf_n).capitalize() if g.spel.klap.klem(w) else "De deur zit op slot.     linkermuis   ruit inslaan" if w.slot and w.ruit[0] < .5 else "E   deur opentrekken"
func e(w) -> void:
	if w.slot and w.ruit[0] < .5: g.sfx.speel("blik", g.jebbe.position, -10, 1.4); R.zeg("Op slot. De bestuurder kijkt je aan.", 2.0); _stop(w); w.toeter = 1.0; return
	# eerst kijken of er naast de auto plek is om te staan
	var ri := Vector2(-w.fwd.y, w.fwd.x); off = 99.0
	for o in [0.0, .35, -.35, .7, -.7, 1.0, -1.0]:      # eerst vlak bij de deur, dan iets verder naar voren of achteren
		var bij: Vector2 = w.midden() - ri * (w.M.W + .52) - w.fwd * (w.M.deur[1] - .28 + o); var b3 := Vector3(bij.x, 0, bij.y)
		if g.wereld.duw_stil(b3, .22).distance_to(b3) <= .10: off = o; break
	if off == 99.0: R.zeg("Hier is geen ruimte om de deur open te trekken.", 2.0); return
	_stop(w); bezig = w; t = 0; fase = 0; s = null
func _stop(w) -> void: V.botsen.maak_los(w); w.vel = Vector2.ZERO; w.v = 0.0; w.gas = 0.0; w.hand = true; w.houd = 6.0; w.geschrokken = true
func klik(knop: int) -> bool:
	if bezig or g.jebbe.ligt() or not g.jebbe.kan_iets(): return bezig != null
	var w = aan_deur()
	if w and w.slot and w.ruit[0] < .5 and knop == MOUSE_BUTTON_LEFT:
		_stop(w); g.jebbe.draai(Vector3(-w.fwd.y, 0, w.fwd.x), 1.0); g.jebbe._start("cross"); get_tree().create_timer(.22, true, false, true).timeout.connect(func():
			if w in V.wagens: w.ruit[0] = 1.0; V.botsen.verf(w); R._scherven(w, Vector3(-w.M.W + .1, w.M.gord + .2, 0)); V.botsen.tik_(w, w.pos, Vector2(1, 0), .6); R.zeg("Glas in je knokkels. De deur gaat van binnen open.", 2.5)); return true
	var q = _slachtoffer()
	if not q: return false
	if g.spel.geweld.werk or q.rest < .15 and q.t < 1.2: return true
	g.net.mensen.neem(q); _mik(q); if mik == 2 and q.kop_af: mik = 1
	var soort: String = "grond" if knop == MOUSE_BUTTON_LEFT else ("stamp" if mik in [2, 5, 8, 10, 11, 13, 14] else "schop"); var doel: Vector3 = q.mens.P[mik]; var j = g.jebbe; var d: Vector3 = doel - j.position; d.y = 0
	if d.length() > 1.9: return false
	var af := {"grond": .60, "stamp": .38, "schop": .46}[soort] as float; var ri: Vector3 = d.normalized() if d.length() > .05 else -Basis(Vector3.UP, j.yaw).z; var plek: Vector3 = doel - ri * af; plek.y = 0; j.verplaats(g.wereld.duw_uit(plek, .25), atan2(-ri.x, -ri.z), .16); s = q; j._start(soort); return true
func _slachtoffer() -> Variant:
	var b = null; var a := 2.3
	for q in U.slacht: if not q.gedragen and q.gebeld <= 0 and q.t > .9 and q.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)) < a: a = q.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)); b = q
	return b
func _mik(q) -> void:
	## het lichaamsdeel dat het dichtst bij het midden van het beeld ligt
	var m: Vector2 = g.get_viewport().get_visible_rect().size * Vector2(.5, .55); var a := 1e9
	for i in [0, 1, 2, 4, 5, 7, 8, 10, 11, 13, 14]:
		var v: Vector3 = q.mens.P[i]; if g.cam.is_position_behind(v): continue
		var d: float = g.cam.unproject_position(v).distance_to(m); if d < a: a = d; mik = i
	if mik < 0: mik = 1
func deelnaam() -> String: return {0: "buik", 1: "ribben", 2: "hoofd", 4: "arm", 7: "arm", 5: "hand", 8: "hand", 10: "been", 13: "been", 11: "been", 14: "been"}.get(mik, "")
func raak(soort: String) -> void:
	## het moment dat vuist of schoen aankomt
	if not s or not s in U.slacht or mik < 0: return
	var p: Vector3 = s.mens.P[mik]; var j = g.jebbe
	if Vector2(p.x - j.position.x, p.z - j.position.z).length() > 1.25: g.sfx.speel("zwiep0", p, -6); return
	klappen += 1; g.spel.praatjes.zag("slaan", Vector2(p.x, p.z), s.naam if s else ""); U.geweld(Vector2(p.x, p.z)); var v := {"grond": 7.5, "schop": 10.5, "stamp": 9.0}[soort] as float * randf_range(.85, 1.1); var ri: Vector3 = -Basis(Vector3.UP, j.yaw).z * (1.0 if soort == "schop" else .25) + Vector3(0, .12 if soort == "schop" else -1.0, 0); var u: Dictionary = g.spel.geweld.raak_liggend(s, mik) if soort == "grond" and g.spel.geweld.mes_uit else s.klop(mik, v, soort, ri.normalized()); R.schud = maxf(R.schud, .10 + v * .012); smeek_t = randf_range(.8, 2.0)
	if u.get("bloed", 0) > 0: bloed.global_position = p + Vector3(0, .05, 0); (bloed.process_material as ParticleProcessMaterial).direction = Vector3(ri.x, .8, ri.z); bloed.amount_ratio = clampf(u.bloed, .1, 1); bloed.restart()
	if u.has("tand"): _tand(p, ri)
	if klappen % 3 == 2 and s.bewust > .5: g.spel.schuld.smeek(s)
	if klappen % 5 == 4: g.spel.schuld.telefoon(s)
	if u.get("tekst", "") != "": R.zeg(u.tekst, 3.5)
func _tand(p: Vector3, ri: Vector3) -> void:
	for i in 1 + randi() % 2: var m := MeshInstance3D.new(); var q := CapsuleMesh.new(); q.radius = .0042; q.height = .013; var k := StandardMaterial3D.new(); k.albedo_color = Color(.80, .74, .60); k.roughness = .25; q.material = k; m.mesh = q; g.add_child(m); m.position = p; tanden.append([m, (ri + Vector3(randf_range(-.6, .6), randf_range(.8, 1.6), randf_range(-.6, .6))) * 1.3])
# ------------------------------------------------------------------ elk beeld
func voor(dt: float) -> void:
	## voor de beweging van Jebbe: tijdens het sleuren stuurt dit zijn lijf
	if not bezig: return
	var w = bezig; var j = g.jebbe; t += dt; j.wil.move = Vector3.ZERO; w.houd = 2.0
	if not w in V.wagens or fase >= 2 and not (is_instance_valid(s) and s in U.slacht): s = null; _klaar(); return      # de auto of de bestuurder is er niet meer
	var M: Dictionary = w.M; var T: Transform3D = Transform3D(Basis(Vector3.UP, atan2(-w.fwd.x, -w.fwd.y)), Vector3(w.pos.x, 0, w.pos.y)); var kijk := atan2(-(T.basis * Vector3(1, 0, -.15)).x, -(T.basis * Vector3(1, 0, -.15)).z); var bij: Vector3 = T * Vector3(-M.W - .52, 0, M.deur[1] - .28 + off)
	match fase:
		0:
			if t < .06: j.verplaats(bij, kijk, .3)
			_hand(1, T * Vector3(-M.W - .02, M.gord - .15, M.deur[1] - .15), smoothstep(.05, .30, t))
			if t > .42: fase = 1; g.sfx.speel("deur", j.position, -1); deur(w, 1.12); R.zeg("Je trekt de deur open.", 1.6)
		1:
			var c: Vector3 = w.chauf.global_transform * (w.chauf.loc[5] * w.chauf.maat) if w.chauf else bij; var k := smoothstep(.55, .85, t); _hand(0, c + T.basis * Vector3(-.03, -.03, -.09), k); _hand(1, c + T.basis * Vector3(-.02, -.16, .06), k)
			if t > .92 and w.chauf:
				fase = 2; var redding: bool = g.spel.klap.klem(w); if not redding: g.spel.praatjes.zag("auto", w.midden(), w.chauf.naam)
				var m = w.chauf; w.chauf = null; w.bestuurd = false; m.greep(false); s = Slacht.new(); U.add_child(s); var van: Transform3D = m.global_transform; s.negeer = w; s.maak(m, van, func(_p): return Vector3.ZERO, V, g.sfx); s.bestuurder = true; U.slacht.append(s)
				if redding: g.spel.klap.bevrijd(w, s)
				else: U.Stem.speel("roep_" + s.naam, s, 1.0); R.zeg(SMEEK[0], 2.2)
		2:
			var u := clampf((t - .92) / 1.15, 0, 1); var e2 := u * u * (3 - 2 * u); var p: Vector3 = bij.lerp(T * Vector3(-M.W - 1.75, 0, M.deur[1] + .15), e2); var np := Vector2(p.x, p.z); var nu := Vector2(j.position.x, j.position.z); nu = nu.move_toward(np, dt * 3.0); var vr: Vector3 = g.wereld.duw_stil(Vector3(nu.x, 0, nu.y), .28)
			if vr.distance_to(Vector3(nu.x, 0, nu.y)) < .35: j.position = Vector3(vr.x, j.position.y, vr.z)      # loopt achteruit, maar nooit een heg, muur of andere auto in
			j.walk = Vector3.ZERO
			for i in 2: j.foot[i] = j.foot[i].lerp(j.to_w(Vector3(-.16 if i == 0 else .18, 0, -.08 if i == 0 else .12)), .25)
			var hoog := 1.02 - .30 * e2; var greep: Vector3 = j.position + Basis(Vector3.UP, kijk) * Vector3(0, hoog, -.42); s.trek = {1: greep + Vector3(0, .03, 0), 3: greep + T.basis * Vector3(.05, -.05, -.12)}; _hand(0, s.mens.P[3], 1.0); _hand(1, s.mens.P[1] - Vector3(0, .08, 0), 1.0)
			if u >= 1.0: fase = 3; s.trek = {}; s.laatst = 0.0
		3:
			j.hand_w = maxf(0, j.hand_w - dt * 5.0)
			if t > 2.5: _klaar()
func _hand(i: int, p: Vector3, k: float) -> void: var j = g.jebbe; j.hand_doel[i] = p; j.hand_w = maxf(k, .001)
func _klaar() -> void: bezig = null; var j = g.jebbe; j.hand_w = 0.0; j.hand_doel[0] = Vector3.ZERO; j.hand_doel[1] = Vector3.ZERO
const Interieur := preload("res://scripts/nl_interieur.gd")
func _binnenwerk(dt: float) -> void:
	for w in V.wagens:
		var ik: bool = w == R.auto; var mee: bool = w == R.mee; var nodig: bool = ik or mee or w.af < 11.0 and w.los or w.af < 8.0
		if w.binnen and (not nodig and w.af > 15.0 or w.binnen.eigen != ik): w.binnen.queue_free(); w.binnen = null
		if nodig and not w.binnen: w.binnen = Interieur.new(); w.binnen.maak(w, g, ik)
		if w.binnen: w.binnen.tik(dt, (ik or mee) and R.stand == 2)
func na(dt: float) -> void:
	_binnenwerk(dt)
	_chauffeurs(dt); _deuren(dt); smeek_t -= dt
	if R.auto: jebbe_zit(R.auto)
	elif R.mee: jebbe_zit(R.mee, true)
	for w in V.wagens: if w.houd > 0: w.houd -= dt; if w.houd <= 0 and w.los and w.chauf and not w.zacht and not w.speler: w.kapot_t = maxf(w.kapot_t, 1.0)
	for q in tanden.duplicate():
		q[1].y -= 9.8 * dt; q[0].position += q[1] * dt; q[0].rotation += Vector3(11, 7, 3) * dt; var h := Wereld.hoogte(q[0].position) + .004
		if q[0].position.y < h: q[0].position.y = h; q[1] = Vector3(q[1].x * .5, -q[1].y * .35, q[1].z * .5); if q[1].length() < .25: tanden.erase(q); get_tree().create_timer(120).timeout.connect(q[0].queue_free)
	for q in U.slacht.duplicate():
		if q.baas != 0 or not q.bestuurder or q.kop_af or q.dood or q.bewust < .5: continue
		var af: float = q.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z))
		if smeek_t < 0 and af < 5.0 and not bezig and not R.auto and q.t > 2.5: smeek_t = randf_range(5, 9); R.zeg(SMEEK[randi() % SMEEK.size()] if klappen == 0 or randf() < .6 else SMEEK[3], 2.6)
		if q.iss < 9 and q.klaar_ and q.laatst > 4.0 and q.rest >= 1.2 and (af > 2.6 or R.auto or q.laatst > 9.0) and q.gebeld <= 0 and not bezig: _sta_op(q)
	_vluchters(dt)
func _sta_op(q) -> void:
	var m = q.mens; var ri: Vector2 = (q.p - Vector2(g.jebbe.position.x, g.jebbe.position.z)).normalized()
	if ri.length() < .5: ri = Vector2(0, 1)
	var L = U._maak_loper(m.naam, 5, ""); L.p = q.p; L.dir = ri; L.vast = true; L.n.position = Vector3(q.p.x, Wereld.hoogte(Vector3(q.p.x, 0, q.p.y)), q.p.y); var a: float = atan2(-ri.x, -ri.y); var Ri := Basis(Vector3.UP, -a); var oud := []
	for i in 17: oud.append((Ri * m.B[i]).get_rotation_quaternion())
	for k in ["jas", "broek"]: var x = m.mi.get_instance_shader_parameter(k); if x is Vector4: for y in [L.mens.mi, L.mens.ver_]: y.set_instance_shader_parameter(k, x)
	var ja = m.mi.get_instance_shader_parameter("jas"); var br = m.mi.get_instance_shader_parameter("broek"); if ja is Vector4 and br is Vector4: L.n.set_meta("kleding", [Color(ja.x, ja.y, ja.z), ja.w, Color(br.x, br.y, br.z)])
	if q.wond.size() or q.vlek.size():      # het is dezelfde mens: zijn wonden en vlekken gaan mee overeind
		L.mens.eigen_huid(); L.mens.huidletsel(q.wond, q.mate); L.mens.vlekken(q.vlek); L.deel["vlek"] = q.vlek.duplicate(); var d: Dictionary = g.spel.geweld._deel(L); d["wond"] = q.wond.duplicate(); d["mate"] = q.mate.duplicate(); d["hp"] = clampf(100.0 - q.iss * 7.0, 35.0, 100.0)
	L.deel["hsv"] = q.get_meta("hsv", []); for c in q.get_meta("krukken", []): if is_instance_valid(c): c.queue_free()      # nieuw gips krijgt hij pas later, als je er niet meer bij bent
	if q.has_meta("leven"): L.deel["leven"] = q.get_meta("leven")
	if q.has_meta("hond") and is_instance_valid(q.get_meta("hond")): var h = q.get_meta("hond"); q.remove_child(h); L.n.add_child(h); h.transform = Transform3D(); L.hond = h; L.soort = "hond"
	weg_.append({"L": L, "oud": oud, "h": Vector3(0, m.heup.y - L.n.position.y, 0), "t": 0.0, "a": a}); L.deel["stuurt"] = _komt_op; L.h = L.n.position.y; L.deel["schrik"] = 1.0; if q.has_meta("naaste"): L.deel["naaste"] = q.get_meta("naaste")
	U.lopers.append(L); g.net.mensen.neem(L); U.slacht.erase(q); q.queue_free()
	if q == s: s = null
	if q.has_meta("straat"): R.zeg("%s krabbelt overeind en rent weg." % m.naam.capitalize() if klappen == 0 else "%s komt overeind en strompelt weg, een hand tegen het gezicht." % m.naam.capitalize(), 3.0); return
	R.zeg("De bestuurder krabbelt overeind en rent weg." if klappen == 0 else "De bestuurder komt overeind en strompelt weg, een hand tegen zijn gezicht.", 3.0)
func _komt_op(_w, _dt: float) -> void: pass      # het opstaan zelf wordt hieronder getekend
func _vluchters(dt: float) -> void:
	for x in weg_.duplicate():
		var L = x.L
		if not L in U.lopers or not is_instance_valid(L.n): weg_.erase(x); continue
		if L.deel.get("stuurt") != Callable(self, "_komt_op"): weg_.erase(x); L.vast = false; U.aan_de_loop(L); continue      # hij krijgt een klap terwijl hij opstaat
		if x.t > 2.6: weg_.erase(x); L.deel.erase("stuurt"); U.aan_de_loop(L); g.spel.geweld._vlucht(L); continue      # vanaf hier is hij weer een gewoon mens op straat
		x.t += dt; var k := smoothstep(.1, 1.7, x.t); L.v = 3.0 * smoothstep(1.5, 2.6, x.t); var np: Vector2 = U.stap(L.p, L.p + L.dir * L.v * dt, .3); var q3 := Vector3(np.x, 0, np.y)
		if np.distance_to(L.p) < L.v * dt * .4: L.dir = L.dir.rotated(dt * 3.0)
		L.p = np; L.klok += dt; L.af = L.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)); U._houding(L, dt); L.n.position = Vector3(L.p.x, Wereld.hoogte(q3), L.p.y); L.n.rotation = Vector3(0, atan2(-L.dir.x, -L.dir.y), 0)
		if k < 1.0:
			var m = L.mens; var buk := sin(k * PI)
			for i in 17: m.B[i] = Basis((x.oud[i] as Quaternion).slerp(m.B[i].get_rotation_quaternion(), k))
			m.B[1] = m.B[1] * Basis(Vector3.RIGHT, -buk * .5); m.B[2] = m.B[2] * Basis(Vector3.RIGHT, -buk * .3); m.heup = x.h.lerp(m.heup, k) - Vector3(0, buk * .10, 0); m.loc[0] = m.heup; m.loc[1] = m.heup + m.B[0] * (m.J[1] - m.J[0]); m.loc[2] = m.loc[1] + m.B[1] * (m.J[2] - m.J[1]); m.loc[5] = m.loc[2] + m.B[2] * (m.J[5] - m.J[2]); m.loc[8] = m.loc[2] + m.B[2] * (m.J[8] - m.J[2]); m.loc[11] = m.heup + m.B[0] * (m.J[11] - m.J[0]); m.loc[14] = m.heup + m.B[0] * (m.J[14] - m.J[0]); m.klaar()
