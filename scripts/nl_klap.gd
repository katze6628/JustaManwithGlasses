extends Node
## Na een botsing met iemand anders: stapt de bestuurder boos uit, of zit hij klem en smeekt hij om hulp?
const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
const NAMEN := preload("res://scripts/nl_mens.gd").IEDEREEN
var g; var spel; var l := {}; var proef := -1.0      # wagen -> stand; proef: dobbelsteen vastzetten in een test
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: var r = g.verkeer.rijdt; return r.midden() if r else Vector2(g.jebbe.position.x, g.jebbe.position.z)
func klem(w) -> bool: return l.has(w) and l[w].st == "klem"
func na(dt: float) -> void:
	for w in g.verkeer.wagens:
		if w.has_meta("geraakt") and not l.has(w) and not w.speler and not w.op_afstand and w.af < 40.0: _begin(w)
	for w in l.keys():
		if not is_instance_valid(w.n) or not w in g.verkeer.wagens: l.erase(w); continue
		_tik(w, l[w], dt)
func _begin(w) -> void:
	if not w.bestuurd or w.chauf == null: w.remove_meta("geraakt"); return
	if w.vel.length() > .5 or w.zacht and w.zacht.actief: return
	var dv: float = w.get_meta("geraakt"); var x := proef if proef >= 0.0 else randf()
	if dv < .9: w.remove_meta("geraakt"); return
	l[w] = {"st": "klem" if dv > 9.0 or dv > 6.5 and x < .45 else "boos", "t": 1.0 + x * 1.2, "i": 0, "dv": dv, "n": w.chauf_n, "L": null, "duur": 0.0, "val": x > .88}
	w.houd = 1e6; w.hand = true
	if l[w].st == "klem": _gewond(w, l[w])
func _gewond(w, q: Dictionary) -> void:
	w.slot = false; spel.praatjes.zag("aanrijden", w.midden(), q.n); var m = w.chauf; m.eigen_huid(); m.huidletsel([Vector4(.030, 1.690, -.092, .030), Vector4(-.028, 1.628, -.098, .024)], [Vector4(.9, 1.0, 1.2, .10), Vector4(.8, .6, 1.0, .10)])
func _tik(w, q: Dictionary, dt: float) -> void:
	q.t -= dt; q.duur += dt; w.houd = 1e6
	match q.st:
		"klem":
			if w.chauf == null:
				if w.af < 36.0 and q.duur > 3.0 and not w.bestuurd: l.erase(w)      # is eruit gehaald
				return
			w.chauf.schrikt = .8; w.kijk = lerpf(w.kijk, sin(g.klok * 1.7) * 26.0, 1.0 - exp(-dt * 3.0))
			if q.t <= 0.0 and w.af < 26.0 and g.roof.bezig == null:
				var k := "au_klem%d" % (q.i % 3); q.i += 1; Stem.speel("%s_%s" % [k, q.n], w.chauf, 1.2, 3.0); if w.af < 12.0: g.rijder.zeg("%s: \"%s\"" % [str(q.n).capitalize(), T.LOSZIN[k]], 4.5)
				q.t = randf_range(5.5, 9.0) + q.i * .6
		"boos":
			if w.chauf == null: l.erase(w); return      # intussen al uit de auto gehaald of gestolen
			if q.t <= 0.0: _stap_uit(w, q)
		"buiten":
			if q.L == null or not is_instance_valid(q.L.n) or not q.L in g.buurt.lopers: l.erase(w)
func _stap_uit(w, q: Dictionary) -> void:
	var ri := Vector2(-w.fwd.y, w.fwd.x); var p := Vector2.INF
	for k in [-1.0, 1.0]:
		var z: Vector2 = w.midden() + ri * k * (w.M.W + .50) - w.fwd * (w.M.deur[1] - .3); var v: Vector3 = g.wereld.duw_stil(Vector3(z.x, 0, z.y), .26)
		if Vector2(v.x, v.z).distance_to(z) < .15 and Wereld.droog(Vector3(z.x, 0, z.y)) > g.buurt.NAT: p = z; break
	if p == Vector2.INF: q.t = 4.0; q.i += 1; if q.i > 4: l.erase(w); w.remove_meta("geraakt")
	if p == Vector2.INF: return
	var m = w.chauf; var ja = m.mi.get_instance_shader_parameter("jas"); var br = m.mi.get_instance_shader_parameter("broek"); w.chauf = null; w.bestuurd = false; m.queue_free(); g.roof.deur(w, 1.0); get_tree().create_timer(1.4).timeout.connect(func(): if w in g.verkeer.wagens: w.deur_d = 0.0)
	var L = g.buurt._maak_loper(q.n, w.id, ""); L.p = p; L.dir = (_jp() - p).normalized(); L.vast = false; L.h = Wereld.hoogte(Vector3(p.x, 0, p.y)); L.deel["nat_t"] = 1e9
	for y in [L.mens.mi, L.mens.ver_]:
		if ja is Vector4: y.set_instance_shader_parameter("jas", ja)
		if br is Vector4: y.set_instance_shader_parameter("broek", br)
	if ja is Vector4 and br is Vector4: L.n.set_meta("kleding", [Color(ja.x, ja.y, ja.z), ja.w, Color(br.x, br.y, br.z)])
	g.buurt.lopers.append(L); g.buurt._houding(L, .016); L.n.position = Vector3(p.x, L.h, p.y); g.net.mensen.neem(L); q.L = L; q.st = "buiten"; q.t = .8; q.i = 0; q.duur = 0.0; L.deel["klap"] = w; L.deel["stuurt"] = _boos; g.sfx.speel("deur", Vector3(p.x, 1, p.y), 0)
	g.rijder.zeg("%s stapt uit." % str(q.n).capitalize(), 2.5)
func _boos(L, dt: float) -> void:
	var w = L.deel.get("klap"); if w == null or not l.has(w): _klaar(L); return
	var q: Dictionary = l[w]; q.t -= dt; L.klok += dt; var r = g.verkeer.rijdt; var doel := _jp(); var ruimte := 1.25
	if r: var ri := Vector2(-r.fwd.y, r.fwd.x); doel = r.midden() - ri * (r.M.W + .35) - r.fwd * r.M.voor * -.1; ruimte = .75      # naar jouw raampje
	var d: Vector2 = doel - L.p; var af := d.length(); var naar := d / maxf(af, .01)
	if af > 16.0 or q.duur > 45.0: _klaar(L); return      # je rijdt weg, of hij is uitgeraasd
	if r and af > .6:      # niet door de auto heen: eerst om de neus of kont
		var om: Vector2 = g.buurt._om_auto(L, doel); naar = (om - L.p).normalized()
	L.v = move_toward(L.v, 0.0 if af < ruimte else 1.75, dt * 4.0); L.p = g.buurt.stap(L.p, L.p + naar * L.v * dt); var kijk: Vector2 = (_jp() - L.p).normalized() if af < 2.5 else naar
	L.dir = L.dir.slerp(kijk, 1.0 - exp(-dt * 7.0)).normalized(); L.h = lerpf(L.h, Wereld.hoogte(Vector3(L.p.x, 0, L.p.y)), 1.0 - exp(-dt * 12.0)); var praat: float = Stem.mond(L.n)
	L.deel["graai"] = lerpf(L.deel.get("graai", 0.0), (.32 + .30 * sin(L.klok * 6.0)) if praat > .05 else 0.0, 1.0 - exp(-dt * 8.0)); g.buurt._houding(L, dt); L.n.position = Vector3(L.p.x, L.h, L.p.y); L.n.rotation = Vector3(0, atan2(-L.dir.x, -L.dir.y), 0)
	if q.t > 0.0 or af > 7.0: return
	if q.i < 3: _zeg(L, "au_boos%d" % ((q.i + w.id) % 3), q.n); q.i += 1; q.t = 4.6; return
	if q.val and af < 2.4: _val_aan(L, q); return
	g.rijder.zeg("%s maakt een foto van je kenteken." % str(q.n).capitalize() if r else "%s schudt het hoofd en pakt zijn telefoon." % str(q.n).capitalize(), 4.0); _klaar(L)
func _zeg(L, k: String, n: String) -> void: Stem.speel("%s_%s" % [k, n], L.n, 1.6, 4.0); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), T.LOSZIN[k]], 4.0)
func _val_aan(L, q: Dictionary) -> void:
	_zeg(L, "au_val", q.n); var r = g.verkeer.rijdt
	if r and r == g.rijder.auto and r.vel.length() < 2.0: g.rijder.uitstappen(); if g.verkeer.rijdt == null: g.rijder.zeg("%s rukt je deur open en sleurt je eruit." % str(q.n).capitalize(), 3.5)
	var d: Dictionary = spel.geweld._deel(L); d["moed"] = 1.0; d.st = "vecht"; d.t = .8; L.deel["graai"] = 0.0; L.deel["stuurt"] = spel.geweld._stuur; spel.geweld.strijd = 8.0; _af(L)
func _klaar(L) -> void: _af(L); L.deel.erase("stuurt"); L.deel["graai"] = 0.0; L.deel["nat_t"] = 0.0; spel.leven.bijkomen(L)
func _af(L) -> void:
	var w = L.deel.get("klap"); L.deel.erase("klap")
	if w != null and l.has(w): l.erase(w); if is_instance_valid(w.n) and w.has_meta("geraakt"): w.remove_meta("geraakt")
func bevrijd(w, s) -> void:
	## van nl_roof: de bestuurder is uit het wrak getrokken, voorzichtig dit keer
	var q: Dictionary = l.get(w, {"dv": 9.0, "n": s.naam}); l.erase(w); if w.has_meta("geraakt"): w.remove_meta("geraakt")
	s.set_meta("schuld", true); s.set_meta("straat", true); s.auto_v = q.dv; s._zet("been1", 3, "Onderbeen rechts", "open breuk, klem onder het dashboard", "auto", q.dv); s._zet("borst", 3, "Borstkas", "vier ribben gebroken op het stuur", "auto", q.dv); s._wond(Vector3(.030, 1.690, -.092), .030, .9, 1.0, 1.2); s.plas_doel = maxf(s.plas_doel, .22)
	Stem.speel("au_dank_" + s.naam, s, 1.0, 3.0); g.rijder.zeg("%s: \"%s\"" % [str(s.naam).capitalize(), T.LOSZIN["au_dank"]], 5.0)
