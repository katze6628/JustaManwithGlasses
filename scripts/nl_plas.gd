extends Control
## Zelf plassen (P ingedrukt houden). Je mikt met de muis: omlaag is vlak voor je, recht vooruit is ver. Straal raakt grond, muur, auto of mens.
const Vies := preload("res://scripts/nl_vies.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const Fighter := preload("res://scripts/fighter.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
const LEEG := 11.0; const VOL := 35.0; const BEGIN := .55      # seconden om leeg en weer vol te raken; even friemelen voordat het komt
class Straal:
	var n: MeshInstance3D; var t := 0.0; var aan := false; var ver := 1.2; var gehoord := -9.0; var plas = null; var plek := Vector3.INF; var nat := {}; var klank: AudioStreamPlayer3D; var spat := 0.0
var g; var spel; var vast := Callable(); var bezig := false; var blaas := 1.0; var klok := 0.0; var stuur_t := 0.0; var stralen := {}
func start(m, s) -> void: g = m; spel = s; mouse_filter = MOUSE_FILTER_IGNORE
func druk() -> void:
	if bezig or spel.film.bezig or spel.kaart.groot or spel.scheet.pers >= 0.0: return
	if g.verkeer.rijdt or g.rijder.mee:
		if blaas < .12: g.rijder.zeg("Er komt niks meer. Even wachten.", 2.0); return
		auto_t = 0.0; g.sfx.speel("scheur", g.jebbe.position + Vector3(0, .8, 0), -16, 1.8); return
	if g.jebbe.state != Fighter.S.VRIJ or g.roof and g.roof.bezig: return
	if blaas < .12: g.rijder.zeg("Er komt niks meer. Even wachten.", 2.0); return
	bezig = true; var j = g.jebbe; j.wil.move = Vector3.ZERO; j.clip = {}; j.zet(Fighter.S.DOET); j.speel("plast"); stuur_t = 0.0
var auto_t := -1.0
func _in_auto(dt: float) -> void:
	## gewoon op de stoel. Warm, en daarna niet meer
	var in_: bool = vast.call() if vast.is_valid() else Input.is_physical_key_pressed(KEY_P); var w = g.rijder.auto if g.rijder.auto else g.rijder.mee
	if w == null: auto_t = -1.0; return
	var was := auto_t; auto_t += dt; blaas = maxf(0.0, blaas - dt / LEEG)
	if int(was / .55) != int(auto_t / .55): g.sfx.speel("plas", Vector3(w.pos.x, .7, w.pos.y), -9, randf_range(.8, 1.0))
	if was < .6 and auto_t >= .6: g.rijder.zeg("Ah. Warm.", 2.0)
	if was < 3.0 and auto_t >= 3.0: g.rijder.zeg("Het loopt langs je kuit naar het gaspedaal.", 3.0)
	if not in_ or blaas <= 0.0:
		var veel := auto_t > 2.0; auto_t = -1.0; w.set_meta("nat", true); g.rijder.zeg("De stoel is nat. Jij ook. Niemand hoeft dit te weten." if veel else "Je hield het net op tijd in. Bijna.", 4.0); if veel: spel.meld("plas", {"auto": true, "nid": w.net_id})
func klaar() -> void:
	if not bezig: return
	bezig = false; var j = g.jebbe
	if j.clip_name == "plast" and j.state == Fighter.S.DOET: j.clip = {}; j.clip_name = ""; j.zet(Fighter.S.VRIJ)
	spel.meld("plas", {"aan": false})
func _ver() -> float: return clampf(remap(g.cp, -.75, .12, .45, 2.3), .45, 2.3) * lerpf(.55, 1.0, smoothstep(0.0, .22, blaas))      # op het laatst zakt de druk weg
func na(dt: float) -> void:
	klok += dt; position = Vector2.ZERO; size = get_viewport_rect().size
	if bezig:
		var in_: bool = vast.call() if vast.is_valid() else Input.is_physical_key_pressed(KEY_P)
		var j = g.jebbe; blaas = maxf(0.0, blaas - dt / LEEG); stuur_t -= dt
		if j.state == Fighter.S.DOET: j.yaw = lerp_angle(j.yaw, g.cy, 1 - exp(-dt * 7.0)); j.rotation.y = j.yaw
		if not in_ or blaas <= 0.0 or spel.film.bezig or g.verkeer.rijdt or j.ligt() or j.clip_name != "plast": klaar()
		elif stuur_t <= 0.0: stuur_t = .2; spel.meld("plas", {"aan": true, "ver": _ver()})
	elif auto_t >= 0.0: _in_auto(dt)
	else: blaas = minf(1.0, blaas + dt / VOL)
	for id in stralen.keys(): _straal(id, stralen[id], dt)
	queue_redraw()
func _draw() -> void:
	if not bezig and auto_t < 0.0: return
	var b := 200.0; var p := Vector2(size.x * .5 - b * .5, size.y - 150); draw_style_box(O_.vlak(Color(0, 0, 0, .6), 7), Rect2(p - Vector2(5, 5), Vector2(b + 10, 22))); draw_rect(Rect2(p, Vector2(b * blaas, 12)), Color(.88, .74, .22)); draw_string(O_.letter(true), p + Vector2(0, -14), "Blaas", HORIZONTAL_ALIGNMENT_CENTER, b, 17, O_.WIT)
# ------------------------------------------------------------------ bij iedereen hetzelfde
func gebeurt(d: Dictionary, wie: int) -> void:
	if d.has("auto"):      # wie erbij in de auto zit, ruikt het
		var s = g.net.spelers.get(wie); var mijn_w = g.rijder.auto if g.rijder.auto else g.rijder.mee
		if s and mijn_w and (s.auto == mijn_w or s.mee == mijn_w): g.rijder.zeg("%s heeft in de auto gepist. Het komt jouw kant op." % s.naam, 4.0); Stem.speel("film_%s_ruik" % g.karakter, g.jebbe, 1.2)
		return
	if not stralen.has(wie):
		if not bool(d.get("aan", false)): return
		var s := Straal.new(); s.n = spel.overal.buisstraal(Vies.PIS, Vies.PIS, .0046, .8, .16, .25, 34.0, .06); s.klank = AudioStreamPlayer3D.new(); s.klank.stream = g.sfx.st["plas"]; s.klank.bus = "Omgeving"; s.klank.unit_size = 3.0; s.klank.max_distance = 30.0; spel.overal.add_child(s.klank); stralen[wie] = s
	var q: Straal = stralen[wie]; var aan: bool = bool(d.get("aan", false)); var v := float(d.get("ver", 1.2)); q.gehoord = klok; q.ver = clampf(v if is_finite(v) else 1.2, .3, 2.5)
	if aan and not q.aan: q.t = 0.0; q.nat = {}; q.plas = null
	q.aan = aan
func _straal(id: int, s: Straal, dt: float) -> void:
	var ik_: bool = id == spel.ik(); var sp = null if ik_ else g.net.spelers.get(id)
	if not ik_ and (sp == null or klok - s.gehoord > 1.5): s.aan = false
	s.t += dt; var loopt: bool = s.aan and s.t > BEGIN
	if loopt:
		var bs: Basis; var heup: Vector3
		if ik_: bs = g.jebbe.global_basis; heup = g.houder.global_position + g.jebbe.jp[0]
		else: bs = sp.lijf.n.global_basis; heup = sp.lijf.n.global_transform * (sp.lijf.mens.loc[0] * sp.lijf.mens.maat)
		var van: Vector3 = heup + bs * Vector3(0, -.04, -.20); var r := Vector2(-bs.z.x, -bs.z.z).normalized(); var sl := Vector2(-r.y, r.x) * sin(klok * 5.0) * .02; var bot := _raakt(van, r, s.ver, ik_, sp); var p: Vector2 = Vector2(van.x, van.z) + r * float(bot.ver) + sl; var duur: float = lerpf(.30, .52, clampf(s.ver / 2.3, 0, 1)); var naar := Vector3(p.x, bot.y, p.y); var deel: float = bot.ver / s.ver; var tijd: float = duur * maxf(deel, .25); Vies.stuur(s.n, van, naar, tijd); _nat(s, naar, bot, dt, id, ik_)
		s.klank.global_position = naar
		if not s.klank.playing: s.klank.volume_db = -2.0; s.klank.pitch_scale = randf_range(.95, 1.05); s.klank.play()
	elif s.klank.playing: s.klank.volume_db -= dt * 60.0; if s.klank.volume_db < -40.0: s.klank.stop()
	Vies.stroom(s.n, dt)
	if not s.aan and not s.n.visible and not s.klank.playing: s.n.queue_free(); s.klank.queue_free(); stralen.erase(id)
func _raakt(van: Vector3, r: Vector2, ver: float, ik_: bool, sp) -> Dictionary:
	## eerste wat in de weg staat: een mens, een muur of auto, anders de grond
	var o := Vector2(van.x, van.z); var gr: float = g.wereld.hoogte(Vector3(o.x + r.x * ver, 0, o.y + r.y * ver)); var uit := {"soort": "grond", "ver": ver, "y": gr + .02}; var eigen = null if ik_ else sp.lijf; var l := []
	for w in g.buurt.lopers: if w != eigen and w.n.visible and w.p.distance_to(o) < 3.0: l.append([w.p, w, w.h])
	if spel.aanwezig: for q in [[spel.klant, spel.klant_n], [spel.gast, "truus"], [spel.ruby, "ruby"], [spel.knecht, "juan"], [spel.bezoek, "jebbe"]]: if q[0].visible and Vector2(q[0].position.x, q[0].position.z).distance_to(o) < 3.0: l.append([Vector2(q[0].position.x, q[0].position.z), q, 0.0])
	if not ik_ and not g.verkeer.rijdt: l.append([Vector2(g.jebbe.position.x, g.jebbe.position.z), "ik", 0.0])
	for q in l:
		var d: Vector2 = q[0] - o; var a := d.dot(r)
		if a > .10 and a - .14 < uit.ver and absf(d.dot(Vector2(-r.y, r.x))) < .26: var v := maxf(.12, a - .14); uit = {"soort": "mens", "wie": q[1], "ver": v, "y": lerpf(van.y, gr, pow(v / ver, 1.7)) + float(q[2])}
	var x := .15
	while x < uit.ver:
		var p := Vector3(o.x + r.x * x, 0, o.y + r.y * x); var u: Vector3 = g.wereld.duw_stil(p, .03)
		if Vector2(u.x - p.x, u.z - p.z).length() > .002: var y: float = lerpf(van.y, gr, pow(x / ver, 1.7)); uit = {"soort": "muur", "ver": x, "y": y, "n": Vector3(u.x - p.x, 0, u.z - p.z).normalized(), "gr": gr}; break
		x += .06
	return uit
func _nat(s: Straal, p: Vector3, bot: Dictionary, dt: float, _id: int, ik_: bool) -> void:
	s.spat -= dt
	if s.spat <= 0.0: s.spat = .16; spel.overal.spat(p, Vies.PIS, 5, .8, .0035)
	match bot.soort:
		"grond": _plas(s, p, Vector3.UP, dt * .10, .55)
		"muur":
			if absf(bot.n.x) > .9 or absf(bot.n.z) > .9: _plas(s, Vector3(p.x, p.y, p.z) + bot.n * .03, bot.n, dt * .07, .20)
			if randf() < dt * 6.0: spel.overal.spat(Vector3(p.x, bot.gr + .05, p.z) + bot.n * .1, Vies.PIS, 3, .5, .003)
		"mens": _mens(s, bot.wie, p, dt, ik_, _id)
func _plas(s: Straal, p: Vector3, n: Vector3, d: float, mx: float) -> void:
	## dezelfde plas groeit zolang je op dezelfde plek mikt, anders begint er een nieuwe
	if s.plas == null or not is_instance_valid(s.plas) or s.plek.distance_to(p) > .28: s.plas = spel.overal.plas(p, Vies.PIS, n); s.plek = p; spel.scheet.straks.append([75.0, Vies._op.bind(s.plas.get_instance_id())])
	Vies.groei(s.plas, d, mx)
func _mens(s: Straal, w, p: Vector3, dt: float, ik_: bool, _id := 1) -> void:
	var k = w if w is String else (w[1] if w is Array else w.id); var was: float = s.nat.get(k, 0.0); var nu := was + dt; s.nat[k] = nu; _plas(s, Vector3(p.x, g.wereld.hoogte(p) + .02, p.z), Vector3.UP, dt * .07, .45)
	if w is String:
		if was < .3 and nu >= .3: g.rijder.zeg("Je wordt ondergepist. Doe een stap opzij, of piest terug.", 3.0)
		return
	if w is Array:      # vaste mensen in De Uitbuiter en bij Ruby
		var f = w[0]
		if was < .9 and nu >= .9: _praatje(_id, ik_)
		if was == 0.0: f.schrik = 1.0; spel.scheet.straks.append([2.2, _kalm.bind(f)]); spel.scheet._straks(.3, f, "film_%s_%s" % [w[1], {"ruby": "stink", "juan": "ruik", "jebbe": "ruik"}.get(w[1], "nat")])
		return
	if ik_: g.net.mensen.neem(w)
	w.deel["schrik"] = 1.0
	if was < .9 and nu >= .9: _praatje(_id, ik_)
	if ik_ and was < .35 and nu >= .35: spel.praatjes.zag("plas", w.p, w.mens.naam)
	if was < .35 and nu >= .35: spel.film._natmaken(w); spel.scheet._straks(.05, w.n, "film_%s_nat" % w.mens.naam)
	if was < 1.3 and nu >= 1.3 and not w.deel.has("spring") and not w.deel.has("ziek"): spel.scheet._vlucht(w, Vector2(p.x, p.z), 2)
var praat_t := {}; var laatste := {}
func _praatje(id: int, ik_: bool) -> void:
	## Juan en Jebbe hebben er zelf ook iets over te zeggen
	if klok - praat_t.get(id, -99.0) < 7.0: return
	var sp = null if ik_ else g.net.spelers.get(id)
	if not ik_ and sp == null: return
	praat_t[id] = klok; var k: String = g.karakter if ik_ else sp.kar; var i: int = (int(laatste.get(id, randi() % 7)) + 1 + randi() % 6) % 7; laatste[id] = i; Stem.speel("film_%s_pis%d" % [k, i], g.jebbe if ik_ else sp.lijf.n, 1.6); g.rijder.zeg("%s: \"%s\"" % [k.capitalize(), Stem.FILM[k]["pis%d" % i]], 4.0)
func _kalm(f) -> void: f.schrik = 0.0
