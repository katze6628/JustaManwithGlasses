extends Node
## Jebbe achter het stuur: instappen, rijden, camera, geluid, en wat er na een klap gebeurt.
var g; var V; var U; var auto = null; var mee = null; var mee_yw := 0.0; var stand := 0; var ky := 0.0; var kp := 0.0; var ck := Vector3.ZERO; var kv := Vector3.ZERO; var schud := 0.0; var hint: Label; var snel: Label; var paneel: PanelContainer; var tekst: Label; var midden: Label; var wit: ColorRect; var midden_t := 0.0; var slip_g: AudioStreamPlayer; var motor_g: AudioStreamPlayer; var start_t := 0.0; var bij = null; var sirene := 0.0; var duizel := 0.0; var fade := 0.0; var fade_doel := 0.0; var af_te_halen = null; var invoer := Callable(); var glas: GPUParticles3D; var stoom := {}; var terug_t := 0.0; const Aandr := preload("res://scripts/nl_aandrijving.gd"); const BAK := ["Automaat", "Schakelen zonder koppeling", "Schakelen met koppeling"]; var bakstand := 0; var meter: Control; var kopp := 1.0; var gas_ := 0.0; var opnieuw := false; var traag := false
func start(m) -> void:
	acties(); g = m; V = m.verkeer; U = m.buurt; V.botsen.knal = _knal; V.botsen.scherven = _scherven; V.botsen.sfx = m.sfx; V.botsen.warm(m.cam); U.gevallen = _gevallen; load("res://scripts/nl_slachtoffer.gd").gevoeld = _overreden
	for n in ["crash", "blik", "ruit", "deur", "starten"]: g.sfx.st[n] = load("res://assets/geluid/%s.res" % n)
	slip_g = _lus("slip"); motor_g = _lus("motor"); var c := CanvasLayer.new(); add_child(c); c.layer = 5; wit = ColorRect.new(); wit.color = Color(1, 1, 1, 0); wit.set_anchors_preset(Control.PRESET_FULL_RECT); wit.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(wit)
	hint = _label(c, 21); hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 60); hint.grow_horizontal = Control.GROW_DIRECTION_BOTH; hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	snel = _label(c, 34); snel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 40); snel.grow_horizontal = Control.GROW_DIRECTION_BEGIN; snel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	meter = Control.new(); c.add_child(meter); meter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); meter.offset_left = -240; meter.offset_top = -235; meter.offset_right = -30; meter.offset_bottom = -25; meter.mouse_filter = Control.MOUSE_FILTER_IGNORE; meter.visible = false; meter.draw.connect(_meter); var cf := ConfigFile.new(); if cf.load("user://rijden.cfg") == OK: bakstand = clampi(int(cf.get_value("rijden", "bak", 0)), 0, 2)
	midden = _label(c, 24); midden.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 165); midden.grow_horizontal = Control.GROW_DIRECTION_BOTH; midden.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paneel = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(.03, .035, .04, .82); sb.set_content_margin_all(18); sb.border_width_left = 3; sb.border_color = Color(.62, .10, .08); paneel.add_theme_stylebox_override("panel", sb); c.add_child(paneel); paneel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_MINSIZE, 36); paneel.grow_vertical = Control.GROW_DIRECTION_BOTH; tekst = _label(paneel, 17); paneel.visible = false
	glas = GPUParticles3D.new(); glas.amount = 160; glas.one_shot = true; glas.emitting = false; glas.explosiveness = .96; glas.lifetime = 1.6; var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = .35; pm.direction = Vector3(0, 1, 0); pm.spread = 75; pm.initial_velocity_min = 1.0; pm.initial_velocity_max = 4.5; pm.gravity = Vector3(0, -9.8, 0); pm.scale_min = .4; pm.scale_max = 1.3; pm.angular_velocity_min = -400; pm.angular_velocity_max = 400; glas.process_material = pm; var bm := BoxMesh.new(); bm.size = Vector3(.011, .008, .010); var gm := StandardMaterial3D.new(); gm.albedo_color = Color(.70, .78, .78); gm.roughness = .08; gm.metallic_specular = .9; bm.material = gm; glas.draw_pass_1 = bm; add_child(glas)
func _meter() -> void:
	## toerenteller met snelheid en versnelling
	if not auto: return
	var w = auto; var c := Vector2(105, 105); var mt := 7000.0 if w.t != 2 else 5000.0; var f := ThemeDB.fallback_font; var a0 := deg_to_rad(140); var a1 := deg_to_rad(400); meter.draw_circle(c, 100, Color(.02, .022, .025, .62)); meter.draw_arc(c, 90, a0, a1, 60, Color(.75, .77, .78, .7), 2.0, true); meter.draw_arc(c, 90, lerpf(a0, a1, Aandr.maxtoer(w.t) / mt), a1, 16, Color(.80, .12, .08), 5.0, true)
	for i in int(mt / 1000) + 1: var h := Vector2.from_angle(lerpf(a0, a1, i * 1000 / mt)); meter.draw_line(c + h * 80, c + h * 90, Color(.85, .87, .88), 2.0, true); meter.draw_string(f, c + h * 67 + Vector2(-4, 5), str(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(.75, .77, .78))
	var n := Vector2.from_angle(lerpf(a0, a1, clampf(w.toeren / mt, 0, 1))); meter.draw_line(c - n * 10, c + n * 82, Color(.92, .35, .16), 3.0, true); meter.draw_circle(c, 6, Color(.1, .1, .11)); meter.draw_string(f, c + Vector2(-60, 44), str(roundi(w.vel.length() * 3.6)), HORIZONTAL_ALIGNMENT_CENTER, 120, 34, Color.WHITE); meter.draw_string(f, c + Vector2(-60, 60), "km/u", HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color(.7, .72, .73))
	var gn: int = w.naar; meter.draw_string(f, c + Vector2(-60, 88), ("D%d" % maxi(gn, 1) if gn > -1 else "R") if bakstand == 0 else ("N" if gn == 0 else ("R" if gn < 0 else str(gn))), HORIZONTAL_ALIGNMENT_CENTER, 120, 22, Color(1, .82, .45))
	if auto.knip_e != 0 and fmod(auto.knip_t, .72) < .40: var kx: float = c.x + auto.knip_e * 62; var kp_ := PackedVector2Array([Vector2(kx + auto.knip_e * 13, c.y - 34), Vector2(kx, c.y - 45), Vector2(kx, c.y - 23)]); meter.draw_colored_polygon(kp_, Color(.25, .95, .35))
	if bakstand == 2: meter.draw_rect(Rect2(-14, 40, 8, 130), Color(0, 0, 0, .5)); meter.draw_rect(Rect2(-14, 40 + 130 * kopp, 8, 130 * (1 - kopp)), Color(.35, .65, .9))
func _lus(n: String) -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.stream = load("res://assets/geluid/%s.res" % n); p.volume_db = -70; p.bus = "Voertuigen"; add_child(p); p.play(); return p
func _label(o: Node, m: int) -> Label: var l := Label.new(); l.add_theme_font_size_override("font_size", m); l.add_theme_constant_override("outline_size", 6); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .8)); o.add_child(l); return l
func zeg(s: String, d := 5.0) -> void: midden.text = g.spel.psyche.hoor(s) if g.spel and g.spel.psyche else s; midden_t = d
# ------------------------------------------------------------------ toetsen
func toets(k: int) -> bool:
	if g.spel and g.spel.radio and g.spel.radio.toets(k): return true
	match k:
		KEY_E, KEY_F: return _gebruik()
		KEY_H:
			var zw = auto.lijf.get_node_or_null("zwaai") if auto else null
			if zw:      # een ambulance: zwaailicht en sirene aan of uit
				zw.aan = not zw.aan; zw.geluid = zw.aan
				if g.net.aan() and auto.net_id: g.net.ambu_stand.rpc(auto.net_id, zw.aan, zw.geluid, false, Vector4.INF)
				return true
			if auto: V.toet(auto); g.net.toeter_ook(auto); g.spel.buur.toeter(auto.midden(), auto.fwd); return true
		KEY_C:
			if auto or mee: stand = (stand + 1) % 3; return true
		KEY_Z: traag = not traag; Engine.time_scale = .2 if traag else 1.0; zeg("Vertraagd beeld aan" if traag else "Vertraagd beeld uit", 1.0); return true
		KEY_B:
			if auto: zet_bak((bakstand + 1) % 3); return true
		KEY_T:
			if auto and not auto.draait: starten(); return true
	if auto and bakstand > 0:
		if k >= KEY_0 and k <= KEY_5: schakel(k - KEY_0); return true
		if k == KEY_N: schakel(0); return true
		if k == KEY_R: schakel(-1); return true
		if bakstand == 1 and k == KEY_SHIFT: schakel(mini(auto.naar + 1, 5)); return true
		if bakstand == 1 and k == KEY_CTRL: schakel(maxi(auto.naar - 1, -1)); return true
	return false
func knipper(z: int) -> void:
	auto.knip_e = 0 if auto.knip_e == z else z; auto.knip_t = 0.0; auto.knip_bocht = 0.0; tik_aan = false; g.sfx.speel("tik", g.cam.global_position, -14, .8)
var tik_aan := false
func _knippert(dt: float) -> void:
	## tikken op de maat van de lampen, en vanzelf uit na de bocht, zoals de stuurkolom dat doet
	var w = auto
	if w.knip_e == 0: return
	var aan: bool = fmod(w.knip_t, .72) < .40
	if aan != tik_aan: tik_aan = aan; g.sfx.speel("tik", g.cam.global_position, -17 if aan else -20, 1.25 if aan else 1.0)
	if w.stuur * w.knip_e > .10 or w.gw * w.knip_e > .25: w.knip_bocht += absf(w.gw) * dt
	elif w.knip_bocht > .55 and w.stuur * w.knip_e < .03: w.knip_e = 0; w.knip_bocht = 0.0
static func acties() -> void:
	## toetsen als gewone Godot-acties, zodat ze te wijzigen zijn. De + en - verschillen per toetsenbord: daarom op teken, op plek en op het numerieke deel
	for q in [["knipper_links", [KEY_MINUS, KEY_KP_SUBTRACT, KEY_UNDERSCORE]], ["knipper_rechts", [KEY_PLUS, KEY_EQUAL, KEY_KP_ADD]]]:
		if InputMap.has_action(q[0]): continue
		InputMap.add_action(q[0])
		for k in q[1]: var e := InputEventKey.new(); e.keycode = k; InputMap.action_add_event(q[0], e)
		var f := InputEventKey.new(); f.physical_keycode = KEY_MINUS if q[0] == "knipper_links" else KEY_EQUAL; InputMap.action_add_event(q[0], f)
	for q in [["knipper_links", JOY_BUTTON_DPAD_LEFT], ["knipper_rechts", JOY_BUTTON_DPAD_RIGHT]]:
		if InputMap.action_get_events(q[0]).any(func(x): return x is InputEventJoypadButton): continue
		var j := InputEventJoypadButton.new(); j.button_index = q[1]; InputMap.action_add_event(q[0], j)
func actie(e: InputEvent) -> bool:
	if not auto or e.is_echo(): return false
	if e.is_action_pressed("knipper_links"): knipper(-1); return true
	if e.is_action_pressed("knipper_rechts"): knipper(1); return true
	return false
func knop(b: int) -> bool:      # controller
	if not auto: return false
	match b:
		JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_DPAD_UP:
			if bakstand > 0: schakel(mini(auto.naar + 1, 5)); return true
		JOY_BUTTON_DPAD_DOWN:
			if bakstand > 0: schakel(maxi(auto.naar - 1, -1)); return true
		JOY_BUTTON_LEFT_SHOULDER:
			if bakstand == 1: schakel(maxi(auto.naar - 1, -1)); return true
			return bakstand == 2
	return false
func kies_bak(i: int) -> void:
	if auto: zet_bak(i)
	else: bakstand = i; var c := ConfigFile.new(); c.set_value("rijden", "bak", i); c.save("user://rijden.cfg")
func zet_bak(i: int) -> void:
	bakstand = i; auto.stand = i; var c := ConfigFile.new(); c.set_value("rijden", "bak", i); c.save("user://rijden.cfg")
	if i == 0 and not auto.draait: starten()
	zeg(BAK[i] + ["", "\nShift  op     Ctrl  terug     of 1 t/m 5     N  vrij     R  achteruit", "\nShift ingedrukt  koppeling     1 t/m 5     N  vrij     R  achteruit     T  starten"][i], 6.0)
func schakel(gang: int) -> void:
	var w = auto; var v: float = w.v
	if (gang == -1 and v > 2.0) or (gang > 0 and v < -2.0): g.sfx.speel("krak", g.jebbe.position, -8, .7); zeg("De tandwielen ratelen. Eerst stilstaan.", 1.5); return
	if gang != 0 and Aandr.toer_bij(v, gang) > Aandr.maxtoer(w.t) * 1.05: zeg("Te hard voor die versnelling.", 1.5); return
	if bakstand == 2 and gang != 0 and w.koppel > .35 and w.draait: g.sfx.speel("krak", g.jebbe.position, -6, .7); zeg("Eerst de koppeling in (Shift).", 1.5); return
	if gang != w.naar or w.bak != gang: Aandr.kies(w, gang, .30 if bakstand == 1 else .12); g.sfx.speel("blik", g.jebbe.position, -26, 1.5)
func starten() -> void:
	var w = auto
	if w.motor <= .02: g.sfx.speel("starten", g.jebbe.position, -6, .6); zeg("De startmotor draait. Verder niets.", 2.5); return
	if start_t > 0: return
	g.sfx.speel("starten", g.jebbe.position, -4)
	if bakstand == 2 and w.bak != 0 and w.koppel > .3: w.vel += w.fwd * .5 * signf(w.bak); zeg("De auto maakt een sprong. Koppeling in of in zijn vrij.", 2.5); return
	start_t = 1.0; opnieuw = true
func _dichtste() -> Dictionary:
	## waar kan Jebbe nu iets mee
	var jp := Vector2(g.jebbe.position.x, g.jebbe.position.z); var best := {}; var d := 3.2
	for s in U.slacht: if not s.gedragen and s.rest > .8 and s.p.distance_to(jp) < d: d = s.p.distance_to(jp) - 1.0; best = {"wat": "mens", "s": s}
	for w in V.wagens:
		if w.op_afstand and w.los:      # hier zit een andere speler achter het stuur: je kunt ernaast
			var sp = g.net.bestuurder(w); var m: Vector2 = V._lokaal(w, jp)
			if sp and not g.net.meerijder(w) and w.vel.length() < 3.0 and absf(m.x) < w.M.W + 1.0 and absf(m.y) < w.M.L * .75 and absf(m.x) < d: d = absf(m.x); best = {"wat": "mee", "w": w, "s": sp}
		if not w.los or w.speler or w.op_afstand: continue
		var l: Vector2 = V._lokaal(w, jp); if absf(l.x) < w.M.W + 1.0 and absf(l.y) < w.M.L * .75 and absf(l.x) < d and not w.bestuurd: d = absf(l.x); best = {"wat": "auto", "w": w}
	if best.is_empty():
		for b: AABB in g.wereld.autos:
			if absf(b.position.x - jp.x) > 8.0 or absf(b.position.z - jp.y) > 8.0: continue
			var q: Dictionary = g.wereld.autos[b]; var af: float = Vector2(maxf(0, maxf(b.position.x - jp.x, jp.x - b.end.x)), maxf(0, maxf(b.position.z - jp.y, jp.y - b.end.z))).length()
			if g.wereld.schuin.has(b): var s_: Array = g.wereld.schuin[b]; var e_: Vector2 = jp - s_[0]; af = Vector2(maxf(0, absf(e_.dot(s_[1])) - s_[2]), maxf(0, absf(e_.dot(Vector2(-s_[1].y, s_[1].x))) - s_[3])).length()
			if af < minf(d, 1.1): d = af; best = {"wat": "auto", "rec": q}
	return best
func _bij_deur():
	## een lege auto waarvan je naast het bestuurdersportier staat
	if not g.jebbe.kan_iets(): return null
	var jp := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	for w in V.wagens:
		if not w.los or w.speler or w.op_afstand or w.bestuurd or w.vel.length() > 1.0: continue
		var l: Vector2 = V._lokaal(w, jp); if l.x < -w.M.W + .1 and l.x > -w.M.W - .95 and absf(l.y - (w.M.deur[0] + w.M.deur[1]) * .5) < .95: return w
	return null
func _gebruik() -> bool:
	if g.jebbe.ligt() or fade_doel > 0: return true
	if auto: uitstappen(); return true
	if mee: mee_uit(); return true
	if g.roof.bezig: return true
	if not g.spel or not g.spel.keuzes.size(): var wd = _bij_deur(); if wd: instappen(wd); return true      # sta je bij het portier, dan gaat instappen voor alles
	if g.spel and g.spel.e(): return true
	var ad = g.roof.aan_deur()
	if ad: g.roof.e(ad); return true
	var q := _dichtste()
	if q.is_empty(): return false
	if q.wat == "mee": meerijden(q.w); return true
	if q.wat == "auto": instappen(q.w if q.has("w") else V.uit_parkeervak(q.rec)); return true
	var s = q.s
	if s.gebeld <= 0.0:
		g.spel.stil.schrijf("hulp"); g.net.mensen.neem(s); s.gebeld = .1; s.hulp = true; g.jebbe._start("oprapen") if g.jebbe.has_method("_start") else null; zeg(("\"112, wie wilt u spreken?\"  Je noemt de straat.\n" + ("Geen ademhaling. Je begint te drukken, midden op de borst, honderd keer per minuut." if s.dood else ("Niet verplaatsen. Je houdt het hoofd stil en telt de ademhaling." if s.bewust < .5 else ("Je drukt je sjaal rond de wond, niet op het bot." if s.bot.size() else "Je zegt dat er hulp komt. Je blijft erbij.")))), 9.0)
	elif g.spel and g.spel.ambu.bezig_met(s): return false
	elif s.gebeld > 24.0 and not af_te_halen: af_te_halen = s; fade_doel = 1.0
	return true
func instappen(w) -> void:
	auto = w; if g.spel and g.spel.radio: g.spel.radio.instap(w)
	if g.spel and g.spel.sloop: g.spel.sloop.instap(w)
	w.speler = true; w.bestuurd = true; w.geschrokken = false; w.rem_ = 0; w.hand = false; V.rijdt = w; g.jebbe.visible = false; if g.roof: g.roof.deur(w, 0.9 if not w.deur_n else 0.0); get_tree().create_timer(.55).timeout.connect(func(): if w in V.wagens: w.deur_d = 0.0)
	ky = atan2(-w.fwd.x, -w.fwd.y); kp = -.10; ck = g.cam.global_position; g.sfx.speel("deur", g.jebbe.position, -2); start_t = 1.5; opnieuw = true; w.draait = false; w.om_e = 0.0; w.stand = bakstand; w.bak = 1 if bakstand == 0 else 0; w.naar = w.bak; w.wisselt = 0.0; w.vastk = false; get_tree().create_timer(.6).timeout.connect(func(): if auto: g.sfx.speel("starten", g.jebbe.position, -4 if auto.motor > .02 else -8, 1.0 if auto.motor > .02 else .6))
	zeg("W A S D  rijden     spatie  handrem     H  toeter     C  camera     B  versnellingsbak     - en +  richtingaanwijzer     Z  vertraagd     E  uitstappen", 7.0)
func uitstappen() -> void:
	if auto.vel.length() > 2.5: zeg("Eerst stoppen.", 1.5); return
	var w = auto; var p := _naast(w, -1)
	if p == Vector3.INF: zeg("Je krijgt geen enkele deur open. Rijd een stukje naar voren of naar achteren.", 3.0); return
	w.knip_e = 0; w.speler = false; w.bestuurd = false; w.gas = 0; w.draait = false; w.romp.visible = true; w.remn.visible = true; w.hand = true; w.rem_ = 1.0; auto = null; _sta_buiten(w, p)
func _sta_buiten(w, p: Vector3) -> void: V.rijdt = null; g.jebbe.visible = true; g.jebbe.rotation = Vector3.ZERO; g.jebbe.plaats(p, atan2(-w.fwd.x, -w.fwd.y)); g.cy = ky; g.cp = -.12; g.cpos = p + Vector3(0, 1.45, 0); g.sfx.speel("deur", p, -2)
func _naast(w, kant: int) -> Vector3:
	## een vrije plek naast de auto, eerst aan de eigen kant
	var ri := Vector2(-w.fwd.y, w.fwd.x); var p := Vector3.INF; var minst := 9.0
	for k in [[kant, 0.2], [-kant, .2], [kant, -1.6], [-kant, -1.6], [0, 3.2], [0, -3.2]]:
		var q: Vector2 = w.pos + ri * k[0] * (w.M.W + .55) - w.fwd * k[1]; var p1 := Vector3(q.x, w.y + .3, q.y); var p2: Vector3 = g.wereld.duw_stil(p1, .3); var af: float = p2.distance_to(p1)
		if af < minst - .05: minst = af; p = p2
		if minst < .05: break
	return p if minst <= 1.2 else Vector3.INF
# ------------------------------------------------------------------ meerijden met een andere speler
func meerijden(w) -> void:
	mee = w; V.rijdt = w; g.jebbe.visible = false; ky = atan2(-w.fwd.x, -w.fwd.y); mee_yw = ky; kp = -.10; ck = g.cam.global_position; g.sfx.speel("deur", g.jebbe.position, -2)
	var sp = g.net.bestuurder(w); zeg("Je zit naast %s.     muis  rondkijken     C  camera     E  uitstappen" % (sp.naam if sp else "de bestuurder"), 6.0)
func mee_uit(dwing := false) -> void:
	var w = mee
	if not dwing and w.vel.length() > 2.5: zeg("De auto rijdt nog.", 1.5); return
	var p := _naast(w, 1)
	if p == Vector3.INF:
		if not dwing: zeg("Je krijgt geen enkele deur open.", 2.0); return
		p = g.wereld.duw_stil(Vector3(w.pos.x, w.y + .3, w.pos.y), .3)
	mee = null; _sta_buiten(w, p)
func _meerijden(_dt: float) -> void:
	var w = mee
	if not w in V.wagens: mee_uit(true); return
	var yw := atan2(-w.fwd.x, -w.fwd.y); ky += wrapf(yw - mee_yw, -PI, PI) if stand == 2 else 0.0; mee_yw = yw; g.jebbe.position = Vector3(w.pos.x, g.wereld.grond(Vector3(w.pos.x, w.y + 1.0, w.pos.y)), w.pos.y); g.jebbe.last_v = Vector3(w.vel.x, 0, w.vel.y); g.jebbe.yaw = yw
# ------------------------------------------------------------------ elk beeld, voor en na de wereld
func voor(dt: float) -> void:
	start_t -= dt
	if mee: _meerijden(dt); return
	if not auto: return
	var x := 0.0; var y := 0.0; var hr := false; var menu: bool = g.net != null and g.net.paneel.visible
	if menu: y = -.5 if auto.v > 1.0 else 0.0
	elif invoer.is_valid(): var q: Array = invoer.call(); x = q[0]; y = q[1]; hr = q[2]
	else:
		x = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)); y = float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)); hr = Input.is_physical_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0, JOY_BUTTON_A); var jx := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
		if absf(jx) > .12 and Input.is_joy_known(0): x = signf(jx) * pow(absf(jx), 1.6)
		var jt := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT); if absf(jt) > .08: y = jt
	if opnieuw and start_t <= .25: opnieuw = false; auto.draait = auto.motor > .02; auto.om_e = 95.0 if auto.draait else 0.0; auto.start_na = .6
	if auto.motor <= .02 and auto.draait: auto.draait = false
	if auto.afslag: auto.afslag = false; schud = maxf(schud, .22); zeg("Afgeslagen.   T  starten", 4.0)
	if bakstand == 2:      # voet op de koppeling: snel in, langzaam los rond het aangrijppunt
		var in_: bool = (Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_SHOULDER)) if not invoer.is_valid() else (invoer.call().size() > 3 and invoer.call()[3])
		kopp = move_toward(kopp, 0.0 if in_ else 1.0, dt * (9.0 if in_ else ((1.3 * clampf((auto.toeren - 850.0) / 700.0, .16, 1.0)) if kopp > .14 and kopp < .75 and auto.bak != 0 and absf(auto.toeren - Aandr.toer_bij(auto.v, auto.bak)) > 250.0 else 4.5)))
	else: kopp = 1.0
	auto.koppel = kopp
	var v: float = auto.vel.dot(auto.fwd); var mx := .60 / (1.0 + pow(absf(v) / 9.5, 1.7)) + .025; var dl := x * mx
	# loslaten = terug naar rechtuit; bij een slip stuurt Jebbe vanzelf een beetje tegen
	if absf(v) > 5.0: var zij: float = atan2(auto.vel.dot(Vector2(-auto.fwd.y, auto.fwd.x)), absf(v)); dl = clampf(dl + zij * .55, -.6, .6)
	auto.stuur = move_toward(auto.stuur, dl, dt * (1.5 if absf(dl) > absf(auto.stuur) else 2.4) / (1.0 + absf(v) / 13.0)); auto.hand = hr; auto.gas = 0; auto.rem_ = 0
	if bakstand == 0:
		if y != 0 and not auto.draait and start_t < -.6 and auto.motor > .02: starten()
		if y > 0:
			if v < -.6: auto.rem_ = y
			else:
				auto.gas = y
				if auto.naar < 1: Aandr.kies(auto, 1, .25)
		elif y < 0:
			terug_t = .45 if v > .6 else terug_t - dt
			if v > .6 or (terug_t > 0 and auto.naar > 0): auto.rem_ = -y
			else:
				if auto.naar > -1: Aandr.kies(auto, -1, .35)
				auto.gas = -y * .7
		elif auto.naar == -1 and absf(v) < .3: auto.rem_ = .5
	else: auto.gas = maxf(y, 0.0); auto.rem_ = maxf(-y, 0.0)
	gas_ = lerpf(gas_, auto.gas, 1 - exp(-dt * 14)); auto.gas = gas_ if gas_ > .01 else 0.0
	if y == 0 and absf(v) < .4 and x == 0 and bakstand == 0: auto.rem_ = .4
	g.jebbe.position = Vector3(auto.pos.x, g.wereld.grond(Vector3(auto.pos.x, auto.y + 1.0, auto.pos.y)), auto.pos.y); g.jebbe.last_v = Vector3(auto.vel.x, 0, auto.vel.y); g.jebbe.yaw = atan2(-auto.fwd.x, -auto.fwd.y)
func camera(dt: float) -> bool:
	if not auto and not mee: return false
	var w = auto if auto else mee; var yw := atan2(-w.fwd.x, -w.fwd.y); var sp: float = w.vel.length(); var c: Camera3D = g.cam
	if stand == 2:      # achter het stuur
		var o: Vector3 = w.lijf.global_transform * (w.M.oog * Vector3(-1 if mee else 1, 1, 1)); ky = lerp_angle(ky, yw, 1 - exp(-dt * 6)) if not mee else yw + clampf(wrapf(ky - yw, -PI, PI), -1.7, 1.7); c.global_position = o; c.global_basis = w.lijf.global_basis * Basis(Vector3.UP, wrapf(ky - yw, -PI, PI) * 1.0) * Basis(Vector3.RIGHT, kp + .06); ; c.fov = lerpf(c.fov, 72, .1)
	else:
		w.romp.visible = true; w.remn.visible = true; ky = lerp_angle(ky, yw if w.v > -1.0 else yw, 1 - exp(-dt * clampf(sp * .28, .15, 3.2))); var af := [5.3, 8.2][stand] as float; var b := Basis(Vector3.UP, ky) * Basis(Vector3.RIGHT, clampf(kp - .10, -1.0, .25)); var d := Vector3(w.pos.x, .95 + w.y, w.pos.y); var e := d + b.z * af + Vector3(0, .45, 0); e.y = maxf(e.y, .45); var f: float = g.wereld.straal(d + Vector3(0, .5, 0), e); e = (d + Vector3(0, .5, 0)).lerp(e, clampf(f + .03, .25, 1)); ck = e if ck.distance_to(e) > 14.0 else ck.lerp(e, 1 - exp(-dt * 13)); ck.y = maxf(ck.y, g.wereld.hoogte(ck) + .35); c.global_position = ck; c.look_at(d + Vector3(w.fwd.x, 0, w.fwd.y) * .8); c.fov = lerpf(c.fov, 62 + clampf(sp * .55, 0, 16), 1 - exp(-dt * 3))
	schud = maxf(0, schud - dt * 1.6); var s := schud * schud * .14; c.global_position += Vector3(randf() - .5, randf() - .5, randf() - .5) * s; c.rotate_object_local(Vector3.BACK, (randf() - .5) * s * .7); g.cpos = d_(w); return true
func d_(w) -> Vector3: return Vector3(w.pos.x, 1.45, w.pos.y)
func muis(r: Vector2) -> void: r *= g.Inst.D.get("muis", 1.0); ky -= r.x * .0026; kp = clampf(kp - r.y * .0021, -1.0, .5)
func na(dt: float) -> void:
	var jp: Vector3 = g.jebbe.position; midden_t -= dt; midden.modulate.a = clampf(midden_t, 0, 1); snel.visible = auto != null; duizel = maxf(0, duizel - dt * .22); wit.color.a = maxf(0, wit.color.a - dt * 1.8) if fade_doel == 0 and fade == 0 else wit.color.a
	if auto:
		var w = auto; var sp: float = w.vel.length(); snel.visible = false; meter.visible = true; meter.queue_redraw(); var loopt: bool = w.draait and w.toeren > 300
		_knippert(dt)
		motor_g.pitch_scale = clampf(w.toeren / 1400.0, .3, 4.6); motor_g.volume_db = lerpf(motor_g.volume_db, linear_to_db(.10 + .24 * absf(w.gas) + .05 * w.toeren / 3000.0) if loopt else -70.0, 1 - exp(-dt * 14)); slip_g.volume_db = lerpf(slip_g.volume_db, linear_to_db(clampf(maxf((w.slip - .13) * 2.2, (w.spin - .8) * .12), .0003, .45) * (1.0 - .55 * V.nat)), 1 - exp(-dt * 14)); slip_g.pitch_scale = clampf(.8 + sp * .012, .8, 1.3)
	else:
		meter.visible = false; snel.visible = mee != null; snel.text = "%d km/u" % roundi(mee.vel.length() * 3.6) if mee else ""; motor_g.volume_db = -70; slip_g.volume_db = lerpf(slip_g.volume_db, -70, .2)
	_nasleep(dt)
	# stoom uit een kapotte radiateur
	for w in V.wagens:
		if w.stoom and not stoom.has(w):
			var p := GPUParticles3D.new(); p.amount = 60; p.lifetime = 2.6; var pm: ParticleProcessMaterial = V.nevel_mat.duplicate(); pm.direction = Vector3(0, 1, .2); pm.spread = 14; pm.initial_velocity_min = .8; pm.initial_velocity_max = 1.7; pm.gravity = Vector3(.2, .5, 0); pm.emission_box_extents = Vector3(.45, .02, .1); pm.scale_min = 1.0; pm.scale_max = 2.4; p.process_material = pm; p.draw_pass_1 = V.nevel_mesh; p.position = Vector3(0, .85, -w.M.L + .75); w.n.add_child(p); stoom[w] = p
	for w in stoom.keys(): if not w in V.wagens: stoom.erase(w)
	# slachtoffer bekijken, hulp
	bij = null; paneel.visible = false; var h := ""
	if not auto and not mee and not g.jebbe.ligt():
		var q := _dichtste(); var ad = g.roof.aan_deur() if g.roof else null
		if g.roof and g.roof.bezig: pass
		elif _bij_deur(): h = "E   instappen"
		elif ad: h = g.roof.hint(ad)
		elif g.spel and g.spel.hint().begins_with("E"): h = g.spel.hint()
		elif q.get("wat") == "auto": h = "E   instappen"
		elif q.get("wat") == "mee": h = "E   instappen bij %s" % q.s.naam
		elif q.get("wat") == "mens":
			bij = q.s; paneel.visible = bij.klaar_ and g.spel.rontgen.t < 0.0; tekst.text = bij.rapport(); g.roof._mik(bij); h = "E   112 bellen en erbij blijven          loop weg: laat hem of haar liggen\nlinkermuis  slaan     rechtermuis  trappen  (%s)          ophouden kan altijd" % g.roof.deelnaam() if bij.gebeld <= 0 else (g.spel.ambu.stand_van(bij) if g.spel and g.spel.ambu.bezig_met(bij) else "De ambulance is onderweg." if bij.gebeld < 24.0 else "E   laat de ambulance het overnemen")
	if h == "" and g.spel and not auto and not mee and not g.jebbe.ligt(): h = g.spel.hint()
	if g.spel and g.spel.film.bezig: h = ""
	hint.text = h; var ge := 0.0
	for s in U.slacht: ge = maxf(ge, s.gebeld)
	sirene = lerpf(sirene, clampf((ge - 9.0) / 16.0, 0, 1) * .34 * float(ge > 9.0 and ge < 27.0 and (g.spel == null or g.spel.ambu.r == null)), 1 - exp(-dt)); g.sfx.zet("sirene", sirene, dt)
	if sirene > .01 and not g.sfx.lus.sirene.playing: g.sfx.lus.sirene.play()
	g.sfx.zet("piep", duizel * .12, dt)
	if duizel > .05 and not g.sfx.lus.piep.playing: g.sfx.lus.piep.play()
	fade = move_toward(fade, fade_doel, dt * 1.1)
	if fade > 0 or fade_doel > 0: wit.color = Color(0, 0, 0, fade)
	if fade >= 1.0 and fade_doel == 1.0:
		fade_doel = 0.0
		if af_te_halen: zeg("Ze nemen %s mee. Een agent schrijft je naam op." % ("haar" if not af_te_halen.man else "hem"), 6.0); af_te_halen.meegenomen = true; af_te_halen = null
	if fade == 0 and fade_doel == 0 and wit.color.r < .5: wit.color = Color(1, 1, 1, 0)
# ------------------------------------------------------------------ gevolgen van een klap
func _knal(w, p: Vector3, n: Vector2, dv: float, wat: String) -> void:
	if wat == "heg": g.sfx.speel("krak", p, -10); return
	var af: float = p.distance_to(g.jebbe.position); if af > 90: return
	if dv > 3.2: g.sfx.speel("crash", p, clampf(-12 + dv * 1.3, -8, 4), clampf(1.12 - dv * .012, .85, 1.1))
	else: g.sfx.speel("blik", p, clampf(-20 + dv * 5.0, -16, -2))
	if dv > 4.5 and af < 40: g.sfx.speel("ruit", p, clampf(-14 + dv, -8, 0)); glas.global_position = p + Vector3(0, .3, 0); (glas.process_material as ParticleProcessMaterial).direction = Vector3(-n.x, .8, -n.y); glas.restart()
	if w == auto or w == mee:
		schud = maxf(schud, clampf(dv * .11, .15, 1.6))
		if dv > 7.0:
			duizel = clampf(dv * .09, .5, 1.3); wit.color = Color(1, 1, 1, clampf(dv * .07, .5, .95)); g.sfx.speel("plof", p, 2, .8)
			zeg("De airbag klapt open. Je borst brandt van de gordel." if dv < 12 else "Alles is wit. Het duurt even voor je je eigen handen weer voelt.", 5.0)
func _scherven(w, l: Vector3) -> void:
	var p: Vector3 = w.lijf.global_transform * l; g.sfx.speel("ruit", p, -4); glas.global_position = p; (glas.process_material as ParticleProcessMaterial).direction = Vector3(0, .6, 0); glas.restart()
func _overreden(s, i: int, sn: float) -> void:
	schud = maxf(schud, .55 if i in [0, 1, 2] else .32); schok = maxf(schok, .9)
var schok := 0.0; var schok_zeg := 0.0; var gemeld := {}
func _nasleep(dt: float) -> void:
	## na een aanrijding met iemand: het straatgeluid valt weg, je hoort je eigen hart en adem. Daarna komt alles terug
	schok = maxf(0.0, schok - dt * .085); g.sfx.zet("hart", schok * .55, dt); g.sfx.zet("adem", schok * .30, dt); g.sfx.dof_doel = lerpf(20000.0, 900.0, smoothstep(.05, .7, schok))
	if schok_zeg > 0.0:
		schok_zeg -= dt
		if schok_zeg <= 0.0:
			for s in U.slacht:
				if gemeld.has(s) or s.af > 60.0: continue
				gemeld[s] = 1; zeg("Achter je ligt iemand op straat." if auto and auto.vel.length() > 4.0 else ("Er beweegt niets op de weg." if s.bewust < .5 else "Je hoort iemand kermen."), 5.0); break
func _gevallen(s, a) -> void:
	if a == auto: schok = 1.0; schok_zeg = 1.8; s.set_meta("schuld", true)
	if a == auto: schud = maxf(schud, clampf(s.auto_v * .05, .2, .8))
