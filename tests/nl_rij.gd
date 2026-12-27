extends SceneTree
## Verkeerstest: laat auto's minuten rijden en meet of ze echt rijden: geen overlap, wielen op de weg, geen slip, geen files.
var g; var f := 0; var m := {}; var vorige := {}; var maxt := 0.0; var somt := 0.0; var plekken := {}; var voor := 0; var kn := {}
func _initialize() -> void:
	seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 3); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func tel(k: String, tekst := "") -> void:
	m[k] = m.get(k, 0) + 1
	if m[k] <= 5 and tekst != "": print(k, " ", tekst)
func hoeken(w) -> Array:
	var u := []
	for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: u.append(w.midden() + Vector2(-w.fwd.y, w.fwd.x) * q[0] * w.M.W - w.fwd * q[1] * w.M.L)
	return u
func raakt(a, b) -> bool:
	var A := hoeken(a); var B := hoeken(b)
	for w in [a, b]:
		for as_ in [w.fwd, Vector2(-w.fwd.y, w.fwd.x)]:
			var a0 := 1e9; var a1 := -1e9; var b0 := 1e9; var b1 := -1e9
			for p in A: a0 = minf(a0, p.dot(as_)); a1 = maxf(a1, p.dot(as_))
			for p in B: b0 = minf(b0, p.dot(as_)); b1 = maxf(b1, p.dot(as_))
			if a1 < b0 or b1 < a0: return false
	return true
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var V = g.verkeer
	if f == 1:
		var pl: Array = [Vector3(3, 0, 60), Vector3(66, 0, 24), Vector3(240, 0, 60), Vector3(52, 0, -60)]; var i := int(OS.get_environment("PLEK")); g.jebbe.plaats(pl[i], 0); g.jebbe.position = pl[i]
		if i == 0: g.jebbe.plaats(Vector3(-6, 0, 52), 0)
		g.wereld.tik(g.jebbe.position, true); V.vul(); g.gepauzeerd = true
	var dt := 1.0 / 30; var t0 := Time.get_ticks_usec(); g.wereld.tik(g.jebbe.position); V.tik(dt); var t := (Time.get_ticks_usec() - t0) / 1000.0; maxt = maxf(maxt, t); somt += t
	for i in V.wagens.size():
		var w = V.wagens[i]; m["n"] = m.get("n", 0) + 1; m["v"] = m.get("v", 0.0) + w.v
		for j in range(i + 1, V.wagens.size()):
			var q = V.wagens[j]
			if q.f.distance_to(w.f) < 6 and raakt(w, q): tel("OVERLAP", "%d %d t=%.1f %s %s v %.1f %.1f d %d %d kn %s %s" % [w.id, q.id, f * dt, w.f, q.f, w.v, q.v, w.pad.d, q.pad.d, w.pad.knoop, q.pad.knoop])
		for h in hoeken(w):
			for b in g.wereld._dozen(Vector3(h.x, 0, h.y)):
				if b.end.y > .3 and b.has_point(Vector3(h.x, maxf(b.position.y + .05, .3), h.y)): tel("DOOR IETS", "%s %s %s" % [h, b, w.pad.d])
		for k in 4:
			if w.af > 69: break
			var h: float = g.Wereld.hoogte(Vector3(w.wp[k].x, 0, w.wp[k].y)); var af: float = absf(w.wy[k] - h); m["zweef"] = maxf(m.get("zweef", 0), af)
			if af > .03: tel("wiel>3cm")
			if h > -.03 and h != -.005 and h != -.02 and absf(h + .035) > .001:
				var lz: float = w.wp[k].y - roundf(w.wp[k].y / 120.0) * 120
				if absf(absf(lz) - 23) > 3: tel("NAAST DE WEG", "%s h %.3f wiel %d d %d e %s" % [w.wp[k], h, k, w.pad.d, w.pad.get("e")])
		if vorige.has(w.id):
			var o = vorige[w.id]; var dr: Vector2 = w.r - o[0]; m["slip"] = maxf(m.get("slip", 0), absf(dr.dot(Vector2(-w.fwd.y, w.fwd.x)))); m["stuur"] = maxf(m.get("stuur", 0), absf(rad_to_deg(w.stuur))); m["schok"] = maxf(m.get("schok", 0), absf(w.v - o[1]) / dt); m["duik"] = maxf(m.get("duik", 0), rad_to_deg(absf(w.duik))); m["rol"] = maxf(m.get("rol", 0), rad_to_deg(absf(w.rol)))
		vorige[w.id] = [w.r, w.v]
		if w.stil > 25: tel("VAST>25s" , "%d door %d a %.2f s %.1f e%s %s tot %s pad d%d knoop %s ring %s" % [w.id, w.door, w.a_doel, w.s, w.pad.get("e"), w.f, w.toegang, w.pad.d, w.pad.knoop, w.plan[0].get("ring")]) if w.stil < 25.04 else null
		if w.pad.knoop and not kn.has([w.id, w.pad.van]): kn[[w.id, w.pad.van]] = 1; tel("ring" if w.pad.ring else ("recht" if w.pad.d == w.pad.e else "bocht"))
	if f >= int(OS.get_environment("BEELDEN")):
		m["v"] = m["v"] / m["n"] * 3.6; print(m, " auto's ", V.volg_id, " nu ", V.wagens.size(), " opgeruimd ", V.opgeruimd); print("ms gem %.2f max %.1f" % [somt / f, maxt]); return true
	return false
