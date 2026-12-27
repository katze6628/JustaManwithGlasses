extends "res://scripts/armbreuk.gd"
## Iemand doden met je handen. Alleen zolang je de knop vasthoudt; loslaten werkt altijd, tot het laatste moment.
## De tijden en krachten hier zijn bewust NIET echt: dit is een keuze in een verhaal, geen handleiding.
const DUUR := 16.0
var p := 0.0; var weg_t := 0.0; var N := Vector3.ZERO; var zij := Vector3.ZERO; var h := Vector3.ZERO; var rol := 0.0; var P0 := PackedVector3Array(); var as_p := Vector3.ZERO; var ooit := false; var hap := 0.0; var los_p := 0.0
func kan(x) -> bool: return x != null and x.uitgeschakeld and x.ligt() and not x.dood and not x.has_meta("keel_gespaard")
func begin(x: Fighter) -> void:
	var j: Fighter = main.jebbe; v = x; fase = "pak"; t = 0.0; p = 0.0; ooit = false; gezegd = {}; hap = 0.0; weg_t = 0.0; k = 0
	var voor := (v.P[6] - v.P[3]).cross(v.P[1] - v.P[0]); P0 = v.P.duplicate(); as_p = v.P[0]; h = v.P[1] - v.P[0]; h.y = 0; h = h.normalized(); rol = voor.slide(h).normalized().signed_angle_to(Vector3.DOWN, h)
	zij = Vector3(-h.z, 0, h.x); N = _hals(); var a := N + zij * .4; var b := N - zij * .4
	var da: float = main.wereld.duw_uit(a, .25).distance_to(a) * 5 + j.position.distance_to(a); var db: float = main.wereld.duw_uit(b, .25).distance_to(b) * 5 + j.position.distance_to(b)
	if db < da: zij = -zij
	j.tegen = v; v.tegen = j; j.verplaats(main.wereld.duw_uit(Vector3(N.x, 0, N.z) + zij * .40 - h * .06, .22), atan2(zij.x, zij.z)); j.clip = {}; j.zet(Fighter.S.DOET); j.speel("wurg"); j.look_point = Vector3.ZERO
	for i in 2: j.foot[i] = j.to_w(Fighter.M.CLIPS.wurg.keys[0][1][Fighter.M.LF + i]); j.foot_a[i] = j.foot[i]; j.foot_t[i] = 1.0; j.foot_yaw[i] = j.yaw
	v.bij = true; v.wakker = 2.0; v.stijf = 0.0; v.rag_t = maxf(v.rag_t, 3.0); kc = main.cam.position; kk = v.hoofd(); main.hud.keuze.text = ""; main.hud.zeg(v.naam, ["Wat ga je- nee. NEE.", "Wacht- praat met me- praat gewoon met me-", "Ik zeg niks. Ik zeg tegen niemand iets-"][randi() % 3], 3)
func _hals() -> Vector3: return v.jp[3] + v.global_basis * v.B[3] * Vector3(0, .022, -.030) * v.maat      # het strottenhoofd, onder de kin
func tick(dt: float) -> void:
	if fase == "": return
	t += dt; var j: Fighter = main.jebbe; var sfx = main.sfx
	if not fase in ["los", "einde"] and (not v.ligt() or j.state != Fighter.S.DOET): stop(); return
	N = _hals(); var up := Vector3.UP; v.wakker = .6; var druk := trekt()
	var bi := [j.jp[5], j.jp[8]]; var hd := []
	for i in 2:
		var kop_: bool = (Basis(up, j.yaw).x.dot(h) > 0) == (i == 1); var d: Vector3 = N + h * (.012 if kop_ else -.010) + zij * (.036 if kop_ else -.034) + up * (.040 - .010 * minf(1.0, p * 6)); hd.append(_vuist(i, d - up * .02))
	match fase:
		"pak":
			if absf(rol) > .001:      # eerst op zijn rug
				var w := smoothstep(.1, 1.0, t); var q := {}
				for i in 15:
					var o_: Vector3 = P0[i] - as_p; var la := h * o_.dot(h); var n: Vector3 = as_p + la + (o_ - la).rotated(h, rol * w); n.y = maxf(n.y, Fighter.PR[i]) + sin(w * PI) * .10 * minf(1.0, absf(rol)); q[i] = n
				v.pin = q
				if w >= 1.0: rol = 0.0; v.pin = {}; for i in [0, 1, 3, 6]: v.pin[i] = q[i]
			j.hand_doel = hd; j.hand_w = smoothstep(.9, 1.6, t)
			if t > 1.9: fase = "druk"; t = 0.0
		"druk":
			j.hand_doel = hd; j.hand_w = 1.0
			if druk: ooit = true; weg_t = 0.0; p = minf(1.0, p + dt / DUUR)
			else: weg_t += dt; p = maxf(0.0, p - dt / 4.0)
			var kracht := (1.0 - smoothstep(.45, .88, p)) * (1.0 if druk else .5); v.stuw = lerpf(v.stuw, smoothstep(.03, .75, p), 1 - exp(-dt * 2.0)); v.gil = lerpf(v.gil, .55 if druk else .3, 1 - exp(-dt * 4)); v.pijn_t = 2.0; j.sx[3].x = -4.0 * float(druk) + (randf() - .5) * 1.6 * kracht
			for i in 2: var na_: bool = (v.P[3 + i * 3] - N).dot(zij) > 0; v._trek(5 + i * 3, N + (zij * .10 if na_ else zij * -.12) - h * .13 + up * .16, .006 * (.25 + kracht))      # zijn handen om jouw polsen
			if randf() < dt * 10 * kracht: v.Q[11 + 3 * (randi() % 2)] += Vector3(randf() - .5, -.5, randf() - .5) * .030; v.Q[10 + 3 * (randi() % 2)] += Vector3(0, -.012, 0); v.pin[0] = v.pin.get(0, v.P[0]) + Vector3(randf() - .5, 0, randf() - .5) * .004
			if randf() < dt * 5 * kracht: v.Q[2] += Vector3(randf() - .5, -.1, randf() - .5) * .010
			main.schud = maxf(main.schud, .12 * kracht * float(druk)); main.kop.plus(dt * .012 * float(druk)); main.hud.keuze.text = "linkermuis vasthouden: dichtdrukken          loslaten: hij ademt weer"
			for q in [[.10, "Hij kijkt je aan. Er komt geen woord meer uit."], [.38, "Zijn nagels in je polsen. Je voelt zijn hart, of het jouwe."], [.62, "Zijn handen worden losser."], [.80, "Je kunt nog loslaten."]]:
				if p > q[0] and not gezegd.has(q[0]): gezegd[q[0]] = 1; main.hud.zeg("", q[1], 3.6)
			if p > .04 and not gezegd.has("plek"): gezegd["plek"] = 1; for x in [-.040, .040]: v.verwond(Vector3(x, 1.492, -.040), .017, .55, 0, 0); v.verwond(Vector3(x * .8, 1.475, -.046), .015, .45, 0, 0)
			if p >= 1.0: _dood()
			elif ooit and weg_t > .45: _los()
			elif not ooit and j.wil.move.length() > .4: v.set_meta("keel_gespaard", true); main.stats["los"] = main.stats.get("los", 0) + 1; stop()
		"los":
			hap += dt; j.hand_doel = hd.map(func(q): return q + up * .16 + zij * .10); j.hand_w = 1.0 - smoothstep(.2, 1.1, t); v.stuw = maxf(0.0, los_p * (1.0 - smoothstep(.3, 5.0, t))); v.gil = .75 - .5 * smoothstep(1.0, 5.0, t) + .15 * sin(t * 7.0)
			v.P[1].y += sin(t * 8.5) * .0012 * (1.0 - t / 7.0); v._trek(5, N + up * .06, .004); v._trek(8, N + up * .06, .004)
			if t > 1.15 and t < 2.2 and randf() < dt * 12: v.Q[1] += Vector3(0, .012, 0); v.Q[2] += Vector3(0, .018, 0)      # hoest
			if t > 2.2 and not gezegd.has("a"): gezegd["a"] = 1; main.hud.zeg("", "Hij ademt. Jij ook.", 3.5)
			if t > 5.2: stop()
		"einde":
			j.hand_doel = hd; j.hand_w = 1.0 - smoothstep(1.4, 2.6, t); v.gil = lerpf(v.gil, .25, dt * 1.5); stilte = 1.0 if t < 3.0 else 0.0
			if t > 3.4: stop()
func _los() -> void:
	v.pin = {}
	fase = "los"; t = 0.0; los_p = v.stuw; v.set_meta("keel_gespaard", true); v.set_meta("keel", p); main.hud.keuze.text = ""; main.sfx.zet("smoren", 0, 1, 99); main.sfx.speel("happen", v.hoofd(), 6); main.kop.plus(-.18); main.stats["los"] = main.stats.get("los", 0) + 1; main.hud.zeg("", "Je handen gaan open.", 2.0)
func _dood() -> void:
	fase = "einde"; t = 0.0; main.hud.keuze.text = ""; main.sfx.zet("smoren", 0, 1, 99); v.bij = false; main.sterft(v); main.hud.onder_t = 0
func stop() -> void:
	super.stop()
	if is_instance_valid(v) and not v.dood: v.stuw = minf(v.stuw, .12)
func geluid(dt: float) -> void:
	var aan := fase == "druk" and trekt(); main.sfx.zet("smoren", (.9 * (1.0 - smoothstep(.55, .92, p)) if aan else 0.0), dt, 9.0)
	if fase == "druk": main.sfx.zet("hart", .35 + p * .6, dt); main.sfx.zet("stad", .30 * (1.0 - p), dt)
func camera(dt: float) -> void:
	## zijn gezicht, van dichtbij, met Jebbe erboven. je kunt niet wegkijken
	var g_: Vector3 = v.hoofd(); var q: Vector3; var kijk: Vector3; var fov := 44.0
	match fase:
		"pak": q = N + h * .35 - zij * 1.05 + Vector3(0, .62, 0); kijk = N + Vector3(0, .18, 0); fov = 48
		"druk": var a := smoothstep(0.0, .8, p); q = N + h * lerpf(.34, .26, a) - zij * lerpf(.98, .62, a) + Vector3(0, lerpf(.46, .30, a), 0); kijk = g_.lerp(N + Vector3(0, .42, 0) + zij * .1, lerpf(.62, .10, a)); fov = lerpf(50, 36, a)
		"los": q = N + h * .22 - zij * .85 + Vector3(0, .42, 0); kijk = g_ + Vector3(0, .08, 0); fov = 44
		_: q = N + h * .24 - zij * .52 + Vector3(0, .34, 0); kijk = g_; fov = 38
	q = main.wereld.duw_uit(q, .12); var g := 1.0 - exp(-dt * 2.8); kc = kc.lerp(q, g); kk = kk.lerp(kijk, g); var c: Camera3D = main.cam; c.position = kc; c.look_at(kk); c.fov = lerpf(c.fov, fov, g); var z: float = main.schud * main.schud; c.position += Vector3(randf() - .5, randf() - .5, randf() - .5) * .03 * z
	main.vul.position = kc.lerp(g_, .3) + Vector3(0, .5, 0); main.vul.light_energy = 1.15; main.cpos = main.jebbe.position + Vector3(0, 1.42, 0)
