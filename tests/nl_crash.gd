extends SceneTree
## Botstest: optrekken, remmen, bochten, muur, andere auto, fietsers en voetgangers op verschillende snelheden.
var g; var f := 0; var fase := -1; var t := 0.0; var a; var log_ := {}; var inv := [0.0, 0.0, false]; var s0 := Vector2.ZERO; var S; var lijst: Array; var klaar := false; var verloop := []; const DT := 1.0 / 60
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func zet_auto(p: Vector2, yaw: float, v: float, soort := 0) -> void:
	if g.rijder.auto: g.rijder.auto.vel = Vector2.ZERO; g.rijder.uitstappen()
	for w in g.verkeer.wagens.duplicate(): g.verkeer._weg(w)
	g.wereld.tik(Vector3(p.x, 0, p.y), true); a = g.verkeer.uit_parkeervak({"p": Vector3(p.x, 0, p.y), "yaw": yaw, "t": soort, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); g.rijder.instappen(a); g.rijder.start_t = 0; a.vel = a.fwd * v; a.v = v; a.bak = 1 if v < 5 else (2 if v < 9 else (4 if v < 20 else 5)); a.naar = a.bak; a.om_w = v / .315; a.a_v = v; t = 0; s0 = p
func volgende() -> void:
	fase += 1; inv = [0.0, 0.0, false]; S = null; log_ = {}
	for q in g.buurt.slacht: q.queue_free()
	g.buurt.slacht.clear(); g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	for w in g.buurt.fietsers.duplicate() + g.buurt.lopers.duplicate(): g.buurt._weg(w)
	var naam: String = lijst[fase][0] if fase < lijst.size() else ""; if naam == "": klaar = true; return
	var q: Array = lijst[fase]
	match naam:
		"trek": zet_auto(Vector2(300 + 15, 58.3), -PI / 2, 0); inv = [0.0, 1.0, false]
		"rem": zet_auto(Vector2(300 + 15, 61.6), -PI / 2, 50 / 3.6); inv = [0.0, -1.0, false]
		"cirkel": zet_auto(Vector2(310, 61.6), -PI / 2, q[1] / 3.6); inv = [1.0, .35, false]
		"slip": zet_auto(Vector2(310, 61.6), -PI / 2, q[1] / 3.6); inv = [.8, 0.0, true]
		"muur": zet_auto(Vector2(q[2], q[3]), q[4], q[1] / 3.6)
		"auto":
			zet_auto(Vector2(310, 61.65), -PI / 2, q[1] / 3.6); var w = g.verkeer.uit_parkeervak({"p": Vector3(324, 0, 61.65 + q[2]), "yaw": -PI / 2 + q[3], "t": 1, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); S = w
		"mens", "fiets":
			zet_auto(Vector2(310, 61.65), -PI / 2, q[1] / 3.6, q[3] if q.size() > 3 else 0); var U = g.buurt; U.volgorde = [q[2]]
			if naam == "fiets":
				var w = U.Fietser.new(); w.x = U.Fiets.new(); U.add_child(w.x); w.x.maak(q[2], 5); w.v = 4.0; w.fwd = Vector2(0, -1); w.r = Vector2(318.0 , 62.2 + 4.0 * 6.0 / (q[1] / 3.6)); w.f = w.r + w.fwd * 1.12; w.c = w.f; w.pad = U.baan(Vector2i(5, 0), 0); w.s = 2.0; w.plan = [U.kruising(Vector2i(5, -1), 0, 1)]; U._verder(w); w.tik = AudioStreamPlayer3D.new(); w.x.add_child(w.tik); w.af = 5; U.fietsers.append(w); S = w
			else:
				var w = U._maak_loper(q[2], 3, ""); w.p = Vector2(318, 61.65); w.dir = Vector2(0, -1); w.vast = true; U.lopers.append(w); U._houding(w, .016); w.n.position = Vector3(318, 0, 61.65); S = w
			if q[1] > 0: inv = [0.0, 0.0, false]
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 2:
		lijst = [["trek"], ["rem"], ["cirkel", 30], ["cirkel", 80], ["slip", 60], ["muur", 20, 334.0, 61.6, 0.0], ["muur", 50, 334.0, 61.6, 0.0], ["muur", 90, 334.0, 61.6, 0.0], ["auto", 30, 0.0, 0.0], ["auto", 60, .6, 0.0], ["auto", 60, 0.0, PI / 2], ["mens", 15, "sanne"], ["mens", 30, "sanne"], ["mens", 50, "daan"], ["mens", 50, "truus"], ["mens", 80, "mehmet"], ["mens", 45, "naomi", 2], ["fiets", 30, "anja"], ["fiets", 50, "mei"], ["fiets", 70, "daan"]]
		if OS.get_environment("ALLEEN") != "": lijst = lijst.filter(func(x): return (x[0] + (str(x[1]) if x.size() > 1 else "")) in OS.get_environment("ALLEEN").split(",") or x[0] in OS.get_environment("ALLEEN").split(","))
		g.gepauzeerd = true; g.rijder.invoer = _inv; volgende()
	if fase < 0: return false
	if klaar: return true
	t += DT; g.rijder.voor(DT); var us := Time.get_ticks_usec(); g.verkeer.tik(DT); us = Time.get_ticks_usec() - us; if a and a.zacht and a.zacht.actief: log_['ms'] = maxf(log_.get('ms', 0), us / 1000.0); log_['nf'] = log_.get('nf', 0) + 1
	var U = g.buurt; var q: Array = lijst[fase]
	if q[0] in ["mens", "fiets"] and S:
		if q[0] == "fiets" and S in U.fietsers: S.r += S.fwd * 4.0 * DT; S.f = S.r + S.fwd * 1.12; S.c = (S.f + S.r) * .5; S.x.position = Vector3(S.r.x + S.fwd.x * .55, -.07, S.r.y + S.fwd.y * .55); S.x.rotation.y = atan2(-S.fwd.x, -S.fwd.y); S.x.trap += .15; S.x.zet(true)

		U._aanrijdingen()
	U._slachtoffers(DT)
	if U.slacht.size() and inv[1] == 0.0: inv[1] = -1.0
	if a.vel.length() < 1.0 and inv[1] < 0: inv = [0.0, 0.0, true]
	var v: float = a.vel.length() * 3.6; log_["vmax"] = maxf(log_.get("vmax", 0), v); log_["slip"] = maxf(log_.get("slip", 0), rad_to_deg(a.slip)); log_["gw"] = maxf(log_.get("gw", 0), absf(a.gw))
	if q[0] == "trek" and int(t * 60) % 30 == 0: verloop.append([snappedf(t, .1), a.naar, int(a.toeren), int(v)])
	if q[0] == "trek" and v >= 50 and not log_.has("0-50"): log_["0-50"] = t
	if q[0] == "rem" and v < 1 and not log_.has("remweg"): log_["remweg"] = a.pos.distance_to(s0)
	if U.slacht.size():
		var s = U.slacht[0]; if not log_.has("p0"): log_["p0"] = s.p
		var hoog := 0.0; for p in s.mens.P: hoog = maxf(hoog, p.y)
		log_["hoog"] = maxf(log_.get("hoog", 0), hoog); log_["vang"] = not s.mens.P[0].is_finite()
	if t > (7.0 if q[0] in ["mens", "fiets"] else (4.0 if q[0] != "trek" else 9.0)):
		var u := "%s %s: v nu %.0f, max %.0f, slip %.0f, gier %.2f, klap dv %.1f km/u, kort %s, deuken %d, motor %.2f scheef %.3f ruit %s" % [q[0], q.slice(1), v, log_.vmax, log_.slip, log_.gw, a.klap * 3.6, a.kort.map(func(x): return snappedf(x, .01)), a.dp.size(), a.motor, a.scheef, a.ruit]
		if a.zacht: u += " ms %.1f beelden %d" % [log_.get("ms", 0), log_.get("nf", 0)]; u += " weg %d wielen %s stoom %s klep %.2f klaar %s kreukel %s" % [a.weg, a.wiel_weg, a.stoom, a.klep, not a.zacht.actief, [0, 1, 2, 3].map(func(k): return snappedf(a.zacht.gem(k, 1, 1, 0, 4).z, .01))]
		if q[0] == 'trek': u += ' ' + str(verloop)
		for k in ["0-50", "remweg"]: if log_.has(k): u += "  %s %.1f" % [k, log_[k]]
		if S is Object and q[0] == "auto": u += "  | ander: v %.0f dv %.1f kort %s verplaatst %.1f" % [S.vel.length() * 3.6, S.klap * 3.6, S.kort.map(func(x): return snappedf(x, .01)), S.pos.distance_to(Vector2(324, 61.65 + q[2]))]
		printerr(u)
		if U.slacht.size(): var s = U.slacht[0]; printerr("   geworpen %.1f m, hoogste punt %.1f, rust %s, dood %s bij %s | %s" % [s.p.distance_to(log_.p0), log_.hoog, s.rest > 1, s.dood, s.bewust, s.rapport().replace("\n", " ; ")])
		elif q[0] in ["mens", "fiets"]: print("   NIET GERAAKT ", a.pos, " ", S.get("p"), U.lopers.size(), " ", U.fietsers.size())
		volgende()
	return false
func _inv() -> Array: return inv
