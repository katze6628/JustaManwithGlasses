extends "res://scripts/armbreuk.gd"
## Vinger voor vinger. Na iedere vinger wacht het spel: jij beslist of er nog een volgt.
## Letsels volgens de literatuur over overstrekking: de volaire plaat scheurt los van het middenkootje (J Hand Surg 1981),
## een gebroken eerste kootje knikt met de punt naar de handpalm (NBK545182, PMC6081790). Een zijwaartse klap scheurt de zijband.
const WIE := ["wijsvinger", "middelvinger", "ringvinger", "pink"]
const LETSEL := ["WIJSVINGER\nzijband gescheurd, gewricht uit de kom", "MIDDELVINGER\neerste kootje, open breuk", "RINGVINGER\neerste kootje, dwarse breuk", "PINK\nvolaire plaat gescheurd, gewricht uit de kom"]
const EIND := [Vector4(1.35, 1.0, -1.10, 0), Vector4(1.85, .47, .15, 0), Vector4(1.70, .52, -.14, 0), Vector4(2.05, 1.0, -.12, 0)]; const SCHUIF := [.004, .003, .002, .0075]
const TUSSEN := ["Eén. Dat was er één. Oké? Klaar. KLAAR-", "Ik heb handen nodig- ik werk met mijn handen-", "Hou op... hou op... hou op..."]
var gw := 0.0; var f := 3; var aantal := 0; var los_eerst := true; var bot_z: MeshInstance3D; var kt := 9.0
func kan(x) -> bool: return x != null and x.uitgeschakeld and x.ligt() and not x.dood and not x.gebroken.has("vingers") and not x.has_meta("vingers_gespaard")
func begin(x: Fighter) -> void:
	smeek = ["Mijn hand- wat doe je met mijn hand?", "Nee. Niet mijn vingers. Niet mijn vingers!", "Wacht- wacht- wacht-"]
	super.begin(x); f = 3; aantal = 0; var j: Fighter = main.jebbe; var d := o * .11 - fr * .01; var np: Vector3 = main.wereld.duw_uit(j.position + d, .22); j.snap_pos -= Basis(Vector3.UP, -j.yaw) * (np - j.position) / j.maat; j.position = np
	for i in 2: j.foot[i] = j.to_w(Fighter.M.CLIPS.breekarm.keys[0][1][Fighter.M.LF + i]); j.foot_a[i] = j.foot[i]
func _grip(w_: float) -> void:
	if fase == "pak": gw = w_
	else: gw = move_toward(gw, w_, get_process_delta_time() * 3.2)
	var w := gw * gw * (3.0 - 2.0 * gw)
	## ene hand drukt de pols plat, de andere sluit om de vinger
	var j: Fighter = main.jebbe; var hp_: Vector3 = v.jp[7 + k * 3]; var pols := hp_ - o * .035 + Vector3(0, .030, 0) + fr * .045; var top := v.v_wereld(f, 2.45) if v.v_kant >= 0 else hp_ + o * .13
	var b := (pols - fr * .22 + Vector3(0, .15, 0) + o * .05).lerp(top, w if fase != "pak" else 1.0)
	j.hand_doel = [_vuist(0, pols), _vuist(1, b)] if spiegel > 0 else [_vuist(0, b), _vuist(1, pols)]; j.hand_w = w if fase == "pak" else 1.0
func _plat() -> void: _pin(E, E + o * L + Vector3(0, .012, 0)); v.arm_vast[k] = 1.0; v.arm_top[k] = Vector3.DOWN
func tick(dt: float) -> void:
	if fase == "" or main.xr_t >= 0 and fase != "xr": return
	t += dt; kt += dt; var j: Fighter = main.jebbe; var sfx = main.sfx
	if fase != "einde" and (not v.ligt() or j.state != Fighter.S.DOET): stop(); return
	var druk := trekt()
	if not druk: los_eerst = false
	match fase:
		"pak":
			var w := smoothstep(.25, 1.25, t); _pin((van.e as Vector3).lerp(E, w), (van.h as Vector3).lerp(E + o * L + Vector3(0, .012, 0), w) + Vector3.UP * sin(w * PI) * .2); v.arm_vast[k] = w; _grip(smoothstep(.1, .8, t)); main.hud.keuze.text = ""
			if t > 1.7: v.vingers_klaar(k); v.vingers_zet(); fase = "span"; t = 0.0; s = 0.0; getrokken = false; los_eerst = false
		"span":
			_plat(); getrokken = getrokken or druk and s > .1; s = clampf(s + dt * ((1.0 - .4 * s) / 1.7 if druk else -.9), 0, 1)
			# een vinger kan ver achterover. tot hij dat niet meer kan
			var b := v.v_b[f]; b.w = s * .98 + (randf() - .5) * .03 * s * s; v.v_b[f] = b
			for q in 4: if q != f and v.v_b[q].x == 0.0 and v.v_b[q].z == 0.0: var c := v.v_b[q]; c.w = s * (.22 if absi(q - f) == 1 else .08); v.v_b[q] = c      # de buurvingers komen mee: ze delen pezen
			v.vingers_zet(); _grip(1.0); v.gil = lerpf(v.gil, clampf(s - .2, 0, .75), 1 - exp(-dt * 7)); main.schud = maxf(main.schud, s * s * .16); _spartel(dt, .4 + s)
			main.hud.keuze.text = "linkermuis vasthouden: %s buigen          loslaten: stoppen" % WIE[f]
			if s > .6 and not gezegd.has(10 + f): gezegd[10 + f] = 1; main.hud.zeg(v.naam, ["Alsjeblieft-", "Niet weer- niet weer-", "Stop! STOP!", "Hij gaat- hij gaat breken-"][f], 1.8)
			if s >= 1.0:
				if f in [1, 2] and main.wereld.bloed_aan: _open_xr()
				else: krak(); fase = "na"; t = 0.0
			elif getrokken and s <= 0.0 or not druk and t > .5 and j.wil.move.length() > .4: _genoeg()
		"xr":
			_plat(); _grip(1.0)
			if main.xr_t < 0: v.x_hand.visible = false; v.bot_m.set_shader_parameter("verberg", 0.0); fase = "na"; t = 0.0
		"na":
			_plat(); _grip(1.0 - smoothstep(.55, .95, t)); main.hud.keuze.text = ""; stilte = 1.0 if t < .30 else 0.0
			if t > .35 and not gezegd.has(20 + f):
				gezegd[20 + f] = 1; v.gil = [1.0, 1.0, .7, .25][aantal - 1]; main.schud = .4
				if aantal == 1: sfx.speel("gil0", v.hoofd(), 6, 1.04)
				elif aantal == 2: sfx.speel("gil1", v.hoofd(), 6)
				elif aantal == 3: sfx.speel("jank", v.hoofd(), 2)
				else: main.hud.zeg("", "Hij maakt geen geluid meer. Zijn mond staat open.", 3)
			v.gil = lerpf(v.gil, .1, dt * .7); _spartel(dt, 1.4)
			if t > 2.1:
				if aantal >= 4: fase = "einde"; t = 0.0
				else: fase = "kies"; t = 0.0; los_eerst = true; f -= 1; main.hud.zeg(v.naam, TUSSEN[aantal - 1], 2.8)
		"kies":
			_plat(); _grip(0.0); _spartel(dt, .5); main.hud.keuze.text = "linkermuis: ook zijn %s          loop weg: genoeg" % WIE[f]
			if druk and (not los_eerst or main.bot) and t > .5: fase = "span"; t = 0.0; s = 0.0; getrokken = false
			elif j.wil.move.length() > .4 and t > .3: _genoeg()
		"einde":
			v.gil = lerpf(v.gil, .1, dt); main.hud.keuze.text = ""
			if t > .7: stop()
	_beweeg_vingers(dt)
func _spartel(dt: float, m: float) -> void:
	if randf() < dt * 6 * m: v.Q[2] += Vector3(randf() - .5, -.22, randf() - .5) * .011 * m; v.Q[8 - k * 3] += Vector3(randf() - .5, -.3, randf() - .5) * .014 * m; v.Q[11 + 3 * (randi() % 2)] += Vector3(randf() - .5, -.3, randf() - .5) * .016 * m
var doel := {}
func _beweeg_vingers(dt: float) -> void:
	## na de knak: doorschieten, terugveren, dan zakt de hand en blijft de vinger scheef
	if v.v_kant < 0: return
	for q in doel:
		var d: Dictionary = doel[q]; d.t += dt; var e: Vector4 = EIND[q]; var u := 1.0 - exp(-d.t * 26.0) * cos(d.t * 34.0) if d.t < .4 else 1.0; var rust := lerpf(1.0, .80, smoothstep(.5, 1.0, d.t)); var b := Vector4(e.x * u * rust, e.y, e.z * u * rust, .98 * (1.0 - smoothstep(.45, .95, d.t)))
		if fase == "xr": b.w = .98
		v.v_b[q] = b; v.v_x[q] = Vector3(SCHUIF[q] * minf(u, 1.0), 1.0 if q == 1 else 0.0, minf(1.0, .35 + d.t * .25))
	if fase in ["na", "kies", "einde"]:
		for q in 4: if not doel.has(q): var c := v.v_b[q]; c.w = move_toward(c.w, 0, dt * 2); v.v_b[q] = c
	v.vingers_zet()
	if bot_z and doel.has(1):
		var h := 7 + k * 3; var s_ := -1.0 if k == 0 else 1.0; var B_: Basis = v.B[h]; var p := v.v_punt(1, EIND[1].y); var z := (Vector3(-s_ * .70711, -.70711, 0) * .72 + Vector3(s_ * .70711, -.70711, 0) * .69).normalized(); var x := Vector3(0, 0, 1)
		bot_z.transform = Transform3D((B_ * Basis(x.cross(z) * -1.0, x, z)).scaled_local(Vector3.ONE * .46), v.to_l(v.jp[h]) + B_ * (p - v.J[h] + Vector3(-s_ * .70711, -.70711, 0) * .0050)); bot_z.visible = v.mi.visible and not v.botten.visible
func _open_xr() -> void:
	fase = "xr"; t = 0.0; main.hud.keuze.text = ""; main.arm = self; main.xr_wat = "vinger"; main.xr_v = v; main.xr_d = main.jebbe; main.xr_t = 0.0; main.xr_r = (fr * .8 + o * .45 + Vector3(0, .30, 0)).normalized(); main._xr_open(-1.0)
	v.x_hand.visible = true; v.x_m.set_shader_parameter("raak", float(f)); v.x_m.set_shader_parameter("gloed", 0.0); v.bot_m.set_shader_parameter("verberg", -1.0 if k == 0 else 1.0)
func krak() -> void:
	aantal += 1; v.gebroken["vingers"] = aantal; doel[f] = {"t": 0.0}; kt = 0.0; v.pijn_t = 20.0; var p := v.v_wereld(f, EIND[f].y); main.schud = .7
	main.sfx.speel("vinger%d" % (0 if f in [1, 2] else 1), p, 9, randf_range(.95, 1.08)); main.kop.plus(.05); v.x_m.set_shader_parameter("gloed", 1.0)
	if aantal == 1: main.stats["verneder"] = main.stats.get("verneder", 0) + 1
	if f == 1 and main.wereld.bloed_aan:
		bot_z = MeshInstance3D.new(); var me: ArrayMesh = load("res://assets/breukje.res"); bot_z.mesh = me; v.skel.add_child(bot_z)
		for i in me.get_surface_count(): var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = .32; bot_z.set_surface_override_material(i, m)
func xr_punt() -> Vector3: return v.v_wereld(f, EIND[f].y)
func xr_naam() -> String: return LETSEL[f]
func _genoeg() -> void:
	main.stats["los"] = main.stats.get("los", 0) + 1; v.gil = 0.0
	if aantal == 0: v.set_meta("vingers_gespaard", true); main.hud.zeg(v.naam, "...oké. Oké. Dank je. Dank je.", 3); main.kop.plus(-.12)
	else: main.hud.zeg("", "Je laat zijn hand los. Hij trekt hem niet eens terug.", 3); main.kop.plus(-.05)
	for q in 4: if not doel.has(q): v.v_b[q] = Vector4(0, v.v_b[q].y, 0, 0)
	v.vingers_zet(); stop()
func stop() -> void:
	super.stop()
	for q in doel: doel[q].t = 9.0
	if is_instance_valid(v) and v.v_kant >= 0: fase = "einde"; _beweeg_vingers(0.0); fase = ""
	doel = {}; bot_z = null
	if is_instance_valid(v): v.arm_vast[k] = 1.0 if v.gebroken.has("vingers") else 0.0
func geluid(dt: float) -> void: main.sfx.zet("spanning", (s * .55 if fase == "span" else 0.0), dt, 8.0)
func camera(dt: float) -> void:
	var m: Vector3 = v.jp[7 + k * 3] + o * .085; var p: Vector3; var kijk := m + Vector3(0, .03, 0); var fov := 36.0
	match fase:
		"pak": p = m + fr * 1.05 + o * .35 + Vector3(0, .55, 0); kijk = m + Vector3(0, .16, 0) - o * .2; fov = 46
		"kies": p = m + fr * .80 + o * .42 + Vector3(0, .38, 0); kijk = m - o * .24 + Vector3(0, .10, 0); fov = 44
		"einde": p = m + fr * .75 + o * .3 + Vector3(0, .5, 0)
		"na": p = m + fr * .30 + o * (.38 if f == 1 or aantal == 3 else .28) + Vector3(0, .19, 0); kijk = m + Vector3(0, .025, 0)
		_: p = m + fr * lerpf(.50, .36, s) + o * .24 + Vector3(0, lerpf(.24, .17, s), 0); kijk = m + Vector3(0, lerpf(.03, .055, s), 0)
	p = main.wereld.duw_uit(p, .1); var g := 1.0 - exp(-dt * (3.5 if fase in ["pak", "kies", "einde"] else 6.0)); kc = kc.lerp(p, g); kk = kk.lerp(kijk, g); var c: Camera3D = main.cam; c.position = kc; c.look_at(kk); c.fov = lerpf(c.fov, fov, g); var q: float = main.schud * main.schud; c.position += Vector3(randf() - .5, randf() - .5, randf() - .5) * .022 * q
	main.vul.position = kc.lerp(m, .3) + Vector3(0, .45, 0) + o * .2; main.vul.light_energy = 1.05; main.cpos = main.jebbe.position + Vector3(0, 1.42, 0)
