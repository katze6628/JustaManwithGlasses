extends "res://tests/nl_rij.gd"
## Fietstest: balans, sturen, voeten op de trappers, handen aan het stuur, botsingen en vastlopen.
var fm := {}; var oud := {}; var ge := {}; var spoor := {}
func mx(k: String, v: float) -> void: fm[k] = maxf(fm.get(k, 0.0), v)
func _process(d: float) -> bool:
	var klaar := super(d)
	if not g.is_node_ready() or f < 1: return false
	var U = g.buurt; var V = g.verkeer
	if f == 1: U.fietsers.duplicate().map(func(w): U._weg(w)); U.lopers.duplicate().map(func(w): U._weg(w)); U.vul()
	var t0 := Time.get_ticks_usec(); U.nat = 1.0; U.tik(1.0 / 30); fm["ms"] = fm.get("ms", 0.0) + (Time.get_ticks_usec() - t0) / 1000.0
	for w in U.fietsers:
		fm["n"] = fm.get("n", 0) + 1; fm["v"] = fm.get("v", 0.0) + w.v; fm["sta"] = fm.get("sta", 0) + (1 if w.sta > 0 else 0); fm["trapt"] = fm.get("trapt", 0) + (1 if w.trapt else 0)
		mx("leun", rad_to_deg(absf(w.leun))); mx("stuur", rad_to_deg(absf(w.stuur)))
		if w.v > 3: mx("stuur_v>3", rad_to_deg(absf(w.stuur))); mx("uit_v>3", absf(w.uit - w.wijk))
		if oud.has(w.id):
			var o = oud[w.id]; mx("slip_achter", absf((w.r - o[0]).dot(Vector2(-w.fwd.y, w.fwd.x)))); mx("schok_leun", absf(rad_to_deg(w.leun - o[1])) * 30); mx("sprong", (w.f - o[2]).length() - w.v / 30.0 * 1.35); 
			if (w.f - o[2]).length() - w.v / 30.0 * 1.35 > .04: tel("SPRONG", "%.2f v %.2f s %.2f L %.2f kn %s d%d e%s uit %.2f wijk %.2f sta %.2f" % [(w.f - o[2]).length(), w.v, w.s, w.pad.L, w.pad.knoop, w.pad.d, w.pad.get("e"), w.uit, w.wijk, w.sta])
			if absf(rad_to_deg(w.leun - o[1])) * 30 > 60: tel("KLAP", "%.0f v %.2f leun %.1f a %.2f sta %.2f wijk_d %.2f kr %s" % [rad_to_deg(w.leun - o[1]) * 30, w.v, rad_to_deg(w.leun), w.a, w.sta, w.wijk_doel, w.pad.knoop])
			mx("rem", (o[3] - w.v) * 30)
			if o[3] > .3 and w.v <= .3: tel("fiets stopt")
		oud[w.id] = [w.r, w.leun, w.f, w.v]
		if w.af < 21 and U._zuinig(w.af, Vector3(w.c.x, 1, w.c.y)) == 1:
			var x = w.x
			for k in 2:
				if k == 1 or w.zit > .98:
					var bal: Vector3 = (x.mens.loc[13 + k * 3] + x.mens.B[13 + k * 3] * Vector3(0, -.085, -.112)) * x.mens.maat; var e: float = bal.distance_to(x.trapper(k, x.trap) + Vector3(0, .012, 0)); mx("voet_trapper", e); fm["voet_gem"] = fm.get("voet_gem", 0.0) + e; fm["voet_n"] = fm.get("voet_n", 0) + 1
				if x.wijs[k] < .01 and (k == 0 or x.telefoon < .01) and (x.mens.loc[7 + k * 3] * x.mens.maat).distance_to(x.grijp[k]) > .02: tel("HAND", "%s stuur %.0f zit %.2f hel %.1f k%d %.3f" % [x.mens.naam, rad_to_deg(x.stuur), x.zit, rad_to_deg(x.hel), k, (x.mens.loc[7 + k * 3] * x.mens.maat).distance_to(x.grijp[k])])
				if x.wijs[k] < .01 and (k == 0 or x.telefoon < .01): mx("hand_stuur", (x.mens.loc[7 + k * 3] * x.mens.maat).distance_to(x.grijp[k]))
		if w.pad.knoop and not ge.has([w.id, w.pad.van]): ge[[w.id, w.pad.van]] = 1; tel("f_ring" if Verkeer_.ring(w.pad.van) else ("f_recht" if w.pad.d == w.pad.e else "f_bocht"))
		if w.pad.knoop and not ge.has([w.id, w.pad.van, 1]):
			ge[[w.id, w.pad.van, 1]] = 1
			if w.pad.stop >= 0: tel("f_oversteek")
		if w.stil > 25 and w.stil < 25.04: tel("FIETS VAST", "%d %s stop %s knoop %s a %.2f wijk %.2f %.2f" % [w.id, w.f, w.pad.get("stop"), w.pad.knoop, w.a_doel, w.wijk, w.wijk_doel])
		for q in V.wagens:
			if q.f.distance_to(w.c) > 7: continue
			for z in [w.f + w.fwd * .3, w.c, w.r - w.fwd * .3]:
				var u: Vector2 = z - q.midden()
				if absf(u.dot(Vector2(-q.fwd.y, q.fwd.x))) < q.M.W + .1 and absf(u.dot(q.fwd)) < q.M.L: tel("AUTO RAAKT FIETS", "t %.1f auto %d v %.1f d%d kn%s fiets %d v %.1f d%d kn%s op %s" % [f / 30.0, q.id, q.v, q.pad.d, q.pad.knoop, w.id, w.v, w.pad.d, w.pad.knoop, z]); break
		for q in U.fietsers: if q.id < w.id and q.c.distance_to(w.c) < .55: tel("FIETS OP FIETS", "t %.1f %d %d v %.1f %.1f %s" % [f / 30.0, w.id, q.id, w.v, q.v, w.c])
	for q in V.wagens:
		if f % 15 == 0: spoor[q.id] = (spoor.get(q.id, []) + ["%.0f/%d/%.1f" % [q.v, q.door, q.a_doel]]).slice(-10)
	for w in U.lopers:
		mx("loper_v", w.v)
		if not w.vast and w.stil > 30 and w.stil < 30.04: tel("LOPER VAST", "%d %s over %s wacht %s punt %s" % [w.id, w.p, w.over, w.deel.get("wacht"), w.punten[w.i]])
		if w.stil > 40: U._weg.call_deferred(w)
		for q in V.wagens:
			var u: Vector2 = w.p - q.midden()
			if absf(u.dot(Vector2(-q.fwd.y, q.fwd.x))) < q.M.W + .1 and absf(u.dot(q.fwd)) < q.M.L: tel("AUTO RAAKT LOPER", "auto %d/%d s %.1f d%d kn %s door %d a %.1f lang %s | t %.1f v %.1f %s over %s loper v %.1f" % [q.id, V.volg_id, q.s, q.pad.d, q.pad.knoop, q.door, q.a_doel, spoor.get(q.id), f / 30.0, q.v, w.p, w.over, w.v])
		for q in U.fietsers: if q.c.distance_to(w.p) < .45: tel("FIETS OP LOPER", "t %.1f %s v %.1f wijk %.2f loper v %.1f over %s" % [f / 30.0, w.p, q.v, q.wijk, w.v, w.over])
	if klaar:
		for k in ["v", "sta", "trapt"]: fm[k] = fm[k] / float(fm["n"])
		fm["voet_gem"] = fm.get("voet_gem", 0.0) / maxf(1, fm.get("voet_n", 0)); fm["ms"] = fm["ms"] / f; print("FIETS ", fm, " gemaakt ", U.id, " f ", U.fietsers.size(), " l ", U.lopers.size()); print("TEL ", m)
	return klaar
const Verkeer_ := preload("res://scripts/nl_verkeer.gd")
