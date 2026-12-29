extends SceneTree
## Klopt het vallende lichaam met de natuurkunde? Meet tegen formules en gepubliceerde waarden, niet tegen gevoel.
var g; var f := 0; var fout := 0; var goed := 0
const H := 1.0 / 120.0
## deel van het lichaamsgewicht per punt, uit de lichaamsdelen van De Leva (1996)
const GEW := [.245, .165, .069, .040, .022, .015, .040, .022, .015, .110, .060, .025, .110, .060, .025]
const NAMEN := ["mehmet", "truus", "daan", "henk", "mei", "naomi"]
func _initialize() -> void: seed(11); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func zeg(wat: String, v: float, a: float, b: float, eenheid: String) -> void:
	var ok := v >= a and v <= b; goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", "%-46s %7.2f %s   (hoort %.2f tot %.2f)" % [wat, v, eenheid, a, b])
func vrij(_i: int, q: Vector3, _r: float, _it: int) -> Vector3: return q
func maak(k: int):
	var p := Vector2(318, 61.65); g.wereld.tik(Vector3(p.x, 0, p.y), true); g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	for w in g.verkeer.wagens.duplicate(): g.verkeer._weg(w)
	for w in g.buurt.lopers.duplicate(): g.buurt._weg(w)
	var w = g.buurt._maak_loper(NAMEN[k], 5, ""); w.p = p; w.dir = Vector2(0, 1); g.buurt._houding(w, .016); w.n.position = Vector3(w.p.x, g.wereld.hoogte(Vector3(w.p.x, 0, w.p.y)), w.p.y); g.buurt.lopers.append(w); var s = g.spel.geweld.neer(w, Vector3.ZERO); g.buurt.slacht.erase(s); s.bewust = 0.0; return s
func zp(m) -> Vector3:
	var c := Vector3.ZERO
	for i in 15: c += m.P[i] * GEW[i]
	return c / som()
func zv(m) -> Vector3:
	var c := Vector3.ZERO
	for i in 15: c += (m.P[i] - m.Q[i]) / H * GEW[i]
	return c / som()
func som() -> float:
	var a := 0.0
	for x in GEW: a += x
	return a
func draai(m) -> Vector3:
	var c := zp(m); var cv := zv(m); var L := Vector3.ZERO
	for i in 15: L += (m.P[i] - c).cross((m.P[i] - m.Q[i]) / H - cv) * GEW[i]
	return L
func snel(m, v: Callable) -> void: for i in 15: m.Q[i] = m.P[i] - v.call(m.P[i]) * H
func mid(l: Array) -> float: l.sort(); return l[l.size() / 2]
func weg(s) -> void: s.queue_free()
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 5: return false
	g.gepauzeerd = true
	# 1. vrije val
	var s = maak(0); var m = s.mens
	for i in 15: m.P[i] += Vector3(0, 20, 0)
	snel(m, func(_p): return Vector3.ZERO); var y0 := zp(m).y
	for n in 120: m.stap(vrij, .9995)
	zeg("vrije val in 1 s", y0 - zp(m).y, 4.6, 4.95, "m"); weg(s)
	# 2. een ruk aan een hand mag het hele lijf nauwelijks meenemen
	s = maak(2); m = s.mens; snel(m, func(_p): return Vector3.ZERO); var v0 := zv(m); m.Q[5] = m.P[5] - Vector3(5, 0, 0) * H; var hoort: float = 5.0 * GEW[5] / som(); var l0 := draai(m)
	for n in 24: m.stap(vrij, 1.0)
	print("   hand: ", zv(m), " verwacht ", hoort, " voor ", v0)
	zeg("hand wegslaan met 5 m/s: hele lijf", Vector2(zv(m).x, zv(m).z).length() / hoort, .75, 1.25, "x theorie"); weg(s)
	# 3. draaiing blijft behouden in de lucht
	s = maak(3); m = s.mens; var c := zp(m); snel(m, func(p): return Vector3(0, 0, 6).cross(p - c)); l0 = draai(m)
	for n in 60: m.stap(vrij, 1.0)
	zeg("draaiing over na 0,5 s in de lucht", draai(m).length() / l0.length(), .85, 1.08, "x"); weg(s)
	# 4. omvallen vanuit stand
	var th := []; var vh := []; var hh := []
	for k in 6:
		s = maak(k); m = s.mens; snel(m, func(p): return Vector3(-.5, 0, 0) * (p.y - .2)); var raak := -1.0; var hv := 0.0
		for n in 360:
			var ov: float = -(m.P[2].y - m.Q[2].y) / H; m.stap(s._raak, .9995)
			if raak < 0 and m.P[2].y < s._grond(m.P[2]) + m.DIK[2] * m.maat + .03: raak = n * H; hv = ov
		th.append(raak if raak > 0 else 3.0); vh.append(hv); var hh_ := 0.0; for i in 15: hh_ = maxf(hh_, m.P[i].y - s._grond(m.P[i])); hh.append(hh_); weg(s)
	zeg("bewusteloos omvallen: hoofd raakt straat na", mid(th), .65, 1.3, "s"); zeg("en met een snelheid van", mid(vh), 3.0, 6.5, "m/s"); zeg("hoogste deel na 3 s", mid(hh), .10, .38, "m")
	# 5. glijden over straat en 6. gewrichten onderweg
	for v in [6.0, 10.0]:
		var gl := []
		for k in 6:
			s = maak(k); m = s.mens
			for n in 300: m.stap(s._raak, .9995)
			snel(m, func(_p): return Vector3(-v, 0, 0)); var a := zp(m); for n in 480: m.stap(s._raak, .9995)
			gl.append(zp(m).distance_to(a)); weg(s)
		zeg("liggend glijden met %d km/u" % roundi(v * 3.6), mid(gl), v * v / (2 * .75 * 9.81), v * v / (2 * .55 * 9.81), "m")
	var erg := {"nek": 0.0, "knie": 0.0, "elleboog": 0.0, "spagaat": 0.0, "rug": 0.0, "bot": 0.0}; var tel := {}; var N := 0
	for k in 6:
		s = maak(k); m = s.mens; var c2 := zp(m); snel(m, func(p): return Vector3(-9, 3, 0) + Vector3(0, 1.5, 7).cross(p - c2))
		for n in 300:
			m.stap(s._raak, .9995); N += 1; var h := hoeken(m)
			for q in h: erg[q] = maxf(erg[q], h[q]); tel[q] = tel.get(q, 0) + int(h[q] > {"nek": 75.0, "knie": 12.0, "elleboog": 12.0, "spagaat": 115.0, "rug": 65.0, "bot": 6.0}[q])
		weg(s)
	for q in erg: zeg("%s: deel van de tijd onmogelijk (ergst %.0f)" % [q, erg[q]], 100.0 * tel[q] / N, 0.0, 1.0, "%")
	# 7. worpafstand: over de motorkap en dan rollen. Searle (1993)
	for v in [8.3, 13.9]:
		var wo := []
		for k in 6:
			s = maak(k); m = s.mens; for i in 15: m.P[i].y += .5
			snel(m, func(p): return Vector3(-v, v * .25, 0) + Vector3(0, 0, 3.0).cross(p - zp(m))); var a := zp(m); for n in 960: m.stap(s._raak, .9995)
			wo.append(Vector2(zp(m).x - a.x, zp(m).z - a.z).length()); weg(s)
		var smax: float = v * v / (2 * .66 * 9.81) * 1.25; zeg("worp bij %d km/u" % roundi(v * 3.6), mid(wo), smax * .72, smax * 1.35, "m")
	print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
func hoeken(m) -> Dictionary:
	var up: Vector3 = (m.P[1] - m.P[0]).normalized(); var r := {"bot": 0.0}; r["nek"] = rad_to_deg(up.angle_to(m.P[2] - m.P[1])); r["spagaat"] = rad_to_deg((m.P[10] - m.P[9]).angle_to(m.P[13] - m.P[12])); var hp: Vector3 = (m.P[12] - m.P[9]).normalized(); var sc: Vector3 = (m.P[6] - m.P[3]).normalized(); r["rug"] = rad_to_deg(hp.angle_to(sc)); r["knie"] = 0.0; r["elleboog"] = 0.0
	for q in [[9, -1.0, hp, "knie"], [12, -1.0, hp, "knie"], [3, 1.0, sc, "elleboog"], [6, 1.0, sc, "elleboog"]]:
		var a: Vector3 = (m.P[q[0] + 1] - m.P[q[0]]).normalized(); var b: Vector3 = (m.P[q[0] + 2] - m.P[q[0] + 1]).normalized()
		if q[3] == "elleboog" and a.dot(up) > -.6: continue      # met een geheven arm draait de schouder mee, dan mag de elleboog elke kant op
		if absf(a.dot(q[2])) > .7: continue      # been gespreid of gedraaid: dan zegt de heuplijn niets over de knie
		r[q[3]] = maxf(r[q[3]], rad_to_deg(asin(clampf(-a.cross(b).dot(q[2]) * q[1], -1, 1))))
	for l in m.links: r.bot = maxf(r.bot, absf(m.P[l[0]].distance_to(m.P[l[1]]) / l[2] - 1.0) * 100.0)
	return r
