extends Node
## Wat er in Jebbe gebeurt: prikkels, buik en blaas.
## Prikkels lopen op door slaaptekort, pijn, lawaai en mensen. Niet door zijn autisme: dat maakt hem niet gevaarlijk.
## Alles is ook weer naar beneden te krijgen: ademen (C), koptelefoon (H), en thuis rusten, muziek luisteren of gamen.
const Thuis := preload("res://scripts/thuis.gd")
var main: Node; var p := .3; var toon := .3; var buik := .2; var blaas := .25; var kramp_t := -1.0; var kramp_w := 9.0; var nat := 0.0
var kop_t := -1.0; var kop_op := false; var kop_max := 12.0; var ademt := 0.0; var gezegd := {}
var meter: Array = []; var bal: Control
## De overprikkeling komt in korte golven: even is alles te veel, dan zakt het weer weg.
const GOLF := 4.5; const PAUZE := 28.0
var golf_t := -1.0; var golf_w := 10.0

func _ready() -> void:
	bal = Control.new(); bal.mouse_filter = Control.MOUSE_FILTER_IGNORE; main.hud.add_child(bal); main.hud._plek(bal, .015, .90, .13, .975); bal.modulate.a = 0
	for i in 3:
		var l: Label = main.hud._l(14, Color(.75, .75, .72)); l.reparent(bal); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.text = ["hoofd", "buik", "blaas"][i]; main.hud._plek(l, 0, i * .34, .3, i * .34 + .30)
		var bg := ColorRect.new(); bg.color = Color(0, 0, 0, .5); bal.add_child(bg); main.hud._plek(bg, .36, i * .34 + .11, 1, i * .34 + .19)
		var v := ColorRect.new(); v.color = [Color(.85, .82, .78), Color(.62, .42, .22), Color(.80, .72, .30)][i]; bal.add_child(v); main.hud._plek(v, .36, i * .34 + .11, 1, i * .34 + .19); meter.append(v)

func plus(d: float) -> void: p = clampf(p + (d * clampf((1.12 - p) * 1.8, .1, 1.0) if d > 0 else d), .10, 1.0)      # hoe voller, hoe langzamer het nog stijgt
func dempt() -> bool: return kop_op
func koptelefoon() -> void:
	if kop_op: kop_op = false; return
	if kop_t > kop_max: main.hud.tip("Koptelefoon leeg. Alleen vannacht.", 2); return
	kop_t = maxf(kop_t, 0.0); kop_op = true; main.sfx.speel("tik", main.cam.position, -6, .7)
	if not gezegd.has("kop"): gezegd.kop = 1; main.hud.tip("Koptelefoon op. De wereld is even van iemand anders.", 4)
func tick(dt: float, actief: bool) -> void:
	var j = main.jebbe; var F = main.F; var vecht: bool = main.fase == F.GEVECHT; var na: bool = main.fase == F.NA; var zacht: float = .35 if Thuis.D.zacht else 1.0
	if actief:
		buik = minf(1.0, buik + dt * (.0045 if vecht else .002)); blaas = minf(1.0, blaas + dt * (.0055 if vecht else .003))
		plus(dt * ((.0065 if vecht else (.004 if main.fase == F.STEEG else -.010)) + (buik + blaas) * .0022))
		# rust: stilstaan en ademen
		var wil: bool = (Input.is_physical_key_pressed(KEY_C) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK) or main.bot and main.has_meta("adem")) and j.state == j.S.VRIJ and j.wil.move.length() < .2 and not j.wil.blok
		ademt = move_toward(ademt, 1.0 if wil else 0.0, dt * 1.6)
		if ademt > .5: plus(-dt * .075); j.adem = minf(100, j.adem + dt * 10); kramp_w += dt * .5
		if kop_op:
			kop_t += dt; plus(-dt * .050)
			if kop_t > kop_max: kop_op = false; main.hud.tip("De batterij is leeg.", 2)
		_kramp(dt, j, vecht); _nood(j, vecht)
	var golf := _golf(dt, actief); var doel: float = p * .16 + golf * .40
	toon = lerpf(toon, doel * (.45 if kop_op else 1.0) * (1.0 - .35 * ademt), 1 - exp(-dt * 4.0))
	_geluid(dt)
	bal.modulate.a = move_toward(bal.modulate.a, .85 if actief else 0.0, dt * 2)
	for i in 3: meter[i].anchor_right = .36 + .64 * [p, buik, blaas][i]
	main.hud.fx.material.set_shader_parameter("prikkel", clampf(toon * zacht + (.10 * zacht if kramp_t > 0 else 0.0), 0, 1)); main.hud.fx.material.set_shader_parameter("zacht", 1.0 if Thuis.D.zacht else 0.0); main.hud.fx.material.set_shader_parameter("adem", ademt); main.hud.ruis = 0.0

func _kramp(dt: float, j, vecht: bool) -> void:
	kramp_w -= dt * (.35 + buik * 1.1)
	if kramp_t > 0:
		kramp_t -= dt; j.sv[2] += Vector3(-520, 0, 0) * dt; j.sv[3] += Vector3(-420, 0, 0) * dt; j.adem = maxf(0, j.adem - dt * 9)
		if j.state == j.S.VRIJ: j.walk *= pow(.02, dt)
	elif kramp_w < 0 and j.state == j.S.VRIJ and buik > .30:
		kramp_t = lerpf(.7, 1.5, buik); kramp_w = randf_range(14, 24); plus(.035); main.sfx.speel("gerommel%d" % (randi() % 2), j.buik(), 5)
		if not gezegd.has("kramp"): gezegd.kramp = 1; main.hud.tip("Kramp. Je buik trekt je krom. Houd C ingedrukt om te ademen.", 5)
func _nood(j, vecht: bool) -> void:
	if j.state == j.S.DOET: return
	if blaas >= 1.0:
		blaas = .12; nat = 1.0; plus(.07); main.sfx.speel("plas", j.buik(), -4); main.stats["ongeluk"] = main.stats.get("ongeluk", 0) + 1; j.adem = minf(100, j.adem + 25)
		main.hud.zeg("", "Het loopt warm langs je been. Je kunt het niet meer ophouden.", 3.5); _lach("Hij pist in zijn broek! HIJ PIST IN ZIJN BROEK!")
	elif buik >= 1.0:
		buik = .15; plus(-.05); main.sfx.speel("poep", j.buik(), 0); j.luiers = mini(4, j.luiers + 1); main.stats["ongeluk"] = main.stats.get("ongeluk", 0) + 1
		main.hud.zeg("", "Je darmen beslissen. Niet jij.", 3.5); _lach("Wat ruik ik- oh nee. Oh NEE.")
		for v in main.hier(): v.denk_t = 2.5; v.plan = "cirkel"
	if nat > 0:
		for m in j.huid_m: m.set_shader_parameter("nat", nat)
func _lach(t: String) -> void:
	var v = main.hier().filter(func(q): return main.actief(q))
	if v.size() > 0: get_tree().create_timer(1.6).timeout.connect(func(): if is_instance_valid(v[0]): main.hud.zeg(v[0].naam, t, 2.6))

func _golf(dt: float, actief: bool) -> float:
	## 0..1: hoe hard het nu binnenkomt
	golf_w -= dt
	if main.arm.bezig() and golf_t >= 0: golf_t = maxf(golf_t, GOLF - .6)
	if golf_t >= 0:
		golf_t += dt * (2.0 if ademt > .5 or kop_op else 1.0)
		if golf_t >= GOLF: golf_t = -1.0; golf_w = PAUZE * randf_range(.85, 1.3); p = minf(p, .42)      # het zakt vanzelf
		else: return smoothstep(0.0, .7, golf_t) * (1.0 - smoothstep(GOLF - 1.8, GOLF, golf_t))
	elif actief and not main.arm.bezig() and golf_w < 0 and p > .60 and main.xr_t < 0: golf_t = 0.0
	return 0.0
func _geluid(dt: float) -> void:
	var s = main.sfx; var stil: float = 1.0 - .8 * ademt; var binnen: bool = main.fase in [main.F.THUIS, main.F.PROLOOG]
	s.zet("fluister", clampf((toon - .35) * 1.1, 0, .75) * stil, dt, 1.5); s.zet("druk", clampf((toon - .25) * .9, 0, .7) * stil, dt, 1.5)
	s.zet("koelkast", (.10 + toon * .5) if binnen else 0.0, dt); s.zet("klok", (.10 + toon * .45) if binnen else 0.0, dt)
	s.prikkel(toon * (.6 if Thuis.D.zacht else 1.0), kop_op)
	if toon > .55 and randf() < dt * .10 and not Thuis.D.zacht: s.piep(.05)
