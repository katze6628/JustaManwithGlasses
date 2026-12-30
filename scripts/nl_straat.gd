extends Node
## Het gewone leven op de stoep: buren die blijven staan voor een praatje, telefoontjes, vegen, schuilen, en mensen die merken wat jij doet.
const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Geb := preload("res://scripts/nl_gebaar.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
const NAMEN := preload("res://scripts/nl_mens.gd").IEDEREEN
var g; var spel; var klok := 0.0; var t := 0.0; var pr: Array = []; var volgt = null; var volg_t := 0.0; var laatste := -1; var proef := false; var zeg_t := 0.0; var ballen: Array = []
func start(m, s) -> void: g = m; spel = s
var jv_proef := Vector2.INF
func _jv() -> Vector2: return jv_proef if jv_proef != Vector2.INF else Vector2(g.jebbe.last_v.x, g.jebbe.last_v.z)
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func vrij(w) -> bool:
	## is hij gewoon aan het lopen, en hoort hij bij mij?
	var d: Dictionary = w.deel; return w.baas == 0 and (g.Wereld.droog(Vector3(w.p.x, 0, w.p.y)) if w.p.x > 4500.0 else w.h) > g.buurt.NAT and w.n.visible and not w.over and w.mens.naam in NAMEN and not (d.has("stuurt") or d.has("film") or d.has("spring") or d.has("kijkt") or d.has("naaste") or d.has("klap") or d.has("om") or d.has("thuis") or d.get("wacht", false) or w.klok < d.get("bang", -9.0)) and not (d.has("gw") and d.gw.klap > 0)
func zeg(w, k: String, tekst := "", ver := 7.0) -> float:
	## stem met ondertitel, maar alleen als je dichtbij genoeg bent om het te verstaan
	var n: String = w.mens.naam; var s = Stem.st("%s_%s" % [k, n]); Stem.speel("%s_%s" % [k, n], w.n, 1.6, 0.0); var L: float = s.get_length() if s else 2.0
	if w.p.distance_to(_jp()) < ver and spel.keuzes.is_empty() and spel.verhaal.w == null and not g.verkeer.rijdt: g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), tekst if tekst != "" else T.STRAAT[k]], L + .8)
	return L
func sta(x, dt: float, naar: Vector2) -> void:
	## blijft staan en draait zich naar iemand toe
	if x.soort == "zit": x.klok += dt; g.buurt._houding(x, dt); return
	x.klok += dt; x.v = move_toward(x.v, 0.0, dt * 2.6); x.stil = 0.0; if x.v > .02: x.p = g.buurt.stap(x.p, x.p + x.dir * x.v * dt)
	if naar.length() > .1: x.dir = Vector2.from_angle(lerp_angle(x.dir.angle(), naar.angle(), 1.0 - exp(-dt * 3.6)))
	x.dt_ += dt; var n: int = g.buurt._zuinig(x.af, Vector3(x.p.x, 1, x.p.y)); x.n.position = Vector3(x.p.x, x.h, x.p.y); x.n.rotation.y = atan2(-x.dir.x, -x.dir.y)
	if (g.buurt.teller + x.teller) % n == 0: g.buurt._houding(x, x.dt_); x.dt_ = 0.0
func na(dt: float) -> void:
	klok += dt; zeg_t -= dt; _bal(dt); _jij_zit()
	for q in pr.duplicate(): _gesprek(q, dt)
	_merkt(dt); t -= dt; if t > 0.0: return
	t = .5; var U = g.buurt; var uur: float = g.dag.uur
	if U.geweld_t > 0.0: return
	for w in U.lopers:
		if w.af > 45.0 or not vrij(w): continue
		# het begint te regenen en je hebt geen paraplu
		if g.nat > .45 and w.soort == "" and not w.vast:
			if w.deel.get("geb", "") != "schuil": Geb.zet(w, "schuil"); if not w.deel.has("v_droog"): w.deel["v_droog"] = w.v0; w.v0 = maxf(w.v0, 2.1)
			if w.af < 9.0 and zeg_t < 0.0 and randf() < .06: zeg(w, "st_nat"); zeg_t = 20.0
			continue
		elif w.deel.has("v_droog"): w.v0 = w.deel.v_droog; w.deel.erase("v_droog"); Geb.weg(w)
		if w.soort == "zit" and klok > w.deel.get("praat_na", 0.0):      # twee naast elkaar op het bankje
			w.deel["praat_na"] = klok + randf_range(25.0, 70.0)
			for b in U.lopers: if b != w and b.soort == "zit" and vrij(b) and b.p.distance_to(w.p) < 1.6 and b.mens.naam != w.mens.naam: _begin(w, b); break
			if not w.deel.has("stuurt"): Geb.zet(w, ["app", "", "bel"][randi() % 3]); if w.deel.geb == "bel" and w.af < 14.0: zeg(w, "st_bel%d" % (randi() % 3), "", 5.0)
		if w.soort == "hond" and w.hond and not w.vast and klok > w.deel.get("poot_na", 0.0):
			if w.deel.has("poot_na") and w.af < 40.0: w.deel["stuurt"] = _poot.bind({"t": 5.0}); continue
			w.deel["poot_na"] = klok + randf_range(12.0, 60.0)
		if w.vast or w.deel.get("geb", "") == "schuil": continue
		# een buur tegenkomen
		if klok > w.deel.get("praat_na", 0.0) and uur > 7.0 and uur < 22.5 and g.nat < .3:
			for b in U.lopers:
				if b == w or b.vast or not vrij(b) or klok < b.deel.get("praat_na", 0.0) or b.p.distance_to(w.p) > 2.6 or b.mens.naam == w.mens.naam or w.dir.dot(b.dir) > .55: continue
				for x in [w, b]: x.deel["praat_na"] = klok + randf_range(70.0, 160.0)
				if proef or randf() < .7: _begin(w, b)
				break
		# telefoon
		if w.soort == "" and not w.deel.has("stuurt") and klok > w.deel.get("tel_na", 0.0):
			w.deel["tel_na"] = klok + randf_range(35.0, 110.0)
			if w.deel.get("geb", "") in ["bel", "app"]: Geb.weg(w); w.v0 /= .8
			elif randf() < .38:
				var bel: bool = randf() < .45; Geb.zet(w, "bel" if bel else "app"); w.v0 *= .8; w.deel["tel_na"] = klok + randf_range(9.0, 20.0)
				if bel and w.af < 14.0: zeg(w, "st_bel%d" % (randi() % 3), "", 5.0)
	_vegers(); _zitters()
# ------------------------------------------------------------------ een praatje
func _begin(a, b) -> void:
	var i := randi() % T.PRAAT_A.size(); if i == laatste: i = (i + 1) % T.PRAAT_A.size()
	laatste = i; var q := {"a": a, "b": b, "i": i, "st": 0, "t": .9}; pr.append(q)
	for x in [a, b]:
		if x.deel.get("geb", "") in ["bel", "app"]: x.v0 /= .8
		x.deel["stuurt"] = _praat.bind(q); Geb.zet(x, "luister")
func _praat(x, dt: float, q: Dictionary) -> void:
	var y = q.b if x == q.a else q.a
	if not is_instance_valid(y.n): sta(x, dt, x.dir); return
	var d: Vector2 = y.p - x.p; var af := d.length(); x.deel["let_op"] = Vector3(y.p.x, y.h + 1.55 * y.mens.maat, y.p.y)
	if x.soort == "zit": sta(x, dt, d); return
	if af < .85: x.p = g.buurt.stap(x.p, x.p - d.normalized() * dt * .4)
	elif af > 1.35: x.p = g.buurt.stap(x.p, x.p + d.normalized() * dt * .7)
	sta(x, dt, d)
func _bezig(x) -> bool: var c = x.deel.get("stuurt"); return is_instance_valid(x.n) and x in g.buurt.lopers and c is Callable and c.get_object() == self and c.get_method() == "_praat"
func _gesprek(q: Dictionary, dt: float) -> void:
	if not _bezig(q.a) or not _bezig(q.b) or g.buurt.geweld_t > 0.0 and minf(q.a.p.distance_to(g.buurt.geweld_p), q.b.p.distance_to(g.buurt.geweld_p)) < 14.0: _uit(q); return
	q.t -= dt; if q.t > 0.0: return
	var a = q.a; var b = q.b
	match int(q.st):
		0: q.t = zeg(a, "st_a%d" % q.i, T.PRAAT_A[str(q.i)]) + randf_range(.3, .9); Geb.zet(a, "praat"); Geb.zet(b, "luister")
		1: q.t = zeg(b, "st_b%d" % q.i, T.PRAAT_B[str(q.i)]) + randf_range(1.0, 2.4); Geb.zet(b, "praat"); Geb.zet(a, "luister")
		2:
			if randf() < .55 and not q.has("nog"): q["nog"] = true; q["a"] = b; q["b"] = a; q.i = (q.i + 1 + randi() % (T.PRAAT_A.size() - 1)) % T.PRAAT_A.size(); q.st = -1; q.t = randf_range(.6, 1.6)
			else: q.t = zeg(a, "st_doei") * .8; Geb.zet(a, "zwaai"); Geb.zet(b, "zwaai")
		_: _uit(q); return
	q.st += 1
func _uit(q: Dictionary) -> void:
	pr.erase(q)
	for x in [q.a, q.b]: if _bezig(x): x.deel.erase("stuurt"); x.deel.erase("let_op"); Geb.weg(x); x.stil = 0.0
# ------------------------------------------------------------------ mensen merken jou op
func _merkt(dt: float) -> void:
	if g.verkeer.rijdt or spel.film.bezig: volgt = null; volg_t = 0.0; return
	var jp := _jp(); var jv := _jv(); var U = g.buurt; var bij = null; var a := 9.0
	for w in U.lopers:
		if w.af > 9.0 or not vrij(w): continue
		var d: Vector2 = jp - w.p; var af := d.length()
		if af < .62 and jv.length() > 2.2 and -d.normalized().dot(jv.normalized()) > .4 and klok > w.deel.get("au_na", 0.0):      # je loopt hem omver, bijna
			w.deel["au_na"] = klok + 6.0; w.deel["spring"] = [-d.normalized(), .5]; zeg(w, "st_au"); zeg_t = 4.0; g.sfx.speel("dreun0", w.n.position + Vector3(0, 1.2, 0), -12); continue
		if g.jebbe.ligt() and af < 6.0 and not w.vast and klok > w.deel.get("help_na", 0.0): w.deel["help_na"] = klok + 60.0; w.deel["stuurt"] = _buigt.bind({"t": 6.0}); zeg(w, "st_help"); continue
		if zeg_t < 0.0 and af < 3.2 and (spel.geweld.bebloed > .35 or g.jebbe.gewond() > .45) and klok > w.deel.get("bloed_na", 0.0) and not spel.geweld.mes_uit: w.deel["bloed_na"] = klok + 200.0; w.deel["schrik"] = .8; w.deel["let_op"] = g.jebbe.position + Vector3(0, 1.2, 0); zeg(w, "st_bloed"); zeg_t = 12.0; continue
		if af < 1.5 and jv.length() < .3 and d.normalized().dot(w.dir) > .5: w.deel["voor_t"] = w.deel.get("voor_t", 0.0) + dt
		elif w.deel.has("voor_t"): w.deel.erase("voor_t")
		if w.deel.get("voor_t", 0.0) > 2.6 and zeg_t < 0.0 and spel.keuzes.is_empty(): w.deel["voor_t"] = -14.0; zeg(w, "st_iets" if w.vast or randf() < .5 else "st_langs"); zeg_t = 6.0
		if not w.vast and w.v > .5 and w.dir.dot(d.normalized()) < -.55 and jv.length() > .5 and jv.normalized().dot(w.dir) > .6 and af < a: a = af; bij = w
	if bij == null:
		volg_t = maxf(0.0, volg_t - dt * 1.5)
		if volg_t <= 0.0: volgt = null
	elif bij != volgt and volg_t < 3.0: volgt = bij; volg_t = 0.0
	if volgt != null and is_instance_valid(volgt.n) and volgt in U.lopers and vrij(volgt):
		if bij == volgt: volg_t += dt
		var w = volgt
		if volg_t > 9.0 and fmod(volg_t, 4.0) < 1.3: w.deel["let_op"] = g.jebbe.position + Vector3(0, 1.6, 0)
		if volg_t > 15.0 and not w.deel.has("haast"): w.deel["haast"] = 1; w.v0 *= 1.35
		if volg_t > 24.0 and w.deel.haast == 1: w.deel["haast"] = 2; w.deel["stuurt"] = _buigt.bind({"t": 3.6, "kijk": true}); zeg(w, "st_volg")
		if volg_t > 38.0 and w.deel.haast == 2: w.deel["haast"] = 3; zeg(w, "st_volg2"); Geb.zet(w, "bel"); w.v0 = maxf(w.v0, 2.4); if w.deel.has("leven") and spel.leven.deuren.size(): spel.leven.naar_huis(w)
func _buigt(x, dt: float, q: Dictionary) -> void:
	## blijft even bij je staan
	q.t -= dt; sta(x, dt, _jp() - x.p); if not q.has("kijk"): x.deel["buig"] = lerpf(x.deel.get("buig", 0.0), .45, 1.0 - exp(-dt * 3.0))
	if q.t <= 0.0: x.deel["buig"] = 0.0; x.deel.erase("stuurt"); x.stil = 0.0
func _poot(x, dt: float, q: Dictionary) -> void:
	## de hond moet even. Het baasje kijkt de andere kant op
	q.t -= dt; sta(x, dt, x.dir); var h = x.hond; if h == null: x.deel.erase("stuurt"); return
	if q.t < 4.2 and q.t > .8:
		h.til_wil = 1.0
		if q.t < 3.6 and not q.has("p"): var zij := Vector2(-h.dir.y, h.dir.x) * signf(h.POOT[2].x) * .22; var v := Vector3(h.p.x + zij.x - h.dir.x * -.10, 0, h.p.y + zij.y); v.y = Wereld.hoogte(v) + .01; q["p"] = spel.overal.plas(v, Color(.62, .52, .18, .45)); spel.scheet.straks.append([60.0, preload("res://scripts/nl_vies.gd")._op.bind(q.p.get_instance_id())])
		if q.has("p") and is_instance_valid(q.p): preload("res://scripts/nl_vies.gd").groei(q.p, dt * .05, .16)
	else: h.til_wil = 0.0
	if q.t <= 0.0: x.deel.erase("stuurt"); x.stil = 0.0; x.deel["poot_na"] = klok + randf_range(45.0, 120.0)
# ------------------------------------------------------------------ iemand veegt zijn stoep
func _vegers() -> void:
	if g.dag.uur < 8.0 or g.dag.uur > 18.5 or g.nat > .2: return
	for w in g.buurt.lopers:
		if w.vast and w.soort == "armen" and w.deel.has("vak") and not w.deel.has("bezem") and not w.deel.has("geen") and w.baas == 0:
			if w.id % 2: w.deel["geen"] = true; continue
			if w.af < 30.0 and g.cam.is_position_in_frustum(Vector3(w.p.x, 1, w.p.y)): continue
			w.soort = "veeg"; Geb.bezem(w); Geb.zet(w, "veeg")
# ------------------------------------------------------------------ het bankje in de abri
var zit = null; var zit_p := Vector3.ZERO; var zit_y := 0.0
func plaatsen(k: Vector2i) -> Array:
	## [plek, kijkrichting] van de drie zitplaatsen in het bushokje van dit vak
	var u := []; if not g.wereld.vakken.has(k) or g.wereld.vakken[k].s != "hoofd": return u
	var b := Basis(Vector3.UP, -PI / 2); for x in [-1.15, -.40, .35]: u.append([Vector3(k.x * 60.0 + 8.6, 0, k.y * 120.0 + 14.0) + b * Vector3(x, 0, -.30), b * Vector3(0, 0, 1)])
	return u
func _bezet(p: Vector3) -> bool: return g.buurt.lopers.any(func(w): return w.soort == "zit" and w.p.distance_to(Vector2(p.x, p.z)) < .4) or zit != null and zit_p.distance_to(p) < .4
func _zitters() -> void:
	if g.dag.uur < 6.5 or g.dag.uur > 23.0: return
	var c := Vector2i(roundi(g.jebbe.position.x / 60.0), roundi(g.jebbe.position.z / 120.0))
	for dx in range(-1, 2): for dz in range(-1, 2):
		var k := c + Vector2i(dx, dz); var l := plaatsen(k); if l.is_empty() or g.wereld.vakken[k].has("abri"): continue
		var af: float = l[0][0].distance_to(g.jebbe.position); if af > 85.0 or af < 60.0 and g.cam.is_position_in_frustum(l[1][0] + Vector3(0, 1, 0)) and klok > 3.0 or af < 12.0: continue
		g.wereld.vakken[k]["abri"] = true; l.shuffle()
		for i in randi() % 3:
			var n: String = g.buurt._naam(); if n == "": continue
			var w = g.buurt._maak_loper(n, randi(), ""); w.vast = true; w.soort = "zit"; w.p = Vector2(l[i][0].x, l[i][0].z); w.dir = Vector2(l[i][1].x, l[i][1].z); w.h = Wereld.hoogte(l[i][0]); w.deel["vak"] = k; g.buurt.lopers.append(w); g.buurt._houding(w, .016); w.n.position = Vector3(w.p.x, w.h, w.p.y); w.n.rotation.y = atan2(-w.dir.x, -w.dir.y)
func wat() -> Array:
	if zit != null: return ["sz_op", "E   opstaan"]
	if not g.jebbe.kan_iets() or g.verkeer.rijdt: return []
	for q in plaatsen(Vector2i(roundi(g.jebbe.position.x / 60.0), roundi(g.jebbe.position.z / 120.0))): if q[0].distance_to(g.jebbe.position) < 1.0 and not _bezet(q[0]): return ["sz_zit", "E   even zitten"]
	return []
func doe(k: String) -> void:
	if k == "sz_op": _op(); return
	for q in plaatsen(Vector2i(roundi(g.jebbe.position.x / 60.0), roundi(g.jebbe.position.z / 120.0))): if q[0].distance_to(g.jebbe.position) < 1.0 and not _bezet(q[0]): zit = q; zit_p = q[0]; zit_y = atan2(-q[1].x, -q[1].z); g.jebbe.plaats(zit_p, zit_y); g.vorig_p = Vector3.INF; return
func _op() -> void:
	if zit == null: return
	var p: Vector3 = g.wereld.duw_stil(zit_p + (zit[1] as Vector3) * .75, .3); zit = null; g.jebbe.zit = false; g.jebbe.rotation = Vector3.ZERO; g.jebbe.plaats(Vector3(p.x, 0, p.z), zit_y); g.vorig_p = Vector3.INF
var lijf = null
func _jij_zit() -> void:
	if zit == null: return
	var j = g.jebbe
	if j.wil.move.length() > .3 or j.ligt() or not j.kan_iets() or g.verkeer.rijdt or spel.film.bezig: _op(); return
	if lijf == null: lijf = Loperlijf.new(); lijf.mens = preload("res://scripts/nl_mens.gd").new(); lijf.mens.leen(j.J, j.maat)
	var c = lijf.mens; var kl: float = klok; j.position = zit_p; j.yaw = zit_y; var kd: float = clampf(rad_to_deg(wrapf(g.cy - zit_y, -PI, PI)), -70, 70); var ad := sin(kl * 1.5)
	c.romp(Vector3(0, .575, .05), Vector3(7, 0, 0), Vector3(ad * .4 - 2.0, kd * .08, 0), Vector3(ad * .7 - 5.0, kd * .14, 0), Vector3(rad_to_deg(g.cp) * .4, kd, 0))
	for i in 2: var s := -1.0 if i == 0 else 1.0; c.been(i, Vector3(s * .12, .088, -.42), Vector3(s * .12, 1.0, -1), Basis(Vector3.UP, -s * .14)); c.arm(i, Vector3(s * .12, .655, -.27) * j.maat, Vector3(s, -.5, .4), preload("res://scripts/nl_mens.gd").handstand(i, Vector3(-s * .25, -.12, -1), Vector3(0, -1, 0)))
	c.klaar(); var T := Transform3D(Basis(Vector3.UP, zit_y), zit_p); j.transform = T; j.zit = true; var sk: Skeleton3D = j.skel; const P := preload("res://scripts/fighter.gd").PARENT; const H := preload("res://scripts/fighter.gd").HULP
	for i in 17: j.B[i] = c.B[i]; var pb: Basis = c.B[P[i]] if P[i] >= 0 else Basis(); sk.set_bone_pose_rotation(i, (pb.transposed() * c.B[i]).get_rotation_quaternion())
	sk.set_bone_pose_position(0, c.heup); var loc: Array[Vector3] = c.loc.duplicate(); j.hips_pos = c.heup; for i in 17: j.jp[i] = T * (loc[i] * j.maat)
	j._hulpbotten(); j._losse_botten(0.0); j._arm(loc); j._vingers(); for i in 12: sk.set_bone_pose_position(17 + i, loc[H[i]]); sk.set_bone_pose_rotation(17 + i, j.HB[i].get_rotation_quaternion())
class Loperlijf: var mens
# ------------------------------------------------------------------ een bal op straat
class Bal extends Node3D:
	var v := Vector3.ZERO; var r := .11; var rust := 0.0; var mi: MeshInstance3D; var laatst := 0.0
	func maak() -> void:
		mi = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 32; s.rings = 18; mi.mesh = s; add_child(mi); var m := ShaderMaterial.new(); m.shader = Shader.new()
		m.shader.code = "shader_type spatial; varying vec3 q; void vertex(){ q=normalize(VERTEX); } void fragment(){ float p=1.618034; vec3 n[6]={normalize(vec3(0,1,p)),normalize(vec3(0,1,-p)),normalize(vec3(1,p,0)),normalize(vec3(1,-p,0)),normalize(vec3(p,0,1)),normalize(vec3(-p,0,1))}; float a=0.,b=0.; for(int i=0;i<6;i++){ float d=abs(dot(q,n[i])); if(d>a){ b=a; a=d; } else b=max(b,d); } float vijf=smoothstep(.936,.944,a); float naad=1.-smoothstep(.0,.012,abs(a-b)); vec3 k=mix(vec3(.72,.71,.68),vec3(.03),vijf); k=mix(k,vec3(.18),naad*.7*(1.-vijf)); ALBEDO=k; ROUGHNESS=.55; SPECULAR=.4; }"
		mi.material_override = m
func bal(p: Vector3) -> Bal: var b := Bal.new(); b.maak(); g.wereld.add_child(b); b.position = p + Vector3(0, b.r, 0); ballen.append(b); return b
func _bal(dt: float) -> void:
	if ballen.is_empty(): bal(Vector3(3.9, Wereld.hoogte(Vector3(3.9, 0, 27.0)), 27.0)); bal(Vector3(6.4, Wereld.hoogte(Vector3(6.4, 0, 71.0)), 71.0))
	for i in ballen.size():
		var b: Bal = ballen[i]; b.laatst += dt; var jp := _jp(); var p := Vector2(b.position.x, b.position.z); if p.distance_to(jp) > 70.0: continue
		var gr := Wereld.hoogte(b.position) + b.r; var laag: bool = b.position.y < gr + .25
		# jij
		if not g.verkeer.rijdt and laag and p.distance_to(jp) < .42 and b.laatst > .25 and not g.jebbe.ligt():
			var jv := _jv(); if jv.length() > .4: _trap(i, (p - jp).normalized().lerp(jv.normalized(), .7).normalized() * (jv.length() * 1.7 + 1.2), jv.length() * .55); if true: spel.meld("straat", {"a": "bal", "i": i, "p": b.position, "v": b.v})
		# een voorbijganger trapt hem terug
		if laag and b.v.length() < 7.0: for w in g.buurt.lopers: if w.af < 40.0 and w.p.distance_to(p) < .5 and b.laatst > .6 and vrij(w):
			var naar := jp - p; if w.mens.naam in ["truus", "henk"] and randf() < .5: _trap(i, w.dir * 2.0, .4)
			else: _trap(i, naar.normalized().rotated(randf_range(-.2, .2)) * clampf(naar.length() * .9, 3.0, 9.0), 1.6)
			if zeg_t < 0.0: zeg(w, "st_bal"); zeg_t = 9.0
			break
		if b.v.length() < .05 and absf(b.position.y - gr) < .01: continue
		b.v.y -= 9.8 * dt; var n: Vector3 = b.position + b.v * dt; var u: Vector3 = g.wereld.duw_uit(n, b.r); var te := Vector3(u.x - n.x, 0, u.z - n.z)
		if te.length() > .0005: var no := te.normalized(); var vn := b.v.dot(no); n.x = u.x; n.z = u.z; if vn < 0.0: b.v -= no * vn * 1.62; if vn < -1.5: g.sfx.speel("dreun0", n, -16 - 2.0 * maxf(0.0, 4.0 + vn), 1.9)
		for a in g.verkeer.wagens:
			if a.af > 60.0 or (a.vel.length() if a.los else a.v) < 1.0: continue
			var l: Vector2 = g.verkeer._lokaal(a, Vector2(n.x, n.z)); if absf(l.x) < a.M.W + b.r and absf(l.y) < a.M.L + b.r and n.y < 1.3: var av: Vector2 = a.vel if a.los else a.fwd * a.v; b.v = Vector3(av.x * 1.25, 2.0 + av.length() * .15, av.y * 1.25); g.sfx.speel("dreun0", n, -6, 1.6)
		gr = Wereld.hoogte(n) + b.r
		if n.y < gr:
			n.y = gr; if b.v.y < -1.0: g.sfx.speel("dreun0", n, clampf(-26.0 - b.v.y * 2.5, -26, -8), 2.0); b.v.y *= -.58
			else: b.v.y = 0.0
			var e := .35; var hel := Vector3(Wereld.hoogte(n + Vector3(-e, 0, 0)) - Wereld.hoogte(n + Vector3(e, 0, 0)), 0, Wereld.hoogte(n + Vector3(0, 0, -e)) - Wereld.hoogte(n + Vector3(0, 0, e))) / (2.0 * e); b.v += hel * 6.0 * dt; b.v.x *= exp(-dt * .75); b.v.z *= exp(-dt * .75); if Vector2(b.v.x, b.v.z).length() < .12 and hel.length() < .02: b.v.x = 0.0; b.v.z = 0.0
		var vl := Vector3(b.v.x, 0, b.v.z); if vl.length() > .02: b.mi.global_rotate(Vector3.UP.cross(vl).normalized(), vl.length() * dt / b.r)
		b.position = n
func _trap(i: int, v: Vector2, op: float) -> void: var b: Bal = ballen[i]; b.v = Vector3(v.x, op, v.y); b.laatst = 0.0; g.sfx.speel("dreun0", b.position, -9, 1.7)
func gebeurt(d: Dictionary, wie: int) -> void:
	if str(d.get("a", "")) != "bal" or wie == spel.ik(): return
	var i := int(d.get("i", -1)); if i < 0 or i >= ballen.size() or not d.get("p") is Vector3 or not d.get("v") is Vector3 or not (d.p as Vector3).is_finite() or not (d.v as Vector3).is_finite(): return
	ballen[i].position = d.p; ballen[i].v = (d.v as Vector3).limit_length(20.0); ballen[i].laatst = 0.0
