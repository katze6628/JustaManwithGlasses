extends Node
## De bruine vloot aan de kade van Kampfen: grote zeilschepen met masten, touwen en opgerolde zeilen. Ze liggen vast en deinen een beetje.
const Bw := preload("res://scripts/nl_bouw.gd"); const Inb := preload("res://scripts/nl_inboedel.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
const KADE := Vector2(6697.8, -345.0); const RI := Vector2(.5936, .8047); const UIT := Vector2(.8047, -.5936)      # de kaderand: begin, richting en de kant van het water op
## [meters langs de kade, lengte, breedte, masten, romp, bies, naam, kop naar links]
const VLOOT := [[2.0, 40.0, 7.0, 3, Color(.020, .050, .16), Color(.70, .68, .60), "Later is Nu Te Laat", false], [48.0, 34.0, 6.4, 2, Color(.022, .022, .026), Color(.38, .05, .04), "Eb Zonder Vloed", true], [90.0, 44.0, 7.6, 3, Color(.030, .085, .050), Color(.72, .60, .22), "De Vierde Mast", false], [140.0, 30.0, 6.0, 2, Color(.15, .045, .025), Color(.70, .68, .60), "Tante Ina (zinkt niet)", true], [178.0, 38.0, 6.8, 3, Color(.60, .59, .55), Color(.03, .09, .20), "Gekheid op een Stokje", false], [222.0, 32.0, 6.2, 2, Color(.018, .040, .11), Color(.45, .10, .04), "Voorbij de Pont", true], [262.0, 28.0, 5.8, 1, Color(.05, .05, .055), Color(.66, .50, .16), "Bijna Texel", false]]
var g; var spel; var S: Array = []; var klok := 0.0; var t := 0.0
func start(m, s) -> void: g = m; spel = s
func na(dt: float) -> void:
	klok += dt; t -= dt
	if t <= 0.0:
		t = 1.0; var p: Vector2 = Vector2(g.jebbe.position.x, g.jebbe.position.z); var m: Vector2 = KADE + RI * 130.0; var d := p.distance_to(m)
		if d < 900.0 and S.size() < VLOOT.size(): _bouw(S.size()); t = .05      # een per keer, dan hapert het niet
		elif d > 1300.0 and S.size(): for q in S: q.n.queue_free(); S = []
	for i in S.size(): var q: Dictionary = S[i]; q.n.rotation.z = sin(klok * .55 + i * 1.7) * .012; q.n.rotation.x = sin(klok * .38 + i) * .003; q.n.position.y = q.y + sin(klok * .7 + i * 2.1) * .05
func _bouw(i: int) -> void:
	var v: Array = VLOOT[i]; var L: float = v[1]; var B: float = v[2]; var c: Vector2 = KADE + RI * (v[0] + L * .5) + UIT * (B * .5 + .9); var kade: Vector2 = KADE + RI * (v[0] + L * .5) - UIT * 2.0
	var n := Node3D.new(); n.name = "schip%d" % i; g.add_child(n); var y: float = Wereld.hoogte(Vector3(c.x, 0, c.y)) + .7; var ky: float = Wereld.hoogte(Vector3(kade.x, 0, kade.y)); n.position = Vector3(c.x, y, c.y); n.rotation.y = atan2(RI.x, RI.y) + (PI if v[7] else 0.0); S.append({"n": n, "y": y})
	# van hier af: +z is de voorsteven, y = 0 het water
	var r := RandomNumberGenerator.new(); r.seed = 40 + i; var b = Bw.Bouw.new(); var romp := Inb._m("sc_r%d" % i, v[4], .35); var bies := Inb._m("sc_b%d" % i, v[5], .45); var dek := Inb._m("sc_dek", Color(.30, .19, .10), .7); var mast := Inb._m("sc_mast", Color(.34, .15, .055), .45); var wit := Inb._m("sc_wit", Color(.74, .73, .69), .5); var zeil := Inb._m("sc_zeil", Color(.66, .60, .48), .95); var tw := Inb._m("sc_touw", Color(.060, .050, .040), .9); var rood := Inb._m("sc_rood", Color(.34, .035, .025), .5); var N := 26
	var br := func(u: float) -> float: return B * .5 * (pow(maxf(0.0, 1.0 - pow(u, 3.2)), .62) if u > 0.0 else 1.0 - .34 * pow(-u, 4.0))
	var hg := func(u: float) -> float: return 1.55 + 1.15 * u * u * (1.0 if u > 0.0 else .62)
	var zz := func(u: float) -> float: return u * L * .5
	for k in N:
		var u0 := -1.0 + 2.0 * k / N; var u1 := -1.0 + 2.0 * (k + 1) / N; var z0: float = zz.call(u0); var z1: float = zz.call(u1); var b0: float = br.call(u0); var b1: float = br.call(u1); var h0: float = hg.call(u0); var h1: float = hg.call(u1)
		for s in [-1.0, 1.0]:
			var nn := Vector3(s, -.12, 0)
			for q in [[-.9, .34, romp, .72, .92], [.34, .80, romp, .92, .985], [.80, .93, bies, .985, .993], [.93, 1.0, romp, .993, 1.0]]:
				var ya0: float = q[0] if q[0] < 0.0 else h0 * q[0]; var ya1: float = q[0] if q[0] < 0.0 else h1 * q[0]
				b.vlak(q[2], Vector3(s * b0 * q[3], ya0, z0), Vector3(s * b1 * q[3], ya1, z1), Vector3(s * b1 * q[4], h1 * q[1], z1), Vector3(s * b0 * q[4], h0 * q[1], z0), nn)
			b.vlak(wit, Vector3(s * (b0 - .10), h0 - .5, z0), Vector3(s * (b1 - .10), h1 - .5, z1), Vector3(s * (b1 - .10), h1, z1), Vector3(s * (b0 - .10), h0, z0), Vector3(-s, 0, 0)); b.vlak(mast, Vector3(s * b0, h0, z0), Vector3(s * b1, h1, z1), Vector3(s * (b1 - .14), h1 + .01, z1), Vector3(s * (b0 - .14), h0 + .01, z0), Vector3.UP)
			if k % 2 == 0 and b0 > .8: b.rond(wit, Vector3(s * (b0 - .06), h0, z0), Vector3(s * (b0 - .06), h0 + .55, z0), .022, .022, 6, false)
			if b0 > .8 and b1 > .8: b.rond(tw, Vector3(s * (b0 - .06), h0 + .54, z0), Vector3(s * (b1 - .06), h1 + .54, z1), .012, .012, 4, false)
		b.vlak(dek, Vector3(-b0, h0 - .5, z0), Vector3(-b1, h1 - .5, z1), Vector3(b1, h1 - .5, z1), Vector3(b0, h0 - .5, z0), Vector3.UP)
	var ha: float = hg.call(-1.0); var ba: float = br.call(-1.0); b.vlak(romp, Vector3(-ba * .72, -.9, -L * .5), Vector3(ba * .72, -.9, -L * .5), Vector3(ba, ha, -L * .5), Vector3(-ba, ha, -L * .5), Vector3(0, 0, -1)); for k in 3: b.doos(wit, Vector3((k - 1) * .95, ha * .62, -L * .5 - .02), Vector3(.62, .46, .06)); b.doos("glas", Vector3((k - 1) * .95, ha * .62, -L * .5 - .05), Vector3(.50, .34, .03))
	# boegspriet, kajuit, luiken, stuurwiel
	var hv: float = hg.call(1.0); var punt := Vector3(0, hv + 2.0, L * .5 + 6.2); b.rond(mast, Vector3(0, hv - .25, L * .5 - 2.6), punt, .17, .08, 10)
	b.doos(wit, Vector3(0, 1.75, -L * .28), Vector3(B * .46, 1.5, L * .17)); b.doos(mast, Vector3(0, 2.54, -L * .28), Vector3(B * .50, .10, L * .18)); for s in [-1.0, 1.0]: for k in 4: b.doos("glas", Vector3(s * B * .232, 1.95, -L * .28 + (k - 1.5) * L * .038), Vector3(.04, .42, L * .024))
	for z in [L * .10, L * .24]: b.doos(mast, Vector3(0, 1.32, z), Vector3(B * .30, .55, 2.0))
	b.ring(mast, Vector3(0, 2.0, -L * .43), Vector3.BACK, .48, .035, 22, 6); for k in 4: var a := k * PI / 4; b.rond(mast, Vector3(cos(a) * .62, 2.0 + sin(a) * .62, -L * .43), Vector3(-cos(a) * .62, 2.0 - sin(a) * .62, -L * .43), .018, .018, 5, false)
	# masten, ra's met opgerold zeil, mars, want en stagen
	var mz: Array = {1: [.08], 2: [.22, -.16], 3: [.30, .02, -.30]}[v[3]]; var top := []
	for j in mz.size():
		var z: float = mz[j] * L; var h: float = L * (.62 if j == (1 if mz.size() == 3 else 0) else .54) + r.randf_range(-.8, .8); b.rond(mast, Vector3(0, .9, z), Vector3(0, h * .62, z), .24, .19, 12, false); b.rond(wit if j % 2 else mast, Vector3(0, h * .56, z + .10), Vector3(0, h, z + .10), .13, .06, 10); top.append(Vector3(0, h, z + .1))
		b.ring(tw, Vector3(0, h * .57, z), Vector3.UP, .72, .035, 20, 6); for k in 8: var a := k * TAU / 8; b.rond(tw, Vector3(0, h * .57, z), Vector3(cos(a) * .72, h * .57, z + sin(a) * .72), .018, .018, 4, false)
		if j == 0 or mz.size() == 3 and j == 1:      # dwarsgetuigd: twee of drie ra's
			for k in 3:
				var ry: float = h * [.50, .68, .84][k]; var rb: float = B * [1.05, .85, .60][k]; b.rond(mast, Vector3(-rb, ry, z + .28), Vector3(rb, ry, z + .28), .07, .07, 8)
				var vor := Vector3.ZERO
				for w in 13:
					var x := -rb * .93 + w * rb * .155; var pt := Vector3(x, ry + .12 - .05 * absf(sin(w * 1.9)) - (.10 if w % 4 == 2 else 0.0), z + .32)
					if w: b.rond(zeil, vor, pt, .15 + .05 * r.randf(), .15 + .05 * r.randf(), 7, false)
					vor = pt
		# giek met zeil erlangs
		var gl := L * .20; b.rond(mast, Vector3(0, 3.0, z - .3), Vector3(0, 3.5, z - gl), .085, .06, 8); var vo := Vector3.ZERO
		for w in 10:
			var pt := Vector3(.03 * sin(w * 2.0), 3.28 + .5 * w / 9.0 + .05 * sin(w * 1.7), z - .4 - (gl - .5) * w / 9.0)
			if w: b.rond(zeil if j != 1 else rood, vo, pt, .19 - .008 * w, .185 - .008 * w, 8, false)
			vo = pt
		b.rond(mast, Vector3(0, h * .60, z - .2), Vector3(0, h * .78, z - gl * .72), .06, .045, 7)
		var bw: float = br.call(clampf(z / (L * .5), -1.0, 1.0)) - .05
		for s in [-1.0, 1.0]:
			for k in 4: b.rond(tw, Vector3(s * bw, 1.9, z - .6 + k * .45), Vector3(s * .12, h * .565, z), .013, .013, 4, false)
			for k in 12: var f := (k + 1) / 14.0; var xw := lerpf(bw, .12, f); var yw := lerpf(1.9, h * .565, f); b.rond(tw, Vector3(s * xw, yw, z - lerpf(.6, 0.0, f)), Vector3(s * xw, yw, z + lerpf(.75, 0.0, f)), .009, .009, 4, false)
			b.rond(tw, Vector3(s * bw, 1.9, z - 1.6), Vector3(0, h * .97, z), .011, .011, 4, false)
	b.rond(tw, punt, top[0] + Vector3(0, -.4, 0), .013, .013, 4, false); b.rond(tw, punt.lerp(Vector3(0, hv, L * .5), .5), top[0] * Vector3(1, .62, 1), .013, .013, 4, false)
	for j in top.size() - 1: b.rond(tw, top[j] + Vector3(0, -.3, 0), top[j + 1] * Vector3(1, .60, 1), .012, .012, 4, false); b.rond(tw, top[j] * Vector3(1, .6, 1), top[j + 1] + Vector3(0, -.6, 0), .012, .012, 4, false)
	b.rond(tw, top[-1] + Vector3(0, -.3, 0), Vector3(0, ha, -L * .5), .012, .012, 4, false)
	# opgerolde fok op de boegspriet, vlaggen, stootwillen
	b.rond(zeil, punt.lerp(top[0], .03), punt.lerp(top[0], .34), .10, .19, 7); for j in top.size(): b.doos(["rood", "blauw", rood][(i + j) % 3], top[j] + Vector3(0, -.10, -.55), Vector3(.02, .42, .95), Basis(Vector3.UP, .25)); b.doos("wit", top[j] + Vector3(0, -.10, -.55), Vector3(.03, .13, .96), Basis(Vector3.UP, .25))
	var kant := -1.0 if v[7] else 1.0      # aan welke kant ligt de kade
	kant = signf((Basis(Vector3.UP, n.rotation.y).inverse() * Vector3(-UIT.x, 0, -UIT.y)).x)
	for k in 5: b.rond("rubber", Vector3(kant * (br.call(.7 - k * .33) + .22), .35, zz.call(.7 - k * .33)), Vector3(kant * (br.call(.7 - k * .33) + .22), 1.05, zz.call(.7 - k * .33)), .17, .17, 10)
	# loopplank en trossen naar de kade
	var dy := ky - y; var lp := Vector3(kant * B * .45, 1.65, -L * .08); var kp := Vector3(kant * (B * .5 + 2.6), dy + .06, -L * .08 + .2); var lr := (kp - lp).normalized(); b.doos(dek, (lp + kp) * .5, Vector3(lp.distance_to(kp), .06, .75), Basis(lr, lr.cross(Vector3.BACK).normalized() * -1.0, Vector3.BACK).orthonormalized())
	for s in [-1.0, 1.0]: b.rond(tw, Vector3(kant * br.call(s * .86), hg.call(s * .86) - .1, zz.call(s * .86)), Vector3(kant * (B * .5 + 2.2), dy + .35, zz.call(s * .62)), .03, .03, 6, false); b.rond("antraciet", Vector3(kant * (B * .5 + 2.2), dy, zz.call(s * .62)), Vector3(kant * (B * .5 + 2.2), dy + .42, zz.call(s * .62)), .14, .17, 12)
	var x := MeshInstance3D.new(); x.mesh = b.klaar(); x.visibility_range_end = 1100.0; n.add_child(x)
	for s in [-1.0, 1.0]: _naam(n, v[6], Vector3(s * (br.call(.62) + .05), hg.call(.62) * .62, zz.call(.62)), s * (PI * .5 - .16), 150)
	_naam(n, "VANDAAG NIET", Vector3(kant * (B * .5 + 2.62), dy + 1.0, -L * .08 + .2), kant * PI * .5, 60)
func _naam(n: Node3D, tk: String, p: Vector3, yaw: float, maat: int) -> void: var l := Label3D.new(); l.text = tk; l.font = preload("res://scripts/nl_menudelen.gd").letter(true); l.font_size = maat; l.pixel_size = .0032; l.modulate = Color(.82, .74, .48); l.outline_size = 0; l.shaded = true; l.position = p; l.rotation.y = yaw; l.double_sided = false; l.visibility_range_end = 120.0; n.add_child(l)
