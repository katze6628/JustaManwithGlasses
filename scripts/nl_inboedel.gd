extends RefCounted
## Aankleding van De Uitbuiter: lampen boven de tafels, radiatoren, posters, kratten, vaat, rommel op de vloer. Niets staat in de weg.
const Bw := preload("res://scripts/nl_bouw.gd"); const Vies := preload("res://scripts/nl_vies.gd"); const H := 3.3
static func _m(n: String, k: Color, ruw := .5, licht := 0.0, metaal := 0.0) -> String:
	if not Bw._m.has(n): var m := Vies.stof(k, ruw, licht); m.metallic = metaal; Bw._m[n] = m
	return n
static func _tekst(v: Dictionary, t: String, p: Vector3, yaw: float, maat: int, k: Color, licht := false) -> void:
	var l := Label3D.new(); l.text = t; l.font = preload("res://scripts/nl_menudelen.gd").letter(true); l.font_size = maat; l.pixel_size = .0025; l.modulate = k; l.outline_size = 0; l.shaded = not licht; l.position = p; l.rotation.y = yaw; l.double_sided = false; l.visibility_range_end = 26.0; v.n.add_child(l)
static func _lamp(v: Dictionary, p: Vector3, e: float, r: float, k: Color, schaduw := false) -> void:
	var l := OmniLight3D.new(); l.position = p; l.light_energy = e; l.omni_range = r; l.omni_attenuation = 1.25; l.light_color = k; l.shadow_enabled = schaduw; l.light_specular = .6; l.light_size = .06; l.distance_fade_enabled = true; l.distance_fade_begin = 30; l.distance_fade_shadow = 14; l.distance_fade_length = 8; v.n.add_child(l)
static func bouw(w, v: Dictionary, tafels: Array) -> void:
	var b = Bw.Bouw.new(); var q := RandomNumberGenerator.new(); q.seed = 77; var X := Vector3.RIGHT; var Y := Vector3.UP
	var kap := _m("ib_kap", Color(.045, .13, .085), .35); var goud := _m("ib_goud", Color(.42, .28, .10), .32, 0.0, .8); var peer := _m("ib_peer", Color(1, .74, .42), .5, 5.0); var bruin := _m("ib_karton", Color(.36, .25, .14), .9); var tape := _m("ib_tape", Color(.50, .40, .24), .4); var groen := _m("ib_fles", Color(.03, .10, .035), .08); var bflesje := _m("ib_bier", Color(.16, .07, .015), .08); var krat := _m("ib_krat", Color(.45, .30, .02), .45); var zak := _m("ib_zak", Color(.022, .022, .026), .28); var pap := _m("ib_papier", Color(.68, .66, .60), .9); var plas := _m("ib_geel", Color(.72, .50, .02), .5); var kr := _m("ib_krijt", Color(.035, .04, .038), .85); var bord := _m("ib_bord", Color(.74, .73, .69), .18); var chr := _m("ib_chroom", Color(.55, .55, .55), .22, 0.0, .9); var rad := _m("ib_radiator", Color(.62, .59, .50), .45); var blad := _m("ib_plant", Color(.09, .13, .045), .75); var pot := _m("ib_pot", Color(.34, .14, .07), .9); var saus := _m("ib_saus", Color(.20, .035, .015), .25)
	# ---- lampen boven de tafels: een kap van groen email met een messing rand
	for t: Vector3 in tafels:
		var p: Vector3 = t + Vector3(0, 1.78, 0); b.rond("zwart", p + Vector3(0, .24, 0), Vector3(p.x, H, p.z), .005, .005, 5, false); b.rond(goud, p + Vector3(0, .17, 0), p + Vector3(0, .26, 0), .035, .022, 12); b.rond(kap, p, p + Vector3(0, .19, 0), .24, .05, 26, false); b.ring(goud, p, Y, .24, .006, 26, 5); b.rond(peer, p + Vector3(0, .015, 0), p + Vector3(0, .09, 0), .036, .028, 12)
		_lamp(v, p + Vector3(0, -.04, 0), 1.9, 5.2, Color(1, .70, .40), true)
		# op tafel: menukaart, asbak, soms een vergeten bord
		b.doos("hout", t + Vector3(-.16, .772, .02), Vector3(.10, .012, .05)); b.doos(pap, t + Vector3(-.16, .85, .02), Vector3(.095, .15, .004), Basis(X, .12)); b.rond(chr, t + Vector3(.02, .767, -.10), t + Vector3(.02, .785, -.10), .045, .05, 14)
		if t != tafels[0]:
			var o: Vector3 = t + Vector3(.12, .768, q.randf_range(-.24, .24)); b.rond(bord, o, o + Vector3(0, .012, 0), .075, .125, 24); b.rond(saus, o + Vector3(.01, .0125, 0), o + Vector3(.01, .015, 0), .06, .05, 14); b.doos(chr, o + Vector3(.03, .022, .02), Vector3(.17, .003, .012), Basis(Y, .7)); b.rond(bflesje, o + Vector3(-.26, 0, .13), o + Vector3(-.26, .15, .13), .031, .031, 14); b.rond(bflesje, o + Vector3(-.26, .15, .13), o + Vector3(-.26, .225, .13), .028, .012, 14)
	# ---- radiatoren onder de ramen, vensterbank met dode planten en een vliegenlamp
	for z in [-11.4, -7.4, -1.2, 3.0]:
		b.doos("hout", Vector3(16.33, .86, z), Vector3(.24, .035, 3.0)); b.doos(rad, Vector3(16.27, .45, z), Vector3(.05, .52, 1.9))
		for i in 24: b.doos(rad, Vector3(16.31, .45, z - .92 + i * .08), Vector3(.03, .50, .045))
		b.rond("wit", Vector3(16.30, .10, z + 1.0), Vector3(16.30, .60, z + 1.0), .012, .012, 7, false)
		var pz: float = z + q.randf_range(-1.0, 1.0); b.rond(pot, Vector3(16.35, .88, pz), Vector3(16.35, 1.0, pz), .055, .075, 14)
		for i in 26: var a := q.randf() * TAU; var uit := Vector3(cos(a), 0, sin(a)); var l := q.randf_range(.10, .26); var o := Vector3(16.35, 1.0, pz); var m := o + uit * l * .5 + Vector3(0, l * .8, 0); var e := o + uit * l + Vector3(0, l * q.randf_range(-.2, .6), 0); var z_ := uit.cross(Y) * .010; b.vlak(blad, o - z_, o + z_, m + z_ * 1.6, m - z_ * 1.6, (Y + uit).normalized()); b.vlak(blad, m - z_ * 1.6, m + z_ * 1.6, e + z_ * .2, e - z_ * .2, (Y + uit).normalized())
	# ---- wanden: lijstjes, krijtbord, klok, kapstok, brandblusser, nooduitgang
	for i in 9:
		var z := -12.6 + i * 1.05 + q.randf_range(-.15, .15)
		if absf(z + 12.7) < .8 or absf(z + 2.15) < 1.1 or z > -3.4: continue
		var m := Vector2(q.randf_range(.24, .46), q.randf_range(.28, .5)); var y := q.randf_range(1.75, 2.15); var sch := Basis(X, q.randf_range(-.04, .04)); b.doos("hout", Vector3(24.47, y, z), Vector3(.03, m.y, m.x), sch); b.doos([_m("ib_f1", Color(.30, .22, .14), .5), _m("ib_f2", Color(.16, .20, .22), .5), _m("ib_f3", Color(.34, .30, .24), .5)][i % 3], Vector3(24.452, y, z), Vector3(.006, m.y - .06, m.x - .06), sch)
	b.doos("hout", Vector3(20.2, 1.95, 5.77), Vector3(2.0, 1.25, .04)); b.doos(kr, Vector3(20.2, 1.95, 5.745), Vector3(1.88, 1.13, .01)); _tekst(v, "VANDAAG", Vector3(20.2, 2.38, 5.735), PI, 56, Color(.85, .84, .78)); _tekst(v, "gehaktbal met friet      9,50\ngehaktbal zonder friet   9,50\nfriet zonder gehaktbal   9,50\nsoep van gisteren        3,00\nsoep van eergisteren     1,50", Vector3(20.2, 1.90, 5.735), PI, 30, Color(.72, .71, .66)); _tekst(v, "vragen naar vers kost extra", Vector3(20.2, 1.50, 5.735), PI, 24, Color(.70, .45, .35))
	b.rond("wit", Vector3(17.6, 2.45, -13.79), Vector3(17.6, 2.45, -13.74), .17, .17, 28); b.ring("zwart", Vector3(17.6, 2.45, -13.74), Vector3.BACK, .17, .012, 28, 5); b.doos("zwart", Vector3(17.6, 2.49, -13.733), Vector3(.012, .10, .004)); b.doos("zwart", Vector3(17.65, 2.45, -13.733), Vector3(.13, .010, .004))
	b.doos("hout", Vector3(19.6, 1.75, -13.76), Vector3(1.5, .10, .03))
	for i in 5: b.buig(goud, [Vector3(19.0 + i * .3, 1.76, -13.74), Vector3(19.0 + i * .3, 1.70, -13.66), Vector3(19.0 + i * .3, 1.77, -13.62)], .007, 6)
	b.doos(_m("ib_jas", Color(.10, .095, .075), .95), Vector3(19.32, 1.32, -13.62), Vector3(.40, .82, .13)); b.rond("rood", Vector3(24.36, .95, -3.05), Vector3(24.36, 1.36, -3.05), .075, .07, 16); b.rond("zwart", Vector3(24.36, 1.36, -3.05), Vector3(24.36, 1.46, -3.05), .03, .02, 10)
	b.doos(_m("ib_uit", Color(.02, .42, .12), .4, 1.6), Vector3(16.29, 2.62, -4.4), Vector3(.05, .17, .42)); _tekst(v, "UIT", Vector3(16.32, 2.62, -4.4), PI / 2, 40, Color(.95, 1, .95), true)
	# ---- drankautomaat en gokkast: het enige dat hier glanst
	var au := Vector3(17.1, 0, 5.3); b.doos(_m("ib_auto", Color(.02, .20, .22), .3), au + Vector3(0, .95, 0), Vector3(.86, 1.9, .74)); b.doos(_m("ib_autol", Color(.75, .93, .95), .3, 1.5), au + Vector3(-.10, 1.18, -.375), Vector3(.56, 1.18, .02)); b.doos("zwart", au + Vector3(.30, 1.2, -.38), Vector3(.13, .5, .02)); b.doos("zwart", au + Vector3(-.08, .33, -.38), Vector3(.5, .18, .02))
	for r in 5: for i in 6: b.rond([_m("ib_c0", Color(.45, .03, .03), .3), _m("ib_c1", Color(.55, .25, .01), .3), _m("ib_c2", Color(.02, .22, .06), .3), krat][(r + i / 2) % 4], au + Vector3(-.33 + i * .092, .66 + r * .22, -.392), au + Vector3(-.33 + i * .092, .78 + r * .22, -.392), .030, .030, 9)
	_tekst(v, "PLOP", au + Vector3(-.08, 1.83, -.385), PI, 60, Color(1, .85, .3), true); _lamp(v, au + Vector3(-.1, 1.2, -.75), .7, 2.6, Color(.65, .95, 1)); w._dicht(v, au + Vector3(-.45, 0, -.4), au + Vector3(.45, 1.9, .45))
	var gk := Vector3(23.7, 0, -13.35); b.doos(_m("ib_gok", Color(.16, .015, .05), .3), gk + Vector3(0, .85, 0), Vector3(.62, 1.7, .55)); b.doos(_m("ib_gokl", Color(1, .55, .08), .3, 2.0), gk + Vector3(0, 1.32, .28), Vector3(.5, .36, .02)); b.doos(_m("ib_gokr", Color(.85, .82, .75), .3, .9), gk + Vector3(0, .98, .28), Vector3(.46, .22, .02)); b.doos(chr, gk + Vector3(0, .72, .32), Vector3(.5, .04, .14)); _tekst(v, "POT LEEG", gk + Vector3(0, 1.34, .295), 0, 40, Color(.25, .01, .02), true); _tekst(v, "7  7  6", gk + Vector3(0, .98, .295), 0, 52, Color(.5, .02, .02)); _lamp(v, gk + Vector3(0, 1.2, .7), .6, 2.4, Color(1, .55, .2)); w._dicht(v, gk + Vector3(-.32, 0, -.3), gk + Vector3(.32, 1.7, .3))
	# ---- balie: kassa, fooienpot, stapel borden, bel
	var lu := Vector3(24.45, 1.02, 0); b.doos("zwart", lu + Vector3(.1, .09, 4.0), Vector3(.34, .18, .36)); b.doos("zwart", lu + Vector3(.13, .24, 4.0), Vector3(.06, .16, .30), Basis(Vector3.BACK, .3)); b.rond("helder", lu + Vector3(0, 0, 3.55), lu + Vector3(0, .15, 3.55), .055, .055, 14)
	for i in 7: b.rond(bord, lu + Vector3(.2, i * .016, 1.35), lu + Vector3(.2, i * .016 + .012, 1.35), .08, .125, 22)
	b.rond(goud, lu + Vector3(-.05, 0, 2.0), lu + Vector3(-.05, .04, 2.0), .045, .02, 14)
	# ---- hoek met dozen, kratten en een dweilemmer. Hier komt nooit iemand
	var ho := Vector3(23.7, 0, 5.1)
	for d in [[Vector3(.1, .20, .1), Vector3(.66, .40, .5), .06], [Vector3(.05, .57, .12), Vector3(.52, .34, .44), -.18], [Vector3(-.62, .16, .2), Vector3(.5, .32, .42), .22], [Vector3(.08, .86, .14), Vector3(.40, .24, .34), .30]]: var bb := Basis(Y, d[2]); b.doos(bruin, ho + d[0], d[1], bb); b.doos(tape, ho + d[0], Vector3(.055, d[1].y + .004, d[1].z + .004), bb)
	w._dicht(v, ho + Vector3(-.3, 0, -.25), ho + Vector3(.5, 1.0, .6))
	for i in 2:
		var kp := Vector3(22.35 + i * .42, .0, 5.45); b.doos(krat, kp + Vector3(0, .03, 0), Vector3(.40, .03, .30))
		for s in [-1, 1]: b.doos(krat, kp + Vector3(s * .19, .13, 0), Vector3(.02, .24, .30)); b.doos(krat, kp + Vector3(0, .13, s * .145), Vector3(.40, .24, .02))
		for x in 4: for z in 3: if q.randf() < .75: var fp := kp + Vector3(-.135 + x * .09, .04, -.09 + z * .09); b.rond(groen, fp, fp + Vector3(0, .17, 0), .030, .030, 9); b.rond(groen, fp + Vector3(0, .17, 0), fp + Vector3(0, .25, 0), .028, .012, 9)
	b.rond(plas, Vector3(24.1, .02, -10.4), Vector3(24.1, .27, -10.4), .13, .16, 18, false); b.rond("hout", Vector3(24.05, .1, -10.4), Vector3(24.4, 1.45, -10.55), .012, .012, 7)
	for i in 12: var a := i * TAU / 12; b.rond(pap, Vector3(24.05, .14, -10.4), Vector3(24.05 + cos(a) * .07, .05, -10.4 + sin(a) * .07), .012, .008, 5)
	b.doos(plas, Vector3(18.9, .30, -4.0), Vector3(.28, .60, .012), Basis(X, .20)); b.doos(plas, Vector3(18.9, .30, -4.24), Vector3(.28, .60, .012), Basis(X, -.20)); _tekst(v, "GLAD\nal jaren", Vector3(18.9, .36, -3.965), 0, 26, Color(.05, .05, .05))
	# ---- vloer: servetten, frietjes, peuken, bierviltjes
	for i in 90:
		var p := Vector3(q.randf_range(16.6, 24.2), .018, q.randf_range(-13.4, 5.4)); var bij := 9.0
		for t: Vector3 in tafels: bij = minf(bij, Vector2(p.x - t.x, p.z - t.z).length())
		if bij > 1.7 and q.randf() < .72: continue
		var yb := Basis(Y, q.randf() * TAU)
		match q.randi() % 5:
			0, 1: b.doos(_m("ib_friet", Color(.52, .33, .07), .7), p + Vector3(0, .004, 0), Vector3(.055, .008, .008), yb)
			2: b.doos(pap, p + Vector3(0, .004, 0), Vector3(.10, .004, .09), yb * Basis(X, q.randf_range(-.1, .1)))
			3: b.rond(_m("ib_vilt", Color(.55, .50, .40), .95), p, p + Vector3(0, .003, 0), .046, .046, 14)
			4: b.rond(saus, p, p + Vector3(0, .0015, 0), q.randf_range(.02, .09), .01, 12)
	# ================= keuken
	for y in [1.75, 2.15]:
		b.doos("hout", Vector3(29.62, y, .8), Vector3(.30, .03, 2.6))
		for i in 11: var p := Vector3(29.6, y + .015, -.35 + i * .23); var s := q.randf_range(.12, .26); b.rond([chr, "rood", krat, bruin, groen, bord][q.randi() % 6], p, p + Vector3(0, s, 0), q.randf_range(.035, .075), q.randf_range(.03, .07), 12)
	b.rond(chr, Vector3(29.2, 1.92, -5.2), Vector3(29.2, 1.92, -1.6), .010, .010, 6, false)
	for i in 8: var z := -5.0 + i * .46; b.rond(chr, Vector3(29.2, 1.92, z), Vector3(29.2, 1.62, z), .004, .005, 5, false); (b.rond(chr, Vector3(29.2, 1.52, z), Vector3(29.2, 1.55, z), .055, .07, 14) if i % 3 else b.doos(chr, Vector3(29.2, 1.55, z), Vector3(.004, .16, .07)))
	# spoelbak met vaat van dagen
	b.doos("zwart", Vector3(29.35, .905, .35), Vector3(.52, .012, .62)); b.buig(chr, [Vector3(29.65, .9, .35), Vector3(29.65, 1.22, .35), Vector3(29.55, 1.28, .35), Vector3(29.45, 1.20, .35)], .012, 8)
	for i in 14: var p := Vector3(29.35 + q.randf_range(-.18, .18), .91 + i * .014, .35 + q.randf_range(-.18, .18)); var kk := Basis.from_euler(Vector3(q.randf_range(-.35, .35), 0, q.randf_range(-.35, .35))); b.rond(bord, p, p + kk * Vector3(0, .012, 0), .07, .118, 18)
	for i in 4: var p := Vector3(29.3, .91, -5.2 + i * .14); b.rond([plas, saus, plas, groen][i], p, p + Vector3(0, .20, 0), .038, .034, 12); b.rond([plas, saus, plas, groen][i], p + Vector3(0, .20, 0), p + Vector3(0, .26, 0), .03, .012, 12)
	b.doos("hout", Vector3(29.25, .915, -2.35), Vector3(.42, .028, .30), Basis(Y, .12)); b.rond(saus, Vector3(29.2, .93, -2.3), Vector3(29.2, .934, -2.3), .09, .07, 14); b.rond(_m("ib_bal", Color(.17, .075, .03), .55), Vector3(29.3, .93, -2.42), Vector3(29.3, .985, -2.42), .035, .02, 14)
	for z in [-10.4, -9.75, -9.1]:      # vuilniszakken
		var s := q.randf_range(.24, .34); var o := Vector3(29.25, 0, z); var pr := [[.0, .75], [.18, 1.0], [.42, .96], [.62, .66], [.78, .22], [.86, .10], [.95, .20]]
		for i in 6: b.rond(zak, o + Vector3(q.randf_range(-.02, .02), pr[i][0] * s * 2.2, 0), o + Vector3(0, pr[i + 1][0] * s * 2.2, 0), pr[i][1] * s, pr[i + 1][1] * s, 15, false)
	w._dicht(v, Vector3(28.95, 0, -10.8), Vector3(29.7, .7, -8.75))
	for i in 3: var p := Vector3(25.1, .18 + i * .37, -9.6); b.doos(bruin, p, Vector3(.52 - i * .06, .35, .46), Basis(Y, q.randf_range(-.2, .2))); b.doos(tape, p, Vector3(.056, .355, .466), Basis(Y, 0))
	w._dicht(v, Vector3(24.8, 0, -9.9), Vector3(25.4, 1.1, -9.3))
	b.doos("zk_rvs", Vector3(29.4, 2.95, -3.4), Vector3(.42, .7, .42)); b.doos("zk_rvs", Vector3(27.4, 3.05, -3.4), Vector3(4.2, .34, .34)); b.doos(pap, Vector3(24.735, 1.7, -7.0), Vector3(.01, .60, .44), Basis(X, .03)); _tekst(v, "HANDEN WASSEN\n(mag)", Vector3(24.745, 1.7, -7.0), PI / 2, 30, Color(.5, .05, .04)); b.doos(_m("ib_doek", Color(.40, .38, .30), .98), Vector3(28.94, .72, -1.0), Vector3(.015, .36, .28))
	for i in 34: var p := Vector3(q.randf_range(25.2, 28.8), .018, q.randf_range(-10.2, 5.2)); (b.rond(saus, p, p + Vector3(0, .0015, 0), q.randf_range(.02, .11), .01, 12) if q.randf() < .6 else b.doos(_m("ib_ui", Color(.62, .58, .42), .7), p + Vector3(0, .004, 0), Vector3(.03, .006, .02), Basis(Y, q.randf() * TAU)))
	for z in [-6.2, 1.6]: b.doos("wit", Vector3(27.2, H - .05, z), Vector3(.16, .07, 1.3)); b.doos(_m("ib_tl", Color(.90, .97, 1), .5, 3.2), Vector3(27.2, H - .095, z), Vector3(.05, .03, 1.2)); _lamp(v, Vector3(27.2, H - .25, z), 1.7, 6.0, Color(.86, .95, 1), z > 0)
	var mi: MeshInstance3D = w._i(v.n, b.klaar(), Vector3.ZERO, 0, {}, 60.0); mi.name = "inboedel"
