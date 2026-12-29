extends Node
## Spullen langs de straat staan niet vastgelijmd: kliko's en fietsen vallen om als je ertegenaan rent, trapt of rijdt. Een rijtje gaat als dominostenen.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Stem := preload("res://scripts/nl_stem.gd")
var g; var spel; var bezig: Array = []; var t := 0.0; var bij: Array = []; var laatst := -99.0; var klok := 0.0; var heel := {}
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
static func _soort(q) -> String: return q.get_meta("los", "")
static func _hoog(q) -> float: return 1.05 if _soort(q) == "kliko" else .95
func _p(q) -> Vector2: return Vector2(q.global_position.x, q.global_position.z)
func na(dt: float) -> void:
	klok += dt; t -= dt
	if t <= 0.0:      # wat staat er in de buurt?
		t = .35; bij.clear(); if randf() < .05: liggend = liggend.filter(func(x): return is_instance_valid(x))
		var c: Vector2 = g.verkeer.rijdt.midden() if g.verkeer.rijdt else _jp(); var k := Vector2i(roundi(c.x / 60.0), roundi(c.y / 120.0))
		for dx in range(-1, 2): for dz in range(-1, 2):
			var v = g.wereld.vakken.get(k + Vector2i(dx, dz)); if v == null: continue
			for q in v.get("los", []):
				if is_instance_valid(q) and not q.has_meta("bl"): q.set_meta("bl", 1); if _soort(q) == "kliko" and absi(hash(Vector2i(_p(q) * 7.0))) % 9 == 0: _een(q)
			for q in v.get("los", []): if is_instance_valid(q) and not q.has_meta("st") and _p(q).distance_to(c) < 26.0: bij.append(q)
	if bij.size():
		var jp := _jp(); var jv: Vector2 = spel.straat._jv(); var loopt: bool = not g.verkeer.rijdt and jv.length() > 2.6 and not g.jebbe.ligt()
		var rijdt_: Array = []
		for a in g.verkeer.wagens:
			if a.af < 40.0: var av: Vector2 = a.vel if a.los else a.fwd * a.v; if av.length_squared() > 1.0: rijdt_.append([a, av, a.midden()])
		if not loopt and rijdt_.is_empty() and bezig.is_empty() and hand == null and vlucht.is_empty(): return
		for q in bij:
			if not is_instance_valid(q) or q.has_meta("st"): continue
			var p := _p(q)
			if loopt and p.distance_to(jp) < .62 and (p - jp).dot(jv) > 0.0: om(q, jv.normalized(), 1.2); continue
			for x in rijdt_:
				if p.distance_squared_to(x[2]) > 12.0: continue
				var a = x[0]; var l: Vector2 = g.verkeer._lokaal(a, p); if absf(l.x) < a.M.W + .28 and absf(l.y) < a.M.L + .28: gooi(q, x[1]); if a == g.rijder.auto: g.rijder.schud = maxf(g.rijder.schud, .25)
	for q in bezig.duplicate(): _tik(q, dt)
	_vliegt(dt)
func om(q, ri: Vector2, hv: float, melden := true) -> void:
	## kantelt om zijn onderkant. Een fiets kan alleen opzij
	if q.has_meta("st"): return
	if not q.has_meta("thuis"): q.set_meta("thuis", q.transform)
	var r3 := Vector3(ri.x, 0, ri.y).normalized(); if _soort(q) == "fiets": var zij: Vector3 = q.global_basis.x; zij.y = 0; zij = zij.normalized(); r3 = zij * (1.0 if zij.dot(r3) >= 0.0 else -1.0)
	q.set_meta("st", 1); q.set_meta("ri", r3); q.set_meta("hoek", .02); q.set_meta("hv", hv); q.set_meta("b0", q.global_basis.orthonormalized()); q.set_meta("p0", q.global_position); q.set_meta("dom", false); q.set_meta("mx", _ruimte(q, r3)); bezig.append(q); g.sfx.speel("tik", q.global_position + Vector3(0, .8, 0), -4, .8)
	if melden: spel.meld("straat", {"a": "om", "p": q.global_position, "r": ri})
	_kijkers(q)
func _ruimte(q, r3: Vector3) -> float:
	## hoe ver kan hij om? Staat er een muur of auto naast, dan blijft hij daartegen hangen
	var h := _hoog(q); var mx := 1.50 if _soort(q) == "kliko" else 1.36; var a: Vector3 = q.global_position + r3 * .3 + Vector3(0, .55, 0); var ver_: float = g.wereld.straal(a, a + r3 * h) * h
	return mx if ver_ > h - .05 else clampf(asin(clampf((ver_ + .2) / h, 0, 1)), .12, mx)
func gooi(q, av: Vector2) -> void:
	if q.has_meta("st"): return
	if not q.has_meta("thuis"): q.set_meta("thuis", q.transform)
	q.set_meta("st", 2); q.set_meta("v", Vector3(av.x, 0, av.y) * randf_range(.8, 1.05) + Vector3(0, 1.2 + av.length() * .16, 0)); q.set_meta("w", Vector3(-av.y, 0, av.x).normalized() * -(2.0 + av.length() * .4) + Vector3(0, randf_range(-3, 3), 0)); q.set_meta("tt", 0.0); bezig.append(q)
	g.sfx.speel("dreun0" if _soort(q) == "kliko" else "metaal", q.global_position, 4, .8); spel.meld("straat", {"a": "om", "p": q.global_position, "r": av}); _rommel(q, av); _kijkers(q)
func _tik(q, dt: float) -> void:
	if not is_instance_valid(q): bezig.erase(q); return
	var s := _soort(q)
	if q.get_meta("st") == 1:
		var h: float = q.get_meta("hoek"); var hv: float = q.get_meta("hv") + sin(h) * 14.0 / _hoog(q) * dt + .2 * dt; var mx: float = q.get_meta("mx"); h += hv * dt; var r3: Vector3 = q.get_meta("ri")
		if h > .55 and not q.get_meta("dom"):      # raakt de volgende
			q.set_meta("dom", true)
			for o in bij:
				if not is_instance_valid(o) or o == q or o.get_meta("st", 0) > 1: continue
				var d: Vector3 = (o.get_meta("p0") if o.has_meta("st") else o.global_position) - q.get_meta("p0"); d.y = 0; if d.length() > 1.05 or d.normalized().dot(r3) < .55: continue
				mx = minf(mx, .98 if s == "kliko" else 1.2); q.set_meta("mx", mx)      # hij blijft op de volgende hangen
				if not o.has_meta("st"): om(o, Vector2(r3.x, r3.z), hv * .55, false)
		if h >= mx:
			h = mx
			if hv > 1.2:
				hv = -hv * .18; g.sfx.speel("dreun1" if s == "kliko" else "metaal", q.global_position, 1, 1.2 if s == "kliko" else 1.0)
				if not q.has_meta("leeg"): _rommel(q, Vector2(r3.x, r3.z) * 1.5)
			else: q.set_meta("st", 3); bezig.erase(q)
		q.set_meta("hoek", h); q.set_meta("hv", hv); var rand := r3 * (.27 if s == "kliko" else .04); var as_ := Vector3.UP.cross(r3).normalized(); var R := Basis(as_, h); var p0: Vector3 = q.get_meta("p0"); q.global_transform = Transform3D((R * q.get_meta("b0")).scaled_local(q.scale), p0 + rand + R * -rand + Vector3(0, .02 * h, 0))
		return
	var v: Vector3 = q.get_meta("v"); var w: Vector3 = q.get_meta("w"); v.y -= 9.8 * dt; var tt: float = q.get_meta("tt") + dt; q.set_meta("tt", tt); var n: Vector3 = q.global_position + v * dt; var u: Vector3 = g.wereld.duw_stil(n + Vector3(0, .4, 0), .3); if Vector2(u.x - n.x, u.z - n.z).length() > .002: var no := Vector3(u.x - n.x, 0, u.z - n.z).normalized(); v -= no * v.dot(no) * 1.4; n.x = u.x; n.z = u.z
	var b: Basis = Basis(w.normalized(), w.length() * dt) * q.global_basis.orthonormalized() if w.length() > .01 else q.global_basis.orthonormalized(); var gr := Wereld.hoogte(n); var laag := gr + .02 + (absf(b.x.y) * .28 + absf(b.z.y) * .30 if s == "kliko" else absf(b.x.y) * .05 + absf(b.z.y) * .3)
	if b.y.y < 0.0: laag += -b.y.y * _hoog(q)
	if n.y < laag:
		n.y = laag; if v.y < -2.0: g.sfx.speel("dreun1" if s == "kliko" else "metaal", n, clampf(-14.0 - v.y * 2.0, -12, 3), 1.1)
		v.y = -v.y * .28 if v.y < -1.0 else 0.0; var wr := exp(-dt * 3.2); v.x *= wr; v.z *= wr; w *= exp(-dt * 4.0)
		# plat gaan liggen
		var plat: Vector3 = Vector3.UP.cross(b.y); var ligt := absf(b.y.y); if ligt > .06 and ligt < .985 or b.y.y < 0.0 or tt < 1.2: b = Basis(-plat.normalized() if b.y.y >= 0.0 else plat.normalized(), -minf(dt * 3.0, 1.0) * ligt) * b if plat.length() > .05 else b
		if Vector2(v.x, v.z).length() < .15 and w.length() < .3 and tt > 1.0 and ligt < .12 or tt > 8.0: q.set_meta("st", 3); bezig.erase(q)
	q.global_transform = Transform3D(b.orthonormalized(), n); q.set_meta("v", v); q.set_meta("w", w)
static var _rm := {}
static func _meshes() -> void:
	if _rm.is_empty():
		for x in [["doos", BoxMesh.new(), Color(.52, .40, .26)], ["blik", CylinderMesh.new(), Color(.55, .08, .07)], ["zak", SphereMesh.new(), Color(.03, .03, .035)], ["prop", SphereMesh.new(), Color(.70, .69, .66)], ["schil", BoxMesh.new(), Color(.62, .50, .06)]]: var m := StandardMaterial3D.new(); m.albedo_color = x[2]; m.roughness = .35 if x[0] in ["blik", "zak"] else .9; m.metallic = .5 if x[0] == "blik" else 0.0; x[1].material = m; _rm[x[0]] = x[1]
		(_rm.doos as BoxMesh).size = Vector3(.32, .035, .32); (_rm.blik as CylinderMesh).top_radius = .033; (_rm.blik as CylinderMesh).bottom_radius = .033; (_rm.blik as CylinderMesh).height = .115; (_rm.zak as SphereMesh).radius = .17; (_rm.zak as SphereMesh).height = .22; (_rm.prop as SphereMesh).radius = .04; (_rm.prop as SphereMesh).height = .06; (_rm.schil as BoxMesh).size = Vector3(.14, .008, .03)
func _een(q) -> void:
	## naast sommige kliko's ligt al iets. Bijna raak
	_meshes(); var k: String = ["blik", "prop", "blik"][randi() % 3]; var x := MeshInstance3D.new(); x.mesh = _rm[k]; q.get_parent().add_child(x); var d := Vector2.from_angle(randf() * TAU) * randf_range(.5, .8); var e: Vector3 = g.wereld.duw_stil(q.global_position + Vector3(d.x, 0, d.y), .1); e.y = Wereld.hoogte(e) + (.034 if k == "blik" else .028); x.global_position = e; x.rotation = Vector3(PI / 2 if k == "blik" else 0.0, randf() * TAU, 0); x.visibility_range_end = 45.0; x.set_meta("k", k); liggend.append(x)
func _rommel(q, av: Vector2) -> void:
	## wat er in de bak zat
	if _soort(q) != "kliko" or q.has_meta("leeg"): return
	q.set_meta("leeg", true)
	_meshes()
	var ri := av.normalized() if av.length() > .1 else Vector2(0, 1); var c: Vector3 = q.global_position
	for i in 4 + randi() % 4:
		var k: String = ["doos", "blik", "zak", "prop", "schil", "prop"][randi() % 6]; var x := MeshInstance3D.new(); x.mesh = _rm[k]; q.get_parent().add_child(x); var d := ri.rotated(randf_range(-.7, .7)) * randf_range(.8, 1.7 + av.length() * .12); var e := Vector3(c.x + d.x, 0, c.z + d.y); e = g.wereld.duw_stil(e, .1); e.y = Wereld.hoogte(e) + {"doos": .02, "blik": .034, "zak": .09, "prop": .028, "schil": .006}[k]
		x.global_position = c + Vector3(0, .5, 0); var tw := x.create_tween().set_parallel(); tw.tween_property(x, "global_position", e, randf_range(.35, .6)).set_ease(Tween.EASE_OUT); tw.tween_property(x, "rotation", Vector3(PI / 2 if k == "blik" else 0.0, randf() * TAU, 0), .5); x.visibility_range_end = 45.0; x.set_meta("k", k); liggend.append(x)
func _kijkers(q) -> void:
	## er is altijd wel iemand die er wat van vindt
	if klok - laatst < 9.0: return
	for w in g.buurt.lopers:
		if w.p.distance_to(_p(q)) < 9.0 and spel.straat.vrij(w): laatst = klok; w.deel["let_op"] = q.global_position; Stem.speel("st_rommel_" + w.mens.naam, w.n, 1.6, 1.0); if not g.verkeer.rijdt and w.af < 8.0: g.rijder.zeg("%s: \"Ruim je dat ook even op?\"" % w.mens.naam.capitalize(), 3.0)
		if klok == laatst: get_tree().create_timer(3.0).timeout.connect(func(): if w in g.buurt.lopers: w.deel.erase("let_op")); return
func trap() -> bool:
	## een schop ertegenaan
	var jp := _jp(); var ri := Vector2(-sin(g.cy), -cos(g.cy))
	for q in bij:
		if not is_instance_valid(q) or q.has_meta("st"): continue
		var d := _p(q) - jp; if d.length() < 1.35 and d.normalized().dot(ri) > .6:
			var j = g.jebbe; j.draai(Vector3(d.x, 0, d.y), 1.0); g.roof.s = null; j._start("schop"); get_tree().create_timer(.24).timeout.connect(func(): if is_instance_valid(q) and not q.has_meta("st"): om(q, ri, 2.2); g.sfx.speel("dreun0", q.global_position + Vector3(0, .6, 0), 2, 1.1)); return true
	return false
# ------------------------------------------------------------------ oprapen en gooien
var liggend: Array = []; var hand = null; var vlucht: Array = []; const NM := {"blik": "het blikje", "prop": "de prop", "doos": "het stuk karton", "zak": "de vuilniszak", "schil": "de bananenschil"}
func _pak_bij():
	var jp := _jp(); var b = null; var a := .95
	for x in liggend: if is_instance_valid(x) and x.get_meta("k") in NM and Vector2(x.global_position.x, x.global_position.z).distance_to(jp) < a: a = Vector2(x.global_position.x, x.global_position.z).distance_to(jp); b = x
	return b
func _bak_bij():
	for q in bij: if is_instance_valid(q) and _soort(q) == "kliko" and not q.has_meta("st") and _p(q).distance_to(_jp()) < 1.25: return q
	return null
func _handpunt() -> Vector3: return g.houder.global_position + g.jebbe.jp[10] + Vector3(0, -.09, 0)
func klik(knop: int) -> bool:
	if hand == null: return false
	if not is_instance_valid(hand): hand = null; return false
	var j = g.jebbe; if not j.kan_iets(): return true
	if knop == MOUSE_BUTTON_RIGHT: _los_(Vector3(-sin(j.yaw), .3, -cos(j.yaw)) * .8); return true
	j.draai(Vector3(-sin(g.cy), 0, -cos(g.cy)), 1.0); g.roof.s = null; j._start("werp"); get_tree().create_timer(1.6).timeout.connect(func(): if hand: _werp()); return true
func geworpen() -> bool:
	if hand == null or not is_instance_valid(hand): return false
	_werp(); return true
func _werp() -> void:
	if hand == null or not is_instance_valid(hand): hand = null; return
	var ri: Vector3 = -g.cam.global_basis.z; var doel: Vector3 = g.cam.global_position + ri * 11.0; var k: String = hand.get_meta("k"); var v: float = {"zak": 7.0, "doos": 7.5, "prop": 8.0}.get(k, 11.5); var d: Vector3 = doel - hand.global_position; d.y = 0.0; var h := ri * v; h.y = ri.y * v + 1.9; h = Vector3(d.normalized().x * Vector2(ri.x, ri.z).length() * v, h.y, d.normalized().z * Vector2(ri.x, ri.z).length() * v);
	var b := .10; var o: Vector3 = g.cam.global_position      # een beetje hulp bij het mikken
	for w in g.buurt.lopers + g.buurt.fietsers:
		var fiets: bool = not (w in g.buurt.lopers); var wp: Vector2 = w.c if fiets else w.p; var bo := Vector3(wp.x, Wereld.hoogte(Vector3(wp.x, 0, wp.y)) + 1.25, wp.y); var ho: float = ri.angle_to(bo - o); var af: float = bo.distance_to(hand.global_position)
		if ho > b or af > 15.0 or af < .8 or g.wereld.straal(hand.global_position, bo) < .96: continue
		var tt: float = af / v; var sn: Vector2 = (w.fwd if fiets else w.dir) * w.v; bo += Vector3(sn.x, 0, sn.y) * tt; var e: Vector3 = bo - hand.global_position; b = ho; h = Vector3(e.x / tt, e.y / tt + 4.9 * tt, e.z / tt) * (1.0 + (.55 if k in ["prop", "doos"] else .06) * tt)
	g.sfx.speel("zwiep0", hand.global_position, -8, 1.2); _los_(h)
func _los_(v: Vector3) -> void: var x = hand; hand = null; x.set_meta("v", v); x.set_meta("t", 0.0); x.set_meta("raak", false); vlucht.append(x)
func _vliegt(dt: float) -> void:
	if hand and not is_instance_valid(hand): hand = null
	if hand:
		if g.jebbe.ligt() or g.verkeer.rijdt or spel.film.bezig: _los_(Vector3(0, .5, 0))
		else: hand.global_position = _handpunt(); hand.global_rotation = Vector3(.3, g.jebbe.yaw, .2)
	for x in vlucht.duplicate():
		if not is_instance_valid(x): vlucht.erase(x); continue
		var v: Vector3 = x.get_meta("v"); var tt: float = x.get_meta("t") + dt; x.set_meta("t", tt); var k: String = x.get_meta("k"); var lucht: float = {"prop": 1.1, "doos": .9}.get(k, .12); v.y -= 9.8 * dt; v *= exp(-dt * lucht); var n: Vector3 = x.global_position + v * dt; var r_: float = {"zak": .16, "doos": .15}.get(k, .05)
		var u: Vector3 = g.wereld.duw_stil(n, r_); var te := Vector3(u.x - n.x, 0, u.z - n.z)
		if te.length() > .0005: var no := te.normalized(); var vn := v.dot(no); n.x = u.x; n.z = u.z; if vn < 0.0: v -= no * vn * 1.35; g.sfx.speel("tik", n, clampf(-14.0 - vn * 1.5, -14, 0), 1.5 if k == "blik" else .8)
		if not x.get_meta("raak") and v.length() > 2.5: _treft(x, n, v, r_)
		if x.get_meta("raak") and x.has_meta("terug"): v = x.get_meta("terug"); x.remove_meta("terug")
		var gr: float = Wereld.hoogte(n) + {"doos": .02, "blik": .034, "zak": .09, "prop": .028, "schil": .006}[k]
		x.global_rotate(Vector3(v.z, .3, -v.x).normalized(), v.length() * dt * (6.0 if k == "blik" else 2.0))
		if n.y < gr:
			n.y = gr; if v.y < -1.5: g.sfx.speel("tik" if k != "zak" else "dreun0", n, clampf(-14.0 - v.y * 2.0, -12, 0), 1.6 if k == "blik" else .7)
			v.y = -v.y * (.35 if k == "blik" else .1) if v.y < -1.2 else 0.0; v.x *= exp(-dt * 4.0) * (.8 if v.y > 0 else 1.0); v.z *= exp(-dt * 4.0) * (.8 if v.y > 0 else 1.0)
			if v.length() < .15 or tt > 9.0: vlucht.erase(x); x.rotation = Vector3(PI / 2 if k == "blik" else 0.0, x.rotation.y, 0); x.global_position = n; continue
		x.global_position = n; x.set_meta("v", v)
func _treft(x, n: Vector3, v: Vector3, r_: float) -> void:
	var p := Vector2(n.x, n.z)
	for w in g.buurt.lopers + g.buurt.fietsers:
		var fiets: bool = not (w in g.buurt.lopers); var wp: Vector2 = w.c if fiets else w.p
		if wp.distance_to(p) > .26 + r_ or n.y < .15 or n.y > Wereld.hoogte(n) + (1.75 if not fiets else 1.7): continue
		x.set_meta("raak", true); x.set_meta("terug", -v * .12 + Vector3(0, .6, 0)); g.sfx.speel("klap0", n, -8, 1.5); var m = w.x.mens if fiets else w.mens; m.schrikt = 1.0; var nm: String = m.naam; Stem.speel("st_au_" + nm, w.x if fiets else w.n, 1.6, 3.0)
		spel.buur.mening[nm] = maxf(-1.0, spel.buur.mening.get(nm, 0.0) - .4)
		if fiets: w.v *= .4; return
		w.deel["schrik"] = .6; w.deel["let_op"] = g.jebbe.position + Vector3(0, 1.6, 0); get_tree().create_timer(4.0).timeout.connect(func(): if w in g.buurt.lopers: w.deel.erase("let_op"))
		if spel.straat.vrij(w) and nm in ["mehmet", "daan", "sanne", "naomi", "bram", "lotte", "winston"] and spel.buur.mening[nm] < -.6: var d: Dictionary = spel.geweld._deel(w); d["moed"] = 1.0; d.st = "vecht"; d.t = 1.2; w.deel["stuurt"] = spel.geweld._stuur; spel.geweld.strijd = 6.0; w.deel.erase("let_op")
		return
	for a in g.verkeer.wagens:
		if a.af > 30.0 or n.y > a.M.h + .1: continue
		var l: Vector2 = g.verkeer._lokaal(a, p)
		if absf(l.x) < a.M.W + r_ and absf(l.y) < a.M.L + r_: x.set_meta("raak", true); x.set_meta("terug", Vector3(-v.x * .25, 1.2, -v.z * .25)); g.sfx.speel("metaal", n, -10, 1.7); if a.bestuurd and not a.speler: g.verkeer.toet(a); return
func ligt():
	var jp := _jp(); var c := Vector2i(roundi(jp.x / 60.0), roundi(jp.y / 120.0)); var v = g.wereld.vakken.get(c); if v == null: return null
	for q in v.get("los", []): if is_instance_valid(q) and q.get_meta("st", 0) == 3 and _p(q).distance_to(jp) < 1.4: return q
	return null
func wat() -> Array:
	if not g.jebbe.kan_iets() or g.verkeer.rijdt or spel.geweld.mes_uit: return []
	if hand: return ["lo_bak", "E   %s in de kliko doen" % NM[hand.get_meta("k")]] if _bak_bij() else ["", "linkermuis  gooien          rechtermuis  laten vallen"]
	if ligt() == null and _pak_bij(): return ["lo_pak", "E   %s oprapen" % NM[_pak_bij().get_meta("k")]]
	var q = ligt(); return [] if q == null else ["lo_op", "E   %s rechtop zetten" % ("de kliko" if _soort(q) == "kliko" else "de fiets")]
func _netjes() -> void:
	for w in g.buurt.lopers: if w.af < 9.0 and spel.straat.vrij(w): spel.straat.Geb.zet(w, "zwaai"); spel.straat.zeg(w, "st_dank"); spel.buur.mening[w.mens.naam] = minf(1.0, spel.buur.mening.get(w.mens.naam, 0.0) + .3); get_tree().create_timer(1.8).timeout.connect(func(): if w in g.buurt.lopers: spel.straat.Geb.weg(w)); return
func doe(wat_: String) -> void:
	if wat_ == "lo_pak": hand = _pak_bij(); liggend = liggend.filter(func(x): return is_instance_valid(x)); g.jebbe._start("oprapen"); return
	if wat_ == "lo_bak": hand.queue_free(); liggend.erase(hand); hand = null; g.sfx.speel("dreun0", g.jebbe.position + Vector3(0, 1, 0), -8, 1.4); _netjes(); return
	var q = ligt(); if q == null: return
	var th: Transform3D = q.get_meta("thuis"); q.set_meta("st", 4); var tw: Tween = q.create_tween(); var naar := Transform3D(th.basis, th.origin if (q.get_parent().transform * th.origin).distance_to(q.global_position) < 2.5 else q.position); naar.origin.y = th.origin.y
	tw.tween_property(q, "transform", naar, .8).set_trans(Tween.TRANS_SINE); tw.tween_callback(func(): for k in ["st", "hoek", "hv", "ri", "v", "w"]: if q.has_meta(k): q.remove_meta(k)); g.jebbe._start("oprapen") if g.jebbe.M.CLIPS.has("oprapen") else null; g.sfx.speel("tik", q.global_position, -2, .7)
	_netjes()
func gebeurt(d: Dictionary, wie: int) -> void:
	if wie == spel.ik() or not d.get("p") is Vector3 or not d.get("r") is Vector2 or not (d.p as Vector3).is_finite() or not (d.r as Vector2).is_finite(): return
	var v = g.wereld.vakken.get(Vector2i(roundi(d.p.x / 60.0), roundi(d.p.z / 120.0))); if v == null: return
	for q in v.get("los", []): if is_instance_valid(q) and not q.has_meta("st") and q.global_position.distance_to(d.p) < .3: om(q, (d.r as Vector2).normalized(), 2.0, false); return
