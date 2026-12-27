extends Node
## Een arm breken, met de hand. De speler trekt zelf en kan tot het laatst loslaten.
## Onderzoek: gemiddeld breekt een onderarm bij circa 90 Nm (Pintar 1998, Begeman 1999). Met de handpalm omlaag breekt
## de ellepijp eerst en daarna pas het spaakbeen (Duma e.a.): daarom twee kraken. Het bot prikt van binnenuit door de huid.
const Fighter := preload("res://scripts/fighter.gd")
var main: Node; var fase := ""; var t := 0.0; var v: Fighter; var k := 0; var s := 0.0; var getrokken := false; var E := Vector3.ZERO; var o := Vector3.ZERO; var fr := Vector3.ZERO; var van := {}; var spiegel := 1.0; var kc := Vector3.ZERO; var kk := Vector3.ZERO; var L := .265; var gezegd := {}; var stilte := 0.0
var smeek := ["Nee. Nee nee nee- mijn arm, mijn arm!", "Wacht. WACHT. Ik heb die arm nodig-", "Alsjeblieft. Ik doe alles. Alles!", "Niet doen. Kijk me aan. Kijk me aan!"]
const LAAT := ["Je hoeft dit niet te doen- je hoeft dit niet-", "Ik voel hem buigen. IK VOEL HEM BUIGEN-", "Mama-", "Stop stop stop stop-"]
func bezig() -> bool: return fase != ""
func kan(x) -> bool: return x != null and x.uitgeschakeld and x.ligt() and not x.dood and not x.gebroken.has("arm") and not x.has_meta("arm_gespaard")
func begin(x: Fighter) -> void:
	var j: Fighter = main.jebbe; v = x; fase = "pak"; t = 0.0; s = 0.0; getrokken = false; gezegd = {}; L = .265 * v.maat
	# de arm die het dichtst bij is, tenzij daar een muur staat
	var rug: Vector3 = v.P[1] - v.P[0]; rug.y = 0; rug = rug.normalized(); var best := 99.0
	for q in 2:
		var sch: Vector3 = v.P[3 + q * 3]; var uit: Vector3 = sch - v.P[1]; uit.y = 0; uit = uit.slide(rug).normalized()
		if uit.length() < .5: uit = Vector3(-rug.z, 0, rug.x) * (1.0 if q else -1.0)
		var eind := Vector3(sch.x, .1, sch.z) + uit * (.60 * v.maat + .25); var duw: float = main.wereld.duw_uit(eind, .15).distance_to(eind); var sc := duw * 6.0 + j.position.distance_to(eind) + (50.0 if v.gebroken.get("arm", -1) == q or v.v_kant == q else 0.0)
		if sc < best: best = sc; k = q; o = uit
	var sch2: Vector3 = v.P[3 + k * 3]; E = Vector3(sch2.x, .055, sch2.z) + o * .275 * v.maat
	fr = rug; fr = fr.slide(o).normalized()      # Jebbe zit aan de kant van de heup en kijkt richting het hoofd
	var c: Vector3 = main.wereld.duw_uit(E + o * L, .12) - (E + o * L); c.y = 0      # te dicht op de muur: het hele lijf een stukje opschuiven
	if c.length() > .01:
		for i in 15: v.P[i] += c; v.Q[i] += c
		E += c
	var plek: Vector3 = E + o * .175 - fr * .09; j.tegen = v; v.tegen = j; j.verplaats(main.wereld.duw_uit(plek, .22), atan2(-fr.x, -fr.z))
	spiegel = signf((Basis(Vector3.UP, j.yaw).x).dot(o))
	j.clip = {}; j.zet(Fighter.S.DOET); j.speel("breekarm"); j.look_point = Vector3.ZERO
	for i in 2: j.foot[i] = j.to_w(Fighter.M.CLIPS.breekarm.keys[0][1][Fighter.M.LF + i]); j.foot_a[i] = j.foot[i]; j.foot_t[i] = 1.0; j.foot_yaw[i] = j.yaw
	van = {"e": v.P[4 + k * 3], "h": v.P[5 + k * 3]}; v.bij = true; v.arm_top[k] = Vector3.DOWN; v.wakker = 2.0; v.stijf = 0.0; v.rag_t = maxf(v.rag_t, 3.0)
	main.hud.keuze.text = ""; kc = main.cam.position; kk = v.hoofd(); main.hud.zeg(v.naam, smeek[randi() % smeek.size()], 3.0); main.kop.plus(.05)
func _pin(e: Vector3, h: Vector3) -> void: v.pin = {4 + k * 3: e, 5 + k * 3: h}; v.wakker = .5
func _vuist(i: int, doel_: Vector3) -> Vector3:
	## waar de pols moet komen zodat de hand zelf op doel_ zit
	var j: Fighter = main.jebbe; var h := 7 + i * 3; var s_ := -1.0 if i == 0 else 1.0; return doel_ - (j.global_basis * j.B[h] * Vector3(s_ * .70711, -.70711, 0)).normalized() * .068
func _handen(p: Vector3, w: float) -> void:
	var j: Fighter = main.jebbe; var d: Vector3 = (p - v.arm_mid(k)).normalized(); var n := Vector3.UP.slide(d).normalized(); var a := p - d * .055 + n * .030; var b := p + d * .030 + n * .030
	j.hand_doel = [_vuist(0, a), _vuist(1, b)] if spiegel > 0 else [_vuist(0, b), _vuist(1, a)]; j.hand_w = w
func trekt() -> bool: return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_X) or main.bot != null and main.has_meta("trek")
func tick(dt: float) -> void:
	if fase == "" or main.xr_t >= 0 and fase != "xr": return
	t += dt; var j: Fighter = main.jebbe; var up := Vector3.UP; var sfx = main.sfx
	if fase != "einde" and (not v.ligt() or j.state != Fighter.S.DOET): stop(); return
	match fase:
		"pak":
			var w := smoothstep(.25, 1.25, t); var hoog := sin(w * PI) * .22; _pin((van.e as Vector3).lerp(E, w), (van.h as Vector3).lerp(E + o * L + Vector3(0, .02, 0), w) + up * hoog); v.arm_vast[k] = w
			_handen(v.jp[7 + k * 3], smoothstep(.1, .7, t))
			if t > 1.35 and v.bloot[k] < .5 and v.mi.mesh.get_meta("mouw")[k] > .5: v.arm_bloot(k); sfx.speel("scheur", v.arm_mid(k), 3); main.schud = .25; v.rag_impuls(Vector3.ZERO)
			if t > 1.8: fase = "span"; t = 0.0
		"span":
			var trek := trekt(); getrokken = getrokken or trek and s > .12
			s = clampf(s + dt * ((1.0 - .45 * s) / 2.3 if trek else -.55), 0, 1); var tril := (.0015 + .007 * s * s) * (1.0 if trek else .3)
			var h: Vector3 = E + o * L * cos(s * .16) + up * (.02 + s * .045) + Vector3(randf() - .5, randf() - .5, randf() - .5) * tril; v.arm_knik(k, s * .15); _pin(E, h); v.arm_vast[k] = 1.0; _handen(v.jp[7 + k * 3], 1.0)
			j.sx[1].x = s * 5.0; j.sx[2].x = s * 3.0 + (randf() - .5) * s * 1.5; j.sx[3].x = s * 7.0; j.sx[0].y = s * .03; v.gil = lerpf(v.gil, clampf(s * 1.1 - .15, 0, .8), 1 - exp(-dt * 6)); main.schud = maxf(main.schud, s * s * .22)
			if randf() < dt * (1.5 + s * 5): v.Q[2] += Vector3(randf() - .5, -.2, randf() - .5) * .006; v.Q[8 - k * 3] += Vector3(randf() - .5, -.3, randf() - .5) * .012
			if s > .25 and not gezegd.has(1): gezegd[1] = 1; main.hud.zeg(v.naam, LAAT[randi() % LAAT.size()], 2.6)
			if s > .62 and not gezegd.has(2): gezegd[2] = 1; sfx.speel("gil1", v.hoofd(), 1, .9)
			main.hud.keuze.text = "linkermuis vasthouden: trekken          loslaten: stoppen"
			if s >= 1.0: _naar_breuk()
			elif getrokken and s <= 0.0 or j.wil.move.length() > .4 and t > .4 and not trek or t > 14.0 and s <= 0.0: _laat_los()
		"xr":
			var q: float = main.xr_t; var K: float = main.XR_KRAK
			var th := lerpf(.15, .24, smoothstep(0, K, q)); if q > K: th = lerpf(.62, .70, clampf((q - K) / .10, 0, 1))
			if q > K + .11: th = lerpf(1.02, 1.22, clampf((q - K - .11) / 1.2, 0, 1))
			if q > K + .11 and not gezegd.has(3): gezegd[3] = 1; sfx.speel("knap1", v.arm_mid(k), 9); main.schud = 1.0
			_stand(th); _handen(v.jp[7 + k * 3], 1.0)
			if main.xr_t < 0: fase = "stil"; t = 0.0
		"stil":      # eerst niets. dan pas komt het binnen
			_stand(1.22 + .10 * sin(clampf(t * 5.0, 0, PI))); v.arm_uit[k] = 1.0; _handen(v.jp[7 + k * 3], 1.0); stilte = 1.0; v.gil = lerpf(v.gil, .75, 1 - exp(-dt * 2.0)); main.hud.keuze.text = ""
			if t > 1.35: fase = "gil"; t = 0.0; stilte = 0.0; sfx.speel("gil0", v.hoofd(), 7, .92 if v.maat > 1.05 else 1.0); main.schud = .5; v.gil = 1.0
		"gil":
			v.gil = 1.0 - smoothstep(1.9, 2.8, t); var w := smoothstep(.75, 1.20, t); var val := w * w
			# Jebbe laat los: de arm klapt om en blijft liggen zoals een arm niet hoort te liggen
			v.arm_top[k] = Vector3.DOWN.rotated(o, PI * val) if val < 1.0 else Vector3.UP; var th := lerpf(1.22, .98, val); v.arm_knik(k, th); var ch := L * cos(th * .5); var h0 := E + o * L * .5 * (1.0 + cos(1.22)) + up * L * .5 * sin(1.22); var h1 := E + o * ch + Vector3(0, .0, 0) + fr * .03
			_pin(E, h0.lerp(h1, val) + up * sin(val * PI) * .05); _handen(v.jp[7 + k * 3] + up * w * .22, 1.0 - smoothstep(1.0, 1.7, t))
			if w >= 1.0 and not gezegd.has(4): gezegd[4] = 1; sfx.speel("val", v.arm_mid(k), -2, 1.2); main.schud = .2
			if randf() < dt * 9: v.Q[2] += Vector3(randf() - .5, -.25, randf() - .5) * .014; v.Q[1] += Vector3(randf() - .5, -.1, randf() - .5) * .006; v.Q[11 + 3 * (randi() % 2)] += Vector3(randf() - .5, -.3, randf() - .5) * .020
			v._trek(8 - k * 3, E - o * .20 + up * .16, .008)      # zijn andere hand zoekt de arm, en durft niet
			if t > 2.5 and not gezegd.has(5): gezegd[5] = 1; sfx.speel("jank", v.hoofd(), 1)
			if t > 4.6: fase = "einde"; t = 0.0; main.hud.zeg("", ["Je handen trillen niet. Dat valt je op.", "Het geluid zit nog in je polsen.", "Je wacht tot het iets met je doet."][randi() % 3], 3.6)
		"einde":
			v.gil = lerpf(v.gil, .15, dt); j.hand_w = move_toward(j.hand_w, 0, dt * 3)
			if t > .9: stop()
func _stand(th: float) -> void:
	v.arm_knik(k, th); v.arm_vast[k] = 1.0; v.arm_top[k] = Vector3.DOWN; var h := E + o * L * .5 * (1.0 + cos(th)) + Vector3.UP * (.02 + L * .5 * sin(th)); _pin(E, h)
func _naar_breuk() -> void:
	fase = "xr"; t = 0.0; main.hud.keuze.text = ""; main.sfx.zet("spanning", 0, 1, 99)
	main.arm = self
	if not main.wereld.bloed_aan: krak(); main.sfx.speel("knap1", v.arm_mid(k), 9); fase = "stil"; return
	main.xr_wat = "arm"; main.xr_v = v; main.xr_d = main.jebbe; main.xr_t = 0.0; main.xr_r = (fr * .95 + o * .22 + Vector3(0, .20, 0)).normalized(); main._xr_open(7.0 if k == 0 else 8.0)
func krak() -> void:
	## het moment zelf (aangeroepen door het rontgenbeeld)
	main.sfx.speel("knap0", v.arm_mid(k), 9, 1.05); main.schud = .9; v.arm_open(k); v.bloedverlies += .02; main.kop.plus(.12); main.stats["verneder"] = main.stats.get("verneder", 0) + 1
func xr_punt() -> Vector3: return v.arm_mid(k)
func xr_naam() -> String: return v.BREUKNAAM.arm
func _laat_los() -> void:
	main.stats["los"] = main.stats.get("los", 0) + 1
	v.set_meta("arm_gespaard", true); v.gil = 0.0; v.arm_knik(k, 0.0); main.hud.zeg(v.naam, "...dank je. Dank je. Dank je.", 3.2); main.kop.plus(-.12); main.sfx.speel("jank", v.hoofd(), -5, 1.05); stop()
func stop() -> void:
	var j: Fighter = main.jebbe; fase = ""; stilte = 0.0; j.verplaats(j.position, j.yaw, .5); j.hand_w = 0.0; j.hand_doel = [Vector3.ZERO, Vector3.ZERO]; main.hud.keuze.text = ""; main.sfx.zet("spanning", 0, 1, 99)
	if j.state == Fighter.S.DOET: j.clip = {}; j.zet(Fighter.S.VRIJ); j.basis_houding = Fighter.M.RELAX
	if is_instance_valid(v):
		v.pin = {}; v.gil = 0.0; v.tegen = null
		if not v.gebroken.has("arm"): v.arm_vast[k] = 0.0
		var w := v; get_tree().create_timer(5.0).timeout.connect(func(): if is_instance_valid(w) and w.uitgeschakeld: w.bij = false)      # daarna valt hij weg
func geluid(dt: float) -> void: main.sfx.zet("spanning", (s * .95 if fase == "span" else 0.0), dt, 8.0)
func camera(dt: float) -> void:
	## laag naast zijn hoofd, met de arm, zijn gezicht en Jebbe in beeld
	var m := v.arm_mid(k); var p: Vector3; var kijk: Vector3; var fov := 46.0
	match fase:
		"pak": p = m + fr * 1.15 + o * .55 + Vector3(0, .62, 0); kijk = m + Vector3(0, .22, 0) - o * .12
		"span": p = m + fr * lerpf(1.05, .72, s) + o * lerpf(.50, .30, s) + Vector3(0, lerpf(.52, .27, s), 0); kijk = m + Vector3(0, lerpf(.22, .15, s), 0) - o * lerpf(.12, .02, s); fov = lerpf(46, 36, s)
		"stil", "xr": p = m + fr * .52 + o * .16 + Vector3(0, .13, 0); kijk = m + Vector3(0, .03, 0); fov = 36
		"gil":
			var w := smoothstep(.9, 1.6, t); p = m + fr * lerpf(.52, .34, w) + o * lerpf(.16, .20, w) + Vector3(0, lerpf(.13, .30, w), 0); kijk = m + Vector3(0, .03, 0) - o * .04 * w; fov = 36
		_: p = m + fr * .9 + o * .5 + Vector3(0, .7, 0); kijk = m
	p = main.wereld.duw_uit(p, .12); var g := 1.0 - exp(-dt * (3.2 if fase in ["pak", "span", "einde"] else 7.0))
	if fase == "stil" and t < .05: g = 1.0
	kc = kc.lerp(p, g); kk = kk.lerp(kijk, g); var c: Camera3D = main.cam; c.position = kc; c.look_at(kk); c.fov = lerpf(c.fov, fov, g); var q: float = main.schud * main.schud; c.position += Vector3(randf() - .5, randf() - .5, randf() - .5) * .03 * q
	main.vul.position = kc.lerp(m, .35) + Vector3(0, .55, 0) + o * .25; main.vul.light_energy = 1.25; main.cpos = main.jebbe.position + Vector3(0, 1.42, 0)
