extends Node3D
## Iemand die ligt over je schouder leggen en in een kofferbak stoppen. En er weer uithalen: dat kan altijd.
const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Sloop := preload("res://scripts/nl_sloperij.gd")
var g; var spel; var draagt = null; var u := 0.0; var van: Array = []; var klok := 0.0; var bonk := 3.0; var t := 0.0
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
# punten: 0 heup, 1 hals, 2 hoofd, 3-5 linkerarm, 6-8 rechterarm, 9-11 linkerbeen, 12-14 rechterbeen
const SCHOUDER := [Vector3(.17, 1.50, -.05), Vector3(.17, 1.12, .27), Vector3(.17, .93, .33), Vector3(.35, 1.10, .24), Vector3(.37, .84, .31), Vector3(.33, .60, .33), Vector3(-.01, 1.10, .24), Vector3(.00, .84, .33), Vector3(.05, .60, .34), Vector3(.26, 1.48, -.09), Vector3(.25, 1.18, -.36), Vector3(.24, .78, -.32), Vector3(.08, 1.48, -.09), Vector3(.10, 1.17, -.38), Vector3(.11, .77, -.35)]
const BAK := [Vector3(-.10, .13, -.04), Vector3(.40, .15, -.10), Vector3(.62, .15, -.02), Vector3(.36, .06, -.02), Vector3(.24, .08, .20), Vector3(.44, .10, .26), Vector3(.36, .32, -.08), Vector3(.20, .28, .14), Vector3(.38, .20, .24), Vector3(-.12, .06, .02), Vector3(-.02, .08, .28), Vector3(-.40, .08, .26), Vector3(-.12, .24, .0), Vector3(-.08, .26, .30), Vector3(-.46, .20, .24)]
func in_bak(s) -> bool: return s.has_meta("bak")
func _zet(s, T_: Transform3D, V: Array, w: float) -> void:
	var m = s.mens
	for i in 15: var p: Vector3 = T_ * (V[i] as Vector3); m.P[i] = p if w >= 1.0 else (van[i] as Vector3).lerp(p, w) + Vector3(0, .15 * sin(PI * w), 0); m.Q[i] = m.P[i]
	s.position = m.uit_punten(); s.p = Vector2(m.P[0].x, m.P[0].z); s.rest = .5
func til(s) -> void:
	if draagt != null or not is_instance_valid(s) or s.gedragen or spel.ambu.r != null and spel.ambu.r.s == s: return
	g.net.mensen.neem(s); draagt = s; s.gedragen = true; s.set_meta("schuld", true); u = 0.0; van = s.mens.P.duplicate(); g.jebbe._start("oprapen"); g.sfx.speel("blok", g.jebbe.position + Vector3(0, .8, 0), -4, .7); spel.praatjes.zag("slaan", _jp(), s.naam)
	g.rijder.zeg("Je legt %s over je schouder. Dat valt niet mee.      E  neerleggen, of achter een auto: in de kofferbak" % s.naam.capitalize(), 6.0)
func neer() -> void:
	var s = draagt; draagt = null; _handen(false); if s == null or not is_instance_valid(s): return
	_los(s, Vector3(_jp().x, 0, _jp().y) - g.jebbe.global_basis.z * .75)
func _los(s, plek: Vector3) -> void:
	s.gedragen = false; s.remove_meta("bak") if s.has_meta("bak") else null; var v: Vector3 = g.wereld.duw_stil(Vector3(plek.x, 0, plek.z), .4); var d := Vector3(v.x - s.mens.P[0].x, 0, v.z - s.mens.P[0].z); for i in 15: s.mens.P[i] += d; s.mens.Q[i] = s.mens.P[i]
	s.ontdooi(); s.rest = 0.0; s.klaar_ = true; g.sfx.speel("dreun0", v + Vector3(0, .2, 0), -3, .8)
func _auto_bij():
	## de achterkant van een stilstaande auto
	var jp := _jp()
	for w in g.verkeer.wagens:
		if not w.los or w.speler or w.op_afstand or w.vel.length() > .5: continue
		var l: Vector2 = g.verkeer._lokaal(w, jp); if absf(l.x) < w.M.W + .7 and l.y > w.M.L - .9 and l.y < w.M.L + 1.2: return w
	for b: AABB in g.wereld.autos:
		if absf(b.position.x - jp.x) > 7.0 or absf(b.position.z - jp.y) > 7.0: continue
		var q: Dictionary = g.wereld.autos[b]; var c := Vector2(b.get_center().x, b.get_center().z); var f := Vector2(-sin(q.yaw), -cos(q.yaw)); var l := jp - c; var lang: float = maxf(b.size.x, b.size.z) * .5 if not g.wereld.schuin.has(b) else g.wereld.schuin[b][2]
		if -l.dot(f) > lang - .9 and -l.dot(f) < lang + 1.2 and absf(l.dot(Vector2(-f.y, f.x))) < 1.6: return q
	return null
func vol(w) -> bool: return w is not Dictionary and (w.get_meta("klem", "") != "" or lading(w) != null)
func lading(w):
	var s = w.get_meta("lading") if w is not Dictionary and w.has_meta("lading") else null
	return s if s != null and is_instance_valid(s) and s in g.buurt.slacht else null
func inladen(w) -> void:
	if draagt == null: return
	if w is Dictionary: w = g.verkeer.uit_parkeervak(w)
	if vol(w): g.rijder.zeg("Er ligt al iemand. Die knikt je toe.", 3.5); return
	var s = draagt; draagt = null; _handen(false); s.set_meta("bak", w); w.set_meta("lading", s); van = s.mens.P.duplicate(); s.set_meta("in_t", klok); s.set_meta("van", van); g.sfx.speel("deur", w.lijf.global_position + Vector3(0, 1, 0), 2, .8); g.jebbe._start("oprapen")
	g.rijder.zeg("%s past precies. Nou ja. Bijna." % s.naam.capitalize() if not s.dood else "Je legt een deken over %s heen." % s.naam.capitalize(), 4.0)
func uitladen(w) -> void:
	var s = lading(w); w.remove_meta("lading"); if s == null: return
	s.remove_meta("bak"); draagt = s; u = 0.0; van = s.mens.P.duplicate(); g.sfx.speel("deur", w.lijf.global_position + Vector3(0, 1, 0), 2, .8)
func _handen(aan: bool) -> void:
	var j = g.jebbe
	if not aan: j.hand_w = 0.0; for i in 2: j.hand_doel[i] = Vector3.ZERO
func na(dt: float) -> void:
	klok += dt
	if draagt != null:
		if not is_instance_valid(draagt) or not draagt in g.buurt.slacht: draagt = null; _handen(false)
		elif g.jebbe.ligt() or g.verkeer.rijdt or spel.fiets.rit or spel.film.bezig: neer()
		else:
			var j = g.jebbe; u = minf(1.0, u + dt * 1.3); j.snelheid = minf(j.snelheid, 1.25); var Tj := Transform3D(Basis(Vector3.UP, j.yaw), g.houder.global_position + Vector3(j.position.x, 0, j.position.z) * Vector3(1, 0, 1) - Vector3(g.houder.global_position.x, 0, g.houder.global_position.z)); Tj.origin.y += .012 * sin(klok * 7.0) * float(j.last_v.length() > .2); _zet(draagt, Tj, SCHOUDER, smoothstep(0.0, 1.0, u))
			var hv := Vector3(0, g.houder.position.y, 0); j.hand_w = move_toward(j.hand_w, .95, dt * 3.0); j.hand_doel[1] = Tj * Vector3(.20, 1.24, -.40) - hv; j.hand_doel[0] = Tj * Vector3(.04, 1.30, -.38) - hv
	for s in g.buurt.slacht:
		if not s.has_meta("bak"): continue
		var w = s.get_meta("bak")
		if not is_instance_valid(w.n) if w != null else true: _los(s, Vector3(s.p.x, 0, s.p.y)); continue
		if not w in g.verkeer.wagens:
			if spel.sloop.w != w: _los(s, Vector3(s.p.x, 0, s.p.y))
			continue
		var k: float = clampf((klok - s.get_meta("in_t", 0.0)) * 1.6, 0, 1); van = s.get_meta("van"); var M: Dictionary = w.M; var tr := .02 * sin(klok * 9.0) * float(not s.dood and s.bewust > .5 and sin(klok * .7) > .4); _zet(s, w.lijf.global_transform * Transform3D(Basis(), Vector3(tr, M.gord - .38, Sloop.bak(M))), BAK, k)
		if s.dood or s.bewust < .5: continue
		bonk -= dt
		if bonk < 0.0: bonk = randf_range(4.0, 11.0); g.sfx.speel("dreun1", w.lijf.global_position + Vector3(0, .8, 0), 1, .8); if randf() < .35 and Stem.st("kb_hallo_" + s.naam): Stem.speel("kb_hallo_" + s.naam, w.lijf, .8, -6.0); g.rijder.zeg("Uit de kofferbak: \"%s\"" % T.KLEM.hallo, 3.5) if w.af < 6.0 else null
func menu(l: Array) -> void:
	if draagt != null or not spel.geweld._vrij(): return
	var s = g.roof._slachtoffer(); if s == null or s.gedragen or s.kop_af: return
	l.append(["Over je schouder leggen", til.bind(s)])
func wat() -> Array:
	if g.verkeer.rijdt or spel.film.bezig: return []
	var w = _auto_bij() if draagt != null or g.jebbe.kan_iets() else null
	if draagt != null: return ["la_in", "E   in de kofferbak leggen"] if w != null else ["la_neer", "E   neerleggen"]
	if w != null and w is not Dictionary and lading(w) != null: return ["la_uit", "E   kofferbak openen"]
	return []
func doe(k: String) -> void:
	match k:
		"la_neer": neer()
		"la_in": var w = _auto_bij(); if w != null: inladen(w)
		"la_uit": var w = _auto_bij(); if w != null: uitladen(w)
