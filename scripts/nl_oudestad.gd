extends RefCounted
## De bouwstukken van de binnenstad van Bolle: grachtenpanden met trap-, klok- en lijstgevels, de kerk met de scheve toren, de stadspoort en het station.
const X := Vector3.RIGHT; const Y := Vector3.UP; const Z := Vector3.BACK
static func _raam(b, o: Vector3, u: Vector3, g: Array, z: float, ben := 0.0) -> void:
	## schuifraam: onderin een ruit, bovenin roeden, met een strek van lichte steen erboven
	b.kozijn("wit", o, u, g, [], [.52], ben, z, .10, true, [0], 0.0, .055); var n = u.cross(Y); var bs = Basis(u, Y, n); var m: Vector3 = o + u * (g[0] + g[2] * .5)
	b.doos("wit", m + Y * (g[1] + g[3] * .77) - n * .06, Vector3(.03, g[3] * .42, .04), bs); b.doos("betonlicht", m + Y * (g[1] + g[3] + .10) + n * .012, Vector3(g[2] + .24, .20, .04), bs); b.doos("betonlicht", m + Y * (g[1] + g[3] + .13) + n * .03, Vector3(.20, .30, .06), bs)
static func pand(b, v: int, W: float) -> void:
	var D = 10.5; var L = v % 2 == 0; var z = .09 + v * .15; var winkel = v in [1, 2, 4]; var bg = 3.55; var v1: float = [3.0, 3.2, 3.3, 2.9, 3.1, 3.0][v]; var v2: float = [2.5, 2.7, 2.9, 0.0, 2.6, 2.4][v]; var h = bg + v1 + v2 + .25; var g: Array = []; var dw = 1.0; var dx = .40 if L else W - 1.40
	g.append([dx, .16, dw, 2.85])
	if winkel: g.append([1.72 if L else .38, .52, W - 2.10, 2.50])
	else: for i in 2: g.append([(1.85 if L else .45) + i * (W - 2.30) * .5, .85, (W - 2.30) * .5 - .32, 2.10])
	var n = 3 if W > 6.1 else 2; var rb = minf(1.08, W / n - .62); var lagen = [[bg + .42, v1 - .85]]
	if v2 > 0.0: lagen.append([bg + v1 + .42, v2 - .75])
	var eerste = g.size(); for q in lagen: for i in n: g.append([W * (i + .5) / n - rb * .5, q[0], rb, q[1]])
	b.muur("steen", Vector3.ZERO, X, W, h, g, .12); preload("res://scripts/nl_bouw.gd")._deur(b, Vector3.ZERO, g[0], 1 + v % 2, z)
	if winkel:
		b.kozijn("deur", Vector3.ZERO, X, g[1], [.34, .67] if W > 6.0 else [.5], [.78], 1.0, z, .10, true, [], 0.0, .075); b.doos("deur", Vector3(W * .5, bg - .16, .07), Vector3(W - .24, .52, .14)); b.doos("wit", Vector3(W * .5, bg + .13, .14), Vector3(W - .12, .09, .30)); b.doos("deur", Vector3(g[1][0] + g[1][2] * .5, .28, .03), Vector3(g[1][2] + .1, .42, .07))
		for s in [.16, W - .16]: b.doos("deur", Vector3(s, bg * .5 - .16, .05), Vector3(.22, bg - .36, .12))
	else:
		for i in range(1, eerste): _raam(b, Vector3.ZERO, X, g[i], z + i * .1, 1.0)
		b.doos("betonlicht", Vector3(W * .5, bg - .02, .015), Vector3(W, .14, .045))
	for i in range(eerste, g.size()): _raam(b, Vector3.ZERO, X, g[i], z + .2 + i * .09)
	b.doos("dorpel", Vector3(W * .5, .25, .012), Vector3(W, .50, .03)); b.doos("beton", Vector3(dx + dw * .5, .07, .24), Vector3(1.25, .14, .42))
	for q in lagen: if q != lagen[0]: b.doos("betonlicht", Vector3(W * .5, q[0] - .30, .012), Vector3(W, .11, .04))
	# zij- en achtermuur
	for s in [0, 1]: b.vlak("steen", Vector3(W * s, -1.5, 0), Vector3(W * s, -1.5, -D), Vector3(W * s, h, -D), Vector3(W * s, h, 0), X if s else -X)
	var ag: Array = [[.5, .1, 1.0, 2.2], [2.0, .9, W - 2.6, 1.6]]; for q in lagen: for i in 2: ag.append([W * (i + .5) / 2 - .5, q[0] + .1, 1.0, 1.4])
	var ao = Vector3(W, 0, -D); b.muur("steen", ao, -X, W, h, ag, .10); b.doos("deur", ao + Vector3(-1.0, 1.2, .07), Vector3(.98, 2.18, .06)); for i in range(1, ag.size()): b.kozijn("wit", ao, -X, ag[i], [.5], [], 1.0 if i == 1 else 0.0, z + i * .13, .10, true)
	if v in [2, 4]:      # lijstgevel: dak evenwijdig aan de straat achter een zware kroonlijst
		b.doos("wit", Vector3(W * .5, h + .08, .10), Vector3(W, .42, .26)); b.doos("wit", Vector3(W * .5, h + .32, .22), Vector3(W + .02, .14, .52)); b.doos("zink", Vector3(W * .5, h + .41, .20), Vector3(W, .04, .50)); var c = int(W / .75)
		for i in c: b.doos("wit", Vector3(W * (i + .5) / c, h + .20, .27), Vector3(.13, .16, .20))
		var nok = h + 3.4; b.dakvlak("pan", Vector3(0, h + .3, -.05), Vector3(W, h + .3, -.05), Vector3(W, nok, -3.4), Vector3(0, nok, -3.4)); b.dakvlak("pan", Vector3(W, h + .1, -D - .1), Vector3(0, h + .1, -D - .1), Vector3(0, nok, -D + 3.4), Vector3(W, nok, -D + 3.4)); b.vlak("dakleer", Vector3(0, nok, -3.4), Vector3(W, nok, -3.4), Vector3(W, nok, -D + 3.4), Vector3(0, nok, -D + 3.4), Y)
		for s in [0, 1]:
			var x = W * s; var nn = X if s else -X; b.vlak("steen", Vector3(x, h, 0), Vector3(x, h, -D), Vector3(x, nok, -D + 3.4), Vector3(x, nok, -3.4), nn)
		var dk = Vector3(W * .5 - .75, h + 1.0, -.85); b.kozijn("wit", dk, X, [0, 0, 1.5, 1.45], [.5], [], 0.0, z + .7, .04, false); b.doos("wit", dk + Vector3(.75, 1.55, -.6), Vector3(1.9, .16, 1.6)); for s in [0.0, 1.5]: b.doos("zink", dk + Vector3(s, .7, -.8), Vector3(.10, 1.5, 1.6))
		_schouw(b, .5 if L else W - .5, -4.6, nok); return
	# topgevel: nok haaks op de straat
	var nok = h + W * .5 * 1.28; var m = W * .5
	b.dakvlak("pan", Vector3(0, h, -D), Vector3(0, h, -.30), Vector3(m, nok, -.30), Vector3(m, nok, -D)); b.dakvlak("pan", Vector3(W, h, -.30), Vector3(W, h, -D), Vector3(m, nok, -D), Vector3(m, nok, -.30))
	for i in int(D / .45): b.rond("pan", Vector3(m, nok + .02, -.3 - i * .45), Vector3(m, nok + .035, -.3 - (i + 1) * .45 - .02), .125, .115, 8, true)
	b.vlak("steen", Vector3(W, h, -D), Vector3(0, h, -D), Vector3(m, nok, -D), Vector3(m, nok, -D), -Z)
	var zg = [m - .48, h + .45, .96, 1.35]
	match v:
		0, 5:      # trapgevel
			var st = 5; var dy = (nok + .55 - h) / st
			for i in st:
				var hw = m * (1.0 - float(i) / st) + (.10 if i == st - 1 else 0.0); var y0 = h + i * dy
				b.doos("steen", Vector3(m, y0 + dy * .5, -.17), Vector3(hw * 2.0, dy, .34)); var bo = m * (1.0 - float(i + 1) / st) + (.10 if i + 1 == st - 1 else 0.0) if i < st - 1 else 0.0
				if i < st - 1: for s in [-1, 1]: b.doos("betonlicht", Vector3(m + s * (hw + bo) * .5, y0 + dy + .05, -.17), Vector3(hw - bo + .08, .10, .46))
				else: b.doos("betonlicht", Vector3(m, y0 + dy + .05, -.17), Vector3(hw * 2 + .12, .10, .46))
			_raam_op(b, zg, z); b.rond("staal", Vector3(m, nok + .6, -.17), Vector3(m, nok + 1.5, -.17), .02, .008, 6)
		1:      # klokgevel
			var st = 14; var vorm = func(t: float) -> float: return m * lerpf(1.0, .30, smoothstep(0.0, .62, t)) if t < .8 else m * .30 * (1.0 + .35 * sin((t - .8) / .2 * PI)) * lerpf(1.0, .55, smoothstep(.92, 1.0, t))
			var H = nok + .5 - h
			for i in st:
				var a: float = vorm.call(float(i) / st); var c: float = vorm.call(float(i + 1) / st); var y0 = h + H * i / st; var y1 = h + H * (i + 1) / st
				b.vlak("steen", Vector3(m - a, y0, 0), Vector3(m + a, y0, 0), Vector3(m + c, y1, 0), Vector3(m - c, y1, 0), Z); b.vlak("steen", Vector3(m + a, y0, -.32), Vector3(m - a, y0, -.32), Vector3(m - c, y1, -.32), Vector3(m + c, y1, -.32), -Z)
				for s in [-1, 1]: var p = Vector3(m + s * a, y0, -.14); var q = Vector3(m + s * c, y1, -.14); var d = q - p; b.doos("wit", (p + q) * .5, Vector3(.13, d.length() + .05, .46), Basis(Z, atan2(-d.x, d.y)))
			b.doos("wit", Vector3(m, nok + .55, -.14), Vector3(m * .5, .14, .50)); _raam_op(b, zg, z)
		_:      # tuitgevel
			var tp = nok + .7; b.vlak("steen", Vector3(0, h, 0), Vector3(W, h, 0), Vector3(m + .42, tp - .55, 0), Vector3(m - .42, tp - .55, 0), Z); b.vlak("steen", Vector3(W, h, -.32), Vector3(0, h, -.32), Vector3(m - .42, tp - .55, -.32), Vector3(m + .42, tp - .55, -.32), -Z); b.doos("steen", Vector3(m, tp - .3, -.16), Vector3(.84, .9, .32)); b.doos("betonlicht", Vector3(m, tp + .20, -.16), Vector3(1.0, .12, .46))
			for s in [-1, 1]: var p = Vector3(m + s * m, h, -.16); var q = Vector3(m + s * .42, tp - .55, -.16); var d = q - p; b.doos("betonlicht", (p + q) * .5, Vector3(.10, d.length(), .44), Basis(Z, atan2(-d.x, d.y)))
			_raam_op(b, zg, z)
	b.doos("zwart", Vector3(m, zg[1] + zg[3] + .45, .35), Vector3(.12, .14, .8)); _schouw(b, m + (1.2 if L else -1.2), -D * .6, nok - 1.0); preload("res://scripts/nl_bouw.gd")._hwa(b, .10 if not L else W - .10, 0, h)
static func _raam_op(b, g: Array, z: float) -> void:
	## zolderraam dat voor de gevel zit, met een kader
	var o = Vector3(0, 0, .10); b.kozijn("wit", o, X, g, [.5], [.6], 0.0, z + .55, .10, true); b.doos("betonlicht", Vector3(g[0] + g[2] * .5, g[1] + g[3] + .10, .05), Vector3(g[2] + .25, .18, .14)); for s in [g[0] - .05, g[0] + g[2] + .05]: b.doos("steen", Vector3(s, g[1] + g[3] * .5, .05), Vector3(.10, g[3], .12))
static func _schouw(b, x: float, z: float, y: float) -> void:
	b.doos("steen", Vector3(x, y + .1, z), Vector3(.60, 1.9, .90)); b.doos("beton", Vector3(x, y + 1.08, z), Vector3(.72, .08, 1.02)); for i in 2: b.rond("dorpel", Vector3(x, y + 1.1, z - .2 + i * .4), Vector3(x, y + 1.45, z - .2 + i * .4), .10, .08, 8)
# ------------------------------------------------------------------ de grote gebouwen
static func _spits(b, k: String, c: Vector3, r: float, h: float, n := 8, draai := PI / 8) -> void:
	for i in n: var a = TAU * i / n + draai; var e = a + TAU / n; var p = c + Vector3(cos(e) * r, 0, sin(e) * r); var q = c + Vector3(cos(a) * r, 0, sin(a) * r); var t = c + Vector3(0, h, 0); b.dakvlak(k, p, q, t, t)
static func _acht(b, k: String, c: Vector3, r: float, h: float, r2 := -1.0, n := 8, draai := PI / 8) -> void:
	if r2 < 0.0: r2 = r
	for i in n: var a = TAU * i / n + draai; var e = a + TAU / n; var p = c + Vector3(cos(e) * r, 0, sin(e) * r); var q = c + Vector3(cos(a) * r, 0, sin(a) * r); var p2 = c + Vector3(cos(e) * r2, h, sin(e) * r2); var q2 = c + Vector3(cos(a) * r2, h, sin(a) * r2); b.dakvlak(k, p, q, q2, p2)
static func _spitsboog(b, o: Vector3, u: Vector3, g: Array, z: float, n := 2) -> void:
	## hoog kerkraam in een gat van muur(), met een spitse kop en stenen traceerwerk
	var no = u.cross(Y); var vs = []; for i in range(1, n + 1): vs.append(float(i) / (n + 1))
	b.kozijn("betonlicht", o, u, g, vs, [.25, .5, .72], .3, z, .22, true, [], .6, .10); var w: float = g[2]; var y1: float = g[1] + g[3]; var kh = w * .95
	for s in [0, 1]:
		var vorig = Vector2(0, y1 - kh)
		for i in range(1, 7):
			var f = i / 6.0; var nu = Vector2(w * .5 * (1.0 - cos(f * PI * .5)), y1 - kh * (1.0 - sin(f * PI * .5) * (.72 + .28 * f)))
			var A = func(p: Vector2, y_: float) -> Vector3: return o + u * (g[0] + (p.x if s == 0 else w - p.x)) + Y * y_ + no * .01
			b.vlak("steen", A.call(vorig, vorig.y), A.call(nu, nu.y), A.call(nu, y1 + .02), A.call(vorig, y1 + .02), no, [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], u)
			var P: Vector3 = A.call(vorig, vorig.y); var Q: Vector3 = A.call(nu, nu.y); var d = (Q - P); b.doos("betonlicht", (P + Q) * .5 + no * .03, Vector3(d.length() + .06, .22, .14), Basis(d.normalized(), no.cross(d.normalized()), no)); vorig = nu
static func _klok(b, c: Vector3, n: Vector3, r: float) -> void:
	var u = Y.cross(n); b.rond("wit", c, c + n * .10, r, r, 24); b.rond("staal", c - n * .02, c + n * .08, r * 1.10, r * 1.10, 24, true)
	for i in 12: var a = TAU * i / 12.0; var d = Y * cos(a) + u * sin(a); b.doos("zwart", c + d * r * .82 + n * .11, Vector3(r * .05, r * .20, .03), Basis(d.cross(n), d, n))
	for q in [[1.05, .55, .07], [4.2, .78, .045]]: var d = Y * cos(q[0]) + u * sin(q[0]); b.doos("zwart", c + d * r * q[1] * .42 + n * .13, Vector3(r * q[2], r * q[1], .03), Basis(d.cross(n), d, n))
static func kerk(b) -> void:
	## de Grote of Sint-Boluskerk: hallenkerk van 20 bij 50, met een toren die al eeuwen een beetje opzij staat
	var W = 20.0; var D = 50.0; var h = 11.0; var z0 = -10.0; var L = D - 10.0 - 5.0; var n = 6
	for s in [0, 1]:
		var o = Vector3(W, 0, z0) if s else Vector3(0, 0, z0 - L); var u = -Z if s else Z; var g: Array = []; for i in n: g.append([L * (i + .5) / n - 1.35, 2.4, 2.7, 7.2])
		b.muur("steen", o, u, L, h, g, .30); for i in n: _spitsboog(b, o, u, g[i], .1 + i * .13 + s * .4)
		var no = u.cross(Y); b.doos("betonlicht", o + u * L * .5 + Y * .5 + no * .04, Vector3(L, 1.0, .12), Basis(u, Y, no)); b.doos("betonlicht", o + u * L * .5 + Y * (h - .1) + no * .10, Vector3(L, .28, .34), Basis(u, Y, no))
		for i in n + 1: var p = o + u * L * i / n + no * .55; b.doos("steen", p + Y * 3.2, Vector3(.95, 6.4, 1.3), Basis(u, Y, no)); b.doos("steen", p + Y * 7.6 - no * .22, Vector3(.80, 2.6, .85), Basis(u, Y, no)); b.doos("betonlicht", p + Y * 6.5, Vector3(1.05, .16, 1.4), Basis(u, Y, no) * Basis(X, .35)); b.doos("betonlicht", p + Y * 9.0 - no * .22, Vector3(.9, .14, .95), Basis(u, Y, no) * Basis(X, .4))
	var m = W * .5; var nok = h + 11.5; b.dakvlak("pan", Vector3(-.35, h - .1, z0 - L), Vector3(-.35, h - .1, z0), Vector3(m, nok, z0), Vector3(m, nok, z0 - L)); b.dakvlak("pan", Vector3(W + .35, h - .1, z0), Vector3(W + .35, h - .1, z0 - L), Vector3(m, nok, z0 - L), Vector3(m, nok, z0))
	# voorgevel naast de toren, en het koor
	b.muur("steen", Vector3(0, 0, z0), X, W, h, [], .1); b.vlak("steen", Vector3(0, h, z0), Vector3(W, h, z0), Vector3(m, nok, z0), Vector3(m, nok, z0), Z); b.vlak("steen", Vector3(W, h, z0 - L), Vector3(0, h, z0 - L), Vector3(m, nok, z0 - L), Vector3(m, nok, z0 - L), -Z)
	var kr = [Vector3(W, 0, z0 - L), Vector3(W - 3.5, 0, -D), Vector3(3.5, 0, -D), Vector3(0, 0, z0 - L)]
	for i in 3: var a: Vector3 = kr[i]; var c: Vector3 = kr[i + 1]; var u = (c - a).normalized(); var w = a.distance_to(c); var g: Array = [[w * .5 - 1.2, 2.4, 2.4, 7.0]] if i != 1 else [[w * .25 - 1.2, 2.4, 2.4, 7.0], [w * .75 - 1.2, 2.4, 2.4, 7.0]]; b.muur("steen", a, u, w, h, g, .3); for q in g: _spitsboog(b, a, u, q, .3 + i * .2)
	for i in 3: b.dakvlak("pan", kr[i] + Y * h, kr[i + 1] + Y * h, Vector3(m, nok, z0 - L), Vector3(m, nok, z0 - L))
	b.rond("zink", Vector3(m, nok, z0), Vector3(m, nok, z0 - L), .16, .16, 8); b.rond("zink", Vector3(m, nok - 1.0, -30), Vector3(m, nok + 2.6, -30), 1.0, .9, 8); _spits(b, "pan", Vector3(m, nok + 2.6, -30), 1.3, 5.0)
	# de toren, scheef: alles schuift met de hoogte een beetje op
	var t = Vector3(m, 0, -5.4); var hw = 4.6; var sch = Vector3(.030, 0, .018); var T1 = 27.0
	for q in [[Z, X], [X, -Z], [-Z, -X], [-X, Z]]:
		var no: Vector3 = q[0]; var u: Vector3 = q[1]; var o = t + no * hw - u * hw
		var stuk = func(y0: float, y1: float, i_: float) -> void: b.vlak("steen", o + u * i_ - no * i_ + Y * y0 + sch * y0, o + u * (hw * 2 - i_) - no * i_ + Y * y0 + sch * y0, o + u * (hw * 2 - i_) - no * i_ + Y * y1 + sch * y1, o + u * i_ - no * i_ + Y * y1 + sch * y1, no, [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], u)
		stuk.call(0.0, 9.5, 0.0); stuk.call(9.5, 18.5, .22); stuk.call(18.5, T1, .44)
		for y in [9.5, 18.5, T1]: b.doos("betonlicht", t + no * (hw - .1) + Y * y + sch * y, Vector3(hw * 2 + .15, .34, .7), Basis(u, Y, no))
		for y in [[11.0, 5.6], [20.0, 5.2]]:      # galmgaten
			for s in [-1, 1]:
				var c: Vector3 = t + no * (hw - (.20 if y[0] < 15 else .42)) + u * s * 1.75 + Y * (y[0] + y[1] * .5) + sch * y[0]; b.doos("zwart", c, Vector3(1.5, y[1], .12), Basis(u, Y, no)); for i in 9: b.doos("dorpel", c + Y * (y[1] * ((i + .5) / 9.0 - .5)) + no * .06, Vector3(1.5, .10, .34), Basis(u, Y, no) * Basis(X, .6))
				for e in [-1, 1]: b.doos("betonlicht", c + u * e * .82 + no * .04, Vector3(.18, y[1] + .3, .22), Basis(u, Y, no)); b.doos("betonlicht", c + u * e * .42 + Y * (y[1] * .5 + .28) + no * .04, Vector3(1.05, .18, .22), Basis(u, Y, no) * Basis(Z, -e * .75))
		for s in [-1, 1]: b.doos("steen", t + no * (hw + .35) + u * s * (hw - .5) + Y * 4.4, Vector3(1.0, 8.8, .9), Basis(u, Y, no)); b.doos("betonlicht", t + no * (hw + .35) + u * s * (hw - .5) + Y * 8.9, Vector3(1.1, .16, 1.0), Basis(u, Y, no) * Basis(X, .35))
		_klok(b, t + no * (hw - .40) + Y * 25.9 + sch * 26.0, no, 1.05)
	var p0 = t + Vector3(0, 0, hw + .02); b.doos("zwart", p0 + Y * 2.1, Vector3(2.9, 4.2, .10)); for s in [-1, 1]: b.doos("deur", p0 + Vector3(s * .72, 1.75, .06), Vector3(1.38, 3.5, .08)); b.doos("betonlicht", p0 + Vector3(s * 1.62, 2.0, .15), Vector3(.36, 4.0, .4)); b.doos("betonlicht", p0 + Vector3(s * .86, 4.55, .15), Vector3(2.2, .34, .4), Basis(Z, -s * .72))
	b.doos("beton", p0 + Vector3(0, .08, .5), Vector3(4.4, .16, 1.2)); var c1 = t + Y * T1 + sch * T1
	_acht(b, "steen", c1, 3.9, 8.0); for i in 8: var a = TAU * i / 8 + PI / 4; var no = Vector3(cos(a), 0, sin(a)); var u = Y.cross(no); var bs = Basis(u, Y, no); b.doos("zwart", c1 + no * 3.60 + Y * 4.2, Vector3(1.3, 5.2, .1), bs); for j in 8: b.doos("dorpel", c1 + no * 3.65 + Y * (1.9 + j * .64), Vector3(1.3, .10, .3), bs * Basis(X, .6))
	_acht(b, "betonlicht", c1 + Y * 8.0, 4.3, .5); _acht(b, "betonlicht", c1, 4.4, .4); b.rond("zink", c1 + Y * 8.45, c1 + Y * 8.5, 4.2, 4.2, 8)
	var r = [4.1, 4.25, 4.0, 3.4, 2.5, 1.7, 1.4]; for i in 6: _acht(b, "zink", c1 + Y * (8.5 + i * .95), r[i], .95, r[i + 1])
	var c2 = c1 + Y * 14.2; for i in 8: var a = TAU * i / 8 + PI / 8; b.doos("betonlicht", c2 + Vector3(cos(a) * 1.15, 1.2, sin(a) * 1.15), Vector3(.18, 2.4, .18))
	_acht(b, "zink", c2 + Y * 2.4, 1.5, .8, 1.2); _acht(b, "zink", c2 + Y * 3.2, 1.2, 1.0, .35); b.rond("staal", c2 + Y * 4.1, c2 + Y * 7.4, .10, .04, 8); b.doos("staal", c2 + Y * 6.4, Vector3(1.0, .07, .07)); b.doos("chroom", c2 + Y * 7.5, Vector3(.7, .4, .05))
static func poort(b) -> void:
	## stadspoort: doorgang, vier hoektorens met spitsen, en een klokkentorentje op het dak. Het midden ligt op de weg
	var W = 15.6; var D = 8.0; var H = 13.0; var o = 3.95; var hd = 5.4
	for s in [1.0, -1.0]:
		var no = Z * s; var u = X * s; var g = [[W * .5 - o, .0, o * 2, hd], [1.9, 7.2, 1.2, 2.6], [W - 3.1, 7.2, 1.2, 2.6], [W * .5 - 2.6, 6.8, 1.3, 3.0], [W * .5 + 1.3, 6.8, 1.3, 3.0]]; var p = no * D * .5 - u * W * .5; b.muur("steen", p, u, W, H, g, .5)
		for i in range(1, 5): _spitsboog(b, p, u, g[i], .2 + i * .17, 1)
		for q in [6.2, 11.2, H - .1]: b.doos("betonlicht", no * (D * .5 + .04) + Y * q, Vector3(W, .26, .18), Basis(u, Y, no))
		for e in [-1, 1]:      # de boog boven de doorgang
			var vorig = Vector2(o, 2.8)
			for i in range(1, 7):
				var f = i / 6.0; var nu = Vector2(o * cos(f * PI * .5), 2.8 + (hd - 2.8) * sin(f * PI * .5)); var A = func(v: Vector2, y_: float) -> Vector3: return u * e * v.x + Y * y_ + no * (D * .5 + .01)
				b.vlak("steen", A.call(vorig, vorig.y), A.call(nu, nu.y), A.call(nu, hd + .02), A.call(vorig, hd + .02), no, [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], u); var P: Vector3 = A.call(vorig, vorig.y); var Q: Vector3 = A.call(nu, nu.y); var d = (Q - P).normalized(); b.doos("betonlicht", (P + Q) * .5, Vector3(P.distance_to(Q) + .08, .42, .24), Basis(d, no.cross(d), no)); vorig = nu
		for i in 9: if i % 2 == 0: b.doos("steen", no * (D * .5 - .2) + u * (W * (i / 8.0 - .5) * .72) + Y * (H + .55), Vector3(.9, 1.1, .4), Basis(u, Y, no)); b.doos("betonlicht", no * (D * .5 - .2) + u * (W * (i / 8.0 - .5) * .72) + Y * (H + 1.13), Vector3(1.0, .10, .52), Basis(u, Y, no))
		_klok(b, no * (D * .5 + .1) + Y * 9.6, no, .85)
	for s in [-1, 1]: b.vlak("steen", Vector3(s * W * .5, -1.5, -D * .5), Vector3(s * W * .5, -1.5, D * .5), Vector3(s * W * .5, H, D * .5), Vector3(s * W * .5, H, -D * .5), X * s); b.vlak("steen", Vector3(s * o, -.5, -D * .5), Vector3(s * o, -.5, D * .5), Vector3(s * o, hd, D * .5), Vector3(s * o, hd, -D * .5), -X * s)
	b.vlak("steen", Vector3(-o, hd, -D * .5), Vector3(o, hd, -D * .5), Vector3(o, hd, D * .5), Vector3(-o, hd, D * .5), -Y)
	for x in [-1, 1]:
		for z in [-1, 1]:
			var c = Vector3(x * W * .5, -1.5, z * D * .5); _acht(b, "steen", c, 1.75, H + 4.2); for y in [7.7, 12.7, 17.5]: _acht(b, "betonlicht", c + Y * y, 1.90, .28)
			for i in 4: b.doos("zwart", c + Y * (5.5 + i * 3.0) + Vector3(x, 0, z).normalized() * 1.60, Vector3(.24, 1.1, .12), Basis(Y, atan2(x, z)))
			_spits(b, "pan", c + Y * (H + 4.4), 2.15, 6.4); b.rond("staal", c + Y * (H + 10.6), c + Y * (H + 12.0), .05, .02, 6); b.doos("chroom", c + Y * (H + 11.7) + X * .2, Vector3(.45, .22, .03))
	var hw = W * .5 - 1.0; var dz = D * .5 - .6; var n = Vector3(hw - 3.0, H + 6.5, 0); b.dakvlak("pan", Vector3(-hw, H, dz), Vector3(hw, H, dz), Vector3(n.x, n.y, 0), Vector3(-n.x, n.y, 0)); b.dakvlak("pan", Vector3(hw, H, -dz), Vector3(-hw, H, -dz), Vector3(-n.x, n.y, 0), Vector3(n.x, n.y, 0)); b.dakvlak("pan", Vector3(hw, H, dz), Vector3(hw, H, -dz), n, n); b.dakvlak("pan", Vector3(-hw, H, -dz), Vector3(-hw, H, dz), Vector3(-n.x, n.y, 0), Vector3(-n.x, n.y, 0))
	b.vlak("dakleer", Vector3(-W * .5, H - .02, D * .5), Vector3(W * .5, H - .02, D * .5), Vector3(W * .5, H - .02, -D * .5), Vector3(-W * .5, H - .02, -D * .5), Y); _acht(b, "wit", Vector3(0, H + 5.6, 0), 1.15, 3.2); _acht(b, "zink", Vector3(0, H + 8.8, 0), 1.45, .2); _spits(b, "zink", Vector3(0, H + 9.0, 0), 1.4, 5.0); b.rond("staal", Vector3(0, H + 13.8, 0), Vector3(0, H + 15.4, 0), .05, .02, 6)
static func station(b) -> void:
	## stationsgebouw: lage vleugels met een hoog middendeel en een klok, luifel aan de straat
	var W = 44.0; var D = 10.0; var m0 = 15.0; var m1 = 29.0; var hl = 5.4; var hm = 9.6
	for q in [[0.0, m0], [m1, W]]:
		var w: float = q[1] - q[0]; var g: Array = []; for i in 5: g.append([w * (i + .5) / 5 - .85, .9, 1.7, 3.1])
		b.muur("steen", Vector3(q[0], 0, 0), X, w, hl, g, .16); b.muur("steen", Vector3(q[1], 0, -D), -X, w, hl, g, .16)
		for i in 5: b.kozijn("deur", Vector3(q[0], 0, 0), X, g[i], [.5], [.70], 1.0, .1 + i * .17, .16, true); b.kozijn("deur", Vector3(q[1], 0, -D), -X, g[i], [.5], [.70], 1.0, .2 + i * .17, .16, true)
		for z in [.02, -D - .02]: b.doos("betonlicht", Vector3(q[0] + w * .5, hl + .05, z), Vector3(w + .2, .34, .5)); b.doos("betonlicht", Vector3(q[0] + w * .5, .35, z), Vector3(w, .7, .08))
		b.dakvlak("pan", Vector3(q[0] - .1, hl + .2, .25), Vector3(q[1] + .1, hl + .2, .25), Vector3(q[1] + .1, hl + 3.0, -D * .5), Vector3(q[0] - .1, hl + 3.0, -D * .5)); b.dakvlak("pan", Vector3(q[1] + .1, hl + .2, -D - .25), Vector3(q[0] - .1, hl + .2, -D - .25), Vector3(q[0] - .1, hl + 3.0, -D * .5), Vector3(q[1] + .1, hl + 3.0, -D * .5))
	for s in [0, 1]: var x = W * s; var n = X if s else -X; b.vlak("steen", Vector3(x, 0, 0), Vector3(x, 0, -D), Vector3(x, hl + .2, -D), Vector3(x, hl + .2, 0), n); b.vlak("steen", Vector3(x, hl + .2, 0), Vector3(x, hl + .2, -D), Vector3(x, hl + 3.0, -D * .5), Vector3(x, hl + 3.0, -D * .5), n)
	var w = m1 - m0; var g = []; for i in 3: g.append([1.2 + i * 4.1, .06, 3.4, 3.3]); g.append([1.2 + i * 4.1, 5.0, 3.4, 3.0])
	for q in [[Vector3(m0, 0, .8), X], [Vector3(m1, 0, -D - .8), -X]]:
		b.muur("steen", q[0], q[1], w, hm, g, .2); for i in g.size(): b.kozijn("deur", q[0], q[1], g[i], [.25, .5, .75], [.72], 1.0, .15 + i * .11, .2, i % 2 == 1)
		var no: Vector3 = (q[1] as Vector3).cross(Y); _klok(b, q[0] + q[1] * w * .5 + Y * (hm + 1.75) + no * .16, no, .95); b.doos("steen", q[0] + q[1] * w * .5 + Y * (hm + 1.4) - no * .2, Vector3(4.4, 3.4, .7), Basis(q[1], Y, no)); b.doos("betonlicht", q[0] + q[1] * w * .5 + Y * (hm + 3.15) - no * .2, Vector3(4.8, .22, 1.0), Basis(q[1], Y, no)); b.doos("betonlicht", q[0] + q[1] * w * .5 + Y * (hm + .05) + no * .05, Vector3(w + .3, .36, .5), Basis(q[1], Y, no))
	for s in [0, 1]: b.vlak("steen", Vector3(m1 if s else m0, 0, .8), Vector3(m1 if s else m0, 0, -D - .8), Vector3(m1 if s else m0, hm, -D - .8), Vector3(m1 if s else m0, hm, .8), X if s else -X)
	var c = Vector3((m0 + m1) * .5, hm + 4.0, -D * .5); var e = [Vector3(m0 - .2, hm + .1, 1.0), Vector3(m1 + .2, hm + .1, 1.0), Vector3(m1 + .2, hm + .1, -D - 1.0), Vector3(m0 - .2, hm + .1, -D - 1.0)]; var na = c - X * 3.0; var nb = c + X * 3.0
	b.dakvlak("pan", e[0], e[1], nb, na); b.dakvlak("pan", e[2], e[3], na, nb); b.dakvlak("pan", e[1], e[2], nb, nb); b.dakvlak("pan", e[3], e[0], na, na)
	b.doos("antraciet", Vector3(W * .5, 3.95, 2.3), Vector3(w + 3.0, .22, 3.2)); b.doos("wit", Vector3(W * .5, 3.95, 3.92), Vector3(w + 3.0, .40, .06)); for i in 4: b.rond("staal", Vector3(m0 - .8 + i * 5.2, 0, 3.4), Vector3(m0 - .8 + i * 5.2, 3.9, 3.4), .07, .07, 10)
