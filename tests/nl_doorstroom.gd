extends SceneTree
## Tien minuten verkeer rond een kruising: blijft alles rijden, en gaat er niemand door elkaar heen?
var g; var f := 0; var vast := 0; var vastf := 0; var vastl := 0; var door := 0; var n := 0; var km := 0.0; var kf := 0.0; var erg := 0.0; var langst := 0.0; var gemeld := {}
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 3); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var V = g.verkeer; var U = g.buurt
	if f == 5: g.jebbe.plaats([Vector3(12, 0, 72), Vector3(-10, 0, 48), Vector3(68, 0, 74)][int(OS.get_environment("PLEK")) if OS.has_environment("PLEK") else 0], 0); g.vorig_p = Vector3.INF
	if f == 5 and OS.has_environment("STAD"): var st := OS.get_environment("STAD").split(","); var p := Vector3(6000.0 + float(st[0]), 0, float(st[1])); g.wereld.tik(p, true); g.jebbe.plaats(g.wereld.duw_uit(Vector3(p.x, g.wereld.get_script().hoogte(p), p.z), .3), 0)
	if f % 1200 == 0: print("stand t %.0f auto's %d lopers %d" % [f / 60.0, V.wagens.size(), U.lopers.size()])
	if f < 600: return false
	for w in V.wagens: km += w.v * d; langst = maxf(langst, w.stil if w.af < 60 else 0.0)
	for w in U.fietsers: kf += w.v * d
	if f % 6: return false
	for w in U.lopers:
		if not w.vast and w.stil > 15.0 and w.af < 60 and not gemeld.has(w):
			gemeld[w] = 1; print("VAST loper %s %d t %.0f plek %s h %.2f doel %s v %.2f punt %d/%d wacht %s om %s over %s deel %s opzij %.2f" % [w.mens.naam, w.id, f / 60.0, w.p, w.h, w.punten[mini(w.i, w.punten.size() - 1)], w.v, w.i, w.punten.size(), w.deel.get("wacht", false), w.deel.get("om", 0), w.over, w.deel.keys(), w.opzij])
	for w in V.wagens:
		if w.stil > 35.0 and w.af < 60 and not gemeld.has(w.id):
			gemeld[w.id] = 1; print("VAST auto %d t %.0f plek %s fwd %s door %d toegang %s a_doel %.2f v %.2f voor_jebbe %s neus %s" % [w.id, f / 60.0, w.f.round(), w.fwd.snapped(Vector2.ONE * .1), w.door, w.toegang, w.a_doel, w.v, w.voor_jebbe, V._voor_de_neus(w) if V.has_method("_voor_de_neus") else "?"])
			for q in V.wagens: if q != w and q.midden().distance_to(w.f) < 9: print("    auto %d op %s stil %.0f door %d toegang %s a %.2f" % [q.id, V._lokaal(w, q.midden()).snapped(Vector2.ONE * .1), q.stil, q.door, q.toegang, q.a_doel])
			for q in U.fietsers: if q.c.distance_to(w.f) < 7: print("    fiets %d op %s stil %.0f a %.2f sta %.1f voorgaan %s klem %s wijk %.2f rem %s stop %.1f" % [q.id, V._lokaal(w, q.c).snapped(Vector2.ONE * .1), q.stil, q.a_doel, q.sta, q.voorgaan, U._klem(q) if U.has_method("_klem") else "?", q.wijk, q.rem, (q.pad if q.pad.knoop else q.plan[0]).stop])
			for q in U.lopers: if q.p.distance_to(w.f) < 7: print("    loper %d op %s stil %.0f vast %s wacht %s om %s over %s voorgaan %s" % [q.id, V._lokaal(w, q.p).snapped(Vector2.ONE * .1), q.stil, q.vast, q.deel.get("wacht", false), q.deel.has("om"), q.over, q.voorgaan])
	n += 1
	for w in V.wagens: vast += int(w.stil > 20.0 and w.af < 60)
	for w in U.fietsers: vastf += int(w.stil > 20.0 and w.af < 60)
	for w in U.lopers: vastl += int(not w.vast and w.stil > 15.0 and w.af < 60)
	for a in V.wagens:
		if a.af > 60: continue
		for p in U.fietsers.map(func(w): return w.c) + U.lopers.map(func(w): return w.p):
			var l: Vector2 = V._lokaal(a, p); var di: float = minf(a.M.W - absf(l.x), a.M.L - absf(l.y)); if di > .1: door += 1; erg = maxf(erg, di)
	if f >= (3600 * int(OS.get_environment("MIN")) if OS.has_environment("MIN") else 36600): print("KLAAR  auto's %.1f km, fietsers %.1f km | vast: auto %.2f fiets %.2f loper %.2f gemiddeld, langste auto %.0f s | door een auto heen: %d keer, diepst %.2f m | opgeruimd %d" % [km / 1000, kf / 1000, float(vast) / n, float(vastf) / n, float(vastl) / n, langst, door, erg, V.opgeruimd]); return true
	return false
