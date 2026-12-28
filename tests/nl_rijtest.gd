extends SceneTree
## Proefritten met een duidelijke uitkomst per onderdeel: GOED of FOUT. ALLEEN=automaat,palen,boom,auto,mens,fiets,deur,ruit,knipper,muur
var g; var f := 0; var V; var a; var inv := [0.0, 0.0, false]; var fout := 0; var n := 0; const DT := 1.0 / 60
func _initialize() -> void: seed(11); g = load(OS.get_environment("SCENE") if OS.has_environment("SCENE") else "res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return inv
func zeg(ok: bool, wat: String) -> void: n += 1; fout += 0 if ok else 1; print("GOED  " if ok else "FOUT  ", wat)
func auto_op(p: Vector2, d: Vector2, v: float, t := 0) -> void:
	if g.rijder.auto: g.rijder.auto.vel = Vector2.ZERO; g.rijder.uitstappen()
	for w in V.wagens.duplicate(): V._weg(w)
	g.wereld.tik(Vector3(p.x, 0, p.y), true); a = nieuw(p, d, t); start(a, v)
func nieuw(p: Vector2, d: Vector2, t := 0) -> Variant: return V.uit_parkeervak({"p": Vector3(p.x, 0, p.y), "yaw": atan2(-d.x, -d.y), "t": t, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()})
func start(w, v: float) -> void:
	g.jebbe.position = Vector3(w.pos.x, 0, w.pos.y); g.rijder.instappen(w); g.rijder.start_t = -1.0; g.rijder.opnieuw = false; w.draait = true; w.om_e = 200.0; w.vel = w.fwd * v; w.v = v; w.a_v = v; w.om_w = v / w.M.R; w.bak = 1 if v < 5 else (3 if v < 20 else 5); w.naar = w.bak
func sim(s: float, elk := Callable(), dt := DT) -> void:
	for i in int(s / dt):
		g.roof.voor(dt); g.rijder.voor(dt); if not V.rijdt: g.jebbe.tick(dt); g._geen_sprong(dt)
		g.wereld.tik(g.jebbe.position); V.tik(dt); g.buurt.tik(dt); g.rijder.na(dt); g.roof.na(dt)
		_bewaak(dt)
		if elk.is_valid(): elk.call()
var vorige := {}; var sprongen := 0
func _bewaak(dt: float) -> void:
	var nu := {}
	for w in V.wagens:
		var m: Vector2 = w.midden(); nu[w.id] = m
		if not verplaatst and vorige.has(w.id) and m.distance_to(vorige[w.id]) > 1.0 + 70.0 * dt: sprongen += 1; if sprongen < 6: print("SPRONG  auto %d (los %s) van %s naar %s" % [w.id, w.los, vorige[w.id], m])
	vorige = nu; verplaatst = false
var verplaatst := false
func heel(w) -> String:
	if not w in V.wagens: return "uit de lijst"
	if not is_instance_valid(w.n) or not w.romp.is_visible_in_tree(): return "onzichtbaar"
	if not w.pos.is_finite() or not w.n.global_position.is_finite(): return "NaN"
	if w.zacht: for q in w.zacht.D: if not q.is_finite() or q.length() > 1.0: return "vorm"
	return ""
func aan(s: String) -> bool: var e := OS.get_environment("ALLEEN"); return e == "" or s in e.split(",")
func ruim() -> void:
	for s in g.buurt.slacht: s.queue_free()
	g.buurt.slacht.clear()
	for k in g.buurt.wrakken: k.queue_free()
	g.buurt.wrakken.clear(); for w in g.buurt.fietsers.duplicate() + g.buurt.lopers.duplicate(): g.buurt._weg(w)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	V = g.verkeer; g.gepauzeerd = true; g.rijder.invoer = _inv; V.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; ruim()
	if aan("automaat"): automaat()
	if aan("palen"): palen()
	if aan("boom"): boom()
	if aan("muur"): muur()
	if aan("auto"): autos()
	if aan("verkeer"): verkeer()
	if aan("mens"): mens()
	if aan("fiets"): fiets()
	if aan("ruit"): ruit()
	if aan("deur"): deur()
	if aan("knipper"): knipper()
	zeg(sprongen == 0, "geen enkele auto is ergens gesprongen (%d keer)" % sprongen)
	print("KLAAR  %d onderdelen, %d fout" % [n, fout]); return true
func automaat() -> void:
	g.rijder.bakstand = 0
	for t in [0, 1, 2, 3, 4, 0]:
		auto_op(Vector2(272, 61.6), Vector2(1, 0), 0.0, t); g.rijder.start_t = -1.0; inv = [0.0, 1.0, false]; var st := {"rood": 0.0, "mx": 0.0, "wissels": 0, "bak": 1, "t100": 0.0, "t": 0.0, "log": ""}
		sim(26.0, func():
			st.t += DT; st.rood = st.rood + DT if a.toeren > (6000 if a.t != 2 else 4320) else 0.0; st.mx = maxf(st.mx, st.rood)
			if a.naar != st.bak: st.wissels += 1; st.log += " %d@%d" % [a.naar, a.v * 3.6]; st.bak = a.naar
			if st.t100 == 0.0 and a.v > 27.8: st.t100 = st.t
			if a.pos.x > 330: verplaatst = true; a.pos.x -= 55; a.pos.y = 61.6; a.fwd = Vector2(1, 0); a.vel = Vector2(a.vel.x, 0); a.gw = 0; V.botsen._na(a); terug())
		zeg(a.naar >= 4 and st.mx < .05 and st.wissels <= 7, "automaat model %d vol gas: versnelling %d, %d km/u, 0-100 in %.1f s, langst in rood %.2f s, wissels:%s  %s" % [t, a.bak, a.v * 3.6, st.t100, st.mx, st.log, [a.draait, a.pos, a.fwd, a.klap, a.toeren, a.motor]])
	auto_op(Vector2(272, 61.6), Vector2(1, 0), 14.0); inv = [0.0, .0, false]; a.bak = 4; a.naar = 4; var h := {"w": 0, "b": 4}
	sim(12.0, func():
		inv[1] = .33 if a.v < 14.0 else .18
		if a.naar != h.b: h.w += 1; h.b = a.naar
		if a.pos.x > 330: verplaatst = true; a.pos.x -= 55; V.botsen._na(a); terug())
	zeg(h.w <= 3, "rustig 50 rijden: %d keer geschakeld in 12 s (niet jagen)" % h.w)
func terug() -> void: for i in 4: a.wp[i] = V._wielpunt(a, i)
func route(ks: Array) -> Array:
	## een paal of boom met een vrije aanloop van 6 m, zonder heg, geparkeerde auto of muur ervoor
	for q in ks:
		var c := Vector2(q.get_center().x, q.get_center().z)
		for e in [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)]:
			var baan := {"c": c - e * 5.0, "f": e, "r": Vector2(-e.y, e.x), "l": 4.6, "b": 1.5}; var vrij := true
			for x in g.wereld._dozen(Vector3(c.x, .5, c.y)) + g.wereld._dozen(Vector3(baan.c.x, .5, baan.c.y)):
				if x != q and x.end.y > .28 and not V.botsen.raak(baan, {"c": Vector2(x.get_center().x, x.get_center().z), "f": Vector2(1, 0), "r": Vector2(0, 1), "l": x.size.x * .5, "b": x.size.z * .5}).is_empty(): vrij = false; break
			if vrij: return [q, e]
	return []
func vrij(c: Vector2) -> Vector2:
	for e in [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]:
		var baan := {"c": c - e * 3.0, "f": e, "r": Vector2(-e.y, e.x), "l": 5.5, "b": 1.8}; var ok := true
		for x in g.wereld._dozen(Vector3(c.x, .5, c.y)) + g.wereld._dozen(Vector3(baan.c.x, .5, baan.c.y)): if x.end.y > .28 and not V.botsen.raak(baan, {"c": Vector2(x.get_center().x, x.get_center().z), "f": Vector2(1, 0), "r": Vector2(0, 1), "l": x.size.x * .5, "b": x.size.z * .5}).is_empty(): ok = false; break
		if ok: return e
	return Vector2(1, 0)
func palen() -> void:
	for soort in [[2.7, "bord"], [4.3, "lantaarn"], [8.2, "hoge mast"]]:
		for v in [1.5, 4.0, 9.0, 18.0, 32.0, 45.0]:
			g.wereld.tik(Vector3(0, 0, 33), true); g.wereld.tik(Vector3(300, 0, 61), true); var k = null; var P
			var d := Vector2(0, 1); var ks: Array = g.wereld.palen.keys().filter(func(q): return absf(g.wereld.palen[q].L - soort[0]) < .1); var r_ := route(ks)
			if r_.size(): k = r_[0]; d = r_[1]; P = g.wereld.palen[k]
			if not k: zeg(false, "geen %s gevonden" % soort[1]); continue
			var c := Vector2(k.get_center().x, k.get_center().z); auto_op(c - d * 5.5, d, v); inv = [0.0, .6 if v < 5 else 0.0, false]; var st := {"over": -9.0}; sim(2.6, func(): st.over = maxf(st.over, (a.pos - c).dot(d)))
			var om: bool = P.th > .5; var hoort: bool = v > P.breek * 1.15; var door: bool = not om and st.over > -a.M.L + 1.0
			zeg((om == hoort or absf(v - P.breek) < 2.5) and not door and heel(a) == "", "%s met %d km/u: %s, auto kwam tot %.1f m, nog %d km/u, deuk voor %.2f %s" % [soort[1], v * 3.6, "ligt om in richting %s" % P.ri.snapped(Vector2(.1, .1)) if om else "staat", st.over, a.vel.length() * 3.6, a.kort[0], heel(a)])
			if om: zeg(absf(P.ri.angle_to(d)) < .8 and absf(P.th - PI / 2) < .1, "   valt met de klap mee en blijft liggen (hoek %.2f)" % P.th)
func boom() -> void:
	for v in [8.0, 16.0, 28.0, 42.0]:
		for o in [0.0, .55]:
			g.wereld.tik(Vector3(0, 0, 33), true); var ks := []
			for vk in g.wereld.vakken.values(): for q in vk.d: if absf(q.size.x - .26) < .01 and q.size.y > 2.9 and not g.wereld.palen.has(q): ks.append(q)
			var r_ := route(ks); if r_.is_empty(): zeg(false, "geen boom"); continue
			var c := Vector2(r_[0].get_center().x, r_[0].get_center().z); var d: Vector2 = r_[1]
			auto_op(c - d * 6.0 + Vector2(d.y, -d.x) * o, d, v); inv = [0.0, 1.0, false]; var st := {"over": -9.0}; sim(3.0, func():
				if absf((a.pos - c).dot(Vector2(-a.fwd.y, a.fwd.x))) < a.M.W - .1: st.over = maxf(st.over, (a.pos - c).dot(a.fwd)))
			zeg(st.over < -a.M.L + 1.05 and heel(a) == "", "boom met %d km/u (%.2f m naast het midden), vol gas blijven geven: neus %.2f m om de boom, %s" % [v * 3.6, o, a.M.L + st.over, heel(a)])
func autos() -> void:
	for dt in [1 / 30.0, 1 / 60.0, 1 / 144.0]:
		for v in [3.0, 12.0, 25.0, 40.0, 55.0]:
			auto_op(Vector2(300, 61.6), Vector2(1, 0), v); var b = nieuw(Vector2(312, 61.6 + randf_range(-.8, .8)), Vector2.from_angle(randf() * TAU), randi() % 5); inv = [0.0, 0.0, false]; var st := {"slecht": "", "door": false}; var kant := signf((b.pos - a.pos).dot(a.fwd))
			for keer in 3:
				sim(2.0, func(): if st.slecht == "": st.slecht = heel(a) + heel(b), dt)
				if keer < 2: var d: Vector2 = (b.pos - a.pos).normalized(); verplaatst = true; a.pos = b.pos - d * 7.0; a.fwd = d; a.vel = d * v * .7; a.gw = 0; V.botsen._na(a); for i in 4: a.wp[i] = V._wielpunt(a, i)
			zeg(st.slecht == "", "auto tegen auto %d km/u, drie keer achter elkaar, %d beelden/s: %s" % [v * 3.6, roundi(1 / dt), st.slecht if st.slecht else "beide staan er nog"])
func slacht_op(p: Vector2, naam: String) -> Variant:
	var U = g.buurt; var w = U._maak_loper(naam, 3, "armen"); w.p = p; w.dir = Vector2(0, -1); w.vast = true; U.lopers.append(w); U._houding(w, .016); w.n.position = Vector3(p.x, 0, p.y); return w
func mens() -> void:
	for q in [[4.0, 0.0], [9.0, .5], [14.0, -.5], [22.0, 0.0], [32.0, .4]]:
		ruim(); auto_op(Vector2(300, 61.65), Vector2(1, 0), q[0]); slacht_op(Vector2(309, 61.65 + q[1]), ["daan", "sanne", "mehmet"][randi() % 3]); inv = [0.0, 0.0, false]; sim(6.0); var S = g.buurt.slacht
		zeg(S.size() == 1, "voetganger met %d km/u geraakt: ligt er nog als slachtoffer" % (q[0] * 3.6)); if S.is_empty(): continue
		var s = S[0]; var iss0: int = s.iss
		for v2 in [2.5, 7.0]:
			var d := Vector2(1, 0); var plek: Vector2 = Vector2(s.mens.P[1].x, s.mens.P[1].z); var ri := Vector2(0, 1); auto_op(plek - d * 6.0 - ri * .72, d, v2); inv = [0.0, .45, false]; var st := {"hob": 0.0, "rol": 0.0}; sim(3.2, func(): st.hob = maxf(st.hob, a.hob.max()); st.rol = maxf(st.rol, absf(a.rol) + absf(a.duik)))
			zeg(is_instance_valid(s) and st.hob > .04 and s.over_t.size() > 0 and (a.pos - plek).dot(d) > 0, "   eroverheen met %d km/u: wiel komt %.0f cm omhoog, %d delen geraakt, ISS %d -> %d, %s" % [v2 * 3.6, st.hob * 100, s.over_t.size(), iss0, s.iss, "bloedspoor" if V.spoor_n else "geen spoor"])
		sim(4.0); if q[0] == 14.0: print(s.rapport())
func fiets() -> void:
	var U = g.buurt
	for v in [5.0, 12.0, 25.0]:
		ruim(); auto_op(Vector2(310, 61.65), Vector2(1, 0), v); var w = U.Fietser.new(); w.x = U.Fiets.new(); U.add_child(w.x); w.x.maak("anja", 5); w.v = 1.0; w.fwd = Vector2(0, -1); w.r = Vector2(313.2, 62.1); w.f = w.r + w.fwd * 1.12; w.c = w.f; w.pad = U.baan(Vector2i(5, 0), 0); w.s = 2.0; w.plan = [U.kruising(Vector2i(5, -1), 0, 1)]; U._verder(w); w.tik = AudioStreamPlayer3D.new(); w.x.add_child(w.tik); w.af = 5; w.s = w.pad.L * .4; U.fietsers.append(w); U.aantal_f = 1; inv = [0.0, 0.0, false]; g.jebbe.position = Vector3(318, 0, 40); U._rij_fiets(w, DT); auto_op(w.c - w.fwd * 6.5 + Vector2(-w.fwd.y, w.fwd.x) * .3, w.fwd, v + 1.5); sim(3.0); U.aantal_f = 0; sim(5.0)
		zeg(U.wrakken.size() == 1 and U.slacht.size() == 1, "fietser met %d km/u geraakt: fiets en berijder liggen er" % (v * 3.6)); if U.wrakken.is_empty(): continue
		var k = U.wrakken[0]; var c := Vector2(k.P[0].x + k.P[1].x, k.P[0].z + k.P[1].z) * .5; for s in U.slacht: s.queue_free()
		U.slacht.clear(); var kr: float = k.krom; g.wereld.tik(Vector3(c.x, 0, c.y), true); var d := vrij(c); auto_op(c - d * 6.0 - Vector2(-d.y, d.x) * .72, d, 5.0); inv = [0.0, .4, false]; var st := {"hob": 0.0}; sim(3.0, func(): st.hob = maxf(st.hob, a.hob.max()))
		var binnen: bool = g.wereld.duw_stil(k.P[0], .05).distance_to(k.P[0]) < .02; zeg(is_instance_valid(k) and st.hob > .02 and k.krom >= kr and binnen, "   eroverheen: wiel %.0f cm omhoog, frame verbogen %.2f -> %.2f, niet in een muur %s" % [st.hob * 100, kr, k.krom, binnen])
	# fiets hard tegen een gevel gegooid
	var k2 = load("res://scripts/nl_slachtoffer.gd").Wrak.new(); g.buurt.add_child(k2); var x = U.Fiets.new(); k2.add_child(x); x.maak("anja", 5); g.wereld.tik(Vector3(0, 0, 20), true); k2.maak(x, Transform3D(Basis(), Vector3(-5.0, .4, 6)), Vector3(-16, 2, 0), V, g.sfx); var diep := 0.0
	for i in 200: k2.tik(DT); for p in k2.P: diep = maxf(diep, g.wereld.duw_stil(p, .02).distance_to(p))
	zeg(diep < .12, "fiets met 58 km/u tegen de gevel: komt hooguit %.0f cm in de muur" % (diep * 100)); k2.queue_free()
func ruit() -> void:
	for t in [0, 1, 2, 3, 4, 0]:
		ruim(); if g.rijder.auto: g.rijder.auto.vel = Vector2.ZERO; g.rijder.uitstappen()
		for w in V.wagens.duplicate(): V._weg(w)
		g.wereld.tik(Vector3(300, 0, 61), true); var w = nieuw(Vector2(318, 61.6), Vector2(1, 0), t); w.bestuurd = true; w.houd = 99.0; w.f = w.pos - w.fwd * w.M.voor; g.jebbe.plaats(Vector3(318.0 - (w.M.deur[0] + w.M.deur[1]) * .5, 0, 61.6 - w.M.W - .75), 0); g.vorig_p = Vector3.INF; sim(.6); w.slot = true; w.ruit[0] = 0.0; var p0: Vector2 = w.pos; var ok: bool = g.roof.klik(MOUSE_BUTTON_LEFT); sim(1.2)
		w.ruit[0] = 1.0; V.botsen.verf(w); sim(.5); zeg(ok and heel(w) == "" and w.pos.distance_to(p0) < .3 and w.romp.mesh != null and w.ruit[1] < .5, "ruit inslaan model %d: auto staat er nog, alleen de linker ruit is weg (%s)" % [t, heel(w)])
func deur() -> void:
	var ergst := 0.0; var gedaan := 0; var geweigerd := 0
	for i in 40:
		ruim(); if g.rijder.auto: g.rijder.auto.vel = Vector2.ZERO; g.rijder.uitstappen()
		for w in V.wagens.duplicate(): V._weg(w)
		var x: float = [-1.6, 1.6, 4.0, -2.2, 0.0][i % 5]; var z := -40.0 + i * 2.1; g.wereld.tik(Vector3(x, 0, z), true); var d := Vector2(0, 1 if i % 2 else -1); var w = nieuw(Vector2(x, z), d, i % 5); w.bestuurd = true; w.houd = 99.0; w.f = w.pos - w.fwd * w.M.voor; var ri := Vector2(-d.y, d.x); var p: Vector2 = w.pos - ri * (w.M.W + .7); g.jebbe.plaats(Vector3(p.x, 0, p.y), 0); g.vorig_p = Vector3.INF; sim(.3); w.slot = false; var j0: Vector3 = g.jebbe.position; var st := {"ver": 0.0}
		if g.roof.aan_deur() == null: continue
		g.roof.e(w); if not g.roof.bezig: geweigerd += 1; continue
		sim(3.2, func(): st.ver = maxf(st.ver, g.jebbe.position.distance_to(j0))); gedaan += 1; ergst = maxf(ergst, st.ver); if st.ver > 3.2: print("   verplaatst ", st.ver, " bij ", x, ",", z)
	zeg(gedaan > 12 and ergst < 3.2, "deur opentrekken op %d plekken (%d keer geen ruimte): Jebbe nooit verder dan %.1f m" % [gedaan, geweigerd, ergst])
func knipper() -> void:
	auto_op(Vector2(272, 61.6), Vector2(1, 0), 8.0); inv = [0.0, .2, false]; var R = g.rijder
	var druk := func(k: int) -> void: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true; g._input(e)
	druk.call(KEY_MINUS); var st := {"l": 0, "r": 0, "was": false}; sim(2.9, func():
		if a.kl[0].visible and not st.was: st.l += 1
		st.was = a.kl[0].visible
		if a.kl[1].visible: st.r += 1)
	zeg(a.knip_e == -1 and st.l == 4 or st.l == 5 and st.r == 0, "min: linker lampen knipperen %d keer in 2,9 s, rechts uit" % st.l); druk.call(KEY_EQUAL); sim(.2); zeg(a.knip_e == 1 and a.kl[1].visible and not a.kl[0].visible, "plus: wisselt naar rechts"); druk.call(KEY_KP_ADD); sim(.2); zeg(a.knip_e == 0 and not a.kl[1].visible, "nog een keer: uit (ook met het numerieke deel)")
	druk.call(KEY_EQUAL); inv = [1.0, .25, false]; sim(1.6); inv = [0.0, .2, false]; sim(1.5); zeg(a.knip_e == 0, "gaat na de bocht vanzelf uit"); R.uitstappen()
func muur() -> void:
	## recht en schuin tegen een blok huizen: de auto mag nooit binnen terechtkomen
	for v in [6.0, 15.0, 30.0, 50.0]:
		for h in [0.0, .5, 1.1]:
			g.wereld.tik(Vector3(0, 0, 0), true); var b = null
			for q in g.wereld._dozen(Vector3(0, .5, 0)): if q.size.y > 8.0 and q.position.x < 0: b = q; break
			var c := Vector2(b.end.x, b.get_center().z); var d := Vector2(-1, 0).rotated(h); auto_op(c - d * 5.0, d, v); inv = [0.0, 1.0, false]; var st := {"in": 0.0}; sim(2.5, func(): st["in"] = maxf(st["in"], b.end.x - a.pos.x))
			zeg(st["in"] < .4 and heel(a) == "", "muur %d km/u onder %d graden: midden van de auto komt %.2f m voorbij de gevel, %s" % [v * 3.6, rad_to_deg(h), st["in"], heel(a)])
func echt_verkeer(aantal_: int) -> Array:
	## gewone auto's met een bestuurder, precies zoals het spel ze maakt
	for w in V.wagens.duplicate(): if w != a: V._weg(w)
	var k := 0
	while V.wagens.filter(func(q): return not q.los).size() < aantal_ and k < 3000: k += 1; V._nieuw(true)
	return V.wagens.filter(func(q): return not q.los)
func verkeer() -> void:
	for v in [2.0, 5.0, 12.0, 25.0, 45.0]:
		for hoek in [0.0, PI / 2, PI]:
			auto_op(Vector2(300, 61.65), Vector2(1, 0), 0.0); V.aantal = 6; var L := echt_verkeer(6); if L.is_empty(): zeg(false, "geen verkeer"); continue
			sim(.4); L = L.filter(func(q): return q in V.wagens and not q.los); var b = L[randi() % L.size()]; var m: Vector2 = b.midden(); var d: Vector2 = b.fwd.rotated(hoek); var bl: float = b.M.L if hoek != PI / 2 else b.M.W; a.pos = m - d * (bl + a.M.L + .25); a.fwd = d; a.vel = d * v + b.fwd * b.v * float(hoek == 0.0); a.gw = 0.0; V.botsen._na(a); terug(); verplaatst = true; g.jebbe.position = Vector3(a.pos.x, 0, a.pos.y); inv = [0.0, .3, false]; sim(2.0)
			zeg(b.los and heel(b) == "" and b.midden().distance_to(m) < 30.0 + v * 1.2, "verkeersauto %s geraakt met %d km/u: staat %.1f m verderop, %s" % [{0.0: "van achteren", PI: "van voren"}.get(hoek, "van opzij"), v * 3.6, b.midden().distance_to(m), heel(b) if heel(b) else ("geraakt" if b.los else "NIET geraakt")])
	var gelukt := {"ruit": 0, "deur": 0, "sleur": 0}; var n_ := 0; var ergst := 0.0; var stuk := ""
	for i in 24:
		ruim(); auto_op(Vector2(300, 61.65), Vector2(1, 0), 0.0); g.rijder.uitstappen(); V._weg(a); a = null; V.aantal = 5; g.jebbe.position = Vector3(300, 0, 61); var L := echt_verkeer(5); if L.is_empty(): continue
		var b = L[randi() % L.size()]; b.houd = 60.0; b.v = 0.0; for k in 40: g.wereld.tik(Vector3(b.f.x, 0, b.f.y)); 
		b.af = 2.0; var m: Vector2 = b.midden(); var ri := Vector2(-b.fwd.y, b.fwd.x); var jp: Vector2 = m - ri * (b.M.W + .7) - b.fwd * (b.M.deur[0] + b.M.deur[1]) * .5; g.jebbe.plaats(Vector3(jp.x, 0, jp.y), 0); g.vorig_p = Vector3.INF; sim(.5); b.v = 0.0
		m = b.midden(); var w = g.roof.aan_deur(); if w != b: continue
		n_ += 1; var j0: Vector3 = g.jebbe.position; b.slot = i % 2 == 0
		if b.slot: b.ruit[0] = 0.0; g.roof.klik(MOUSE_BUTTON_LEFT); sim(.3); if b in V.wagens: b.ruit[0] = 1.0; V.botsen.verf(b); gelukt.ruit += 1
		if stuk == "" and heel(b) != "": stuk = "na de ruit: " + heel(b)
		sim(.4); g.roof.e(b); if g.roof.bezig: gelukt.deur += 1
		sim(3.4); if g.buurt.slacht.size(): gelukt.sleur += 1
		ergst = maxf(ergst, maxf(b.midden().distance_to(m), Vector2(g.jebbe.position.x - j0.x, g.jebbe.position.z - j0.z).length() - 2.5))
		if stuk == "" and heel(b) != "": stuk = "na de deur: " + heel(b)
	zeg(n_ >= 10 and stuk == "" and ergst < 1.0, "auto uit het verkeer stelen, %d keer: %d ruiten, %d deuren open, %d bestuurders eruit, auto hooguit %.1f m verplaatst. %s" % [n_, gelukt.ruit, gelukt.deur, gelukt.sleur, ergst, stuk])
	V.aantal = 0
