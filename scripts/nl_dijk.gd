extends RefCounted
## De enige helling van Nederland: een dijk in het weiland naast het bedrijventerrein, met een recht pad naar beneden. Onderaan tien kliko's en een mesthoop.
const Bw := preload("res://scripts/nl_bouw.gd"); const Pl := preload("res://scripts/nl_plekken.gd")
const VAK := Vector2i(5, 0); const O := Vector3(300, 0, 0); const TOP := Vector3(300, 0, -21); const HOOP := Vector3(300, 0, 40.8); const HOOG := 8.0
static func h(x: float, z: float) -> float:
	## hoogte in dit vak, ten opzichte van het midden
	var f := 0.0
	if z < 34.0: f = HOOG * _zacht((34.0 - z) / 50.0)
	if z < -30.0: f = lerpf(HOOG, -.45, smoothstep(-30.0, -42.5, z))
	if absf(z) > 43.0 and absf(x) > 2.2: return -9.0
	return -.45 + (f + .45) * (1.0 - smoothstep(3.2, 16.0, absf(x)))
static func _zacht(t: float) -> float:      # recht stuk met een ronding boven en onder
	t = clampf(t, 0.0, 1.0); var r := .12
	if t < r: return t * t / (2.0 * r) / (1.0 - r)
	if t > 1.0 - r: return 1.0 - (1.0 - t) * (1.0 - t) / (2.0 * r) / (1.0 - r)
	return (t - r * .5) / (1.0 - r)
static func bouw(w, v: Dictionary) -> void:
	var b = Bw.Bouw.new(); var xs := [-16.0, -14.0, -12.0, -10.0, -8.0, -6.5, -5.0, -4.0, -3.2, -1.7, 1.7, 3.2, 4.0, 5.0, 6.5, 8.0, 10.0, 12.0, 14.0, 16.0]; var z := -43.0
	while z < 46.4:
		var z1 := minf(z + (1.0 if z > 28 or z < -12 else 2.0), 46.5)
		for i in xs.size() - 1:
			var x0: float = xs[i]; var x1: float = xs[i + 1]
			if z1 > 43.0 and (x0 < -3.3 or x1 > 3.3): continue
			if z1 > 43.0: x0 = clampf(x0, -2.2, 2.2); x1 = clampf(x1, -2.2, 2.2); if x1 - x0 < .01: continue
			b.vlak("asfalt" if absf(x0 + x1) < .1 else "gras", _p(x0, z1), _p(x1, z1), _p(x1, z), _p(x0, z), Vector3.UP)
		z = z1
	for k in b.d: for i in b.d[k].V.size(): var q: Vector3 = b.d[k].V[i]; b.d[k].N[i] = Vector3(_h(q.x - .2, q.z) - _h(q.x + .2, q.z), .4, _h(q.x, q.z - .2) - _h(q.x, q.z + .2)).normalized()
	w._i(v.n, b.klaar(), Vector3.ZERO, 0).name = "dijk"; var c = Bw.Bouw.new(); Pl._stof(); var q = w._rng(VAK, 7)
	# hekje en bord boven, mesthoop onder
	for s in [-1, 1]:
		for i in 4: var p := _p(s * 2.6, -29.0 + i * 2.6); c.doos("hout", p + Vector3(0, .5, 0), Vector3(.09, 1.0, .09)); if i < 3: c.doos("hout", p + Vector3(0, .85, 1.3), Vector3(.05, .10, 2.6))
	var bp := _p(2.7, -14.6); c.doos("hout", bp + Vector3(0, .9, 0), Vector3(.10, 1.8, .10)); c.doos("wit", bp + Vector3(0, 1.75, .06), Vector3(1.5, .62, .05))
	for i in 26: var a: float = q.randf() * TAU; var r: float = 1.45 * sqrt(q.randf()); c.rond("zk_bruin" if i % 4 else "hout", Vector3(cos(a) * r, -.1, 40.8 + sin(a) * r * .8), Vector3(cos(a) * r * .75, .25 + 1.0 * (1.0 - r / 1.6), 40.8 + sin(a) * r * .6), .42, .10, 9)
	w._i(v.n, c.klaar(), Vector3.ZERO, 0).name = "dijkspul"
	Pl._bord(v, "HELLING", bp + Vector3(0, 1.88, .095), 0, 60, Color(.45, .02, .03)); Pl._bord(v, "Winkelwagens op eigen risico", bp + Vector3(0, 1.66, .095), 0, 24, Color(.05, .05, .05)); Pl._bord(v, "Hoogste punt van de gemeente: 8 meter", bp + Vector3(0, 1.55, .095), 0, 17, Color(.05, .05, .05))
	for x in [-30, 30]: w._dicht(v, Vector3(x - 1.9, -1, -44), Vector3(x + 1.9, .5, 44))
	for e in [-1, 1]: for s in [[-30, -2.2], [2.2, 30]]: w._dicht(v, Vector3(s[0], -1, e * 44.0), Vector3(s[1], .5, e * 47.4))
	for i in 46: var x: float = q.randf_range(-28, 28); var zz: float = q.randf_range(-42, 42); if absf(x) > 4.5: w._mm(v, "riet:%d" % (i % 2), Transform3D(Basis(Vector3.UP, q.randf() * TAU).scaled(Vector3.ONE * q.randf_range(.25, .5)), Vector3(x, maxf(-.45, h(x, zz)) - .15, zz)))
static func _h(x: float, z: float) -> float: return maxf(h(x, z), -.45) if absf(z) < 43.0 else 0.0
static func _p(x: float, z: float) -> Vector3: return Vector3(x, _h(x, z) + (.012 if z > 33.0 else 0.0), z)
