extends Node
## Een fiets stelen: iemand van zijn fiets trappen of hem gewoon laten afstappen, en er zelf op wegrijden.
const Stem := preload("res://scripts/nl_stem.gd"); const Mens := preload("res://scripts/nl_mens.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd"); const Fighter := preload("res://scripts/fighter.gd"); const Fiets := preload("res://scripts/nl_fiets.gd")
var g; var spel; var rit = null; var stuur := Callable(); var trap_t := -1.0; var trap_w = null; var klok := 0.0
func start(m, s) -> void: g = m; spel = s; name = "fiets"
func jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func fietser(d := 2.1):
	var b = null
	for w in g.buurt.fietsers: if w.c.distance_to(jp()) < d and w.v < 7.5: d = w.c.distance_to(jp()); b = w
	return b
func wrak():
	var b = null; var d := 1.7
	for k in g.buurt.wrakken:
		var a := Vector2(k.P[4].x, k.P[4].z).distance_to(jp()); if a < d and k.rest > .3 and k.fiets: d = a; b = k
	if b: for s in g.buurt.slacht: if s.p.distance_to(jp()) < d - .1: return null      # je staat dichter bij het slachtoffer
	return b
func wat() -> Array:
	if rit: return ["fd_af", "W  trappen     S  remmen     A D  sturen     E  afstappen"]
	if g.verkeer.rijdt or g.jebbe.state != Fighter.S.VRIJ: return []
	if fietser(): return ["fd_trap", "E   van de fiets trappen          G   fiets laten afgeven"]
	var k = wrak()
	if k: return ["fd_pak", "E   op de fiets stappen"] if k.krom < .4 else ["", "Het voorwiel is een acht. Hier fiets je niet meer op."]
	return []
func doe(k: String) -> void:
	match k:
		"fd_af": afstappen()
		"fd_trap": trap()
		"fd_pak": var w = wrak(); if w: opstappen(w)
func menu(l: Array) -> void:
	var w = fietser(3.2)
	if w and rit == null: l.append(["%s: \"Afstappen. Nu.\"" % spel.Kar.L[g.karakter].naam, afgeven.bind(w)])
func trap() -> void:
	var w = fietser(2.4); if w == null: return
	var ri: Vector2 = (w.c - jp()).normalized(); g.jebbe.draai(Vector3(ri.x, 0, ri.y), 1.0); g.roof.s = null; g.jebbe._start("schop"); trap_w = w; trap_t = .19
func _raak() -> void:
	var w = trap_w; trap_w = null
	if w == null or not w in g.buurt.fietsers or w.c.distance_to(jp()) > 3.0: g.sfx.speel("zwiep0", g.jebbe.position, -4); return
	var ri: Vector2 = (w.c - jp()).normalized(); g.spel.praatjes.zag("fiets", w.c, w.x.mens.naam); var s = g.buurt.omver(w, null, Vector3(ri.x, .25, ri.y) * 2.6); s.bestuurder = true; s.set_meta("straat", true); g.sfx.speel("dreun1", s.position + Vector3(0, .9, 0), 3, .8); g.sfx.speel("metaal", s.position, 0); g.buurt.geweld(s.p); g.rijder.schud = .3; g.rijder.zeg("De fiets ligt er. De eigenaar ook.\nWat je nu met hem of haar doet, is aan jou.", 4.0)
func afgeven(w) -> void:
	## zonder een klap: hij stapt af en rent weg
	if not w in g.buurt.fietsers: return
	g.net.mensen.neem(w)
	var m = w.x.mens; var n: String = m.naam; var ja = m.mi.get_instance_shader_parameter("jas"); var br = m.mi.get_instance_shader_parameter("broek"); var c: Vector2 = w.c; var L = g.buurt._maak_loper(n, w.id, ""); L.p = c + Vector2(-w.fwd.y, w.fwd.x) * .6; L.dir = w.fwd; L.mens.mi.set_instance_shader_parameter("jas", ja); L.mens.mi.set_instance_shader_parameter("broek", br); L.n.set_meta("kleding", [Color(ja.x, ja.y, ja.z), ja.w, Color(br.x, br.y, br.z)]); L.h = Wereld.hoogte(Vector3(L.p.x, 0, L.p.y)); L.n.position = Vector3(L.p.x, L.h, L.p.y)
	var k := Vector2i(roundi(L.p.x / 60.0), roundi(L.p.y / 120.0)); L.k = k; L.punten = PackedVector2Array([L.p, L.p + w.fwd * 12.0]); L.i = 1; g.buurt.lopers.append(L); spel.geweld._vlucht(L); Stem.speel("fiets_" + n, L.n, 1.5, 0.0)
	var x = w.x; m.get_parent().remove_child(m); m.queue_free(); x.mens = null; var kr := Slacht.Wrak.new(); g.buurt.add_child(kr); x.get_parent().remove_child(x); kr.add_child(x); x.lamp.visible = false; x.telnode.visible = false; kr.maak(x, Transform3D(Basis(Vector3.UP, atan2(-w.fwd.x, -w.fwd.y)), x.position), Vector3(-w.fwd.y, 0, w.fwd.x) * .3, g.verkeer, g.sfx); g.buurt.wrakken.append(kr); w.tik.stop(); g.buurt.fietsers.erase(w); g.rijder.zeg("%s laat de fiets vallen en rent weg." % n.capitalize(), 3.0)
func opstappen(k) -> void:
	g.net.mensen.pak_wrak(k); var x = k.fiets; var j = g.jebbe; var ri: Vector3 = k.P[0] - k.P[1]; var v := Vector2(ri.x, ri.z).normalized(); if v.length() < .5: v = Vector2(-sin(j.yaw), -cos(j.yaw))
	var p := Vector2((k.P[0].x + k.P[1].x) * .5, (k.P[0].z + k.P[1].z) * .5); k.remove_child(x); g.buurt.wrakken.erase(k); k.queue_free(); g.buurt.add_child(x); x.transform = Transform3D(); x._w[0].scale = Vector3.ONE; x._w[1].scale = Vector3.ONE; x._w[0].rotation = Vector3.ZERO; x._w[1].rotation = Vector3.ZERO
	if x.mens and is_instance_valid(x.mens) and x.mens.get_parent() == x: x.mens.queue_free()
	var m := Mens.new(); x.add_child(m); x.mens = m; m.maak(g.karakter, Color(.2, .2, .2), 0.0, Color.WHITE); m.greep(true); x._zad(); x.delen[1].position = Fiets.TRAP + x._been() * ((x.zadel_y - Fiets.TRAP.y) / x._been().y); x.telefoon = 0.0; x.wijs = [0.0, 0.0]; x.kijk = 0.0; x.knik = 0.0
	rit = {"x": x, "p": p, "f": v, "v": 0.0, "st": 0.0, "leun": 0.0, "zit": 0.0, "h": Wereld.hoogte(Vector3(p.x, 0, p.y))}; j.wil.move = Vector3.ZERO; j.clip = {}; j.zet(Fighter.S.DOET); j.speel("houdt"); j.visible = false; g.cy = atan2(-v.x, -v.y); g.sfx.speel("metaal", j.position, -8, 1.3)
func afstappen(val := false, klap := Vector2.ZERO) -> void:
	if rit == null: return
	var r = rit; rit = null; var x = r.x; var j = g.jebbe; var z := Vector2(-r.f.y, r.f.x); var p: Vector3 = g.wereld.duw_uit(Vector3(r.p.x - z.x * .55, 0, r.p.y - z.y * .55), .3); j.position = Vector3(p.x, j.position.y, p.z); g.vorig_p = Vector3.INF; j.yaw = atan2(-r.f.x, -r.f.y); j.visible = true; j.clip = {}; j.clip_name = ""; j.zet(Fighter.S.VRIJ)
	var m = x.mens; x.remove_child(m); m.queue_free(); x.mens = null; var kr := Slacht.Wrak.new(); g.buurt.add_child(kr); x.get_parent().remove_child(x); kr.add_child(x); x.lamp.visible = false; kr.maak(x, Transform3D(Basis(Vector3.UP, atan2(-r.f.x, -r.f.y)), Vector3(r.p.x, r.h, r.p.y)), Vector3(r.f.x * r.v, 0, r.f.y * r.v) * (.5 if val else .3) + Vector3(z.x, 0, z.y) * .4, g.verkeer, g.sfx); g.buurt.wrakken.append(kr)
	if val: j.stijf_kans = 0.0; j.val(Vector3(r.f.x * r.v * .6 + klap.x, 1.2, r.f.y * r.v * .6 + klap.y).limit_length(5.0), Vector3(-r.f.x, 0, -r.f.y)); g.lig_t = 2.2; g.sfx.speel("crash" if r.v > 5.0 else "blik", j.position, -6); g.rijder.schud = .5
func na(dt: float) -> void:
	klok += dt
	if trap_t > 0.0: trap_t -= dt; if trap_t <= 0.0: _raak()
	if rit: _rijd(dt)
func _rijd(dt: float) -> void:
	var r = rit; var x = r.x; var j = g.jebbe
	if j.ligt() or spel.film.bezig or g.verkeer.rijdt or not is_instance_valid(x): j.visible = true; afstappen(); return
	var in_ := Vector2.ZERO      # x = sturen, y = trappen
	if stuur.is_valid(): in_ = stuur.call()
	elif not g.net.paneel.visible and not g.menu.open_: in_ = Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)))
	var top := 8.2 if Input.is_physical_key_pressed(KEY_SHIFT) else 6.2; if g.karakter == "juan": top *= .85
	if in_.y > 0.0: r.v += (top - r.v) * dt * .55
	elif in_.y < 0.0: r.v = maxf(-1.0, r.v - dt * (5.0 if r.v > .1 else 1.0))
	else: r.v = move_toward(r.v, 0.0, dt * (.25 + r.v * .05))
	r.st = lerpf(r.st, in_.x * lerpf(.75, .16, clampf(r.v / 7.0, 0, 1)), 1 - exp(-dt * 5.0)); var gw: float = r.v * tan(r.st) / 1.12; r.f = (r.f as Vector2).rotated(gw * dt).normalized(); r.leun = lerpf(r.leun, atan(r.v * gw / 9.81), 1 - exp(-dt * 6.0)); var wil: Vector2 = r.p + r.f * r.v * dt; var np: Vector3 = g.wereld.duw_uit(Vector3(wil.x, 0, wil.y), .30); var n2 := Vector2(np.x, np.z); var tegen := n2.distance_to(wil)
	if tegen > .004:
		var n := (n2 - wil).normalized(); var hard: float = -n.dot(r.f) * r.v
		if hard > 3.4: r.p = n2; afstappen(true, n * 1.5); g.rijder.zeg("De fiets stopt. Jij niet.", 2.5); return
		r.v *= exp(-dt * 6.0) if hard > .3 else 1.0
	for w in g.buurt.lopers:      # iemand omver rijden
		if w.p.distance_to(n2 + r.f * .5) < .45 and r.v > 2.5 and not spel.geweld._speler(w): var s = g.buurt.omver(w, null, Vector3(r.f.x, .2, r.f.y) * r.v * .7); s.bestuurder = true; s.set_meta("straat", true); r.p = n2; afstappen(true); return
	r.p = n2; r.h = lerpf(r.h, Wereld.hoogte(np), 1 - exp(-dt * 14.0)); r.zit = move_toward(r.zit, 1.0 if r.v > .7 else 0.0, dt * 2.6)
	x.klok += dt; x.wiel += r.v * dt / .34; if in_.y > 0.0 and r.v > .2: x.trap += r.v * dt / .34 / 2.6
	x.werk = 1.35 if in_.y > 0.0 else .35; x.stuur = -r.st * 1.08; x.hel = -r.leun; x.zit = smoothstep(0, 1, r.zit); x.position = Vector3(r.p.x, r.h, r.p.y); x.rotation = Vector3.ZERO; x.zet(true); x.mens.afstand(3.0); x.mens.ogen(dt); x.rotation = Vector3(0, atan2(-r.f.x, -r.f.y), x.hel); x.lamp.visible = g.wereld.avond > .05
	j.visible = false; j.position = Vector3(r.p.x, j.position.y, r.p.y); j.yaw = atan2(-r.f.x, -r.f.y); j.walk = Vector3.ZERO; j.last_v = Vector3(r.f.x, 0, r.f.y) * r.v; if absf(r.v) > .5: g.cy = lerp_angle(g.cy, j.yaw, 1 - exp(-dt * 1.6))
