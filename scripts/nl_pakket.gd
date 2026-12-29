extends Node3D
## De pakketbezorger. Een busje stopt in de straat, iemand loopt met een doos naar een voordeur, belt aan en rijdt weer door.
## Het pakje blijft liggen tot de bewoner het pakt. Of jij.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd")
const PAARS := Color(.16, .05, .24); const JAS := Color(.20, .06, .30); const BROEK := Color(.05, .05, .06)
const INHOUD := ["Elf linkerschoenen. Allemaal maat 43.", "Een doos met een kleinere doos erin. Daarin zit het bonnetje van de grote doos.", "Een tuinkabouter die sprekend op de bezorger lijkt.", "Een brief. 'Bedankt dat u dit pakje heeft gestolen. Wij rekenden erop.'", "Twaalf kilo kattenbrokken. In deze straat woont geen kat.", "Een bril. Jouw sterkte.", "Een ingelijste foto van deze voordeur. Vandaag gemaakt.", "Een zak aarde. Er zit een kies in.", "Een handleiding voor een broodrooster. Alleen hoofdstuk zes: 'Als hij terugpraat.'", "Een regenjas in kindermaat, voor een hond, met de naam Gerard erop.", "Vierhonderd visitekaartjes van iemand die Ronald heet en nergens van is.", "Een wekker die al afgaat. Al dagen, zo te horen.", "Een pakje. Geadresseerd aan jou. Bezorgdatum: morgen."]
var g; var spel; var r = null; var t := 0.0; var wacht := 50.0; var dozen: Array = []; static var _d: Mesh
func start(m, s) -> void: g = m; spel = s; wacht = randf_range(35.0, 90.0)
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func _baas() -> bool: return not g.net.aan() or g.net.is_host()
static func doos() -> Node3D:
	var n := Node3D.new()
	for q in [[Vector3.ZERO, Vector3(.38, .24, .28), Color(.42, .29, .16)], [Vector3(0, .002, 0), Vector3(.384, .244, .05), Color(.55, .43, .28)], [Vector3(.10, .122, .07), Vector3(.13, .003, .09), Color(.78, .78, .74)]]:
		var x := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[1]; x.mesh = b; x.position = q[0]; var m := StandardMaterial3D.new(); m.albedo_color = q[2]; m.roughness = .85; x.material_override = m; x.visibility_range_end = 70.0; n.add_child(x)
	return n
func bestel() -> bool:
	## zoek een voordeur in de buurt en stuur er iemand heen
	var jp := _jp(); var l: Array = []
	for k in g.wereld.deuren: for d in g.wereld.deuren[k]: if is_instance_valid(d.huis) and d.recht and d.s.distance_to(jp) > 12.0 and d.s.distance_to(jp) < 60.0 and not dozen.any(func(q): return q.d.p == d.p): l.append(d)
	if l.is_empty(): return false
	var d: Dictionary = l[randi() % l.size()]; var w = spel.ambu.stuur_wagen(d.s, PAARS, 1.0); if w == null: return false
	r = {"d": d, "w": w, "st": "rijdt", "t": 0.0, "L": null}; return true
func na(dt: float) -> void:
	for q in dozen.duplicate():
		q.t += dt
		if _baas() and q.t > q.duur and q.d.p.distance_to(_jp()) > 9.0: _weg(q, true)
		elif q.d.p.distance_to(_jp()) > 190.0: _weg(q, false)
	if r == null:
		wacht -= dt
		if wacht > 0.0 or not _baas(): return
		wacht = 15.0; var u: float = g.dag.uur
		if u < 9.0 or u > 21.0 or g.verkeer.rijdt and g.verkeer.rijdt.vel.length() > 9.0: return
		if bestel(): wacht = randf_range(150.0, 330.0)
		return
	var w = r.w; var L = r.L; r.t += dt
	if not w in g.verkeer.wagens or w.speler or w.los and (r.st in ["rijdt", "weg"] or w.pos.distance_to(r.sta) > 1.0) or L and (not L in g.buurt.lopers or L.deel.get("stuurt") != Callable(self, "_stuur")): _stop(); return
	if g.net.aan() and w.v > .02 and Engine.get_process_frames() % 4 == 0: g.net.ambu(w)
	match r.st:
		"rijdt":
			if w.v < .1 and g.verkeer.tot_halt(w) < 1.6 or w.stil > 12.0 and w.f.distance_to(r.d.s) < 25.0: _uit()
			elif r.t > 90.0: _stop()
		"stoep": if L.deel.get("am_er", false) or r.t > 25.0: _naar("deur")
		"deur": if L.deel.get("am_er", false) or r.t > 9.0: _naar("bel"); g.sfx.speel("bel_deur", Vector3(r.d.bel.x, 1.2, r.d.bel.y), -2); _zeg(L, "pk_bel%d" % (randi() % 2))
		"bel": if r.t > 4.2: _naar("leg"); _zeg(L, "pk_weg%d" % (randi() % 2)) if randf() < .8 else null
		"leg":
			L.deel["buig"] = smoothstep(0.0, .7, r.t) * (1.0 - smoothstep(1.2, 1.9, r.t)) * 1.1
			if r.t > .9 and r.has("box"): r.box.queue_free(); r.erase("box"); L.deel.erase("draagt"); _leg(r.d); if g.net.aan(): spel.meld("pak", {"a": "ligt", "p": r.d.p, "s": r.d.s})
			if r.t > 2.0: L.deel["buig"] = 0.0; _naar("terug")
		"terug": if L.deel.get("am_er", false) or r.t > 9.0: _naar("bus")
		"bus":
			if L.deel.get("am_er", false) or r.t > 25.0:
				if w.pos.distance_to(r.sta) > .35 or absf(w.fwd.angle_to(r.sta_f)) > .06: _stop(); return      # de bus is van zijn plek geduwd: hij staat verkeerd voor de weg en blijft hier
				g.buurt._weg(L); r.L = null; g.sfx.speel("deur", Vector3(w.f.x, 1, w.f.y), 0); w.los = false; w.bestuurd = true; w.v = 0.0; w.a = 0.0; w.gas = 0.0; w.hand = false; w.chauf_weg = false; w.halt = {}; w.stil = 0.0; r.st = "weg"; r.t = 0.0
		"weg":
			if w.af > 140.0 or r.t > 40.0: w.spoed = false; g.net.ambu_weg(w) if g.net.aan() else null; r = null
func _naar(st: String) -> void:
	r.st = st; r.t = 0.0; var d: Dictionary = r.L.deel; d["am_er"] = false; d.erase("weg"); d.erase("best"); d["klem"] = 0.0; d["zk"] = 0.0
func _zeg(L, k: String) -> void: Stem.speel("%s_%s" % [k, L.mens.naam], L.n, 1.5, 2.0); if L.af < 14.0: g.rijder.zeg("Bezorger: \"%s\"" % T.PAK[k], 3.5)
func _uit() -> void:
	var w = r.w; var n: String = g.buurt._naam()
	if n == "": _stop(); return
	var ri := Vector2(-w.fwd.y, w.fwd.x); var p: Vector2 = w.midden() - ri * (w.M.W + .42) - w.fwd * -.9; w.chauf_weg = true; g.verkeer.botsen.maak_los(w); w.vel = Vector2.ZERO; w.gw = 0.0; w.bestuurd = false; r["sta"] = w.pos; r["sta_f"] = w.fwd; g.sfx.speel("deur", Vector3(p.x, 1, p.y), 0)
	var L = g.buurt._maak_loper(n, w.id, ""); g.buurt._weg_kleding(L, JAS, 2.0, BROEK); L.p = g.buurt.stap(p, p); L.dir = (r.d.s - p).normalized(); L.vast = false; L.gang = "loop"; L.h = Wereld.hoogte(Vector3(p.x, 0, p.y)); L.deel["nat_t"] = 1e9; L.deel["stuurt"] = _stuur; L.deel["hsv"] = []; L.punten = PackedVector2Array([L.p, r.d.s]); L.i = 1
	g.buurt.lopers.append(L); g.buurt._houding(L, .016); L.n.position = Vector3(L.p.x, L.h, L.p.y); var b := doos(); L.n.add_child(b); r["box"] = b; L.deel["draagt"] = b; r.L = L; _naar("stoep")
func _stuur(L, dt: float) -> void:
	if r == null or r.L != L: L.deel.erase("stuurt"); return
	L.klok += dt; var d: Dictionary = r.d; var w = r.w; var z: Vector2 = d.s; var kijk: Vector2 = d.p
	match r.st:
		"deur", "bel", "leg": z = d.p.lerp(d.s, clampf(.75 / maxf(.8, d.p.distance_to(d.s)), 0, 1))
		"bus": var ri := Vector2(-w.fwd.y, w.fwd.x); z = w.midden() - ri * (w.M.W + .42) + w.fwd * .9; kijk = w.midden()
	spel.ambu.loop(L, z, kijk, 1.9, dt); L.deel["schrik"] = 0.0; g.buurt._houding(L, dt); L.n.position = Vector3(L.p.x, L.h, L.p.y); L.n.rotation = Vector3(0, atan2(-L.dir.x, -L.dir.y), 0)
func _stop() -> void:
	var L = r.L; r.w.spoed = false; r.w.halt = {}; if r.has("box") and is_instance_valid(r.box): r.box.queue_free()
	if L and L in g.buurt.lopers:
		L.deel.erase("draagt")
		if L.deel.get("stuurt") == Callable(self, "_stuur"): L.deel.erase("stuurt"); spel.leven.bijkomen(L)
		if r.w.speler: _zeg(L, "pk_hee"); spel.praatjes.zag("auto", r.w.pos, L.mens.naam)
	r = null
# ------------------------------------------------------------------ het pakje zelf
func _leg(d: Dictionary) -> void:
	var n := doos(); add_child(n); var p: Vector2 = d.p.lerp(d.s, clampf(.38 / maxf(.5, d.p.distance_to(d.s)), 0, 1)); n.position = Vector3(p.x, Wereld.hoogte(Vector3(p.x, 0, p.y)) + .125, p.y); n.rotation.y = randf_range(-.4, .4); dozen.append({"n": n, "d": d, "p": p, "t": 0.0, "duur": randf_range(90.0, 240.0)}); g.sfx.speel("tik", n.position, -2, .7)
func _weg(q: Dictionary, bewoner: bool) -> void:
	if bewoner and q.d.p.distance_to(_jp()) < 30.0: g.sfx.speel("deur", Vector3(q.d.p.x, 1, q.d.p.y), -6)
	q.n.queue_free(); dozen.erase(q); if g.net.aan() and _baas(): spel.meld("pak", {"a": "weg", "p": q.d.p})
func _bij():
	for q in dozen: if q.p.distance_to(_jp()) < 1.5: return q
	return null
func wat() -> Array:
	if not g.jebbe.kan_iets() or g.verkeer.rijdt or spel.geweld.mes_uit: return []
	return ["pk_pak", "E   het pakje pakken"] if _bij() else []
func doe(_k: String) -> void:
	var q = _bij(); if q == null: return
	if g.jebbe.M.CLIPS.has("oprapen"): g.jebbe._start("oprapen")
	spel._kies([["Openmaken", _open.bind(q)], ["Laten liggen", func(): pass]], "Een pakje. Het is niet voor jou.", 12.0)
func _open(q: Dictionary) -> void:
	if not q in dozen: return
	g.sfx.speel("scheur", q.n.position, -4, 1.2); g.rijder.zeg(INHOUD[randi() % INHOUD.size()], 7.0); q.n.queue_free(); dozen.erase(q); if g.net.aan(): spel.meld("pak", {"a": "weg", "p": q.d.p})
	for w in g.buurt.lopers:
		if w.af > 13.0 or w.deel.has("gw") or g.wereld.straal(Vector3(w.p.x, 1.6, w.p.y), g.jebbe.position + Vector3(0, 1.3, 0)) < .95: continue
		var k := "pk_hee" if r and r.L == w else "pk_zie"; w.deel["let_op"] = g.jebbe.position + Vector3(0, 1.6, 0); Stem.speel("%s_%s" % [k, w.mens.naam], w.n, 1.6, 4.0)
		get_tree().create_timer(1.6).timeout.connect(func(): g.rijder.zeg("%s: \"%s\"" % ["Bezorger" if k == "pk_hee" else w.mens.naam.capitalize(), T.PAK[k]], 4.0)); get_tree().create_timer(5.0).timeout.connect(func(): if w in g.buurt.lopers: w.deel.erase("let_op"))
		spel.buur.mening[w.mens.naam] = maxf(-1.0, spel.buur.mening.get(w.mens.naam, 0.0) - .4); return
func gebeurt(d: Dictionary, wie: int) -> void:
	if wie == spel.ik() or not d.get("p") is Vector2 or not (d.p as Vector2).is_finite(): return
	if str(d.get("a", "")) == "ligt" and d.get("s") is Vector2 and (d.s as Vector2).is_finite() and dozen.size() < 12: _leg({"p": d.p, "s": d.s}); dozen[-1].duur = 1e9
	elif str(d.get("a", "")) == "weg": for q in dozen.duplicate(): if q.d.p.distance_to(d.p) < .3: q.n.queue_free(); dozen.erase(q)
